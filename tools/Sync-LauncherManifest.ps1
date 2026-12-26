param(
    [string]$LauncherPath = (Join-Path $PSScriptRoot "..\Wingetter.ps1"),
    [string]$SourceDir = (Join-Path $PSScriptRoot "..\src"),
    [string]$CatalogPath = (Join-Path $PSScriptRoot "..\catalog\winget.json"),
    [string]$IconPackPath = (Join-Path $PSScriptRoot "..\catalog\icons.zip"),
    [string]$LibraryPath = (Join-Path $PSScriptRoot "..\catalog\winget-library.tsv")
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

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

if (!(Test-Path $LauncherPath)) {
    Write-Host "Missing launcher at $LauncherPath." -ForegroundColor Red
    exit 1
}
if (!(Test-Path $SourceDir)) {
    Write-Host "Missing source directory at $SourceDir." -ForegroundColor Red
    exit 1
}
if (!(Test-Path $CatalogPath)) {
    Write-Host "Missing canonical catalog at $CatalogPath." -ForegroundColor Red
    exit 1
}
if (!(Test-Path $IconPackPath)) {
    Write-Host "Missing icon pack at $IconPackPath. Build it with tools\Build-IconPack.ps1." -ForegroundColor Red
    exit 1
}
if (!(Test-Path $LibraryPath)) {
    Write-Host "Missing WinGet library at $LibraryPath. Build it with tools\build_winget_library.py." -ForegroundColor Red
    exit 1
}

$launcherText = Get-Content -Path $LauncherPath -Raw
$listMatch = [regex]::Match($launcherText, '(?ms)\$Script:WingetterModuleFiles\s*=\s*@\((?<list>.*?)\)')
if (-not $listMatch.Success) {
    Write-Host "Could not locate `$Script:WingetterModuleFiles in $LauncherPath." -ForegroundColor Red
    exit 1
}
$moduleFiles = @(
    ($listMatch.Groups['list'].Value -split ',') |
        ForEach-Object { $_.Trim().Trim('"').Trim("'") } |
        Where-Object { $_ -and $_.EndsWith('.ps1') }
)
$catalogHash = Get-WingetterFileSha256 -Path $CatalogPath

$rows = New-Object System.Collections.Generic.List[string]
foreach ($file in $moduleFiles) {
    $modulePath = Join-Path $SourceDir $file
    if (!(Test-Path $modulePath)) {
        Write-Host "Missing module file '$modulePath'." -ForegroundColor Red
        exit 1
    }
    $hash = Get-WingetterFileSha256 -Path $modulePath
    $rows.Add("    '$file' = '$hash'")
}

$nl = [Environment]::NewLine
$replacement = "# BEGIN WingetterModuleHashes" + $nl +
    "`$Script:WingetterModuleHashes = @{" + $nl +
    (($rows -join $nl)) + $nl +
    "}" + $nl +
    "# END WingetterModuleHashes"

# Replace the entire BEGIN/END block. Anchored markers make the replacement
# idempotent and avoid the regex-replace footgun where the body itself
# contains characters that look like regex metacharacters.
$blockPattern = '(?ms)# BEGIN WingetterModuleHashes.*?# END WingetterModuleHashes'
$blockMatch = [regex]::Match($launcherText, $blockPattern)
if (-not $blockMatch.Success) {
    Write-Host "Could not locate BEGIN/END WingetterModuleHashes markers in launcher." -ForegroundColor Red
    exit 1
}
$updated = $launcherText.Substring(0, $blockMatch.Index) + $replacement + $launcherText.Substring($blockMatch.Index + $blockMatch.Length)

$catalogReplacement = "# BEGIN WingetterCatalogHash" + $nl +
    "`$Script:WingetterCatalogHash = '$catalogHash'" + $nl +
    "# END WingetterCatalogHash"
$catalogBlockPattern = '(?ms)# BEGIN WingetterCatalogHash.*?# END WingetterCatalogHash'
$catalogBlockMatch = [regex]::Match($updated, $catalogBlockPattern)
if (-not $catalogBlockMatch.Success) {
    Write-Host "Could not locate BEGIN/END WingetterCatalogHash markers in launcher." -ForegroundColor Red
    exit 1
}
$updated = $updated.Substring(0, $catalogBlockMatch.Index) + $catalogReplacement + $updated.Substring($catalogBlockMatch.Index + $catalogBlockMatch.Length)

$iconPackHash = Get-WingetterFileSha256 -Path $IconPackPath
$iconPackReplacement = "# BEGIN WingetterIconPackHash" + $nl +
    "`$Script:WingetterIconPackHash = '$iconPackHash'" + $nl +
    "# END WingetterIconPackHash"
$iconPackBlockMatch = [regex]::Match($updated, '(?ms)# BEGIN WingetterIconPackHash.*?# END WingetterIconPackHash')
if (-not $iconPackBlockMatch.Success) {
    Write-Host "Could not locate BEGIN/END WingetterIconPackHash markers in launcher." -ForegroundColor Red
    exit 1
}
$updated = $updated.Substring(0, $iconPackBlockMatch.Index) + $iconPackReplacement + $updated.Substring($iconPackBlockMatch.Index + $iconPackBlockMatch.Length)

$libraryHash = Get-WingetterFileSha256 -Path $LibraryPath
$libraryReplacement = "# BEGIN WingetterLibraryHash" + $nl +
    "`$Script:WingetterLibraryHash = '$libraryHash'" + $nl +
    "# END WingetterLibraryHash"
$libraryBlockMatch = [regex]::Match($updated, '(?ms)# BEGIN WingetterLibraryHash.*?# END WingetterLibraryHash')
if (-not $libraryBlockMatch.Success) {
    Write-Host "Could not locate BEGIN/END WingetterLibraryHash markers in launcher." -ForegroundColor Red
    exit 1
}
$updated = $updated.Substring(0, $libraryBlockMatch.Index) + $libraryReplacement + $updated.Substring($libraryBlockMatch.Index + $libraryBlockMatch.Length)

# The launcher downloads from the release tag named by its .VERSION header.
$versionMatch = [regex]::Match($updated, '(?m)^\s*\.VERSION\s*\r?\n\s*v?(?<version>\d+\.\d+\.\d+)')
$sourceRefMatch = [regex]::Match($updated, "(?m)^\`$Script:WingetterSourceRef\s*=\s*'[^']*'")
if (-not $versionMatch.Success -or -not $sourceRefMatch.Success) {
    Write-Host "Could not locate the .VERSION header or `$Script:WingetterSourceRef in launcher." -ForegroundColor Red
    exit 1
}
$sourceRefLine = "`$Script:WingetterSourceRef = 'v$($versionMatch.Groups['version'].Value)'"
$updated = $updated.Substring(0, $sourceRefMatch.Index) + $sourceRefLine + $updated.Substring($sourceRefMatch.Index + $sourceRefMatch.Length)

if ($updated -eq $launcherText) {
    Write-Host "Launcher hashtable is already current."
    exit 0
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText((Resolve-Path -LiteralPath $LauncherPath).Path, $updated, $utf8NoBom)
Write-Host "Updated $LauncherPath with refreshed module hashes for $($moduleFiles.Count) module(s) and source ref v$($versionMatch.Groups['version'].Value)."
