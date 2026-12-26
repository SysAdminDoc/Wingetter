<#
.SYNOPSIS
    Builds catalog\icons.zip, the app icons that ship with Wingetter.
.DESCRIPTION
    Fetches one 32 px favicon per catalog iconDomain through the app's own
    checked download path (HTTPS, Google's favicon hosts only, 256 KB cap, the
    bytes must decode as an image) and stores each as <domain>.png. An icon
    drawn only in white gets a dark rounded tile behind it, so it still shows
    on the light theme's white rows.

    When Google has no icon for a domain, the site itself is asked instead:
    the icon and apple-touch-icon links on its home page, then /favicon.ico,
    over HTTPS only. The frame nearest 32 px is scaled to a 32 px PNG. This
    happens here at build time only. The app never contacts these sites.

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

function ConvertFrom-IconBytes {
    param([byte[]]$Bytes)
    $iconStream = New-Object System.IO.MemoryStream (, $Bytes)
    try {
        $decoder = [System.Windows.Media.Imaging.BitmapDecoder]::Create($iconStream, [System.Windows.Media.Imaging.BitmapCreateOptions]::PreservePixelFormat, [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad)
        return $decoder.Frames[0]
    } finally {
        $iconStream.Dispose()
    }
}

function Test-WhiteSilhouetteIcon {
    # True when every opaque pixel is near white, like Signal's favicon. Those
    # vanish on the light theme's white rows.
    param([System.Windows.Media.Imaging.BitmapSource]$Bitmap)
    $converted = New-Object System.Windows.Media.Imaging.FormatConvertedBitmap($Bitmap, [System.Windows.Media.PixelFormats]::Bgra32, $null, 0)
    $stride = $converted.PixelWidth * 4
    $pixels = New-Object byte[] ($stride * $converted.PixelHeight)
    $converted.CopyPixels($pixels, $stride, 0)
    $opaque = 0
    for ($i = 0; $i -lt $pixels.Length; $i += 4) {
        if ($pixels[$i + 3] -lt 128) { continue }
        if ($pixels[$i] -lt 230 -or $pixels[$i + 1] -lt 230 -or $pixels[$i + 2] -lt 230) { return $false }
        $opaque++
    }
    return ($opaque -gt 0)
}

function ConvertTo-TiledIconBytes {
    # Draws the icon on a dark slate rounded tile at its own pixel size, so it
    # reads on both themes. The tiled result isn't all white, so a rerun keeps it.
    param([System.Windows.Media.Imaging.BitmapSource]$Bitmap)
    $width = $Bitmap.PixelWidth
    $height = $Bitmap.PixelHeight
    $visual = New-Object System.Windows.Media.DrawingVisual
    $context = $visual.RenderOpen()
    try {
        $tileBrush = New-Object System.Windows.Media.SolidColorBrush ([System.Windows.Media.Color]::FromRgb(0x33, 0x41, 0x55))
        $radius = [math]::Round($width * 0.1875)
        $context.DrawRoundedRectangle($tileBrush, $null, [System.Windows.Rect]::new(0, 0, $width, $height), $radius, $radius)
        $inset = [math]::Round($width * 0.15)
        $context.DrawImage($Bitmap, [System.Windows.Rect]::new($inset, $inset, $width - 2 * $inset, $height - 2 * $inset))
    } finally {
        $context.Close()
    }
    $target = New-Object System.Windows.Media.Imaging.RenderTargetBitmap($width, $height, 96, 96, [System.Windows.Media.PixelFormats]::Pbgra32)
    $target.Render($visual)
    $encoder = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
    $encoder.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($target))
    $pngStream = New-Object System.IO.MemoryStream
    try {
        $encoder.Save($pngStream)
        return , $pngStream.ToArray()
    } finally {
        $pngStream.Dispose()
    }
}

