param(
    [string]$RepoRoot = (Join-Path $PSScriptRoot "..")
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$repoRoot = (Resolve-Path $RepoRoot).Path
$bundlePath = Join-Path ([System.IO.Path]::GetTempPath()) ("wingetter-bundle-test-" + [System.Guid]::NewGuid().ToString("N") + ".ps1")

$buildScript = Join-Path $repoRoot "tools\Build-WingetterExe.ps1"
if (!(Test-Path $buildScript)) {
    Write-Host "Missing tools\Build-WingetterExe.ps1." -ForegroundColor Red
    exit 1
}

try {
    & pwsh -NoProfile -File $buildScript -RepoRoot $repoRoot -BundleOutput $bundlePath | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Build script exited $LASTEXITCODE while bundling." -ForegroundColor Red
        exit 1
    }

    if (!(Test-Path $bundlePath)) {
        Write-Host "Build script did not produce bundle at $bundlePath." -ForegroundColor Red
        exit 1
    }

    $bundle = Get-Content -Path $bundlePath -Raw
    $tokens = $null
    $parseErrors = $null
    [System.Management.Automation.Language.Parser]::ParseInput($bundle, [ref]$tokens, [ref]$parseErrors) | Out-Null
    if ($parseErrors.Count -gt 0) {
        Write-Host "Bundled script failed to parse:" -ForegroundColor Red
        foreach ($parseError in $parseErrors) {
            Write-Host (" - line {0}: {1}" -f $parseError.Extent.StartLineNumber, $parseError.Message) -ForegroundColor Red
        }
        exit 1
    }

    $launcherPath = Join-Path $repoRoot "Wingetter.ps1"
    $launcherText = Get-Content -Path $launcherPath -Raw
    $listMatch = [regex]::Match($launcherText, '(?ms)\$Script:WingetterModuleFiles\s*=\s*@\((?<list>.*?)\)')
    if (!$listMatch.Success) {
        Write-Host "Could not parse module list from Wingetter.ps1." -ForegroundColor Red
        exit 1
    }
    $expectedModules = @(
        ($listMatch.Groups['list'].Value -split ',') |
            ForEach-Object { $_.Trim().Trim('"').Trim("'") } |
            Where-Object { $_ -and $_.EndsWith('.ps1') }
    )

    $missing = @()
    foreach ($module in $expectedModules) {
        $marker = "# ===== BEGIN $module ====="
        if ($bundle.IndexOf($marker, [System.StringComparison]::Ordinal) -lt 0) {
            $missing += $module
        }
    }
    if ($missing.Count -gt 0) {
        Write-Host ("Bundled script is missing module sections: " + ($missing -join ", ")) -ForegroundColor Red
        exit 1
    }

    if ($bundle.IndexOf("Start-Wingetter", [System.StringComparison]::Ordinal) -lt 0) {
        Write-Host "Bundled script does not call Start-Wingetter." -ForegroundColor Red
        exit 1
    }

    # Wingetter.exe runs the bundle with no src\ folder beside it, and the background
    # workers dot-source module files. Load the bundle (without Start-Wingetter) in a
    # child Windows PowerShell from an empty folder, as the exe does, and check that the
    # workers get every module and a catalog they can load.
    $harnessRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("wingetter-bundle-run-" + [System.Guid]::NewGuid().ToString("N"))
    $harnessRunDir = Join-Path $harnessRoot "run"
    $harnessTempDir = Join-Path $harnessRoot "temp"
    New-Item -ItemType Directory -Path $harnessRunDir, $harnessTempDir -Force | Out-Null
    $harnessPath = Join-Path $harnessRunDir "harness.ps1"
    $resultPath = Join-Path $harnessRoot "result.json"
    $harnessText = @'
param([string]$BundlePath, [string]$ResultPath)
$ErrorActionPreference = "Stop"
$result = [ordered]@{ ModuleDirectory = ""; SecondCall = ""; Files = @(); AppCount = -1; LibraryLines = -1; Error = "" }
try {
    $bundleText = [System.IO.File]::ReadAllText($BundlePath)
    $startIndex = $bundleText.LastIndexOf("Start-Wingetter")
    . ([scriptblock]::Create($bundleText.Substring(0, $startIndex)))
    $moduleDirectory = [string](Get-WingetterUiModuleDirectory)
    $result.ModuleDirectory = $moduleDirectory
    $result.SecondCall = [string](Get-WingetterUiModuleDirectory)
    $result.Files = @(Get-ChildItem -LiteralPath $moduleDirectory -File | ForEach-Object {
        [ordered]@{ Name = $_.Name; Sha256 = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash }
    })
    # Load the catalog in a fresh runspace, the way the diagnostics worker does.
    $worker = [PowerShell]::Create()
    [void]$worker.AddScript({
        param($dir)
        . (Join-Path $dir "Wingetter.Common.ps1")
        . (Join-Path $dir "Wingetter.Catalog.ps1")
        $appTotal = 0
        foreach ($category in $Script:SoftwareDatabase.Keys) { $appTotal += @($Script:SoftwareDatabase[$category]).Count }
        $appTotal
    }).AddArgument($moduleDirectory)
    $result.AppCount = [int](@($worker.Invoke())[-1])
    $worker.Dispose()
    # The Library page reads the embedded WinGet library; there's no file here.
    $result.LibraryLines = @((Get-WingetterLibraryText -RootPath "").Split("`n") | Where-Object { $_.Length -gt 0 }).Count
} catch {
    $result.Error = $_.Exception.Message
}
ConvertTo-Json -InputObject $result -Depth 5 | Set-Content -LiteralPath $ResultPath -Encoding UTF8
'@
    Set-Content -LiteralPath $harnessPath -Value $harnessText -Encoding UTF8

    $savedTemp = $env:TEMP
    $savedTmp = $env:TMP
    $savedModulePath = $env:PSModulePath
    try {
        $env:TEMP = $harnessTempDir
        $env:TMP = $harnessTempDir
        Remove-Item Env:PSModulePath -ErrorAction SilentlyContinue
        $windowsPowerShell = Join-Path $env:SystemRoot "System32\WindowsPowerShell\v1.0\powershell.exe"
        & $windowsPowerShell -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $harnessPath -BundlePath $bundlePath -ResultPath $resultPath | Out-Null
    } finally {
        $env:TEMP = $savedTemp
        $env:TMP = $savedTmp
        $env:PSModulePath = $savedModulePath
    }

    try {
        if (!(Test-Path -LiteralPath $resultPath)) {
            Write-Host "Bundle module harness wrote no result." -ForegroundColor Red
            exit 1
        }
        $harnessResult = Get-Content -LiteralPath $resultPath -Raw | ConvertFrom-Json
        if (![string]::IsNullOrWhiteSpace([string]$harnessResult.Error)) {
            Write-Host "Bundle could not give its workers a module folder: $($harnessResult.Error)" -ForegroundColor Red
            exit 1
        }
        $moduleDirectory = [string]$harnessResult.ModuleDirectory
        if (!$moduleDirectory.StartsWith($harnessTempDir, [System.StringComparison]::OrdinalIgnoreCase)) {
            Write-Host "Bundle module folder '$moduleDirectory' is not under the session temp folder." -ForegroundColor Red
            exit 1
        }
        if ([string]$harnessResult.SecondCall -ne $moduleDirectory) {
            Write-Host "Bundle unpacked its modules twice ('$moduleDirectory', then '$($harnessResult.SecondCall)')." -ForegroundColor Red
            exit 1
        }
        $unpackedHashes = @{}
        foreach ($file in @($harnessResult.Files | ForEach-Object { $_ })) { $unpackedHashes[[string]$file.Name] = [string]$file.Sha256 }
        $moduleProblems = @()
        foreach ($module in $expectedModules) {
            $sourceHash = (Get-FileHash -LiteralPath (Join-Path $repoRoot "src\$module") -Algorithm SHA256).Hash
            if (!$unpackedHashes.ContainsKey($module)) {
                $moduleProblems += "$module missing"
            } elseif ($unpackedHashes[$module] -ne $sourceHash) {
                $moduleProblems += "$module differs from src"
            }
        }
        if ($moduleProblems.Count -gt 0) {
            Write-Host ("Bundle module folder is wrong: " + ($moduleProblems -join ", ")) -ForegroundColor Red
            exit 1
        }
        $catalogObject = [System.IO.File]::ReadAllText((Join-Path $repoRoot "catalog\winget.json")) | ConvertFrom-Json
        $expectedApps = 0
        foreach ($category in @($catalogObject.categories | ForEach-Object { $_ })) { $expectedApps += @($category.apps | ForEach-Object { $_ }).Count }
        if ([int]$harnessResult.AppCount -ne $expectedApps) {
            Write-Host "A worker loaded $($harnessResult.AppCount) apps from the bundle module folder, expected $expectedApps." -ForegroundColor Red
            exit 1
        }
        $expectedLibraryLines = @([System.IO.File]::ReadAllText((Join-Path $repoRoot "catalog\winget-library.tsv"), [System.Text.Encoding]::UTF8).Split("`n") | Where-Object { $_.Length -gt 0 }).Count
        if ([int]$harnessResult.LibraryLines -ne $expectedLibraryLines) {
            Write-Host "The bundle's embedded WinGet library gave $($harnessResult.LibraryLines) lines, expected $expectedLibraryLines." -ForegroundColor Red
            exit 1
        }
    } finally {
        Remove-Item -LiteralPath $harnessRoot -Recurse -Force -ErrorAction SilentlyContinue
    }

    Write-Host "Bundle validation passed ($($expectedModules.Count) modules, $($bundle.Length) bytes, worker modules unpack for the exe)."
} finally {
    if (Test-Path $bundlePath) { Remove-Item -Path $bundlePath -Force -ErrorAction SilentlyContinue }
}
