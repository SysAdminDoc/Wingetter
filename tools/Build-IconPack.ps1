<#
.SYNOPSIS
    Builds catalog\icons.zip, the app icons that ship with Wingetter.
.DESCRIPTION
    Fetches one 32 px favicon per catalog iconDomain through the app's own
    checked download path (HTTPS, Google's favicon hosts only, 256 KB cap, the
    bytes must decode as an image) and stores each as <domain>.png.

    Icons already in the pack are kept unless -Refresh is passed, and domains
    that left the catalog are dropped. Entries are stored uncompressed, sorted
    and stamped with a fixed date, so the same icons always give the same file.

    Run it after adding apps to the catalog, then run
    tools\Sync-LauncherManifest.ps1 so the launcher pins the new hash.
#>
param(
    [string]$CatalogPath = (Join-Path $PSScriptRoot "..\catalog\winget.json"),
    [string]$OutputPath = (Join-Path $PSScriptRoot "..\catalog\icons.zip"),
    [string]$UiModulePath = (Join-Path $PSScriptRoot "..\src\Wingetter.Ui.ps1"),
    [switch]$Refresh
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.IO.Compression

# Load the download and pack functions by name, the way the startup icon
# loader does, so the pack passes exactly the checks the app applies.
$moduleText = [System.IO.File]::ReadAllText((Resolve-Path -LiteralPath $UiModulePath).Path)
$tokens = $null
$parseErrors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseInput($moduleText, [ref]$tokens, [ref]$parseErrors)
foreach ($functionName in @("Resolve-WingetterIconUri", "Read-WingetterIconBytes", "Save-WingetterIconDownload", "Read-WingetterIconPack")) {
    $definition = $ast.Find({ param($node) $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq $functionName }, $true)
    if ($null -eq $definition) { throw "Could not find $functionName in $UiModulePath." }
    . ([scriptblock]::Create($definition.Extent.Text))
}

$catalogFullPath = (Resolve-Path -LiteralPath $CatalogPath).Path
$catalog = [System.IO.File]::ReadAllText($catalogFullPath) | ConvertFrom-Json
$domainSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
$skippedDomains = New-Object System.Collections.Generic.List[string]
foreach ($category in @($catalog.categories)) {
    foreach ($app in @($category.apps)) {
        $domainProperty = $app.PSObject.Properties["iconDomain"]
        if ($null -eq $domainProperty -or [string]::IsNullOrWhiteSpace([string]$domainProperty.Value)) { continue }
        $domain = ([string]$domainProperty.Value).Trim().ToLowerInvariant()
        if ($domain -notmatch '^[a-z0-9][a-z0-9.-]*\.[a-z]{2,}$') {
            $skippedDomains.Add($domain)
            continue
        }
        [void]$domainSet.Add($domain)
    }
}
[string[]]$domains = @($domainSet)
[Array]::Sort($domains, [System.StringComparer]::Ordinal)

$outputFullPath = [System.IO.Path]::GetFullPath($OutputPath)
$existing = @{}
if (-not $Refresh -and (Test-Path -LiteralPath $outputFullPath)) {
    $existing = Read-WingetterIconPack -Bytes ([System.IO.File]::ReadAllBytes($outputFullPath))
}

$icons = @{}
$kept = 0
$fetched = 0
$failed = New-Object System.Collections.Generic.List[string]
$tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("wingetter-iconpack-" + [Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
try {
    foreach ($domain in $domains) {
        if ($existing.ContainsKey($domain)) {
            $icons[$domain] = $existing[$domain]
            $kept++
            continue
        }
        $iconPath = Join-Path $tempDir "$domain.png"
        try {
            Save-WingetterIconDownload -Url "https://www.google.com/s2/favicons?sz=32&domain=$domain" -Path $iconPath -TimeoutMs 15000
            $icons[$domain] = [System.IO.File]::ReadAllBytes($iconPath)
            $fetched++
        } catch {
            $failed.Add("$domain ($($_.Exception.Message))")
        }
    }
} finally {
    Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
}

[string[]]$entryNames = @($icons.Keys)
[Array]::Sort($entryNames, [System.StringComparer]::Ordinal)
$fixedTime = [DateTimeOffset]::new(2026, 1, 1, 0, 0, 0, [TimeSpan]::Zero)
$stagePath = "$outputFullPath.partial"
$fileStream = [System.IO.File]::Open($stagePath, [System.IO.FileMode]::Create, [System.IO.FileAccess]::ReadWrite)
try {
    $zip = New-Object System.IO.Compression.ZipArchive($fileStream, [System.IO.Compression.ZipArchiveMode]::Create, $true)
    try {
        foreach ($domain in $entryNames) {
            $bytes = [byte[]]$icons[$domain]
            $entry = $zip.CreateEntry("$domain.png", [System.IO.Compression.CompressionLevel]::NoCompression)
            $entry.LastWriteTime = $fixedTime
            $entryStream = $entry.Open()
            try { $entryStream.Write($bytes, 0, $bytes.Length) } finally { $entryStream.Dispose() }
        }
    } finally {
        $zip.Dispose()
    }
} finally {
    $fileStream.Dispose()
}
Move-Item -LiteralPath $stagePath -Destination $outputFullPath -Force

$sizeKb = [math]::Round((Get-Item -LiteralPath $outputFullPath).Length / 1KB)
Write-Host "Icon pack: $($entryNames.Count) of $($domains.Count) catalog domains ($kept kept, $fetched fetched), $sizeKb KB at $outputFullPath."
if ($failed.Count -gt 0) {
    Write-Host "No icon for $($failed.Count) domain(s); those apps keep their letter icon:" -ForegroundColor Yellow
    foreach ($line in $failed) { Write-Host "  $line" -ForegroundColor Yellow }
}
if ($skippedDomains.Count -gt 0) {
    Write-Host "Skipped $($skippedDomains.Count) iconDomain value(s) that aren't plain domains: $($skippedDomains -join ', ')" -ForegroundColor Yellow
}