function Invoke-IconSiteRequest {
    # GET over HTTPS, following redirects by hand so every hop stays on HTTPS.
    # -Truncate keeps the first $MaxBytes of a longer body (a page's head is at
    # the top); otherwise a longer body throws.
    param([string]$Url, [int]$MaxBytes, [switch]$Truncate, [int]$TimeoutMs = 15000)

    $uri = [System.Uri]::new($Url)
    for ($hop = 0; $hop -lt 6; $hop++) {
        if ($uri.Scheme -ne "https") { throw "$uri is not HTTPS." }
        $request = [System.Net.HttpWebRequest][System.Net.WebRequest]::Create($uri)
        $request.AllowAutoRedirect = $false
        $request.Timeout = $TimeoutMs
        $request.ReadWriteTimeout = $TimeoutMs
        $request.UserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0 Safari/537.36"
        $request.Accept = "text/html,image/png,image/x-icon,image/*;q=0.8,*/*;q=0.5"
        $request.AutomaticDecompression = [System.Net.DecompressionMethods]::GZip -bor [System.Net.DecompressionMethods]::Deflate
        # Some sites set a cookie and redirect back to themselves until it's sent.
        $request.CookieContainer = $SiteCookies
        $response = $null
        try {
            try {
                $response = $request.GetResponse()
            } catch [System.Net.WebException] {
                if ($_.Exception.Response) { throw "HTTP $([int]$_.Exception.Response.StatusCode)" }
                throw $_.Exception.Message
            }
            $statusCode = [int]$response.StatusCode
            if ($statusCode -ge 300 -and $statusCode -lt 400) {
                $location = [string]$response.Headers["Location"]
                if ([string]::IsNullOrWhiteSpace($location)) { throw "Redirect had no target." }
                $uri = [System.Uri]::new($uri, $location)
                continue
            }
            if ($statusCode -ne 200) { throw "HTTP $statusCode" }
            if (-not $Truncate -and $response.ContentLength -gt $MaxBytes) { throw "Larger than $MaxBytes bytes." }
            $bodyStream = $response.GetResponseStream()
            $memory = New-Object System.IO.MemoryStream
            try {
                $buffer = New-Object byte[] 8192
                while (($read = $bodyStream.Read($buffer, 0, $buffer.Length)) -gt 0) {
                    if (($memory.Length + $read) -gt $MaxBytes) {
                        if ($Truncate) { break }
                        throw "Larger than $MaxBytes bytes."
                    }
                    $memory.Write($buffer, 0, $read)
                }
                return @{ Bytes = $memory.ToArray(); Uri = $uri }
            } finally {
                $memory.Dispose()
                $bodyStream.Dispose()
            }
        } finally {
            if ($response) { $response.Dispose() }
        }
    }
    throw "Redirected too many times."
}

