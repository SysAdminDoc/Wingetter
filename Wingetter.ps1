<#
.SYNOPSIS
    Wingetter - Comprehensive GUI for bulk software installation via winget
.DESCRIPTION
    A professional PowerShell GUI application for discovering, selecting, and bulk
    installing Windows software using Windows Package Manager (winget).
    Features: Dark/Light mode, category sidebar, collapse/expand, installed app detection,
    install/update modes, shift-click selection, per-app log panel, toast notifications,
    parallel icon loading, app icons with caching, search filter, package groups
    (save/load/export as PS1 or JSON), 710 apps across 39 categories.
.VERSION
    6.3.0
#>

#Requires -Version 5.1

$ErrorActionPreference = "Stop"

$Script:WingetterModuleFiles = @(
    "Wingetter.Common.ps1",
    "Wingetter.Catalog.ps1",
    "Wingetter.WinGet.ps1",
    "Wingetter.Groups.ps1",
    "Wingetter.ProfileGallery.ps1",
    "Wingetter.Sources.ps1",
    "Wingetter.Scoop.ps1",
    "Wingetter.OfflineCache.ps1",
    "Wingetter.Configuration.ps1",
    "Wingetter.UpdateWatcher.ps1",
    "Wingetter.Diagnostics.ps1",
    "Wingetter.Resources.ps1",
    "Wingetter.Ui.ps1",
    "Wingetter.App.ps1"
)

# Canonical SHA256 of each module under `src/` at the time this launcher was
# released. The download path verifies each fetched module against this table
# before dot-sourcing so a tampered response or cache-poisoning attack cannot
# inject code via the fixed upstream source or %TEMP%.
#
# Maintainer workflow: when any `src/Wingetter.*.ps1` file changes, run
#   pwsh -NoProfile -File .\tools\Sync-LauncherManifest.ps1
# to refresh this hashtable. `tools\Test-LauncherManifest.ps1` enforces it in
# local validation so the table never drifts from the modules on disk.
# BEGIN WingetterModuleHashes
$Script:WingetterModuleHashes = @{
    'Wingetter.Common.ps1' = 'C304B99974D6902A3706EC0DDB55B170BC3C7E3F69D48D57A18F86B19A478092'
    'Wingetter.Catalog.ps1' = '545345AB9D2B1243B7B2BEC56CB69222F480C52E16F529766BC7FC4AAA4B72AB'
    'Wingetter.WinGet.ps1' = '4A87F78A5C503BACF6DA633C9E43721BC2A07D70BB4D78CC710B72989FDDDAA0'
    'Wingetter.Groups.ps1' = '4EB9C04B4AC8825D9A0D160E8BA82CDA73D2B1CDA96C2A7C3ACFFB65B98DB650'
    'Wingetter.ProfileGallery.ps1' = '34043F5BF1EFC70E0C0D7B611F5E30A0D9A547057D43B2C44BCDCC7C5C664D9D'
    'Wingetter.Sources.ps1' = '5314743EDA33727D2D39FE9FA3DA30E5E2572B87EB87DD1E9689C73FF32743E0'
    'Wingetter.Scoop.ps1' = 'EB1B64B8A526EF72D5F38DF803EED2A310DEACE9C2C87359F41D3AA7D80D5254'
    'Wingetter.OfflineCache.ps1' = 'F0761E2FBD9035B77115BF8154F9E1D4DED9EB8E16E570ADC71ED6E5D4D2BEEF'
    'Wingetter.Configuration.ps1' = '9F8C5F4F3F1C5517ED5B5B16C1DE2A279D239E5DF33FF464239D8F5641420DB2'
    'Wingetter.UpdateWatcher.ps1' = 'FA83A6D28929F297B9D3B298B1F63AB5F93652587719F2E2B754847DE8E64D08'
    'Wingetter.Diagnostics.ps1' = 'A5FD233BC3BFD839571DCD3514A8D4932E411ECF66D363DF3F147ED9D68E99F3'
    'Wingetter.Resources.ps1' = 'FA5DAF31851A61C8602C0A9014EF35DE6AFB457DFD67F5CAC7EE030264C81ABB'
    'Wingetter.Ui.ps1' = '0F5D267C975EEA95B0AA635ECD6C1D649D4F6E13959A4ABB14E3A82D9381AFFE'
    'Wingetter.App.ps1' = 'FB20F2628B6C14BA2705BFABB2269D14BCFF9BC86674E9F3DEB90B96B1FDCF75'
}
# END WingetterModuleHashes

# BEGIN WingetterCatalogHash
$Script:WingetterCatalogHash = '09E823FA4FB90F8860FB8F48EC5C45B110800B6A386116A269588BBE7E9ABEB6'
# END WingetterCatalogHash

# BEGIN WingetterIconPackHash
$Script:WingetterIconPackHash = '0748EE866AB94C7093F23F28BD8693B27A9422CCAC8F88755FD13CB7A728188E'
# END WingetterIconPackHash

