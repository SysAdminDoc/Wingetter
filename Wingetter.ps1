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
    6.4.0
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
    'Wingetter.Common.ps1' = 'F22BE0D6BDEC980556499FF3305443EB87D149F5D975C517F4B0116E135AD8C2'
    'Wingetter.Catalog.ps1' = '45BF3C41A027E91214F0B5338FBFE0324AE1FBE731A0BABA2579832774DF12AB'
    'Wingetter.WinGet.ps1' = '4A87F78A5C503BACF6DA633C9E43721BC2A07D70BB4D78CC710B72989FDDDAA0'
    'Wingetter.Groups.ps1' = 'ED23039BD25441A085130FFDD413278DB915657D67EC67A3C472070DE6EA7AC0'
    'Wingetter.ProfileGallery.ps1' = '34043F5BF1EFC70E0C0D7B611F5E30A0D9A547057D43B2C44BCDCC7C5C664D9D'
    'Wingetter.Sources.ps1' = '5314743EDA33727D2D39FE9FA3DA30E5E2572B87EB87DD1E9689C73FF32743E0'
    'Wingetter.Scoop.ps1' = 'EB1B64B8A526EF72D5F38DF803EED2A310DEACE9C2C87359F41D3AA7D80D5254'
    'Wingetter.OfflineCache.ps1' = 'F0761E2FBD9035B77115BF8154F9E1D4DED9EB8E16E570ADC71ED6E5D4D2BEEF'
    'Wingetter.Configuration.ps1' = '9F8C5F4F3F1C5517ED5B5B16C1DE2A279D239E5DF33FF464239D8F5641420DB2'
    'Wingetter.UpdateWatcher.ps1' = 'FA83A6D28929F297B9D3B298B1F63AB5F93652587719F2E2B754847DE8E64D08'
    'Wingetter.Diagnostics.ps1' = 'A5FD233BC3BFD839571DCD3514A8D4932E411ECF66D363DF3F147ED9D68E99F3'
    'Wingetter.Resources.ps1' = '898627D5EE5B27DCA56B26ADC0EF65A1B2E7690B996A0D58B4C292B813B537E5'
    'Wingetter.Ui.ps1' = 'A2D2AC64386EEDF2B70EFD91C56120AA7FDABDC4231492F831AA56840D7D9027'
    'Wingetter.App.ps1' = 'FB20F2628B6C14BA2705BFABB2269D14BCFF9BC86674E9F3DEB90B96B1FDCF75'
}
# END WingetterModuleHashes

# BEGIN WingetterCatalogHash
$Script:WingetterCatalogHash = 'E6A65689FCA1EF922277674E66714C30ED71AE9FA5650E54389B35585621344F'
# END WingetterCatalogHash

# BEGIN WingetterIconPackHash
$Script:WingetterIconPackHash = '9885A0FFD7C4BE6573955C789FDC078E8C9E070AD90AC00AC3205639A6213CA3'
# END WingetterIconPackHash

# BEGIN WingetterLibraryHash
$Script:WingetterLibraryHash = 'F01681142CDDE03C830F4CB5F60C61FB05F504F3FF33C28E01E27E370930ACA3'
# END WingetterLibraryHash

# The release tag this launcher belongs to. Modules and the catalog are fetched
# from that tag first, so a saved copy of a released launcher keeps starting
# after `main` moves on. A launcher taken from `main` between releases carries
# newer hashes than the tag's files, so each download then falls back to `main`.
# Either way a file is only used when it matches the SHA256 values above.
# `tools\Sync-LauncherManifest.ps1` sets the tag from the .VERSION header.
# BEGIN WingetterSourceRef
$Script:WingetterSourceRef = 'v6.4.0'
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

function Test-WingetterLibraryHash {
    param([string]$Path)
    $expected = $Script:WingetterLibraryHash
    if ([string]::IsNullOrWhiteSpace($expected)) {
        throw "Wingetter launcher has no expected SHA256 for the WinGet library."
    }
    $actual = Get-WingetterFileSha256 -Path $Path
    if ($actual -ne $expected.ToUpperInvariant()) {
        throw "Wingetter library SHA256 mismatch. Expected $expected, got $actual. The downloaded library will not be used."
    }
}

function Save-WingetterSourceFile {
    # Downloads one repository file to $Target, trying the launcher's release
    # tag and then `main`. The file is staged, checked and only then renamed
    # into place, so a partial or tampered download never sits at $Target.
    # Pass -ModuleFileName for a module, -IconPack for the icon pack or
    # -Library for the WinGet library; with none of them the file is the catalog.
    param(
        [string]$RelativePath,
        [string]$Target,
        [string]$ModuleFileName = "",
        [switch]$IconPack,
        [switch]$Library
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
                } elseif ($Library) {
                    Test-WingetterLibraryHash -Path $stagePath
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

    # The WinGet library (every package in the community source) is optional
    # too: without it the Library page says it couldn't load and the curated
    # catalog works as before. A copy that still matches is reused.
    $libraryPath = Join-Path $catalogDirectory "winget-library.tsv"
    $libraryCurrent = $false
    if (Test-Path -LiteralPath $libraryPath) {
        try {
            Test-WingetterLibraryHash -Path $libraryPath
            $libraryCurrent = $true
        } catch {
            Remove-Item -LiteralPath $libraryPath -Force -ErrorAction SilentlyContinue
        }
    }
    if (-not $libraryCurrent) {
        try {
            Save-WingetterSourceFile -RelativePath "catalog/winget-library.tsv" -Target $libraryPath -Library
        } catch {
            Write-Warning "Wingetter could not download the WinGet library, so only the curated catalog is shown. $($_.Exception.Message)"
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