function Get-HtmlAttributeValue {
    param([string]$Tag, [string]$Name)
    $attributeMatch = [regex]::Match($Tag, "(?<![\w-])$Name\s*=\s*(?:""(?<v>[^""]*)""|'(?<v>[^']*)'|(?<v>[^\s""'>]+))", [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    if (-not $attributeMatch.Success) { return "" }
    return [System.Net.WebUtility]::HtmlDecode($attributeMatch.Groups["v"].Value).Trim()
}

function Get-SiteIconLinks {
    # The page's icon and apple-touch-icon links, nearest 32 px and up first,
    # then links with no size, then smaller ones. SVG is left out (WPF can't
    # decode it).
    param([string]$Html, [System.Uri]$BaseUri)

    $links = New-Object System.Collections.Generic.List[object]
    foreach ($tagMatch in [regex]::Matches($Html, '<link\b[^>]*>', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)) {
        $tag = $tagMatch.Value
        [string[]]$relWords = @((Get-HtmlAttributeValue -Tag $tag -Name "rel").ToLowerInvariant() -split '\s+')
        $isTouchIcon = ($relWords -contains "apple-touch-icon") -or ($relWords -contains "apple-touch-icon-precomposed")
        if (-not $isTouchIcon -and $relWords -notcontains "icon") { continue }
        $href = Get-HtmlAttributeValue -Tag $tag -Name "href"
        if ([string]::IsNullOrWhiteSpace($href) -or $href -match '^data:' -or $href -match '\.svg($|[?#])') { continue }
        if ((Get-HtmlAttributeValue -Tag $tag -Name "type") -match 'svg') { continue }
        $size = 0
        foreach ($sizeMatch in [regex]::Matches((Get-HtmlAttributeValue -Tag $tag -Name "sizes"), '(\d+)[xX]\d+')) {
            $size = [math]::Max($size, [int]$sizeMatch.Groups[1].Value)
        }
        if ($size -eq 0 -and $isTouchIcon) { $size = 180 }
        $linkUri = $null
        if (-not [System.Uri]::TryCreate($BaseUri, $href, [ref]$linkUri)) { continue }
        $rank = if ($size -ge 32) { $size } elseif ($size -eq 0) { 100000 } else { 200000 - $size }
        $links.Add([pscustomobject]@{ Uri = $linkUri; Rank = $rank; Order = $links.Count })
    }
    return , @($links | Sort-Object Rank, Order | ForEach-Object { $_.Uri })
}

function Get-IcoDibFrames {
    # Decodes the uncompressed 24 and 32 bit frames of an .ico by hand. WIC
    # draws a 24 bit frame's masked pixels black (Vim's) or returns the frame
    # empty (VeraCrypt's). PNG frames are left to WIC.
    param([byte[]]$Bytes)

    $dibFrames = New-Object System.Collections.Generic.List[object]
    if ($Bytes.Length -lt 6 -or [BitConverter]::ToUInt16($Bytes, 0) -ne 0 -or [BitConverter]::ToUInt16($Bytes, 2) -ne 1) { return , $dibFrames.ToArray() }
    $entryCount = [BitConverter]::ToUInt16($Bytes, 4)
    for ($n = 0; $n -lt $entryCount; $n++) {
        $directory = 6 + 16 * $n
        if ($directory + 16 -gt $Bytes.Length) { break }
        $offset = [int][BitConverter]::ToUInt32($Bytes, $directory + 12)
        if ($offset + 40 -gt $Bytes.Length -or [BitConverter]::ToInt32($Bytes, $offset) -ne 40) { continue }
        $width = [BitConverter]::ToInt32($Bytes, $offset + 4)
        $height = [int]([math]::Abs([BitConverter]::ToInt32($Bytes, $offset + 8)) / 2)
        $bitCount = [BitConverter]::ToUInt16($Bytes, $offset + 14)
        if (($bitCount -ne 24 -and $bitCount -ne 32) -or [BitConverter]::ToUInt32($Bytes, $offset + 16) -ne 0) { continue }
        if ($width -lt 1 -or $width -gt 256 -or $height -lt 1 -or $height -gt 256) { continue }
        $colorStride = [int](([math]::Floor(($width * $bitCount + 31) / 32)) * 4)
        $maskStride = [int](([math]::Floor(($width + 31) / 32)) * 4)
        $colorStart = $offset + 40
        $maskStart = $colorStart + $colorStride * $height
        if ($maskStart + $maskStride * $height -gt $Bytes.Length) { continue }
        $bytesPerPixel = [int]($bitCount / 8)
        # A 32 bit frame with no alpha at all relies on the mask, like a 24 bit one.
        $useMask = $true
        if ($bitCount -eq 32) {
            for ($i = $colorStart + 3; $i -lt $maskStart; $i += 4) {
                if ($Bytes[$i] -ne 0) { $useMask = $false; break }
            }
        }
        $pixels = New-Object byte[] ($width * $height * 4)
        $hiddenCount = 0
        for ($y = 0; $y -lt $height; $y++) {
            $sourceRow = $height - 1 - $y
            for ($x = 0; $x -lt $width; $x++) {
                $from = $colorStart + $sourceRow * $colorStride + $x * $bytesPerPixel
                $to = ($y * $width + $x) * 4
                $pixels[$to] = $Bytes[$from]
                $pixels[$to + 1] = $Bytes[$from + 1]
                $pixels[$to + 2] = $Bytes[$from + 2]
                if ($useMask) {
                    $maskBit = ($Bytes[$maskStart + $sourceRow * $maskStride + [math]::Floor($x / 8)] -shr (7 - ($x % 8))) -band 1
                    $pixels[$to + 3] = [byte](255 * (1 - $maskBit))
                    $hiddenCount += $maskBit
                } else {
                    $pixels[$to + 3] = $Bytes[$from + 3]
                }
            }
        }
        # A mask that hides every pixel (VeraCrypt's does) is ignored, the way
        # browsers show such an icon: the frame is drawn opaque.
        if ($useMask -and $hiddenCount -eq $width * $height) {
            for ($i = 3; $i -lt $pixels.Length; $i += 4) { $pixels[$i] = 255 }
        }
        $dibFrames.Add([System.Windows.Media.Imaging.BitmapSource]::Create($width, $height, 96, 96, [System.Windows.Media.PixelFormats]::Bgra32, $null, $pixels, $width * 4))
    }
    return , $dibFrames.ToArray()
}

function ConvertTo-PackIconBytes {
    # Decodes an icon and draws a frame centered on a 32 px transparent PNG.
    # Frames are tried nearest 32 px first (the smallest at or above it, then
    # smaller ones), and one that renders with almost nothing visible is
    # passed over. Frames under 16 px are never used.
    param([byte[]]$Bytes)

    $decodedFrames = @()
    $iconStream = New-Object System.IO.MemoryStream (, $Bytes)
    try {
        $decoder = [System.Windows.Media.Imaging.BitmapDecoder]::Create($iconStream, [System.Windows.Media.Imaging.BitmapCreateOptions]::None, [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad)
        $decodedFrames = @($decoder.Frames)
    } catch {
        $decodedFrames = @()
    } finally {
        $iconStream.Dispose()
    }
    # At the same size a hand-decoded .ico frame goes before WIC's copy of it,
    # since WIC gets 24 bit frames wrong.
    $candidates = New-Object System.Collections.Generic.List[object]
    foreach ($frame in (Get-IcoDibFrames -Bytes $Bytes)) { $candidates.Add([pscustomobject]@{ Frame = $frame; Width = $frame.PixelWidth; Order = $candidates.Count }) }
    foreach ($frame in $decodedFrames) { $candidates.Add([pscustomobject]@{ Frame = $frame; Width = $frame.PixelWidth; Order = $candidates.Count }) }
    $usable = @($candidates | Where-Object { $_.Width -ge 16 })
    $ordered = @($usable | Where-Object { $_.Width -ge 32 } | Sort-Object Width, Order) + @($usable | Where-Object { $_.Width -lt 32 } | Sort-Object @{ Expression = "Width"; Descending = $true }, @{ Expression = "Order"; Descending = $false })
    foreach ($candidate in $ordered) {
        $png = ConvertTo-Icon32Png -Source $candidate.Frame
        if ($null -ne $png) { return , $png }
    }
    if ($candidates.Count -eq 0) { throw "Not an image WPF can read." }
    throw "No frame of 16 px or more with anything visible."
}

function ConvertTo-Icon32Png {
    # Draws $Source centered on a 32 px transparent square and returns the PNG,
    # or $null when fewer than 20 of its pixels are visible.
    param([System.Windows.Media.Imaging.BitmapSource]$Source)

    $visual = New-Object System.Windows.Media.DrawingVisual
    [System.Windows.Media.RenderOptions]::SetBitmapScalingMode($visual, [System.Windows.Media.BitmapScalingMode]::HighQuality)
    $context = $visual.RenderOpen()
    try {
        $scale = 32.0 / [math]::Max($Source.PixelWidth, $Source.PixelHeight)
        $drawWidth = $Source.PixelWidth * $scale
        $drawHeight = $Source.PixelHeight * $scale
        $context.DrawImage($Source, [System.Windows.Rect]::new((32 - $drawWidth) / 2, (32 - $drawHeight) / 2, $drawWidth, $drawHeight))
    } finally {
        $context.Close()
    }
    $target = New-Object System.Windows.Media.Imaging.RenderTargetBitmap(32, 32, 96, 96, [System.Windows.Media.PixelFormats]::Pbgra32)
    $target.Render($visual)
    $rendered = New-Object byte[] (32 * 32 * 4)
    $target.CopyPixels($rendered, 32 * 4, 0)
    $visible = 0
    for ($i = 3; $i -lt $rendered.Length; $i += 4) {
        if ($rendered[$i] -ge 128) { $visible++ }
    }
    if ($visible -lt 20) { return $null }
    $encoder = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
    $encoder.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($target))
    $pngStream = New-Object System.IO.MemoryStream
    try {
        $encoder.Save($pngStream)
        return , $pngStream.ToArray()
    } finally {
        $pngStream.Dispose()
    }
}

function Get-SiteIcon {
    # Tries each page's icon links, then its /favicon.ico. The pages are the
    # domain's home page and its www. host, and for a github.io domain first
    # the project page named by the app's WinGet ID (hluk.CopyQ is at
    # hluk.github.io/CopyQ/). Returns the 32 px PNG and the address it came
    # from, or throws with every attempt's reason.
    param([string]$Domain, [string[]]$WingetIds = @())

    $pages = New-Object System.Collections.Generic.List[string]
    if ($Domain -like "*.github.io") {
        foreach ($wingetId in $WingetIds) {
            $idParts = $wingetId -split '\.', 2
            if ($idParts.Count -eq 2 -and $idParts[1] -match '^[A-Za-z0-9._-]+$') { $pages.Add("https://$Domain/$($idParts[1])/") }
        }
    }
    $pages.Add("https://$Domain/")
    # www. only for a registrable domain (vim.org, example.co.uk), not a host
    # under someone else's domain like a github.io page.
    if ($Domain -match '^[^.]+\.[a-z]+$' -or $Domain -match '^[^.]+\.(co|com|org|net|ac|gov)\.[a-z]{2}$') { $pages.Add("https://www.$Domain/") }

    $attempts = New-Object System.Collections.Generic.List[string]
    $candidates = New-Object System.Collections.Generic.List[System.Uri]
    foreach ($pageUrl in $pages) {
        $pageUri = [System.Uri]::new($pageUrl)
        try {
            $page = Invoke-IconSiteRequest -Url $pageUrl -MaxBytes 1048576 -Truncate
            $pageUri = $page.Uri
            foreach ($linkUri in (Get-SiteIconLinks -Html ([System.Text.Encoding]::UTF8.GetString($page.Bytes)) -BaseUri $pageUri)) { $candidates.Add($linkUri) }
        } catch {
            $attempts.Add("${pageUrl}: $($_.Exception.Message)")
        }
        $candidates.Add([System.Uri]::new($pageUri, "/favicon.ico"))
    }

    $tried = New-Object 'System.Collections.Generic.HashSet[string]'
    foreach ($candidate in $candidates) {
        if (-not $tried.Add($candidate.AbsoluteUri)) { continue }
        try {
            $download = Invoke-IconSiteRequest -Url $candidate.AbsoluteUri -MaxBytes 524288
            return @{ Bytes = (ConvertTo-PackIconBytes -Bytes $download.Bytes); Uri = $download.Uri }
        } catch {
            $attempts.Add("$($candidate.AbsoluteUri): $($_.Exception.Message)")
        }
    }
    throw ($attempts -join "; ")
}

$SiteCookies = New-Object System.Net.CookieContainer
$protocols = [System.Net.ServicePointManager]::SecurityProtocol -bor [System.Net.SecurityProtocolType]::Tls12
if ([Enum]::GetNames([System.Net.SecurityProtocolType]) -contains "Tls13") { $protocols = $protocols -bor [System.Net.SecurityProtocolType]::Tls13 }
[System.Net.ServicePointManager]::SecurityProtocol = $protocols

$catalogFullPath = (Resolve-Path -LiteralPath $CatalogPath).Path
$catalog = [System.IO.File]::ReadAllText($catalogFullPath) | ConvertFrom-Json
$domainSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
$skippedDomains = New-Object System.Collections.Generic.List[string]
$domainWingetIds = @{}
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
        if (-not $domainWingetIds.ContainsKey($domain)) { $domainWingetIds[$domain] = New-Object System.Collections.Generic.List[string] }
        $domainWingetIds[$domain].Add([string]$app.wingetId)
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
$fromSites = New-Object System.Collections.Generic.List[string]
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
            $googleError = $_.Exception.Message -replace '^Exception calling "\w+" with "\d+" argument\(s\): "(.*)"$', '$1'
            try {
                $siteIcon = Get-SiteIcon -Domain $domain -WingetIds $domainWingetIds[$domain].ToArray()
                $icons[$domain] = $siteIcon.Bytes
                $fromSites.Add("$domain from $($siteIcon.Uri.AbsoluteUri)")
            } catch {
                $failed.Add("$domain (Google: $googleError; site: $($_.Exception.Message))")
            }
        }
    }
} finally {
    Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
}

