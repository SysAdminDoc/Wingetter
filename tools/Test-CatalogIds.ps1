<#
.SYNOPSIS
Checks every package ID in the catalog, the built-in groups and the profile
gallery against the winget community source index.

.DESCRIPTION
The winget community source publishes its whole package list as one file,
source2.msix, a zip that holds an SQLite database at Public\index.db. This
script downloads it, or reuses a copy that is under 24 hours old, and reads the
package IDs with the SQLite library that ships with Windows (winsqlite3.dll).

It fails on any ID that is missing from the index or spelled with different
letter case. winget's --exact match is case-sensitive, so a case difference
breaks an install just like a missing package does.

Exit codes: 0 passed, 1 failed, 3 skipped. A run is skipped when the index can't
be downloaded and no fresh copy is cached, or when winsqlite3.dll is missing.

.PARAMETER SourceIndexPath
A source2.msix or an index.db to check against instead of downloading one.

.PARAMETER RecordCheckDate
After a passing run, write today's UTC date into catalog\winget.json as
idsCheckedUtc. The app shows it in About and in diagnostics.
#>
param(
    [string]$RepoRoot = (Join-Path $PSScriptRoot ".."),
    [string]$SourceIndexPath = "",
    [string]$IndexUrl = "https://cdn.winget.microsoft.com/cache/source2.msix",
    [string]$CacheDirectory = (Join-Path ([System.IO.Path]::GetTempPath()) "wingetter-source-index"),
    [int]$MaxCacheAgeHours = 24,
    [switch]$RecordCheckDate
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$skipExitCode = 3

function Exit-Skipped {
    param([string]$Reason)
    Write-Host "SKIPPED: catalog ID validation did not run. $Reason" -ForegroundColor Yellow
    exit $script:skipExitCode
}

function Read-JsonFile {
    param([string]$Path)
    if (!(Test-Path -LiteralPath $Path)) { throw "Missing JSON file: $Path" }
    return (Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json)
}

function Expand-SourceIndexDatabase {
    param([string]$PackagePath, [string]$DatabasePath)

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $zip = [System.IO.Compression.ZipFile]::OpenRead($PackagePath)
    try {
        $entry = $null
        foreach ($candidate in $zip.Entries) {
            if ($candidate.FullName -eq "Public/index.db") { $entry = $candidate; break }
        }
        if ($null -eq $entry) { throw "'$PackagePath' has no Public/index.db entry." }
        [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $DatabasePath, $true)
    } finally {
        $zip.Dispose()
    }
}

$repoRoot = (Resolve-Path -LiteralPath $RepoRoot).Path

# 1. Every ID the app can hand to winget, with where it came from.
$wanted = New-Object System.Collections.Generic.List[object]
$catalog = Read-JsonFile -Path (Join-Path $repoRoot "catalog\winget.json")
foreach ($category in @($catalog.categories)) {
    foreach ($app in @($category.apps)) {
        $wanted.Add([PSCustomObject]@{ Id = [string]$app.wingetId; Where = "catalog app '$($app.name)'" })
    }
}
$groups = Read-JsonFile -Path (Join-Path $repoRoot "catalog\groups.json")
foreach ($group in @($groups.groups)) {
    foreach ($packageId in @($group.packageIds)) {
        $wanted.Add([PSCustomObject]@{ Id = [string]$packageId; Where = "built-in group '$($group.name)'" })
    }
}
$galleryDir = Join-Path $repoRoot "profiles\gallery"
if (Test-Path -LiteralPath $galleryDir) {
    foreach ($profileFile in Get-ChildItem -LiteralPath $galleryDir -Filter "*.wingetter.json" | Sort-Object Name) {
        $galleryProfile = Read-JsonFile -Path $profileFile.FullName
        foreach ($package in @($galleryProfile.Packages)) {
            $sourceName = if ($package.PSObject.Properties["SourceName"]) { [string]$package.SourceName } else { "winget" }
            if ($sourceName -ne "winget") { continue }
            $wanted.Add([PSCustomObject]@{ Id = [string]$package.PackageIdentifier; Where = "gallery profile '$($profileFile.Name)'" })
        }
    }
}
if ($wanted.Count -eq 0) { throw "No package IDs were found under '$repoRoot'." }

# 2. Find or fetch the index database.
$indexNote = ""
$databasePath = ""
if (![string]::IsNullOrWhiteSpace($SourceIndexPath)) {
    $givenPath = (Resolve-Path -LiteralPath $SourceIndexPath).Path
    if ([System.IO.Path]::GetExtension($givenPath) -eq ".db") {
        $databasePath = $givenPath
    } else {
        $databasePath = Join-Path ([System.IO.Path]::GetTempPath()) ("wingetter-index-" + [System.Guid]::NewGuid().ToString("N") + ".db")
        Expand-SourceIndexDatabase -PackagePath $givenPath -DatabasePath $databasePath
    }
    $indexNote = "index file $givenPath"
} else {
    if (!(Test-Path -LiteralPath $CacheDirectory)) { New-Item -ItemType Directory -Path $CacheDirectory -Force | Out-Null }
    $packagePath = Join-Path $CacheDirectory "source2.msix"
    $databasePath = Join-Path $CacheDirectory "index.db"
    $cachedPackage = Get-Item -LiteralPath $packagePath -ErrorAction SilentlyContinue
    $cacheIsFresh = ($null -ne $cachedPackage) -and ($cachedPackage.LastWriteTimeUtc -gt (Get-Date).ToUniversalTime().AddHours(-$MaxCacheAgeHours))

    if ($cacheIsFresh) {
        $indexNote = "index cached $($cachedPackage.LastWriteTime.ToString('yyyy-MM-dd HH:mm'))"
    } else {
        $downloadPath = "$packagePath.download"
        try {
            [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor [System.Net.SecurityProtocolType]::Tls12
            $client = New-Object System.Net.WebClient
            try { $client.DownloadFile($IndexUrl, $downloadPath) } finally { $client.Dispose() }
        } catch {
            Remove-Item -LiteralPath $downloadPath -Force -ErrorAction SilentlyContinue
            Exit-Skipped "Could not download $IndexUrl ($($_.Exception.GetBaseException().Message)) and no copy under $MaxCacheAgeHours hours old is cached in $CacheDirectory."
        }
        Move-Item -LiteralPath $downloadPath -Destination $packagePath -Force
        $indexNote = "index downloaded just now"
    }

    $cachedDatabase = Get-Item -LiteralPath $databasePath -ErrorAction SilentlyContinue
    $packageTime = (Get-Item -LiteralPath $packagePath).LastWriteTimeUtc
    if ($null -eq $cachedDatabase -or $cachedDatabase.LastWriteTimeUtc -lt $packageTime) {
        Expand-SourceIndexDatabase -PackagePath $packagePath -DatabasePath $databasePath
        (Get-Item -LiteralPath $databasePath).LastWriteTimeUtc = (Get-Date).ToUniversalTime()
    }
}

# 3. Read the IDs with the SQLite build that ships with Windows.
if (!(Test-Path -LiteralPath (Join-Path $env:WINDIR "System32\winsqlite3.dll"))) {
    Exit-Skipped "This Windows install has no winsqlite3.dll to read the index with."
}

Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Text;

public static class WingetterSourceIndexReader
{
    [DllImport("winsqlite3.dll", CallingConvention = CallingConvention.StdCall)]
    private static extern int sqlite3_open_v2(byte[] filename, out IntPtr db, int flags, IntPtr vfs);

    [DllImport("winsqlite3.dll", CallingConvention = CallingConvention.StdCall)]
    private static extern int sqlite3_close(IntPtr db);

    [DllImport("winsqlite3.dll", CallingConvention = CallingConvention.StdCall)]
    private static extern int sqlite3_prepare_v2(IntPtr db, byte[] sql, int byteCount, out IntPtr statement, IntPtr tail);

    [DllImport("winsqlite3.dll", CallingConvention = CallingConvention.StdCall)]
    private static extern int sqlite3_step(IntPtr statement);

    [DllImport("winsqlite3.dll", CallingConvention = CallingConvention.StdCall)]
    private static extern IntPtr sqlite3_column_text16(IntPtr statement, int column);

    [DllImport("winsqlite3.dll", CallingConvention = CallingConvention.StdCall)]
    private static extern int sqlite3_finalize(IntPtr statement);

    private const int OpenReadOnly = 1;
    private const int Row = 100;
    private const int Done = 101;

    private static byte[] Utf8(string text)
    {
        byte[] bytes = Encoding.UTF8.GetBytes(text);
        byte[] terminated = new byte[bytes.Length + 1];
        Array.Copy(bytes, terminated, bytes.Length);
        return terminated;
    }

    public static string[] ReadTextColumn(string databasePath, string sql)
    {
        IntPtr db;
        int result = sqlite3_open_v2(Utf8(databasePath), out db, OpenReadOnly, IntPtr.Zero);
        if (result != 0)
        {
            if (db != IntPtr.Zero) { sqlite3_close(db); }
            throw new InvalidOperationException("Could not open the index database (sqlite result " + result + ").");
        }
        try
        {
            IntPtr statement;
            result = sqlite3_prepare_v2(db, Utf8(sql), -1, out statement, IntPtr.Zero);
            if (result != 0)
            {
                throw new InvalidOperationException("The index database did not accept the query (sqlite result " + result + ").");
            }
            List<string> values = new List<string>();
            try
            {
                while ((result = sqlite3_step(statement)) == Row)
                {
                    IntPtr text = sqlite3_column_text16(statement, 0);
                    if (text != IntPtr.Zero) { values.Add(Marshal.PtrToStringUni(text)); }
                }
                if (result != Done)
                {
                    throw new InvalidOperationException("Reading the index database stopped early (sqlite result " + result + ").");
                }
            }
            finally
            {
                sqlite3_finalize(statement);
            }
            return values.ToArray();
        }
        finally
        {
            sqlite3_close(db);
        }
    }
}
'@

$indexIds = [WingetterSourceIndexReader]::ReadTextColumn($databasePath, "SELECT id FROM packages")
if ($indexIds.Count -lt 1000) {
    throw "The winget source index holds only $($indexIds.Count) package IDs, which is too few to be a whole index ($indexNote)."
}

# 4. Compare. An exact match passes; a match that differs only in case is its own failure.
$exactIds = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
$anyCaseIds = New-Object 'System.Collections.Generic.Dictionary[string,string]' ([System.StringComparer]::OrdinalIgnoreCase)
foreach ($indexId in $indexIds) {
    [void]$exactIds.Add($indexId)
    $anyCaseIds[$indexId] = $indexId
}

$failures = New-Object System.Collections.Generic.List[string]
$checked = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
foreach ($item in $wanted) {
    $id = [string]$item.Id
    [void]$checked.Add($id)
    if ($exactIds.Contains($id)) { continue }
    if ($anyCaseIds.ContainsKey($id)) {
        $failures.Add("'$id' in $($item.Where) differs in letter case from the winget ID '$($anyCaseIds[$id])'.")
    } else {
        $failures.Add("'$id' in $($item.Where) is not in the winget source index.")
    }
}

if ($failures.Count -gt 0) {
    Write-Host "Catalog ID validation failed ($indexNote, $($indexIds.Count) packages):" -ForegroundColor Red
    foreach ($failure in $failures) { Write-Host " - $failure" -ForegroundColor Red }
    exit 1
}

Write-Host "Catalog ID validation passed: $($checked.Count) package IDs found among the $($indexIds.Count) in the winget source index ($indexNote)."

# The app shows this date in About and in diagnostics. It's only written when
# asked, because the catalog's hash is pinned in Wingetter.ps1 and the embedded
# copy: run tools\Sync-EmbeddedCatalog.ps1 and tools\Sync-LauncherManifest.ps1
# after recording it.
if ($RecordCheckDate) {
    $catalogFile = Join-Path (Resolve-Path $RepoRoot).Path "catalog\winget.json"
    $catalogText = [System.IO.File]::ReadAllText($catalogFile)
    $today = (Get-Date).ToUniversalTime().ToString("yyyy-MM-dd")
    $checkedLine = [regex]::new('"idsCheckedUtc":\s*"[^"]*"')
    if ($checkedLine.IsMatch($catalogText)) {
        $catalogText = $checkedLine.Replace($catalogText, ('"idsCheckedUtc":  "' + $today + '"'), 1)
    } else {
        $versionLine = [regex]::new('(?m)^(?<indent>\s*)"version":\s*"[^"]*",\r?\n')
        $versionMatch = $versionLine.Match($catalogText)
        if (!$versionMatch.Success) { throw "Could not find the version line in $catalogFile to record the check date after." }
        $newLine = if ($versionMatch.Value.EndsWith("`r`n")) { "`r`n" } else { "`n" }
        $insert = $versionMatch.Groups["indent"].Value + '"idsCheckedUtc":  "' + $today + '",' + $newLine
        $catalogText = $catalogText.Insert($versionMatch.Index + $versionMatch.Length, $insert)
    }
    [System.IO.File]::WriteAllText($catalogFile, $catalogText, [System.Text.UTF8Encoding]::new($false))
    Write-Host "Recorded idsCheckedUtc $today in $catalogFile."
}