# The release tag this launcher belongs to. Modules and the catalog are fetched
# from that tag first, so a saved copy of a released launcher keeps starting
# after `main` moves on. A launcher taken from `main` between releases carries
# newer hashes than the tag's files, so each download then falls back to `main`.
# Either way a file is only used when it matches the SHA256 values above.
# `tools\Sync-LauncherManifest.ps1` sets the tag from the .VERSION header.
# BEGIN WingetterSourceRef
$Script:WingetterSourceRef = 'v6.3.0'
# END WingetterSourceRef
$Script:WingetterSourceBaseUrl = "https://raw.githubusercontent.com/SysAdminDoc/Wingetter"

function Get-WingetterFileSha256 {
    param([string]$Path)

    $hashCommand = Get-Command Get-FileHash -ErrorAction SilentlyContinue
    if ($hashCommand) {
        return (Get-FileHash -LiteralPath $Path -Algorithm SHA256 -ErrorAction Stop).Hash.ToUpperInvariant()
    }

    $resolvedPath = (Resolve-Path -LiteralPath $Path).Path
    $stream = [System.IO.File]::OpenRead($resolvedPath)
    try {
        $sha256 = [System.Security.Cryptography.SHA256]::Create()
        try {
            $hashBytes = $sha256.ComputeHash($stream)
            return ([System.BitConverter]::ToString($hashBytes)).Replace("-", "").ToUpperInvariant()
        } finally {
            if ($sha256 -is [System.IDisposable]) { $sha256.Dispose() }
        }
    } finally {
        $stream.Dispose()
    }
}

function Test-WingetterModuleHash {
    param([string]$Path, [string]$FileName)
    $expected = $Script:WingetterModuleHashes[$FileName]
    if ([string]::IsNullOrWhiteSpace($expected)) {
        throw "Wingetter launcher has no expected SHA256 for module '$FileName'."
    }
    $actual = Get-WingetterFileSha256 -Path $Path
    if ($actual -ne $expected.ToUpperInvariant()) {
        throw "Wingetter module '$FileName' SHA256 mismatch. Expected $expected, got $actual. The downloaded module will not be loaded."
    }
}

function Test-WingetterCatalogHash {
    param([string]$Path)
    $expected = $Script:WingetterCatalogHash
    if ([string]::IsNullOrWhiteSpace($expected)) {
        throw "Wingetter launcher has no expected SHA256 for the catalog."
    }
    $actual = Get-WingetterFileSha256 -Path $Path
    if ($actual -ne $expected.ToUpperInvariant()) {
        throw "Wingetter catalog SHA256 mismatch. Expected $expected, got $actual. The downloaded catalog will not be loaded."
    }
}

function Test-WingetterIconPackHash {
    param([string]$Path)
    $expected = $Script:WingetterIconPackHash
    if ([string]::IsNullOrWhiteSpace($expected)) {
        throw "Wingetter launcher has no expected SHA256 for the icon pack."
    }
    $actual = Get-WingetterFileSha256 -Path $Path
    if ($actual -ne $expected.ToUpperInvariant()) {
        throw "Wingetter icon pack SHA256 mismatch. Expected $expected, got $actual. The downloaded icon pack will not be used."
    }
}

function Save-WingetterSourceFile {
    # Downloads one repository file to $Target, trying the launcher's release
    # tag and then `main`. The file is staged, checked and only then renamed
    # into place, so a partial or tampered download never sits at $Target.
    # Pass -ModuleFileName for a module or -IconPack for the icon pack; with
    # neither the file is the catalog.
    param(
        [string]$RelativePath,
        [string]$Target,
        [string]$ModuleFileName = "",
        [switch]$IconPack
    )

    # Windows PowerShell 5.1 redraws Invoke-WebRequest's progress bar for every
    # chunk it reads, which turns a 450 KB module into minutes of waiting.
    $ProgressPreference = "SilentlyContinue"
    $stagePath = "$Target.partial"
    $problems = @()
    foreach ($ref in @($Script:WingetterSourceRef, "main")) {
        $url = "$Script:WingetterSourceBaseUrl/$ref/$RelativePath"
        $lastError = $null
        for ($attempt = 1; $attempt -le 3; $attempt++) {
            $tryNextRef = $false
            try {
                if (Test-Path $stagePath) { Remove-Item -Path $stagePath -Force -ErrorAction SilentlyContinue }
                Invoke-WebRequest -Uri $url -UseBasicParsing -OutFile $stagePath -ErrorAction Stop
                # From here on a failure means this ref holds a different file,
                # which a retry will not change.
                $tryNextRef = $true
                if (![string]::IsNullOrWhiteSpace($ModuleFileName)) {
                    $info = Get-Item -Path $stagePath -ErrorAction Stop
                    if ($info.Length -lt 100) {
                        throw "Module '$ModuleFileName' downloaded as $($info.Length) bytes, which is too small to be the real source."
                    }
                    $head = (Get-Content -Path $stagePath -TotalCount 5 -ErrorAction Stop) -join "`n"
                    if ($head -notmatch '^\s*#') {
                        throw "Module '$ModuleFileName' did not begin with a comment header; the download may be corrupted or redirected."
                    }
                    Test-WingetterModuleHash -Path $stagePath -FileName $ModuleFileName
                } elseif ($IconPack) {
                    Test-WingetterIconPackHash -Path $stagePath
                } else {
                    Test-WingetterCatalogHash -Path $stagePath
                }
                Move-Item -Path $stagePath -Destination $Target -Force -ErrorAction Stop
                return
            } catch {
                $lastError = $_
                if (Test-Path $stagePath) { Remove-Item -Path $stagePath -Force -ErrorAction SilentlyContinue }
                $statusCode = 0
                try { $statusCode = [int]$_.Exception.Response.StatusCode } catch {}
                # A tag that does not exist yet answers 404; that is final too.
                if ($tryNextRef -or $statusCode -eq 404) { break }
                Start-Sleep -Seconds ([math]::Min(5, $attempt))
            }
        }
        $problems += "$url gave: $($lastError.Exception.Message)"
    }
    throw "Could not download Wingetter file '$RelativePath'. $($problems -join ' ')"
}

