param(
    [string]$RepoRoot = (Join-Path $PSScriptRoot ".."),
    [switch]$SkipAnalyzerInstall
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$repoRoot = (Resolve-Path $RepoRoot).Path
$windowsPowerShell = Join-Path $env:WINDIR "System32\WindowsPowerShell\v1.0\powershell.exe"
if (!(Test-Path $windowsPowerShell)) {
    $windowsPowerShell = (Get-Process -Id $PID).Path
}
$powerShell7 = Join-Path $env:ProgramFiles "PowerShell\7\pwsh.exe"
if (!(Test-Path $powerShell7)) {
    $pwshCommand = Get-Command pwsh.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    $powerShell7 = if ($pwshCommand) { $pwshCommand.Source } else { "" }
}
# Windows PowerShell started from PowerShell 7 inherits 7's module path, loads
# 7's Utility module and loses Get-FileHash. Its own defaults avoid that.
$windowsPowerShellModulePath = @(
    (Join-Path ([Environment]::GetFolderPath("MyDocuments")) "WindowsPowerShell\Modules"),
    (Join-Path $env:ProgramFiles "WindowsPowerShell\Modules"),
    (Join-Path $env:WINDIR "System32\WindowsPowerShell\v1.0\Modules")
) -join ";"

$failures = New-Object System.Collections.Generic.List[string]
$skipped = New-Object System.Collections.Generic.List[string]

function Invoke-WingetterValidationStep {
    param(
        [string]$Name,
        [string]$RelativePath,
        [string[]]$Arguments = @(),
        [switch]$UseSta,
        # Run under PowerShell 7 instead of Windows PowerShell 5.1.
        [switch]$UsePowerShell7,
        # Exit code a step uses to say "could not run here", for example with no network.
        [int]$SkipExitCode = -1
    )

    $scriptPath = Join-Path $script:repoRoot $RelativePath
    if (!(Test-Path $scriptPath)) {
        $script:failures.Add("Missing validation script '$RelativePath'.")
        return
    }

    Write-Host ""
    Write-Host "==> $Name" -ForegroundColor Cyan

    $hostPath = $script:windowsPowerShell
    if ($UsePowerShell7) {
        if ([string]::IsNullOrWhiteSpace($script:powerShell7)) {
            Write-Host "PowerShell 7 isn't installed, so this step can't run here." -ForegroundColor Yellow
            $script:skipped.Add($Name)
            return
        }
        $hostPath = $script:powerShell7
    }

    $powerShellArgs = @("-NoProfile", "-ExecutionPolicy", "Bypass")
    if ($UseSta) { $powerShellArgs += "-STA" }
    $powerShellArgs += @("-File", $scriptPath)
    $powerShellArgs += $Arguments

    $savedModulePath = $env:PSModulePath
    if ($PSVersionTable.PSEdition -eq "Core" -and [System.IO.Path]::GetFileName($hostPath) -ieq "powershell.exe") {
        $env:PSModulePath = $script:windowsPowerShellModulePath
    }
    try {
        & $hostPath @powerShellArgs
    } finally {
        $env:PSModulePath = $savedModulePath
    }
    $exitCode = if ($null -ne $global:LASTEXITCODE) { [int]$global:LASTEXITCODE } else { 0 }
    if ($SkipExitCode -gt 0 -and $exitCode -eq $SkipExitCode) {
        $script:skipped.Add($Name)
    } elseif ($exitCode -ne 0) {
        $script:failures.Add("$Name failed with exit code $exitCode.")
    }
}

$analyzerArguments = @()
if (-not $SkipAnalyzerInstall) {
    $analyzerArguments += "-InstallIfMissing"
}

$steps = @(
    @{ Name = "Catalog"; RelativePath = "tools\Test-Catalog.ps1" },
    @{ Name = "Catalog IDs"; RelativePath = "tools\Test-CatalogIds.ps1"; SkipExitCode = 3 },
    @{ Name = "Profile JSON"; RelativePath = "tools\Test-ProfileJson.ps1" },
    @{ Name = "Profile Gallery"; RelativePath = "tools\Test-ProfileGallery.ps1" },
    @{ Name = "WinGet Runner"; RelativePath = "tools\Test-WinGetRunner.ps1" },
    @{ Name = "Search Metadata"; RelativePath = "tools\Test-SearchMetadata.ps1" },
    @{ Name = "Package Sources"; RelativePath = "tools\Test-PackageSources.ps1" },
    @{ Name = "Source Policy"; RelativePath = "tools\Test-SourcePolicy.ps1" },
    @{ Name = "Update Watcher"; RelativePath = "tools\Test-UpdateWatcher.ps1" },
    @{ Name = "Diagnostics"; RelativePath = "tools\Test-Diagnostics.ps1" },
    @{ Name = "Offline Cache"; RelativePath = "tools\Test-OfflineCache.ps1" },
    @{ Name = "Icon Download"; RelativePath = "tools\Test-IconDownload.ps1" },
    @{ Name = "WinGet Configuration"; RelativePath = "tools\Test-ConfigurationExport.ps1" },
    @{ Name = "Visual Accessibility"; RelativePath = "tools\Test-VisualAccessibility.ps1" },
    @{ Name = "UI Smoke"; RelativePath = "tools\Test-UiSmoke.ps1"; UseSta = $true },
    @{ Name = "UI Smoke (PowerShell 7)"; RelativePath = "tools\Test-UiSmoke.ps1"; UseSta = $true; UsePowerShell7 = $true },
    @{ Name = "Release Artifact"; RelativePath = "tools\Test-ReleaseArtifact.ps1" },
    @{ Name = "Launcher Manifest"; RelativePath = "tools\Test-LauncherManifest.ps1" },
    @{ Name = "Bundle"; RelativePath = "tools\Test-Bundle.ps1" },
    @{ Name = "XAML"; RelativePath = "tools\Test-Xaml.ps1"; UseSta = $true },
    @{ Name = "PSScriptAnalyzer"; RelativePath = "tools\Test-Analyzer.ps1"; Arguments = $analyzerArguments }
)

foreach ($step in $steps) {
    $arguments = if ($step.ContainsKey("Arguments")) { [string[]]$step.Arguments } else { @() }
    $useSta = $step.ContainsKey("UseSta") -and [bool]$step.UseSta
    $usePowerShell7 = $step.ContainsKey("UsePowerShell7") -and [bool]$step.UsePowerShell7
    $skipExitCode = if ($step.ContainsKey("SkipExitCode")) { [int]$step.SkipExitCode } else { -1 }
    Invoke-WingetterValidationStep -Name $step.Name -RelativePath $step.RelativePath -Arguments $arguments -UseSta:$useSta -UsePowerShell7:$usePowerShell7 -SkipExitCode $skipExitCode
}

Write-Host ""
if ($failures.Count -gt 0) {
    Write-Host "Wingetter validation failed:" -ForegroundColor Red
    foreach ($failure in $failures) {
        Write-Host " - $failure" -ForegroundColor Red
    }
    exit 1
}

if ($skipped.Count -gt 0) {
    Write-Host "Wingetter validation passed ($($steps.Count - $skipped.Count) of $($steps.Count) checks). Skipped, not passed: $($skipped -join ', ')." -ForegroundColor Yellow
} else {
    Write-Host "Wingetter validation passed ($($steps.Count) checks)." -ForegroundColor Green
}
