param(
    [string]$SourceDir = (Join-Path $PSScriptRoot "..\src")
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$failures = New-Object System.Collections.Generic.List[string]

function Add-Failure {
    param([string]$Message)
    $script:failures.Add($Message)
}

foreach ($moduleName in @(
    "Wingetter.Common.ps1",
    "Wingetter.Catalog.ps1",
    "Wingetter.WinGet.ps1",
    "Wingetter.Groups.ps1",
    "Wingetter.Sources.ps1",
    "Wingetter.UpdateWatcher.ps1",
    "Wingetter.Diagnostics.ps1"
)) {
    $modulePath = Join-Path $SourceDir $moduleName
    if (!(Test-Path -LiteralPath $modulePath)) {
        Add-Failure "Missing source module '$moduleName'."
        continue
    }
    try {
        . (Resolve-Path -LiteralPath $modulePath).Path
    } catch {
        Add-Failure "Could not import '$moduleName': $($_.Exception.Message)"
    }
}

if ($failures.Count -eq 0) {
    $tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("wingetter-diagnostics-test-" + [System.Guid]::NewGuid().ToString("N"))
    $extractRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("wingetter-diagnostics-extract-" + [System.Guid]::NewGuid().ToString("N"))
    $zipPath = Join-Path $tempRoot "diagnostics.zip"
    try {
        $logRoot = Join-Path $tempRoot "logs"
        $updateRoot = Join-Path $logRoot "update-checks"
        New-Item -ItemType Directory -Path $updateRoot -Force | Out-Null
        Set-Content -Path (Join-Path $logRoot "winget-bootstrap-test.jsonl") -Value @(
            '{"Header":"Authorization=Bearer secret-token","Path":"C:\\Users\\operator"}'
            'stderr: request failed https://packages.example.test/api?access_token=url-only-token&tenant=corp'
            'stderr: Response header X-API-Key: header-only-token'
            'stderr: Authorization: Bearer bearer-only-token'
            'stderr: {"refresh_token":"json-only-token"}'
            'stderr: winget --header "X-Api-Key: cli-only-token"'
        ) -Encoding UTF8
        [PSCustomObject]@{
            Schema       = "Wingetter.UpdateCheck.v1"
            CheckedAtUtc = "2026-06-30T00:00:00Z"
            Counts       = @{ Available = 1; Pinned = 0; SourceBlocked = 0 }
            ScanError    = ""
        } | ConvertTo-Json -Depth 6 | Set-Content -Path (Join-Path $updateRoot "20260630-000000-000-test-update-check.json") -Encoding UTF8

        $privateSource = New-WingetterPrivateRestSourceDefinition -Name "corp" -Argument "https://packages.example.test/api" -Header "Authorization=Bearer secret-token"
        $policy = New-WingetterDefaultSourcePolicy
        $policy.CorporateMode = $true
        $policy.AllowedSources = @($privateSource)
        $policy.PrivateSources = @($privateSource)

        $report = New-WingetterMigrationReport `
            -ProfileName "Fixture" `
            -SelectedPackages @([PSCustomObject]@{ Name = "Internal Tool"; WingetId = "Internal.Tool" }) `
            -RunResults @([PSCustomObject]@{ PackageId = "Internal.Tool"; PackageName = "Internal Tool"; Status = "SUCCESS"; Action = "install"; ExitCode = 0; Command = "winget install --id Internal.Tool"; ResultPath = ""; StdOutExcerpt = ""; StdErrExcerpt = "" }) `
            -InstalledRecords @{} `
            -RunLogDir $logRoot

        $captures = @{
            "info" = New-WingetterDiagnosticsCommandCapture -Name "info" -Arguments @("--info") -StdOut "Windows Package Manager v1.29.280" -ExitCode 0
            "source-list" = New-WingetterDiagnosticsCommandCapture -Name "source-list" -Arguments @("source", "list", "--disable-interactivity") -StdOut "Name  Argument`ncorp  https://packages.example.test/api" -ExitCode 0
            "pin-list" = New-WingetterDiagnosticsCommandCapture -Name "pin-list" -Arguments @("pin", "list", "--disable-interactivity") -StdOut "There are no pins configured." -ExitCode 0
        }

        $result = Export-WingetterDiagnosticsBundle `
            -OutputPath $zipPath `
            -SourcePolicy $policy `
            -LastRunReport $report `
            -AppDataRoot $tempRoot `
            -LogRoot $logRoot `
            -UpdateCheckLogRoot $updateRoot `
            -CommandCaptures $captures

        if (!(Test-Path -LiteralPath $result.ZipPath) -or $result.FileCount -lt 8) {
            Add-Failure "Diagnostics bundle was not written with the expected file count."
        }

        Add-Type -AssemblyName System.IO.Compression.FileSystem
        [System.IO.Compression.ZipFile]::ExtractToDirectory($result.ZipPath, $extractRoot)
        foreach ($requiredPath in @(
            "manifest.json",
            "metadata\catalog.json",
            "source-policy\source-policy-redacted.json",
            "source-policy\source-policy-summary.json",
            "update-checks\update-check-summary.json",
            "winget\winget-info.txt",
            "winget\source-list.txt",
            "winget\pin-list.txt",
            "last-run\migration-report.json"
        )) {
            if (!(Test-Path -LiteralPath (Join-Path $extractRoot $requiredPath))) {
                Add-Failure "Diagnostics bundle is missing '$requiredPath'."
            }
        }

        $catalogInfoPath = Join-Path $extractRoot "metadata\catalog.json"
        if (Test-Path -LiteralPath $catalogInfoPath) {
            $catalogInfo = Get-Content -LiteralPath $catalogInfoPath -Raw | ConvertFrom-Json
            $recordedElevation = if ($catalogInfo.PSObject.Properties["Elevation"]) { [string]$catalogInfo.Elevation } else { "" }
            if ($recordedElevation -ne [string](Get-WingetterElevationState).State -or $recordedElevation -notin @("Elevated", "NotElevated")) {
                Add-Failure "Diagnostics bundle should record whether Wingetter ran elevated, got '$recordedElevation'."
            }
            # The version comes from the running code, so it is there for
            # Wingetter.exe too, which has no Wingetter.ps1 beside it.
            if ([string]$catalogInfo.WingetterVersion -ne [string]$Script:WingetterVersion) {
                Add-Failure "Diagnostics bundle should record version '$Script:WingetterVersion', got '$($catalogInfo.WingetterVersion)'."
            }
        }

        $combined = ""
        foreach ($file in @(Get-ChildItem -LiteralPath $extractRoot -Recurse -File)) {
            $combined += [System.IO.File]::ReadAllText($file.FullName)
        }
        foreach ($sensitiveFixture in @(
            "secret-token",
            "url-only-token",
            "header-only-token",
            "bearer-only-token",
            "json-only-token",
            "cli-only-token"
        )) {
            if ($combined -like "*$sensitiveFixture*") {
                Add-Failure "Diagnostics bundle leaked sensitive fixture '$sensitiveFixture'."
            }
        }
        if ($combined -notlike "*<redacted*" -and $combined -notlike "*<redacted-header>*") {
            Add-Failure "Diagnostics bundle did not contain any redaction marker."
        }
        if ($combined -notlike "*Wingetter.DiagnosticsBundle.v1*") {
            Add-Failure "Diagnostics manifest schema was not present."
        }
    } finally {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath $extractRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# A downloaded Wingetter.exe has no release manifest beside it. Its update
# status comes from the code's version and the hash in the exe's description.
$appModulePath = Join-Path $SourceDir "Wingetter.App.ps1"
if (!(Test-Path -LiteralPath $appModulePath)) {
    Add-Failure "Missing source module 'Wingetter.App.ps1'."
} elseif ($failures.Count -eq 0) {
    . $appModulePath
    $selfUpdateRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("wingetter-selfupdate-" + [guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path $selfUpdateRoot -Force | Out-Null
    try {
        $codeVersion = "v$Script:WingetterVersion"
        $noManifest = Join-Path $selfUpdateRoot "no-manifest.json"
        $exeHash = "AB" * 32
        $exeBuild = Get-WingetterLocalBuildInfo -LocalManifestPath $noManifest -ExeDescription "Wingetter bundled launcher SHA256 $exeHash"
        if ($exeBuild.Origin -ne "Exe" -or $exeBuild.Version -ne $codeVersion -or $exeBuild.BundleHash -ne $exeHash) {
            Add-Failure "An exe with no manifest should report $codeVersion and its own bundle hash, got '$($exeBuild.Version)' / '$($exeBuild.BundleHash)' ($($exeBuild.Origin))."
        }
        $scriptBuild = Get-WingetterLocalBuildInfo -LocalManifestPath $noManifest -ExeDescription "Windows PowerShell"
        if ($scriptBuild.Origin -ne "Code" -or $scriptBuild.Version -ne $codeVersion -or $scriptBuild.BundleHash) {
            Add-Failure "A script launch with no manifest should report $codeVersion and no bundle hash, got '$($scriptBuild.Version)' / '$($scriptBuild.BundleHash)' ($($scriptBuild.Origin))."
        }

        $nextMajor = "v$(([version]$Script:WingetterVersion).Major + 1).0.0"
        $remotePath = Join-Path $selfUpdateRoot "remote.json"
        foreach ($case in @(
            @{ Build = $exeBuild; Remote = $nextMajor; Hash = $exeHash; Expected = "UpdateAvailable" },
            @{ Build = $exeBuild; Remote = $codeVersion; Hash = $exeHash; Expected = "Current" },
            @{ Build = $exeBuild; Remote = $codeVersion; Hash = ("CD" * 32); Expected = "HashMismatch" },
            @{ Build = $exeBuild; Remote = "v0.9.0"; Hash = $exeHash; Expected = "Ahead" },
            @{ Build = $scriptBuild; Remote = $codeVersion; Hash = $exeHash; Expected = "Current" },
            @{ Build = $scriptBuild; Remote = $nextMajor; Hash = $exeHash; Expected = "UpdateAvailable" }
        )) {
            $remoteManifest = [PSCustomObject]@{ version = $case.Remote; build = [PSCustomObject]@{ bundle = [PSCustomObject]@{ sha256 = $case.Hash } } }
            Set-Content -LiteralPath $remotePath -Value ($remoteManifest | ConvertTo-Json -Depth 5) -Encoding UTF8
            $selfStatus = Get-WingetterSelfUpdateStatus -RemoteManifestPath $remotePath -LocalBuildInfo $case.Build
            if ($selfStatus.Status -ne $case.Expected -or $selfStatus.LocalVersion -ne $codeVersion) {
                Add-Failure "Update status for a $($case.Build.Origin) copy against $($case.Remote) should be $($case.Expected), got $($selfStatus.Status) (local $($selfStatus.LocalVersion))."
            }
        }
        $missingStatus = Get-WingetterSelfUpdateStatus -RemoteManifestPath (Join-Path $selfUpdateRoot "gone.json") -LocalBuildInfo $exeBuild
        if ($missingStatus.Status -ne "FetchFailed") {
            Add-Failure "An unreadable published manifest should report FetchFailed, got $($missingStatus.Status)."
        }

        # The window's notice: a line and a link for a newer release, nothing for
        # any other state, a failed fetch included.
        $newerNotice = Get-WingetterUpdateNotice -SelfUpdateStatus ([PSCustomObject]@{ Status = "UpdateAvailable"; RemoteVersion = $nextMajor })
        if ($null -eq $newerNotice -or $newerNotice.Text -ne "Wingetter $($nextMajor.TrimStart('v')) is available" -or $newerNotice.Url -ne "https://github.com/SysAdminDoc/Wingetter/releases/latest") {
            Add-Failure "A newer release should produce 'Wingetter $($nextMajor.TrimStart('v')) is available' with the release page link."
        }
        foreach ($quietStatus in @("Current", "Ahead", "HashMismatch", "FetchFailed", "Unknown")) {
            if ($null -ne (Get-WingetterUpdateNotice -SelfUpdateStatus ([PSCustomObject]@{ Status = $quietStatus; RemoteVersion = $nextMajor }))) {
                Add-Failure "Update status $quietStatus should not produce a notice."
            }
        }

        # The check runs at most once a day and not at all when switched off.
        # The switch and the date live in the settings file.
        $settingsPath = Join-Path $selfUpdateRoot "settings.json"
        $nowUtc = [datetime]::UtcNow
        if (-not (Test-WingetterUpdateCheckDue -Settings (Get-WingetterSettings -Path $settingsPath) -NowUtc $nowUtc)) {
            Add-Failure "A first start with default settings should be due for an update check."
        }
        [void](Set-WingetterLastUpdateCheck -WhenUtc $nowUtc.AddHours(-2) -Path $settingsPath)
        if (Test-WingetterUpdateCheckDue -Settings (Get-WingetterSettings -Path $settingsPath) -NowUtc $nowUtc) {
            Add-Failure "An update check two hours after the last one should not be due."
        }
        [void](Set-WingetterLastUpdateCheck -WhenUtc $nowUtc.AddHours(-25) -Path $settingsPath)
        if (-not (Test-WingetterUpdateCheckDue -Settings (Get-WingetterSettings -Path $settingsPath) -NowUtc $nowUtc)) {
            Add-Failure "An update check 25 hours after the last one should be due."
        }
        [void](Set-WingetterCheckForUpdates -Enabled $false -Path $settingsPath)
        $offSettings = Get-WingetterSettings -Path $settingsPath
        if ([bool]$offSettings.CheckForUpdates -or (Test-WingetterUpdateCheckDue -Settings $offSettings -NowUtc $nowUtc)) {
            Add-Failure "Switching the update notice off should be saved and should stop the check."
        }
    } finally {
        Remove-Item -LiteralPath $selfUpdateRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# The catalog's check date reaches About and diagnostics, and a NOT FOUND row's
# report link opens a prefilled new-issue page on this repository only.
$catalogChecked = [string](Get-WingetterCatalogInfo).IdsCheckedUtc
if ($catalogChecked -notmatch '^\d{4}-\d{2}-\d{2}$' -or (Get-WingetterCatalogCheckedText) -ne "Catalog checked against winget on $catalogChecked." -or [string](Get-WingetterDiagnosticsCatalogInfo).CatalogIdsChecked -ne $catalogChecked) {
    Add-Failure "The catalog check date '$catalogChecked' didn't reach the About text and diagnostics."
}
if ((Get-WingetterCatalogCheckedText -CatalogInfo ([PSCustomObject]@{ Version = "v1"; IdsCheckedUtc = "" })) -ne "The catalog hasn't been checked against winget yet.") {
    Add-Failure "A catalog without a check date should say it hasn't been checked."
}
$reportUrl = New-WingetterCatalogReportUrl -PackageId "Gone.App" -PackageName "Gone App" -CatalogVersion "v6.3.0" -WinGetVersion "v1.30.320"
$reportBody = [uri]::UnescapeDataString(($reportUrl -split '&body=', 2)[1])
if ($reportUrl -notlike "https://github.com/SysAdminDoc/Wingetter/issues/new?title=Catalog%20entry%20not%20found%3A%20Gone.App&body=*" -or $reportBody -notmatch '- Package ID: Gone\.App' -or $reportBody -notmatch '- Catalog version: v6\.3\.0' -or $reportBody -notmatch '- WinGet version: v1\.30\.320') {
    Add-Failure "The report link was '$reportUrl'."
}

if ($failures.Count -gt 0) {
    Write-Host "Diagnostics validation failed:" -ForegroundColor Red
    foreach ($failure in $failures) {
        Write-Host " - $failure" -ForegroundColor Red
    }
    exit 1
}

Write-Host "Diagnostics validation passed."