[string[]]$entryNames = @($icons.Keys)
[Array]::Sort($entryNames, [System.StringComparer]::Ordinal)

$tiled = New-Object System.Collections.Generic.List[string]
foreach ($domain in $entryNames) {
    $bitmap = ConvertFrom-IconBytes -Bytes ([byte[]]$icons[$domain])
    if (Test-WhiteSilhouetteIcon -Bitmap $bitmap) {
        $icons[$domain] = ConvertTo-TiledIconBytes -Bitmap $bitmap
        $tiled.Add($domain)
    }
}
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
Write-Host "Icon pack: $($entryNames.Count) of $($domains.Count) catalog domains ($kept kept, $fetched from Google, $($fromSites.Count) from the sites themselves), $sizeKb KB at $outputFullPath."
foreach ($line in $fromSites) { Write-Host "  $line" }
if ($tiled.Count -gt 0) {
    Write-Host "Put $($tiled.Count) all-white icon(s) on a dark tile so they show on the light theme: $($tiled -join ', ')"
}
if ($failed.Count -gt 0) {
    Write-Host "No icon for $($failed.Count) domain(s); those apps keep their letter icon:" -ForegroundColor Yellow
    foreach ($line in $failed) { Write-Host "  $line" -ForegroundColor Yellow }
}
if ($skippedDomains.Count -gt 0) {
    Write-Host "Skipped $($skippedDomains.Count) iconDomain value(s) that aren't plain domains: $($skippedDomains -join ', ')" -ForegroundColor Yellow
}