function Test-WingetterModuleDirectory {
    param([string]$Path)
    if ([string]::IsNullOrWhiteSpace($Path) -or !(Test-Path $Path)) { return $false }
    foreach ($file in $Script:WingetterModuleFiles) {
        if (!(Test-Path (Join-Path $Path $file))) { return $false }
    }
    return $true
}

function Get-WingetterModuleDirectory {
    if (![string]::IsNullOrWhiteSpace($env:WINGETTER_SOURCE_DIR) -and (Test-WingetterModuleDirectory -Path $env:WINGETTER_SOURCE_DIR)) {
        $Script:WingetterRoot = (Split-Path -Parent (Resolve-Path $env:WINGETTER_SOURCE_DIR).Path)
        return (Resolve-Path $env:WINGETTER_SOURCE_DIR).Path
    }

    if (![string]::IsNullOrWhiteSpace($PSScriptRoot)) {
        $localSource = Join-Path $PSScriptRoot "src"
        if (Test-WingetterModuleDirectory -Path $localSource) {
            $Script:WingetterRoot = $PSScriptRoot
            return (Resolve-Path $localSource).Path
        }
    }

    # Use a per-process subdirectory so two concurrent launches don't race on
    # the same destination paths. Older runs are cleaned up on a best-effort
    # basis if the parent grows beyond a small number of stale subdirs.
    $sessionId = [System.Guid]::NewGuid().ToString("N").Substring(0, 8)
    $downloadRoot = Join-Path $env:TEMP ("Wingetter\src-" + $sessionId)
    New-Item -ItemType Directory -Path $downloadRoot -Force | Out-Null

    $parentDir = Join-Path $env:TEMP "Wingetter"
    try {
        $staleDirs = @(Get-ChildItem -Path $parentDir -Directory -Filter "src-*" -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -ne "src-$sessionId" } |
            Sort-Object LastWriteTimeUtc -Descending |
            Select-Object -Skip 3)
        foreach ($stale in $staleDirs) {
            try { Remove-Item -Path $stale.FullName -Recurse -Force -ErrorAction SilentlyContinue } catch {}
        }
    } catch {}

    foreach ($file in $Script:WingetterModuleFiles) {
        Save-WingetterSourceFile -RelativePath "src/$file" -Target (Join-Path $downloadRoot $file) -ModuleFileName $file
    }

    $catalogDirectory = Join-Path (Split-Path -Parent $downloadRoot) "catalog"
    New-Item -ItemType Directory -Path $catalogDirectory -Force | Out-Null
    Save-WingetterSourceFile -RelativePath "catalog/winget.json" -Target (Join-Path $catalogDirectory "winget.json")

    # The icon pack is optional: without it every app shows a letter icon. A
    # copy that still matches the pinned hash is reused instead of downloaded.
    $iconPackPath = Join-Path $catalogDirectory "icons.zip"
    $iconPackCurrent = $false
    if (Test-Path -LiteralPath $iconPackPath) {
        try {
            Test-WingetterIconPackHash -Path $iconPackPath
            $iconPackCurrent = $true
        } catch {
            Remove-Item -LiteralPath $iconPackPath -Force -ErrorAction SilentlyContinue
        }
    }
    if (-not $iconPackCurrent) {
        try {
            Save-WingetterSourceFile -RelativePath "catalog/icons.zip" -Target $iconPackPath -IconPack
        } catch {
            Write-Warning "Wingetter could not download its app icons, so letter icons are shown instead. $($_.Exception.Message)"
        }
    }

    $Script:WingetterRoot = (Split-Path -Parent $downloadRoot)
    return $downloadRoot
}

$moduleDir = Get-WingetterModuleDirectory
foreach ($moduleFile in $Script:WingetterModuleFiles) {
    . (Join-Path $moduleDir $moduleFile)
}

Start-Wingetter
