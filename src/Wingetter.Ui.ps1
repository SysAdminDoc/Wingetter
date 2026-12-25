# ============================================================================
# SPLASH SCREEN (pure code - no XAML FindName issues)
# ============================================================================
function Show-Splash {
    $bc = New-Object System.Windows.Media.BrushConverter

    $win = New-Object System.Windows.Window
    $win.WindowStyle = [System.Windows.WindowStyle]::None
    $win.AllowsTransparency = $true
    $win.Background = [System.Windows.Media.Brushes]::Transparent
    $win.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterScreen
    $win.Width = 540; $win.Height = 300
    $win.Topmost = $true; $win.ShowInTaskbar = $false
    $win.ResizeMode = [System.Windows.ResizeMode]::NoResize

    # Outer border with shadow
    $outer = New-Object System.Windows.Controls.Border
    $outer.Background = $bc.ConvertFromString("#08131f")
    $outer.CornerRadius = [System.Windows.CornerRadius]::new(12)
    $outer.BorderBrush = $bc.ConvertFromString("#24374a")
    $outer.BorderThickness = [System.Windows.Thickness]::new(1.5, 1.5, 1.5, 1.5)
    $shadow = New-Object System.Windows.Media.Effects.DropShadowEffect
    $shadow.BlurRadius = 30; $shadow.Opacity = 0.5; $shadow.ShadowDepth = 0
    $outer.Effect = $shadow

    $grid = New-Object System.Windows.Controls.Grid
    $outer.Child = $grid

    # Top gradient accent line
    $accentLine = New-Object System.Windows.Controls.Border
    $accentLine.Height = 3
    $accentLine.VerticalAlignment = [System.Windows.VerticalAlignment]::Top
    $accentLine.CornerRadius = [System.Windows.CornerRadius]::new(12, 12, 0, 0)
    $grad = New-Object System.Windows.Media.LinearGradientBrush
    $grad.StartPoint = [System.Windows.Point]::new(0, 0)
    $grad.EndPoint = [System.Windows.Point]::new(1, 0)
    $grad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString("#3da4ff"), 0)))
    $grad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString("#7dd3fc"), 0.55)))
    $grad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString("#22c55e"), 1)))
    $accentLine.Background = $grad
    [void]$grid.Children.Add($accentLine)

    # Center stack
    $stack = New-Object System.Windows.Controls.StackPanel
    $stack.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
    $stack.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Center

    # Title "Wingetter" with gradient
    $title = New-Object System.Windows.Controls.TextBlock
    $title.Text = "Wingetter"
    $title.FontSize = 46; $title.FontWeight = [System.Windows.FontWeights]::Bold
    $title.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Center
    $title.Margin = [System.Windows.Thickness]::new(0, 0, 0, 2)
    $titleGrad = New-Object System.Windows.Media.LinearGradientBrush
    $titleGrad.StartPoint = [System.Windows.Point]::new(0, 0)
    $titleGrad.EndPoint = [System.Windows.Point]::new(1, 0)
    $titleGrad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString("#8cd2ff"), 0)))
    $titleGrad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString("#d3f1ff"), 1)))
    $title.Foreground = $titleGrad
    [void]$stack.Children.Add($title)

    # Version
    $ver = New-Object System.Windows.Controls.TextBlock
    $ver.Text = "v$Script:WingetterVersion"; $ver.FontSize = 12
    $ver.Foreground = $bc.ConvertFromString("#7a90a6")
    $ver.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Center
    $ver.Margin = [System.Windows.Thickness]::new(0, 0, 0, 24)
    [void]$stack.Children.Add($ver)

    # Status text
    $statusTb = New-Object System.Windows.Controls.TextBlock
    $statusTb.Text = "Initializing..."
    $statusTb.FontSize = 13
    $statusTb.Foreground = $bc.ConvertFromString("#9db0c2")
    $statusTb.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Center
    $statusTb.Margin = [System.Windows.Thickness]::new(0, 0, 0, 14)
    [void]$stack.Children.Add($statusTb)

    # Progress bar container
    $barBg = New-Object System.Windows.Controls.Border
    $barBg.Background = $bc.ConvertFromString("#132132")
    $barBg.CornerRadius = [System.Windows.CornerRadius]::new(4)
    $barBg.Height = 6; $barBg.Width = 340
    $barBg.Margin = [System.Windows.Thickness]::new(0, 0, 0, 10)

    # Progress bar fill
    $barFill = New-Object System.Windows.Controls.Border
    $barFill.CornerRadius = [System.Windows.CornerRadius]::new(4)
    $barFill.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Left
    $barFill.Width = 0; $barFill.Height = 6
    $barGrad = New-Object System.Windows.Media.LinearGradientBrush
    $barGrad.StartPoint = [System.Windows.Point]::new(0, 0)
    $barGrad.EndPoint = [System.Windows.Point]::new(1, 0)
    $barGrad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString("#3da4ff"), 0)))
    $barGrad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString("#34d399"), 1)))
    $barFill.Background = $barGrad
    $barBg.Child = $barFill
    [void]$stack.Children.Add($barBg)

    # Percent text
    $pctTb = New-Object System.Windows.Controls.TextBlock
    $pctTb.Text = ""; $pctTb.FontSize = 11
    $pctTb.Foreground = $bc.ConvertFromString("#7a90a6")
    $pctTb.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Center
    [void]$stack.Children.Add($pctTb)

    [void]$grid.Children.Add($stack)
    $win.Content = $outer

    return @{
        Window  = $win
        Status  = $statusTb
        Bar     = $barFill
        Pct     = $pctTb
    }
}

function Update-Splash {
    param($Splash, [string]$Text, [int]$Percent)
    if ($null -eq $Splash -or $null -eq $Splash.Status) { return }
    $Splash.Status.Text = $Text
    $Splash.Bar.Width = [math]::Round(340 * ($Percent / 100))
    $Splash.Pct.Text = "$Percent%"
    [System.Windows.Threading.Dispatcher]::CurrentDispatcher.Invoke(
        [System.Windows.Threading.DispatcherPriority]::Background,
        [Action]{ }
    )
}

# ============================================================================
# ICON CACHE SETUP
# ============================================================================

$Script:IconCacheDir = "$env:TEMP\WingetterIcons"
if (!(Test-Path $Script:IconCacheDir)) { New-Item -ItemType Directory -Path $Script:IconCacheDir -Force | Out-Null }

function Test-WingetterIconCacheFresh {
    param([string]$Path, [int]$TtlDays = 30)

    if (!(Test-Path -LiteralPath $Path)) { return $false }
    try {
        $file = Get-Item -LiteralPath $Path -ErrorAction Stop
        if ($file.Length -le 100) { return $false }
        if ($TtlDays -le 0) { return $true }
        return ($file.LastWriteTimeUtc -ge (Get-Date).ToUniversalTime().AddDays(-1 * $TtlDays))
    } catch {
        return $false
    }
}

# Every icon download goes through the three functions below. The startup icon
# loader copies them into its worker runspaces by name (see
# $Script:WingetterIconDownloadFunctions), so they must not call anything else
# in this module or read script-scope variables.
$Script:WingetterIconDownloadFunctions = @("Resolve-WingetterIconUri", "Read-WingetterIconBytes", "Save-WingetterIconDownload")

function Resolve-WingetterIconUri {
    # Returns the URL as a System.Uri, or throws. Icons come from Google's
    # favicon service, which answers on www.google.com and redirects to a
    # t<n>.gstatic.com host. Nothing else is contacted.
    param([string]$Url)

    if ([string]::IsNullOrWhiteSpace($Url)) { throw "Icon URL is empty." }
    $uri = $null
    if (-not [System.Uri]::TryCreate($Url, [System.UriKind]::Absolute, [ref]$uri)) { throw "Invalid icon URL." }
    if ($uri.Scheme -ne "https") { throw "Icon URL must use HTTPS." }
    if ($uri.Host -notmatch '^(www\.google\.com|t[0-9]\.gstatic\.com)$') { throw "Icon host '$($uri.Host)' is not a favicon host Wingetter uses." }
    return $uri
}

function Read-WingetterIconBytes {
    # Reads at most $MaxBytes from the stream and returns them only when they
    # decode as an image.
    param(
        [System.IO.Stream]$Stream,
        [long]$ContentLength = -1,
        [int]$MaxBytes = 262144
    )

    if ($ContentLength -gt $MaxBytes) { throw "Icon is larger than $MaxBytes bytes." }
    $memory = New-Object System.IO.MemoryStream
    try {
        $buffer = New-Object byte[] 8192
        while (($read = $Stream.Read($buffer, 0, $buffer.Length)) -gt 0) {
            if (($memory.Length + $read) -gt $MaxBytes) { throw "Icon is larger than $MaxBytes bytes." }
            $memory.Write($buffer, 0, $read)
        }
        $bytes = $memory.ToArray()
    } finally {
        $memory.Dispose()
    }

    $isImage = $false
    $decodeStream = New-Object System.IO.MemoryStream (, $bytes)
    try {
        $decoder = [System.Windows.Media.Imaging.BitmapDecoder]::Create(
            $decodeStream,
            [System.Windows.Media.Imaging.BitmapCreateOptions]::None,
            [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad)
        $isImage = ($decoder.Frames.Count -gt 0 -and $decoder.Frames[0].PixelWidth -gt 0)
    } catch {
        $isImage = $false
    } finally {
        $decodeStream.Dispose()
    }
    if (-not $isImage) { throw "Icon download is not an image." }
    return , $bytes
}

function Save-WingetterIconDownload {
    # Downloads one icon to $Path. Redirects are followed by hand so each hop
    # passes Resolve-WingetterIconUri, and the file is written only after the
    # size and image checks pass.
    param([string]$Url, [string]$Path, [int]$TimeoutMs = 2500, [int]$MaxBytes = 262144)

    $nextUrl = $Url
    for ($hop = 0; $hop -lt 4; $hop++) {
        $uri = Resolve-WingetterIconUri -Url $nextUrl
        $request = [System.Net.HttpWebRequest][System.Net.WebRequest]::Create($uri)
        $request.AllowAutoRedirect = $false
        $request.Timeout = $TimeoutMs
        $request.ReadWriteTimeout = $TimeoutMs
        $request.UserAgent = "Wingetter"
        $response = $null
        $inputStream = $null
        try {
            $response = $request.GetResponse()
            $statusCode = [int]$response.StatusCode
            if ($statusCode -ge 300 -and $statusCode -lt 400) {
                $location = [string]$response.Headers["Location"]
                if ([string]::IsNullOrWhiteSpace($location)) { throw "Icon redirect had no target." }
                $nextUrl = ([System.Uri]::new($uri, $location)).AbsoluteUri
                continue
            }
            if ($statusCode -ne 200) { throw "Icon download returned HTTP $statusCode." }
            $inputStream = $response.GetResponseStream()
            $bytes = Read-WingetterIconBytes -Stream $inputStream -ContentLength ([long]$response.ContentLength) -MaxBytes $MaxBytes
            [System.IO.File]::WriteAllBytes($Path, $bytes)
            return
        } finally {
            if ($inputStream) { $inputStream.Dispose() }
            if ($response) { $response.Dispose() }
        }
    }
    throw "Icon download was redirected too many times."
}

function Get-WingetterInstalledScanFailureText {
    # Status bar text for a failed installed-app scan. With a last good scan to
    # fall back on, it says how old the installed marks on screen are.
    param(
        [int]$InstalledCount,
        [bool]$IsStale,
        [string]$CacheScannedAtUtc = ""
    )

    if ($IsStale -and $InstalledCount -gt 0) {
        $scanTime = [DateTime]::MinValue
        $styles = [System.Globalization.DateTimeStyles]::AssumeUniversal -bor [System.Globalization.DateTimeStyles]::AdjustToUniversal
        $when = if ([DateTime]::TryParse($CacheScannedAtUtc, [System.Globalization.CultureInfo]::InvariantCulture, $styles, [ref]$scanTime)) {
            $scanTime.ToLocalTime().ToString("g")
        } else {
            "an earlier scan"
        }
        return "The installed-app scan failed. The $InstalledCount installed apps shown are from the scan of $when and may be out of date. The error is in the log."
    }
    return "The installed-app scan failed, so installed apps and updates can't be shown. The error is in the log."
}

function New-LetterIcon {
    param([string]$Letter, [string]$ColorHex)
    
    $dv = New-Object System.Windows.Media.DrawingVisual
    $dc = $dv.RenderOpen()
    
    $bgBrush = [System.Windows.Media.BrushConverter]::new().ConvertFromString($ColorHex)
    $dc.DrawRoundedRectangle($bgBrush, $null, [System.Windows.Rect]::new(0, 0, 20, 20), 4, 4)
    
    $ft = New-Object System.Windows.Media.FormattedText(
        $Letter.ToUpper(),
        [System.Globalization.CultureInfo]::InvariantCulture,
        [System.Windows.FlowDirection]::LeftToRight,
        (New-Object System.Windows.Media.Typeface("Segoe UI")),
        11,
        [System.Windows.Media.Brushes]::White,
        1.0
    )
    
    $x = (20 - $ft.Width) / 2
    $y = (20 - $ft.Height) / 2
    $dc.DrawText($ft, (New-Object System.Windows.Point($x, $y)))
    $dc.Close()
    
    $rtb = New-Object System.Windows.Media.Imaging.RenderTargetBitmap(20, 20, 96, 96, [System.Windows.Media.PixelFormats]::Pbgra32)
    $rtb.Render($dv)
    return $rtb
}

$Script:LetterColors = @("#e74c3c","#e67e22","#f1c40f","#2ecc71","#1abc9c","#3498db","#9b59b6","#e91e63","#00bcd4","#ff5722","#607d8b","#795548","#4caf50","#ff9800","#673ab7","#009688","#c0392b","#2980b9","#8e44ad","#27ae60","#d35400","#16a085","#2c3e50","#7f8c8d","#34495e","#1a237e")

function Get-LetterColor {
    param([string]$Name)
    $idx = 0
    foreach ($c in $Name.ToCharArray()) { $idx += [int]$c }
    return $Script:LetterColors[$idx % $Script:LetterColors.Count]
}

# ============================================================================
# THEME DEFINITIONS
# ============================================================================

$Script:Themes = @{
    Light = @{
        WindowBg = "#f1f4fa"; HeaderBg = "#11182a"; HeaderText = "#ffffff"; HeaderSubText = "#c4cde0"
        ToolbarBg = "#f8faff"; ToolbarBorder = "#a8b6ca"
        CategoryCardBg = "#ffffff"; CategoryCardBorder = "#8fa0b8"
        CategoryHeaderBg = "#f1f5fb"; CategoryHeaderBorder = "#a8b6ca"
        CategoryTitle = "#314aa8"; CategoryAllText = "#465b72"
        AppText = "#17243a"; AppSubtleText = "#50637a"; AppHoverBg = "#edf2fb"; AppSelectedBg = "#e2e9ff"
        FooterBg = "#f8faff"; FooterBorder = "#a8b6ca"; FooterText = "#465a70"
        StatusPillBg = "#edf2fa"; StatusPillText = "#25364e"; StatusPillBorder = "#8fa0b8"
        AccentPrimary = "#3f57c5"; AccentPrimaryHover = "#3047ad"
        ProgressBg = "#e4ecf4"; ProgressText = "#1c3246"
        SecBtnBg = "#f5f7fc"; SecBtnBorder = "#8fa0b8"; SecBtnText = "#22364d"
        CheckboxText = "#22384d"
        SearchBg = "#ffffff"; SearchBorder = "#899ab1"; SearchText = "#12243b"; SearchPlaceholder = "#5c6f86"; SearchFocus = "#3f57c5"
        CountBg = "#eef4fa"; CountText = "#1c3246"
        GroupBtnBg = "#eef4fa"; GroupBtnBorder = "#d2dde8"; GroupBtnText = "#22384d"
        ComboBg = "#ffffff"; ComboBorder = "#899ab1"; ComboPopupBg = "#ffffff"; ComboArrow = "#53677f"
        ComboItemHover = "#edf2fb"; ComboItemText = "#17243a"; ComboDisabledText = "#667a91"
        ScrollThumbBg = "#8fa2ba"; ScrollThumbHover = "#6f849f"
        DividerColor = "#a8b6ca"; CountBadgeBg = "#e8edf6"; CountBadgeText = "#465b72"
        ChkBorder = "#6f829b"; ChkBorderHover = "#3f57c5"; ChkMark = "#3f57c5"; ChkText = "#22364d"
        SearchIcon = "#53677f"; VersionText = "#c4cde0"
        SidebarBg = "#f6f8fc"; SidebarText = "#2e435a"; SidebarHover = "#e9eef8"; SidebarActive = "#dce5fb"
        SidebarBorder = "#9eacc0"; SidebarCountText = "#52667d"; SidebarSubtitle = "#52667d"
        LogBg = "#f8fbff"; LogBorder = "#dbe6f0"; LogSuccess = "#198754"; LogFail = "#dc3545"; LogSkip = "#b7791f"; LogText = "#1f3447"; LogEntryBg = "#ffffff"
        InstalledDot = "#1aa56b"; InstalledBadgeBg = "#e7f8ef"; InstalledBadgeText = "#167d53"
        PinBadgeBg = "#fef3cd"; PinBadgeBorder = "#e0c97a"; PinBadgeText = "#856404"
        UpdateBtnBg = "#944900"; UpdateBtnHover = "#753900"; BtnDisabledBg = "#9aa9bc"
        CollapseArrow = "#6e8296"
        EmptyStateBg = "#ffffff"; EmptyStateBorder = "#dbe6f0"; EmptyStateTitle = "#12263a"; EmptyStateText = "#60778b"
        SurfaceBg = "#f8faff"; SurfaceRaisedBg = "#ffffff"; SurfaceBorder = "#a8b6ca"
        PrimaryText = "#17243a"; SecondaryText = "#50637a"; AccentText = "#314aa8"
    }
    Dark = @{
        WindowBg = "#080b14"; HeaderBg = "#0b1020"; HeaderText = "#f8f9ff"; HeaderSubText = "#aeb9ce"
        ToolbarBg = "#0e1526"; ToolbarBorder = "#435572"
        CategoryCardBg = "#111a2d"; CategoryCardBorder = "#52688b"
        CategoryHeaderBg = "#16223a"; CategoryHeaderBorder = "#52688b"
        CategoryTitle = "#9db5ff"; CategoryAllText = "#b0bdd2"
        AppText = "#f1f4fb"; AppSubtleText = "#aebbd0"; AppHoverBg = "#192744"; AppSelectedBg = "#1d3058"
        FooterBg = "#0e1526"; FooterBorder = "#435572"; FooterText = "#aebbd0"
        StatusPillBg = "#151f35"; StatusPillText = "#dce4f4"; StatusPillBorder = "#52688b"
        AccentPrimary = "#4c63d2"; AccentPrimaryHover = "#3c51b7"
        ProgressBg = "#132132"; ProgressText = "#c8d8e8"
        SecBtnBg = "#151f35"; SecBtnBorder = "#52688b"; SecBtnText = "#e4eaf6"
        CheckboxText = "#dbe7f1"
        SearchBg = "#0a1020"; SearchBorder = "#52688b"; SearchText = "#f3f6fc"; SearchPlaceholder = "#9baac2"; SearchFocus = "#8ca6ff"
        CountBg = "#102133"; CountText = "#dce8f3"
        GroupBtnBg = "#102133"; GroupBtnBorder = "#23374c"; GroupBtnText = "#dbe7f1"
        ComboBg = "#0a1020"; ComboBorder = "#52688b"; ComboPopupBg = "#111a2d"; ComboArrow = "#a5b3c9"
        ComboItemHover = "#192744"; ComboItemText = "#edf1f9"; ComboDisabledText = "#8090aa"
        ScrollThumbBg = "#52688b"; ScrollThumbHover = "#6d86ad"
        DividerColor = "#435572"; CountBadgeBg = "#1a2741"; CountBadgeText = "#b6c2d6"
        ChkBorder = "#61799f"; ChkBorderHover = "#9db5ff"; ChkMark = "#9db5ff"; ChkText = "#edf1f9"
        SearchIcon = "#a5b3c9"; VersionText = "#aeb9ce"
        SidebarBg = "#0b1020"; SidebarText = "#c4cee0"; SidebarHover = "#17243e"; SidebarActive = "#20345f"
        SidebarBorder = "#435572"; SidebarCountText = "#9cabc2"; SidebarSubtitle = "#9cabc2"
        LogBg = "#071019"; LogBorder = "#1d2a3a"; LogSuccess = "#2dd58f"; LogFail = "#ff6b6b"; LogSkip = "#ffbf69"; LogText = "#dbe7f2"; LogEntryBg = "#0d1825"
        InstalledDot = "#1fd389"; InstalledBadgeBg = "#103526"; InstalledBadgeText = "#78ddb1"
        PinBadgeBg = "#3a2a10"; PinBadgeBorder = "#604315"; PinBadgeText = "#ffbf69"
        UpdateBtnBg = "#a95400"; UpdateBtnHover = "#834000"; BtnDisabledBg = "#4d5b71"
        CollapseArrow = "#6f879e"
        EmptyStateBg = "#0b1724"; EmptyStateBorder = "#1f3145"; EmptyStateTitle = "#f0f6fb"; EmptyStateText = "#90a4b8"
        SurfaceBg = "#0e1526"; SurfaceRaisedBg = "#111a2d"; SurfaceBorder = "#52688b"
        PrimaryText = "#f1f4fb"; SecondaryText = "#aebbd0"; AccentText = "#9db5ff"
    }
}

# ============================================================================
# MAIN GUI
# ============================================================================

function Get-WingetterLogStatusKind {
    # The colour family of a log row. "SUCCESS (restart needed)" is a plain
    # success; an upgrade that left the version unchanged is amber, like
    # UP TO DATE, because it may not have done anything.
    param([string]$Status)
    if ($Status -eq "SUCCESS (version unchanged)") { return "UP TO DATE" }
    if ($Status -like "SUCCESS (*") { return "SUCCESS" }
    return $Status
}

function Get-WingetterUiModuleDirectory {
    if (![string]::IsNullOrWhiteSpace($PSScriptRoot)) {
        $localModulePath = Join-Path $PSScriptRoot "Wingetter.WinGet.ps1"
        if (Test-Path -LiteralPath $localModulePath) { return $PSScriptRoot }
    }

    $root = Get-WingetterRootPath
    if (![string]::IsNullOrWhiteSpace($root)) {
        $sourcePath = Join-Path $root "src"
        if (Test-Path -LiteralPath (Join-Path $sourcePath "Wingetter.WinGet.ps1")) { return $sourcePath }

        $downloaded = @(Get-ChildItem -LiteralPath $root -Directory -Filter "src-*" -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTimeUtc -Descending |
            Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName "Wingetter.WinGet.ps1") } |
            Select-Object -First 1)
        if ($downloaded.Count -gt 0) { return [string]$downloaded[0].FullName }
    }

    $embeddedModules = Get-Variable -Name WingetterEmbeddedModuleFiles -ErrorAction SilentlyContinue
    if ($embeddedModules -and $embeddedModules.Value -is [System.Collections.IDictionary] -and $embeddedModules.Value.Count -gt 0) {
        return (Expand-WingetterEmbeddedModuleDirectory -Modules $embeddedModules.Value)
    }

    throw "Could not locate Wingetter module directory for background operation worker."
}

function Expand-WingetterEmbeddedModuleDirectory {
    # Wingetter.exe has no src\ folder beside it, but the background workers need
    # module files to dot-source. The bundle carries every module gzip-compressed,
    # so they're unpacked once per session into the user's temp folder, laid out
    # like the repo so Get-WingetterRootPath in a worker finds catalog\winget.json.
    param([System.Collections.IDictionary]$Modules)

    $cached = Get-Variable -Name WingetterExpandedModuleDirectory -Scope Script -ErrorAction SilentlyContinue
    if ($cached -and ![string]::IsNullOrWhiteSpace([string]$cached.Value) -and
        (Test-Path -LiteralPath (Join-Path ([string]$cached.Value) "Wingetter.WinGet.ps1"))) {
        try { [System.IO.Directory]::SetLastWriteTimeUtc((Split-Path -Parent ([string]$cached.Value)), [DateTime]::UtcNow) } catch {}
        return [string]$cached.Value
    }

    $parentDir = Join-Path $env:TEMP "Wingetter"
    $sessionRoot = Join-Path $parentDir ("exe-" + [System.Guid]::NewGuid().ToString("N").Substring(0, 8))
    $moduleDir = Join-Path $sessionRoot "src"
    $catalogDir = Join-Path $sessionRoot "catalog"
    New-Item -ItemType Directory -Path $moduleDir, $catalogDir -Force | Out-Null

    foreach ($moduleName in @($Modules.Keys)) {
        $compressedStream = New-Object System.IO.MemoryStream (, [Convert]::FromBase64String([string]$Modules[$moduleName]))
        $gzipStream = New-Object System.IO.Compression.GZipStream ($compressedStream, [System.IO.Compression.CompressionMode]::Decompress)
        $moduleStream = New-Object System.IO.MemoryStream
        try {
            $gzipStream.CopyTo($moduleStream)
            [System.IO.File]::WriteAllBytes((Join-Path $moduleDir ([string]$moduleName)), $moduleStream.ToArray())
        } finally {
            $gzipStream.Dispose()
            $compressedStream.Dispose()
            $moduleStream.Dispose()
        }
    }

    $catalogJson = Get-WingetterEmbeddedCatalogJson
    if (![string]::IsNullOrWhiteSpace($catalogJson)) {
        [System.IO.File]::WriteAllText((Join-Path $catalogDir "winget.json"), $catalogJson, (New-Object System.Text.UTF8Encoding $false))
    }

    # Folders from earlier sessions are removed once they're a day old.
    try {
        $staleBefore = [DateTime]::UtcNow.AddDays(-1)
        Get-ChildItem -LiteralPath $parentDir -Directory -Filter "exe-*" -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -ne $sessionRoot -and $_.LastWriteTimeUtc -lt $staleBefore } |
            ForEach-Object { Remove-Item -LiteralPath $_.FullName -Recurse -Force -ErrorAction SilentlyContinue }
    } catch {}

    $Script:WingetterExpandedModuleDirectory = $moduleDir
    return $moduleDir
}

function Start-WingetterOperationWorker {
    param(
        [ValidateSet("PackageOperation", "OfflineDownload")]
        [string]$Mode,
        [object[]]$SelectedPackages,
        [string]$PackageSourceName,
        [string]$Operation = "",
        [bool]$IsUpdate = $false,
        [bool]$Silent = $false,
        [bool]$AcceptAgreements = $true,
        [bool]$IncludePinned = $false,
        [string]$CacheDirectory = "",
        [object]$SourcePolicy = $null,
        [string]$ProfileName = "Manual selection",
        [string[]]$ImportWarnings = @(),
        [string]$RunLogDir = "",
        [object]$RunPlan = $null,
        [bool]$RemoveNewShortcuts = $false,
        [string]$ModuleDirectory = (Get-WingetterUiModuleDirectory)
    )

    $queue = [System.Collections.Concurrent.ConcurrentQueue[object]]::new()
    $cancelToken = [System.Collections.Concurrent.ConcurrentDictionary[string,bool]]::new()
    [void]$cancelToken.TryAdd("Cancelled", $false)
    [void]$cancelToken.TryAdd("SkipCurrent", $false)

    $runspace = [runspacefactory]::CreateRunspace()
    $runspace.Open()
    $ps = [PowerShell]::Create()
    $ps.Runspace = $runspace

    $script = {
        param(
            $queue,
            $cancelToken,
            [string]$mode,
            [object[]]$selectedPackages,
            [string]$packageSourceName,
            [string]$operation,
            [bool]$isUpdate,
            [bool]$silent,
            [bool]$acceptAgreements,
            [bool]$includePinned,
            [string]$cacheDirectory,
            $sourcePolicy,
            [string]$profileName,
            [string[]]$importWarnings,
            [string]$runLogDir,
            $runPlan,
            [bool]$removeNewShortcuts,
            [string]$moduleDirectory
        )

        $operationQueue = $queue
        function Send-WingetterOperationMessage {
            param([hashtable]$Message)
            $operationQueue.Enqueue([PSCustomObject]$Message)
        }

        try {
            foreach ($moduleName in @(
                "Wingetter.Common.ps1",
                "Wingetter.WinGet.ps1",
                "Wingetter.Sources.ps1",
                "Wingetter.Groups.ps1",
                "Wingetter.OfflineCache.ps1"
            )) {
                . (Join-Path $moduleDirectory $moduleName)
            }

            if ($mode -eq "OfflineDownload") {
                if ([string]::IsNullOrWhiteSpace($runLogDir)) {
                    $runLogDir = New-WingetterRunLogDirectory -Action "download"
                }
                $downloadResults = [System.Collections.ArrayList]::new()
                $total = @($selectedPackages).Count
                $current = 0

                foreach ($app in @($selectedPackages)) {
                    if ([bool]$cancelToken["Cancelled"]) {
                        Send-WingetterOperationMessage @{ Type = "Log"; AppName = [string]$app.Name; Status = "CANCELLED" }
                        break
                    }

                    $current++
                    $pct = if ($total -gt 0) { [math]::Round(($current / $total) * 100) } else { 0 }
                    Send-WingetterOperationMessage @{
                        Type    = "Progress"
                        Percent = $pct
                        Text    = "Downloading $($app.Name) ($current of $total) to offline cache..."
                    }

                    $result = Invoke-WingetterOfflinePackageDownload `
                        -PackageId ([string]$app.WingetId) `
                        -PackageName ([string]$app.Name) `
                        -SourceName ([string]$app.SourceName) `
                        -DownloadDirectory $cacheDirectory `
                        -RunLogDir $runLogDir `
                        -AcceptAgreements $acceptAgreements `
                        -ShouldCancel { [bool]$cancelToken["Cancelled"] }

                    [void]$downloadResults.Add($result)
                    switch ([string]$result.Status) {
                        "SUCCESS" { Send-WingetterOperationMessage @{ Type = "Log"; AppName = [string]$app.Name; Status = "DOWNLOADED" } }
                        "CANCELLED" {
                            $cancelToken["Cancelled"] = $true
                            Send-WingetterOperationMessage @{ Type = "Log"; AppName = [string]$app.Name; Status = "CANCELLED" }
                        }
                        default { Send-WingetterOperationMessage @{ Type = "Log"; AppName = [string]$app.Name; Status = "FAILED" } }
                    }
                    if ([bool]$cancelToken["Cancelled"]) { break }
                }

                $manifest = New-WingetterOfflineCacheManifest -CacheDirectory $cacheDirectory -SelectedPackages $selectedPackages -DownloadResults $downloadResults.ToArray() -SourcePolicy $sourcePolicy
                $paths = Export-WingetterOfflineCacheManifest -Manifest $manifest -ManifestPath (Join-Path $cacheDirectory "offline-manifest.json")
                Send-WingetterOperationMessage @{
                    Type         = "Done"
                    Mode         = $mode
                    Cancelled    = [bool]$cancelToken["Cancelled"]
                    RunLogDir    = $runLogDir
                    CacheDir     = $cacheDirectory
                    ManifestPath = [string]$paths.ManifestPath
                    ScriptPath   = [string]$paths.ScriptPath
                    Results      = @($downloadResults.ToArray())
                }
                return
            }

            $sourceAdapter = Get-WingetterPackageSourceAdapter -Name $packageSourceName
            if ([string]::IsNullOrWhiteSpace($runLogDir)) {
                $runLogDir = New-WingetterRunLogDirectory -Action $operation
            }
            $runResults = [System.Collections.ArrayList]::new()
            $total = @($selectedPackages).Count
            $current = 0
            $ok = 0
            $fail = 0
            $skip = 0
            $restartNeeded = [System.Collections.ArrayList]::new()
            $actionVerb = switch ($operation) {
                "uninstall" { "Uninstalling" }
                "upgrade" { "Updating" }
                default { "Installing" }
            }
            $versionsBefore = @{}
            if ($operation -eq "upgrade" -and $null -ne $runPlan) {
                foreach ($planPackage in @(Get-WingetterObjectPropertyValue -InputObject $runPlan -PropertyName "Packages")) {
                    if ($null -eq $planPackage) { continue }
                    $versionsBefore[[string]$planPackage.PackageId] = [string](Get-WingetterObjectPropertyValue -InputObject $planPackage -PropertyName "InstalledVersion")
                }
            }
            $shortcutFolders = @()
            $shortcutSnapshot = $null
            $shortcutSinceUtc = [datetime]::UtcNow
            if ($removeNewShortcuts -and $operation -ne "uninstall") {
                try {
                    $shortcutFolders = Get-WingetterDesktopFolders
                    $shortcutSnapshot = Get-WingetterDesktopShortcutSnapshot -Folders $shortcutFolders
                } catch {
                    Send-WingetterOperationMessage @{ Type = "Log"; AppName = "Desktop shortcuts"; Status = "ERROR"; Detail = "Couldn't list the desktop shortcuts, so none will be removed: $($_.Exception.Message)" }
                }
            }

            foreach ($app in @($selectedPackages)) {
                if ([bool]$cancelToken["Cancelled"]) {
                    Send-WingetterOperationMessage @{
                        Type    = "Progress"
                        Percent = if ($total -gt 0) { [math]::Round(($current / $total) * 100) } else { 0 }
                        Text    = "Stopped before completing the full list."
                    }
                    Send-WingetterOperationMessage @{ Type = "Log"; AppName = [string]$app.Name; Status = "CANCELLED" }
                    break
                }

                $current++
                $pct = if ($total -gt 0) { [math]::Round(($current / $total) * 100) } else { 0 }
                Send-WingetterOperationMessage @{
                    Type    = "Progress"
                    Percent = $pct
                    Text    = "$actionVerb $($app.Name) ($current of $total)..."
                }
                $operationInstallOptions = if ($app.PSObject.Properties["InstallOptions"]) { $app.InstallOptions } else { $null }
                # A click on "Skip this package" only applies to the package it was offered for.
                $cancelToken["SkipCurrent"] = $false
                $currentAppName = [string]$app.Name

                $result = Invoke-WingetterPackageSourcePackageOperation `
                    -SourceAdapter $sourceAdapter `
                    -Action $operation `
                    -PackageId ([string]$app.WingetId) `
                    -PackageName ([string]$app.Name) `
                    -SourceName ([string]$app.SourceName) `
                    -Silent $silent `
                    -AcceptAgreements $acceptAgreements `
                    -IncludePinned $includePinned `
                    -InstallOptions $operationInstallOptions `
                    -RunLogDir $runLogDir `
                    -ShouldCancel { [bool]$cancelToken["Cancelled"] } `
                    -ShouldSkip { [bool]$cancelToken["SkipCurrent"] } `
                    -OnLongRunning {
                        param($minutes)
                        Send-WingetterOperationMessage @{ Type = "LongRunning"; AppName = $currentAppName; Minutes = [int]$minutes }
                    }

                $versionBefore = [string]$versionsBefore[[string]$app.WingetId]
                if ($operation -eq "upgrade" -and [string]$result.Status -eq "SUCCESS" -and $packageSourceName -eq "winget" -and ![string]::IsNullOrWhiteSpace($versionBefore)) {
                    $versionAfter = Get-WinGetInstalledVersion -PackageId ([string]$app.WingetId) -SourceName ([string]$app.SourceName)
                    $result = Set-WingetterUpgradeVersionCheck -Result $result -VersionBefore $versionBefore -VersionAfter $versionAfter
                }

                [void]$runResults.Add($result)
                switch ([string]$result.Status) {
                    "SUCCESS" {
                        $ok++
                        Send-WingetterOperationMessage @{ Type = "Log"; AppName = [string]$app.Name; Status = "SUCCESS" }
                    }
                    "SUCCESS (version unchanged)" {
                        $ok++
                        Send-WingetterOperationMessage @{ Type = "Log"; AppName = [string]$app.Name; Status = "SUCCESS (version unchanged)"; Detail = [string]$result.Detail }
                    }
                    "SKIPPED" {
                        $fail++
                        Send-WingetterOperationMessage @{ Type = "Log"; AppName = [string]$app.Name; Status = "SKIPPED"; Detail = [string]$result.Detail }
                    }
                    "SUCCESS (restart needed)" {
                        $ok++
                        [void]$restartNeeded.Add([string]$app.Name)
                        Send-WingetterOperationMessage @{ Type = "Log"; AppName = [string]$app.Name; Status = "SUCCESS (restart needed)" }
                    }
                    "UP TO DATE" {
                        $skip++
                        Send-WingetterOperationMessage @{ Type = "Log"; AppName = [string]$app.Name; Status = "UP TO DATE" }
                    }
                    "CANCELLED" {
                        $cancelToken["Cancelled"] = $true
                        Send-WingetterOperationMessage @{ Type = "Log"; AppName = [string]$app.Name; Status = "CANCELLED" }
                    }
                    default {
                        $fail++
                        $failedClass = if ($result.PSObject.Properties["ExitCodeClass"]) { [string]$result.ExitCodeClass } else { "" }
                        Send-WingetterOperationMessage @{ Type = "Log"; AppName = [string]$app.Name; Status = "FAILED"; Detail = [string]$result.Detail; PackageId = [string]$app.WingetId; ExitCodeClass = $failedClass }
                    }
                }
                if ([bool]$cancelToken["Cancelled"]) { break }
            }

            if ($null -ne $shortcutSnapshot) {
                try {
                    foreach ($shortcut in @(Remove-WingetterNewDesktopShortcuts -Snapshot $shortcutSnapshot -Folders $shortcutFolders -SinceUtc $shortcutSinceUtc)) {
                        Send-WingetterOperationMessage @{ Type = "Log"; AppName = "Desktop shortcut $($shortcut.Name)"; Status = [string]$shortcut.Status; Detail = [string]$shortcut.Detail }
                    }
                } catch {
                    Send-WingetterOperationMessage @{ Type = "Log"; AppName = "Desktop shortcuts"; Status = "ERROR"; Detail = "Couldn't check for new desktop shortcuts: $($_.Exception.Message)" }
                }
            }

            $installedRecords = @()
            $installedById = @{}
            try {
                $selectedIds = @($selectedPackages | ForEach-Object { [string]$_.WingetId })
                $postRunScan = Get-WingetterPackageSourceInstalledCatalogPackages -SourceAdapter $sourceAdapter -PackageIds $selectedIds
                $installedRecords = @($postRunScan.Packages.Values)
                foreach ($record in @($installedRecords)) {
                    $installedById[[string]$record.PackageId] = $record
                }
            } catch {}

            $report = New-WingetterMigrationReport `
                -ProfileName $profileName `
                -SelectedPackages $selectedPackages `
                -RunResults $runResults.ToArray() `
                -InstalledRecords $installedById `
                -ImportWarnings $importWarnings `
                -RunLogDir $runLogDir `
                -RunPlan $runPlan
            $reportPath = Join-Path $runLogDir "migration-report.json"
            try { Export-WingetterMigrationReport -Report $report -FilePath $reportPath } catch {}

            Send-WingetterOperationMessage @{
                Type             = "Done"
                Mode             = $mode
                Cancelled        = [bool]$cancelToken["Cancelled"]
                RunLogDir        = $runLogDir
                Results          = @($runResults.ToArray())
                SelectedPackages = @($selectedPackages)
                InstalledRecords = @($installedRecords)
                Report           = $report
                ReportPath       = $reportPath
                Ok               = $ok
                Fail             = $fail
                Skip             = $skip
                RestartNeeded    = @($restartNeeded.ToArray())
                Total            = $total
                IsUpdate         = $isUpdate
                Operation        = $operation
            }
        } catch {
            Send-WingetterOperationMessage @{
                Type      = "Done"
                Mode      = $mode
                Cancelled = [bool]$cancelToken["Cancelled"]
                Error     = $_.Exception.Message
            }
        }
    }

    [void]$ps.AddScript($script)
    [void]$ps.AddArgument($queue)
    [void]$ps.AddArgument($cancelToken)
    [void]$ps.AddArgument($Mode)
    [void]$ps.AddArgument(@($SelectedPackages))
    [void]$ps.AddArgument($PackageSourceName)
    [void]$ps.AddArgument($Operation)
    [void]$ps.AddArgument($IsUpdate)
    [void]$ps.AddArgument($Silent)
    [void]$ps.AddArgument($AcceptAgreements)
    [void]$ps.AddArgument($IncludePinned)
    [void]$ps.AddArgument($CacheDirectory)
    [void]$ps.AddArgument($SourcePolicy)
    [void]$ps.AddArgument($ProfileName)
    [void]$ps.AddArgument($ImportWarnings)
    [void]$ps.AddArgument($RunLogDir)
    [void]$ps.AddArgument($RunPlan)
    [void]$ps.AddArgument($RemoveNewShortcuts)
    [void]$ps.AddArgument($ModuleDirectory)

    [PSCustomObject]@{
        Queue       = $queue
        CancelToken = $cancelToken
        PowerShell  = $ps
        Runspace    = $runspace
        Handle      = $ps.BeginInvoke()
        DoneMessage = $null
    }
}

function Start-WingetterDiagnosticsWorker {
    param(
        [string]$OutputPath,
        [object]$SourcePolicy,
        [object]$LastRunReport = $null,
        [string]$ModuleDirectory = (Get-WingetterUiModuleDirectory)
    )

    $queue = [System.Collections.Concurrent.ConcurrentQueue[object]]::new()
    $runspace = [runspacefactory]::CreateRunspace()
    $runspace.Open()
    $ps = [PowerShell]::Create()
    $ps.Runspace = $runspace

    $script = {
        param(
            $queue,
            [string]$outputPath,
            $sourcePolicy,
            $lastRunReport,
            [string]$moduleDirectory
        )

        try {
            foreach ($moduleName in @(
                "Wingetter.Common.ps1",
                "Wingetter.Catalog.ps1",
                "Wingetter.WinGet.ps1",
                "Wingetter.Groups.ps1",
                "Wingetter.Sources.ps1",
                "Wingetter.UpdateWatcher.ps1",
                "Wingetter.Diagnostics.ps1"
            )) {
                . (Join-Path $moduleDirectory $moduleName)
            }

            $result = Export-WingetterDiagnosticsBundle -OutputPath $outputPath -SourcePolicy $sourcePolicy -LastRunReport $lastRunReport
            $queue.Enqueue([PSCustomObject]@{
                Type      = "Done"
                ZipPath   = [string]$result.ZipPath
                FileCount = [int]$result.FileCount
                Warnings  = [string[]]$result.Warnings
            })
        } catch {
            $queue.Enqueue([PSCustomObject]@{
                Type    = "Error"
                Message = $_.Exception.Message
            })
        }
    }

    [void]$ps.AddScript($script)
    [void]$ps.AddArgument($queue)
    [void]$ps.AddArgument($OutputPath)
    [void]$ps.AddArgument($SourcePolicy)
    [void]$ps.AddArgument($LastRunReport)
    [void]$ps.AddArgument($ModuleDirectory)

    [PSCustomObject]@{
        Queue      = $queue
        PowerShell = $ps
        Runspace   = $runspace
        Handle     = $ps.BeginInvoke()
    }
}

function Show-WingetterSourcePolicyDialog {
    param(
        [object]$Policy,
        [System.Windows.Window]$Owner = $null,
        [bool]$IsDark = $true
    )

    $bc = [System.Windows.Media.BrushConverter]::new()
    $winBg    = if ($IsDark) { "#080b14" } else { "#f1f4fa" }
    $titleFg  = if ($IsDark) { "#f1f4fb" } else { "#17243a" }
    $subtleFg = if ($IsDark) { "#aebbd0" } else { "#50637a" }
    $labelFg  = if ($IsDark) { "#dce4f4" } else { "#25364e" }
    $boxBg    = if ($IsDark) { "#111a2d" } else { "#ffffff" }
    $boxFg    = if ($IsDark) { "#f3f6fc" } else { "#12243b" }
    $boxBd    = if ($IsDark) { "#52688b" } else { "#899ab1" }
    $btnBg    = if ($IsDark) { "#4c63d2" } else { "#3f57c5" }
    $cancelBg = if ($IsDark) { "#151f35" } else { "#f5f7fc" }
    $cancelFg = if ($IsDark) { "#e4eaf6" } else { "#22364d" }
    $cancelBd = if ($IsDark) { "#52688b" } else { "#8fa0b8" }

    $win = New-Object System.Windows.Window
    $win.Title = "Source Policy Editor"
    $win.Width = 640
    $win.Height = 500
    $win.MinWidth = 520
    $win.MinHeight = 420
    $win.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterScreen
    $win.Background = $bc.ConvertFromString($winBg)
    $win.FontFamily = [System.Windows.Media.FontFamily]::new("Segoe UI")
    if ($Owner) { $win.Owner = $Owner; $win.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterOwner }

    $root = New-Object System.Windows.Controls.DockPanel
    $root.Margin = [System.Windows.Thickness]::new(22)
    $win.Content = $root

    $title = New-Object System.Windows.Controls.TextBlock
    $title.Text = "Corporate Source Policy"
    $title.FontSize = 18; $title.FontWeight = [System.Windows.FontWeights]::SemiBold
    $title.Foreground = $bc.ConvertFromString($titleFg)
    $title.Margin = [System.Windows.Thickness]::new(0, 0, 0, 4)
    [System.Windows.Controls.DockPanel]::SetDock($title, [System.Windows.Controls.Dock]::Top)
    [void]$root.Children.Add($title)

    $subtitle = New-Object System.Windows.Controls.TextBlock
    $subtitle.Text = "Define which sources are allowed and configure private REST sources."
    $subtitle.FontSize = 12; $subtitle.Foreground = $bc.ConvertFromString($subtleFg)
    $subtitle.Margin = [System.Windows.Thickness]::new(0, 0, 0, 16)
    [System.Windows.Controls.DockPanel]::SetDock($subtitle, [System.Windows.Controls.Dock]::Top)
    [void]$root.Children.Add($subtitle)

    $buttonBar = New-Object System.Windows.Controls.StackPanel
    $buttonBar.Orientation = [System.Windows.Controls.Orientation]::Horizontal
    $buttonBar.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Right
    $buttonBar.Margin = [System.Windows.Thickness]::new(0, 16, 0, 0)
    [System.Windows.Controls.DockPanel]::SetDock($buttonBar, [System.Windows.Controls.Dock]::Bottom)
    [void]$root.Children.Add($buttonBar)

    $saveBtn = New-Object System.Windows.Controls.Button
    $saveBtn.Content = "Save Policy"; $saveBtn.Padding = [System.Windows.Thickness]::new(18, 8, 18, 8)
    $saveBtn.Margin = [System.Windows.Thickness]::new(0, 0, 8, 0); $saveBtn.IsDefault = $true
    $saveBtn.Background = $bc.ConvertFromString($btnBg); $saveBtn.Foreground = [System.Windows.Media.Brushes]::White
    $saveBtn.BorderThickness = [System.Windows.Thickness]::new(0); $saveBtn.Cursor = [System.Windows.Input.Cursors]::Hand
    [void]$buttonBar.Children.Add($saveBtn)

    $cancelBtn = New-Object System.Windows.Controls.Button
    $cancelBtn.Content = "Cancel"; $cancelBtn.Padding = [System.Windows.Thickness]::new(18, 8, 18, 8)
    $cancelBtn.IsCancel = $true; $cancelBtn.Cursor = [System.Windows.Input.Cursors]::Hand
    $cancelBtn.Background = $bc.ConvertFromString($cancelBg); $cancelBtn.Foreground = $bc.ConvertFromString($cancelFg)
    $cancelBtn.BorderBrush = $bc.ConvertFromString($cancelBd); $cancelBtn.BorderThickness = [System.Windows.Thickness]::new(1)
    [void]$buttonBar.Children.Add($cancelBtn)

    $scroll = New-Object System.Windows.Controls.ScrollViewer
    $scroll.VerticalScrollBarVisibility = [System.Windows.Controls.ScrollBarVisibility]::Auto
    [void]$root.Children.Add($scroll)

    $form = New-Object System.Windows.Controls.StackPanel
    $form.Margin = [System.Windows.Thickness]::new(0, 0, 8, 0)
    $scroll.Content = $form

    $NewLabel = { param([string]$Text)
        $lbl = New-Object System.Windows.Controls.TextBlock
        $lbl.Text = $Text; $lbl.FontSize = 12; $lbl.Foreground = $bc.ConvertFromString($labelFg)
        $lbl.Margin = [System.Windows.Thickness]::new(0, 10, 0, 4)
        $lbl
    }

    $corpCheck = New-Object System.Windows.Controls.CheckBox
    $corpCheck.Content = "Enable corporate mode (block packages from unlisted sources)"
    $corpCheck.IsChecked = [bool]$Policy.CorporateMode
    $corpCheck.FontSize = 12.5; $corpCheck.Foreground = $bc.ConvertFromString($labelFg)
    $corpCheck.Margin = [System.Windows.Thickness]::new(0, 0, 0, 8)
    [void]$form.Children.Add($corpCheck)

    [void]$form.Children.Add((& $NewLabel "Allowed sources (one per line: Name,Type,URL,TrustLevel)"))
    $allowedBox = New-Object System.Windows.Controls.TextBox
    $allowedBox.AcceptsReturn = $true; $allowedBox.TextWrapping = [System.Windows.TextWrapping]::Wrap
    $allowedBox.Height = 100; $allowedBox.FontSize = 12; $allowedBox.FontFamily = [System.Windows.Media.FontFamily]::new("Consolas")
    $allowedBox.Padding = [System.Windows.Thickness]::new(8, 6, 8, 6)
    $allowedBox.Background = $bc.ConvertFromString($boxBg); $allowedBox.Foreground = $bc.ConvertFromString($boxFg)
    $allowedBox.BorderBrush = $bc.ConvertFromString($boxBd); $allowedBox.BorderThickness = [System.Windows.Thickness]::new(1)
    $allowedBox.VerticalScrollBarVisibility = [System.Windows.Controls.ScrollBarVisibility]::Auto
    [System.Windows.Automation.AutomationProperties]::SetName($allowedBox, "Allowed sources")
    $allowedLines = [System.Collections.ArrayList]::new()
    foreach ($s in @($Policy.AllowedSources)) {
        [void]$allowedLines.Add("$($s.Name),$($s.Type),$($s.Argument),$($s.TrustLevel)")
    }
    $allowedBox.Text = ($allowedLines -join "`r`n")
    [void]$form.Children.Add($allowedBox)

    $hint1 = New-Object System.Windows.Controls.TextBlock
    $hint1.Text = "Example: winget,Microsoft.PreIndexed.Package,https://cdn.winget.microsoft.com/cache,Community"
    $hint1.FontSize = 10.5; $hint1.Foreground = $bc.ConvertFromString($subtleFg); $hint1.Margin = [System.Windows.Thickness]::new(0, 2, 0, 0)
    [void]$form.Children.Add($hint1)

    [void]$form.Children.Add((& $NewLabel "Private REST sources (one per line: Name,URL)"))
    $privateBox = New-Object System.Windows.Controls.TextBox
    $privateBox.AcceptsReturn = $true; $privateBox.TextWrapping = [System.Windows.TextWrapping]::Wrap
    $privateBox.Height = 60; $privateBox.FontSize = 12; $privateBox.FontFamily = [System.Windows.Media.FontFamily]::new("Consolas")
    $privateBox.Padding = [System.Windows.Thickness]::new(8, 6, 8, 6)
    $privateBox.Background = $bc.ConvertFromString($boxBg); $privateBox.Foreground = $bc.ConvertFromString($boxFg)
    $privateBox.BorderBrush = $bc.ConvertFromString($boxBd); $privateBox.BorderThickness = [System.Windows.Thickness]::new(1)
    $privateBox.VerticalScrollBarVisibility = [System.Windows.Controls.ScrollBarVisibility]::Auto
    [System.Windows.Automation.AutomationProperties]::SetName($privateBox, "Private sources")
    $privateLines = [System.Collections.ArrayList]::new()
    foreach ($s in @($Policy.PrivateSources)) {
        [void]$privateLines.Add("$($s.Name),$($s.Argument)")
    }
    $privateBox.Text = ($privateLines -join "`r`n")
    [void]$form.Children.Add($privateBox)

    $statusText = New-Object System.Windows.Controls.TextBlock
    $statusText.FontSize = 11.5; $statusText.Foreground = $bc.ConvertFromString($subtleFg)
    $statusText.Margin = [System.Windows.Thickness]::new(0, 10, 0, 0); $statusText.TextWrapping = [System.Windows.TextWrapping]::Wrap
    [void]$form.Children.Add($statusText)

    $saveBtn.Add_Click({
        $errors = [System.Collections.ArrayList]::new()
        $parsedAllowed = [System.Collections.ArrayList]::new()
        foreach ($line in @($allowedBox.Text -split '(?:\r\n|\n)')) {
            $line = $line.Trim()
            if ([string]::IsNullOrWhiteSpace($line)) { continue }
            $parts = $line -split ','
            if ($parts.Count -lt 3) { [void]$errors.Add("Allowed source '$line' needs at least Name,Type,URL."); continue }
            $name = $parts[0].Trim()
            if ([string]::IsNullOrWhiteSpace($name)) { [void]$errors.Add("Source name cannot be empty."); continue }
            $trust = if ($parts.Count -ge 4) { $parts[3].Trim() } else { "Community" }
            if ($trust -notin @("Community", "Trusted", "Private", "Unknown")) { $trust = "Community" }
            [void]$parsedAllowed.Add((New-WingetterSourceDefinition -Name $name -Type $parts[1].Trim() -Argument $parts[2].Trim() -TrustLevel $trust))
        }
        $parsedPrivate = [System.Collections.ArrayList]::new()
        foreach ($line in @($privateBox.Text -split '(?:\r\n|\n)')) {
            $line = $line.Trim()
            if ([string]::IsNullOrWhiteSpace($line)) { continue }
            $parts = $line -split ','
            if ($parts.Count -lt 2) { [void]$errors.Add("Private source '$line' needs Name,URL."); continue }
            $name = $parts[0].Trim()
            if ([string]::IsNullOrWhiteSpace($name)) { [void]$errors.Add("Private source name cannot be empty."); continue }
            [void]$parsedPrivate.Add((New-WingetterPrivateRestSourceDefinition -Name $name -Argument $parts[1].Trim()))
        }
        if ($errors.Count -gt 0) {
            $statusText.Text = $errors -join " "
            $statusText.Foreground = $bc.ConvertFromString($(if ($IsDark) { "#ff6b6b" } else { "#dc3545" }))
            return
        }
        $newPolicy = New-WingetterDefaultSourcePolicy
        $newPolicy.CorporateMode = [bool]$corpCheck.IsChecked
        $newPolicy.AllowedSources = @($parsedAllowed.ToArray())
        $newPolicy.PrivateSources = @($parsedPrivate.ToArray())
        $win.Tag = $newPolicy
        $win.DialogResult = $true
        $win.Close()
    }.GetNewClosure())

    $cancelBtn.Add_Click({ $win.DialogResult = $false; $win.Close() }.GetNewClosure())

    if ($win.ShowDialog() -eq $true) { return $win.Tag }
    return $null
}

function Show-WingetterUpdatePolicyDialog {
    param(
        [object]$Policy,
        [System.Windows.Window]$Owner = $null,
        [bool]$IsDark = $true
    )

    $bc = [System.Windows.Media.BrushConverter]::new()
    $winBg    = if ($IsDark) { "#080b14" } else { "#f1f4fa" }
    $titleFg  = if ($IsDark) { "#f1f4fb" } else { "#17243a" }
    $subtleFg = if ($IsDark) { "#aebbd0" } else { "#50637a" }
    $labelFg  = if ($IsDark) { "#dce4f4" } else { "#25364e" }
    $boxBg    = if ($IsDark) { "#111a2d" } else { "#ffffff" }
    $boxFg    = if ($IsDark) { "#f3f6fc" } else { "#12243b" }
    $boxBd    = if ($IsDark) { "#52688b" } else { "#899ab1" }
    $btnBg    = if ($IsDark) { "#4c63d2" } else { "#3f57c5" }
    $cancelBg = if ($IsDark) { "#151f35" } else { "#f5f7fc" }
    $cancelFg = if ($IsDark) { "#e4eaf6" } else { "#22364d" }
    $cancelBd = if ($IsDark) { "#52688b" } else { "#8fa0b8" }

    $win = New-Object System.Windows.Window
    $win.Title = "Update Policy Editor"
    $win.Width = 580
    $win.Height = 440
    $win.MinWidth = 480
    $win.MinHeight = 380
    $win.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterScreen
    $win.Background = $bc.ConvertFromString($winBg)
    $win.FontFamily = [System.Windows.Media.FontFamily]::new("Segoe UI")
    if ($Owner) { $win.Owner = $Owner; $win.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterOwner }

    $root = New-Object System.Windows.Controls.DockPanel
    $root.Margin = [System.Windows.Thickness]::new(22)
    $win.Content = $root

    $title = New-Object System.Windows.Controls.TextBlock
    $title.Text = "Scheduled Update Policy"
    $title.FontSize = 18; $title.FontWeight = [System.Windows.FontWeights]::SemiBold
    $title.Foreground = $bc.ConvertFromString($titleFg)
    $title.Margin = [System.Windows.Thickness]::new(0, 0, 0, 4)
    [System.Windows.Controls.DockPanel]::SetDock($title, [System.Windows.Controls.Dock]::Top)
    [void]$root.Children.Add($title)

    $subtitle = New-Object System.Windows.Controls.TextBlock
    $subtitle.Text = "Configure when and how update checks run."
    $subtitle.FontSize = 12; $subtitle.Foreground = $bc.ConvertFromString($subtleFg)
    $subtitle.Margin = [System.Windows.Thickness]::new(0, 0, 0, 16)
    [System.Windows.Controls.DockPanel]::SetDock($subtitle, [System.Windows.Controls.Dock]::Top)
    [void]$root.Children.Add($subtitle)

    $buttonBar = New-Object System.Windows.Controls.StackPanel
    $buttonBar.Orientation = [System.Windows.Controls.Orientation]::Horizontal
    $buttonBar.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Right
    $buttonBar.Margin = [System.Windows.Thickness]::new(0, 16, 0, 0)
    [System.Windows.Controls.DockPanel]::SetDock($buttonBar, [System.Windows.Controls.Dock]::Bottom)
    [void]$root.Children.Add($buttonBar)

    $saveBtn = New-Object System.Windows.Controls.Button
    $saveBtn.Content = "Save Policy"; $saveBtn.Padding = [System.Windows.Thickness]::new(18, 8, 18, 8)
    $saveBtn.Margin = [System.Windows.Thickness]::new(0, 0, 8, 0); $saveBtn.IsDefault = $true
    $saveBtn.Background = $bc.ConvertFromString($btnBg); $saveBtn.Foreground = [System.Windows.Media.Brushes]::White
    $saveBtn.BorderThickness = [System.Windows.Thickness]::new(0); $saveBtn.Cursor = [System.Windows.Input.Cursors]::Hand
    [void]$buttonBar.Children.Add($saveBtn)

    $cancelBtn = New-Object System.Windows.Controls.Button
    $cancelBtn.Content = "Cancel"; $cancelBtn.Padding = [System.Windows.Thickness]::new(18, 8, 18, 8)
    $cancelBtn.IsCancel = $true; $cancelBtn.Cursor = [System.Windows.Input.Cursors]::Hand
    $cancelBtn.Background = $bc.ConvertFromString($cancelBg); $cancelBtn.Foreground = $bc.ConvertFromString($cancelFg)
    $cancelBtn.BorderBrush = $bc.ConvertFromString($cancelBd); $cancelBtn.BorderThickness = [System.Windows.Thickness]::new(1)
    [void]$buttonBar.Children.Add($cancelBtn)

    $scroll = New-Object System.Windows.Controls.ScrollViewer
    $scroll.VerticalScrollBarVisibility = [System.Windows.Controls.ScrollBarVisibility]::Auto
    [void]$root.Children.Add($scroll)

    $form = New-Object System.Windows.Controls.StackPanel
    $form.Margin = [System.Windows.Thickness]::new(0, 0, 8, 0)
    $scroll.Content = $form

    $NewLabel = { param([string]$Text)
        $lbl = New-Object System.Windows.Controls.TextBlock
        $lbl.Text = $Text; $lbl.FontSize = 12; $lbl.Foreground = $bc.ConvertFromString($labelFg)
        $lbl.Margin = [System.Windows.Thickness]::new(0, 10, 0, 4)
        $lbl
    }
    $NewTextBox = { param([string]$Value, [string]$AutoName)
        $tb = New-Object System.Windows.Controls.TextBox
        $tb.Text = $Value; $tb.FontSize = 12; $tb.Padding = [System.Windows.Thickness]::new(8, 6, 8, 6)
        $tb.Background = $bc.ConvertFromString($boxBg); $tb.Foreground = $bc.ConvertFromString($boxFg)
        $tb.BorderBrush = $bc.ConvertFromString($boxBd); $tb.BorderThickness = [System.Windows.Thickness]::new(1)
        [System.Windows.Automation.AutomationProperties]::SetName($tb, $AutoName)
        $tb
    }

    [void]$form.Children.Add((& $NewLabel "Global not-before (UTC, e.g. 2026-08-01T00:00:00Z, or leave empty)"))
    $globalNotBeforeBox = & $NewTextBox ([string]$Policy.GlobalNotBeforeUtc) "Global not-before UTC"
    [void]$form.Children.Add($globalNotBeforeBox)

    [void]$form.Children.Add((& $NewLabel "Max deferrals per package (0 = no limit)"))
    $maxDeferralsBox = & $NewTextBox ([string]$Policy.MaxDeferrals) "Max deferrals"
    [void]$form.Children.Add($maxDeferralsBox)

    [void]$form.Children.Add((& $NewLabel "Maintenance windows (one per line: Name,Days,Start,End)"))
    $windowsBox = New-Object System.Windows.Controls.TextBox
    $windowsBox.AcceptsReturn = $true; $windowsBox.TextWrapping = [System.Windows.TextWrapping]::Wrap
    $windowsBox.Height = 80; $windowsBox.FontSize = 12; $windowsBox.FontFamily = [System.Windows.Media.FontFamily]::new("Consolas")
    $windowsBox.Padding = [System.Windows.Thickness]::new(8, 6, 8, 6)
    $windowsBox.Background = $bc.ConvertFromString($boxBg); $windowsBox.Foreground = $bc.ConvertFromString($boxFg)
    $windowsBox.BorderBrush = $bc.ConvertFromString($boxBd); $windowsBox.BorderThickness = [System.Windows.Thickness]::new(1)
    $windowsBox.VerticalScrollBarVisibility = [System.Windows.Controls.ScrollBarVisibility]::Auto
    [System.Windows.Automation.AutomationProperties]::SetName($windowsBox, "Maintenance windows")
    $windowLines = [System.Collections.ArrayList]::new()
    foreach ($w in @($Policy.MaintenanceWindows)) {
        [void]$windowLines.Add("$($w.Name),$($w.DaysOfWeek -join ';'),$($w.StartLocalTime),$($w.EndLocalTime)")
    }
    $windowsBox.Text = ($windowLines -join "`r`n")
    [void]$form.Children.Add($windowsBox)

    $hintText = New-Object System.Windows.Controls.TextBlock
    $hintText.Text = "Example: Weeknight,Monday;Tuesday;Wednesday;Thursday;Friday,22:00,06:00"
    $hintText.FontSize = 10.5; $hintText.Foreground = $bc.ConvertFromString($subtleFg)
    $hintText.Margin = [System.Windows.Thickness]::new(0, 2, 0, 0)
    [void]$form.Children.Add($hintText)

    $statusText = New-Object System.Windows.Controls.TextBlock
    $statusText.FontSize = 11.5; $statusText.Foreground = $bc.ConvertFromString($subtleFg)
    $statusText.Margin = [System.Windows.Thickness]::new(0, 10, 0, 0); $statusText.TextWrapping = [System.Windows.TextWrapping]::Wrap
    [void]$form.Children.Add($statusText)

    $saveBtn.Add_Click({
        $errors = [System.Collections.ArrayList]::new()
        $globalNB = $globalNotBeforeBox.Text.Trim()
        if (![string]::IsNullOrWhiteSpace($globalNB)) {
            $parsed = Get-WingetterUpdatePolicyDateTime -Value $globalNB
            if ($null -eq $parsed) { [void]$errors.Add("Global not-before is not a valid UTC datetime.") }
        }
        $maxDefStr = $maxDeferralsBox.Text.Trim()
        if (![string]::IsNullOrWhiteSpace($maxDefStr) -and $maxDefStr -notmatch '^\d+$') {
            [void]$errors.Add("Max deferrals must be a non-negative integer.")
        }
        $parsedWindows = [System.Collections.ArrayList]::new()
        foreach ($line in @($windowsBox.Text -split '(?:\r\n|\n)')) {
            $line = $line.Trim()
            if ([string]::IsNullOrWhiteSpace($line)) { continue }
            $parts = $line -split ','
            if ($parts.Count -lt 4) { [void]$errors.Add("Maintenance window line '$line' needs Name,Days,Start,End."); continue }
            $days = @($parts[1] -split ';' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
            $tsStart = [TimeSpan]::Zero; $tsEnd = [TimeSpan]::Zero
            if (![TimeSpan]::TryParse($parts[2].Trim(), [ref]$tsStart)) { [void]$errors.Add("Invalid start time '$($parts[2])'.") }
            if (![TimeSpan]::TryParse($parts[3].Trim(), [ref]$tsEnd)) { [void]$errors.Add("Invalid end time '$($parts[3])'.") }
            [void]$parsedWindows.Add((New-WingetterUpdateMaintenanceWindow -Name $parts[0].Trim() -DaysOfWeek $days -StartLocalTime $parts[2].Trim() -EndLocalTime $parts[3].Trim()))
        }

        if ($errors.Count -gt 0) {
            $statusText.Text = $errors -join " "
            $statusText.Foreground = $bc.ConvertFromString($(if ($IsDark) { "#ff6b6b" } else { "#dc3545" }))
            return
        }

        $newPolicy = New-WingetterDefaultUpdatePolicy
        $newPolicy.GlobalNotBeforeUtc = $globalNB
        $newPolicy.MaxDeferrals = if ($maxDefStr -match '^\d+$') { [int]$maxDefStr } else { 0 }
        $newPolicy.MaintenanceWindows = @($parsedWindows.ToArray())
        $newPolicy.PackagePolicies = @($Policy.PackagePolicies)
        $win.Tag = $newPolicy
        $win.DialogResult = $true
        $win.Close()
    }.GetNewClosure())

    $cancelBtn.Add_Click({
        $win.DialogResult = $false
        $win.Close()
    }.GetNewClosure())

    if ($win.ShowDialog() -eq $true) {
        return $win.Tag
    }
    return $null
}

# Makes a status text a polite live region, so a screen reader reads each new
# value without the user moving focus to it. LiveSetting and LiveRegionChanged
# arrived in .NET Framework 4.7.1; both are looked up by name and the text stays
# a plain label on an older runtime.
function Register-WingetterLiveRegion {
    param([System.Windows.Controls.TextBlock]$Element)

    if ($null -eq $Element) { return $false }
    $automationType = [System.Windows.Automation.AutomationProperties]
    $liveSettingField = $automationType.GetField("LiveSettingProperty")
    $liveSettingType = $automationType.Assembly.GetType("System.Windows.Automation.AutomationLiveSetting")
    $eventType = [System.Windows.Automation.Peers.AutomationEvents]
    if ($null -eq $liveSettingField -or $null -eq $liveSettingType -or ![Enum]::IsDefined($eventType, "LiveRegionChanged")) {
        return $false
    }

    $Element.SetValue($liveSettingField.GetValue($null), [Enum]::Parse($liveSettingType, "Polite"))
    $liveRegionChanged = [Enum]::Parse($eventType, "LiveRegionChanged")
    $textDescriptor = [System.ComponentModel.DependencyPropertyDescriptor]::FromProperty(
        [System.Windows.Controls.TextBlock]::TextProperty,
        [System.Windows.Controls.TextBlock])
    $textDescriptor.AddValueChanged($Element, [EventHandler]{
        param($changedElement, $changeArgs)
        # FromElement returns nothing unless an assistive tool has asked for the
        # element, so this costs one lookup when no screen reader is running.
        $peer = [System.Windows.Automation.Peers.UIElementAutomationPeer]::FromElement($changedElement)
        if ($peer) { $peer.RaiseAutomationEvent($liveRegionChanged) }
    }.GetNewClosure())
    return $true
}

# Builds the "Compare with this PC" window for a compliance report and returns
# it without showing it, so the UI smoke can check it. After it closes,
# Window.Tag is "SelectMissing" when the user asked for the missing apps.
function New-WingetterComplianceWindow {
    param(
        [object]$Report,
        [System.Windows.Window]$Owner = $null,
        [bool]$IsDark = $true,
        [string]$ScanNote = ""
    )

    $bc = [System.Windows.Media.BrushConverter]::new()
    $winBg     = if ($IsDark) { "#080b14" } else { "#f1f4fa" }
    $titleFg   = if ($IsDark) { "#f1f4fb" } else { "#17243a" }
    $subtleFg  = if ($IsDark) { "#aebbd0" } else { "#50637a" }
    $warnFg    = if ($IsDark) { "#ffbf69" } else { "#8a5a12" }
    $scrollBg  = if ($IsDark) { "#0e1526" } else { "#ffffff" }
    $headFg    = if ($IsDark) { "#9db5ff" } else { "#314aa8" }
    $nameFg    = if ($IsDark) { "#f1f4fb" } else { "#17243a" }
    $btnRunBg  = if ($IsDark) { "#4c63d2" } else { "#3f57c5" }
    $btnCloseBg = if ($IsDark) { "#151f35" } else { "#f5f7fc" }
    $btnCloseFg = if ($IsDark) { "#e4eaf6" } else { "#22364d" }
    $btnCloseBd = if ($IsDark) { "#52688b" } else { "#8fa0b8" }

    $window = New-Object System.Windows.Window
    $window.Title = "Compare with this PC"
    $window.Width = 760
    $window.Height = 560
    $window.MinWidth = 620
    $window.MinHeight = 400
    $window.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterScreen
    $window.Background = $bc.ConvertFromString($winBg)
    if ($Owner) {
        $window.Owner = $Owner
        $window.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterOwner
    }

    $root = New-Object System.Windows.Controls.DockPanel
    $root.Margin = [System.Windows.Thickness]::new(18)
    $window.Content = $root

    $header = New-Object System.Windows.Controls.StackPanel
    $header.Margin = [System.Windows.Thickness]::new(0, 0, 0, 12)
    [System.Windows.Controls.DockPanel]::SetDock($header, [System.Windows.Controls.Dock]::Top)
    [void]$root.Children.Add($header)

    $title = New-Object System.Windows.Controls.TextBlock
    $title.Text = "'$($Report.ProfileName)' on this PC"
    $title.FontSize = 20
    $title.FontWeight = [System.Windows.FontWeights]::SemiBold
    $title.TextWrapping = [System.Windows.TextWrapping]::Wrap
    $title.Foreground = $bc.ConvertFromString($titleFg)
    [void]$header.Children.Add($title)

    $summaryText = New-Object System.Windows.Controls.TextBlock
    $summaryText.Margin = [System.Windows.Thickness]::new(0, 6, 0, 0)
    $summaryText.FontSize = 12
    $summaryText.TextWrapping = [System.Windows.TextWrapping]::Wrap
    $summaryText.Foreground = $bc.ConvertFromString($subtleFg)
    $summaryText.Text = Get-WingetterComplianceSummaryText -Report $Report
    $summaryText.Name = "ComplianceSummaryText"
    [void]$header.Children.Add($summaryText)

    if (![string]::IsNullOrWhiteSpace($ScanNote)) {
        $noteText = New-Object System.Windows.Controls.TextBlock
        $noteText.Margin = [System.Windows.Thickness]::new(0, 6, 0, 0)
        $noteText.FontSize = 12
        $noteText.TextWrapping = [System.Windows.TextWrapping]::Wrap
        $noteText.Foreground = $bc.ConvertFromString($warnFg)
        $noteText.Text = $ScanNote
        [void]$header.Children.Add($noteText)
    }

    $missingCount = [int]$Report.Summary.Missing
    $buttonBar = New-Object System.Windows.Controls.StackPanel
    $buttonBar.Orientation = [System.Windows.Controls.Orientation]::Horizontal
    $buttonBar.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Right
    $buttonBar.Margin = [System.Windows.Thickness]::new(0, 12, 0, 0)
    [System.Windows.Controls.DockPanel]::SetDock($buttonBar, [System.Windows.Controls.Dock]::Bottom)
    [void]$root.Children.Add($buttonBar)

    $selectButton = New-Object System.Windows.Controls.Button
    $selectButton.Content = "Select missing ($missingCount)"
    $selectButton.Name = "ComplianceSelectMissingBtn"
    $selectButton.ToolTip = "Tick only the missing apps in the catalog. Nothing runs until you review and install."
    $selectButton.Padding = [System.Windows.Thickness]::new(16, 8, 16, 8)
    $selectButton.Margin = [System.Windows.Thickness]::new(0, 0, 8, 0)
    $selectButton.IsDefault = ($missingCount -gt 0)
    $selectButton.IsEnabled = ($missingCount -gt 0)
    $selectButton.Background = $bc.ConvertFromString($btnRunBg)
    $selectButton.Foreground = [System.Windows.Media.Brushes]::White
    $selectButton.BorderThickness = [System.Windows.Thickness]::new(0)
    $selectButton.Cursor = [System.Windows.Input.Cursors]::Hand
    [void]$buttonBar.Children.Add($selectButton)

    $closeButton = New-Object System.Windows.Controls.Button
    $closeButton.Content = "Close"
    $closeButton.Padding = [System.Windows.Thickness]::new(16, 8, 16, 8)
    $closeButton.IsCancel = $true
    $closeButton.Background = $bc.ConvertFromString($btnCloseBg)
    $closeButton.Foreground = $bc.ConvertFromString($btnCloseFg)
    $closeButton.BorderBrush = $bc.ConvertFromString($btnCloseBd)
    $closeButton.BorderThickness = [System.Windows.Thickness]::new(1)
    $closeButton.Cursor = [System.Windows.Input.Cursors]::Hand
    [void]$buttonBar.Children.Add($closeButton)

    $scroll = New-Object System.Windows.Controls.ScrollViewer
    $scroll.VerticalScrollBarVisibility = [System.Windows.Controls.ScrollBarVisibility]::Auto
    $scroll.Background = $bc.ConvertFromString($scrollBg)
    $scroll.Padding = [System.Windows.Thickness]::new(12, 8, 12, 8)
    [void]$root.Children.Add($scroll)
    $list = New-Object System.Windows.Controls.StackPanel
    $scroll.Content = $list

    # Missing first, since that's the question this window answers.
    foreach ($section in @(
        @("Missing", "Missing"),
        @("UpdateAvailable", "Update available"),
        @("Pinned", "Pinned, update waiting"),
        @("SourceBlocked", "Blocked by source policy"),
        @("Unresolved", "Unresolved"),
        @("Current", "Current")
    )) {
        $rows = @($Report.Packages | Where-Object { [string]$_.State -eq $section[0] })
        if ($rows.Count -eq 0) { continue }
        $sectionHead = New-Object System.Windows.Controls.TextBlock
        $sectionHead.Text = "$($section[1]) ($($rows.Count))"
        $sectionHead.FontSize = 13
        $sectionHead.FontWeight = [System.Windows.FontWeights]::SemiBold
        $sectionHead.Foreground = $bc.ConvertFromString($headFg)
        $sectionHead.Margin = [System.Windows.Thickness]::new(0, 8, 0, 4)
        [void]$list.Children.Add($sectionHead)
        foreach ($row in $rows) {
            $versionText = if ($row.InstalledVersion -and $row.AvailableVersion) { "  $($row.InstalledVersion) to $($row.AvailableVersion)" } elseif ($row.InstalledVersion) { "  $($row.InstalledVersion)" } else { "" }
            $rowText = New-Object System.Windows.Controls.TextBlock
            $rowText.Text = "$($row.Name)  ($($row.PackageId))$versionText"
            $rowText.FontSize = 12
            $rowText.TextWrapping = [System.Windows.TextWrapping]::Wrap
            $rowText.Foreground = $bc.ConvertFromString($nameFg)
            $rowText.Margin = [System.Windows.Thickness]::new(12, 2, 0, 2)
            [void]$list.Children.Add($rowText)
        }
    }

    $selectButton.Add_Click({
        $window.Tag = "SelectMissing"
        $window.Close()
    }.GetNewClosure())

    [PSCustomObject]@{
        Window       = $window
        SummaryText  = $summaryText
        SelectButton = $selectButton
    }
}

function Show-WingetterRunPlanDialog {
    param(
        [object]$RunPlan,
        [System.Windows.Window]$Owner = $null,
        [bool]$IsDark = $true
    )

    $bc = [System.Windows.Media.BrushConverter]::new()
    $winBg    = if ($IsDark) { "#080b14" } else { "#f1f4fa" }
    $titleFg  = if ($IsDark) { "#f1f4fb" } else { "#17243a" }
    $subtleFg = if ($IsDark) { "#aebbd0" } else { "#50637a" }
    $scrollBg = if ($IsDark) { "#0e1526" } else { "#ffffff" }
    $rowBorder = if ($IsDark) { "#52688b" } else { "#a8b6ca" }
    $rowBgRun  = if ($IsDark) { "#111a2d" } else { "#ffffff" }
    $rowBgSkip = if ($IsDark) { "#151f35" } else { "#f5f7fc" }
    $nameFg    = if ($IsDark) { "#f1f4fb" } else { "#17243a" }
    $reasonOk  = if ($IsDark) { "#9db5ff" } else { "#314aa8" }
    $reasonWarn = if ($IsDark) { "#ffbf69" } else { "#b7791f" }
    $statusOk  = if ($IsDark) { "#78ddb1" } else { "#198754" }
    $btnRunBg  = if ($IsDark) { "#4c63d2" } else { "#3f57c5" }
    $btnCancelBg = if ($IsDark) { "#151f35" } else { "#f5f7fc" }
    $btnCancelFg = if ($IsDark) { "#e4eaf6" } else { "#22364d" }
    $btnCancelBd = if ($IsDark) { "#52688b" } else { "#8fa0b8" }
    $chkBorder = if ($IsDark) { "#36506a" } else { "#94abc0" }
    $chkHover  = if ($IsDark) { "#63b7ff" } else { "#0f6fd6" }
    $chkMark   = if ($IsDark) { "#63b7ff" } else { "#0f6fd6" }
    $chkText   = if ($IsDark) { "#dbe7f1" } else { "#22384d" }
    $window = New-Object System.Windows.Window
    $window.Title = "Review Wingetter Run Plan"
    $window.Width = 860
    $window.Height = 560
    $window.MinWidth = 720
    $window.MinHeight = 440
    $window.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterScreen
    $window.Background = $bc.ConvertFromString($winBg)
    $chkStyleXaml = @"
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
    <Style TargetType="CheckBox">
        <Setter Property="Foreground" Value="$chkText"/>
        <Setter Property="Template">
            <Setter.Value>
                <ControlTemplate TargetType="CheckBox">
                    <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                        <Border x:Name="box" Width="18" Height="18" Background="Transparent" BorderBrush="$chkBorder" BorderThickness="1.5" CornerRadius="5" VerticalAlignment="Center">
                            <Path x:Name="mark" Data="M3,8 L7,12 L14,4" Stroke="$chkMark" StrokeThickness="1.8" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Visibility="Collapsed"/>
                        </Border>
                        <ContentPresenter Margin="8,0,0,0" VerticalAlignment="Center" RecognizesAccessKey="True"/>
                    </StackPanel>
                    <ControlTemplate.Triggers>
                        <Trigger Property="IsChecked" Value="True">
                            <Setter TargetName="mark" Property="Visibility" Value="Visible"/>
                        </Trigger>
                        <Trigger Property="IsMouseOver" Value="True">
                            <Setter TargetName="box" Property="BorderBrush" Value="$chkHover"/>
                        </Trigger>
                        <Trigger Property="IsEnabled" Value="False">
                            <Setter Property="Opacity" Value="0.5"/>
                        </Trigger>
                    </ControlTemplate.Triggers>
                </ControlTemplate>
            </Setter.Value>
        </Setter>
    </Style>
</ResourceDictionary>
"@
    try { $window.Resources = [System.Windows.Markup.XamlReader]::Parse($chkStyleXaml) } catch {}
    if ($Owner) {
        $window.Owner = $Owner
        $window.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterOwner
    }

    $root = New-Object System.Windows.Controls.DockPanel
    $root.Margin = [System.Windows.Thickness]::new(18)
    $window.Content = $root

    $header = New-Object System.Windows.Controls.StackPanel
    $header.Margin = [System.Windows.Thickness]::new(0, 0, 0, 12)
    [System.Windows.Controls.DockPanel]::SetDock($header, [System.Windows.Controls.Dock]::Top)
    [void]$root.Children.Add($header)

    $title = New-Object System.Windows.Controls.TextBlock
    $title.Text = "Preflight run plan"
    $title.FontSize = 20
    $title.FontWeight = [System.Windows.FontWeights]::SemiBold
    $title.Foreground = $bc.ConvertFromString($titleFg)
    [void]$header.Children.Add($title)

    $summary = New-Object System.Windows.Controls.TextBlock
    $summary.Margin = [System.Windows.Thickness]::new(0, 6, 0, 0)
    $summary.FontSize = 12
    $summary.Foreground = $bc.ConvertFromString($subtleFg)
    $summary.Text = "$($RunPlan.Summary.runnable) runnable, $($RunPlan.Summary.skipped) skipped, $($RunPlan.Summary.blocked) blocked, $($RunPlan.Summary.current) current."
    $summary.Name = "RunPlanSummaryText"
    [void]$header.Children.Add($summary)

    # Says before the run whether Windows will ask for permission per installer.
    $elevationSummary = [string](Get-WingetterObjectPropertyValue -InputObject $RunPlan -PropertyName "ElevationSummary")
    if (![string]::IsNullOrWhiteSpace($elevationSummary)) {
        $elevationText = New-Object System.Windows.Controls.TextBlock
        $elevationText.Name = "RunPlanElevationText"
        $elevationText.Margin = [System.Windows.Thickness]::new(0, 4, 0, 0)
        $elevationText.FontSize = 12
        $elevationText.TextWrapping = [System.Windows.TextWrapping]::Wrap
        $elevationText.Foreground = $bc.ConvertFromString($subtleFg)
        $elevationText.Text = "$elevationSummary."
        $elevationDetail = [string](Get-WingetterObjectPropertyValue -InputObject $RunPlan -PropertyName "ElevationDetail")
        if (![string]::IsNullOrWhiteSpace($elevationDetail)) { $elevationText.ToolTip = $elevationDetail }
        [System.Windows.Automation.AutomationProperties]::SetName($elevationText, "$elevationSummary. $elevationDetail".Trim())
        [void]$header.Children.Add($elevationText)
    }

    $buttonBar = New-Object System.Windows.Controls.StackPanel
    $buttonBar.Orientation = [System.Windows.Controls.Orientation]::Horizontal
    $buttonBar.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Right
    $buttonBar.Margin = [System.Windows.Thickness]::new(0, 12, 0, 0)
    [System.Windows.Controls.DockPanel]::SetDock($buttonBar, [System.Windows.Controls.Dock]::Bottom)
    [void]$root.Children.Add($buttonBar)

    $runButton = New-Object System.Windows.Controls.Button
    $runButton.Content = "Run Selected"
    $runButton.Padding = [System.Windows.Thickness]::new(16, 8, 16, 8)
    $runButton.Margin = [System.Windows.Thickness]::new(0, 0, 8, 0)
    $runButton.IsDefault = $true
    $runButton.Background = $bc.ConvertFromString($btnRunBg)
    $runButton.Foreground = [System.Windows.Media.Brushes]::White
    $runButton.BorderThickness = [System.Windows.Thickness]::new(0)
    $runButton.Cursor = [System.Windows.Input.Cursors]::Hand
    [void]$buttonBar.Children.Add($runButton)

    $cancelButton = New-Object System.Windows.Controls.Button
    $cancelButton.Content = "Cancel"
    $cancelButton.Padding = [System.Windows.Thickness]::new(16, 8, 16, 8)
    $cancelButton.IsCancel = $true
    $cancelButton.Background = $bc.ConvertFromString($btnCancelBg)
    $cancelButton.Foreground = $bc.ConvertFromString($btnCancelFg)
    $cancelButton.BorderBrush = $bc.ConvertFromString($btnCancelBd)
    $cancelButton.BorderThickness = [System.Windows.Thickness]::new(1)
    $cancelButton.Cursor = [System.Windows.Input.Cursors]::Hand
    [void]$buttonBar.Children.Add($cancelButton)

    $scroll = New-Object System.Windows.Controls.ScrollViewer
    $scroll.VerticalScrollBarVisibility = [System.Windows.Controls.ScrollBarVisibility]::Auto
    $scroll.Background = $bc.ConvertFromString($scrollBg)
    $scroll.Padding = [System.Windows.Thickness]::new(8)
    [void]$root.Children.Add($scroll)

    $list = New-Object System.Windows.Controls.StackPanel
    $scroll.Content = $list
    $checks = New-Object System.Collections.ArrayList

    foreach ($item in @($RunPlan.Packages)) {
        $row = New-Object System.Windows.Controls.Border
        $row.Margin = [System.Windows.Thickness]::new(0, 0, 0, 8)
        $row.Padding = [System.Windows.Thickness]::new(10)
        $row.CornerRadius = [System.Windows.CornerRadius]::new(6)
        $row.BorderThickness = [System.Windows.Thickness]::new(1)
        $row.BorderBrush = $bc.ConvertFromString($rowBorder)
        $row.Background = if ($item.CanRun) { $bc.ConvertFromString($rowBgRun) } else { $bc.ConvertFromString($rowBgSkip) }

        $grid = New-Object System.Windows.Controls.Grid
        $col0 = New-Object System.Windows.Controls.ColumnDefinition; $col0.Width = [System.Windows.GridLength]::Auto
        $col1 = New-Object System.Windows.Controls.ColumnDefinition; $col1.Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
        $col2 = New-Object System.Windows.Controls.ColumnDefinition; $col2.Width = [System.Windows.GridLength]::Auto
        $grid.ColumnDefinitions.Add($col0); $grid.ColumnDefinitions.Add($col1); $grid.ColumnDefinitions.Add($col2)
        $row.Child = $grid

        $check = New-Object System.Windows.Controls.CheckBox
        $check.IsChecked = [bool]$item.SelectedForRun
        $check.IsEnabled = [bool]$item.CanRun
        $check.Tag = $item.PackageId
        $check.Margin = [System.Windows.Thickness]::new(0, 3, 12, 0)
        [System.Windows.Controls.Grid]::SetColumn($check, 0)
        [void]$grid.Children.Add($check)
        [void]$checks.Add($check)

        $textStack = New-Object System.Windows.Controls.StackPanel
        [System.Windows.Controls.Grid]::SetColumn($textStack, 1)
        [void]$grid.Children.Add($textStack)

        $nameText = New-Object System.Windows.Controls.TextBlock
        $nameText.Text = "$($item.Name) [$($item.PackageId)]"
        $nameText.Foreground = $bc.ConvertFromString($nameFg)
        $nameText.FontWeight = [System.Windows.FontWeights]::SemiBold
        $nameText.TextWrapping = [System.Windows.TextWrapping]::Wrap
        [void]$textStack.Children.Add($nameText)

        $detailText = New-Object System.Windows.Controls.TextBlock
        $itemOptionsSummary = if ($item.PSObject.Properties["InstallOptionsSummary"]) { [string]$item.InstallOptionsSummary } else { "" }
        $optionsText = if (![string]::IsNullOrWhiteSpace($itemOptionsSummary)) { "  Options: $itemOptionsSummary" } else { "" }
        $detailText.Text = "Source: $($item.SourceName)  Installed: $($item.InstalledVersion)  Available: $($item.AvailableVersion)  Pin: $($item.PinStatus)$optionsText"
        $detailText.Foreground = $bc.ConvertFromString($subtleFg)
        $detailText.FontSize = 11
        $detailText.Margin = [System.Windows.Thickness]::new(0, 4, 0, 0)
        $detailText.TextWrapping = [System.Windows.TextWrapping]::Wrap
        [void]$textStack.Children.Add($detailText)

        $reasonText = New-Object System.Windows.Controls.TextBlock
        $reasonText.Text = $item.Reason
        $reasonText.Foreground = if ($item.CanRun) { $bc.ConvertFromString($reasonOk) } else { $bc.ConvertFromString($reasonWarn) }
        $reasonText.FontSize = 11
        $reasonText.Margin = [System.Windows.Thickness]::new(0, 4, 0, 0)
        $reasonText.TextWrapping = [System.Windows.TextWrapping]::Wrap
        [void]$textStack.Children.Add($reasonText)

        $status = New-Object System.Windows.Controls.TextBlock
        $status.Text = "$($item.PlannedAction) / $($item.Status)"
        $status.Foreground = if ($item.CanRun) { $bc.ConvertFromString($statusOk) } else { $bc.ConvertFromString($reasonWarn) }
        $status.FontWeight = [System.Windows.FontWeights]::SemiBold
        $status.FontSize = 11
        $status.Margin = [System.Windows.Thickness]::new(12, 2, 0, 0)
        [System.Windows.Controls.Grid]::SetColumn($status, 2)
        [void]$grid.Children.Add($status)

        [void]$list.Children.Add($row)
    }

    $runButton.Add_Click({
        foreach ($item in @($RunPlan.Packages)) {
            $match = @($checks | Where-Object { [string]$_.Tag -eq [string]$item.PackageId } | Select-Object -First 1)
            $item.SelectedForRun = ($match.Count -gt 0 -and [bool]$match[0].IsChecked -and [bool]$item.CanRun)
        }
        $window.DialogResult = $true
        $window.Close()
    }.GetNewClosure())
    $cancelButton.Add_Click({
        $window.DialogResult = $false
        $window.Close()
    }.GetNewClosure())

    return ([bool]$window.ShowDialog())
}

function Add-WingetterUiSmokeFailure {
    param(
        [hashtable]$Ui,
        [string]$Message
    )

    if ($null -ne $Ui -and ![string]::IsNullOrWhiteSpace($Message)) {
        [void]$Ui["SmokeFailures"].Add($Message)
    }
}

function Save-WingetterUiSmokeScreenshot {
    param(
        [hashtable]$Ui,
        [System.Windows.Window]$Window,
        [string]$Name,
        [System.Windows.FrameworkElement]$Element = $Window
    )

    if ($null -eq $Ui -or $null -eq $Element) { return }
    if ([string]::IsNullOrWhiteSpace($Ui["SmokeOutputPath"])) {
        $Ui["SmokeOutputPath"] = (Join-Path ([System.IO.Path]::GetTempPath()) "WingetterUiSmoke")
    }
    New-Item -ItemType Directory -Path $Ui["SmokeOutputPath"] -Force | Out-Null
    $safeName = ($Name -replace '[^\w\.-]', '_')
    if (!$safeName.EndsWith(".png", [System.StringComparison]::OrdinalIgnoreCase)) {
        $safeName = "$safeName.png"
    }
    $path = Join-Path $Ui["SmokeOutputPath"] $safeName

    $Element.InvalidateMeasure()
    $Element.InvalidateArrange()
    $Element.InvalidateVisual()
    [void]$Window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
    $Element.UpdateLayout()
    $width = [int][math]::Max(1, [math]::Ceiling($Element.ActualWidth))
    $height = [int][math]::Max(1, [math]::Ceiling($Element.ActualHeight))
    if ($width -lt 100 -or $height -lt 100) {
        Add-WingetterUiSmokeFailure -Ui $Ui -Message "Screenshot target '$Name' rendered at ${width}x${height}."
        return
    }

    $bitmap = [System.Windows.Media.Imaging.RenderTargetBitmap]::new(
        $width,
        $height,
        96,
        96,
        [System.Windows.Media.PixelFormats]::Pbgra32
    )
    $drawing = New-Object System.Windows.Media.DrawingVisual
    $context = $drawing.RenderOpen()
    try {
        $brush = New-Object System.Windows.Media.VisualBrush($Element)
        $brush.Stretch = [System.Windows.Media.Stretch]::Fill
        $context.DrawRectangle($brush, $null, [System.Windows.Rect]::new(0, 0, $width, $height))
    } finally {
        $context.Close()
    }
    $bitmap.Render($drawing)
    $encoder = [System.Windows.Media.Imaging.PngBitmapEncoder]::new()
    $encoder.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
    $stream = [System.IO.File]::Create($path)
    try {
        $encoder.Save($stream)
    } finally {
        $stream.Dispose()
    }
    [void]$Ui["SmokeScreenshots"].Add($path)
}

function Get-WingetterUiSmokeBounds {
    param(
        [System.Windows.Window]$Window,
        [System.Windows.FrameworkElement]$Element
    )

    if ($null -eq $Element -or $null -eq $Window) { return $null }
    if ($Element.Visibility -ne [System.Windows.Visibility]::Visible) { return $null }
    if ($Element.ActualWidth -le 0 -or $Element.ActualHeight -le 0) { return $null }
    try {
        $transform = $Element.TransformToAncestor($Window)
        return $transform.TransformBounds([System.Windows.Rect]::new(0, 0, $Element.ActualWidth, $Element.ActualHeight))
    } catch {
        return $null
    }
}

function Test-WingetterUiSmokeAccessibleName {
    param(
        [hashtable]$Ui,
        [string]$Name,
        [System.Windows.Controls.Control]$Control
    )

    if ($null -eq $Control) {
        Add-WingetterUiSmokeFailure -Ui $Ui -Message "Smoke control '$Name' was not found."
        return
    }

    $automationName = [System.Windows.Automation.AutomationProperties]::GetName($Control)
    $text = ""
    if ($Control.PSObject.Properties["Content"]) {
        $text = [string]$Control.Content
    } elseif ($Control.PSObject.Properties["Text"]) {
        $text = [string]$Control.Text
    }
    $toolTip = ""
    try { $toolTip = [string]$Control.ToolTip } catch {}

    if ([string]::IsNullOrWhiteSpace($automationName) -and
        [string]::IsNullOrWhiteSpace($text) -and
        [string]::IsNullOrWhiteSpace($toolTip)) {
        Add-WingetterUiSmokeFailure -Ui $Ui -Message "Smoke control '$Name' has no screen-reader label source."
    }
}

function Test-WingetterUiSmokeBounds {
    param(
        [hashtable]$Ui,
        [System.Windows.Window]$Window,
        [string]$Name,
        [System.Windows.FrameworkElement]$Element
    )

    $bounds = Get-WingetterUiSmokeBounds -Window $Window -Element $Element
    if ($null -eq $bounds) {
        Add-WingetterUiSmokeFailure -Ui $Ui -Message "Smoke control '$Name' did not produce visible bounds."
        return
    }
    if ($bounds.Width -lt 10 -or $bounds.Height -lt 10) {
        Add-WingetterUiSmokeFailure -Ui $Ui -Message "Smoke control '$Name' rendered too small ($([math]::Round($bounds.Width))x$([math]::Round($bounds.Height)))."
        return
    }

    $windowWidth = [math]::Max(1, $Window.ActualWidth)
    $windowHeight = [math]::Max(1, $Window.ActualHeight)
    if ($bounds.Right -gt ($windowWidth + 2) -or $bounds.Bottom -gt ($windowHeight + 2) -or $bounds.Left -lt -2 -or $bounds.Top -lt -2) {
        Add-WingetterUiSmokeFailure -Ui $Ui -Message "Smoke control '$Name' rendered outside the window bounds."
    }
}

function Test-WingetterUiSmokeNoOverlap {
    param(
        [hashtable]$Ui,
        [System.Windows.Window]$Window,
        [object[]]$NamedControls
    )

    $visibleRects = [System.Collections.ArrayList]::new()
    foreach ($entry in @($NamedControls)) {
        $bounds = Get-WingetterUiSmokeBounds -Window $Window -Element $entry.Control
        if ($null -ne $bounds) {
            [void]$visibleRects.Add([PSCustomObject]@{ Name = [string]$entry.Name; Rect = $bounds })
        }
    }
    for ($i = 0; $i -lt $visibleRects.Count; $i++) {
        for ($j = $i + 1; $j -lt $visibleRects.Count; $j++) {
            $intersection = [System.Windows.Rect]::Intersect($visibleRects[$i].Rect, $visibleRects[$j].Rect)
            if (!$intersection.IsEmpty -and $intersection.Width -gt 2 -and $intersection.Height -gt 2) {
                Add-WingetterUiSmokeFailure -Ui $Ui -Message "Smoke controls '$($visibleRects[$i].Name)' and '$($visibleRects[$j].Name)' overlap."
            }
        }
    }
}

function Test-WingetterUiSmokeBaseline {
    param(
        [hashtable]$Ui,
        [System.Windows.Window]$Window,
        [hashtable]$Controls
    )

    foreach ($entry in @(
        @{ Name = "ModeBtn"; Control = $Controls["ModeBtn"] },
        @{ Name = "SearchBox"; Control = $Controls["SearchBox"] },
        @{ Name = "GalleryBtn"; Control = $Controls["GalleryBtn"] },
        @{ Name = "UpdateAllBtn"; Control = $Controls["UpdateAllBtn"] },
        @{ Name = "InstallBtn"; Control = $Controls["InstallBtn"] },
        @{ Name = "GroupCombo"; Control = $Controls["GroupCombo"] }
    )) {
        Test-WingetterUiSmokeAccessibleName -Ui $Ui -Name $entry.Name -Control $entry.Control
        Test-WingetterUiSmokeBounds -Ui $Ui -Window $Window -Name $entry.Name -Element $entry.Control
    }
    Test-WingetterUiSmokeNoOverlap -Ui $Ui -Window $Window -NamedControls @(
        @{ Name = "ModeBtn"; Control = $Controls["ModeBtn"] },
        @{ Name = "GalleryBtn"; Control = $Controls["GalleryBtn"] },
        @{ Name = "UpdateAllBtn"; Control = $Controls["UpdateAllBtn"] },
        @{ Name = "InstallBtn"; Control = $Controls["InstallBtn"] },
        @{ Name = "SearchBox"; Control = $Controls["SearchBox"] }
    )
}

function Test-WingetterUiSmokeSearchResults {
    param(
        [hashtable]$Ui,
        [string]$Query
    )

    # Every card must show exactly its matching rows, best score first and in
    # catalog order within a score, whatever the filter decided not to re-stack.
    # A row whose name holds the query has to be among them, which is read from
    # the query here and not from what the filter last scored.
    $needle = $Query.Trim().ToLowerInvariant()
    $shownTotal = 0
    foreach ($cat in $Ui["Categories"]) {
        $entryByBorder = @{}
        $expectedShown = 0
        foreach ($appEntry in $cat["Apps"]) {
            $entryByBorder[[System.Runtime.CompilerServices.RuntimeHelpers]::GetHashCode($appEntry["Border"])] = $appEntry
            if ([int]$appEntry["SearchScore"] -gt 0) { $expectedShown++ }
            if ($needle.Length -gt 0 -and ([string]$appEntry["Name"]).ToLowerInvariant().Contains($needle) -and $appEntry["Border"].Visibility -ne [System.Windows.Visibility]::Visible) {
                Add-WingetterUiSmokeFailure -Ui $Ui -Message "Search '$Query' hides '$($appEntry["WingetId"])', whose name contains it."
            }
        }

        $shownRows = 0
        $previousScore = [int]::MaxValue
        $previousIndex = -1
        foreach ($child in $cat["AppsStack"].Children) {
            if ($child.Visibility -ne [System.Windows.Visibility]::Visible) { continue }
            $shownRows++
            $appEntry = $entryByBorder[[System.Runtime.CompilerServices.RuntimeHelpers]::GetHashCode($child)]
            if ($null -eq $appEntry) {
                Add-WingetterUiSmokeFailure -Ui $Ui -Message "Search '$Query' left an unknown row in a category card."
                continue
            }
            $score = [int]$appEntry["SearchScore"]
            $catalogIndex = [int]$appEntry["OriginalIndex"]
            if ($score -le 0) {
                Add-WingetterUiSmokeFailure -Ui $Ui -Message "Search '$Query' shows '$($appEntry["WingetId"])', which does not match."
            } elseif ($score -gt $previousScore -or ($score -eq $previousScore -and $catalogIndex -lt $previousIndex)) {
                Add-WingetterUiSmokeFailure -Ui $Ui -Message "Search '$Query' lists '$($appEntry["WingetId"])' out of rank order."
            }
            $previousScore = $score
            $previousIndex = $catalogIndex
        }
        if ($shownRows -ne $expectedShown) {
            Add-WingetterUiSmokeFailure -Ui $Ui -Message "Search '$Query' shows $shownRows rows in a card that has $expectedShown matches."
        }
        $shownTotal += $shownRows
    }
    return $shownTotal
}

function Invoke-WingetterUiSmokeButtonClick {
    param(
        [hashtable]$Ui,
        [System.Windows.Controls.Button]$Button
    )

    if ($null -eq $Button) {
        Add-WingetterUiSmokeFailure -Ui $Ui -Message "Smoke tried to click a missing button."
        return
    }
    $clickArgs = [System.Windows.RoutedEventArgs]::new([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)
    $Button.RaiseEvent($clickArgs)
}

function Add-WingetterUiSmokeInstalledFixtures {
    param([hashtable]$Ui)

    $fixtureApps = [System.Collections.ArrayList]::new()
    foreach ($category in $Script:SoftwareDatabase.Keys) {
        foreach ($app in @($Script:SoftwareDatabase[$category])) {
            if ($fixtureApps.Count -lt 3) {
                [void]$fixtureApps.Add($app)
            }
        }
        if ($fixtureApps.Count -ge 3) { break }
    }

    $fixtureIds = @{}
    foreach ($app in @($fixtureApps)) {
        $sourceName = Get-WingetterPackageCatalogSourceName -App $app -DefaultSource $Ui["PackageSource"].Name
        $Ui["InstalledIds"][[string]$app.WingetId] = [PSCustomObject]@{
            PackageId         = [string]$app.WingetId
            Name              = [string]$app.Name
            Source            = $sourceName
            SourceName        = $sourceName
            Scope             = "User"
            InstalledVersion  = "1.0.0"
            AvailableVersion  = "1.0.1"
            IsUpdateAvailable = $true
        }
        $fixtureIds[[string]$app.WingetId] = $true
    }

    $appIndex = 0
    $themeName = if ($Ui["IsDark"]) { "Dark" } else { "Light" }
    $theme = $Ui["Themes"][$themeName]
    $brush = [System.Windows.Media.BrushConverter]::new()
    foreach ($category in $Script:SoftwareDatabase.Keys) {
        foreach ($app in @($Script:SoftwareDatabase[$category])) {
            if ($fixtureIds.ContainsKey([string]$app.WingetId)) {
                try {
                    $Ui["Elements"]["InstalledDots"][$appIndex].Visibility = [System.Windows.Visibility]::Visible
                    $Ui["Elements"]["AppLabels"][$appIndex].Foreground = $brush.ConvertFromString($theme["AppSubtleText"])
                    $Ui["Elements"]["AppBorders"][$appIndex].Opacity = 0.55
                } catch {}
            }
            $appIndex++
        }
    }
}

function Show-WinGetInstallerGUI {
    [CmdletBinding()]
    param(
        [switch]$SmokeTest,
        [string]$SmokeOutputPath = (Join-Path ([System.IO.Path]::GetTempPath()) "WingetterUiSmoke")
    )

    # Shared mutable state - local hashtable captured by closures
    $ui = @{
        AllCheckboxes = @{}
        Cancelled     = $false
        OperationRunning = $false
        PackageOperationRunning = $false
        CacheDownloadRunning = $false
        OperationWorker = $null
        OperationTimer = $null
        OperationCancelToken = $null
        IsDark        = $true
        HoverBg       = "#11263a"
        SelectedBg    = "#15334b"
        Themes        = $Script:Themes
        Categories    = [System.Collections.ArrayList]::new()
        IconQueue     = [System.Collections.ArrayList]::new()
        SmokeTest     = [bool]$SmokeTest
        SmokeOutputPath = $SmokeOutputPath
        SmokeFailures = [System.Collections.Generic.List[string]]::new()
        InstalledScanState = "Running"
        SmokeScreenshots = [System.Collections.Generic.List[string]]::new()
        SmokeStep = "not started"
        Elements      = @{
            CategoryCards   = [System.Collections.ArrayList]::new()
            CategoryHeaders = [System.Collections.ArrayList]::new()
            CategoryTitles  = [System.Collections.ArrayList]::new()
            CategoryAlls    = [System.Collections.ArrayList]::new()
            CountBadges     = [System.Collections.ArrayList]::new()
            CountTexts      = [System.Collections.ArrayList]::new()
            AppBorders      = [System.Collections.ArrayList]::new()
            AppLabels       = [System.Collections.ArrayList]::new()
            AppStatusBadges = [System.Collections.ArrayList]::new()
            AppStatusTexts  = [System.Collections.ArrayList]::new()
            SecButtons      = [System.Collections.ArrayList]::new()
            FooterChecks    = [System.Collections.ArrayList]::new()
            CollapseArrows  = [System.Collections.ArrayList]::new()
            InstalledDots   = [System.Collections.ArrayList]::new()
            SidebarButtons  = [System.Collections.ArrayList]::new()
            SidebarCounts   = [System.Collections.ArrayList]::new()
            SidebarRows     = [System.Collections.ArrayList]::new()
        }
    }

    $XAML = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Wingetter v$Script:WingetterVersion - Curated Windows App Installs and Updates"
        Height="920" Width="1450" MinHeight="720" MinWidth="1080"
        WindowStartupLocation="CenterScreen" Background="#071018"
        FontFamily="Segoe UI" SnapsToDevicePixels="True" UseLayoutRounding="True"
        TextOptions.TextFormattingMode="Display" TextOptions.TextRenderingMode="ClearType">
    <Window.Resources>
        <!-- Theme brush resources (updated dynamically by ApplyTheme) -->
        <SolidColorBrush x:Key="ComboBg" Color="#08131f"/>
        <SolidColorBrush x:Key="ComboBorder" Color="#24374a"/>
        <SolidColorBrush x:Key="ComboPopupBg" Color="#0b1725"/>
        <SolidColorBrush x:Key="ComboArrow" Color="#7a90a6"/>
        <SolidColorBrush x:Key="ComboItemHover" Color="#102133"/>
        <SolidColorBrush x:Key="ComboItemText" Color="#dbe7f1"/>
        <SolidColorBrush x:Key="ComboDisabledText" Color="#5f7489"/>
        <SolidColorBrush x:Key="ScrollThumbBg" Color="#27405a"/>
        <SolidColorBrush x:Key="ScrollThumbHover" Color="#3b5d7f"/>
        <SolidColorBrush x:Key="DividerBrush" Color="#223247"/>
        <SolidColorBrush x:Key="ChkBorder" Color="#36506a"/>
        <SolidColorBrush x:Key="ChkBorderHover" Color="#63b7ff"/>
        <SolidColorBrush x:Key="ChkMark" Color="#63b7ff"/>
        <SolidColorBrush x:Key="ChkText" Color="#dbe7f1"/>
        <SolidColorBrush x:Key="BtnDisabledBg" Color="#445265"/>
        <SolidColorBrush x:Key="UpdateBtnBg" Color="#d97706"/>
        <SolidColorBrush x:Key="UpdateBtnHover" Color="#f59e0b"/>
        <SolidColorBrush x:Key="AccentGreenBg" Color="#1fb879"/>
        <SolidColorBrush x:Key="AccentGreenHover" Color="#34d399"/>
        <SolidColorBrush x:Key="SurfaceBg" Color="#0e1526"/>
        <SolidColorBrush x:Key="SurfaceRaisedBg" Color="#111a2d"/>
        <SolidColorBrush x:Key="SurfaceBorder" Color="#52688b"/>
        <SolidColorBrush x:Key="PrimaryText" Color="#f1f4fb"/>
        <SolidColorBrush x:Key="SecondaryText" Color="#aebbd0"/>
        <SolidColorBrush x:Key="AccentText" Color="#9db5ff"/>
        <SolidColorBrush x:Key="SidebarText" Color="#c4cee0"/>
        <SolidColorBrush x:Key="SidebarHover" Color="#17243e"/>
        <SolidColorBrush x:Key="SidebarActive" Color="#20345f"/>
        <!-- Toolbar / secondary button style -->
        <Style x:Key="ToolBtn" TargetType="Button">
            <Setter Property="Background" Value="#102133"/>
            <Setter Property="Foreground" Value="#dbe7f1"/>
            <Setter Property="BorderBrush" Value="#23374c"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Padding" Value="12,8"/>
            <Setter Property="MinHeight" Value="34"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Grid>
                            <Border x:Name="bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="10" Padding="{TemplateBinding Padding}">
                                <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                            </Border>
                            <Border x:Name="hover" Background="White" Opacity="0" CornerRadius="10" IsHitTestVisible="False"/>
                        </Grid>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="hover" Property="Opacity" Value="0.06"/>
                                <Setter TargetName="bd" Property="BorderBrush" Value="{DynamicResource ChkBorderHover}"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter TargetName="hover" Property="Opacity" Value="0.12"/>
                            </Trigger>
                            <Trigger Property="IsKeyboardFocused" Value="True">
                                <Setter TargetName="bd" Property="BorderBrush" Value="{DynamicResource ChkBorderHover}"/>
                                <Setter TargetName="bd" Property="BorderThickness" Value="1.5"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter TargetName="bd" Property="Opacity" Value="0.38"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <!-- ComboBox ToggleButton template -->
        <ControlTemplate x:Key="ComboToggle" TargetType="ToggleButton">
            <Grid>
                <Grid.ColumnDefinitions>
                    <ColumnDefinition/>
                    <ColumnDefinition Width="26"/>
                </Grid.ColumnDefinitions>
                <Border x:Name="bd" Grid.ColumnSpan="2" Background="{DynamicResource ComboBg}" BorderBrush="{DynamicResource ComboBorder}" BorderThickness="1" CornerRadius="10"/>
                <Border x:Name="hv" Grid.ColumnSpan="2" Background="White" Opacity="0" CornerRadius="10" IsHitTestVisible="False"/>
                <Path x:Name="arrow" Grid.Column="1" Fill="{DynamicResource ComboArrow}" HorizontalAlignment="Center" VerticalAlignment="Center" Data="M0,0 L4,4 L8,0 Z"/>
            </Grid>
            <ControlTemplate.Triggers>
                <Trigger Property="IsMouseOver" Value="True">
                    <Setter TargetName="hv" Property="Opacity" Value="0.05"/>
                    <Setter TargetName="bd" Property="BorderBrush" Value="{DynamicResource ChkBorderHover}"/>
                </Trigger>
                <Trigger Property="IsKeyboardFocused" Value="True">
                    <Setter TargetName="bd" Property="BorderBrush" Value="{DynamicResource ChkBorderHover}"/>
                    <Setter TargetName="bd" Property="BorderThickness" Value="1.5"/>
                </Trigger>
            </ControlTemplate.Triggers>
        </ControlTemplate>
        <!-- Full ComboBox ControlTemplate (dark mode safe - popup + togglebutton + items) -->
        <Style TargetType="ComboBox">
            <Setter Property="Foreground" Value="{DynamicResource ComboItemText}"/>
            <Setter Property="SnapsToDevicePixels" Value="True"/>
            <Setter Property="Height" Value="36"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ComboBox">
                        <Grid>
                            <ToggleButton x:Name="ToggleButton" Template="{StaticResource ComboToggle}" Focusable="True" IsChecked="{Binding IsDropDownOpen, Mode=TwoWay, RelativeSource={RelativeSource TemplatedParent}}" ClickMode="Press"/>
                            <ContentPresenter x:Name="ContentSite" IsHitTestVisible="False" Content="{TemplateBinding SelectionBoxItem}" ContentTemplate="{TemplateBinding SelectionBoxItemTemplate}" Margin="12,5,28,5" VerticalAlignment="Center" HorizontalAlignment="Left"/>
                            <Popup x:Name="Popup" Placement="Bottom" IsOpen="{TemplateBinding IsDropDownOpen}" AllowsTransparency="True" Focusable="False" PopupAnimation="Fade">
                                <Grid x:Name="DropDown" SnapsToDevicePixels="True" MinWidth="{TemplateBinding ActualWidth}" MaxHeight="{TemplateBinding MaxDropDownHeight}">
                                    <Border Background="{DynamicResource ComboPopupBg}" BorderBrush="{DynamicResource ComboBorder}" BorderThickness="1" CornerRadius="10" Margin="0,4,0,0" Padding="4">
                                        <ScrollViewer SnapsToDevicePixels="True">
                                            <StackPanel IsItemsHost="True" KeyboardNavigation.DirectionalNavigation="Contained"/>
                                        </ScrollViewer>
                                    </Border>
                                </Grid>
                            </Popup>
                        </Grid>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <!-- ComboBoxItem -->
        <Style TargetType="ComboBoxItem">
            <Setter Property="Foreground" Value="{DynamicResource ComboItemText}"/>
            <Setter Property="Padding" Value="10,7"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ComboBoxItem">
                        <Border x:Name="Bd" Background="Transparent" Padding="{TemplateBinding Padding}" CornerRadius="8">
                            <ContentPresenter/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsHighlighted" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="{DynamicResource ComboItemHover}"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter Property="Foreground" Value="{DynamicResource ComboDisabledText}"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <!-- Vertical ScrollBar -->
        <Style x:Key="SlimThumb" TargetType="Thumb">
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Thumb">
                        <Border x:Name="tb" Background="{DynamicResource ScrollThumbBg}" CornerRadius="6" Margin="2"/>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="tb" Property="Background" Value="{DynamicResource ScrollThumbHover}"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <Style TargetType="ScrollBar">
            <Setter Property="Background" Value="Transparent"/>
            <Style.Triggers>
                <Trigger Property="Orientation" Value="Vertical">
                    <Setter Property="Width" Value="12"/>
                    <Setter Property="Template">
                        <Setter.Value>
                            <ControlTemplate TargetType="ScrollBar">
                                <Track x:Name="PART_Track" IsDirectionReversed="True">
                                    <Track.Thumb>
                                        <Thumb Style="{StaticResource SlimThumb}"/>
                                    </Track.Thumb>
                                </Track>
                            </ControlTemplate>
                        </Setter.Value>
                    </Setter>
                </Trigger>
                <Trigger Property="Orientation" Value="Horizontal">
                    <Setter Property="Height" Value="12"/>
                    <Setter Property="Template">
                        <Setter.Value>
                            <ControlTemplate TargetType="ScrollBar">
                                <Track x:Name="PART_Track" IsDirectionReversed="False">
                                    <Track.Thumb>
                                        <Thumb Style="{StaticResource SlimThumb}"/>
                                    </Track.Thumb>
                                </Track>
                            </ControlTemplate>
                        </Setter.Value>
                    </Setter>
                </Trigger>
            </Style.Triggers>
        </Style>
        <!-- Rounded ProgressBar -->
        <Style TargetType="ProgressBar">
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ProgressBar">
                        <Grid>
                            <Border x:Name="PART_Track" Background="{TemplateBinding Background}" CornerRadius="4"/>
                            <Border x:Name="PART_Indicator" HorizontalAlignment="Left" CornerRadius="4" Background="{TemplateBinding Foreground}"/>
                        </Grid>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <!-- Dark CheckBox -->
        <Style TargetType="CheckBox">
            <Setter Property="Foreground" Value="{DynamicResource ChkText}"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="CheckBox">
                        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                            <Border x:Name="box" Width="18" Height="18" Background="Transparent" BorderBrush="{DynamicResource ChkBorder}" BorderThickness="1.5" CornerRadius="5" VerticalAlignment="Center">
                                <Path x:Name="mark" Data="M3,8 L7,12 L14,4" Stroke="{DynamicResource ChkMark}" StrokeThickness="1.8" StrokeStartLineCap="Round" StrokeEndLineCap="Round" Visibility="Collapsed"/>
                            </Border>
                            <ContentPresenter Margin="8,0,0,0" VerticalAlignment="Center" RecognizesAccessKey="True"/>
                        </StackPanel>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsChecked" Value="True">
                                <Setter TargetName="mark" Property="Visibility" Value="Visible"/>
                            </Trigger>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="box" Property="BorderBrush" Value="{DynamicResource ChkBorderHover}"/>
                            </Trigger>
                            <Trigger Property="IsKeyboardFocused" Value="True">
                                <Setter TargetName="box" Property="BorderBrush" Value="{DynamicResource ChkBorderHover}"/>
                                <Setter TargetName="box" Property="BorderThickness" Value="2"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter Property="Opacity" Value="0.48"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <!-- Navigation rail buttons for the workspace pages. -->
        <Style x:Key="NavBtn" TargetType="Button">
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="Foreground" Value="{DynamicResource SidebarText}"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="Padding" Value="10,9"/>
            <Setter Property="Margin" Value="8,2"/>
            <Setter Property="HorizontalContentAlignment" Value="Left"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="bd" Background="{TemplateBinding Background}" CornerRadius="8" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="bd" Property="Background" Value="{DynamicResource SidebarHover}"/>
                            </Trigger>
                            <Trigger Property="IsKeyboardFocused" Value="True">
                                <Setter TargetName="bd" Property="BorderBrush" Value="{DynamicResource ChkBorderHover}"/>
                                <Setter TargetName="bd" Property="BorderThickness" Value="1"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter TargetName="bd" Property="Opacity" Value="0.45"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <Style x:Key="PageActionBtn" TargetType="Button" BasedOn="{StaticResource ToolBtn}">
            <Setter Property="Background" Value="{DynamicResource SurfaceRaisedBg}"/>
            <Setter Property="Foreground" Value="{DynamicResource PrimaryText}"/>
            <Setter Property="BorderBrush" Value="{DynamicResource SurfaceBorder}"/>
            <Setter Property="Padding" Value="12,8"/>
            <Setter Property="MinHeight" Value="34"/>
        </Style>
    </Window.Resources>
    <Grid x:Name="AppRoot">
        <Grid.ColumnDefinitions>
            <ColumnDefinition Width="118"/>
            <ColumnDefinition Width="*"/>
        </Grid.ColumnDefinitions>
        <Border x:Name="NavRail" Grid.Column="0" Background="#0b1020" BorderBrush="#435572" BorderThickness="0,0,1,0">
            <Grid>
                <Grid.RowDefinitions>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="*"/>
                    <RowDefinition Height="Auto"/>
                </Grid.RowDefinitions>
                <StackPanel Grid.Row="0" Margin="10,18,10,16">
                    <Border x:Name="NavBrandMark" Width="36" Height="36" HorizontalAlignment="Left" CornerRadius="9" Background="#4c63d2">
                        <TextBlock Text="W" FontSize="20" FontWeight="Bold" Foreground="White" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                    </Border>
                    <TextBlock x:Name="NavBrandTitle" Text="Wingetter" FontSize="12" FontWeight="SemiBold" Foreground="#f1f4fb" Margin="2,10,0,0"/>
                    <TextBlock x:Name="NavBrandVersion" Text="v$Script:WingetterVersion" FontSize="9.5" Foreground="#9cabc2" Margin="2,2,0,0"/>
                </StackPanel>
                <StackPanel Grid.Row="1">
                    <TextBlock Text="WORKSPACE" FontSize="9" FontWeight="SemiBold" Foreground="#7486a0" Margin="18,2,0,8"/>
                    <Button x:Name="NavExploreBtn" Style="{StaticResource NavBtn}" AutomationProperties.Name="Explore page">
                        <StackPanel Orientation="Horizontal"><TextBlock Text="&#xE80F;" FontFamily="Segoe MDL2 Assets" FontSize="13" Width="20"/><TextBlock Text="Explore" FontSize="11.5"/></StackPanel>
                    </Button>
                    <Button x:Name="NavInstalledBtn" Style="{StaticResource NavBtn}" AutomationProperties.Name="Installed page">
                        <StackPanel Orientation="Horizontal"><TextBlock Text="&#xE7B8;" FontFamily="Segoe MDL2 Assets" FontSize="13" Width="20"/><TextBlock Text="Installed" FontSize="11.5"/></StackPanel>
                    </Button>
                    <Button x:Name="NavUpdatesBtn" Style="{StaticResource NavBtn}" AutomationProperties.Name="Updates page">
                        <StackPanel Orientation="Horizontal"><TextBlock Text="&#xE895;" FontFamily="Segoe MDL2 Assets" FontSize="13" Width="20"/><TextBlock Text="Updates" FontSize="11.5"/></StackPanel>
                    </Button>
                    <Button x:Name="NavProfilesBtn" Style="{StaticResource NavBtn}" AutomationProperties.Name="Profiles page">
                        <StackPanel Orientation="Horizontal"><TextBlock Text="&#xE77B;" FontFamily="Segoe MDL2 Assets" FontSize="13" Width="20"/><TextBlock Text="Profiles" FontSize="11.5"/></StackPanel>
                    </Button>
                    <Button x:Name="NavPolicyBtn" Style="{StaticResource NavBtn}" AutomationProperties.Name="Policy page">
                        <StackPanel Orientation="Horizontal"><TextBlock Text="&#xE72E;" FontFamily="Segoe MDL2 Assets" FontSize="13" Width="20"/><TextBlock Text="Policy" FontSize="11.5"/></StackPanel>
                    </Button>
                    <Button x:Name="NavDiagnosticsBtn" Style="{StaticResource NavBtn}" AutomationProperties.Name="Diagnostics page">
                        <StackPanel Orientation="Horizontal"><TextBlock Text="&#xE9D9;" FontFamily="Segoe MDL2 Assets" FontSize="13" Width="20"/><TextBlock Text="Diagnostics" FontSize="11.5"/></StackPanel>
                    </Button>
                </StackPanel>
                <StackPanel Grid.Row="2" Margin="0,0,0,14">
                    <Border Height="1" Background="{DynamicResource DividerBrush}" Margin="18,0,18,8"/>
                    <Button x:Name="NavSettingsBtn" Style="{StaticResource NavBtn}" AutomationProperties.Name="Settings page">
                        <StackPanel Orientation="Horizontal"><TextBlock Text="&#xE713;" FontFamily="Segoe MDL2 Assets" FontSize="13" Width="20"/><TextBlock Text="Settings" FontSize="11.5"/></StackPanel>
                    </Button>
                    <Button x:Name="NavAboutBtn" Style="{StaticResource NavBtn}" AutomationProperties.Name="About page">
                        <StackPanel Orientation="Horizontal"><TextBlock Text="&#xE946;" FontFamily="Segoe MDL2 Assets" FontSize="13" Width="20"/><TextBlock Text="About" FontSize="11.5"/></StackPanel>
                    </Button>
                </StackPanel>
            </Grid>
        </Border>
        <Grid x:Name="MainShell" Grid.Column="1">
        <Grid.ColumnDefinitions>
            <ColumnDefinition Width="*"/>
            <ColumnDefinition Width="320"/>
        </Grid.ColumnDefinitions>
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <!-- Top gradient accent bar -->
        <Border x:Name="AccentBar" Grid.Row="0" Grid.ColumnSpan="2" Height="4">
            <Border.Background>
                <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
                    <GradientStop Color="#3da4ff" Offset="0"/>
                    <GradientStop Color="#7dd3fc" Offset="0.58"/>
                    <GradientStop Color="#22c55e" Offset="1"/>
                </LinearGradientBrush>
            </Border.Background>
        </Border>
        <Border x:Name="HeaderBorder" Grid.Row="1" Grid.ColumnSpan="2" Background="#08131f" Padding="28,20,28,18">
            <Grid>
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="*"/>
                    <ColumnDefinition Width="Auto"/>
                </Grid.ColumnDefinitions>
                <StackPanel Grid.Column="0">
                    <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                        <TextBlock x:Name="HeaderTitle" Text="Wingetter" FontSize="30" FontWeight="Bold">
                            <TextBlock.Foreground>
                                <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
                                    <GradientStop Color="#8cd2ff" Offset="0"/>
                                    <GradientStop Color="#d3f1ff" Offset="1"/>
                                </LinearGradientBrush>
                            </TextBlock.Foreground>
                        </TextBlock>
                        <Border x:Name="VersionPill" Margin="10,0,0,2" Padding="8,3" CornerRadius="8" Background="#102133" BorderBrush="#24374a" BorderThickness="1">
                            <TextBlock x:Name="HeaderVersion" Text="v$Script:WingetterVersion" FontSize="11" FontWeight="SemiBold" Foreground="#7a90a6"/>
                        </Border>
                        <TextBlock x:Name="UpdateNoticeText" Margin="12,0,0,5" VerticalAlignment="Bottom" FontSize="11.5" Visibility="Collapsed"><Hyperlink x:Name="UpdateNoticeLink" Foreground="#8fc4ff" ToolTip="Open the release page in your browser"><Run x:Name="UpdateNoticeRun" Text="A newer Wingetter is available"/></Hyperlink></TextBlock>
                    </StackPanel>
                    <TextBlock x:Name="HeaderSubtitle" Text="Curated winget installs, reusable package groups, and cleaner Windows setup flows." FontSize="13" Foreground="#8ca0b7" Margin="0,8,0,0"/>
                </StackPanel>
                <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Top">
                    <Border x:Name="CountPill" Background="#0d1f30" BorderBrush="#22405a" BorderThickness="1" CornerRadius="10" Padding="14,9" Margin="0,0,10,0">
                        <StackPanel Orientation="Horizontal">
                            <TextBlock x:Name="CountLabel1" Text="Selected" Foreground="#c4d2df" FontSize="12" Margin="0,0,7,0"/>
                            <TextBlock x:Name="SelectedCount" Text="0" Foreground="#2bd28f" FontSize="14" FontWeight="Bold"/>
                        </StackPanel>
                    </Border>
                    <Border x:Name="StatusPill" Background="#0d1f30" BorderBrush="#22405a" BorderThickness="1" CornerRadius="10" Padding="14,9" Margin="0,0,10,0">
                        <StackPanel Orientation="Horizontal">
                            <Ellipse x:Name="WinGetDot" Width="10" Height="10" Fill="#ff9d2f" Margin="0,0,8,0" VerticalAlignment="Center"/>
                            <TextBlock x:Name="WinGetStatus" Text="Checking WinGet..." Foreground="#c4d2df" FontSize="12.5" VerticalAlignment="Center"/>
                        </StackPanel>
                    </Border>
                    <Button x:Name="ModeBtn" Width="44" Height="44" Cursor="Hand" ToolTip="Switch between dark and light mode" AutomationProperties.Name="Switch between dark and light mode">
                        <Button.Template>
                            <ControlTemplate TargetType="Button">
                                <Border x:Name="modeBorder" Background="#102133" BorderBrush="#24374a" BorderThickness="1" CornerRadius="10">
                                    <TextBlock Text="&#xE706;" FontFamily="Segoe MDL2 Assets" FontSize="16" Foreground="#dbe7f1" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                                </Border>
                                <ControlTemplate.Triggers>
                                    <Trigger Property="IsMouseOver" Value="True">
                                        <Setter TargetName="modeBorder" Property="BorderBrush" Value="{DynamicResource ChkBorderHover}"/>
                                    </Trigger>
                                    <Trigger Property="IsKeyboardFocused" Value="True">
                                        <Setter TargetName="modeBorder" Property="BorderBrush" Value="{DynamicResource ChkBorderHover}"/>
                                        <Setter TargetName="modeBorder" Property="BorderThickness" Value="1.5"/>
                                    </Trigger>
                                </ControlTemplate.Triggers>
                            </ControlTemplate>
                        </Button.Template>
                    </Button>
                </StackPanel>
            </Grid>
        </Border>
        <Border x:Name="ToolbarBorder" Grid.Row="2" Grid.ColumnSpan="2" Background="#0b1725" BorderBrush="#1d2a3a" BorderThickness="0,0,0,1" Padding="28,16">
            <Grid>
                <Grid.RowDefinitions>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="Auto"/>
                </Grid.RowDefinitions>
                <Grid Grid.Row="0" Margin="0,0,0,14">
                    <StackPanel>
                        <TextBlock x:Name="WorkspaceTitle" Text="Discover apps" FontSize="22" FontWeight="SemiBold" Foreground="#f1f4fb"/>
                        <TextBlock x:Name="WorkspaceSubtitle" Text="Browse and select from 710 curated packages ready for WinGet." FontSize="12" Foreground="#aebbd0" Margin="0,4,0,0"/>
                    </StackPanel>
                </Grid>
                <Grid Grid.Row="1">
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                        <ColumnDefinition Width="12"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>
                    <Border x:Name="SearchBorder" Grid.Column="0" Background="#08131f" BorderBrush="#24374a" BorderThickness="1" CornerRadius="10" Padding="12,0" Margin="0,0,12,0" MinWidth="250" Height="42" HorizontalAlignment="Stretch">
                        <Grid>
                            <Grid.ColumnDefinitions>
                                <ColumnDefinition Width="Auto"/>
                                <ColumnDefinition Width="*"/>
                                <ColumnDefinition Width="Auto"/>
                            </Grid.ColumnDefinitions>
                            <TextBlock x:Name="SearchIcon" Grid.Column="0" Text="&#xE721;" FontFamily="Segoe MDL2 Assets" FontSize="15" Foreground="#7a90a6" VerticalAlignment="Center" Margin="1,0,8,0" IsHitTestVisible="False"/>
                            <TextBlock x:Name="SearchPlaceholder" Grid.Column="1" Text="Search apps or Winget IDs" Foreground="#70859b" FontSize="13" VerticalAlignment="Center" IsHitTestVisible="False"/>
                            <TextBox x:Name="SearchBox" Grid.Column="1" Background="Transparent" BorderThickness="0" FontSize="13" VerticalAlignment="Center" Foreground="#eff6fb" Padding="0,8,0,8" AutomationProperties.Name="Search apps by name, package ID, category, group, source, or state"/>
                            <Button x:Name="ClearSearchBtn" Grid.Column="2" Style="{StaticResource ToolBtn}" Content="Clear" Padding="10,5" Margin="8,0,0,0" FontSize="11" Cursor="Hand" Visibility="Collapsed" AutomationProperties.Name="Clear search filter"/>
                        </Grid>
                    </Border>
                    <Border x:Name="VisibleCountBorder" Grid.Column="1" Background="#102133" BorderBrush="#223247" BorderThickness="1" CornerRadius="10" Padding="12,9" VerticalAlignment="Center">
                        <TextBlock x:Name="VisibleCountText" Text="710 apps available" FontSize="12" FontWeight="SemiBold" Foreground="#dce8f3"/>
                    </Border>
                    <Border x:Name="ToolbarHintBorder" Grid.Column="3" Background="#102133" BorderBrush="#223247" BorderThickness="1" CornerRadius="10" Padding="12,9" VerticalAlignment="Center">
                        <TextBlock x:Name="ToolbarHintText" Text="Select an app to inspect package trust details." FontSize="11.5" Foreground="#94a7bc"/>
                    </Border>
                </Grid>
                <Grid Grid.Row="2" Margin="0,14,0,0">
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="Auto"/>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>
                    <WrapPanel Grid.Column="0" Grid.ColumnSpan="3" Orientation="Horizontal">
                        <Button x:Name="SelectAllBtn" Style="{StaticResource ToolBtn}" Content="Select Visible" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand"/>
                        <Button x:Name="DeselectAllBtn" Style="{StaticResource ToolBtn}" Content="Clear Visible" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand"/>
                        <ComboBox x:Name="GroupCombo" Width="220" FontSize="11.5" Margin="0,0,8,0" VerticalAlignment="Center" AutomationProperties.Name="Saved package groups"/>
                        <Button x:Name="LoadGroupBtn" Style="{StaticResource ToolBtn}" Content="Apply Group" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand"/>
                        <Button x:Name="CompareGroupBtn" Style="{StaticResource ToolBtn}" Content="Compare with this PC" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand" ToolTip="Show which apps in the chosen group are missing, current or waiting for an update here"/>
                        <Button x:Name="SaveGroupBtn" Style="{StaticResource ToolBtn}" Content="Save Group" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand"/>
                        <Button x:Name="DeleteGroupBtn" Style="{StaticResource ToolBtn}" Content="Delete" Margin="0,0,12,0" FontSize="11.5" Cursor="Hand" ToolTip="Delete the selected saved group"/>
                        <Border x:Name="Divider1" Background="{DynamicResource DividerBrush}" Width="1" Margin="0,2,12,2"/>
                        <Button x:Name="ExportBtn" Style="{StaticResource ToolBtn}" Content="Export Selection" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand" ToolTip="Export the current selection as JSON, PowerShell, or WinGet Configuration"/>
                        <Button x:Name="ExportSourcesBtn" Style="{StaticResource ToolBtn}" Content="Export Sources" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand" ToolTip="Export source policy and redacted winget source commands"/>
                        <Button x:Name="EditSourcePolicyBtn" Style="{StaticResource ToolBtn}" Content="Sources" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand" ToolTip="Edit the corporate source policy allowlist and private sources" AutomationProperties.Name="Edit source policy"/>
                        <Button x:Name="DiagnosticsBtn" Style="{StaticResource ToolBtn}" Content="Diagnostics" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand" ToolTip="Export a redacted diagnostics ZIP for support and recovery" AutomationProperties.Name="Export diagnostics bundle"/>
                        <Button x:Name="UpdatePolicyBtn" Style="{StaticResource ToolBtn}" Content="Policy" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand" ToolTip="Edit scheduled update check deferrals and maintenance windows" AutomationProperties.Name="Edit update policy"/>
                        <Button x:Name="DownloadCacheBtn" Style="{StaticResource ToolBtn}" Content="Download Cache" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand" ToolTip="Download selected installers and write an offline cache manifest"/>
                        <Button x:Name="ImportBtn" Style="{StaticResource ToolBtn}" Content="Import Group" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand"/>
                        <Button x:Name="GalleryBtn" Style="{StaticResource ToolBtn}" Content="Profile Gallery" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand" ToolTip="Browse hashed public profiles and review every package before import"/>
                        <Button x:Name="CopyCommandBtn" Style="{StaticResource ToolBtn}" Content="Copy Commands" FontSize="11.5" Cursor="Hand"/>
                        <StackPanel x:Name="UpdateSortPanel" Orientation="Horizontal" Visibility="Collapsed" Margin="8,0,0,0">
                            <TextBlock x:Name="UpdateSortLabel" Text="Sort:" Foreground="#94a7bc" FontSize="11.5" VerticalAlignment="Center" Margin="0,0,6,0"/>
                            <ComboBox x:Name="UpdateSortCombo" Width="140" FontSize="11.5" VerticalAlignment="Center" AutomationProperties.Name="Sort update list"/>
                        </StackPanel>
                    </WrapPanel>
                </Grid>
            </Grid>
        </Border>
        <!-- Main content: Sidebar + Categories -->
        <Grid Grid.Row="3" Grid.Column="0">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="215"/>
                <ColumnDefinition Width="*"/>
            </Grid.ColumnDefinitions>
            <!-- Category Sidebar -->
            <Border x:Name="SidebarBorder" Grid.Column="0" Background="#08131f" BorderBrush="#1d2a3a" BorderThickness="0,0,1,0">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>
                    <Border x:Name="SidebarHeaderBorder" Grid.Row="0" Padding="16,14" BorderBrush="#1d2a3a" BorderThickness="0,0,0,1">
                        <StackPanel>
                            <TextBlock x:Name="SidebarTitle" Text="Browse categories" FontSize="12.5" FontWeight="SemiBold" Foreground="#8cd2ff"/>
                            <TextBlock x:Name="SidebarSubtitle" Text="Jump into the software collection." FontSize="11.5" Foreground="#8196aa" Margin="0,4,0,0"/>
                        </StackPanel>
                    </Border>
                    <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" Padding="0,8,0,8">
                        <StackPanel x:Name="SidebarPanel" Margin="0,4,0,4"/>
                    </ScrollViewer>
                </Grid>
            </Border>
            <!-- App Cards Area -->
            <Grid Grid.Column="1">
                <ScrollViewer x:Name="MainScroll" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" Padding="18,16,18,22">
                    <WrapPanel x:Name="CategoriesPanel" Orientation="Horizontal"/>
                </ScrollViewer>
                <Border x:Name="EmptyStateBorder" Visibility="Collapsed" HorizontalAlignment="Center" VerticalAlignment="Center" MaxWidth="430" Padding="28,26" CornerRadius="12" Background="#0b1724" BorderBrush="#1f3145" BorderThickness="1">
                    <StackPanel>
                        <TextBlock x:Name="EmptyStateEyebrow" Text="Nothing to show" FontSize="11.5" FontWeight="SemiBold" Foreground="#8cd2ff" HorizontalAlignment="Center"/>
                        <TextBlock x:Name="EmptyStateTitle" Text="No apps match your current filters." FontSize="20" FontWeight="Bold" Foreground="#f0f6fb" Margin="0,10,0,0" TextAlignment="Center" TextWrapping="Wrap"/>
                        <TextBlock x:Name="EmptyStateBody" Text="Try another search, clear the filter, or switch back from update mode to browse the full catalog." FontSize="12.5" Foreground="#90a4b8" Margin="0,10,0,0" TextAlignment="Center" TextWrapping="Wrap"/>
                        <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,18,0,0">
                            <Button x:Name="EmptyStateClearBtn" Style="{StaticResource ToolBtn}" Content="Clear Search" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand"/>
                            <Button x:Name="EmptyStateResetModeBtn" Style="{StaticResource ToolBtn}" Content="Back to Browse" FontSize="11.5" Cursor="Hand" Visibility="Collapsed"/>
                        </StackPanel>
                    </StackPanel>
                </Border>
            </Grid>
        </Grid>
        <!-- Package Detail Panel -->
        <Border x:Name="PackageDetailsBorder" Grid.Row="4" Background="#071019" BorderBrush="#1d2a3a" BorderThickness="0,1,0,0" Visibility="Collapsed" MaxHeight="300" Padding="20,14">
            <Grid>
                <Grid.RowDefinitions>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="Auto"/>
                </Grid.RowDefinitions>
                <Grid Grid.Row="0" Margin="0,0,0,10">
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>
                    <StackPanel Grid.Column="0">
                        <TextBlock x:Name="PackageDetailsTitle" Text="Package details" FontSize="13" FontWeight="SemiBold" Foreground="#8cd2ff"/>
                        <TextBlock x:Name="PackageDetailsSubtitle" Text="Click a package to inspect source and installer metadata." FontSize="11.5" Foreground="#94a7bc" Margin="0,3,0,0"/>
                    </StackPanel>
                    <Button x:Name="PackageDetailsCloseBtn" Grid.Column="1" Style="{StaticResource ToolBtn}" Content="Close" Padding="10,5" FontSize="10.5" Cursor="Hand"/>
                </Grid>
                <Grid Grid.Row="1">
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="120"/>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="120"/>
                        <ColumnDefinition Width="*"/>
                    </Grid.ColumnDefinitions>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="Auto"/>
                    </Grid.RowDefinitions>
                    <TextBlock x:Name="DetailSourceLabel" Grid.Row="0" Grid.Column="0" Text="Source" FontSize="11" Foreground="#94a7bc" Margin="0,0,8,6"/>
                    <TextBlock x:Name="DetailSource" Grid.Row="0" Grid.Column="1" Text="-" FontSize="11.5" Foreground="#dbe7f2" Margin="0,0,20,6" TextTrimming="CharacterEllipsis"/>
                    <TextBlock x:Name="DetailPublisherLabel" Grid.Row="0" Grid.Column="2" Text="Publisher" FontSize="11" Foreground="#94a7bc" Margin="0,0,8,6"/>
                    <TextBlock x:Name="DetailPublisher" Grid.Row="0" Grid.Column="3" Text="-" FontSize="11.5" Foreground="#dbe7f2" Margin="0,0,0,6" TextTrimming="CharacterEllipsis"/>
                    <TextBlock x:Name="DetailInstalledLabel" Grid.Row="1" Grid.Column="0" Text="Installed" FontSize="11" Foreground="#94a7bc" Margin="0,0,8,6"/>
                    <TextBlock x:Name="DetailInstalledVersion" Grid.Row="1" Grid.Column="1" Text="-" FontSize="11.5" Foreground="#dbe7f2" Margin="0,0,20,6" TextTrimming="CharacterEllipsis"/>
                    <TextBlock x:Name="DetailInstallerLabel" Grid.Row="1" Grid.Column="2" Text="Installer" FontSize="11" Foreground="#94a7bc" Margin="0,0,8,6"/>
                    <TextBlock x:Name="DetailInstallerType" Grid.Row="1" Grid.Column="3" Text="-" FontSize="11.5" Foreground="#dbe7f2" Margin="0,0,0,6" TextTrimming="CharacterEllipsis"/>
                    <TextBlock x:Name="DetailShaLabel" Grid.Row="2" Grid.Column="0" Text="SHA256" FontSize="11" Foreground="#94a7bc" Margin="0,0,8,0"/>
                    <TextBlock x:Name="DetailSha256" Grid.Row="2" Grid.Column="1" Grid.ColumnSpan="3" Text="-" FontSize="11.5" Foreground="#dbe7f2" TextTrimming="CharacterEllipsis"/>
                </Grid>
                <StackPanel Grid.Row="2" Orientation="Horizontal" VerticalAlignment="Center" Margin="0,10,0,0">
                    <TextBlock x:Name="DetailPinLabel" Text="Pin" FontSize="11" Foreground="#94a7bc" Margin="0,0,8,0" VerticalAlignment="Center"/>
                    <TextBlock x:Name="DetailPinState" Text="-" FontSize="11.5" Foreground="#dbe7f2" Margin="0,0,14,0" VerticalAlignment="Center"/>
                    <Button x:Name="PinPackageBtn" Style="{StaticResource ToolBtn}" Content="Pin" Padding="9,4" Margin="0,0,6,0" FontSize="10.5" Cursor="Hand"/>
                    <Button x:Name="PinBlockingBtn" Style="{StaticResource ToolBtn}" Content="Block Updates" Padding="9,4" Margin="0,0,6,0" FontSize="10.5" Cursor="Hand"/>
                    <Button x:Name="PinInstalledBtn" Style="{StaticResource ToolBtn}" Content="Pin Installed" Padding="9,4" Margin="0,0,6,0" FontSize="10.5" Cursor="Hand"/>
                    <Button x:Name="RemovePinBtn" Style="{StaticResource ToolBtn}" Content="Remove Pin" Padding="9,4" FontSize="10.5" Cursor="Hand"/>
                </StackPanel>
                <StackPanel Grid.Row="3" Margin="0,10,0,0">
                    <TextBlock x:Name="DetailInstallerUrl" Text="-" FontSize="11.5" Foreground="#94a7bc" TextWrapping="Wrap" TextTrimming="CharacterEllipsis"/>
                    <TextBlock x:Name="DetailWarnings" Text="" FontSize="11" Foreground="#ffbf69" TextWrapping="Wrap" Margin="0,5,0,0"/>
                </StackPanel>
            </Grid>
        </Border>
        <!-- Log Panel (shown during install) -->
        <Border x:Name="LogPanelBorder" Grid.Row="5" Background="#071019" BorderBrush="#1d2a3a" BorderThickness="0,1,0,0" Visibility="Collapsed" MaxHeight="210">
            <Grid>
                <Grid.RowDefinitions>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="*"/>
                </Grid.RowDefinitions>
                <Grid Grid.Row="0" Margin="16,10,16,8">
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>
                    <StackPanel Grid.Column="0">
                        <TextBlock x:Name="LogTitle" Text="Activity" FontSize="12" FontWeight="SemiBold" Foreground="#8cd2ff"/>
                        <TextBlock x:Name="LogSubtitle" Text="Install and update results appear here in real time." FontSize="11" Foreground="#94a7bc" Margin="0,3,0,0"/>
                    </StackPanel>
                    <Button x:Name="LogToggleBtn" Grid.Column="1" Style="{StaticResource ToolBtn}" Content="Hide" Padding="10,5" FontSize="10.5" Cursor="Hand"/>
                </Grid>
                <ScrollViewer x:Name="LogScrollViewer" Grid.Row="1" VerticalScrollBarVisibility="Auto" Padding="16,0,16,12">
                    <StackPanel x:Name="LogEntriesPanel"/>
                </ScrollViewer>
            </Grid>
        </Border>
        <Border x:Name="FooterBorder" Grid.Row="3" Grid.RowSpan="4" Grid.Column="1" Background="#0e1526" BorderBrush="#435572" BorderThickness="1,0,0,0" Padding="18">
            <Grid>
                <Grid.RowDefinitions>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="*"/>
                    <RowDefinition Height="Auto"/>
                </Grid.RowDefinitions>

                <Grid Grid.Row="0">
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>
                    <StackPanel Grid.Column="0">
                        <TextBlock Text="Selection" Foreground="{DynamicResource PrimaryText}" FontSize="19" FontWeight="SemiBold"/>
                        <TextBlock x:Name="SelectionSummaryText" Text="No apps selected" Foreground="{DynamicResource SecondaryText}" FontSize="12.5" Margin="0,5,0,0"/>
                    </StackPanel>
                    <Button x:Name="ClearSelectionBtn" Grid.Column="1" Style="{StaticResource ToolBtn}" Content="Clear" Padding="10,6" FontSize="11" Cursor="Hand" IsEnabled="False" ToolTip="Clear every selected package" AutomationProperties.Name="Clear every selected package"/>
                </Grid>

                <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto" Margin="0,18,0,18">
                    <StackPanel>
                        <Border Background="{DynamicResource SurfaceRaisedBg}" BorderBrush="{DynamicResource SurfaceBorder}" BorderThickness="1" CornerRadius="10" Padding="12">
                            <StackPanel>
                                <TextBlock Text="Review queue" Foreground="{DynamicResource AccentText}" FontSize="11.5" FontWeight="SemiBold"/>
                                <TextBlock x:Name="SelectionEmptyText" Text="Select apps from the catalog to build a reviewed install plan." Foreground="{DynamicResource SecondaryText}" FontSize="11.5" TextWrapping="Wrap" Margin="0,8,0,0"/>
                                <StackPanel x:Name="SelectionPreviewPanel" Margin="0,4,0,0"/>
                            </StackPanel>
                        </Border>

                        <TextBlock Text="Catalog mode" Foreground="{DynamicResource PrimaryText}" FontSize="12.5" FontWeight="SemiBold" Margin="0,18,0,8"/>
                        <Button x:Name="UpdateAllBtn" Content="Browse installed apps" FontSize="11.5" FontWeight="SemiBold" Padding="14,9" Cursor="Hand" Foreground="White" ToolTip="Show installed apps from this catalog so you can choose what to update.">
                            <Button.Template>
                                <ControlTemplate TargetType="Button">
                                    <Border x:Name="updateAllBorder" CornerRadius="10" Padding="{TemplateBinding Padding}" Background="{DynamicResource UpdateBtnBg}">
                                        <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                                    </Border>
                                    <ControlTemplate.Triggers>
                                        <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="updateAllBorder" Property="Background" Value="{DynamicResource UpdateBtnHover}"/></Trigger>
                                        <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="updateAllBorder" Property="BorderBrush" Value="{DynamicResource ChkBorderHover}"/><Setter TargetName="updateAllBorder" Property="BorderThickness" Value="2"/></Trigger>
                                        <Trigger Property="IsEnabled" Value="False"><Setter TargetName="updateAllBorder" Property="Background" Value="{DynamicResource BtnDisabledBg}"/><Setter TargetName="updateAllBorder" Property="Opacity" Value="0.72"/></Trigger>
                                    </ControlTemplate.Triggers>
                                </ControlTemplate>
                            </Button.Template>
                        </Button>

                        <TextBlock Text="Run options" Foreground="{DynamicResource PrimaryText}" FontSize="12.5" FontWeight="SemiBold" Margin="0,18,0,8"/>
                        <Border Background="{DynamicResource SurfaceRaisedBg}" BorderBrush="{DynamicResource SurfaceBorder}" BorderThickness="1" CornerRadius="10" Padding="12">
                            <StackPanel>
                                <CheckBox x:Name="SilentCheck" Content="Install silently when supported" IsChecked="True" FontSize="12" Margin="0,0,0,12"/>
                                <CheckBox x:Name="AcceptCheck" Content="Accept package and source agreements" IsChecked="True" FontSize="12" Margin="0,0,0,12"/>
                                <CheckBox x:Name="RemoveShortcutsCheck" Content="Remove new desktop shortcuts after the run" IsChecked="False" FontSize="12" ToolTip="After an install or update run, deletes desktop shortcuts that appeared during the run and point at an app the run wrote. Shortcuts you already had are never touched, and each removal is listed in the log."/>
                                <CheckBox x:Name="IncludePinnedCheck" Content="Include pinned updates" IsChecked="False" FontSize="12" Margin="0,12,0,0" Visibility="Collapsed" ToolTip="Applies --include-pinned to update runs. Blocking pins still cannot be overridden."/>
                            </StackPanel>
                        </Border>

                        <TextBlock Text="Trust and privacy" Foreground="{DynamicResource PrimaryText}" FontSize="12.5" FontWeight="SemiBold" Margin="0,18,0,8"/>
                        <Border Background="{DynamicResource SurfaceRaisedBg}" BorderBrush="{DynamicResource SurfaceBorder}" BorderThickness="1" CornerRadius="10" Padding="12">
                            <StackPanel>
                                <CheckBox x:Name="PrivateIconModeCheck" Content="Do not download app icons" IsChecked="False" FontSize="12" Margin="0,0,0,12" ToolTip="Use local letter icons instead of downloading remote favicons."/>
                                <CheckBox x:Name="CorporateModeCheck" Content="Enforce trusted source policy" IsChecked="False" FontSize="12" ToolTip="Refuse packages whose source is not listed in the Wingetter source policy."/>
                            </StackPanel>
                        </Border>

                        <StackPanel Margin="0,18,0,0">
                            <Grid>
                                <TextBlock x:Name="ProgressText" Text="Choose apps to install or load a saved group to get started." Foreground="#94a7bc" FontSize="11.5" TextWrapping="Wrap"/>
                                <TextBlock x:Name="ProgressPercent" Text="" Foreground="#c8d8e8" FontSize="12" FontWeight="SemiBold" HorizontalAlignment="Right" VerticalAlignment="Bottom"/>
                            </Grid>
                            <ProgressBar x:Name="ProgressBar" Height="7" Value="0" Maximum="100" Background="#132132" BorderThickness="0" Margin="0,8,0,0">
                                <ProgressBar.Foreground>
                                    <LinearGradientBrush StartPoint="0,0" EndPoint="1,0">
                                        <GradientStop Color="#4c63d2" Offset="0"/>
                                        <GradientStop Color="#7790ff" Offset="1"/>
                                    </LinearGradientBrush>
                                </ProgressBar.Foreground>
                            </ProgressBar>
                        </StackPanel>
                    </StackPanel>
                </ScrollViewer>

                <StackPanel Grid.Row="2">
                    <Button x:Name="InstallWinGetBtn" Style="{StaticResource ToolBtn}" Content="Install WinGet" Margin="0,0,0,8" FontSize="11.5" Cursor="Hand" Visibility="Collapsed"/>
                    <Grid x:Name="UtilityActionsGrid" Margin="0,0,0,8" Visibility="Collapsed">
                        <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
                        <Button x:Name="ExportReportBtn" Grid.Column="0" Style="{StaticResource ToolBtn}" Content="Export report" Margin="0,0,4,0" FontSize="11.5" Cursor="Hand" IsEnabled="False" Visibility="Collapsed" ToolTip="Export the most recent install or update migration report"/>
                        <Button x:Name="RetryFailedBtn" Grid.Column="1" Style="{StaticResource ToolBtn}" Content="Retry failed" Margin="4,0,0,0" FontSize="11.5" Cursor="Hand" IsEnabled="False" Visibility="Collapsed"/>
                        <Button x:Name="CancelBtn" Grid.Column="1" Style="{StaticResource ToolBtn}" Content="Stop run" Margin="4,0,0,0" FontSize="11.5" Cursor="Hand" IsEnabled="False" Visibility="Collapsed"/>
                    </Grid>
                    <Button x:Name="SkipPackageBtn" Style="{StaticResource ToolBtn}" Content="Skip this package" Margin="0,0,0,8" FontSize="11.5" Cursor="Hand" Visibility="Collapsed" ToolTip="End the package that is still running and carry on with the rest. Retry failed can run it again."/>
                    <Button x:Name="InstallBtn" Content="Review &amp; install" FontSize="14" FontWeight="SemiBold" Padding="22,13" Cursor="Hand" Foreground="White" IsEnabled="False">
                        <Button.Template>
                            <ControlTemplate TargetType="Button">
                                <Grid>
                                    <Border x:Name="installBorder" CornerRadius="10" Padding="{TemplateBinding Padding}" Background="{DynamicResource AccentGreenBg}">
                                        <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                                    </Border>
                                    <Border x:Name="installGlow" CornerRadius="10" Background="White" Opacity="0" IsHitTestVisible="False"/>
                                </Grid>
                                <ControlTemplate.Triggers>
                                    <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="installGlow" Property="Opacity" Value="0.08"/></Trigger>
                                    <Trigger Property="IsPressed" Value="True"><Setter TargetName="installGlow" Property="Opacity" Value="0.16"/></Trigger>
                                    <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="installGlow" Property="Opacity" Value="0.14"/><Setter TargetName="installBorder" Property="BorderBrush" Value="White"/><Setter TargetName="installBorder" Property="BorderThickness" Value="2"/></Trigger>
                                    <Trigger Property="IsEnabled" Value="False"><Setter TargetName="installBorder" Property="Background" Value="{DynamicResource BtnDisabledBg}"/><Setter TargetName="installBorder" Property="Opacity" Value="0.72"/></Trigger>
                                </ControlTemplate.Triggers>
                            </ControlTemplate>
                        </Button.Template>
                    </Button>
                </StackPanel>
            </Grid>
        </Border>
        <Border x:Name="UtilityPageHost" Grid.Row="2" Grid.RowSpan="5" Grid.ColumnSpan="2" Background="{DynamicResource SurfaceBg}" Visibility="Collapsed" Panel.ZIndex="50" Padding="28,24,28,18">
            <Grid x:Name="UtilityPageContent"/>
        </Border>
    </Grid>
    </Grid>
</Window>
"@

    $xamlStringReader = [System.IO.StringReader]::new($XAML)
    $reader = [System.Xml.XmlReader]::Create($xamlStringReader)
    try {
        $Window = [Windows.Markup.XamlReader]::Load($reader)
    } finally {
        $reader.Dispose()
        $xamlStringReader.Dispose()
    }

    $Window.Title = Get-WingetterString "WindowTitle"

    if ($SmokeTest) {
        # Render smoke captures without activating or surfacing the test window
        # on the user's desktop. RenderTargetBitmap still captures the fully
        # measured visual tree while the native window remains offscreen.
        $Window.WindowStartupLocation = [System.Windows.WindowStartupLocation]::Manual
        $Window.ShowInTaskbar = $false
        $Window.ShowActivated = $false
        $Window.Topmost = $false
        $Window.Left = -32000
        $Window.Top = -32000
    } else {
        try { Restore-WingetterWindowBounds -Window $Window } catch {}
        $Window.Add_Closing({
            try { Save-WingetterWindowBounds -Window $Window } catch {}
        })
    }

    try {
        $brandingIconPath = Join-Path (Get-WingetterRootPath) 'icon.ico'
        if (Test-Path $brandingIconPath) {
            $Window.Icon = [System.Windows.Media.Imaging.BitmapFrame]::Create((New-Object System.Uri($brandingIconPath)))
        }
    } catch {}
    # Named controls
    $CategoriesPanel  = $Window.FindName("CategoriesPanel")
    $SelectedCount    = $Window.FindName("SelectedCount")
    $WinGetStatus     = $Window.FindName("WinGetStatus")
    $WinGetDot        = $Window.FindName("WinGetDot")
    $ProgressBar      = $Window.FindName("ProgressBar")
    $ProgressText     = $Window.FindName("ProgressText")
    $ProgressPercent  = $Window.FindName("ProgressPercent")
    $InstallBtn       = $Window.FindName("InstallBtn")
    $CancelBtn        = $Window.FindName("CancelBtn")
    $SkipPackageBtn   = $Window.FindName("SkipPackageBtn")
    $UpdateAllBtn     = $Window.FindName("UpdateAllBtn")
    $ExportReportBtn  = $Window.FindName("ExportReportBtn")
    $RetryFailedBtn   = $Window.FindName("RetryFailedBtn")
    $SelectAllBtn     = $Window.FindName("SelectAllBtn")
    $DeselectAllBtn   = $Window.FindName("DeselectAllBtn")
    $ExportBtn        = $Window.FindName("ExportBtn")
    $ExportSourcesBtn = $Window.FindName("ExportSourcesBtn")
    $EditSourcePolicyBtn = $Window.FindName("EditSourcePolicyBtn")
    $DiagnosticsBtn   = $Window.FindName("DiagnosticsBtn")
    $UpdatePolicyBtn  = $Window.FindName("UpdatePolicyBtn")
    $DownloadCacheBtn = $Window.FindName("DownloadCacheBtn")
    $ImportBtn        = $Window.FindName("ImportBtn")
    $GalleryBtn       = $Window.FindName("GalleryBtn")
    $CopyCommandBtn   = $Window.FindName("CopyCommandBtn")
    $InstallWinGetBtn = $Window.FindName("InstallWinGetBtn")
    $GroupCombo       = $Window.FindName("GroupCombo")
    $LoadGroupBtn     = $Window.FindName("LoadGroupBtn")
    $CompareGroupBtn  = $Window.FindName("CompareGroupBtn")
    $SaveGroupBtn     = $Window.FindName("SaveGroupBtn")
    $DeleteGroupBtn   = $Window.FindName("DeleteGroupBtn")
    $SilentCheck      = $Window.FindName("SilentCheck")
    $AcceptCheck      = $Window.FindName("AcceptCheck")
    $RemoveShortcutsCheck = $Window.FindName("RemoveShortcutsCheck")
    $IncludePinnedCheck = $Window.FindName("IncludePinnedCheck")
    $PrivateIconModeCheck = $Window.FindName("PrivateIconModeCheck")
    $CorporateModeCheck = $Window.FindName("CorporateModeCheck")
    $ModeBtn          = $Window.FindName("ModeBtn")
    $ClearSelectionBtn = $Window.FindName("ClearSelectionBtn")
    $SelectionSummaryText = $Window.FindName("SelectionSummaryText")
    $SelectionEmptyText = $Window.FindName("SelectionEmptyText")
    $SelectionPreviewPanel = $Window.FindName("SelectionPreviewPanel")
    $UtilityActionsGrid = $Window.FindName("UtilityActionsGrid")

    $UpdateNoticeText = $Window.FindName("UpdateNoticeText")
    $UpdateNoticeLink = $Window.FindName("UpdateNoticeLink")
    $UpdateNoticeRun  = $Window.FindName("UpdateNoticeRun")

    # A screen reader reads the status line and the WinGet line when they change.
    [void](Register-WingetterLiveRegion -Element $ProgressText)
    [void](Register-WingetterLiveRegion -Element $WinGetStatus)

    # The header link that says a newer release is out. $null hides it.
    $ShowUpdateNotice = {
        param([object]$Notice)

        if ($null -eq $Notice) {
            $ui["UpdateNoticeUrl"] = ""
            $UpdateNoticeText.Visibility = [System.Windows.Visibility]::Collapsed
            return
        }
        $UpdateNoticeRun.Text = [string]$Notice.Text
        $ui["UpdateNoticeUrl"] = [string]$Notice.Url
        $UpdateNoticeText.Visibility = [System.Windows.Visibility]::Visible
    }
    $UpdateNoticeLink.Add_Click({
        $noticeUrl = [string]$ui["UpdateNoticeUrl"]
        if ($noticeUrl -like "https://github.com/SysAdminDoc/Wingetter/*") {
            try { Start-Process $noticeUrl } catch { $ProgressText.Text = "Could not open the release page: $($_.Exception.Message)" }
        }
    }.GetNewClosure())

    $MainScroll       = $Window.FindName("MainScroll")
    $SearchBox        = $Window.FindName("SearchBox")
    $ClearSearchBtn   = $Window.FindName("ClearSearchBtn")
    $SearchPlaceholder= $Window.FindName("SearchPlaceholder")
    $VisibleCountText = $Window.FindName("VisibleCountText")
    $SidebarBorder    = $Window.FindName("SidebarBorder")
    $SidebarHeaderBorder = $Window.FindName("SidebarHeaderBorder")
    $SidebarPanel     = $Window.FindName("SidebarPanel")
    $Divider1         = $Window.FindName("Divider1")
    $UpdateSortPanel  = $Window.FindName("UpdateSortPanel")
    $UpdateSortLabel  = $Window.FindName("UpdateSortLabel")
    $UpdateSortCombo  = $Window.FindName("UpdateSortCombo")
    $LogPanelBorder   = $Window.FindName("LogPanelBorder")
    $LogEntriesPanel  = $Window.FindName("LogEntriesPanel")
    $LogScrollViewer  = $Window.FindName("LogScrollViewer")
    $LogToggleBtn     = $Window.FindName("LogToggleBtn")
    $LogTitle         = $Window.FindName("LogTitle")
    $ToolbarHintBorder = $Window.FindName("ToolbarHintBorder")
    $ToolbarHintText  = $Window.FindName("ToolbarHintText")
    $PackageDetailsBorder = $Window.FindName("PackageDetailsBorder")
    $PackageDetailsCloseBtn = $Window.FindName("PackageDetailsCloseBtn")
    $EmptyStateBorder = $Window.FindName("EmptyStateBorder")
    $EmptyStateEyebrow = $Window.FindName("EmptyStateEyebrow")
    $EmptyStateTitle  = $Window.FindName("EmptyStateTitle")
    $EmptyStateBody   = $Window.FindName("EmptyStateBody")
    $EmptyStateClearBtn = $Window.FindName("EmptyStateClearBtn")
    $EmptyStateResetModeBtn = $Window.FindName("EmptyStateResetModeBtn")
    $NavRail          = $Window.FindName("NavRail")
    $NavBrandMark     = $Window.FindName("NavBrandMark")
    $NavBrandTitle    = $Window.FindName("NavBrandTitle")
    $NavBrandVersion  = $Window.FindName("NavBrandVersion")
    $NavExploreBtn    = $Window.FindName("NavExploreBtn")
    $NavInstalledBtn  = $Window.FindName("NavInstalledBtn")
    $NavUpdatesBtn    = $Window.FindName("NavUpdatesBtn")
    $NavProfilesBtn   = $Window.FindName("NavProfilesBtn")
    $NavPolicyBtn     = $Window.FindName("NavPolicyBtn")
    $NavDiagnosticsBtn = $Window.FindName("NavDiagnosticsBtn")
    $NavSettingsBtn   = $Window.FindName("NavSettingsBtn")
    $NavAboutBtn      = $Window.FindName("NavAboutBtn")
    $UtilityPageHost  = $Window.FindName("UtilityPageHost")
    $UtilityPageContent = $Window.FindName("UtilityPageContent")

    # Store in $ui for closure access
    $ui["Window"]          = $Window
    $ui["HeaderBorder"]    = $Window.FindName("HeaderBorder")
    $ui["HeaderTitle"]     = $Window.FindName("HeaderTitle")
    $ui["HeaderSubtitle"]  = $Window.FindName("HeaderSubtitle")
    $ui["WorkspaceTitle"]  = $Window.FindName("WorkspaceTitle")
    $ui["WorkspaceSubtitle"] = $Window.FindName("WorkspaceSubtitle")
    $ui["HeaderVersion"]   = $Window.FindName("HeaderVersion")
    $ui["HeaderVersion"].Text = "v$Script:WingetterVersion"
    $ui["VersionPill"]     = $Window.FindName("VersionPill")
    $ui["SearchIcon"]      = $Window.FindName("SearchIcon")
    $ui["ToolbarBorder"]   = $Window.FindName("ToolbarBorder")
    $ui["StatusPill"]      = $Window.FindName("StatusPill")
    $ui["CountPill"]       = $Window.FindName("CountPill")
    $ui["CountLabel1"]     = $Window.FindName("CountLabel1")
    $ui["FooterBorder"]    = $Window.FindName("FooterBorder")
    $ui["ProgressTextCtl"] = $ProgressText
    $ui["ProgressBarCtl"]  = $ProgressBar
    $ui["ProgressPctCtl"]  = $ProgressPercent
    $ui["WinGetStatusCtl"] = $WinGetStatus
    $ui["ModeBtn"]         = $ModeBtn
    $ui["SearchBorder"]    = $Window.FindName("SearchBorder")
    $ui["SearchBox"]       = $SearchBox
    $ui["SearchPlaceholder"] = $SearchPlaceholder
    $ui["VisibleCountBorder"] = $Window.FindName("VisibleCountBorder")
    $ui["VisibleCountText"]   = $VisibleCountText
    $ui["GroupCombo"]          = $GroupCombo
    $ui["ExportSourcesBtn"]    = $ExportSourcesBtn
    $ui["DownloadCacheBtn"]    = $DownloadCacheBtn
    $ui["GalleryBtn"]          = $GalleryBtn
    $ui["SidebarPanel"]        = $SidebarPanel
    $ui["SidebarBorder"]       = $Window.FindName("SidebarBorder")
    $ui["SidebarTitle"]        = $Window.FindName("SidebarTitle")
    $ui["SidebarSubtitle"]     = $Window.FindName("SidebarSubtitle")
    $ui["LogPanelBorder"]      = $LogPanelBorder
    $ui["LogEntriesPanel"]     = $LogEntriesPanel
    $ui["LogScrollViewer"]     = $LogScrollViewer
    $ui["LogToggleBtn"]        = $LogToggleBtn
    $ui["LogTitle"]            = $LogTitle
    $ui["LogSubtitle"]         = $Window.FindName("LogSubtitle")
    $ui["PackageDetailsBorder"] = $PackageDetailsBorder
    $ui["PackageDetailsTitle"] = $Window.FindName("PackageDetailsTitle")
    $ui["PackageDetailsSubtitle"] = $Window.FindName("PackageDetailsSubtitle")
    $ui["PackageDetailsCloseBtn"] = $PackageDetailsCloseBtn
    $ui["DetailSource"] = $Window.FindName("DetailSource")
    $ui["DetailPublisher"] = $Window.FindName("DetailPublisher")
    $ui["DetailInstalledVersion"] = $Window.FindName("DetailInstalledVersion")
    $ui["DetailInstallerType"] = $Window.FindName("DetailInstallerType")
    $ui["DetailInstallerUrl"] = $Window.FindName("DetailInstallerUrl")
    $ui["DetailSha256"] = $Window.FindName("DetailSha256")
    $ui["DetailPinLabel"] = $Window.FindName("DetailPinLabel")
    $ui["DetailPinState"] = $Window.FindName("DetailPinState")
    $ui["PinPackageBtn"] = $Window.FindName("PinPackageBtn")
    $ui["PinBlockingBtn"] = $Window.FindName("PinBlockingBtn")
    $ui["PinInstalledBtn"] = $Window.FindName("PinInstalledBtn")
    $ui["RemovePinBtn"] = $Window.FindName("RemovePinBtn")
    $ui["DetailWarnings"] = $Window.FindName("DetailWarnings")
    $ui["DetailLabels"] = @(
        $Window.FindName("DetailSourceLabel"),
        $Window.FindName("DetailPublisherLabel"),
        $Window.FindName("DetailInstalledLabel"),
        $Window.FindName("DetailInstallerLabel"),
        $Window.FindName("DetailShaLabel"),
        $ui["DetailPinLabel"]
    )
    $ui["DetailValues"] = @(
        $ui["DetailSource"],
        $ui["DetailPublisher"],
        $ui["DetailInstalledVersion"],
        $ui["DetailInstallerType"],
        $ui["DetailInstallerUrl"],
        $ui["DetailSha256"],
        $ui["DetailPinState"]
    )
    $ui["MainScroll"]          = $MainScroll
    $ui["ToolbarHintBorder"]   = $Window.FindName("ToolbarHintBorder")
    $ui["ToolbarHintText"]     = $Window.FindName("ToolbarHintText")
    $ui["ClearSearchBtn"]      = $ClearSearchBtn
    $ui["AccentBar"]           = $Window.FindName("AccentBar")
    $ui["EmptyStateBorder"]    = $EmptyStateBorder
    $ui["EmptyStateTitle"]     = $EmptyStateTitle
    $ui["EmptyStateBody"]      = $EmptyStateBody
    $ui["EmptyStateClearBtn"]  = $EmptyStateClearBtn
    $ui["EmptyStateResetModeBtn"] = $EmptyStateResetModeBtn
    $ui["ClearSelectionBtn"] = $ClearSelectionBtn
    $ui["SelectionSummaryText"] = $SelectionSummaryText
    $ui["SelectionEmptyText"] = $SelectionEmptyText
    $ui["SelectionPreviewPanel"] = $SelectionPreviewPanel
    $ui["UtilityActionsGrid"] = $UtilityActionsGrid
    $ui["NavRail"] = $NavRail
    $ui["NavBrandMark"] = $NavBrandMark
    $ui["NavBrandTitle"] = $NavBrandTitle
    $ui["NavBrandVersion"] = $NavBrandVersion
    $ui["NavButtons"] = @($NavExploreBtn, $NavInstalledBtn, $NavUpdatesBtn, $NavProfilesBtn, $NavPolicyBtn, $NavDiagnosticsBtn, $NavSettingsBtn, $NavAboutBtn)
    $ui["UtilityPageHost"] = $UtilityPageHost
    $ui["UtilityPageContent"] = $UtilityPageContent
    $ui["PageViews"] = @{}
    $ui["PageControls"] = @{}
    $ui["ActivePage"] = "Explore"

    $ui["IsUpdateMode"]        = $false
    $ui["UpdateOnlyMode"]      = $false
    $ui["LastClickedIndex"]    = -1
    $ui["InstalledIds"]        = @{}
    $ui["PinnedIds"]           = @{}
    $ui["PinBadgesById"]       = @{}
    $ui["SelectedPackage"]     = $null
    $ui["LastRunReport"]       = $null
    $ui["LastRunSelectedPackages"] = @()
    $ui["LastImportWarnings"]  = @()
    $ui["SelectedInstallOptionsById"] = @{}
    $ui["SidebarButtons"]      = [System.Collections.ArrayList]::new()
    $ui["CategoryAppsStacks"]  = [System.Collections.ArrayList]::new()
    $ui["BuiltInGroups"]       = $Script:BuiltInGroups
    $ui["PackageSource"]       = Get-WingetterPackageSourceAdapter -Name "winget"
    $ui["SourcePolicy"]        = Get-WingetterSourcePolicy
    $ui["Settings"]            = Get-WingetterSettings
    $ui["PrivateIconMode"]     = [bool]$ui["Settings"].PrivateIconMode
    $sortOptions = @("Name", "Category", "Installed Version")
    foreach ($opt in $sortOptions) { [void]$UpdateSortCombo.Items.Add($opt) }
    $savedSort = [string]$ui["Settings"].UpdateSortBy
    $sortIdx = [array]::IndexOf($sortOptions, $savedSort)
    $UpdateSortCombo.SelectedIndex = if ($sortIdx -ge 0) { $sortIdx } else { 0 }
    $CorporateModeCheck.IsChecked = [bool]$ui["SourcePolicy"].CorporateMode
    $PrivateIconModeCheck.IsChecked = [bool]$ui["PrivateIconMode"]
    $RemoveShortcutsCheck.IsChecked = [bool]$ui["Settings"].RemoveNewDesktopShortcuts
    # The run options come back as they were left. They're saved on every
    # change, including one made from the Settings page copies.
    $SilentCheck.IsChecked = [bool]$ui["Settings"].RunSilent
    $AcceptCheck.IsChecked = [bool]$ui["Settings"].RunAcceptAgreements
    $IncludePinnedCheck.IsChecked = [bool]$ui["Settings"].RunIncludePinned
    $SaveRunOption = {
        param([string]$OptionName, [System.Windows.Controls.CheckBox]$OptionCheck, [string]$MirrorName)
        try {
            $ui["Settings"] = Set-WingetterRunOption -Name $OptionName -Enabled ([bool]$OptionCheck.IsChecked)
            $mirror = if ($MirrorName) { $ui["PageControls"][$MirrorName] } else { $null }
            if ($mirror) { $mirror.IsChecked = [bool]$OptionCheck.IsChecked }
        } catch {
            $ProgressText.Text = "Could not save the run option: $($_.Exception.Message)"
        }
    }
    foreach ($runOption in @(
        @{ Check = $SilentCheck; Name = "RunSilent"; Mirror = "SettingsSilentCheck" },
        @{ Check = $AcceptCheck; Name = "RunAcceptAgreements"; Mirror = "SettingsAgreementsCheck" },
        @{ Check = $IncludePinnedCheck; Name = "RunIncludePinned"; Mirror = "" }
    )) {
        $optionCheck = $runOption.Check
        $optionName = [string]$runOption.Name
        $optionMirror = [string]$runOption.Mirror
        $saveHandler = { & $SaveRunOption $optionName $optionCheck $optionMirror }.GetNewClosure()
        $optionCheck.Add_Checked($saveHandler)
        $optionCheck.Add_Unchecked($saveHandler)
    }

    foreach ($btn in @($SelectAllBtn, $DeselectAllBtn, $CopyCommandBtn, $ExportBtn, $ExportSourcesBtn, $EditSourcePolicyBtn, $DiagnosticsBtn, $UpdatePolicyBtn, $DownloadCacheBtn, $ImportBtn, $GalleryBtn, $InstallWinGetBtn, $ExportReportBtn, $RetryFailedBtn, $CancelBtn, $SkipPackageBtn, $LoadGroupBtn, $CompareGroupBtn, $SaveGroupBtn, $DeleteGroupBtn, $ClearSelectionBtn, $PackageDetailsCloseBtn, $ui["PinPackageBtn"], $ui["PinBlockingBtn"], $ui["PinInstalledBtn"], $ui["RemovePinBtn"])) {
        [void]$ui["Elements"]["SecButtons"].Add($btn)
    }
    foreach ($chk in @($SilentCheck, $AcceptCheck, $RemoveShortcutsCheck, $IncludePinnedCheck, $PrivateIconModeCheck, $CorporateModeCheck)) {
        [void]$ui["Elements"]["FooterChecks"].Add($chk)
    }

    # Total app count for display
    $totalApps = 0
    foreach ($cat in $Script:SoftwareDatabase.Keys) { $totalApps += $Script:SoftwareDatabase[$cat].Count }
    $ui["TotalApps"] = $totalApps
    $ui["WorkspaceSubtitle"].Text = "Browse and select from $totalApps curated packages ready for WinGet."
    $ui["SidebarSubtitle"].Text = "$($Script:SoftwareDatabase.Keys.Count) categories ready to browse."
    $ui["AppsById"] = @{}
    foreach ($cat in $Script:SoftwareDatabase.Keys) {
        foreach ($app in $Script:SoftwareDatabase[$cat]) { $ui["AppsById"][[string]$app.WingetId] = $app }
    }
    $ui["SearchGroupsById"] = @{}
    foreach ($groupName in $ui["BuiltInGroups"].Keys) {
        foreach ($packageId in @($ui["BuiltInGroups"][$groupName])) {
            if (!$ui["SearchGroupsById"].ContainsKey($packageId)) {
                $ui["SearchGroupsById"][$packageId] = [System.Collections.ArrayList]::new()
            }
            [void]$ui["SearchGroupsById"][$packageId].Add($groupName)
        }
    }

    $CountPill = $Window.FindName("CountPill")
    $UpdateGroupActionState = {
        $selected = $GroupCombo.SelectedItem
        $hasGroup = ($null -ne $selected) -and ($null -ne $selected.Tag)
        $isUserGroup = $hasGroup -and ($selected.Tag["Type"] -eq "user")
        $LoadGroupBtn.IsEnabled = $hasGroup
        $CompareGroupBtn.IsEnabled = $hasGroup
        $DeleteGroupBtn.IsEnabled = $isUserGroup
    }
    $UpdateCardLayout = {
        if ($ui["IsUpdateMode"]) { return }
        $available = $ui["MainScroll"].ViewportWidth
        if ($available -le 0) { $available = $ui["MainScroll"].ActualWidth }
        if ($available -le 0) { return }

        $available = [math]::Max(0, $available - $ui["MainScroll"].Padding.Left - $ui["MainScroll"].Padding.Right)
        $gap = 12
        $minWidth = 252
        $maxWidth = 420
        $columns = [math]::Max(1, [math]::Min(4, [math]::Floor($available / ($minWidth + $gap))))
        $targetWidth = [math]::Floor($available / $columns) - $gap
        $targetWidth = [math]::Max($minWidth, [math]::Min($maxWidth, $targetWidth))

        foreach ($card in $ui["Elements"]["CategoryCards"]) {
            $card.Width = $targetWidth
        }
    }
    $UpdateEmptyState = {
        $hasVisibleContent = $false
        foreach ($cat in $ui["Categories"]) {
            if ($cat["Card"].Visibility -eq [System.Windows.Visibility]::Visible) {
                $hasVisibleContent = $true
                break
            }
        }

        if ($hasVisibleContent) {
            $ui["EmptyStateBorder"].Visibility = [System.Windows.Visibility]::Collapsed
        } else {
            $ui["EmptyStateBorder"].Visibility = [System.Windows.Visibility]::Visible
            if ($ui["IsUpdateMode"]) {
                $ui["EmptyStateTitle"].Text = "No installed apps match the current view."
                $ui["EmptyStateBody"].Text = "Try a different search, or switch back to the full catalog to browse everything Wingetter can install."
                $ui["EmptyStateResetModeBtn"].Visibility = [System.Windows.Visibility]::Visible
            } else {
                $ui["EmptyStateTitle"].Text = "No apps match your current filters."
                $ui["EmptyStateBody"].Text = "Try another search term, or clear the filter to browse the full catalog."
                $ui["EmptyStateResetModeBtn"].Visibility = [System.Windows.Visibility]::Collapsed
            }
        }
    }
    # Every checkbox change lands here, and one pass walks all checkboxes and
    # rebuilds the preview. A bulk change (select all, load a group, enter update
    # view) raises SelectionBatchDepth so its rows skip this, then calls it once.
    $ui["SelectionBatchDepth"] = 0
    $UpdateSelectedCount = {
        if ([int]$ui["SelectionBatchDepth"] -gt 0) { return }
        $count = 0
        foreach ($cb in $ui["AllCheckboxes"].Values) { if ($cb.IsChecked -eq $true) { $count++ } }
        $SelectedCount.Text = $count.ToString()
        $theme = if ($ui["IsDark"]) { $ui["Themes"]["Dark"] } else { $ui["Themes"]["Light"] }
        $accentBrush = [System.Windows.Media.BrushConverter]::new().ConvertFromString($theme["AccentPrimary"])
        if ($count -gt 0) {
            $CountPill.BorderBrush = $accentBrush
            $CountPill.BorderThickness = [System.Windows.Thickness]::new(1)
            $SelectedCount.Foreground = $accentBrush
        } else {
            $CountPill.BorderBrush = [System.Windows.Media.BrushConverter]::new().ConvertFromString($theme["StatusPillBorder"])
            $CountPill.BorderThickness = [System.Windows.Thickness]::new(1)
            $SelectedCount.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString($theme["StatusPillText"])
        }

        $canUseSelectionActions = ($count -gt 0 -and -not [bool]$ui["PackageOperationRunning"])
        $InstallBtn.IsEnabled = $canUseSelectionActions
        $SaveGroupBtn.IsEnabled = $canUseSelectionActions
        $ExportBtn.IsEnabled = $canUseSelectionActions
        $CopyCommandBtn.IsEnabled = $canUseSelectionActions
        $ClearSelectionBtn.IsEnabled = $canUseSelectionActions
        $InstallBtn.Content = if ($count -gt 0) {
            if ($ui["IsUpdateMode"]) { "Review and update ($count)" } else { "Review and install ($count)" }
        } else {
            if ($ui["IsUpdateMode"]) { "Review and update" } else { "Review and install" }
        }

        $SelectionSummaryText.Text = if ($count -eq 0) { "No apps selected" } elseif ($count -eq 1) { "1 app selected" } else { "$count apps selected" }
        $SelectionEmptyText.Visibility = if ($count -eq 0) { [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }
        $SelectionPreviewPanel.Children.Clear()
        if ($count -gt 0) {
            $shown = 0
            foreach ($category in $Script:SoftwareDatabase.Keys) {
                foreach ($app in $Script:SoftwareDatabase[$category]) {
                    $packageId = [string]$app.WingetId
                    if (!$ui["AllCheckboxes"].ContainsKey($packageId) -or $ui["AllCheckboxes"][$packageId].IsChecked -ne $true) { continue }
                    if ($shown -ge 4) { continue }

                    $row = New-Object System.Windows.Controls.Border
                    $row.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString($theme["AppHoverBg"])
                    $row.BorderBrush = [System.Windows.Media.BrushConverter]::new().ConvertFromString($theme["SurfaceBorder"])
                    $row.BorderThickness = [System.Windows.Thickness]::new(1)
                    $row.CornerRadius = [System.Windows.CornerRadius]::new(8)
                    $row.Padding = [System.Windows.Thickness]::new(9, 8, 7, 8)
                    $row.Margin = [System.Windows.Thickness]::new(0, 7, 0, 0)

                    $grid = New-Object System.Windows.Controls.Grid
                    $iconCol = New-Object System.Windows.Controls.ColumnDefinition; $iconCol.Width = [System.Windows.GridLength]::Auto
                    $textCol = New-Object System.Windows.Controls.ColumnDefinition; $textCol.Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
                    $actionCol = New-Object System.Windows.Controls.ColumnDefinition; $actionCol.Width = [System.Windows.GridLength]::Auto
                    $grid.ColumnDefinitions.Add($iconCol); $grid.ColumnDefinitions.Add($textCol); $grid.ColumnDefinitions.Add($actionCol)

                    $glyph = New-Object System.Windows.Controls.Border
                    $glyph.Width = 28; $glyph.Height = 28; $glyph.CornerRadius = [System.Windows.CornerRadius]::new(6)
                    $glyph.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString((Get-LetterColor $app.Name))
                    $glyph.Margin = [System.Windows.Thickness]::new(0, 0, 9, 0)
                    $glyphText = New-Object System.Windows.Controls.TextBlock
                    $glyphText.Text = $app.Name.Substring(0, 1).ToUpperInvariant(); $glyphText.Foreground = [System.Windows.Media.Brushes]::White
                    $glyphText.FontSize = 12; $glyphText.FontWeight = [System.Windows.FontWeights]::SemiBold
                    $glyphText.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Center; $glyphText.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
                    $glyph.Child = $glyphText
                    [System.Windows.Controls.Grid]::SetColumn($glyph, 0)

                    $text = New-Object System.Windows.Controls.StackPanel
                    $name = New-Object System.Windows.Controls.TextBlock
                    $name.Text = [string]$app.Name; $name.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString($theme["PrimaryText"])
                    $name.FontSize = 11.5; $name.FontWeight = [System.Windows.FontWeights]::SemiBold; $name.TextTrimming = [System.Windows.TextTrimming]::CharacterEllipsis
                    $id = New-Object System.Windows.Controls.TextBlock
                    $id.Text = $packageId; $id.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString($theme["SecondaryText"])
                    $id.FontSize = 10; $id.Margin = [System.Windows.Thickness]::new(0, 2, 0, 0); $id.TextTrimming = [System.Windows.TextTrimming]::CharacterEllipsis
                    [void]$text.Children.Add($name); [void]$text.Children.Add($id)
                    [System.Windows.Controls.Grid]::SetColumn($text, 1)

                    $remove = New-Object System.Windows.Controls.Button
                    $remove.Content = [string][char]0xE711; $remove.FontFamily = [System.Windows.Media.FontFamily]::new("Segoe MDL2 Assets")
                    $remove.Width = 30; $remove.Height = 30; $remove.Padding = [System.Windows.Thickness]::new(0); $remove.Cursor = [System.Windows.Input.Cursors]::Hand
                    $remove.Style = $Window.FindResource("ToolBtn")
                    [System.Windows.Automation.AutomationProperties]::SetName($remove, "Remove $($app.Name) from selection")
                    $localPackageId = $packageId
                    $remove.Add_Click({ $ui["AllCheckboxes"][$localPackageId].IsChecked = $false }.GetNewClosure())
                    [System.Windows.Controls.Grid]::SetColumn($remove, 2)

                    [void]$grid.Children.Add($glyph); [void]$grid.Children.Add($text); [void]$grid.Children.Add($remove)
                    $row.Child = $grid
                    [void]$SelectionPreviewPanel.Children.Add($row)
                    $shown++
                }
            }
            if ($count -gt $shown) {
                $more = New-Object System.Windows.Controls.TextBlock
                $more.Text = "+$($count - $shown) more selected"
                $more.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString($theme["SecondaryText"])
                $more.FontSize = 10.5; $more.Margin = [System.Windows.Thickness]::new(2, 8, 0, 0)
                [void]$SelectionPreviewPanel.Children.Add($more)
            }
        }
        if ($ui["PageControls"].ContainsKey("QueueCount")) {
            $ui["PageControls"]["QueueCount"].Text = "$count selected"
            $ui["PageControls"]["QueueRunBtn"].IsEnabled = ($count -gt 0 -and -not [bool]$ui["PackageOperationRunning"])
        }
    }

    # ========================================================
    # FILTER LOGIC - search
    # ========================================================
    # Normalized source/scope/state search text, keyed by the handful of state
    # combinations that exist, so a keystroke never rebuilds it per app.
    $ui["SearchStateTextCache"] = @{}
    $ApplyFilter = {
        # A direct call supersedes a keystroke that is still waiting on the debounce.
        if ($ui["SearchDebounceTimer"]) { $ui["SearchDebounceTimer"].Stop() }
        $searchText = $SearchBox.Text.Trim()
        [string[]]$searchTokens = ConvertTo-WingetterSearchTokens -Query $searchText
        $hasSearchTokens = ($searchTokens.Count -gt 0)
        $visCount = 0
        $inUpdateMode = $ui["IsUpdateMode"]
        $updateOnly = [bool]$ui["UpdateOnlyMode"]
        $installedIds = $ui["InstalledIds"]
        $pinnedIds = $ui["PinnedIds"]
        $stateTextCache = $ui["SearchStateTextCache"]
        $defaultSourceName = [string]$ui["PackageSource"].Name
        $shownState = [System.Windows.Visibility]::Visible
        $hiddenState = [System.Windows.Visibility]::Collapsed
        $updateSort = if ($searchText -eq "" -and $inUpdateMode) { [string]$UpdateSortCombo.SelectedItem } else { "" }

        foreach ($cat in $ui["Categories"]) {
            $catApps = $cat["Apps"]

            if ($hasSearchTokens) {
                foreach ($appEntry in $catApps) {
                    $packageId = [string]$appEntry["WingetId"]
                    $isPinned = $pinnedIds.ContainsKey($packageId)
                    $installedRecord = if ($installedIds.ContainsKey($packageId)) { $installedIds[$packageId] } else { $null }
                    if ($installedRecord) {
                        $stateSource = [string]$installedRecord.Source
                        $stateScope = [string]$installedRecord.Scope
                        $stateUpdate = [bool]$installedRecord.IsUpdateAvailable
                        $stateKey = "1|$stateSource|$stateScope|$stateUpdate|$isPinned"
                    } else {
                        $stateSource = [string]$appEntry["Source"]
                        if ([string]::IsNullOrWhiteSpace($stateSource)) { $stateSource = $defaultSourceName }
                        $stateScope = ""
                        $stateUpdate = $false
                        $stateKey = "0|$stateSource|||$isPinned"
                    }
                    if (!$stateTextCache.ContainsKey($stateKey)) {
                        $stateTextCache[$stateKey] = Get-WingetterSearchStateText -Source $stateSource -Scope $stateScope -IsInstalled ([bool]$installedRecord) -IsPinned $isPinned -IsUpdateAvailable $stateUpdate
                    }
                    $appEntry["SearchStateText"] = $stateTextCache[$stateKey]
                }
            }
            [void](Invoke-WingetterSearchScoring -Tokens $searchTokens -Entries $catApps)

            $catVisible = 0
            foreach ($appEntry in $catApps) {
                $isShown = ([int]$appEntry["SearchScore"] -gt 0)
                if ($isShown -and $inUpdateMode) {
                    # In update mode, also require the app to be installed
                    $packageId = [string]$appEntry["WingetId"]
                    if (-not $installedIds.ContainsKey($packageId)) { $isShown = $false }
                    elseif ($updateOnly -and -not [bool]$installedIds[$packageId].IsUpdateAvailable) { $isShown = $false }
                }
                $appEntry["IsShown"] = $isShown
                $appBorder = $appEntry["Border"]
                if ($isShown) {
                    if ($appBorder.Visibility -ne $shownState) { $appBorder.Visibility = $shownState }
                    $catVisible++
                    $visCount++
                } elseif ($appBorder.Visibility -ne $hiddenState) {
                    $appBorder.Visibility = $hiddenState
                }
            }

            # Re-stacking a card detaches and re-attaches every row, which is the
            # expensive part of a keystroke. Hidden rows can sit anywhere, so only
            # re-stack when the rows on screen are out of order.
            $appsStack = $cat["AppsStack"]
            if ($appsStack -and $catVisible -gt 0) {
                if ($updateSort -eq "Installed Version") {
                    $orderedEntries = @($catApps | Sort-Object @{ Expression = {
                        $wid = [string]$_["WingetId"]
                        if ($ui["InstalledIds"].ContainsKey($wid)) { [string]$ui["InstalledIds"][$wid].InstalledVersion } else { "" }
                    } })
                } elseif ($updateSort -eq "Name") {
                    $orderedEntries = @($catApps | Sort-Object @{ Expression = { [string]$_["Name"] } })
                } else {
                    # Best score first, catalog order within a score. A card's rows are
                    # stored in catalog order, so the row position is packed into the
                    # low digits of one sortable key. (The two-array Array.Sort overload
                    # sorts a converted copy of the items here and leaves them unsorted.)
                    $appCount = $catApps.Count
                    $sortKeys = New-Object 'long[]' $appCount
                    for ($i = 0; $i -lt $appCount; $i++) {
                        $sortKeys[$i] = ([long]100000 * -[int]$catApps[$i]["SearchScore"]) + $i
                    }
                    [Array]::Sort($sortKeys)
                    $orderedEntries = New-Object 'object[]' $appCount
                    for ($i = 0; $i -lt $appCount; $i++) {
                        $orderedEntries[$i] = $catApps[[int]((($sortKeys[$i] % 100000) + 100000) % 100000)]
                    }
                }

                $shownOrder = New-Object System.Collections.Generic.List[object]
                foreach ($entry in $orderedEntries) {
                    if ($entry["IsShown"]) { $shownOrder.Add($entry["Border"]) }
                }
                $stackChildren = $appsStack.Children
                $inOrder = ($stackChildren.Count -eq $orderedEntries.Count)
                if ($inOrder) {
                    $position = 0
                    foreach ($child in $stackChildren) {
                        if ($child.Visibility -ne $shownState) { continue }
                        if ($position -ge $shownOrder.Count -or -not [object]::ReferenceEquals($child, $shownOrder[$position])) { $inOrder = $false; break }
                        $position++
                    }
                    if ($position -ne $shownOrder.Count) { $inOrder = $false }
                }
                if (-not $inOrder) {
                    $stackChildren.Clear()
                    foreach ($entry in $orderedEntries) {
                        [void]$stackChildren.Add($entry["Border"])
                    }
                }
            }

            $cardState = if ($catVisible -gt 0) { $shownState } else { $hiddenState }
            if ($cat["Card"].Visibility -ne $cardState) { $cat["Card"].Visibility = $cardState }
        }

        $total = if ($inUpdateMode) { $ui["InstalledIds"].Count } else { $ui["TotalApps"] }
        $VisibleCountText.Text = if ($searchText -ne "") {
            if ($visCount -eq 1) { "1 match" } else { "$visCount matches" }
        } elseif ($inUpdateMode) {
            if ($total -eq 1) { "1 installed app ready" } else { "$total installed apps ready" }
        } else {
            "$total apps available"
        }
        $ClearSearchBtn.Visibility = if ($searchText -ne "") { [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }
        & $UpdateEmptyState
        & $UpdateCardLayout
    }

    # ========================================================
    # APPLY THEME
    # ========================================================
    $ApplyTheme = {
        $themeName = if ($ui["IsDark"]) { "Dark" } else { "Light" }
        $t = $ui["Themes"][$themeName]
        $bc = [System.Windows.Media.BrushConverter]::new()

        $ui["HoverBg"]    = $t["AppHoverBg"]
        $ui["SelectedBg"] = $t["AppSelectedBg"]

        $ui["Window"].Background              = $bc.ConvertFromString($t["WindowBg"])
        $ui["HeaderBorder"].Background        = $bc.ConvertFromString($t["HeaderBg"])
        # Header title gradient (matches splash screen)
        $titleGrad = New-Object System.Windows.Media.LinearGradientBrush
        $titleGrad.StartPoint = [System.Windows.Point]::new(0, 0)
        $titleGrad.EndPoint = [System.Windows.Point]::new(1, 0)
        if ($ui["IsDark"]) {
            $titleGrad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString("#8cd2ff"), 0)))
            $titleGrad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString("#d3f1ff"), 1)))
        } else {
            $titleGrad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString("#ffffff"), 0)))
            $titleGrad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString("#d6e2ee"), 1)))
        }
        $ui["HeaderTitle"].Foreground         = $titleGrad
        $accentGrad = New-Object System.Windows.Media.LinearGradientBrush
        $accentGrad.StartPoint = [System.Windows.Point]::new(0, 0)
        $accentGrad.EndPoint = [System.Windows.Point]::new(1, 0)
        if ($ui["IsDark"]) {
            $accentGrad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString("#3da4ff"), 0)))
            $accentGrad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString("#7dd3fc"), 0.58)))
            $accentGrad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString("#22c55e"), 1)))
        } else {
            $accentGrad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString("#2563eb"), 0)))
            $accentGrad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString("#60a5fa"), 0.58)))
            $accentGrad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString("#16a34a"), 1)))
        }
        $ui["AccentBar"].Background           = $accentGrad
        $ui["HeaderSubtitle"].Foreground      = $bc.ConvertFromString($t["HeaderSubText"])
        $ui["WorkspaceTitle"].Foreground      = $bc.ConvertFromString($t["PrimaryText"])
        $ui["WorkspaceSubtitle"].Foreground   = $bc.ConvertFromString($t["SecondaryText"])
        $ui["ToolbarBorder"].Background       = $bc.ConvertFromString($t["ToolbarBg"])
        $ui["ToolbarBorder"].BorderBrush      = $bc.ConvertFromString($t["ToolbarBorder"])
        $ui["StatusPill"].Background          = $bc.ConvertFromString($t["StatusPillBg"])
        $ui["StatusPill"].BorderBrush         = $bc.ConvertFromString($t["StatusPillBorder"])
        $ui["WinGetStatusCtl"].Foreground     = $bc.ConvertFromString($t["StatusPillText"])
        $ui["CountPill"].Background           = $bc.ConvertFromString($t["StatusPillBg"])
        $ui["CountPill"].BorderBrush          = $bc.ConvertFromString($t["StatusPillBorder"])
        $ui["CountLabel1"].Foreground         = $bc.ConvertFromString($t["StatusPillText"])
        $ui["FooterBorder"].Background        = $bc.ConvertFromString($t["FooterBg"])
        $ui["FooterBorder"].BorderBrush       = $bc.ConvertFromString($t["FooterBorder"])
        $ui["ProgressTextCtl"].Foreground     = $bc.ConvertFromString($t["FooterText"])
        $ui["ProgressBarCtl"].Background      = $bc.ConvertFromString($t["ProgressBg"])
        $progressGrad = New-Object System.Windows.Media.LinearGradientBrush
        $progressGrad.StartPoint = [System.Windows.Point]::new(0, 0)
        $progressGrad.EndPoint = [System.Windows.Point]::new(1, 0)
        $progressGrad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString($t["AccentPrimary"]), 0)))
        $progressGrad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString($t["AccentText"]), 1)))
        $ui["ProgressBarCtl"].Foreground      = $progressGrad
        $ui["ProgressPctCtl"].Foreground      = $bc.ConvertFromString($t["ProgressText"])

        # Search bar
        $ui["SearchBorder"].Background  = $bc.ConvertFromString($t["SearchBg"])
        $ui["SearchBorder"].BorderBrush = $bc.ConvertFromString($t["SearchBorder"])
        $ui["SearchBox"].Foreground     = $bc.ConvertFromString($t["SearchText"])
        $ui["SearchPlaceholder"].Foreground = $bc.ConvertFromString($t["SearchPlaceholder"])

        # Visible count
        $ui["VisibleCountBorder"].Background = $bc.ConvertFromString($t["CountBg"])
        $ui["VisibleCountBorder"].BorderBrush = $bc.ConvertFromString($t["SecBtnBorder"])
        $ui["VisibleCountText"].Foreground   = $bc.ConvertFromString($t["CountText"])
        $ui["ToolbarHintBorder"].Background  = $bc.ConvertFromString($t["CountBg"])
        $ui["ToolbarHintBorder"].BorderBrush = $bc.ConvertFromString($t["SecBtnBorder"])
        $ui["ToolbarHintText"].Foreground    = $bc.ConvertFromString($t["FooterText"])
        $UpdateSortLabel.Foreground          = $bc.ConvertFromString($t["FooterText"])

        # DynamicResource brush updates (ComboBox, ScrollBar, Dividers, CheckBox)
        $res = $ui["Window"].Resources
        $toColor = { param([string]$hex) [System.Windows.Media.ColorConverter]::ConvertFromString($hex) }
        $res["ComboBg"]          = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["ComboBg"]))
        $res["ComboBorder"]      = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["ComboBorder"]))
        $res["ComboPopupBg"]     = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["ComboPopupBg"]))
        $res["ComboArrow"]       = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["ComboArrow"]))
        $res["ComboItemHover"]   = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["ComboItemHover"]))
        $res["ComboItemText"]    = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["ComboItemText"]))
        $res["ComboDisabledText"]= [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["ComboDisabledText"]))
        $res["ScrollThumbBg"]    = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["ScrollThumbBg"]))
        $res["ScrollThumbHover"] = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["ScrollThumbHover"]))
        $res["DividerBrush"]     = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["DividerColor"]))
        $res["ChkBorder"]        = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["ChkBorder"]))
        $res["ChkBorderHover"]   = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["ChkBorderHover"]))
        $res["ChkMark"]          = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["ChkMark"]))
        $res["ChkText"]          = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["ChkText"]))
        $res["BtnDisabledBg"]    = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["BtnDisabledBg"]))
        $res["UpdateBtnBg"]      = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["UpdateBtnBg"]))
        $res["UpdateBtnHover"]   = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["UpdateBtnHover"]))
        $res["AccentGreenBg"]    = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["AccentPrimary"]))
        $res["AccentGreenHover"] = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["AccentPrimaryHover"]))
        $res["SurfaceBg"]        = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["SurfaceBg"]))
        $res["SurfaceRaisedBg"]  = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["SurfaceRaisedBg"]))
        $res["SurfaceBorder"]    = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["SurfaceBorder"]))
        $res["PrimaryText"]      = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["PrimaryText"]))
        $res["SecondaryText"]    = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["SecondaryText"]))
        $res["AccentText"]       = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["AccentText"]))
        $res["SidebarText"]      = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["SidebarText"]))
        $res["SidebarHover"]     = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["SidebarHover"]))
        $res["SidebarActive"]    = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["SidebarActive"]))

        # Search icon
        $ui["SearchIcon"].Foreground = $bc.ConvertFromString($t["SearchIcon"])

        # Version pill
        $ui["VersionPill"].Background = $bc.ConvertFromString($t["StatusPillBg"])
        $ui["VersionPill"].BorderBrush = $bc.ConvertFromString($t["StatusPillBorder"])
        $ui["HeaderVersion"].Foreground = $bc.ConvertFromString($t["VersionText"])

        $el = $ui["Elements"]
        for ($i = 0; $i -lt $el["CategoryCards"].Count; $i++) {
            $el["CategoryCards"][$i].Background  = $bc.ConvertFromString($t["CategoryCardBg"])
            $el["CategoryCards"][$i].BorderBrush = $bc.ConvertFromString($t["CategoryCardBorder"])
        }
        for ($i = 0; $i -lt $el["CategoryHeaders"].Count; $i++) {
            $el["CategoryHeaders"][$i].Background  = $bc.ConvertFromString($t["CategoryHeaderBg"])
            $el["CategoryHeaders"][$i].BorderBrush = $bc.ConvertFromString($t["CategoryHeaderBorder"])
        }
        for ($i = 0; $i -lt $el["CategoryTitles"].Count; $i++) {
            $el["CategoryTitles"][$i].Foreground = $bc.ConvertFromString($t["CategoryTitle"])
        }
        for ($i = 0; $i -lt $el["CategoryAlls"].Count; $i++) {
            $el["CategoryAlls"][$i].Foreground = $bc.ConvertFromString($t["CategoryAllText"])
        }
        for ($i = 0; $i -lt $el["CountBadges"].Count; $i++) {
            $el["CountBadges"][$i].Background = $bc.ConvertFromString($t["CountBadgeBg"])
        }
        for ($i = 0; $i -lt $el["CountTexts"].Count; $i++) {
            $el["CountTexts"][$i].Foreground = $bc.ConvertFromString($t["CountBadgeText"])
        }
        for ($i = 0; $i -lt $el["AppLabels"].Count; $i++) {
            $labelColor = if (($i -lt $el["InstalledDots"].Count) -and ($el["InstalledDots"][$i].Visibility -eq [System.Windows.Visibility]::Visible) -and (-not $ui["IsUpdateMode"])) {
                $t["AppSubtleText"]
            } else {
                $t["AppText"]
            }
            $el["AppLabels"][$i].Foreground = $bc.ConvertFromString($labelColor)
        }
        for ($i = 0; $i -lt $el["AppStatusBadges"].Count; $i++) {
            $el["AppStatusBadges"][$i].Background = $bc.ConvertFromString($t["InstalledBadgeBg"])
            $el["AppStatusBadges"][$i].BorderBrush = $bc.ConvertFromString($t["InstalledBadgeBg"])
        }
        for ($i = 0; $i -lt $el["AppStatusTexts"].Count; $i++) {
            $el["AppStatusTexts"][$i].Foreground = $bc.ConvertFromString($t["InstalledBadgeText"])
        }
        foreach ($pinBadge in @($ui["PinBadgesById"].Values)) {
            $pinBadge.Background = $bc.ConvertFromString($t["PinBadgeBg"])
            $pinBadge.BorderBrush = $bc.ConvertFromString($t["PinBadgeBorder"])
            if ($pinBadge.Child) { $pinBadge.Child.Foreground = $bc.ConvertFromString($t["PinBadgeText"]) }
        }
        for ($i = 0; $i -lt $el["AppBorders"].Count; $i++) {
            $ab = $el["AppBorders"][$i]
            $cb = $ab.Child.Children[0]
            if ($cb.IsChecked) { $ab.Background = $bc.ConvertFromString($t["AppSelectedBg"]) }
            else { $ab.Background = [System.Windows.Media.Brushes]::Transparent }
        }
        foreach ($btn in $el["SecButtons"]) {
            $btn.Background  = $bc.ConvertFromString($t["SecBtnBg"])
            $btn.BorderBrush = $bc.ConvertFromString($t["SecBtnBorder"])
            $btn.Foreground  = $bc.ConvertFromString($t["SecBtnText"])
        }
        foreach ($chk in $el["FooterChecks"]) { $chk.Foreground = $bc.ConvertFromString($t["CheckboxText"]) }
        try {
            $ModeBtn.ApplyTemplate()
            $modeBorder = [System.Windows.Media.VisualTreeHelper]::GetChild($ModeBtn, 0)
            if ($modeBorder) {
                $modeBorder.Background = $bc.ConvertFromString($t["SecBtnBg"])
                $modeBorder.BorderBrush = $bc.ConvertFromString($t["SecBtnBorder"])
                $iconTb = $modeBorder.Child
                if ($iconTb) { $iconTb.Text = if ($ui["IsDark"]) { [char]0xE706 } else { [char]0xE708 } }
            }
        } catch {}

        # Sidebar theming
        try {
            $ui["SidebarBorder"].Background = $bc.ConvertFromString($t["SidebarBg"])
            $ui["SidebarBorder"].BorderBrush = $bc.ConvertFromString($t["SidebarBorder"])
            $SidebarHeaderBorder.BorderBrush = $bc.ConvertFromString($t["SidebarBorder"])
            $ui["SidebarTitle"].Foreground = $bc.ConvertFromString($t["CategoryTitle"])
            $ui["SidebarSubtitle"].Foreground = $bc.ConvertFromString($t["SidebarSubtitle"])
            foreach ($sbBtn in $ui["Elements"]["SidebarButtons"]) {
                $sbBtn.Foreground = $bc.ConvertFromString($t["SidebarText"])
            }
            foreach ($sbCount in $ui["Elements"]["SidebarCounts"]) {
                $sbCount.Foreground = $bc.ConvertFromString($t["SidebarCountText"])
            }
            foreach ($sbRow in $ui["Elements"]["SidebarRows"]) {
                if ($ui["ActiveSidebarRow"] -eq $sbRow) {
                    $sbRow.Background = $bc.ConvertFromString($t["SidebarActive"])
                } else {
                    $sbRow.Background = [System.Windows.Media.Brushes]::Transparent
                }
            }
        } catch {}

        # Workspace navigation rail and page surfaces
        try {
            $ui["NavRail"].Background = $bc.ConvertFromString($t["SidebarBg"])
            $ui["NavRail"].BorderBrush = $bc.ConvertFromString($t["SidebarBorder"])
            $ui["NavBrandMark"].Background = $bc.ConvertFromString($t["AccentPrimary"])
            $ui["NavBrandTitle"].Foreground = $bc.ConvertFromString($t["PrimaryText"])
            $ui["NavBrandVersion"].Foreground = $bc.ConvertFromString($t["SidebarSubtitle"])
            foreach ($navButton in @($ui["NavButtons"])) {
                if ($null -eq $navButton) { continue }
                $navButton.Foreground = $bc.ConvertFromString($t["SidebarText"])
                $navButton.Background = if ([string]$navButton.Tag -eq [string]$ui["ActivePage"]) {
                    $bc.ConvertFromString($t["SidebarActive"])
                } else {
                    [System.Windows.Media.Brushes]::Transparent
                }
            }
        } catch {}

        # Log panel theming
        try {
            $ui["LogPanelBorder"].Background = $bc.ConvertFromString($t["LogBg"])
            $ui["LogPanelBorder"].BorderBrush = $bc.ConvertFromString($t["LogBorder"])
            $ui["LogTitle"].Foreground = $bc.ConvertFromString($t["CategoryTitle"])
            $ui["LogSubtitle"].Foreground = $bc.ConvertFromString($t["FooterText"])
            foreach ($logEntry in @($LogEntriesPanel.Children)) {
                $logStatus = Get-WingetterLogStatusKind -Status ([string]$logEntry.Tag)
                $logBg = switch ($logStatus) {
                    "SUCCESS" { if ($ui["IsDark"]) { "#183a2c" } else { "#ecfaf2" } }
                    "DOWNLOADED" { if ($ui["IsDark"]) { "#183a2c" } else { "#ecfaf2" } }
                    "UP TO DATE" { if ($ui["IsDark"]) { "#3d3119" } else { "#fff8ea" } }
                    "CANCELLED" { if ($ui["IsDark"]) { "#3d3119" } else { "#fff8ea" } }
                    "FAILED" { if ($ui["IsDark"]) { "#3d2024" } else { "#fdf0f2" } }
                    "ERROR" { if ($ui["IsDark"]) { "#3d2024" } else { "#fdf0f2" } }
                    default { $t["LogEntryBg"] }
                }
                $logEntry.Background = $bc.ConvertFromString($logBg)
                $grid = $logEntry.Child
                if ($grid -and $grid.Children.Count -ge 2) {
                    $grid.Children[0].Foreground = $bc.ConvertFromString($t["LogText"])
                    $badge = $grid.Children[1]
                    $badge.Background = $bc.ConvertFromString($t["LogEntryBg"])
                    $statusColor = switch ($logStatus) {
                        "SUCCESS" { $t["LogSuccess"] }
                        "DOWNLOADED" { $t["LogSuccess"] }
                        "FAILED" { $t["LogFail"] }
                        "ERROR" { $t["LogFail"] }
                        default { $t["LogSkip"] }
                    }
                    if ($badge.Child) { $badge.Child.Foreground = $bc.ConvertFromString($statusColor) }
                }
            }
        } catch {}

        # Package detail panel theming
        try {
            $ui["PackageDetailsBorder"].Background = $bc.ConvertFromString($t["LogBg"])
            $ui["PackageDetailsBorder"].BorderBrush = $bc.ConvertFromString($t["LogBorder"])
            $ui["PackageDetailsTitle"].Foreground = $bc.ConvertFromString($t["CategoryTitle"])
            $ui["PackageDetailsSubtitle"].Foreground = $bc.ConvertFromString($t["FooterText"])
            foreach ($label in $ui["DetailLabels"]) { if ($label) { $label.Foreground = $bc.ConvertFromString($t["FooterText"]) } }
            foreach ($value in $ui["DetailValues"]) { if ($value) { $value.Foreground = $bc.ConvertFromString($t["LogText"]) } }
            $ui["DetailWarnings"].Foreground = $bc.ConvertFromString($t["LogSkip"])
        } catch {}

        try {
            $ui["EmptyStateBorder"].Background = $bc.ConvertFromString($t["EmptyStateBg"])
            $ui["EmptyStateBorder"].BorderBrush = $bc.ConvertFromString($t["EmptyStateBorder"])
            $EmptyStateEyebrow.Foreground = $bc.ConvertFromString($t["CategoryTitle"])
            $ui["EmptyStateTitle"].Foreground = $bc.ConvertFromString($t["EmptyStateTitle"])
            $ui["EmptyStateBody"].Foreground = $bc.ConvertFromString($t["EmptyStateText"])
        } catch {}

        # Collapse arrow theming
        foreach ($arrow in $ui["Elements"]["CollapseArrows"]) {
            $arrow.Foreground = $bc.ConvertFromString($t["CollapseArrow"])
        }
    }

    # ========================================================
    # BUILD CATEGORIES (instant - icons lazy-loaded after open)
    # ========================================================
    $splash = Show-Splash
    if (-not $SmokeTest) { [void]$splash.Window.Show() }
    try {
    Update-Splash $splash "Building interface..." 50

    $toBrush = { param([string]$hex) [System.Windows.Media.BrushConverter]::new().ConvertFromString($hex) }
    $SetDetailText = {
        param([object]$TextBlock, [string]$Value)
        if ($TextBlock) {
            $TextBlock.Text = if ([string]::IsNullOrWhiteSpace($Value)) { "-" } else { $Value }
        }
    }
    $SetPinVisual = {
        param([string]$PackageId, [object]$PinStatus)
        if (!$PackageId) { return }
        if ($PinStatus -and $PinStatus.IsPinned) {
            $ui["PinnedIds"][$PackageId] = $PinStatus.PinType
        } elseif ($ui["PinnedIds"].ContainsKey($PackageId)) {
            $ui["PinnedIds"].Remove($PackageId)
        }

        if ($ui["PinBadgesById"].ContainsKey($PackageId)) {
            $badge = $ui["PinBadgesById"][$PackageId]
            if ($PinStatus -and $PinStatus.IsPinned) {
                $badge.Visibility = [System.Windows.Visibility]::Visible
                $badge.ToolTip = $PinStatus.Summary
            } else {
                $badge.Visibility = [System.Windows.Visibility]::Collapsed
                $badge.ToolTip = "Not pinned"
            }
        }
    }
    $RefreshPinControls = {
        param([object]$PinStatus)
        $hasSelection = $null -ne $ui["SelectedPackage"]
        foreach ($btn in @($ui["PinPackageBtn"], $ui["PinBlockingBtn"], $ui["PinInstalledBtn"], $ui["RemovePinBtn"])) {
            if ($btn) { $btn.IsEnabled = $hasSelection }
        }
        if ($ui["RemovePinBtn"]) {
            $ui["RemovePinBtn"].IsEnabled = ($hasSelection -and $PinStatus -and $PinStatus.IsPinned)
        }
        if ($ui["DetailPinState"]) {
            $ui["DetailPinState"].Text = if ($PinStatus) { $PinStatus.Summary } else { "-" }
        }
    }
    $ui["DetailsFetchId"] = 0
    $ui["DetailsQueue"] = [System.Collections.Concurrent.ConcurrentQueue[object]]::new()
    $ui["DetailsWorker"] = $null
    $ui["DetailsRunspace"] = $null

    $ApplyDetailsResult = {
        param([object]$Result)
        if ($Result.FetchId -ne $ui["DetailsFetchId"]) { return }
        $App = $ui["SelectedPackage"]
        if ($null -eq $App -or [string]$App.WingetId -ne [string]$Result.PackageId) { return }

        $details = $Result.Details
        $pinStatus = $Result.PinStatus
        $sourceName = $Result.SourceName
        $policyCheck = $Result.PolicyCheck

        & $SetDetailText $ui["DetailSource"] (Get-WingetterPackageSourceTrustSummary -Policy $ui["SourcePolicy"] -SourceName $(if ($details.Source) { $details.Source } else { $sourceName }))
        & $SetDetailText $ui["DetailPublisher"] $details.Publisher
        $installedRecord = if ($ui["InstalledIds"].ContainsKey($App.WingetId)) { $ui["InstalledIds"][$App.WingetId] } else { $null }
        $installedText = if ($details.InstalledVersion) {
            $details.InstalledVersion
        } elseif ($installedRecord -and $installedRecord.InstalledVersion) {
            $installedRecord.InstalledVersion
        } elseif ($installedRecord) {
            "Detected"
        } else {
            "Not detected"
        }
        $latestVersion = if ($details.LatestVersion) { $details.LatestVersion } elseif ($installedRecord -and $installedRecord.AvailableVersion) { $installedRecord.AvailableVersion } else { "" }
        if ($latestVersion) { $installedText = "$installedText / latest $latestVersion" }
        & $SetDetailText $ui["DetailInstalledVersion"] $installedText
        & $SetDetailText $ui["DetailInstallerType"] $details.InstallerType
        & $SetDetailText $ui["DetailInstallerUrl"] $(if ($details.InstallerUrl) { "URL: $($details.InstallerUrl)" } elseif ($details.Homepage) { "Homepage: $($details.Homepage)" } else { "" })
        & $SetDetailText $ui["DetailSha256"] $details.InstallerSha256
        $warnings = @($details.Warnings)
        if ($policyCheck -and !$policyCheck.Allowed) { $warnings += $policyCheck.Reason }
        if ($warnings.Count -gt 0) {
            $ui["DetailWarnings"].Text = "Warnings: $($warnings -join ' ')"
        } else {
            $ui["DetailWarnings"].Text = ""
        }
        & $SetPinVisual $App.WingetId $pinStatus
        & $RefreshPinControls $pinStatus
        if ($Result.Error) {
            $ui["PackageDetailsSubtitle"].Text = "$($App.WingetId) - $($Result.Error)"
        } else {
            $ui["PackageDetailsSubtitle"].Text = "$($App.WingetId) - metadata from winget show"
        }
    }

    $ShowPackageDetails = {
        param([object]$App)

        $ui["SelectedPackage"] = $App
        $ui["DetailsFetchId"]++
        $fetchId = $ui["DetailsFetchId"]
        $ui["PackageDetailsBorder"].Visibility = [System.Windows.Visibility]::Visible
        $ui["PackageDetailsTitle"].Text = $App.Name
        $sourceName = Get-WingetterPackageCatalogSourceName -App $App -DefaultSource $ui["PackageSource"].Name
        $policyCheck = Test-WingetterPackageAllowedBySourcePolicy -Policy $ui["SourcePolicy"] -PackageId $App.WingetId -SourceName $sourceName
        $ui["PackageDetailsSubtitle"].Text = "$($App.WingetId) - loading source and installer metadata..."
        & $SetDetailText $ui["DetailSource"] "-"
        & $SetDetailText $ui["DetailPublisher"] "-"
        & $SetDetailText $ui["DetailInstalledVersion"] "-"
        & $SetDetailText $ui["DetailInstallerType"] "-"
        & $SetDetailText $ui["DetailInstallerUrl"] "-"
        & $SetDetailText $ui["DetailSha256"] "-"
        $ui["DetailWarnings"].Text = ""
        & $RefreshPinControls $null
        & $SetDetailText $ui["DetailPinState"] "Loading..."

        if ($ui["DetailsWorker"]) {
            try {
                if ($ui["DetailsHandle"] -and -not $ui["DetailsHandle"].IsCompleted) { $ui["DetailsWorker"].Stop() }
                $ui["DetailsWorker"].Dispose()
            } catch {}
        }
        if ($ui["DetailsRunspace"]) {
            try { $ui["DetailsRunspace"].Close() } catch {}
        }
        $detailsQueue = $ui["DetailsQueue"]
        $detailsSourceRoot = Get-WingetterUiModuleDirectory
        $detailsRunspace = [runspacefactory]::CreateRunspace()
        $detailsRunspace.Open()
        $ui["DetailsRunspace"] = $detailsRunspace
        $detailsPs = [PowerShell]::Create()
        $detailsPs.Runspace = $detailsRunspace
        $ui["DetailsWorker"] = $detailsPs

        [void]$detailsPs.AddScript({
            param($queue, $fetchId, $packageId, $sourceName, $policyCheck, $commonPath, $winGetPath, $sourcesPath, $packageSourceName)
            try {
                . $commonPath
                . $winGetPath
                . $sourcesPath
                $adapter = Get-WingetterPackageSourceAdapter -Name $packageSourceName
                $details = Get-WingetterPackageSourceDetails -SourceAdapter $adapter -PackageId $packageId -SourceName $sourceName
                $pinStatus = Get-WingetterPackageSourcePinStatus -SourceAdapter $adapter -PackageId $packageId -SourceName $sourceName
                $queue.Enqueue([PSCustomObject]@{
                    FetchId     = $fetchId
                    PackageId   = $packageId
                    SourceName  = $sourceName
                    PolicyCheck = $policyCheck
                    Details     = $details
                    PinStatus   = $pinStatus
                    Error       = ""
                })
            } catch {
                $queue.Enqueue([PSCustomObject]@{
                    FetchId     = $fetchId
                    PackageId   = $packageId
                    SourceName  = $sourceName
                    PolicyCheck = $policyCheck
                    Details     = [PSCustomObject]@{ Source = ""; Publisher = ""; InstalledVersion = ""; LatestVersion = ""; InstallerType = ""; InstallerUrl = ""; InstallerSha256 = ""; Homepage = ""; Warnings = @() }
                    PinStatus   = [PSCustomObject]@{ PackageId = $packageId; IsPinned = $false; PinType = "None"; Summary = "Error" }
                    Error       = $_.Exception.Message
                })
            }
        })
        [void]$detailsPs.AddArgument($detailsQueue)
        [void]$detailsPs.AddArgument($fetchId)
        [void]$detailsPs.AddArgument([string]$App.WingetId)
        [void]$detailsPs.AddArgument($sourceName)
        [void]$detailsPs.AddArgument($policyCheck)
        [void]$detailsPs.AddArgument((Join-Path $detailsSourceRoot "Wingetter.Common.ps1"))
        [void]$detailsPs.AddArgument((Join-Path $detailsSourceRoot "Wingetter.WinGet.ps1"))
        [void]$detailsPs.AddArgument((Join-Path $detailsSourceRoot "Wingetter.Sources.ps1"))
        [void]$detailsPs.AddArgument([string]$ui["PackageSource"].Name)
        $ui["DetailsHandle"] = $detailsPs.BeginInvoke()
    }
    $PackageDetailsCloseBtn.Add_Click({ $ui["PackageDetailsBorder"].Visibility = [System.Windows.Visibility]::Collapsed }.GetNewClosure())
    $ApplyPinOperation = {
        param([string]$Operation)
        if ($null -eq $ui["SelectedPackage"]) { return }
        try {
            $package = $ui["SelectedPackage"]
            $ui["DetailPinState"].Text = "Updating pin..."
            foreach ($btn in @($ui["PinPackageBtn"], $ui["PinBlockingBtn"], $ui["PinInstalledBtn"], $ui["RemovePinBtn"])) {
                if ($btn) { $btn.IsEnabled = $false }
            }
            [void]$Window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)

            $pinSource = Get-WingetterPackageCatalogSourceName -App $package -DefaultSource $ui["PackageSource"].Name
            $result = Invoke-WingetterPackageSourcePinOperation -SourceAdapter $ui["PackageSource"] -PackageId $package.WingetId -Operation $Operation -SourceName $pinSource
            $pinStatus = Get-WingetterPackageSourcePinStatus -SourceAdapter $ui["PackageSource"] -PackageId $package.WingetId -SourceName $pinSource
            & $SetPinVisual $package.WingetId $pinStatus
            & $RefreshPinControls $pinStatus
            if ($result.Success) {
                $ui["PackageDetailsSubtitle"].Text = "$($package.WingetId) - pin command completed"
            } else {
                $pinFailureDetail = [string](Get-WingetterObjectPropertyValue -InputObject $result -PropertyName "Detail")
                $ui["DetailWarnings"].Text = (@("Pin command failed:", $pinFailureDetail, [string]$result.Output) | Where-Object { $_ }) -join " "
                $ui["PackageDetailsSubtitle"].Text = "$($package.WingetId) - pin command failed"
            }
        } catch {
            $ui["DetailWarnings"].Text = "Pin operation failed: $($_.Exception.Message)"
        }
    }
    $ui["PinPackageBtn"].Add_Click({ & $ApplyPinOperation "Pin" }.GetNewClosure())
    $ui["PinBlockingBtn"].Add_Click({ & $ApplyPinOperation "Block" }.GetNewClosure())
    $ui["PinInstalledBtn"].Add_Click({ & $ApplyPinOperation "PinInstalled" }.GetNewClosure())
    $ui["RemovePinBtn"].Add_Click({ & $ApplyPinOperation "Remove" }.GetNewClosure())
    $appNum = 0

    foreach ($category in $Script:SoftwareDatabase.Keys) {
        $catData = @{ Card = $null; Apps = [System.Collections.ArrayList]::new() }

        $categoryBorder = New-Object System.Windows.Controls.Border
        $categoryBorder.Background = (& $toBrush "#0d1b2b")
        $categoryBorder.BorderBrush = (& $toBrush "#1f3145")
        $categoryBorder.BorderThickness = [System.Windows.Thickness]::new(1)
        $categoryBorder.CornerRadius = [System.Windows.CornerRadius]::new(12)
        $categoryBorder.Margin = [System.Windows.Thickness]::new(6, 6, 6, 6)
        $categoryBorder.Width = 252
        [void]$ui["Elements"]["CategoryCards"].Add($categoryBorder)
        $catData["Card"] = $categoryBorder

        $categoryStack = New-Object System.Windows.Controls.StackPanel

        $headerBorder = New-Object System.Windows.Controls.Border
        $headerBorder.Background = (& $toBrush "#0f2133")
        $headerBorder.CornerRadius = [System.Windows.CornerRadius]::new(12, 12, 0, 0)
        $headerBorder.Padding = [System.Windows.Thickness]::new(12, 10, 12, 10)
        $headerBorder.BorderBrush = (& $toBrush "#21354a")
        $headerBorder.BorderThickness = [System.Windows.Thickness]::new(0, 0, 0, 1)
        [void]$ui["Elements"]["CategoryHeaders"].Add($headerBorder)

        $headerGrid = New-Object System.Windows.Controls.Grid
        $col0 = New-Object System.Windows.Controls.ColumnDefinition; $col0.Width = [System.Windows.GridLength]::Auto
        $col1 = New-Object System.Windows.Controls.ColumnDefinition; $col1.Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
        $col2 = New-Object System.Windows.Controls.ColumnDefinition; $col2.Width = [System.Windows.GridLength]::Auto
        $col3 = New-Object System.Windows.Controls.ColumnDefinition; $col3.Width = [System.Windows.GridLength]::Auto
        $headerGrid.ColumnDefinitions.Add($col0); $headerGrid.ColumnDefinitions.Add($col1); $headerGrid.ColumnDefinitions.Add($col2); $headerGrid.ColumnDefinitions.Add($col3)

        # Collapse/expand arrow
        $collapseArrow = New-Object System.Windows.Controls.TextBlock
        $collapseArrow.Text = [string][char]0x25BC
        $collapseArrow.FontSize = 9
        $collapseArrow.Foreground = (& $toBrush "#6f879e")
        $collapseArrow.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
        $collapseArrow.Margin = [System.Windows.Thickness]::new(0, 0, 8, 0)
        [System.Windows.Controls.Grid]::SetColumn($collapseArrow, 0)
        [void]$ui["Elements"]["CollapseArrows"].Add($collapseArrow)

        $categoryTitle = New-Object System.Windows.Controls.TextBlock
        $categoryTitle.Text = $category
        $categoryTitle.FontSize = 12
        $categoryTitle.FontWeight = [System.Windows.FontWeights]::SemiBold
        $categoryTitle.Foreground = (& $toBrush "#8cd2ff")
        $categoryTitle.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
        [System.Windows.Controls.Grid]::SetColumn($categoryTitle, 1)
        [void]$ui["Elements"]["CategoryTitles"].Add($categoryTitle)

        $catCount = $Script:SoftwareDatabase[$category].Count
        $countBadge = New-Object System.Windows.Controls.Border
        $countBadge.Background = (& $toBrush "#102133")
        $countBadge.CornerRadius = [System.Windows.CornerRadius]::new(8)
        $countBadge.Padding = [System.Windows.Thickness]::new(8, 3, 8, 3)
        $countBadge.Margin = [System.Windows.Thickness]::new(6, 0, 6, 0)
        $countBadge.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
        $countText = New-Object System.Windows.Controls.TextBlock
        $countText.Text = $catCount.ToString()
        $countText.FontSize = 9.5
        $countText.FontWeight = [System.Windows.FontWeights]::SemiBold
        $countText.Foreground = (& $toBrush "#8ca0b7")
        $countText.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Center
        $countBadge.Child = $countText
        [System.Windows.Controls.Grid]::SetColumn($countBadge, 2)
        [void]$ui["Elements"]["CountBadges"].Add($countBadge)
        [void]$ui["Elements"]["CountTexts"].Add($countText)

        $catSelectAll = New-Object System.Windows.Controls.CheckBox
        $catSelectAll.Content = "All"
        $catSelectAll.Foreground = (& $toBrush "#8ca0b7")
        $catSelectAll.FontSize = 10.5
        $catSelectAll.Cursor = [System.Windows.Input.Cursors]::Hand
        $catSelectAll.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
        [System.Windows.Automation.AutomationProperties]::SetName($catSelectAll, "Select all apps in $category")
        [System.Windows.Controls.Grid]::SetColumn($catSelectAll, 3)
        [void]$ui["Elements"]["CategoryAlls"].Add($catSelectAll)

        [void]$headerGrid.Children.Add($collapseArrow); [void]$headerGrid.Children.Add($categoryTitle); [void]$headerGrid.Children.Add($countBadge); [void]$headerGrid.Children.Add($catSelectAll)
        $headerBorder.Child = $headerGrid
        $headerBorder.Cursor = [System.Windows.Input.Cursors]::Hand
        $headerBorder.Focusable = $true
        [System.Windows.Automation.AutomationProperties]::SetName($headerBorder, "Collapse or expand $category")
        [void]$categoryStack.Children.Add($headerBorder)

        $appsStack = New-Object System.Windows.Controls.StackPanel
        $appsStack.Margin = [System.Windows.Thickness]::new(8, 6, 8, 8)
        $catData["AppsStack"] = $appsStack
        $categoryCheckboxList = [System.Collections.ArrayList]::new()

        foreach ($app in $Script:SoftwareDatabase[$category]) {
            $appNum++

            $appBorder = New-Object System.Windows.Controls.Border
            $appBorder.CornerRadius = [System.Windows.CornerRadius]::new(10)
            $appBorder.Padding = [System.Windows.Thickness]::new(8, 6, 8, 6)
            $appBorder.Margin = [System.Windows.Thickness]::new(0, 2, 0, 2)
            $appBorder.Cursor = [System.Windows.Input.Cursors]::Hand
            $appBorder.Focusable = $true
            [System.Windows.Automation.AutomationProperties]::SetName($appBorder, "Select $($app.Name) and inspect package details")
            [void]$ui["Elements"]["AppBorders"].Add($appBorder)

            $appStack = New-Object System.Windows.Controls.Grid
            $appStack.ColumnDefinitions.Add((New-Object System.Windows.Controls.ColumnDefinition -Property @{ Width = [System.Windows.GridLength]::Auto }))
            $appStack.ColumnDefinitions.Add((New-Object System.Windows.Controls.ColumnDefinition -Property @{ Width = [System.Windows.GridLength]::Auto }))
            $appStack.ColumnDefinitions.Add((New-Object System.Windows.Controls.ColumnDefinition -Property @{ Width = [System.Windows.GridLength]::Auto }))
            $appStack.ColumnDefinitions.Add((New-Object System.Windows.Controls.ColumnDefinition -Property @{ Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star) }))
            $appStack.ColumnDefinitions.Add((New-Object System.Windows.Controls.ColumnDefinition -Property @{ Width = [System.Windows.GridLength]::Auto }))

            $checkbox = New-Object System.Windows.Controls.CheckBox
            $checkbox.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
            $checkbox.Tag = $app
            [System.Windows.Automation.AutomationProperties]::SetName($checkbox, "Select $($app.Name)")
            [System.Windows.Automation.AutomationProperties]::SetHelpText($checkbox, [string]$app.WingetId)
            [System.Windows.Controls.Grid]::SetColumn($checkbox, 0)

            $iconImage = New-Object System.Windows.Controls.Image
            $iconImage.Width = 18; $iconImage.Height = 18
            $iconImage.Margin = [System.Windows.Thickness]::new(10, 0, 8, 0)
            $iconImage.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
            [System.Windows.Controls.Grid]::SetColumn($iconImage, 2)

            # Instant letter-icon placeholder; real icons load async after window opens
            $iconImage.Source = New-LetterIcon -Letter $app.Name[0] -ColorHex (Get-LetterColor $app.Name)
            if (-not [bool]$ui["PrivateIconMode"]) {
                [void]$ui["IconQueue"].Add(@{ Image = $iconImage; Url = $app.Icon; Name = $app.Name })
            }

            $appLabel = New-Object System.Windows.Controls.TextBlock
            $appLabel.Text = $app.Name
            $appLabel.FontSize = 11.5
            $appLabel.Foreground = (& $toBrush "#e5edf5")
            $appLabel.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
            $appLabel.TextTrimming = [System.Windows.TextTrimming]::CharacterEllipsis
            [System.Windows.Controls.Grid]::SetColumn($appLabel, 3)
            [void]$ui["Elements"]["AppLabels"].Add($appLabel)

            $installedBadge = New-Object System.Windows.Controls.Border
            $installedBadge.Background = (& $toBrush "#103526")
            $installedBadge.BorderBrush = (& $toBrush "#103526")
            $installedBadge.BorderThickness = [System.Windows.Thickness]::new(1)
            $installedBadge.CornerRadius = [System.Windows.CornerRadius]::new(8)
            $installedBadge.Padding = [System.Windows.Thickness]::new(7, 2, 7, 2)
            $installedBadge.Margin = [System.Windows.Thickness]::new(8, 0, 0, 0)
            $installedBadge.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
            $installedBadge.Visibility = [System.Windows.Visibility]::Collapsed
            $installedBadge.ToolTip = "Already installed"
            [System.Windows.Controls.Grid]::SetColumn($installedBadge, 4)

            $installedText = New-Object System.Windows.Controls.TextBlock
            $installedText.Text = "Installed"
            $installedText.FontSize = 9.5
            $installedText.FontWeight = [System.Windows.FontWeights]::SemiBold
            $installedText.Foreground = (& $toBrush "#78ddb1")
            $installedBadge.Child = $installedText
            [void]$ui["Elements"]["InstalledDots"].Add($installedBadge)
            [void]$ui["Elements"]["AppStatusBadges"].Add($installedBadge)
            [void]$ui["Elements"]["AppStatusTexts"].Add($installedText)

            $pinBadge = New-Object System.Windows.Controls.Border
            $initTheme = if ($ui["IsDark"]) { $ui["Themes"]["Dark"] } else { $ui["Themes"]["Light"] }
            $pinBadge.Background = (& $toBrush $initTheme["PinBadgeBg"])
            $pinBadge.BorderBrush = (& $toBrush $initTheme["PinBadgeBorder"])
            $pinBadge.BorderThickness = [System.Windows.Thickness]::new(1)
            $pinBadge.CornerRadius = [System.Windows.CornerRadius]::new(8)
            $pinBadge.Padding = [System.Windows.Thickness]::new(7, 2, 7, 2)
            $pinBadge.Margin = [System.Windows.Thickness]::new(6, 0, 0, 0)
            $pinBadge.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
            $pinBadge.Visibility = [System.Windows.Visibility]::Collapsed
            $pinBadge.ToolTip = "Pinned"

            $pinText = New-Object System.Windows.Controls.TextBlock
            $pinText.Text = "Pinned"
            $pinText.FontSize = 9.5
            $pinText.FontWeight = [System.Windows.FontWeights]::SemiBold
            $pinText.Foreground = (& $toBrush $initTheme["PinBadgeText"])
            $pinBadge.Child = $pinText
            $ui["PinBadgesById"][$app.WingetId] = $pinBadge

            $statusStack = New-Object System.Windows.Controls.StackPanel
            $statusStack.Orientation = [System.Windows.Controls.Orientation]::Horizontal
            $statusStack.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
            [System.Windows.Controls.Grid]::SetColumn($statusStack, 4)
            [void]$statusStack.Children.Add($installedBadge)
            [void]$statusStack.Children.Add($pinBadge)

            [void]$appStack.Children.Add($checkbox)
            [void]$appStack.Children.Add($iconImage)
            [void]$appStack.Children.Add($appLabel)
            [void]$appStack.Children.Add($statusStack)

            $appBorder.Child = $appStack

            # Enhanced tooltip with WingetId
            $tipStack = New-Object System.Windows.Controls.StackPanel
            $tipName = New-Object System.Windows.Controls.TextBlock
            $tipName.Text = $app.Name; $tipName.FontWeight = [System.Windows.FontWeights]::SemiBold; $tipName.FontSize = 12
            $tipId = New-Object System.Windows.Controls.TextBlock
            $tipId.Text = $app.WingetId; $tipId.Foreground = (& $toBrush $initTheme["AppSubtleText"]); $tipId.FontSize = 11
            [void]$tipStack.Children.Add($tipName); [void]$tipStack.Children.Add($tipId)
            $appBorder.ToolTip = $tipStack

            # Shift-click support: track app index for range selection
            $localAppNum = $appNum
            $localApp = $app
            $appBorder.Add_MouseLeftButtonDown({
                param($s,$e)
                try {
                    $cb = $s.Child.Children[0]
                    $shiftHeld = [System.Windows.Input.Keyboard]::IsKeyDown([System.Windows.Input.Key]::LeftShift) -or [System.Windows.Input.Keyboard]::IsKeyDown([System.Windows.Input.Key]::RightShift)
                    if ($shiftHeld -and $ui["LastClickedIndex"] -ge 0) {
                        $startIdx = [math]::Min($ui["LastClickedIndex"], $localAppNum)
                        $endIdx = [math]::Max($ui["LastClickedIndex"], $localAppNum)
                        $newState = -not $cb.IsChecked
                        $idx = 0
                        $ui["SelectionBatchDepth"]++
                        try {
                            foreach ($cat in $ui["Categories"]) {
                                foreach ($appEntry in $cat["Apps"]) {
                                    $idx++
                                    if ($idx -ge $startIdx -and $idx -le $endIdx) {
                                        $ui["AllCheckboxes"][$appEntry["WingetId"]].IsChecked = $newState
                                    }
                                }
                            }
                        } finally {
                            $ui["SelectionBatchDepth"]--
                            & $UpdateSelectedCount
                        }
                    } else {
                        $cb.IsChecked = -not $cb.IsChecked
                    }
                    $ui["LastClickedIndex"] = $localAppNum
                    & $ShowPackageDetails $localApp
                } catch {
                    $ProgressText.Text = "Click handler failed: $($_.Exception.Message)"
                }
                $e.Handled = $true
            }.GetNewClosure())
            $appBorder.Add_KeyDown({
                param($s,$e)
                if ($e.Key -ne [System.Windows.Input.Key]::Enter -and $e.Key -ne [System.Windows.Input.Key]::Space) { return }
                $cb = $s.Child.Children[0]
                $cb.IsChecked = -not $cb.IsChecked
                $ui["LastClickedIndex"] = $localAppNum
                & $ShowPackageDetails $localApp
                $e.Handled = $true
            }.GetNewClosure())
            $appBorder.Add_MouseEnter({ param($source) $hc=$ui["HoverBg"]; if($hc){ $source.Background=[System.Windows.Media.BrushConverter]::new().ConvertFromString($hc) } }.GetNewClosure())
            $appBorder.Add_MouseLeave({ param($source) $cb=$source.Child.Children[0]; if($cb.IsChecked){ $sc=$ui["SelectedBg"]; if($sc){$source.Background=[System.Windows.Media.BrushConverter]::new().ConvertFromString($sc)}}else{$source.Background=[System.Windows.Media.Brushes]::Transparent} }.GetNewClosure())
            $checkbox.Add_Checked({ param($source) $sc=$ui["SelectedBg"]; if($sc){$source.Parent.Parent.Background=[System.Windows.Media.BrushConverter]::new().ConvertFromString($sc)}; & $UpdateSelectedCount }.GetNewClosure())
            $checkbox.Add_Unchecked({ param($source) $source.Parent.Parent.Background=[System.Windows.Media.Brushes]::Transparent; & $UpdateSelectedCount }.GetNewClosure())

            [void]$appsStack.Children.Add($appBorder)
            $ui["AllCheckboxes"][$app.WingetId] = $checkbox
            [void]$categoryCheckboxList.Add($checkbox)

            # Track for filtering
            $appSourceName = Get-WingetterPackageCatalogSourceName -App $app -DefaultSource $ui["PackageSource"].Name
            $appPackageId = [string]$app.WingetId
            [string[]]$appSearchGroups = if ($ui["SearchGroupsById"].ContainsKey($appPackageId)) { $ui["SearchGroupsById"][$appPackageId].ToArray([string]) } else { @() }
            [void]$catData["Apps"].Add(@{
                Border = $appBorder; Name = $app.Name; WingetId = $app.WingetId; Source = $appSourceName; Category = $category; OriginalIndex = $appNum; SearchScore = 0
                SearchIndex = New-WingetterSearchIndex -Name ([string]$app.Name) -WingetId $appPackageId -Category ([string]$category) -Groups $appSearchGroups
                SearchStateText = ""
            })
        }

        $catCbList = $categoryCheckboxList.ToArray()
        $catSelectAll.Add_Click({
            param($source)
            $isChecked = $source.IsChecked
            if ($ui["SearchDebounceTimer"].IsEnabled) { & $ApplyFilter }
            $ui["SelectionBatchDepth"]++
            try {
                foreach ($cb in $catCbList) { if ($cb.Parent.Parent.Visibility -eq 'Visible') { $cb.IsChecked = $isChecked } }
            } finally {
                $ui["SelectionBatchDepth"]--
                & $UpdateSelectedCount
            }
        }.GetNewClosure())

        # Collapse/expand on header click
        $localAppsStack = $appsStack
        $localArrow = $collapseArrow
        $headerBorder.Add_MouseLeftButtonDown({
            param($source, $e)
            [void]$source
            if ($localAppsStack.Visibility -eq [System.Windows.Visibility]::Visible) {
                $localAppsStack.Visibility = [System.Windows.Visibility]::Collapsed
                $localArrow.Text = [string][char]0x25B6
            } else {
                $localAppsStack.Visibility = [System.Windows.Visibility]::Visible
                $localArrow.Text = [string][char]0x25BC
            }
            $e.Handled = $true
        }.GetNewClosure())
        $headerBorder.Add_KeyDown({
            param($source, $e)
            [void]$source
            if ($e.Key -ne [System.Windows.Input.Key]::Enter -and $e.Key -ne [System.Windows.Input.Key]::Space) { return }
            if ($localAppsStack.Visibility -eq [System.Windows.Visibility]::Visible) {
                $localAppsStack.Visibility = [System.Windows.Visibility]::Collapsed
                $localArrow.Text = [string][char]0x25B6
            } else {
                $localAppsStack.Visibility = [System.Windows.Visibility]::Visible
                $localArrow.Text = [string][char]0x25BC
            }
            $e.Handled = $true
        }.GetNewClosure())

        [void]$categoryStack.Children.Add($appsStack)
        [void]$ui["CategoryAppsStacks"].Add($appsStack)
        $categoryBorder.Child = $categoryStack
        [void]$CategoriesPanel.Children.Add($categoryBorder)
        [void]$ui["Categories"].Add($catData)
    }

    # ========================================================
    # POPULATE SIDEBAR
    # ========================================================
    $catIdx = 0
    foreach ($category in $Script:SoftwareDatabase.Keys) {
        $catCount = $Script:SoftwareDatabase[$category].Count
        $localIdx = $catIdx
        $localCard = $ui["Categories"][$catIdx]["Card"]

        $sideBtn = New-Object System.Windows.Controls.Border
        $sideBtn.Padding = [System.Windows.Thickness]::new(12, 8, 12, 8)
        $sideBtn.Margin = [System.Windows.Thickness]::new(6, 2, 6, 2)
        $sideBtn.CornerRadius = [System.Windows.CornerRadius]::new(10)
        $sideBtn.Cursor = [System.Windows.Input.Cursors]::Hand
        $sideBtn.Focusable = $true
        $sideBtn.Background = [System.Windows.Media.Brushes]::Transparent
        [System.Windows.Automation.AutomationProperties]::SetName($sideBtn, "Jump to $category")

        $sideBtnGrid = New-Object System.Windows.Controls.Grid
        $sCol1 = New-Object System.Windows.Controls.ColumnDefinition; $sCol1.Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
        $sCol2 = New-Object System.Windows.Controls.ColumnDefinition; $sCol2.Width = [System.Windows.GridLength]::Auto
        $sideBtnGrid.ColumnDefinitions.Add($sCol1); $sideBtnGrid.ColumnDefinitions.Add($sCol2)

        $sideBtnText = New-Object System.Windows.Controls.TextBlock
        $sideBtnText.Text = $category
        $sideBtnText.FontSize = 11
        $sideBtnText.Foreground = (& $toBrush "#acc0d4")
        $sideBtnText.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
        $sideBtnText.TextTrimming = [System.Windows.TextTrimming]::CharacterEllipsis
        [System.Windows.Controls.Grid]::SetColumn($sideBtnText, 0)

        $sideBtnCount = New-Object System.Windows.Controls.TextBlock
        $sideBtnCount.Text = $catCount.ToString()
        $sideBtnCount.FontSize = 9.5
        $sideBtnCount.Foreground = (& $toBrush "#6e859a")
        $sideBtnCount.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
        $sideBtnCount.Margin = [System.Windows.Thickness]::new(6, 0, 0, 0)
        [System.Windows.Controls.Grid]::SetColumn($sideBtnCount, 1)

        [void]$sideBtnGrid.Children.Add($sideBtnText); [void]$sideBtnGrid.Children.Add($sideBtnCount)
        $sideBtn.Child = $sideBtnGrid

        $sideBtn.Add_MouseEnter({
            param($s)
            if ($ui["ActiveSidebarRow"] -ne $s) {
                $t = if ($ui["IsDark"]) { $ui["Themes"]["Dark"] } else { $ui["Themes"]["Light"] }
                $s.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString($t["SidebarHover"])
            }
        }.GetNewClosure())
        $sideBtn.Add_MouseLeave({
            param($s)
            if ($ui["ActiveSidebarRow"] -ne $s) {
                $s.Background = [System.Windows.Media.Brushes]::Transparent
            }
        }.GetNewClosure())
        $sideBtn.Add_MouseLeftButtonDown({
            param($s,$e)
            # Expand the category if collapsed
            $stack = $ui["CategoryAppsStacks"][$localIdx]
            if ($stack.Visibility -eq [System.Windows.Visibility]::Collapsed) {
                $stack.Visibility = [System.Windows.Visibility]::Visible
                $ui["Elements"]["CollapseArrows"][$localIdx].Text = [string][char]0x25BC
            }
            if ($ui["ActiveSidebarRow"] -and $ui["ActiveSidebarRow"] -ne $s) {
                $ui["ActiveSidebarRow"].Background = [System.Windows.Media.Brushes]::Transparent
            }
            $t = if ($ui["IsDark"]) { $ui["Themes"]["Dark"] } else { $ui["Themes"]["Light"] }
            $s.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString($t["SidebarActive"])
            $ui["ActiveSidebarRow"] = $s
            $localCard.BringIntoView()
            $e.Handled = $true
        }.GetNewClosure())
        $sideBtn.Add_KeyDown({
            param($s,$e)
            if ($e.Key -ne [System.Windows.Input.Key]::Enter -and $e.Key -ne [System.Windows.Input.Key]::Space) { return }
            $stack = $ui["CategoryAppsStacks"][$localIdx]
            if ($stack.Visibility -eq [System.Windows.Visibility]::Collapsed) {
                $stack.Visibility = [System.Windows.Visibility]::Visible
                $ui["Elements"]["CollapseArrows"][$localIdx].Text = [string][char]0x25BC
            }
            if ($ui["ActiveSidebarRow"] -and $ui["ActiveSidebarRow"] -ne $s) {
                $ui["ActiveSidebarRow"].Background = [System.Windows.Media.Brushes]::Transparent
            }
            $t = if ($ui["IsDark"]) { $ui["Themes"]["Dark"] } else { $ui["Themes"]["Light"] }
            $s.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString($t["SidebarActive"])
            $ui["ActiveSidebarRow"] = $s
            $localCard.BringIntoView()
            $e.Handled = $true
        }.GetNewClosure())

        [void]$SidebarPanel.Children.Add($sideBtn)
        [void]$ui["SidebarButtons"].Add($sideBtnText)
        [void]$ui["Elements"]["SidebarButtons"].Add($sideBtnText)
        [void]$ui["Elements"]["SidebarCounts"].Add($sideBtnCount)
        [void]$ui["Elements"]["SidebarRows"].Add($sideBtn)
        $catIdx++
    }

    # Apps ready, icons loading in background

    # ========================================================
    # GROUPS COMBO POPULATION
    # ========================================================
    $RefreshGroupCombo = {
        $GroupCombo.Items.Clear()
        # Placeholder
        $placeholder = New-Object System.Windows.Controls.ComboBoxItem
        $placeholder.Content = "Saved and starter groups"
        $placeholder.IsEnabled = $false
        $GroupCombo.Items.Add($placeholder) | Out-Null

        # Built-in groups header
        $biHeader = New-Object System.Windows.Controls.ComboBoxItem
        $biHeader.Content = "--- Built-in Groups ---"
        $biHeader.IsEnabled = $false
        $biHeader.FontWeight = [System.Windows.FontWeights]::Bold
        $biHeader.FontSize = 10
        $GroupCombo.Items.Add($biHeader) | Out-Null

        foreach ($gName in $ui["BuiltInGroups"].Keys) {
            $count = $ui["BuiltInGroups"][$gName].Count
            $item = New-Object System.Windows.Controls.ComboBoxItem
            $item.Content = "$gName ($count)"
            $item.Tag = @{ Name = $gName; Type = "builtin" }
            $GroupCombo.Items.Add($item) | Out-Null
        }

        # User saved groups
        $saved = Get-SavedGroups
        $userProps = @($saved.PSObject.Properties)
        if ($userProps.Count -gt 0) {
            $usrHeader = New-Object System.Windows.Controls.ComboBoxItem
            $usrHeader.Content = "--- My Saved Groups ---"
            $usrHeader.IsEnabled = $false
            $usrHeader.FontWeight = [System.Windows.FontWeights]::Bold
            $usrHeader.FontSize = 10
            $GroupCombo.Items.Add($usrHeader) | Out-Null

            foreach ($prop in $userProps) {
                $count = (Get-WingetterGroupRecordPackageIds -GroupRecord $prop.Value).Count
                $item = New-Object System.Windows.Controls.ComboBoxItem
                $item.Content = "$($prop.Name) ($count)"
                $item.Tag = @{ Name = $prop.Name; Type = "user" }
                $GroupCombo.Items.Add($item) | Out-Null
            }
        }

        $GroupCombo.SelectedIndex = 0
        & $UpdateGroupActionState
    }
    & $RefreshGroupCombo

    # ========================================================
    # WINGET CHECK
    # ========================================================
    $GetWinGetReadiness = {
        param([object]$Status)
        try { return Get-WinGetClientReadiness -AvailabilityStatus $Status } catch { return $null }
    }
    $GetWinGetStatusMessage = {
        param([object]$Status)
        $readiness = & $GetWinGetReadiness $Status
        if ($readiness -and $readiness.Summary) { return [string]$readiness.Summary }
        if ($null -eq $Status) { return "WinGet status unavailable." }
        if ($Status.Installed) { return "WinGet $($Status.Version)" }
        if ($Status.Message) { return [string]$Status.Message }
        return "WinGet required"
    }
    $GetWinGetRequiredMessage = {
        param([object]$Status, [string]$Action)
        if ($null -eq $Status) { return "WinGet is required before Wingetter can $Action." }
        if ($Status.Message) { return "WinGet is required before Wingetter can $Action. $($Status.Message)" }
        return "WinGet is required before Wingetter can $Action."
    }
    $GetWinGetCanRepair = {
        param([object]$Status)
        if ($null -eq $Status) { return $true }
        if ($Status -is [System.Collections.IDictionary] -and $Status.Contains("CanRepair")) {
            return [bool]$Status["CanRepair"]
        }
        if ($Status.PSObject.Properties["CanRepair"]) {
            return [bool]$Status.CanRepair
        }
        return $true
    }
    $checkWinGet = {
        $status = Test-WingetterPackageSource -SourceAdapter $ui["PackageSource"]
        $ui["WinGetVersion"] = [string](Get-WingetterObjectPropertyValue -InputObject $status -PropertyName "Version")
        $readiness = & $GetWinGetReadiness $status
        if ($readiness) {
            $WinGetStatus.ToolTip = ($readiness.Detail -join "`n")
            $InstallWinGetBtn.ToolTip = "Repair command: $($readiness.RepairCommand)"
        }
        if ($status.Installed) {
            $WinGetStatus.Text = & $GetWinGetStatusMessage $status
            $dotTheme = if ($ui["IsDark"]) { $ui["Themes"]["Dark"] } else { $ui["Themes"]["Light"] }
            $statusColor = if ($readiness -and ($readiness.IsStale -or $readiness.Channel -eq "Unknown" -or $readiness.SecurityWarning)) { $dotTheme["LogSkip"] } else { $dotTheme["InstalledDot"] }
            $WinGetDot.Fill = [System.Windows.Media.BrushConverter]::new().ConvertFromString($statusColor)
            $InstallWinGetBtn.Visibility = [System.Windows.Visibility]::Collapsed
        } else {
            $WinGetStatus.Text = & $GetWinGetStatusMessage $status
            $dotTheme = if ($ui["IsDark"]) { $ui["Themes"]["Dark"] } else { $ui["Themes"]["Light"] }
            $WinGetDot.Fill = [System.Windows.Media.BrushConverter]::new().ConvertFromString($dotTheme["LogFail"])
            $canRepair = & $GetWinGetCanRepair $status
            $InstallWinGetBtn.Visibility = if ($canRepair) { [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }
        }
    }
    if ($SmokeTest) {
        $WinGetStatus.Text = "WinGet smoke"
        $smokeTheme = if ($ui["IsDark"]) { $ui["Themes"]["Dark"] } else { $ui["Themes"]["Light"] }
        $WinGetDot.Fill = [System.Windows.Media.BrushConverter]::new().ConvertFromString($smokeTheme["InstalledDot"])
        $InstallWinGetBtn.Visibility = [System.Windows.Visibility]::Collapsed
    } else {
        & $checkWinGet
    }

    # ========================================================
    # EVENT HANDLERS
    # ========================================================

    # Search
    $SearchBorder = $Window.FindName("SearchBorder")
    $SearchBox.Add_GotFocus({
        $t = if ($ui["IsDark"]) { $ui["Themes"]["Dark"] } else { $ui["Themes"]["Light"] }
        $SearchBorder.BorderBrush = [System.Windows.Media.BrushConverter]::new().ConvertFromString($t["SearchFocus"])
        $SearchBorder.BorderThickness = [System.Windows.Thickness]::new(1.5)
    }.GetNewClosure())
    $SearchBox.Add_LostFocus({
        $t = if ($ui["IsDark"]) { $ui["Themes"]["Dark"] } else { $ui["Themes"]["Light"] }
        $SearchBorder.BorderBrush = [System.Windows.Media.BrushConverter]::new().ConvertFromString($t["SearchBorder"])
        $SearchBorder.BorderThickness = [System.Windows.Thickness]::new(1)
    }.GetNewClosure())
    # Typing waits for a short pause so a burst of keystrokes filters once and the
    # box never falls behind the keyboard. Anything that sets the text without
    # keyboard focus (Clear buttons, mode switches, automation) filters right away.
    # Actions on the visible rows (Select Visible, Clear Visible, a category's
    # select-all) apply a pending filter first so they never act on stale rows.
    $searchDebounceTimer = New-Object System.Windows.Threading.DispatcherTimer
    $searchDebounceTimer.Interval = [TimeSpan]::FromMilliseconds(120)
    $ui["SearchDebounceTimer"] = $searchDebounceTimer
    $searchDebounceTimer.Add_Tick({
        $ui["SearchDebounceTimer"].Stop()
        & $ApplyFilter
    }.GetNewClosure())
    $SearchBox.Add_TextChanged({
        $SearchPlaceholder.Visibility = if ($SearchBox.Text.Length -gt 0) { "Collapsed" } else { "Visible" }
        if ($SearchBox.IsKeyboardFocusWithin) {
            $ui["SearchDebounceTimer"].Stop()
            $ui["SearchDebounceTimer"].Start()
        } else {
            & $ApplyFilter
        }
    }.GetNewClosure())
    $ClearSearchBtn.Add_Click({ $SearchBox.Clear(); $SearchBox.Focus() | Out-Null }.GetNewClosure())
    $EmptyStateClearBtn.Add_Click({ $SearchBox.Clear(); $SearchBox.Focus() | Out-Null }.GetNewClosure())
    $EmptyStateResetModeBtn.Add_Click({ & $ExitUpdateView }.GetNewClosure())
    $MainScroll.Add_SizeChanged({ & $UpdateCardLayout }.GetNewClosure())
    $Window.Add_SizeChanged({ & $UpdateCardLayout }.GetNewClosure())
    $Window.Add_ContentRendered({ & $UpdateCardLayout; $Window.UpdateLayout() }.GetNewClosure())
    $GroupCombo.Add_SelectionChanged({ & $UpdateGroupActionState }.GetNewClosure())

    # Dark mode
    $ModeBtn.Add_Click({ $ui["IsDark"] = -not $ui["IsDark"]; & $ApplyTheme; & $UpdateSelectedCount }.GetNewClosure())
    $ClearSelectionBtn.Add_Click({
        $ui["SelectionBatchDepth"]++
        try {
            foreach ($cb in @($ui["AllCheckboxes"].Values)) { $cb.IsChecked = $false }
        } finally {
            $ui["SelectionBatchDepth"]--
            & $UpdateSelectedCount
        }
    }.GetNewClosure())

    # Log panel toggle
    $LogToggleBtn.Add_Click({
        if ($LogPanelBorder.Visibility -eq [System.Windows.Visibility]::Visible) {
            $LogPanelBorder.Visibility = [System.Windows.Visibility]::Collapsed
            $LogToggleBtn.Content = "Show"
        } else {
            $LogPanelBorder.Visibility = [System.Windows.Visibility]::Visible
            $LogToggleBtn.Content = "Hide"
        }
    }.GetNewClosure())

    # Select/deselect only visible apps
    $SelectAllBtn.Add_Click({
        if ($ui["SearchDebounceTimer"].IsEnabled) { & $ApplyFilter }
        $ui["SelectionBatchDepth"]++
        try {
            foreach ($cat in $ui["Categories"]) {
                foreach ($appEntry in $cat["Apps"]) {
                    if ($appEntry["Border"].Visibility -eq 'Visible') {
                        $ui["AllCheckboxes"][$appEntry["WingetId"]].IsChecked = $true
                    }
                }
            }
        } finally {
            $ui["SelectionBatchDepth"]--
            & $UpdateSelectedCount
        }
    }.GetNewClosure())

    $DeselectAllBtn.Add_Click({
        if ($ui["SearchDebounceTimer"].IsEnabled) { & $ApplyFilter }
        $ui["SelectionBatchDepth"]++
        try {
            foreach ($cat in $ui["Categories"]) {
                foreach ($appEntry in $cat["Apps"]) {
                    if ($appEntry["Border"].Visibility -eq 'Visible') {
                        $ui["AllCheckboxes"][$appEntry["WingetId"]].IsChecked = $false
                    }
                }
            }
        } finally {
            $ui["SelectionBatchDepth"]--
            & $UpdateSelectedCount
        }
    }.GetNewClosure())

    $InstallWinGetBtn.Add_Click({
        try {
            $ProgressText.Text = "Repairing WinGet/App Installer..."
            $status = Test-WingetterPackageSource -SourceAdapter $ui["PackageSource"]
            if (-not (& $GetWinGetCanRepair $status)) {
                $ProgressText.Text = "WinGet repair blocked: $($status.Message)"
                & $checkWinGet
                return
            }
            $installed = Install-WingetterPackageSource -SourceAdapter $ui["PackageSource"]
            & $checkWinGet
            $logSuffix = if ($Script:LastBootstrapLogPath) { " Log: $Script:LastBootstrapLogPath" } else { "" }
            $afterStatus = Test-WingetterPackageSource -SourceAdapter $ui["PackageSource"]
            $ProgressText.Text = if ($installed) { "WinGet is ready.$logSuffix" } else { "WinGet repair needs manual follow-up: $(& $GetWinGetStatusMessage $afterStatus)$logSuffix" }
        } catch {
            $ProgressText.Text = "WinGet repair failed: $($_.Exception.Message)"
        }
    }.GetNewClosure())

    $PrivateIconModeCheck.Add_Click({
        try {
            $enabled = [bool]$PrivateIconModeCheck.IsChecked
            $ui["Settings"] = Set-WingetterPrivateIconMode -Enabled $enabled
            $ui["PrivateIconMode"] = [bool]$ui["Settings"].PrivateIconMode
            if ($enabled) {
                foreach ($entry in @($ui["IconQueue"])) {
                    try {
                        $entry.Image.Source = New-LetterIcon -Letter ([string]$entry.Name)[0] -ColorHex (Get-LetterColor ([string]$entry.Name))
                    } catch {}
                }
                $ProgressText.Text = "Private icon mode enabled. Remote favicon fetches are disabled."
            } else {
                $ProgressText.Text = "Private icon mode disabled. Remote icons will refresh on next launch."
            }
        } catch {
            $ProgressText.Text = "Settings save failed: $($_.Exception.Message)"
        }
    }.GetNewClosure())

    $RemoveShortcutsCheck.Add_Click({
        try {
            $ui["Settings"] = Set-WingetterRunOption -Name "RemoveNewDesktopShortcuts" -Enabled ([bool]$RemoveShortcutsCheck.IsChecked)
            $settingsShortcutCheck = $ui["PageControls"]["SettingsShortcutCheck"]
            if ($settingsShortcutCheck) { $settingsShortcutCheck.IsChecked = [bool]$RemoveShortcutsCheck.IsChecked }
        } catch {
            $ProgressText.Text = "Could not save the desktop shortcut option: $($_.Exception.Message)"
        }
    }.GetNewClosure())

    $CorporateModeCheck.Add_Click({
        try {
            $ui["SourcePolicy"] = Set-WingetterSourcePolicyCorporateMode -Policy $ui["SourcePolicy"] -Enabled ([bool]$CorporateModeCheck.IsChecked)
            $ui["SourcePolicy"] = Save-WingetterSourcePolicy -Policy $ui["SourcePolicy"]
            $allowedSources = @((Get-WingetterSourcePolicyDefinitions -Policy $ui["SourcePolicy"]) | ForEach-Object { $_.Name }) -join ", "
            $ProgressText.Text = if ($ui["SourcePolicy"].CorporateMode) { "Corporate source policy enabled: $allowedSources." } else { "Corporate source policy disabled." }
        } catch {
            $ProgressText.Text = "Source policy save failed: $($_.Exception.Message)"
        }
    }.GetNewClosure())

    # ========================================================
    # GROUP HANDLERS
    # ========================================================

    # Helper to get selected package IDs
    $GetSelectedIds = {
        $sel = [System.Collections.ArrayList]::new()
        foreach ($cb in $ui["AllCheckboxes"].Values) {
            if ($cb.IsChecked -eq $true) { [void]$sel.Add($cb.Tag.WingetId) }
        }
        return $sel.ToArray()
    }

    $GetPackageInstallOptions = {
        param([string]$PackageId)
        if ($ui["SelectedInstallOptionsById"].ContainsKey($PackageId)) {
            return $ui["SelectedInstallOptionsById"][$PackageId]
        }
        return $null
    }

    $GetSelectedPackageEntries = {
        $entries = [System.Collections.ArrayList]::new()
        foreach ($cb in $ui["AllCheckboxes"].Values) {
            if ($cb.IsChecked -eq $true) {
                $packageId = [string]$cb.Tag.WingetId
                $sourceName = Get-WingetterPackageCatalogSourceName -App $cb.Tag -DefaultSource $ui["PackageSource"].Name
                $installOptions = & $GetPackageInstallOptions $packageId
                [void]$entries.Add((New-WingetterGroupPackageEntry -PackageId $packageId -SourceName $sourceName -Name ([string]$cb.Tag.Name) -InstallOptions $installOptions -AllowCustomInstallOptions))
            }
        }
        return [object[]]$entries.ToArray()
    }

    # Helper to apply a list of package IDs or package entries as checked.
    $ApplyPackageList = {
        param([object[]]$Packages)
        $loaded = 0
        $ui["SelectionBatchDepth"]++
        try {
            foreach ($cb in $ui["AllCheckboxes"].Values) { $cb.IsChecked = $false }
            $ui["SelectedInstallOptionsById"] = @{}
            $entries = ConvertTo-WingetterGroupPackageEntries -PackageEntries @($Packages) -AllowCustomInstallOptions
            foreach ($entry in @($entries)) {
                $id = [string]$entry.PackageIdentifier
                if ($ui["AllCheckboxes"].ContainsKey($id)) {
                    $ui["AllCheckboxes"][$id].IsChecked = $true
                    if ($entry.PSObject.Properties["InstallOptions"] -and !(Test-WingetterInstallOptionsEmpty -InstallOptions $entry.InstallOptions)) {
                        $ui["SelectedInstallOptionsById"][$id] = $entry.InstallOptions
                    }
                    $loaded++
                }
            }
        } finally {
            $ui["SelectionBatchDepth"]--
            $null = & $UpdateSelectedCount
        }
        return $loaded
    }

    # The package entries of the group chosen in the combo box, or $null.
    $GetChosenGroupEntries = {
        $selected = $GroupCombo.SelectedItem
        if ($null -eq $selected -or $null -eq $selected.Tag) { return $null }
        $gName = $selected.Tag["Name"]
        $entries = if ($selected.Tag["Type"] -eq "builtin") {
            ConvertTo-WingetterGroupPackageEntries -PackageIds ([string[]]$ui["BuiltInGroups"][$gName])
        } else {
            $saved = Get-SavedGroups
            Get-WingetterGroupRecordPackageEntries -GroupRecord $saved.$gName
        }
        [PSCustomObject]@{ Name = [string]$gName; Entries = @($entries) }
    }

    # Compares a package list with the installed scan already in memory. It runs
    # no winget command and changes nothing; "Select missing" only ticks rows.
    $ShowGroupComparison = {
        param([string]$GroupName, [object[]]$Entries)

        $catalogNames = @{}
        foreach ($category in @($Script:SoftwareDatabase.Keys)) {
            foreach ($app in @($Script:SoftwareDatabase[$category])) { $catalogNames[[string]$app.WingetId] = [string]$app.Name }
        }
        $desired = foreach ($entry in @($Entries)) {
            $id = [string]$entry.PackageIdentifier
            $entryName = [string](Get-WingetterObjectPropertyValue -InputObject $entry -PropertyName "Name")
            [PSCustomObject]@{
                WingetId   = $id
                Name       = if ($entryName) { $entryName } elseif ($catalogNames.ContainsKey($id)) { $catalogNames[$id] } else { $id }
                SourceName = [string](Get-WingetterObjectPropertyValue -InputObject $entry -PropertyName "SourceName")
            }
        }
        $pinStatuses = @{}
        foreach ($pinId in @($ui["PinnedIds"].Keys)) {
            $pinStatuses[[string]$pinId] = [PSCustomObject]@{ IsPinned = $true; PinType = [string]$ui["PinnedIds"][$pinId] }
        }
        $report = New-WingetterComplianceReport -ProfileName $GroupName -DesiredPackages @($desired) -InstalledRecords $ui["InstalledIds"] -PinStatusesById $pinStatuses -SourcePolicy $ui["SourcePolicy"]
        $scanNote = switch ([string]$ui["InstalledScanState"]) {
            "Done" { "" }
            "Failed" { "The installed-app scan failed, so apps that are installed may show as missing." }
            default { "The installed-app scan hasn't finished yet, so apps that are installed may show as missing." }
        }
        $parts = New-WingetterComplianceWindow -Report $report -Owner $Window -IsDark $ui["IsDark"] -ScanNote $scanNote
        [void]$parts.Window.ShowDialog()
        if ([string]$parts.Window.Tag -eq "SelectMissing") {
            $missingIds = @{}
            foreach ($row in @($report.Packages | Where-Object { [string]$_.State -eq "Missing" })) { $missingIds[[string]$row.PackageId] = $true }
            $missingEntries = @($Entries | Where-Object { $missingIds.ContainsKey([string]$_.PackageIdentifier) })
            $loaded = & $ApplyPackageList $missingEntries
            $ProgressText.Text = "Selected the $loaded missing apps from '$GroupName'. Review and install when you're ready."
        } else {
            $ProgressText.Text = "Compared '$GroupName' with this PC: $(Get-WingetterComplianceSummaryText -Report $report)"
        }
    }

    $CompareGroupBtn.Add_Click({
        try {
            $chosen = & $GetChosenGroupEntries
            if ($null -eq $chosen) {
                $ProgressText.Text = "Choose a starter group or saved group first."
                return
            }
            & $ShowGroupComparison $chosen.Name $chosen.Entries
        } catch {
            $ProgressText.Text = "Compare failed: $($_.Exception.Message)"
        }
    }.GetNewClosure())

    $LoadGroupBtn.Add_Click({
        try {
            $chosen = & $GetChosenGroupEntries
            if ($null -eq $chosen) {
                $ProgressText.Text = "Choose a starter group or saved group first."
                return
            }
            $gName = $chosen.Name
            $entries = $chosen.Entries

            $loaded = & $ApplyPackageList $entries
            $ProgressText.Text = "Applied '$gName' and selected $loaded of $(@($entries).Count) apps."
        } catch {
            $ProgressText.Text = "Group load failed: $($_.Exception.Message)"
        }
    }.GetNewClosure())

    $SaveGroupBtn.Add_Click({
        try {
        $sel = & $GetSelectedIds
        if ($sel.Count -eq 0) {
            [System.Windows.MessageBox]::Show("Select at least one app before saving a group.", "No Apps Selected", "OK", "Information")
            return
        }

        # Input dialog for group name
        $d = if ($ui["IsDark"]) { @{ WinBg="#080b14"; TitleFg="#f1f4fb"; SubFg="#aebbd0"; LabelFg="#dce4f4"; BoxBg="#111a2d"; BoxFg="#f3f6fc"; BoxBd="#52688b"; NoteFg="#aebbd0"; BtnBg="#4c63d2"; CancelBg="#151f35"; CancelFg="#e4eaf6"; CancelBd="#52688b"; ErrorFg="#ff6b6b" } } else { @{ WinBg="#f1f4fa"; TitleFg="#17243a"; SubFg="#50637a"; LabelFg="#25364e"; BoxBg="#ffffff"; BoxFg="#12243b"; BoxBd="#899ab1"; NoteFg="#50637a"; BtnBg="#3f57c5"; CancelBg="#f5f7fc"; CancelFg="#22364d"; CancelBd="#8fa0b8"; ErrorFg="#b4232e" } }
        $inputXaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Save Package Group" SizeToContent="WidthAndHeight" WindowStartupLocation="CenterOwner"
        ResizeMode="NoResize" Background="$($d.WinBg)" MinWidth="420">
    <StackPanel Margin="26,22,26,22">
        <TextBlock Text="Save the current selection as a reusable group" Foreground="$($d.TitleFg)" FontSize="15" FontWeight="SemiBold" Margin="0,0,0,6"/>
        <TextBlock Text="Wingetter will keep the exact package IDs so you can reload this setup later." Foreground="$($d.SubFg)" FontSize="12" Margin="0,0,0,14" TextWrapping="Wrap" MaxWidth="340"/>
        <TextBlock Text="Group name" Foreground="$($d.LabelFg)" FontSize="12" Margin="0,0,0,6"/>
        <TextBox x:Name="GroupNameBox" FontSize="13" Padding="10,8" Background="$($d.BoxBg)" Foreground="$($d.BoxFg)" BorderBrush="$($d.BoxBd)" BorderThickness="1" AutomationProperties.Name="Group name"/>
        <TextBlock x:Name="ValidationText" Text="Enter a name for this group." Foreground="$($d.ErrorFg)" FontSize="11" Margin="0,6,0,0" Visibility="Collapsed"/>
        <TextBlock Text="$($sel.Count) selected apps will be included." Foreground="$($d.NoteFg)" FontSize="11.5" Margin="0,10,0,0"/>
        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,18,0,0">
            <Button x:Name="OkBtn" Content="Save Group" Padding="20,7" Margin="0,0,8,0" FontSize="12" IsDefault="True" Background="$($d.BtnBg)" Foreground="White" BorderThickness="0" Cursor="Hand"/>
            <Button x:Name="CancelDlgBtn" Content="Cancel" Padding="18,7" FontSize="12" IsCancel="True" Background="$($d.CancelBg)" Foreground="$($d.CancelFg)" BorderBrush="$($d.CancelBd)" BorderThickness="1" Cursor="Hand"/>
        </StackPanel>
    </StackPanel>
</Window>
"@
        $inputStringReader = [System.IO.StringReader]::new($inputXaml)
        $inputReader = [System.Xml.XmlReader]::Create($inputStringReader)
        try {
            $inputWin = [Windows.Markup.XamlReader]::Load($inputReader)
        } finally {
            $inputReader.Dispose()
            $inputStringReader.Dispose()
        }
        $inputWin.Owner = $ui["Window"]
        $nameBox = $inputWin.FindName("GroupNameBox")
        $okBtn = $inputWin.FindName("OkBtn")
        $cancelDlgBtn = $inputWin.FindName("CancelDlgBtn")
        $validationText = $inputWin.FindName("ValidationText")

        $okBtn.Add_Click({
            if ([string]::IsNullOrWhiteSpace($nameBox.Text)) {
                $validationText.Visibility = [System.Windows.Visibility]::Visible
                $nameBox.Focus() | Out-Null
                return
            }
            $inputWin.DialogResult = $true
            $inputWin.Close()
        }.GetNewClosure())
        $nameBox.Add_TextChanged({ $validationText.Visibility = [System.Windows.Visibility]::Collapsed }.GetNewClosure())
        $cancelDlgBtn.Add_Click({ $inputWin.DialogResult = $false; $inputWin.Close() }.GetNewClosure())

        $nameBox.Focus() | Out-Null
        if ($inputWin.ShowDialog() -eq $true) {
            $gName = $nameBox.Text.Trim()
            if ($gName -ne "") {
                Save-GroupToFile -Name $gName -PackageIds $sel -PackageEntries (& $GetSelectedPackageEntries)
                & $RefreshGroupCombo
                $ProgressText.Text = "Saved '$gName' with $($sel.Count) selected apps."
            }
        }
        } catch {
            $ProgressText.Text = "Group save failed: $($_.Exception.Message)"
        }
    }.GetNewClosure())

    $DeleteGroupBtn.Add_Click({
        try {
            $selected = $GroupCombo.SelectedItem
            if ($null -eq $selected -or $null -eq $selected.Tag) {
                $ProgressText.Text = "Choose a saved group to delete."
                return
            }
            if ($selected.Tag["Type"] -eq "builtin") {
                $ProgressText.Text = "Built-in groups can't be deleted."
                return
            }
            $gName = $selected.Tag["Name"]
            $confirm = [System.Windows.MessageBox]::Show("Delete the saved group '$gName'? This can't be undone.", "Delete Saved Group", "YesNo", "Warning")
            if ($confirm -ne "Yes") {
                $ProgressText.Text = "Delete cancelled."
                return
            }
            Remove-GroupFromFile -Name $gName
            & $RefreshGroupCombo
            $ProgressText.Text = "Deleted '$gName'."
        } catch {
            $ProgressText.Text = "Group delete failed: $($_.Exception.Message)"
        }
    }.GetNewClosure())

    # ========================================================
    # EXPORT (WinGet JSON, Wingetter JSON, or PS1 script)
    # ========================================================
    $ExportReportBtn.Add_Click({
        if ($null -eq $ui["LastRunReport"]) {
            $ProgressText.Text = "Run an install or update before exporting a report."
            return
        }

        $dlg = New-Object Microsoft.Win32.SaveFileDialog
        $dlg.Filter = "Markdown Report (*.md)|*.md|JSON Report (*.json)|*.json"
        $dlg.FileName = "Wingetter-Migration-Report.md"
        if ($dlg.ShowDialog() -eq $true) {
            try {
                Export-WingetterMigrationReport -Report $ui["LastRunReport"] -FilePath $dlg.FileName
                $ProgressText.Text = "Exported migration report to $($dlg.FileName)."
            } catch {
                $ProgressText.Text = "Report export failed: $($_.Exception.Message)"
            }
        }
    }.GetNewClosure())

    # Export formats are declared once, here, in a single array. The SaveFileDialog
    # filter string and the post-selection dispatch are both derived from the
    # same data, so adding/reordering a format is a single-line edit instead of
    # three coordinated changes (filter string, switch case number, default
    # file name). $exportFormats is read inside the Add_Click closure so any
    # future runtime tweak (e.g., gating a format behind a feature flag) can
    # rebuild the array without touching dialog wiring.
    $exportFormats = @(
        [ordered]@{
            Label           = "WinGet Import JSON"
            Extension       = ".json"
            DefaultFileName = "WinGetPackages.json"
            Handler         = {
                param($BaseName, $Path, $SelectedIds)
                $exportResult = Export-WingetterPackageSourceProfile -SourceAdapter $ui["PackageSource"] -GroupName $BaseName -PackageIds $SelectedIds -FilePath $Path -PackageEntries (& $GetSelectedPackageEntries)
                Get-WingetterWinGetImportExportMessage -ExportResult $exportResult -SelectedCount $SelectedIds.Count
            }
        },
        [ordered]@{
            Label           = "Wingetter Group JSON"
            Extension       = ".wingetter.json"
            DefaultFileName = "WingetterGroup.wingetter.json"
            Handler         = {
                param($BaseName, $Path, $SelectedIds)
                Export-GroupAsJSON -GroupName $BaseName -PackageIds $SelectedIds -FilePath $Path -PackageEntries (& $GetSelectedPackageEntries)
                "Exported $($SelectedIds.Count) apps as a Wingetter group JSON profile."
            }
        },
        [ordered]@{
            Label           = "PowerShell Script"
            Extension       = ".ps1"
            DefaultFileName = "Install-WingetterGroup.ps1"
            Handler         = {
                param($BaseName, $Path, $SelectedIds)
                Export-GroupAsPS1 -GroupName $BaseName -PackageIds $SelectedIds -FilePath $Path -Silent $SilentCheck.IsChecked -AcceptAgreements $AcceptCheck.IsChecked -PackageEntries (& $GetSelectedPackageEntries)
                "Exported $($SelectedIds.Count) apps as a PowerShell installer."
            }
        },
        [ordered]@{
            Label           = "WinGet Configuration"
            Extension       = ".winget"
            DefaultFileName = "Wingetter.winget"
            Handler         = {
                param($BaseName, $Path, $SelectedIds)
                # WinGet Configuration emits per-package metadata (Name +
                # SourceName) that comes from the checkbox tags, so the
                # caller-flattened $SelectedIds and $BaseName are inert for
                # this handler; reference them so the analyzer sees the
                # intent.
                [void]$BaseName
                [void]$SelectedIds
                $entries = @()
                foreach ($cb in $ui["AllCheckboxes"].Values) {
                    if ($cb.IsChecked) {
                        $entries += New-WingetterConfigurationPackageEntry `
                            -Name $cb.Tag.Name `
                            -PackageId $cb.Tag.WingetId `
                            -SourceName (Get-WingetterPackageCatalogSourceName -App $cb.Tag -DefaultSource $ui["PackageSource"].Name) `
                            -InstallOptions (& $GetPackageInstallOptions ([string]$cb.Tag.WingetId))
                    }
                }
                Export-WingetterConfigurationFile -PackageEntries $entries -FilePath $Path | Out-Null
                "Exported $($entries.Count) apps as a WinGet Configuration file."
            }
        }
    )

    $ExportBtn.Add_Click({
        $sel = & $GetSelectedIds
        if ($sel.Count -eq 0) { $ProgressText.Text = "Select at least one app before exporting."; return }
        if (@($exportFormats).Count -eq 0) {
            $ProgressText.Text = "No export formats are registered."
            return
        }

        $dlg = New-Object Microsoft.Win32.SaveFileDialog
        $dlg.Filter = (($exportFormats | ForEach-Object { "$($_.Label) (*$($_.Extension))|*$($_.Extension)" }) -join "|")
        $dlg.FileName = $exportFormats[0].DefaultFileName

        if ($dlg.ShowDialog() -eq $true) {
            $baseName = [System.IO.Path]::GetFileNameWithoutExtension($dlg.FileName)
            $formatIndex = $dlg.FilterIndex - 1
            if ($formatIndex -lt 0 -or $formatIndex -ge @($exportFormats).Count) {
                $ProgressText.Text = "Unknown export format selected (index $($dlg.FilterIndex))."
                return
            }
            $format = $exportFormats[$formatIndex]
            try {
                $message = & $format.Handler $baseName $dlg.FileName $sel
                if (-not [string]::IsNullOrWhiteSpace([string]$message)) {
                    $ProgressText.Text = [string]$message
                }
            } catch {
                $ProgressText.Text = "Export failed: $($_.Exception.Message)"
            }
        }
    }.GetNewClosure())

    $ExportSourcesBtn.Add_Click({
        $dlg = New-Object Microsoft.Win32.SaveFileDialog
        $dlg.Filter = "Wingetter Source Policy (*.json)|*.json"
        $dlg.FileName = "Wingetter-Source-Policy.json"
        if ($dlg.ShowDialog() -eq $true) {
            try {
                Export-WingetterSourcePolicy -Policy $ui["SourcePolicy"] -FilePath $dlg.FileName | Out-Null
                $ProgressText.Text = "Exported redacted source policy to $($dlg.FileName)."
            } catch {
                $ProgressText.Text = "Source policy export failed: $($_.Exception.Message)"
            }
        }
    }.GetNewClosure())

    $EditSourcePolicyBtn.Add_Click({
        try {
            $currentPolicy = Get-WingetterSourcePolicy
            $newPolicy = Show-WingetterSourcePolicyDialog -Policy $currentPolicy -Owner $Window -IsDark $ui["IsDark"]
            if ($null -ne $newPolicy) {
                Save-WingetterSourcePolicy -Policy $newPolicy | Out-Null
                $ui["SourcePolicy"] = Get-WingetterSourcePolicy
                $CorporateModeCheck.IsChecked = [bool]$ui["SourcePolicy"].CorporateMode
                $ProgressText.Text = "Source policy saved. $(@($newPolicy.AllowedSources).Count) allowed source(s), $(@($newPolicy.PrivateSources).Count) private source(s)."
            }
        } catch {
            $ProgressText.Text = "Source policy error: $($_.Exception.Message)"
        }
    }.GetNewClosure())

    $UpdatePolicyBtn.Add_Click({
        try {
            $currentPolicy = Get-WingetterUpdatePolicy
            $newPolicy = Show-WingetterUpdatePolicyDialog -Policy $currentPolicy -Owner $Window -IsDark $ui["IsDark"]
            if ($null -ne $newPolicy) {
                Save-WingetterUpdatePolicy -Policy $newPolicy | Out-Null
                $ProgressText.Text = "Update policy saved. $($newPolicy.MaintenanceWindows.Count) maintenance window(s), max deferrals $($newPolicy.MaxDeferrals)."
            }
        } catch {
            $ProgressText.Text = "Update policy error: $($_.Exception.Message)"
        }
    }.GetNewClosure())

    $DiagnosticsBtn.Add_Click({
        $dlg = New-Object Microsoft.Win32.SaveFileDialog
        $dlg.Filter = "Diagnostics ZIP (*.zip)|*.zip"
        $dlg.FileName = "Wingetter-Diagnostics.zip"
        if ($dlg.ShowDialog() -ne $true) { return }

        $DiagnosticsBtn.IsEnabled = $false
        $ProgressText.Text = "Exporting redacted diagnostics bundle..."
        $ProgressBar.Value = 20
        $ProgressPercent.Text = ""
        $worker = Start-WingetterDiagnosticsWorker -OutputPath $dlg.FileName -SourcePolicy $ui["SourcePolicy"] -LastRunReport $ui["LastRunReport"]
        $timer = New-Object System.Windows.Threading.DispatcherTimer
        $timer.Interval = [TimeSpan]::FromMilliseconds(160)
        $timer.Add_Tick({
            if (-not $worker.Handle.IsCompleted) { return }
            $timer.Stop()
            try { [void]$worker.PowerShell.EndInvoke($worker.Handle) } catch {}
            try { $worker.PowerShell.Dispose(); $worker.Runspace.Close(); $worker.Runspace.Dispose() } catch {}
            $DiagnosticsBtn.IsEnabled = $true
            $ProgressBar.Value = 0

            $message = $null
            $item = $null
            while ($worker.Queue.TryDequeue([ref]$item)) { $message = $item }
            if ($message -and $message.Type -eq "Done") {
                $warningSuffix = if (@($message.Warnings).Count -gt 0) { " ($(@($message.Warnings).Count) warning(s))" } else { "" }
                $ProgressText.Text = "Exported diagnostics bundle with $($message.FileCount) files to $($message.ZipPath).$warningSuffix"
            } elseif ($message -and $message.Type -eq "Error") {
                $ProgressText.Text = "Diagnostics export failed: $($message.Message)"
            } else {
                $ProgressText.Text = "Diagnostics export finished without a result message."
            }
        }.GetNewClosure())
        $timer.Start()
    }.GetNewClosure())

    # ========================================================
    # PROFILE GALLERY / IMPORT
    # ========================================================
    $GalleryBtn.Add_Click({
        try {
            $profiles = @(Get-WingetterProfileGalleryIndex)
            if ($profiles.Count -eq 0) {
                $ProgressText.Text = "No profile gallery index was found in this checkout."
                return
            }

            $g = if ($ui["IsDark"]) { @{ WinBg="#080b14"; TitleFg="#f1f4fb"; SubFg="#aebbd0"; ListBg="#0e1526"; ListFg="#e4eaf6"; ListBd="#52688b"; PanelBg="#111a2d"; PanelBd="#52688b"; BoxBg="#0a1020"; BoxFg="#edf1f9"; BoxBd="#435572"; BtnBg="#4c63d2"; CancelBg="#151f35"; CancelFg="#e4eaf6"; CancelBd="#52688b"; HoverBg="#192744"; SelectedBg="#20345f" } } else { @{ WinBg="#f1f4fa"; TitleFg="#17243a"; SubFg="#50637a"; ListBg="#ffffff"; ListFg="#17243a"; ListBd="#899ab1"; PanelBg="#ffffff"; PanelBd="#a8b6ca"; BoxBg="#f8faff"; BoxFg="#17243a"; BoxBd="#a8b6ca"; BtnBg="#3f57c5"; CancelBg="#f5f7fc"; CancelFg="#22364d"; CancelBd="#8fa0b8"; HoverBg="#edf2fb"; SelectedBg="#dce5fb" } }
            $galleryXaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Wingetter Profile Gallery" Height="640" Width="900" MinHeight="520" MinWidth="780"
        WindowStartupLocation="CenterOwner" ResizeMode="CanResize" Background="$($g.WinBg)"
        FontFamily="Segoe UI" SnapsToDevicePixels="True" UseLayoutRounding="True">
    <Window.Resources>
        <Style x:Key="DialogButton" TargetType="Button">
            <Setter Property="Padding" Value="18,8"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="ButtonBorder" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="8" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="ButtonBorder" Property="Opacity" Value="0.88"/></Trigger>
                            <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="ButtonBorder" Property="BorderThickness" Value="2"/></Trigger>
                            <Trigger Property="IsEnabled" Value="False"><Setter TargetName="ButtonBorder" Property="Opacity" Value="0.45"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <Style TargetType="ListBoxItem">
            <Setter Property="Padding" Value="10,8"/>
            <Setter Property="Margin" Value="0,0,0,4"/>
            <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ListBoxItem">
                        <Border x:Name="ItemBorder" Background="Transparent" CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="ItemBorder" Property="Background" Value="$($g.HoverBg)"/></Trigger>
                            <Trigger Property="IsSelected" Value="True"><Setter TargetName="ItemBorder" Property="Background" Value="$($g.SelectedBg)"/></Trigger>
                            <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="ItemBorder" Property="BorderBrush" Value="$($g.BtnBg)"/><Setter TargetName="ItemBorder" Property="BorderThickness" Value="1"/></Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>
    <Grid Margin="22">
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Grid.Row="0" Margin="0,0,0,16">
            <TextBlock Text="Profile Gallery" Foreground="$($g.TitleFg)" FontSize="20" FontWeight="SemiBold"/>
            <TextBlock Text="Profiles are read-only, hash-verified, and imported only after package review." Foreground="$($g.SubFg)" FontSize="12.5" Margin="0,4,0,0"/>
        </StackPanel>
        <Grid Grid.Row="1">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="270"/>
                <ColumnDefinition Width="16"/>
                <ColumnDefinition Width="*"/>
            </Grid.ColumnDefinitions>
            <ListBox x:Name="ProfilesList" Grid.Column="0" Background="$($g.ListBg)" Foreground="$($g.ListFg)" BorderBrush="$($g.ListBd)" BorderThickness="1" Padding="4" AutomationProperties.Name="Available profile gallery profiles"/>
            <Border Grid.Column="2" Background="$($g.PanelBg)" BorderBrush="$($g.PanelBd)" BorderThickness="1" CornerRadius="8" Padding="14">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>
                    <TextBlock x:Name="ProfileTitle" Text="Choose a profile" Foreground="$($g.TitleFg)" FontSize="15" FontWeight="SemiBold" Margin="0,0,0,10"/>
                    <TextBox x:Name="PreviewBox" Grid.Row="1" IsReadOnly="True" AcceptsReturn="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" Background="$($g.BoxBg)" Foreground="$($g.BoxFg)" BorderBrush="$($g.BoxBd)" FontFamily="Consolas" FontSize="12.5" Padding="10" AutomationProperties.Name="Profile package review"/>
                </Grid>
            </Border>
        </Grid>
        <Grid Grid.Row="2" Margin="0,16,0,0">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="Auto"/>
            </Grid.ColumnDefinitions>
            <TextBlock x:Name="GalleryStatus" Grid.Column="0" Text="Select a profile to verify its hash and review package IDs." Foreground="$($g.SubFg)" FontSize="12" VerticalAlignment="Center" TextWrapping="Wrap"/>
            <StackPanel Grid.Column="1" Orientation="Horizontal">
                <Button x:Name="ImportProfileBtn" Style="{StaticResource DialogButton}" Content="Import reviewed profile" IsEnabled="False" Margin="0,0,8,0" Background="$($g.BtnBg)" Foreground="White" BorderThickness="0"/>
                <Button x:Name="CancelGalleryBtn" Style="{StaticResource DialogButton}" Content="Cancel" Background="$($g.CancelBg)" Foreground="$($g.CancelFg)" BorderBrush="$($g.CancelBd)" BorderThickness="1" IsCancel="True"/>
            </StackPanel>
        </Grid>
    </Grid>
</Window>
"@
            $galleryStringReader = [System.IO.StringReader]::new($galleryXaml)
            $galleryReader = [System.Xml.XmlReader]::Create($galleryStringReader)
            try {
                $galleryWin = [Windows.Markup.XamlReader]::Load($galleryReader)
            } finally {
                $galleryReader.Dispose()
                $galleryStringReader.Dispose()
            }
            $galleryWin.Owner = $ui["Window"]
            $profilesList = $galleryWin.FindName("ProfilesList")
            $profileTitle = $galleryWin.FindName("ProfileTitle")
            $previewBox = $galleryWin.FindName("PreviewBox")
            $galleryStatus = $galleryWin.FindName("GalleryStatus")
            $importProfileBtn = $galleryWin.FindName("ImportProfileBtn")
            $cancelGalleryBtn = $galleryWin.FindName("CancelGalleryBtn")
            $gallerySelection = @{ Item = $null }

            foreach ($entry in $profiles) {
                $item = New-Object System.Windows.Controls.ListBoxItem
                $item.Content = "$($entry.Name) ($($entry.PackageCount))"
                $item.Tag = $entry
                $item.ToolTip = $entry.Description
                $profilesList.Items.Add($item) | Out-Null
            }

            $profilesList.Add_SelectionChanged({
                $selected = $profilesList.SelectedItem
                $gallerySelection["Item"] = $null
                $importProfileBtn.IsEnabled = $false
                if ($null -eq $selected -or $null -eq $selected.Tag) { return }

                try {
                    $galleryItem = Get-WingetterProfileGalleryItem -Entry $selected.Tag
                    $gallerySelection["Item"] = $galleryItem
                    $profileTitle.Text = "$($galleryItem.Name) - $(@($galleryItem.PackageEntries).Count) packages"
                    $previewBox.Text = ConvertTo-WingetterProfileGalleryPreviewText -GalleryItem $galleryItem
                    $galleryStatus.Text = "SHA256 verified. Review the package IDs and sources before importing."
                    $importProfileBtn.IsEnabled = $true
                } catch {
                    $profileTitle.Text = "Profile failed validation"
                    $previewBox.Text = $_.Exception.Message
                    $galleryStatus.Text = "This profile cannot be imported."
                }
            }.GetNewClosure())

            $importProfileBtn.Add_Click({
                if ($null -ne $gallerySelection["Item"]) {
                    $galleryWin.Tag = $gallerySelection["Item"]
                    $galleryWin.DialogResult = $true
                    $galleryWin.Close()
                }
            }.GetNewClosure())
            $cancelGalleryBtn.Add_Click({ $galleryWin.DialogResult = $false; $galleryWin.Close() }.GetNewClosure())

            if ($profilesList.Items.Count -gt 0) { $profilesList.SelectedIndex = 0 }
            if ($galleryWin.ShowDialog() -eq $true -and $null -ne $galleryWin.Tag) {
                $imported = $galleryWin.Tag
                $ids = [string[]]@($imported.PackageIds)
                $loaded = & $ApplyPackageList ([object[]]$imported.PackageEntries)
                $missing = $ids.Count - $loaded
                $ui["LastImportWarnings"] = @("Profile gallery import '$($imported.Name)' was SHA256 verified and selected packages only; no install was run.")
                if ($missing -gt 0) {
                    $ProgressText.Text = "Imported gallery profile '$($imported.Name)' and selected $loaded of $($ids.Count) apps; $missing are not in the Wingetter catalog."
                } else {
                    $ProgressText.Text = "Imported gallery profile '$($imported.Name)' and selected all $loaded apps. Review the selection before installing."
                }
            }
        } catch {
            $ProgressText.Text = "Profile gallery failed: $($_.Exception.Message)"
        }
    }.GetNewClosure())

    # IMPORT (WinGet JSON, Wingetter JSON, or simple package ID arrays)
    $ImportBtn.Add_Click({
        $dlg = New-Object Microsoft.Win32.OpenFileDialog
        $dlg.Filter = "JSON Config (*.json;*.wingetter.json)|*.json;*.wingetter.json|All Files (*.*)|*.*"
        if ($dlg.ShowDialog() -eq $true) {
            try {
                $importFileInfo = Get-Item -LiteralPath $dlg.FileName -ErrorAction Stop
                if ($importFileInfo.Length -gt 5MB) { throw "JSON file is larger than 5 MB. This is likely not a valid package profile." }
                $content = Get-Content $dlg.FileName -Raw | ConvertFrom-Json
                $fallbackName = [System.IO.Path]::GetFileNameWithoutExtension($dlg.FileName)
                $import = Import-WingetterPackageSourceProfile -SourceAdapter $ui["PackageSource"] -Content $content -FallbackGroupName $fallbackName
                $ids = @($import.PackageIds)
                if ($ids.Count -eq 0) { throw "No package IDs were found in the selected JSON file." }
                if ($import.Warnings.Count -gt 0) {
                    $ui["LastImportWarnings"] = @($import.Warnings)
                    $ProgressText.Text = "Import warning: $($import.Warnings[0])"
                } else {
                    $ui["LastImportWarnings"] = @()
                }

                $loaded = & $ApplyPackageList ([object[]]$import.PackageEntries)
                $missing = $ids.Count - $loaded
                $sourceSuffix = if ($import.SourceNames.Count -gt 0) { " Sources: $(@($import.SourceNames | Select-Object -Unique) -join ', ')." } else { "" }
                if ($missing -gt 0) {
                    $ProgressText.Text = "Imported '$($import.GroupName)' ($($import.Format)) and selected $loaded of $($ids.Count) apps; $missing are not in the Wingetter catalog.$sourceSuffix"
                } else {
                    $ProgressText.Text = "Imported '$($import.GroupName)' ($($import.Format)) and selected all $loaded apps.$sourceSuffix"
                }

                # Offer to save as group
                $save = [System.Windows.MessageBox]::Show("Save '$($import.GroupName)' as a reusable Wingetter group for later?", "Save Imported Group", "YesNo", "Question")
                if ($save -eq "Yes") {
                    Save-GroupToFile -Name $import.GroupName -PackageIds $ids -PackageEntries ([object[]]$import.PackageEntries)
                    & $RefreshGroupCombo
                    $ProgressText.Text = "Imported and saved '$($import.GroupName)' ($loaded matched apps)."
                }
            } catch {
                $ProgressText.Text = "Import failed: $($_.Exception.Message)"
            }
        }
    }.GetNewClosure())

    $CopyCommandBtn.Add_Click({
        $sel = @(); foreach ($cb in $ui["AllCheckboxes"].Values) { if ($cb.IsChecked) { $sel += $cb } }
        if ($sel.Count -eq 0) { $ProgressText.Text = "Select at least one app before copying commands."; return }
        $cmds = $sel | ForEach-Object {
            $sourceName = Get-WingetterPackageCatalogSourceName -App $_.Tag -DefaultSource $ui["PackageSource"].Name
            Get-WingetterPackageSourceInstallCommand -SourceAdapter $ui["PackageSource"] -PackageId $_.Tag.WingetId -SourceName $sourceName -Silent ([bool]$SilentCheck.IsChecked) -AcceptAgreements ([bool]$AcceptCheck.IsChecked) -InstallOptions (& $GetPackageInstallOptions ([string]$_.Tag.WingetId))
        }
        # Clipboard.SetText can throw CLIPBRD_E_CANT_OPEN when another process
        # holds the clipboard (e.g., remote desktop, password manager). Surface
        # the failure so the user does not believe they captured the commands.
        try {
            [System.Windows.Clipboard]::SetText(($cmds -join "`n"))
            $ProgressText.Text = "Copied $($sel.Count) winget commands to the clipboard."
        } catch {
            $ProgressText.Text = "Could not copy to the clipboard (another app may be holding it). Try again in a moment."
        }
    }.GetNewClosure())

    $CancelBtn.Add_Click({
        $ui["Cancelled"] = $true
        if ($ui["OperationCancelToken"]) {
            try { $ui["OperationCancelToken"]["Cancelled"] = $true } catch {}
        }
        $ProgressText.Text = "Stopping after the current package..."
    }.GetNewClosure())

    # "Skip this package" is offered once a package has run past the long-running
    # limit. It ends that one winget process; the run carries on with the next.
    $SetSkipPackageOffer = {
        param([bool]$Offered, [string]$AppName = "", [int]$Minutes = 0)

        if ($Offered) {
            $minuteText = if ($Minutes -eq 1) { "1 minute" } else { "$Minutes minutes" }
            & $AddLogEntry $AppName "STILL RUNNING" "" "Running for $minuteText. Skip this package ends it and moves on to the next."
            $SkipPackageBtn.IsEnabled = $true
            $SkipPackageBtn.Visibility = [System.Windows.Visibility]::Visible
        } else {
            $SkipPackageBtn.Visibility = [System.Windows.Visibility]::Collapsed
        }
    }
    $SkipPackageBtn.Add_Click({
        if ($ui["OperationCancelToken"]) {
            try { $ui["OperationCancelToken"]["SkipCurrent"] = $true } catch {}
        }
        $SkipPackageBtn.IsEnabled = $false
        $ProgressText.Text = "Skipping this package..."
    }.GetNewClosure())

    # Helper: add log entry to log panel
    $AddLogEntry = {
        param([string]$AppName, [string]$Status, [string]$Color = "", [string]$Detail = "", [string]$ReportPackageId = "")
        [void]$Color
        $statusKind = Get-WingetterLogStatusKind -Status $Status
        $statusBg = if ($ui["IsDark"]) {
            switch ($statusKind) {
                "SUCCESS" { "#183a2c" }
                "DOWNLOADED" { "#183a2c" }
                "UP TO DATE" { "#3d3119" }
                "FAILED" { "#3d2024" }
                "ERROR" { "#3d2024" }
                "CANCELLED" { "#3d3119" }
                default { "#132132" }
            }
        } else {
            switch ($statusKind) {
                "SUCCESS" { "#ecfaf2" }
                "DOWNLOADED" { "#ecfaf2" }
                "UP TO DATE" { "#fff8ea" }
                "FAILED" { "#fdf0f2" }
                "ERROR" { "#fdf0f2" }
                "CANCELLED" { "#fff8ea" }
                default { "#f4f7fb" }
            }
        }
        $entry = New-Object System.Windows.Controls.Border
        $entry.Tag = $Status
        $entry.Padding = [System.Windows.Thickness]::new(10, 8, 10, 8)
        $entry.Margin = [System.Windows.Thickness]::new(0, 2, 0, 2)
        $entry.CornerRadius = [System.Windows.CornerRadius]::new(10)
        $entry.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString($statusBg)
        $entryGrid = New-Object System.Windows.Controls.Grid
        $eCol1 = New-Object System.Windows.Controls.ColumnDefinition; $eCol1.Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
        $eCol2 = New-Object System.Windows.Controls.ColumnDefinition; $eCol2.Width = [System.Windows.GridLength]::Auto
        $entryGrid.ColumnDefinitions.Add($eCol1); $entryGrid.ColumnDefinitions.Add($eCol2)
        $nameText = New-Object System.Windows.Controls.TextBlock
        $nameText.Text = if ([string]::IsNullOrWhiteSpace($Detail)) { $AppName } else { "${AppName}: $Detail" }
        $nameText.TextWrapping = [System.Windows.TextWrapping]::Wrap
        $nameText.FontSize = 11.5
        $theme = if ($ui["IsDark"]) { $ui["Themes"]["Dark"] } else { $ui["Themes"]["Light"] }
        $nameText.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString($theme["LogText"])
        [System.Windows.Controls.Grid]::SetColumn($nameText, 0)
        if (![string]::IsNullOrWhiteSpace($ReportPackageId)) {
            $reportUrl = New-WingetterCatalogReportUrl -PackageId $ReportPackageId -PackageName $AppName -CatalogVersion ([string](Get-WingetterCatalogInfo).Version) -WinGetVersion ([string]$ui["WinGetVersion"])
            $reportLink = New-Object System.Windows.Documents.Hyperlink
            [void]$reportLink.Inlines.Add("Report this entry")
            $reportLink.Tag = $reportUrl
            $reportLink.ToolTip = "Opens a new GitHub issue in your browser with this app's details filled in. Nothing is sent until you submit it."
            $reportLink.SetResourceReference([System.Windows.Documents.TextElement]::ForegroundProperty, "AccentText")
            $reportLink.Add_Click({
                param($linkSender, $linkArgs)
                [void]$linkArgs
                $target = [string]$linkSender.Tag
                if ($target -like "https://github.com/SysAdminDoc/Wingetter/issues/new?*") {
                    try { Start-Process $target } catch { $ProgressText.Text = "Couldn't open the browser: $($_.Exception.Message)" }
                }
            }.GetNewClosure())
            [void]$nameText.Inlines.Add([System.Windows.Documents.LineBreak]::new())
            [void]$nameText.Inlines.Add($reportLink)
        }
        $statusBadge = New-Object System.Windows.Controls.Border
        $statusBadge.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString($theme["LogEntryBg"])
        $statusBadge.CornerRadius = [System.Windows.CornerRadius]::new(8)
        $statusBadge.Padding = [System.Windows.Thickness]::new(8, 3, 8, 3)
        [System.Windows.Controls.Grid]::SetColumn($statusBadge, 1)
        $statusColor = switch ($statusKind) {
            "SUCCESS" { $theme["LogSuccess"] }
            "DOWNLOADED" { $theme["LogSuccess"] }
            "FAILED" { $theme["LogFail"] }
            "ERROR" { $theme["LogFail"] }
            default { $theme["LogSkip"] }
        }
        $statusText = New-Object System.Windows.Controls.TextBlock
        $statusText.Text = $Status; $statusText.FontSize = 10; $statusText.FontWeight = [System.Windows.FontWeights]::SemiBold
        $statusText.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString($statusColor)
        $statusBadge.Child = $statusText
        [void]$entryGrid.Children.Add($nameText); [void]$entryGrid.Children.Add($statusBadge)
        $entry.Child = $entryGrid
        [void]$LogEntriesPanel.Children.Add($entry)
        $LogScrollViewer.ScrollToEnd()
    }

    $SetOperationRunningState = {
        param([bool]$Running, [string]$Mode = "Package")

        if ($Mode -eq "Cache") {
            $ui["CacheDownloadRunning"] = $Running
        } else {
            $ui["PackageOperationRunning"] = $Running
        }
        $ui["OperationRunning"] = [bool]$ui["PackageOperationRunning"] -or [bool]$ui["CacheDownloadRunning"]

        $anyRunning = [bool]$ui["OperationRunning"]
        $pkgRunning = [bool]$ui["PackageOperationRunning"]

        foreach ($ctl in @($InstallBtn, $DownloadCacheBtn, $UpdateAllBtn, $InstallWinGetBtn, $IncludePinnedCheck, $CorporateModeCheck)) {
            if ($null -ne $ctl) { $ctl.IsEnabled = -not $anyRunning }
        }
        foreach ($ctl in @($CopyCommandBtn, $ExportBtn, $ExportSourcesBtn, $EditSourcePolicyBtn, $DiagnosticsBtn, $UpdatePolicyBtn, $ExportReportBtn, $ImportBtn, $GalleryBtn, $LoadGroupBtn, $CompareGroupBtn, $SaveGroupBtn, $DeleteGroupBtn, $GroupCombo, $SearchBox, $ClearSearchBtn, $SelectAllBtn, $DeselectAllBtn)) {
            if ($null -ne $ctl) { $ctl.IsEnabled = -not $pkgRunning }
        }
        foreach ($cb in @($ui["AllCheckboxes"].Values)) {
            try { $cb.IsEnabled = -not $pkgRunning } catch {}
        }
        $CancelBtn.IsEnabled = $anyRunning
        $CancelBtn.Visibility = if ($anyRunning) { [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }
        if (-not $pkgRunning) { $SkipPackageBtn.Visibility = [System.Windows.Visibility]::Collapsed }
        # "Retry failed (N)" shares the Stop run cell, so it only shows while
        # nothing runs. N counts the rows a retry can help; rows it can't help
        # are named in the tooltip with the reason.
        $retryRows = @(Get-WingetterRetryPackagesFromReport -Report $ui["LastRunReport"])
        $noRetryRows = @(Get-WingetterRetryPackagesFromReport -Report $ui["LastRunReport"] -NotRetryable)
        $RetryFailedBtn.Content = "Retry failed ($($retryRows.Count))"
        $RetryFailedBtn.IsEnabled = ($retryRows.Count -gt 0 -and -not $anyRunning)
        $RetryFailedBtn.Visibility = if (($retryRows.Count + $noRetryRows.Count) -gt 0 -and -not $anyRunning) { [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }
        $retryTip = if ($retryRows.Count -gt 0) { "Review and run again the packages that failed, were stopped or didn't run." } else { "Nothing from the last run can be retried." }
        if ($noRetryRows.Count -gt 0) {
            $noRetryShown = @($noRetryRows | Select-Object -First 6 | ForEach-Object { "$($_.Name) ($($_.Reason))" })
            $noRetryMore = if ($noRetryRows.Count -gt 6) { "; and $($noRetryRows.Count - 6) more" } else { "" }
            $retryTip += " Not retryable: $($noRetryShown -join '; ')$noRetryMore"
        }
        $RetryFailedBtn.ToolTip = $retryTip
        $ExportReportBtn.Visibility = if ($null -ne $ui["LastRunReport"] -and -not $pkgRunning) { [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }
        $ui["UtilityActionsGrid"].Visibility = if ($anyRunning -or $null -ne $ui["LastRunReport"]) { [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }

        if (-not $anyRunning) {
            $ExportReportBtn.IsEnabled = ($null -ne $ui["LastRunReport"])
            & $UpdateGroupActionState
            & $UpdateSelectedCount
        }
    }

    $DisposeOperationWorker = {
        param($Worker)
        if ($null -eq $Worker) { return }
        try {
            if ($Worker.Handle -and $Worker.Handle.IsCompleted) {
                $Worker.PowerShell.EndInvoke($Worker.Handle) | Out-Null
            } elseif ($Worker.PowerShell) {
                $Worker.PowerShell.Stop()
            }
        } catch {}
        try { if ($Worker.PowerShell) { $Worker.PowerShell.Dispose() } } catch {}
        try { if ($Worker.Runspace) { $Worker.Runspace.Close() } } catch {}
    }

    $ApplyPackageOperationDone = {
        param($Message)

        $ui["LastRunLogDir"] = [string]$Message.RunLogDir
        $ui["LastRunResults"] = @($Message.Results)
        $ui["LastRunSelectedPackages"] = @($Message.SelectedPackages)
        foreach ($record in @($Message.InstalledRecords)) {
            if ($record -and $record.PackageId) {
                $ui["InstalledIds"][[string]$record.PackageId] = $record
            }
        }
        $ui["LastRunReport"] = $Message.Report
        try {
            $null = Remove-OldWingetterRunLogs -Keep ([int]$ui["Settings"].RunLogKeepCount) -ProtectPaths @([string]$ui["LastRunLogDir"])
        } catch {
            & $AddLogEntry "Run logs" "ERROR" "" "Couldn't remove old run logs: $($_.Exception.Message)"
        }

        # An uninstalled app is gone from the post-run scan, so drop its
        # installed record and its Installed mark.
        if ([string]$Message.Operation -eq "uninstall") {
            $stillInstalled = @{}
            foreach ($record in @($Message.InstalledRecords)) {
                if ($record -and $record.PackageId) { $stillInstalled[[string]$record.PackageId] = $true }
            }
            $removedIds = @{}
            foreach ($result in @($Message.Results)) {
                $resultId = [string]$result.PackageId
                if ([string]$result.Status -like "SUCCESS*" -and -not $stillInstalled.ContainsKey($resultId)) {
                    $removedIds[$resultId] = $true
                    [void]$ui["InstalledIds"].Remove($resultId)
                }
            }
            if ($removedIds.Count -gt 0) {
                $markerTheme = if ($ui["IsDark"]) { $ui["Themes"]["Dark"] } else { $ui["Themes"]["Light"] }
                $markerBrush = [System.Windows.Media.BrushConverter]::new()
                $markerIndex = 0
                foreach ($category in $Script:SoftwareDatabase.Keys) {
                    foreach ($app in @($Script:SoftwareDatabase[$category])) {
                        if ($removedIds.ContainsKey([string]$app.WingetId)) {
                            try {
                                $ui["Elements"]["InstalledDots"][$markerIndex].Visibility = [System.Windows.Visibility]::Collapsed
                                $ui["Elements"]["AppLabels"][$markerIndex].Foreground = $markerBrush.ConvertFromString($markerTheme["AppText"])
                                $ui["Elements"]["AppBorders"][$markerIndex].Opacity = 1.0
                            } catch {}
                        }
                        $markerIndex++
                    }
                }
            }
        }

        & $SetOperationRunningState $false

        $doneVerb = switch ([string]$Message.Operation) {
            "uninstall" { "uninstalled" }
            "upgrade" { "updated" }
            default { if ([bool]$Message.IsUpdate) { "updated" } else { "installed" } }
        }
        if (-not [bool]$Message.Cancelled) {
            $ProgressBar.Value = 100
            $ProgressPercent.Text = "100%"
            $restartNames = @($Message.RestartNeeded | Where-Object { ![string]::IsNullOrWhiteSpace([string]$_) })
            $restartText = if ($restartNames.Count -gt 0) { " Restart Windows to finish: $($restartNames -join ', ')." } else { "" }
            $ProgressText.Text = "Finished: $($Message.Ok) $doneVerb, $($Message.Skip) already current, $($Message.Fail) failed.$restartText Logs: $($Message.RunLogDir). Report: $($Message.ReportPath)"

            try {
                [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
                [Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom, ContentType = WindowsRuntime] | Out-Null
                $toastXml = [Windows.Data.Xml.Dom.XmlDocument]::new()
                $toastRestart = if ($restartNames.Count -gt 0) { ". Restart needed for $($restartNames.Count)" } else { "" }
                $toastBody = [System.Security.SecurityElement]::Escape("$($Message.Ok) $doneVerb, $($Message.Skip) skipped, $($Message.Fail) failed (of $($Message.Total))$toastRestart")
                $toastXml.LoadXml("<toast><visual><binding template='ToastGeneric'><text>Wingetter Complete</text><text>$toastBody</text></binding></visual></toast>")
                $toast = [Windows.UI.Notifications.ToastNotification]::new($toastXml)
                [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier("Wingetter").Show($toast)
            } catch {}

            # A retried update can finish outside the update view.
            if ([bool]$Message.IsUpdate -and [bool]$ui["IsUpdateMode"]) {
                $doneMsg = $ProgressText.Text
                & $ExitUpdateView
                $ProgressText.Text = $doneMsg
            }
        } else {
            $ProgressText.Text = "Stopped before completing the full list. Logs: $($Message.RunLogDir). Report: $($Message.ReportPath)"
        }
    }

    $ApplyOfflineOperationDone = {
        param($Message)

        & $SetOperationRunningState $false "Cache"
        $ProgressBar.Value = 100
        $ProgressPercent.Text = "100%"
        if ([bool]$Message.Cancelled) {
            $ProgressText.Text = "Offline cache stopped: $($Message.CacheDir). Manifest: $($Message.ManifestPath). Replay script: $($Message.ScriptPath)"
        } else {
            $ProgressText.Text = "Offline cache ready: $($Message.CacheDir). Manifest: $($Message.ManifestPath). Replay script: $($Message.ScriptPath)"
        }
    }

    $StartOperationMessagePump = {
        param($Worker)

        $ui["OperationWorker"] = $Worker
        $ui["OperationCancelToken"] = $Worker.CancelToken
        $timer = New-Object System.Windows.Threading.DispatcherTimer
        $ui["OperationTimer"] = $timer
        $timer.Interval = [TimeSpan]::FromMilliseconds(100)
        $timer.Add_Tick({
            $message = $null
            $batch = 0
            while ($batch -lt 50 -and $Worker.Queue.TryDequeue([ref]$message)) {
                switch ([string]$message.Type) {
                    "Progress" {
                        $ProgressBar.Value = [int]$message.Percent
                        $ProgressPercent.Text = "$([int]$message.Percent)%"
                        $ProgressText.Text = [string]$message.Text
                        & $SetSkipPackageOffer $false
                    }
                    "Log" {
                        $reportId = if ($message.PSObject.Properties["ExitCodeClass"] -and [string]$message.ExitCodeClass -eq "NotFound") { [string]$message.PackageId } else { "" }
                        & $AddLogEntry ([string]$message.AppName) ([string]$message.Status) ([string]$message.Color) ([string]$message.Detail) $reportId
                        & $SetSkipPackageOffer $false
                    }
                    "LongRunning" {
                        & $SetSkipPackageOffer $true ([string]$message.AppName) ([int]$message.Minutes)
                    }
                    "Done" {
                        $Worker.DoneMessage = $message
                    }
                }
                $batch++
            }

            if ($Worker.DoneMessage -and $Worker.Handle.IsCompleted) {
                $timer.Stop()
                $done = $Worker.DoneMessage
                & $DisposeOperationWorker $Worker
                $ui["OperationWorker"] = $null
                $ui["OperationCancelToken"] = $null
                $ui["OperationTimer"] = $null
                $ui["Cancelled"] = [bool]$done.Cancelled

                if ($done.Error) {
                    $errorMode = if ([string]$done.Mode -eq "OfflineDownload") { "Cache" } else { "Package" }
                    & $SetOperationRunningState $false $errorMode
                    $ProgressText.Text = "Operation failed: $($done.Error)"
                    return
                }

                if ([string]$done.Mode -eq "OfflineDownload") {
                    & $ApplyOfflineOperationDone $done
                } else {
                    & $ApplyPackageOperationDone $done
                }
            }
        }.GetNewClosure())
        $timer.Start()
    }

    $DownloadCacheBtn.Add_Click({
        if ([bool]$ui["OperationRunning"]) { return }
        $status = Test-WingetterPackageSource -SourceAdapter $ui["PackageSource"]
        if (-not $status.Installed) { [System.Windows.MessageBox]::Show((& $GetWinGetRequiredMessage $status "download package installers"), "WinGet Required", "OK", "Warning"); return }

        $selected = @()
        $blockedByPolicy = @()
        foreach ($cb in $ui["AllCheckboxes"].Values) {
            if ($cb.IsChecked) {
                $sourceName = Get-WingetterPackageCatalogSourceName -App $cb.Tag -DefaultSource $ui["PackageSource"].Name
                $policyCheck = Test-WingetterPackageAllowedBySourcePolicy -Policy $ui["SourcePolicy"] -PackageId $cb.Tag.WingetId -SourceName $sourceName
                if (!$policyCheck.Allowed) {
                    $blockedByPolicy += "$($cb.Tag.Name) [$sourceName]"
                } else {
                    $selected += [PSCustomObject]@{ Name = $cb.Tag.Name; WingetId = $cb.Tag.WingetId; SourceName = $sourceName; InstallOptions = (& $GetPackageInstallOptions ([string]$cb.Tag.WingetId)) }
                }
            }
        }
        if ($selected.Count -eq 0) { $ProgressText.Text = "Select at least one app before building an offline cache."; return }
        if ($blockedByPolicy.Count -gt 0) {
            [System.Windows.MessageBox]::Show("Corporate source policy blocked: $($blockedByPolicy -join ', ')", "Source Policy Blocked", "OK", "Warning")
            $ProgressText.Text = "Corporate source policy blocked $($blockedByPolicy.Count) selected package(s)."
            return
        }

        $folder = New-Object System.Windows.Forms.FolderBrowserDialog
        $folder.Description = "Choose where Wingetter should create the offline cache folder."
        if ($folder.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }

        $cacheDir = New-WingetterOfflineCacheDirectory -BaseDirectory $folder.SelectedPath
        $LogEntriesPanel.Children.Clear()
        $LogPanelBorder.Visibility = [System.Windows.Visibility]::Visible
        $LogToggleBtn.Content = "Hide"
        $ui["Cancelled"] = $false
        & $SetOperationRunningState $true "Cache"
        $ProgressBar.Value = 0
        $ProgressPercent.Text = "0%"
        $ProgressText.Text = "Preparing offline cache..."

        try {
            $worker = Start-WingetterOperationWorker `
                -Mode "OfflineDownload" `
                -SelectedPackages $selected `
                -PackageSourceName ([string]$ui["PackageSource"].Name) `
                -AcceptAgreements ([bool]$AcceptCheck.IsChecked) `
                -CacheDirectory $cacheDir `
                -SourcePolicy $ui["SourcePolicy"]
            & $StartOperationMessagePump $worker
        } catch {
            & $SetOperationRunningState $false "Cache"
            $ProgressText.Text = "Could not start offline cache worker: $($_.Exception.Message)"
        }
    }.GetNewClosure())

    # Builds the preflight plan for a list of packages, shows it for review and
    # starts the worker on the rows left ticked. The Install button and "Retry
    # failed" both end here. $Notes are rows left out before the plan (Name and
    # Reason); they go to the top of the run log.
    $StartPackageRun = {
        param([object[]]$Selected, [string]$Operation, [string]$ProfileName, [object[]]$Notes = @())

        $isUpdate = ($Operation -eq "upgrade")
        $pinStatuses = @{}
        foreach ($pinId in @($ui["PinnedIds"].Keys)) {
            $pinType = [string]$ui["PinnedIds"][$pinId]
            $pinStatuses[[string]$pinId] = [PSCustomObject]@{
                PackageId = [string]$pinId
                IsPinned  = $true
                PinType   = $pinType
                Summary   = if ($pinType -and $pinType -ne "None") { "$pinType pin" } else { "Pinned" }
            }
        }
        $runPlan = New-WingetterRunPlan `
            -Action $operation `
            -SelectedPackages $selected `
            -InstalledRecords $ui["InstalledIds"] `
            -SourcePolicy $ui["SourcePolicy"] `
            -PinStatusesById $pinStatuses `
            -IncludePinned ([bool]$IncludePinnedCheck.IsChecked) `
            -ProfileName $profileName
        # The run log folder is made once a run really starts, so a review
        # that's cancelled or leaves nothing to run leaves no folder behind.
        if (-not (Show-WingetterRunPlanDialog -RunPlan $runPlan -Owner $Window -IsDark $ui["IsDark"])) {
            $ProgressText.Text = "Run cancelled before execution."
            return
        }
        $selectedIdsToRun = @{}
        foreach ($planItem in @($runPlan.Packages | Where-Object { $_.SelectedForRun })) {
            $selectedIdsToRun[[string]$planItem.PackageId] = $true
        }
        $selectedToRun = @($selected | Where-Object { $selectedIdsToRun.ContainsKey([string]$_.WingetId) })
        if ($selectedToRun.Count -eq 0) {
            $ProgressText.Text = "No packages selected to run after preflight."
            return
        }
        $runLogDir = New-WingetterRunLogDirectory -Action $operation
        $runPlanPath = Join-Path $runLogDir "preflight-plan.json"
        $runPlan | Add-Member -MemberType NoteProperty -Name PlanPath -Value $runPlanPath -Force
        Export-WingetterRunPlan -RunPlan $runPlan -FilePath $runPlanPath | Out-Null

        # Show log panel and clear previous entries
        $LogEntriesPanel.Children.Clear()
        $LogPanelBorder.Visibility = [System.Windows.Visibility]::Visible
        $LogToggleBtn.Content = "Hide"
        foreach ($note in @($Notes)) {
            if ($null -ne $note) { & $AddLogEntry ([string]$note.Name) "NOT RETRIED" "" ([string]$note.Reason) }
        }
        $ui["Cancelled"] = $false
        & $SetOperationRunningState $true
        $ProgressBar.Value = 0
        $ProgressPercent.Text = "0%"
        $ProgressText.Text = switch ($operation) {
            "uninstall" { "Starting uninstall run from preflight plan..." }
            "upgrade" { "Starting update run from preflight plan..." }
            default { "Starting install run from preflight plan..." }
        }

        try {
            $worker = Start-WingetterOperationWorker `
                -Mode "PackageOperation" `
                -SelectedPackages $selectedToRun `
                -PackageSourceName ([string]$ui["PackageSource"].Name) `
                -Operation $operation `
                -IsUpdate $isUpdate `
                -Silent ([bool]$SilentCheck.IsChecked) `
                -AcceptAgreements ([bool]$AcceptCheck.IsChecked) `
                -IncludePinned ([bool]$IncludePinnedCheck.IsChecked) `
                -RemoveNewShortcuts ([bool]$RemoveShortcutsCheck.IsChecked) `
                -ProfileName $profileName `
                -ImportWarnings $ui["LastImportWarnings"] `
                -RunLogDir $runLogDir `
                -RunPlan $runPlan
            & $StartOperationMessagePump $worker
        } catch {
            & $SetOperationRunningState $false
            $ProgressText.Text = "Could not start package worker: $($_.Exception.Message)"
        }
    }

    # Install / Update handler
    $InstallBtn.Add_Click({
        if ([bool]$ui["OperationRunning"]) { return }
        $status = Test-WingetterPackageSource -SourceAdapter $ui["PackageSource"]
        if (-not $status.Installed) { [System.Windows.MessageBox]::Show((& $GetWinGetRequiredMessage $status "install packages"), "WinGet Required", "OK", "Warning"); return }
        $selected = @()
        foreach ($cb in $ui["AllCheckboxes"].Values) {
            if ($cb.IsChecked) {
                $sourceName = Get-WingetterPackageCatalogSourceName -App $cb.Tag -DefaultSource $ui["PackageSource"].Name
                $selected += [PSCustomObject]@{ Name = $cb.Tag.Name; WingetId = $cb.Tag.WingetId; SourceName = $sourceName; InstallOptions = (& $GetPackageInstallOptions ([string]$cb.Tag.WingetId)) }
            }
        }
        if ($selected.Count -eq 0) { [System.Windows.MessageBox]::Show("Select at least one app before continuing.", "No Apps Selected", "OK", "Information"); return }

        $operation = if ($ui["IsUpdateMode"]) { "upgrade" } else { "install" }
        $profileName = "Manual selection"
        try {
            if ($ui["IsUpdateMode"]) {
                $profileName = "Update review"
            } elseif ($GroupCombo.SelectedItem -and $GroupCombo.SelectedItem.Tag -and $GroupCombo.SelectedItem.Tag["Name"]) {
                $profileName = [string]$GroupCombo.SelectedItem.Tag["Name"]
            }
        } catch {}

        & $StartPackageRun $selected $operation $profileName
    }.GetNewClosure())

    # Uninstall the ticked apps through the same review dialog and worker. A
    # ticked app that isn't installed shows in the plan as NOT_INSTALLED.
    $UninstallSelectedClick = {
        if ([bool]$ui["OperationRunning"]) { return }
        $status = Test-WingetterPackageSource -SourceAdapter $ui["PackageSource"]
        if (-not $status.Installed) { [System.Windows.MessageBox]::Show((& $GetWinGetRequiredMessage $status "uninstall packages"), "WinGet Required", "OK", "Warning"); return }
        $selected = @()
        foreach ($cb in $ui["AllCheckboxes"].Values) {
            if ($cb.IsChecked) {
                $sourceName = Get-WingetterPackageCatalogSourceName -App $cb.Tag -DefaultSource $ui["PackageSource"].Name
                $selected += [PSCustomObject]@{ Name = $cb.Tag.Name; WingetId = $cb.Tag.WingetId; SourceName = $sourceName }
            }
        }
        if ($selected.Count -eq 0) {
            [System.Windows.MessageBox]::Show("Tick the apps to remove first. Browse installed apps on the Explore page lists what's installed.", "No Apps Selected", "OK", "Information")
            return
        }
        & $StartPackageRun $selected "uninstall" "Uninstall selection"
    }

    # Retry failed: the last run's failed, stopped and not-run rows go back
    # through the same plan review with the install options they had.
    $RetryFailedBtn.Add_Click({
        if ([bool]$ui["OperationRunning"]) { return }
        $status = Test-WingetterPackageSource -SourceAdapter $ui["PackageSource"]
        if (-not $status.Installed) { [System.Windows.MessageBox]::Show((& $GetWinGetRequiredMessage $status "retry packages"), "WinGet Required", "OK", "Warning"); return }

        $report = $ui["LastRunReport"]
        $retryPackages = @(Get-WingetterRetryPackagesFromReport -Report $report)
        if ($retryPackages.Count -eq 0) {
            $ProgressText.Text = "Nothing from the last run can be retried."
            return
        }
        $retryName = [string]$report.profileName
        if ([string]::IsNullOrWhiteSpace($retryName)) { $retryName = "Manual selection" }
        if ($retryName -notlike "Retry: *") { $retryName = "Retry: $retryName" }

        & $StartPackageRun $retryPackages (Get-WingetterRetryActionFromReport -Report $report) $retryName @(Get-WingetterRetryPackagesFromReport -Report $report -NotRetryable)
    }.GetNewClosure())

    # ========================================================
    # UPDATE VIEW - show only installed apps in single column
    # ========================================================
    $UpdateSortCombo.Add_SelectionChanged({
        if ($ui["IsUpdateMode"]) { & $ApplyFilter }
        try {
            $settings = Get-WingetterSettings
            $settings.UpdateSortBy = [string]$UpdateSortCombo.SelectedItem
            Save-WingetterSettings -Settings $settings | Out-Null
        } catch {}
    }.GetNewClosure())

    $EnterUpdateView = {
        $ui["IsUpdateMode"] = $true
        $bc = [System.Windows.Media.BrushConverter]::new()

        # Hide sidebar
        $SidebarBorder.Visibility = [System.Windows.Visibility]::Collapsed

        # Hide irrelevant toolbar buttons (groups, export, import, copy)
        $GroupCombo.Visibility = [System.Windows.Visibility]::Collapsed
        $LoadGroupBtn.Visibility = [System.Windows.Visibility]::Collapsed
        $CompareGroupBtn.Visibility = [System.Windows.Visibility]::Collapsed
        $SaveGroupBtn.Visibility = [System.Windows.Visibility]::Collapsed
        $DeleteGroupBtn.Visibility = [System.Windows.Visibility]::Collapsed
        $ExportBtn.Visibility = [System.Windows.Visibility]::Collapsed
        $ExportSourcesBtn.Visibility = [System.Windows.Visibility]::Collapsed
        $EditSourcePolicyBtn.Visibility = [System.Windows.Visibility]::Collapsed
        $DiagnosticsBtn.Visibility = [System.Windows.Visibility]::Collapsed
        $UpdatePolicyBtn.Visibility = [System.Windows.Visibility]::Collapsed
        $DownloadCacheBtn.Visibility = [System.Windows.Visibility]::Collapsed
        $ImportBtn.Visibility = [System.Windows.Visibility]::Collapsed
        $GalleryBtn.Visibility = [System.Windows.Visibility]::Collapsed
        $CopyCommandBtn.Visibility = [System.Windows.Visibility]::Collapsed
        $Divider1.Visibility = [System.Windows.Visibility]::Collapsed
        $UpdateSortPanel.Visibility = [System.Windows.Visibility]::Visible

        # Change CategoriesPanel to single column vertical layout
        $CategoriesPanel.Orientation = [System.Windows.Controls.Orientation]::Vertical

        # Show only installed apps, hide everything else
        $appIdx = 0; $installedCount = 0; $catIdx2 = 0
        $activeTheme = if ($ui["IsDark"]) { $ui["Themes"]["Dark"] } else { $ui["Themes"]["Light"] }
        $ui["SelectionBatchDepth"]++
        try {
            foreach ($catName in $Script:SoftwareDatabase.Keys) {
                $card = $ui["Elements"]["CategoryCards"][$catIdx2]
                $apps = $Script:SoftwareDatabase[$catName]
                $catHasInstalled = $false

                # Hide category header elements
                try { $ui["Elements"]["CategoryHeaders"][$catIdx2].Visibility = [System.Windows.Visibility]::Collapsed } catch {}

                foreach ($app in $apps) {
                    $isInstalled = $ui["InstalledIds"].ContainsKey($app.WingetId)
                    $showInstalled = $isInstalled -and (-not $ui["UpdateOnlyMode"] -or [bool]$ui["InstalledIds"][$app.WingetId].IsUpdateAvailable)
                    $border = $ui["Elements"]["AppBorders"][$appIdx]

                    if ($showInstalled) {
                        $border.Visibility = [System.Windows.Visibility]::Visible
                        $border.Opacity = 1.0
                        $ui["Elements"]["AppLabels"][$appIdx].Foreground = $bc.ConvertFromString($activeTheme["AppText"])
                        $ui["AllCheckboxes"][$app.WingetId].IsChecked = $true
                        $installedCount++
                        $catHasInstalled = $true
                    } else {
                        $border.Visibility = [System.Windows.Visibility]::Collapsed
                    }
                    $appIdx++
                }

                if ($catHasInstalled) {
                    # Show card but without header - just the app list
                    $card.Visibility = [System.Windows.Visibility]::Visible
                    $card.Width = [double]::NaN
                    $card.Margin = [System.Windows.Thickness]::new(0)
                    $card.BorderThickness = [System.Windows.Thickness]::new(0)
                    $card.Background = [System.Windows.Media.Brushes]::Transparent
                    try { $card.Effect = $null } catch {}
                } else {
                    $card.Visibility = [System.Windows.Visibility]::Collapsed
                }

                # Expand apps stack (in case collapsed)
                try { $ui["CategoryAppsStacks"][$catIdx2].Visibility = [System.Windows.Visibility]::Visible } catch {}
                $catIdx2++
            }
        } finally {
            $ui["SelectionBatchDepth"]--
        }

        $UpdateAllBtn.Content = "Back to catalog"
        $UpdateAllBtn.ToolTip = "Return to the full install catalog."
        $ui["WorkspaceTitle"].Text = "Installed apps"
        $ui["WorkspaceSubtitle"].Text = "Review detected catalog apps and choose which packages to update."
        $SearchPlaceholder.Text = "Search installed apps"
        $IncludePinnedCheck.Visibility = [System.Windows.Visibility]::Visible
        $ProgressText.Text = "$installedCount installed apps are ready to review. Uncheck anything you want to skip."
        $ToolbarHintText.Text = Get-WingetterString "UpdateReviewHint"

        $SelectAllBtn.Content = "Select Visible"
        $DeselectAllBtn.Content = "Clear Visible"
        & $UpdateSelectedCount
        & $ApplyFilter
    }

    $ExitUpdateView = {
        $ui["IsUpdateMode"] = $false
        $ui["UpdateOnlyMode"] = $false
        $bc = [System.Windows.Media.BrushConverter]::new()

        # Restore sidebar
        $SidebarBorder.Visibility = [System.Windows.Visibility]::Visible

        # Restore toolbar buttons
        $GroupCombo.Visibility = [System.Windows.Visibility]::Visible
        $LoadGroupBtn.Visibility = [System.Windows.Visibility]::Visible
        $CompareGroupBtn.Visibility = [System.Windows.Visibility]::Visible
        $SaveGroupBtn.Visibility = [System.Windows.Visibility]::Visible
        $DeleteGroupBtn.Visibility = [System.Windows.Visibility]::Visible
        $ExportBtn.Visibility = [System.Windows.Visibility]::Visible
        $ExportSourcesBtn.Visibility = [System.Windows.Visibility]::Visible
        $EditSourcePolicyBtn.Visibility = [System.Windows.Visibility]::Visible
        $DiagnosticsBtn.Visibility = [System.Windows.Visibility]::Visible
        $UpdatePolicyBtn.Visibility = [System.Windows.Visibility]::Visible
        $DownloadCacheBtn.Visibility = [System.Windows.Visibility]::Visible
        $ImportBtn.Visibility = [System.Windows.Visibility]::Visible
        $GalleryBtn.Visibility = [System.Windows.Visibility]::Visible
        $CopyCommandBtn.Visibility = [System.Windows.Visibility]::Visible
        $Divider1.Visibility = [System.Windows.Visibility]::Visible
        $UpdateSortPanel.Visibility = [System.Windows.Visibility]::Collapsed

        # Restore horizontal wrap layout
        $CategoriesPanel.Orientation = [System.Windows.Controls.Orientation]::Horizontal

        # Clear search when leaving update mode
        $SearchBox.Text = ""

        # Show all apps, restore installed dimming and card styling
        $appIdx = 0; $catIdx2 = 0
        $ui["SelectionBatchDepth"]++
        try {
            foreach ($catName in $Script:SoftwareDatabase.Keys) {
                $card = $ui["Elements"]["CategoryCards"][$catIdx2]
                $card.Visibility = [System.Windows.Visibility]::Visible
                $card.Width = 252
                $card.Margin = [System.Windows.Thickness]::new(6, 6, 6, 6)
                $card.BorderThickness = [System.Windows.Thickness]::new(1)
                $t = if ($ui["IsDark"]) { $ui["Themes"]["Dark"] } else { $ui["Themes"]["Light"] }
                $card.Background = $bc.ConvertFromString($t["CategoryCardBg"])
                $card.BorderBrush = $bc.ConvertFromString($t["CategoryCardBorder"])
                $card.Effect = $null

                # Restore category headers
                try { $ui["Elements"]["CategoryHeaders"][$catIdx2].Visibility = [System.Windows.Visibility]::Visible } catch {}

                $apps = $Script:SoftwareDatabase[$catName]
                foreach ($app in $apps) {
                    $border = $ui["Elements"]["AppBorders"][$appIdx]
                    $border.Visibility = [System.Windows.Visibility]::Visible
                    $ui["AllCheckboxes"][$app.WingetId].IsChecked = $false

                    if ($ui["InstalledIds"].ContainsKey($app.WingetId)) {
                        $border.Opacity = 0.55
                        $ui["Elements"]["AppLabels"][$appIdx].Foreground = $bc.ConvertFromString($t["AppSubtleText"])
                    } else {
                        $border.Opacity = 1.0
                        $ui["Elements"]["AppLabels"][$appIdx].Foreground = $bc.ConvertFromString($t["AppText"])
                    }
                    $appIdx++
                }
                $catIdx2++
            }
        } finally {
            $ui["SelectionBatchDepth"]--
        }

        $UpdateAllBtn.Content = "Browse installed apps"
        $UpdateAllBtn.ToolTip = "Show installed apps from this catalog so you can choose what to update."
        $ui["WorkspaceTitle"].Text = "Discover apps"
        $ui["WorkspaceSubtitle"].Text = "Browse and select from $($ui["TotalApps"]) curated packages ready for WinGet."
        $SearchPlaceholder.Text = "Search apps or Winget IDs"
        $IncludePinnedCheck.Visibility = [System.Windows.Visibility]::Collapsed
        $SelectAllBtn.Content = Get-WingetterString "SelectVisible"
        $DeselectAllBtn.Content = Get-WingetterString "ClearVisible"
        $ToolbarHintText.Text = Get-WingetterString "TipShiftClick"
        $ProgressText.Text = Get-WingetterString "ProgressDefault"
        $ProgressBar.Value = 0; $ProgressPercent.Text = ""
        & $UpdateSelectedCount
        & $ApplyFilter
        & $UpdateCardLayout
    }

    # ========================================================
    # WORKSPACE PAGES - shared shell and navigation views
    # ========================================================
    $SetPageResource = {
        param([object]$Element, [object]$Property, [string]$ResourceName)
        if ($Element -and $Property -and $ResourceName) {
            $Element.SetResourceReference($Property, $ResourceName)
        }
    }
    $NewPageText = {
        param(
            [string]$Text,
            [double]$Size = 12,
            [string]$ResourceName = "PrimaryText",
            [string]$Weight = "Normal"
        )
        $textBlock = New-Object System.Windows.Controls.TextBlock
        $textBlock.Text = $Text
        $textBlock.FontSize = $Size
        $textBlock.TextWrapping = [System.Windows.TextWrapping]::Wrap
        $textBlock.FontWeight = switch ($Weight) {
            "Bold" { [System.Windows.FontWeights]::Bold; break }
            "SemiBold" { [System.Windows.FontWeights]::SemiBold; break }
            default { [System.Windows.FontWeights]::Normal }
        }
        if ($ResourceName) {
            & $SetPageResource $textBlock ([System.Windows.Controls.TextBlock]::ForegroundProperty) $ResourceName
        }
        return $textBlock
    }
    $NewPageCard = {
        param([object]$Child, [object]$Margin = $null, [object]$Padding = $null)
        $card = New-Object System.Windows.Controls.Border
        & $SetPageResource $card ([System.Windows.Controls.Border]::BackgroundProperty) "SurfaceRaisedBg"
        & $SetPageResource $card ([System.Windows.Controls.Border]::BorderBrushProperty) "SurfaceBorder"
        $card.BorderThickness = [System.Windows.Thickness]::new(1)
        $card.CornerRadius = [System.Windows.CornerRadius]::new(10)
        $card.Padding = if ($Padding) { $Padding } else { [System.Windows.Thickness]::new(16) }
        $card.Margin = if ($Margin) { $Margin } else { [System.Windows.Thickness]::new(0) }
        if ($Child) { $card.Child = $Child }
        return $card
    }
    $NewPageButton = {
        param([string]$Content, [string]$ToolTip = "")
        $button = New-Object System.Windows.Controls.Button
        $button.Content = $Content
        $button.Style = $Window.FindResource("PageActionBtn")
        $button.Cursor = [System.Windows.Input.Cursors]::Hand
        if ($ToolTip) { $button.ToolTip = $ToolTip }
        return $button
    }
    $NewPageMetric = {
        param([string]$Label, [string]$Value, [string]$Caption)
        $stack = New-Object System.Windows.Controls.StackPanel
        [void]$stack.Children.Add((& $NewPageText $Label 10.5 "SecondaryText" "SemiBold"))
        $valueText = & $NewPageText $Value 21 "PrimaryText" "SemiBold"
        $valueText.Margin = [System.Windows.Thickness]::new(0, 6, 0, 0)
        [void]$stack.Children.Add($valueText)
        $captionText = & $NewPageText $Caption 10.5 "SecondaryText"
        $captionText.Margin = [System.Windows.Thickness]::new(0, 3, 0, 0)
        [void]$stack.Children.Add($captionText)
        $card = & $NewPageCard $stack ([System.Windows.Thickness]::new(0, 0, 10, 0)) ([System.Windows.Thickness]::new(14))
        return [PSCustomObject]@{ Card = $card; Value = $valueText; Caption = $captionText }
    }
    $NewPageTable = {
        param([string[]]$Headers, [object[]]$Rows)
        $rawRows = @()
        $rawRowCount = 0
        foreach ($rawRow in @($Rows)) {
            $rawRows += ,$rawRow
            $rawRowCount++
        }
        $rowList = $rawRows
        $firstIsArray = ($rawRowCount -gt 0 -and $rawRows[0] -is [System.Array])
        if (-not $firstIsArray -and $Headers.Count -gt 0 -and $rawRowCount -gt 0 -and ($rawRowCount % $Headers.Count) -eq 0) {
            $rowList = @()
            for ($offset = 0; $offset -lt $rawRowCount; $offset += $Headers.Count) {
                $rowValues = New-Object object[] $Headers.Count
                for ($cellIndex = 0; $cellIndex -lt $Headers.Count; $cellIndex++) {
                    $rowValues[$cellIndex] = $rawRows[$offset + $cellIndex]
                }
                $rowList += ,$rowValues
            }
        }
        $table = New-Object System.Windows.Controls.StackPanel
        $headerGrid = New-Object System.Windows.Controls.Grid
        foreach ($header in $Headers) {
            $column = New-Object System.Windows.Controls.ColumnDefinition
            $column.Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
            [void]$headerGrid.ColumnDefinitions.Add($column)
        }
        $headerBorder = New-Object System.Windows.Controls.Border
        & $SetPageResource $headerBorder ([System.Windows.Controls.Border]::BackgroundProperty) "SurfaceBg"
        & $SetPageResource $headerBorder ([System.Windows.Controls.Border]::BorderBrushProperty) "SurfaceBorder"
        $headerBorder.BorderThickness = [System.Windows.Thickness]::new(0, 0, 0, 1)
        for ($i = 0; $i -lt $Headers.Count; $i++) {
            $headerText = & $NewPageText $Headers[$i] 10 "SecondaryText" "SemiBold"
            $headerText.Margin = [System.Windows.Thickness]::new(10, 9, 10, 9)
            [System.Windows.Controls.Grid]::SetColumn($headerText, $i)
            [void]$headerGrid.Children.Add($headerText)
        }
        $headerBorder.Child = $headerGrid
        [void]$table.Children.Add($headerBorder)

        $rowCount = 0
        foreach ($row in $rowList) {
            $rowCount++
            $rowGrid = New-Object System.Windows.Controls.Grid
            foreach ($header in $Headers) {
                $column = New-Object System.Windows.Controls.ColumnDefinition
                $column.Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
                [void]$rowGrid.ColumnDefinitions.Add($column)
            }
            $rowCells = @()
            $rowCellCount = 0
            foreach ($rowCell in @($row)) {
                $rowCells += ,$rowCell
                $rowCellCount++
            }
            for ($i = 0; $i -lt $Headers.Count; $i++) {
                $cellText = if ($i -lt $rowCellCount) { [string]$rowCells[$i] } else { "" }
                $cell = & $NewPageText $cellText 10.5 "PrimaryText"
                $cell.Margin = [System.Windows.Thickness]::new(10, 8, 10, 8)
                $cell.TextTrimming = [System.Windows.TextTrimming]::CharacterEllipsis
                [System.Windows.Controls.Grid]::SetColumn($cell, $i)
                [void]$rowGrid.Children.Add($cell)
            }
            $rowBorder = & $NewPageCard $rowGrid ([System.Windows.Thickness]::new(0, 0, 0, 2)) ([System.Windows.Thickness]::new(0))
            $rowBorder.CornerRadius = [System.Windows.CornerRadius]::new(0)
            [void]$table.Children.Add($rowBorder)
        }
        if ($rowCount -eq 0) {
            $empty = & $NewPageText "Nothing to show yet. Refresh the workspace or complete a scan to populate this view." 11.5 "SecondaryText"
            $empty.Margin = [System.Windows.Thickness]::new(12, 16, 12, 16)
            [void]$table.Children.Add($empty)
        }
        return $table
    }
    $NewPageShell = {
        param([string]$Title, [string]$Subtitle)
        $root = New-Object System.Windows.Controls.Grid
        [void]$root.RowDefinitions.Add((New-Object System.Windows.Controls.RowDefinition))
        $root.RowDefinitions[0].Height = [System.Windows.GridLength]::Auto
        $bodyRow = New-Object System.Windows.Controls.RowDefinition
        $bodyRow.Height = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
        [void]$root.RowDefinitions.Add($bodyRow)
        $footerRow = New-Object System.Windows.Controls.RowDefinition
        $footerRow.Height = [System.Windows.GridLength]::Auto
        [void]$root.RowDefinitions.Add($footerRow)

        $header = New-Object System.Windows.Controls.Grid
        $header.Margin = [System.Windows.Thickness]::new(0, 0, 0, 4)
        [void]$header.ColumnDefinitions.Add((New-Object System.Windows.Controls.ColumnDefinition))
        $header.ColumnDefinitions[0].Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
        $actionColumn = New-Object System.Windows.Controls.ColumnDefinition
        $actionColumn.Width = [System.Windows.GridLength]::Auto
        [void]$header.ColumnDefinitions.Add($actionColumn)
        $titleStack = New-Object System.Windows.Controls.StackPanel
        $titleText = & $NewPageText $Title 26 "PrimaryText" "SemiBold"
        $subtitleText = & $NewPageText $Subtitle 12 "SecondaryText"
        $subtitleText.Margin = [System.Windows.Thickness]::new(0, 5, 0, 0)
        [void]$titleStack.Children.Add($titleText)
        [void]$titleStack.Children.Add($subtitleText)
        [System.Windows.Controls.Grid]::SetColumn($titleStack, 0)
        [void]$header.Children.Add($titleStack)
        $actions = New-Object System.Windows.Controls.StackPanel
        $actions.Orientation = [System.Windows.Controls.Orientation]::Horizontal
        [System.Windows.Controls.Grid]::SetColumn($actions, 1)
        [void]$header.Children.Add($actions)
        [System.Windows.Controls.Grid]::SetRow($header, 0)
        [void]$root.Children.Add($header)

        $bodyScroll = New-Object System.Windows.Controls.ScrollViewer
        $bodyScroll.VerticalScrollBarVisibility = [System.Windows.Controls.ScrollBarVisibility]::Auto
        $bodyScroll.HorizontalScrollBarVisibility = [System.Windows.Controls.ScrollBarVisibility]::Disabled
        $bodyScroll.Margin = [System.Windows.Thickness]::new(0, 18, 0, 18)
        $body = New-Object System.Windows.Controls.StackPanel
        $bodyScroll.Content = $body
        [System.Windows.Controls.Grid]::SetRow($bodyScroll, 1)
        [void]$root.Children.Add($bodyScroll)

        $queueGrid = New-Object System.Windows.Controls.Grid
        [void]$queueGrid.ColumnDefinitions.Add((New-Object System.Windows.Controls.ColumnDefinition))
        $queueGrid.ColumnDefinitions[0].Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
        $queueActionColumn = New-Object System.Windows.Controls.ColumnDefinition
        $queueActionColumn.Width = [System.Windows.GridLength]::Auto
        [void]$queueGrid.ColumnDefinitions.Add($queueActionColumn)
        $queueStack = New-Object System.Windows.Controls.StackPanel
        [void]$queueStack.Children.Add((& $NewPageText "Review queue" 11.5 "AccentText" "SemiBold"))
        $queueCount = & $NewPageText "0 selected" 11 "SecondaryText"
        $queueCount.Margin = [System.Windows.Thickness]::new(0, 3, 0, 0)
        [void]$queueStack.Children.Add($queueCount)
        [System.Windows.Controls.Grid]::SetColumn($queueStack, 0)
        [void]$queueGrid.Children.Add($queueStack)
        $queueButton = & $NewPageButton "Run" "Open the reviewed run plan for the current selection."
        $queueButton.MinWidth = 88
        [System.Windows.Controls.Grid]::SetColumn($queueButton, 1)
        [void]$queueGrid.Children.Add($queueButton)
        $queueBorder = & $NewPageCard $queueGrid ([System.Windows.Thickness]::new(0)) ([System.Windows.Thickness]::new(12, 10, 12, 10))
        [System.Windows.Controls.Grid]::SetRow($queueBorder, 2)
        [void]$root.Children.Add($queueBorder)

        return [PSCustomObject]@{ Root = $root; Body = $body; Actions = $actions; QueueCount = $queueCount; QueueRunBtn = $queueButton }
    }
    $RegisterPage = {
        param([string]$Name, [object]$Page)
        $ui["PageViews"][$Name] = $Page.Root
        $ui["PageControls"][$Name] = $Page
    }

    # Profiles and reusable groups page
    $profilesPage = & $NewPageShell "Profiles" "Manage reusable installation profiles and package groups."
    $profilesGalleryBtn = & $NewPageButton "Profile gallery" "Browse hash-verified public profiles."
    $profilesImportBtn = & $NewPageButton "Import profile" "Import a local package group."
    $profilesNewBtn = & $NewPageButton "New profile" "Save the current selection as a reusable profile."
    [void]$profilesPage.Actions.Children.Add($profilesGalleryBtn)
    [void]$profilesPage.Actions.Children.Add($profilesImportBtn)
    [void]$profilesPage.Actions.Children.Add($profilesNewBtn)
    $profileMetrics = New-Object System.Windows.Controls.Primitives.UniformGrid
    $profileMetrics.Columns = 3
    $profileMetrics.Rows = 1
    $profilesBuiltInMetric = & $NewPageMetric "Starter groups" "0" "Curated sets ready to apply"
    $profilesSavedMetric = & $NewPageMetric "Saved profiles" "0" "Reusable groups stored locally"
    $profilesCatalogMetric = & $NewPageMetric "Catalog apps" "$($ui["TotalApps"])" "Available for review"
    [void]$profileMetrics.Children.Add($profilesBuiltInMetric.Card)
    [void]$profileMetrics.Children.Add($profilesSavedMetric.Card)
    [void]$profileMetrics.Children.Add($profilesCatalogMetric.Card)
    [void]$profilesPage.Body.Children.Add($profileMetrics)
    $profilesSection = New-Object System.Windows.Controls.StackPanel
    $profilesSection.Margin = [System.Windows.Thickness]::new(0, 18, 0, 0)
    [void]$profilesSection.Children.Add((& $NewPageText "Profiles and groups" 14 "PrimaryText" "SemiBold"))
    $profilesSectionSubtitle = & $NewPageText "Select a profile to review its package set before adding it to the run queue." 11.5 "SecondaryText"
    $profilesSectionSubtitle.Margin = [System.Windows.Thickness]::new(0, 4, 0, 10)
    [void]$profilesSection.Children.Add($profilesSectionSubtitle)
    $profilesTableHost = New-Object System.Windows.Controls.StackPanel
    $profilesTableHost.Tag = "ProfilesTableHost"
    [void]$profilesSection.Children.Add($profilesTableHost)
    [void]$profilesPage.Body.Children.Add((& $NewPageCard $profilesSection))
    $profilesInfo = New-Object System.Windows.Controls.StackPanel
    [void]$profilesInfo.Children.Add((& $NewPageText "Profile workflow" 13 "AccentText" "SemiBold"))
    foreach ($step in @(
        "1. Choose a starter or saved profile.",
        "2. Review every package and source.",
        "3. Add the approved set to the run queue."
    )) {
        $stepText = & $NewPageText $step 11.5 "SecondaryText"
        $stepText.Margin = [System.Windows.Thickness]::new(0, 8, 0, 0)
        [void]$profilesInfo.Children.Add($stepText)
    }
    $profilesInfoCard = & $NewPageCard $profilesInfo ([System.Windows.Thickness]::new(0, 18, 0, 0))
    [void]$profilesPage.Body.Children.Add($profilesInfoCard)
    $ui["PageControls"]["ProfilesTableHost"] = $profilesTableHost
    $ui["PageControls"]["ProfilesBuiltInValue"] = $profilesBuiltInMetric.Value
    $ui["PageControls"]["ProfilesSavedValue"] = $profilesSavedMetric.Value
    & $RegisterPage "Profiles" $profilesPage

    # Installed apps page
    $installedPage = & $NewPageShell "Installed" "View and manage apps detected on this device."
    $installedCatalogBtn = & $NewPageButton "Open catalog" "Return to the Explore page."
    $installedUpdatesBtn = & $NewPageButton "Review updates" "Review installed apps with available updates."
    $installedUninstallBtn = & $NewPageButton "Uninstall selected" "Review an uninstall plan for the ticked apps that are installed."
    [void]$installedPage.Actions.Children.Add($installedCatalogBtn)
    [void]$installedPage.Actions.Children.Add($installedUpdatesBtn)
    [void]$installedPage.Actions.Children.Add($installedUninstallBtn)
    $installedMetrics = New-Object System.Windows.Controls.Primitives.UniformGrid
    $installedMetrics.Columns = 4
    $installedMetrics.Rows = 1
    $installedTotalMetric = & $NewPageMetric "Installed apps" "0" "Catalog matches on this device"
    $installedUpdatesMetric = & $NewPageMetric "Updates available" "0" "Ready for a reviewed run"
    $installedSourcesMetric = & $NewPageMetric "Sources" "0" "Observed package sources"
    $installedSelectedMetric = & $NewPageMetric "Selected" "0" "Apps in the run queue"
    foreach ($metric in @($installedTotalMetric, $installedUpdatesMetric, $installedSourcesMetric, $installedSelectedMetric)) {
        [void]$installedMetrics.Children.Add($metric.Card)
    }
    [void]$installedPage.Body.Children.Add($installedMetrics)
    $installedSection = New-Object System.Windows.Controls.StackPanel
    $installedSection.Margin = [System.Windows.Thickness]::new(0, 18, 0, 0)
    [void]$installedSection.Children.Add((& $NewPageText "Installed catalog matches" 14 "PrimaryText" "SemiBold"))
    $installedSectionSubtitle = & $NewPageText "Only packages in the curated catalog appear here; source and version details remain visible for review." 11.5 "SecondaryText"
    $installedSectionSubtitle.Margin = [System.Windows.Thickness]::new(0, 4, 0, 10)
    [void]$installedSection.Children.Add($installedSectionSubtitle)
    $installedTableHost = New-Object System.Windows.Controls.StackPanel
    [void]$installedSection.Children.Add($installedTableHost)
    [void]$installedPage.Body.Children.Add((& $NewPageCard $installedSection))
    $ui["PageControls"]["InstalledTableHost"] = $installedTableHost
    $ui["PageControls"]["InstalledTotalValue"] = $installedTotalMetric.Value
    $ui["PageControls"]["InstalledUpdatesValue"] = $installedUpdatesMetric.Value
    $ui["PageControls"]["InstalledSourcesValue"] = $installedSourcesMetric.Value
    $ui["PageControls"]["InstalledSelectedValue"] = $installedSelectedMetric.Value
    & $RegisterPage "Installed" $installedPage

    # Updates page
    $updatesPage = & $NewPageShell "Updates" "Review and update installed apps without losing operator control."
    $updatesRunBtn = & $NewPageButton "Review updates" "Open the reviewed update run view."
    $updatesPolicyBtn = & $NewPageButton "Change policy" "Edit scheduled update checks and deferrals."
    [void]$updatesPage.Actions.Children.Add($updatesRunBtn)
    [void]$updatesPage.Actions.Children.Add($updatesPolicyBtn)
    $updatesMetrics = New-Object System.Windows.Controls.Primitives.UniformGrid
    $updatesMetrics.Columns = 4
    $updatesMetrics.Rows = 1
    $updatesAvailableMetric = & $NewPageMetric "Updates available" "0" "Packages with a newer version"
    $updatesCriticalMetric = & $NewPageMetric "Critical updates" "0" "Policy severity review"
    $updatesCurrentMetric = & $NewPageMetric "Up to date" "0" "Installed catalog matches"
    $updatesSelectedMetric = & $NewPageMetric "Selected" "0" "Apps in the run queue"
    foreach ($metric in @($updatesAvailableMetric, $updatesCriticalMetric, $updatesCurrentMetric, $updatesSelectedMetric)) {
        [void]$updatesMetrics.Children.Add($metric.Card)
    }
    [void]$updatesPage.Body.Children.Add($updatesMetrics)
    $updatesSection = New-Object System.Windows.Controls.StackPanel
    $updatesSection.Margin = [System.Windows.Thickness]::new(0, 18, 0, 0)
    [void]$updatesSection.Children.Add((& $NewPageText "Update review" 14 "PrimaryText" "SemiBold"))
    $updatesSectionSubtitle = & $NewPageText "Compare installed and available versions, then send only the approved rows to the reviewed run plan." 11.5 "SecondaryText"
    $updatesSectionSubtitle.Margin = [System.Windows.Thickness]::new(0, 4, 0, 10)
    [void]$updatesSection.Children.Add($updatesSectionSubtitle)
    $updatesTableHost = New-Object System.Windows.Controls.StackPanel
    [void]$updatesSection.Children.Add($updatesTableHost)
    [void]$updatesPage.Body.Children.Add((& $NewPageCard $updatesSection))
    $ui["PageControls"]["UpdatesTableHost"] = $updatesTableHost
    $ui["PageControls"]["UpdatesAvailableValue"] = $updatesAvailableMetric.Value
    $ui["PageControls"]["UpdatesCriticalValue"] = $updatesCriticalMetric.Value
    $ui["PageControls"]["UpdatesCurrentValue"] = $updatesCurrentMetric.Value
    $ui["PageControls"]["UpdatesSelectedValue"] = $updatesSelectedMetric.Value
    & $RegisterPage "Updates" $updatesPage

    # Trust and source policy page
    $policyPage = & $NewPageShell "Policy" "Configure trusted sources and update review behavior."
    $policySourceBtn = & $NewPageButton "Edit sources" "Edit the corporate source allowlist and private sources."
    $policyUpdateBtn = & $NewPageButton "Update policy" "Edit scheduled update checks and deferrals."
    [void]$policyPage.Actions.Children.Add($policySourceBtn)
    [void]$policyPage.Actions.Children.Add($policyUpdateBtn)
    $policyMetrics = New-Object System.Windows.Controls.Primitives.UniformGrid
    $policyMetrics.Columns = 3
    $policyMetrics.Rows = 1
    $policyTrustedMetric = & $NewPageMetric "Trusted sources" "0" "Allowed by the active policy"
    $policyPrivateMetric = & $NewPageMetric "Private sources" "0" "Managed or internal endpoints"
    $policyEnforcedMetric = & $NewPageMetric "Enforcement" "Off" "Packages are checked before runs"
    foreach ($metric in @($policyTrustedMetric, $policyPrivateMetric, $policyEnforcedMetric)) {
        [void]$policyMetrics.Children.Add($metric.Card)
    }
    [void]$policyPage.Body.Children.Add($policyMetrics)
    $policyGrid = New-Object System.Windows.Controls.Grid
    $policyGrid.Margin = [System.Windows.Thickness]::new(0, 18, 0, 0)
    [void]$policyGrid.ColumnDefinitions.Add((New-Object System.Windows.Controls.ColumnDefinition))
    $policyGrid.ColumnDefinitions[0].Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
    $policySummaryColumn = New-Object System.Windows.Controls.ColumnDefinition
    $policySummaryColumn.Width = [System.Windows.GridLength]::new(0.42, [System.Windows.GridUnitType]::Star)
    [void]$policyGrid.ColumnDefinitions.Add($policySummaryColumn)
    $policySourceSection = New-Object System.Windows.Controls.StackPanel
    [void]$policySourceSection.Children.Add((& $NewPageText "Sources" 14 "PrimaryText" "SemiBold"))
    $policySourceSubtitle = & $NewPageText "The source table mirrors the policy definitions used by preflight checks." 11.5 "SecondaryText"
    $policySourceSubtitle.Margin = [System.Windows.Thickness]::new(0, 4, 0, 10)
    [void]$policySourceSection.Children.Add($policySourceSubtitle)
    $policySourceTableHost = New-Object System.Windows.Controls.StackPanel
    [void]$policySourceSection.Children.Add($policySourceTableHost)
    $policySourceCard = & $NewPageCard $policySourceSection ([System.Windows.Thickness]::new(0, 0, 12, 0))
    [System.Windows.Controls.Grid]::SetColumn($policySourceCard, 0)
    [void]$policyGrid.Children.Add($policySourceCard)
    $policySummary = New-Object System.Windows.Controls.StackPanel
    [void]$policySummary.Children.Add((& $NewPageText "Policy summary" 14 "AccentText" "SemiBold"))
    $policySummaryText = & $NewPageText "Loading policy state..." 11.5 "SecondaryText"
    $policySummaryText.Margin = [System.Windows.Thickness]::new(0, 10, 0, 10)
    [void]$policySummary.Children.Add($policySummaryText)
    $policySummaryNote = & $NewPageText "Use the action buttons above to make changes. Every package operation re-checks the active policy before it runs." 11 "SecondaryText"
    [void]$policySummary.Children.Add($policySummaryNote)
    $policySummaryCard = & $NewPageCard $policySummary ([System.Windows.Thickness]::new(0))
    [System.Windows.Controls.Grid]::SetColumn($policySummaryCard, 1)
    [void]$policyGrid.Children.Add($policySummaryCard)
    [void]$policyPage.Body.Children.Add($policyGrid)
    $ui["PageControls"]["PolicySourceTableHost"] = $policySourceTableHost
    $ui["PageControls"]["PolicyTrustedValue"] = $policyTrustedMetric.Value
    $ui["PageControls"]["PolicyPrivateValue"] = $policyPrivateMetric.Value
    $ui["PageControls"]["PolicyEnforcedValue"] = $policyEnforcedMetric.Value
    $ui["PageControls"]["PolicySummaryText"] = $policySummaryText
    & $RegisterPage "Policy" $policyPage

    # Diagnostics page
    $diagnosticsPage = & $NewPageShell "Diagnostics" "Troubleshoot WinGet and package management with local evidence."
    $diagnosticsRunBtn = & $NewPageButton "Run health checks" "Refresh local client, source, and environment checks."
    $diagnosticsExportBtn = & $NewPageButton "Export diagnostics" "Write a redacted diagnostics ZIP for support."
    [void]$diagnosticsPage.Actions.Children.Add($diagnosticsRunBtn)
    [void]$diagnosticsPage.Actions.Children.Add($diagnosticsExportBtn)
    $diagnosticsHealth = New-Object System.Windows.Controls.Primitives.UniformGrid
    $diagnosticsHealth.Columns = 5
    $diagnosticsHealth.Rows = 1
    $diagWinGetMetric = & $NewPageMetric "WinGet" "Ready" "Client readiness"
    $diagSourceMetric = & $NewPageMetric "Sources" "Ready" "Configured sources"
    $diagNetworkMetric = & $NewPageMetric "Network" "Local" "No remote upload"
    $diagDiskMetric = & $NewPageMetric "Disk" "Ready" "Cache and logs"
    $diagPermissionMetric = & $NewPageMetric "Permissions" "User" "Current Windows context"
    foreach ($metric in @($diagWinGetMetric, $diagSourceMetric, $diagNetworkMetric, $diagDiskMetric, $diagPermissionMetric)) {
        [void]$diagnosticsHealth.Children.Add($metric.Card)
    }
    [void]$diagnosticsPage.Body.Children.Add($diagnosticsHealth)
    $diagnosticsGrid = New-Object System.Windows.Controls.Grid
    $diagnosticsGrid.Margin = [System.Windows.Thickness]::new(0, 18, 0, 0)
    [void]$diagnosticsGrid.ColumnDefinitions.Add((New-Object System.Windows.Controls.ColumnDefinition))
    $diagnosticsGrid.ColumnDefinitions[0].Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
    $diagnosticsToolsColumn = New-Object System.Windows.Controls.ColumnDefinition
    $diagnosticsToolsColumn.Width = [System.Windows.GridLength]::new(0.42, [System.Windows.GridUnitType]::Star)
    [void]$diagnosticsGrid.ColumnDefinitions.Add($diagnosticsToolsColumn)
    $diagnosticsRecent = New-Object System.Windows.Controls.StackPanel
    [void]$diagnosticsRecent.Children.Add((& $NewPageText "Recent activity" 14 "PrimaryText" "SemiBold"))
    $diagnosticsRecentSubtitle = & $NewPageText "Local activity and the latest run evidence are summarized here." 11.5 "SecondaryText"
    $diagnosticsRecentSubtitle.Margin = [System.Windows.Thickness]::new(0, 4, 0, 10)
    [void]$diagnosticsRecent.Children.Add($diagnosticsRecentSubtitle)
    $diagnosticsActivityHost = New-Object System.Windows.Controls.StackPanel
    [void]$diagnosticsRecent.Children.Add($diagnosticsActivityHost)
    $diagnosticsRecentCard = & $NewPageCard $diagnosticsRecent ([System.Windows.Thickness]::new(0, 0, 12, 0))
    [System.Windows.Controls.Grid]::SetColumn($diagnosticsRecentCard, 0)
    [void]$diagnosticsGrid.Children.Add($diagnosticsRecentCard)
    $diagnosticsTools = New-Object System.Windows.Controls.StackPanel
    [void]$diagnosticsTools.Children.Add((& $NewPageText "Tools" 14 "AccentText" "SemiBold"))
    foreach ($toolName in @("Open logs", "Export source report", "Reset WinGet cache")) {
        $toolButton = & $NewPageButton $toolName
        $toolButton.Margin = [System.Windows.Thickness]::new(0, 10, 0, 0)
        [void]$diagnosticsTools.Children.Add($toolButton)
    }
    $diagnosticsToolsCard = & $NewPageCard $diagnosticsTools ([System.Windows.Thickness]::new(0))
    [System.Windows.Controls.Grid]::SetColumn($diagnosticsToolsCard, 1)
    [void]$diagnosticsGrid.Children.Add($diagnosticsToolsCard)
    [void]$diagnosticsPage.Body.Children.Add($diagnosticsGrid)
    $ui["PageControls"]["DiagnosticsRunBtn"] = $diagnosticsRunBtn
    $ui["PageControls"]["DiagnosticsExportBtn"] = $diagnosticsExportBtn
    $ui["PageControls"]["DiagnosticsWinGetValue"] = $diagWinGetMetric.Value
    $ui["PageControls"]["DiagnosticsSourceValue"] = $diagSourceMetric.Value
    $ui["PageControls"]["DiagnosticsActivityHost"] = $diagnosticsActivityHost
    & $RegisterPage "Diagnostics" $diagnosticsPage

    # Settings page
    $settingsPage = & $NewPageShell "Settings" "Tune appearance, trust, and default run behavior for this workstation."
    $settingsThemeBtn = & $NewPageButton "Switch theme" "Switch between the dark and light workspace themes."
    [void]$settingsPage.Actions.Children.Add($settingsThemeBtn)
    $settingsGrid = New-Object System.Windows.Controls.Grid
    [void]$settingsGrid.ColumnDefinitions.Add((New-Object System.Windows.Controls.ColumnDefinition))
    $settingsGrid.ColumnDefinitions[0].Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
    $settingsRightColumn = New-Object System.Windows.Controls.ColumnDefinition
    $settingsRightColumn.Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
    [void]$settingsGrid.ColumnDefinitions.Add($settingsRightColumn)
    $appearanceStack = New-Object System.Windows.Controls.StackPanel
    [void]$appearanceStack.Children.Add((& $NewPageText "Appearance" 14 "PrimaryText" "SemiBold"))
    $settingsThemeText = & $NewPageText "Dark workspace" 12 "AccentText" "SemiBold"
    $settingsThemeText.Margin = [System.Windows.Thickness]::new(0, 10, 0, 0)
    [void]$appearanceStack.Children.Add($settingsThemeText)
    $appearanceDescription = & $NewPageText "Use the theme toggle in the header or this page action. The same navigation and page surfaces are available in both themes." 11.5 "SecondaryText"
    $appearanceDescription.Margin = [System.Windows.Thickness]::new(0, 6, 0, 0)
    [void]$appearanceStack.Children.Add($appearanceDescription)
    $appearanceCard = & $NewPageCard $appearanceStack ([System.Windows.Thickness]::new(0, 0, 12, 0))
    [System.Windows.Controls.Grid]::SetColumn($appearanceCard, 0)
    [void]$settingsGrid.Children.Add($appearanceCard)
    $privacyStack = New-Object System.Windows.Controls.StackPanel
    [void]$privacyStack.Children.Add((& $NewPageText "Trust and privacy" 14 "PrimaryText" "SemiBold"))
    $settingsIconCheck = New-Object System.Windows.Controls.CheckBox
    $settingsIconCheck.Content = "Do not download app icons"
    $settingsIconCheck.IsChecked = [bool]$PrivateIconModeCheck.IsChecked
    $settingsIconCheck.Margin = [System.Windows.Thickness]::new(0, 12, 0, 0)
    $settingsCorporateCheck = New-Object System.Windows.Controls.CheckBox
    $settingsCorporateCheck.Content = "Enforce trusted source policy"
    $settingsCorporateCheck.IsChecked = [bool]$CorporateModeCheck.IsChecked
    $settingsCorporateCheck.Margin = [System.Windows.Thickness]::new(0, 12, 0, 0)
    $settingsSilentCheck = New-Object System.Windows.Controls.CheckBox
    $settingsSilentCheck.Content = "Install silently when supported"
    $settingsSilentCheck.IsChecked = [bool]$SilentCheck.IsChecked
    $settingsSilentCheck.Margin = [System.Windows.Thickness]::new(0, 12, 0, 0)
    $settingsAgreementsCheck = New-Object System.Windows.Controls.CheckBox
    $settingsAgreementsCheck.Content = "Accept package and source agreements"
    $settingsAgreementsCheck.IsChecked = [bool]$AcceptCheck.IsChecked
    $settingsAgreementsCheck.Margin = [System.Windows.Thickness]::new(0, 12, 0, 0)
    $settingsShortcutCheck = New-Object System.Windows.Controls.CheckBox
    $settingsShortcutCheck.Content = "Remove new desktop shortcuts after the run"
    $settingsShortcutCheck.IsChecked = [bool]$RemoveShortcutsCheck.IsChecked
    $settingsShortcutCheck.Margin = [System.Windows.Thickness]::new(0, 12, 0, 0)
    $settingsShortcutCheck.ToolTip = $RemoveShortcutsCheck.ToolTip
    $settingsWatcherCheck = New-Object System.Windows.Controls.CheckBox
    $settingsWatcherCheck.Content = "Check my apps for updates every day"
    $settingsWatcherCheck.IsChecked = [bool]$ui["Settings"].UpdateWatcherEnabled
    $settingsWatcherCheck.Margin = [System.Windows.Thickness]::new(0, 12, 0, 0)
    $settingsWatcherCheck.ToolTip = "Adds a Windows scheduled task that runs at 9:00 AM, or at your next sign-in if the PC was off. It lists which catalog apps have updates, shows a notification, and saves the result under %APPDATA%\Wingetter\logs\update-checks. It never installs anything and skips metered networks. Turning this off removes the task."
    $settingsUpdateCheck = New-Object System.Windows.Controls.CheckBox
    $settingsUpdateCheck.Content = "Tell me when a newer Wingetter is out"
    $settingsUpdateCheck.IsChecked = [bool]$ui["Settings"].CheckForUpdates
    $settingsUpdateCheck.Margin = [System.Windows.Thickness]::new(0, 12, 0, 0)
    $settingsUpdateCheck.ToolTip = "Once a day at startup, Wingetter reads one small file from its GitHub repository and compares versions. Nothing is downloaded or installed."
    foreach ($check in @($settingsIconCheck, $settingsUpdateCheck, $settingsWatcherCheck, $settingsCorporateCheck, $settingsSilentCheck, $settingsAgreementsCheck, $settingsShortcutCheck)) {
        [void]$privacyStack.Children.Add($check)
    }
    $settingsStatusText = & $NewPageText "Changes are saved to the local Wingetter settings file." 10.5 "SecondaryText"
    $settingsStatusText.Margin = [System.Windows.Thickness]::new(0, 14, 0, 0)
    [void]$privacyStack.Children.Add($settingsStatusText)
    $privacyCard = & $NewPageCard $privacyStack ([System.Windows.Thickness]::new(0))
    [System.Windows.Controls.Grid]::SetColumn($privacyCard, 1)
    [void]$settingsGrid.Children.Add($privacyCard)
    [void]$settingsPage.Body.Children.Add($settingsGrid)
    $settingsInfo = New-Object System.Windows.Controls.StackPanel
    $settingsInfo.Margin = [System.Windows.Thickness]::new(0, 18, 0, 0)
    [void]$settingsInfo.Children.Add((& $NewPageText "Local state" 14 "PrimaryText" "SemiBold"))
    [void]$settingsInfo.Children.Add((& $NewPageText "Settings, policies, logs, caches, and reports remain on this workstation unless you explicitly export a file or diagnostics bundle." 11.5 "SecondaryText"))
    $settingsInfo.Children[1].Margin = [System.Windows.Thickness]::new(0, 5, 0, 0)
    [void]$settingsPage.Body.Children.Add((& $NewPageCard $settingsInfo))
    $ui["PageControls"]["SettingsThemeBtn"] = $settingsThemeBtn
    $ui["PageControls"]["SettingsThemeText"] = $settingsThemeText
    $ui["PageControls"]["SettingsIconCheck"] = $settingsIconCheck
    $ui["PageControls"]["SettingsCorporateCheck"] = $settingsCorporateCheck
    $ui["PageControls"]["SettingsSilentCheck"] = $settingsSilentCheck
    $ui["PageControls"]["SettingsAgreementsCheck"] = $settingsAgreementsCheck
    $ui["PageControls"]["SettingsShortcutCheck"] = $settingsShortcutCheck
    $ui["PageControls"]["SettingsWatcherCheck"] = $settingsWatcherCheck
    $ui["PageControls"]["SettingsStatusText"] = $settingsStatusText
    & $RegisterPage "Settings" $settingsPage

    # About page
    $aboutPage = & $NewPageShell "About" "A reviewed, local-first cockpit for curated Windows setup."
    $aboutContent = New-Object System.Windows.Controls.StackPanel
    $aboutBrand = New-Object System.Windows.Controls.StackPanel
    $aboutMark = New-Object System.Windows.Controls.Border
    $aboutMark.Width = 58; $aboutMark.Height = 58; $aboutMark.CornerRadius = [System.Windows.CornerRadius]::new(14)
    & $SetPageResource $aboutMark ([System.Windows.Controls.Border]::BackgroundProperty) "AccentText"
    $aboutMarkText = & $NewPageText "W" 30 "PrimaryText" "Bold"
    $aboutMarkText.Foreground = [System.Windows.Media.Brushes]::White
    $aboutMarkText.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Center
    $aboutMarkText.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
    $aboutMark.Child = $aboutMarkText
    [void]$aboutBrand.Children.Add($aboutMark)
    $aboutTitle = & $NewPageText "Wingetter" 24 "PrimaryText" "SemiBold"
    $aboutTitle.Margin = [System.Windows.Thickness]::new(0, 14, 0, 0)
    [void]$aboutBrand.Children.Add($aboutTitle)
    [void]$aboutBrand.Children.Add((& $NewPageText "Version v$Script:WingetterVersion" 12 "AccentText" "SemiBold"))
    $aboutCatalogChecked = & $NewPageText (Get-WingetterCatalogCheckedText) 11.5 "SecondaryText"
    $aboutCatalogChecked.Margin = [System.Windows.Thickness]::new(0, 4, 0, 0)
    [void]$aboutBrand.Children.Add($aboutCatalogChecked)
    $ui["PageControls"]["AboutCatalogCheckedText"] = $aboutCatalogChecked
    $aboutDescription = & $NewPageText "Curated WinGet discovery, reviewed install and update plans, reusable profiles, source policy, offline cache, diagnostics, and exportable local evidence." 12 "SecondaryText"
    $aboutDescription.Margin = [System.Windows.Thickness]::new(0, 12, 0, 0)
    [void]$aboutBrand.Children.Add($aboutDescription)
    [void]$aboutContent.Children.Add((& $NewPageCard $aboutBrand))
    $aboutMetrics = New-Object System.Windows.Controls.Primitives.UniformGrid
    $aboutMetrics.Columns = 3; $aboutMetrics.Rows = 1
    $aboutCatalogMetric = & $NewPageMetric "Catalog" "$($ui["TotalApps"])" "Curated applications"
    $aboutCategoryMetric = & $NewPageMetric "Categories" "$($Script:SoftwareDatabase.Keys.Count)" "Browseable collections"
    $aboutGroupMetric = & $NewPageMetric "Starter groups" "$($ui["BuiltInGroups"].Count)" "Reusable package sets"
    foreach ($metric in @($aboutCatalogMetric, $aboutCategoryMetric, $aboutGroupMetric)) { [void]$aboutMetrics.Children.Add($metric.Card) }
    $aboutMetrics.Margin = [System.Windows.Thickness]::new(0, 18, 0, 0)
    [void]$aboutContent.Children.Add($aboutMetrics)
    $aboutTrust = New-Object System.Windows.Controls.StackPanel
    $aboutTrust.Margin = [System.Windows.Thickness]::new(0, 18, 0, 0)
    [void]$aboutTrust.Children.Add((& $NewPageText "Design principles" 14 "PrimaryText" "SemiBold"))
    foreach ($principle in @(
        "Review before write: package operations are planned and visible before execution.",
        "Local by default: settings, logs, caches, and reports stay on the workstation.",
        "Evidence first: source policy, diagnostics, hashes, and export formats stay inspectable."
    )) {
        $principleText = & $NewPageText $principle 11.5 "SecondaryText"
        $principleText.Margin = [System.Windows.Thickness]::new(0, 8, 0, 0)
        [void]$aboutTrust.Children.Add($principleText)
    }
    [void]$aboutContent.Children.Add((& $NewPageCard $aboutTrust))
    [void]$aboutPage.Body.Children.Add($aboutContent)
    & $RegisterPage "About" $aboutPage
    $InvokeWorkspaceButton = {
        param([object]$Button)
        if ($Button) {
            $clickArgs = [System.Windows.RoutedEventArgs]::new([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)
            $Button.RaiseEvent($clickArgs)
        }
    }
    $RefreshWorkspacePages = {
        # Profiles table
        $profileRows = New-Object System.Collections.ArrayList
        foreach ($groupName in @($ui["BuiltInGroups"].Keys)) {
            [void]$profileRows.Add(@($groupName, "Starter group", "$(@($ui["BuiltInGroups"][$groupName]).Count) apps", "Ready"))
        }
        $savedGroups = $null
        try { $savedGroups = Get-SavedGroups } catch { $savedGroups = $null }
        $savedCount = 0
        if ($savedGroups) {
            foreach ($property in @($savedGroups.PSObject.Properties)) {
                $savedCount++
                $savedEntries = @()
                try { $savedEntries = @(Get-WingetterGroupRecordPackageIds -GroupRecord $property.Value) } catch {}
                [void]$profileRows.Add(@([string]$property.Name, "Saved profile", "$($savedEntries.Count) apps", "Local"))
            }
        }
        $profilesTableHost = $ui["PageControls"]["ProfilesTableHost"]
        $profilesTableHost.Children.Clear()
        [void]$profilesTableHost.Children.Add((& $NewPageTable @("Profile name", "Type", "Packages", "State") $profileRows.ToArray()))
        $ui["PageControls"]["ProfilesBuiltInValue"].Text = "$($ui["BuiltInGroups"].Count)"
        $ui["PageControls"]["ProfilesSavedValue"].Text = "$savedCount"

        # Installed and update tables
        $installedRecords = @($ui["InstalledIds"].Values | Sort-Object @{ Expression = { [string]$_.Name } })
        $updateRecords = @($installedRecords | Where-Object { [bool]$_.IsUpdateAvailable })
        $sourceNames = @($installedRecords | ForEach-Object { [string]$_.Source } | Where-Object { $_ } | Sort-Object -Unique)
        $installedRows = foreach ($record in $installedRecords) {
            $name = if ($record.Name) { [string]$record.Name } else { [string]$record.PackageId }
            $status = if ([bool]$record.IsUpdateAvailable) { "Update available" } else { "Up to date" }
            @($name, [string]$record.PackageId, [string]$record.InstalledVersion, [string]$record.Source, $status)
        }
        $updateRows = foreach ($record in $updateRecords) {
            $name = if ($record.Name) { [string]$record.Name } else { [string]$record.PackageId }
            @($name, [string]$record.InstalledVersion, [string]$record.AvailableVersion, [string]$record.Source, "Review")
        }
        $ui["PageControls"]["InstalledTableHost"].Children.Clear()
        [void]$ui["PageControls"]["InstalledTableHost"].Children.Add((& $NewPageTable @("Name", "Package ID", "Installed", "Source", "Status") $installedRows))
        $ui["PageControls"]["UpdatesTableHost"].Children.Clear()
        [void]$ui["PageControls"]["UpdatesTableHost"].Children.Add((& $NewPageTable @("Name", "Installed", "New version", "Source", "Action") $updateRows))
        $ui["PageControls"]["InstalledTotalValue"].Text = "$($installedRecords.Count)"
        $ui["PageControls"]["InstalledUpdatesValue"].Text = "$($updateRecords.Count)"
        $ui["PageControls"]["InstalledSourcesValue"].Text = "$($sourceNames.Count)"
        $ui["PageControls"]["InstalledSelectedValue"].Text = "$($SelectedCount.Text)"
        $ui["PageControls"]["UpdatesAvailableValue"].Text = "$($updateRecords.Count)"
        $ui["PageControls"]["UpdatesCriticalValue"].Text = "0"
        $ui["PageControls"]["UpdatesCurrentValue"].Text = "$([math]::Max(0, $installedRecords.Count - $updateRecords.Count))"
        $ui["PageControls"]["UpdatesSelectedValue"].Text = "$($SelectedCount.Text)"

        # Source and update policy summary
        $sourceDefinitions = @()
        try { $sourceDefinitions = @(Get-WingetterSourcePolicyDefinitions -Policy $ui["SourcePolicy"]) } catch {}
        $privateCount = @($ui["SourcePolicy"].PrivateSources).Count
        $ui["PageControls"]["PolicySourceTableHost"].Children.Clear()
        $policyRows = foreach ($source in $sourceDefinitions) {
            $sourceTypeValue = Get-WingetterObjectPropertyValue -InputObject $source -PropertyName "Type"
            $trustedValue = Get-WingetterObjectPropertyValue -InputObject $source -PropertyName "Trusted"
            $enabledValue = Get-WingetterObjectPropertyValue -InputObject $source -PropertyName "Enabled"
            $sourceType = if ($sourceTypeValue) { [string]$sourceTypeValue } else { "Configured" }
            $trust = if ($trustedValue -eq $false) { "Limited" } else { "Trusted" }
            $state = if ($enabledValue -eq $false) { "Disabled" } else { "Enabled" }
            @([string]$source.Name, $sourceType, $trust, $state)
        }
        [void]$ui["PageControls"]["PolicySourceTableHost"].Children.Add((& $NewPageTable @("Source name", "Type", "Trust", "State") $policyRows))
        $ui["PageControls"]["PolicyTrustedValue"].Text = "$($sourceDefinitions.Count)"
        $ui["PageControls"]["PolicyPrivateValue"].Text = "$privateCount"
        $ui["PageControls"]["PolicyEnforcedValue"].Text = if ([bool]$ui["SourcePolicy"].CorporateMode) { "On" } else { "Off" }
        try {
            $updatePolicy = Get-WingetterUpdatePolicy
            $ui["PageControls"]["PolicySummaryText"].Text = "Enforcement: $($ui["PageControls"]["PolicyEnforcedValue"].Text)`nMax deferrals: $($updatePolicy.MaxDeferrals)`nMaintenance windows: $(@($updatePolicy.MaintenanceWindows).Count)"
        } catch {
            $ui["PageControls"]["PolicySummaryText"].Text = "Policy state is unavailable until the local policy file can be read."
        }

        # Diagnostics activity
        $ui["PageControls"]["DiagnosticsActivityHost"].Children.Clear()
        $activityRows = @()
        if ($ui["LastRunReport"]) {
            $activityRows += @(@("Last package run", "Completed", [string]$ui["LastRunReport"].Path))
        } else {
            $activityRows += @(@("Workspace startup", "Ready", "No package run recorded yet"))
        }
        $scanState = if ($installedRecords.Count -gt 0) { "Completed" } else { "Waiting" }
        $activityRows += @(@("Installed scan", $scanState, "$($installedRecords.Count) catalog matches"))
        [void]$ui["PageControls"]["DiagnosticsActivityHost"].Children.Add((& $NewPageTable @("Activity", "State", "Detail") $activityRows))
        $readinessText = [string]$WinGetStatus.Text
        if ([string]::IsNullOrWhiteSpace($readinessText)) { $readinessText = "Checking" }
        $ui["PageControls"]["DiagnosticsWinGetValue"].Text = $readinessText
        $ui["PageControls"]["DiagnosticsSourceValue"].Text = if ($sourceDefinitions.Count -gt 0) { "Ready" } else { "Review" }
    }
    $ShowWorkspacePage = {
        param([string]$Name)
        if ($Name -ne "Explore" -and !$ui["PageViews"].ContainsKey($Name)) { return }
        if ($ui["IsUpdateMode"]) { & $ExitUpdateView }
        if ($Name -eq "Explore") {
            $UtilityPageHost.Visibility = [System.Windows.Visibility]::Collapsed
            $ui["ActivePage"] = "Explore"
            $ui["PageControls"].Remove("QueueCount")
            $ui["PageControls"].Remove("QueueRunBtn")
            & $ApplyTheme
            return
        }
        $UtilityPageContent.Children.Clear()
        [void]$UtilityPageContent.Children.Add($ui["PageViews"][$Name])
        $UtilityPageHost.Visibility = [System.Windows.Visibility]::Visible
        $ui["ActivePage"] = $Name
        $page = $ui["PageControls"][$Name]
        $ui["PageControls"]["QueueCount"] = $page.QueueCount
        $ui["PageControls"]["QueueRunBtn"] = $page.QueueRunBtn
        & $RefreshWorkspacePages
        & $ApplyTheme
        & $UpdateSelectedCount
    }
    $NavExploreBtn.Tag = "Explore"
    $NavInstalledBtn.Tag = "Installed"
    $NavUpdatesBtn.Tag = "Updates"
    $NavProfilesBtn.Tag = "Profiles"
    $NavPolicyBtn.Tag = "Policy"
    $NavDiagnosticsBtn.Tag = "Diagnostics"
    $NavSettingsBtn.Tag = "Settings"
    $NavAboutBtn.Tag = "About"
    foreach ($navEntry in @(
        @{ Button = $NavExploreBtn; Page = "Explore" },
        @{ Button = $NavInstalledBtn; Page = "Installed" },
        @{ Button = $NavUpdatesBtn; Page = "Updates" },
        @{ Button = $NavProfilesBtn; Page = "Profiles" },
        @{ Button = $NavPolicyBtn; Page = "Policy" },
        @{ Button = $NavDiagnosticsBtn; Page = "Diagnostics" },
        @{ Button = $NavSettingsBtn; Page = "Settings" },
        @{ Button = $NavAboutBtn; Page = "About" }
    )) {
        $navPage = [string]$navEntry.Page
        $navEntry.Button.Add_Click({ & $ShowWorkspacePage $navPage }.GetNewClosure())
    }

    $profilesGalleryBtn.Add_Click({ & $InvokeWorkspaceButton $GalleryBtn }.GetNewClosure())
    $profilesImportBtn.Add_Click({ & $InvokeWorkspaceButton $ImportBtn }.GetNewClosure())
    $profilesNewBtn.Add_Click({ & $InvokeWorkspaceButton $SaveGroupBtn }.GetNewClosure())
    $installedCatalogBtn.Add_Click({ & $ShowWorkspacePage "Explore" }.GetNewClosure())
    $installedUpdatesBtn.Add_Click({ & $ShowWorkspacePage "Updates" }.GetNewClosure())
    $installedUninstallBtn.Add_Click({
        try { & $UninstallSelectedClick } catch { $ProgressText.Text = "Could not start the uninstall review: $($_.Exception.Message)" }
    }.GetNewClosure())
    $updatesPolicyBtn.Add_Click({ & $InvokeWorkspaceButton $UpdatePolicyBtn }.GetNewClosure())
    $updatesRunBtn.Add_Click({
        if ($ui["InstalledIds"].Count -eq 0) { return }
        & $ShowWorkspacePage "Explore"
        $ui["UpdateOnlyMode"] = $true
        $ui["ActivePage"] = "Updates"
        & $EnterUpdateView
        & $ApplyTheme
    }.GetNewClosure())
    $policySourceBtn.Add_Click({ & $InvokeWorkspaceButton $EditSourcePolicyBtn; & $RefreshWorkspacePages }.GetNewClosure())
    $policyUpdateBtn.Add_Click({ & $InvokeWorkspaceButton $UpdatePolicyBtn; & $RefreshWorkspacePages }.GetNewClosure())
    $diagnosticsExportBtn.Add_Click({ & $InvokeWorkspaceButton $DiagnosticsBtn }.GetNewClosure())
    $diagnosticsRunBtn.Add_Click({
        try {
            $readiness = Get-WinGetClientReadiness
            if ($readiness -and $readiness.Summary) { $ui["PageControls"]["DiagnosticsWinGetValue"].Text = [string]$readiness.Summary }
            $ui["PageControls"]["SettingsStatusText"].Text = "Health checks refreshed at $((Get-Date).ToString('HH:mm'))."
        } catch {
            $ui["PageControls"]["SettingsStatusText"].Text = "Health checks could not complete: $($_.Exception.Message)"
        }
        & $RefreshWorkspacePages
    }.GetNewClosure())
    $settingsThemeBtn.Add_Click({ & $InvokeWorkspaceButton $ModeBtn; $ui["PageControls"]["SettingsThemeText"].Text = if ($ui["IsDark"]) { "Dark workspace" } else { "Light workspace" } }.GetNewClosure())
    $settingsIconCheck.Add_Click({ $PrivateIconModeCheck.IsChecked = $settingsIconCheck.IsChecked; & $InvokeWorkspaceButton $PrivateIconModeCheck }.GetNewClosure())
    $settingsUpdateCheck.Add_Click({
        try {
            $ui["Settings"] = Set-WingetterCheckForUpdates -Enabled ([bool]$settingsUpdateCheck.IsChecked)
            if (-not [bool]$settingsUpdateCheck.IsChecked) { & $ShowUpdateNotice $null }
        } catch {
            $ProgressText.Text = "Could not save the update notice setting: $($_.Exception.Message)"
        }
    }.GetNewClosure())
    $settingsCorporateCheck.Add_Click({ $CorporateModeCheck.IsChecked = $settingsCorporateCheck.IsChecked; & $InvokeWorkspaceButton $CorporateModeCheck; & $RefreshWorkspacePages }.GetNewClosure())
    $settingsSilentCheck.Add_Click({ $SilentCheck.IsChecked = $settingsSilentCheck.IsChecked }.GetNewClosure())
    $settingsAgreementsCheck.Add_Click({ $AcceptCheck.IsChecked = $settingsAgreementsCheck.IsChecked }.GetNewClosure())
    $settingsShortcutCheck.Add_Click({ $RemoveShortcutsCheck.IsChecked = $settingsShortcutCheck.IsChecked; & $InvokeWorkspaceButton $RemoveShortcutsCheck }.GetNewClosure())
    $settingsWatcherCheck.Add_Click({
        $wantWatcher = [bool]$settingsWatcherCheck.IsChecked
        try {
            if ($wantWatcher) {
                $launch = Get-WingetterUpdateWatcherLaunch -ExePath (Get-WingetterRunningExePath) -ModuleDirectory (Get-WingetterUiModuleDirectory)
                $ui["Settings"] = Enable-WingetterUpdateWatcher -Launch $launch
                $ui["PageControls"]["SettingsStatusText"].Text = "Daily update check scheduled for 9:00 AM. Results are saved under %APPDATA%\Wingetter\logs\update-checks."
            } else {
                $ui["Settings"] = Disable-WingetterUpdateWatcher
                $ui["PageControls"]["SettingsStatusText"].Text = "Daily update check turned off and its scheduled task removed."
            }
        } catch {
            $settingsWatcherCheck.IsChecked = -not $wantWatcher
            $ui["PageControls"]["SettingsStatusText"].Text = "Could not change the daily update check: $($_.Exception.Message)"
            Write-WingetterScheduledUpdateCheckError -Message "Turning the daily check $(if ($wantWatcher) { 'on' } else { 'off' }) failed: $($_.Exception.Message)"
        }
    }.GetNewClosure())
    # Old run log folders beyond the keep count go once the window is idle.
    [void]$Window.Dispatcher.BeginInvoke([System.Action]{
        try {
            $null = Remove-OldWingetterRunLogs -Keep ([int]$ui["Settings"].RunLogKeepCount) -ProtectPaths @([string]$ui["LastRunLogDir"])
        } catch {
            $ProgressText.Text = "Couldn't remove old run logs: $($_.Exception.Message)"
        }
    }.GetNewClosure(), [System.Windows.Threading.DispatcherPriority]::ApplicationIdle)

    # While the daily check is on, keep its copied modules current and follow
    # Wingetter.exe if it moved. The task is only registered again when its
    # command changed.
    if (-not $SmokeTest -and [bool]$ui["Settings"].UpdateWatcherEnabled) {
        [void]$Window.Dispatcher.BeginInvoke([System.Action]{
            try {
                $launch = Get-WingetterUpdateWatcherLaunch -ExePath (Get-WingetterRunningExePath) -ModuleDirectory (Get-WingetterUiModuleDirectory)
                if ((Get-WingetterUpdateWatcherCommandText -Launch $launch) -ne [string]$ui["Settings"].UpdateWatcherCommand) {
                    $ui["Settings"] = Enable-WingetterUpdateWatcher -Launch $launch
                }
            } catch {
                Write-WingetterScheduledUpdateCheckError -Message "Could not refresh the daily check at startup: $($_.Exception.Message)"
            }
        }.GetNewClosure(), [System.Windows.Threading.DispatcherPriority]::ApplicationIdle)
    }
    foreach ($pageName in @("Profiles", "Installed", "Updates", "Policy", "Diagnostics", "Settings", "About")) {
        $page = $ui["PageControls"][$pageName]
        $page.QueueRunBtn.Add_Click({
            if ($InstallBtn.IsEnabled) {
                & $ShowWorkspacePage "Explore"
                & $InvokeWorkspaceButton $InstallBtn
            }
        }.GetNewClosure())
    }
    & $RefreshWorkspacePages
    & $ApplyTheme
    $UpdateAllBtn.Add_Click({
        if ($ui["IsUpdateMode"]) {
            & $ExitUpdateView
            return
        }
        if ($ui["InstalledIds"].Count -eq 0) {
            [System.Windows.MessageBox]::Show("Wingetter has not detected any installed apps from its catalog yet. Please wait for the background scan to finish and try again.", "Updates Not Ready", "OK", "Information")
            return
        }
        & $EnterUpdateView
    }.GetNewClosure())

    & $ApplyTheme
    & $UpdateSelectedCount
    & $UpdateCardLayout
    & $ApplyFilter

    $AddSmokeFailure = {
        param([string]$Message)
        if (![string]::IsNullOrWhiteSpace($Message)) {
            [void]$ui["SmokeFailures"].Add($Message)
        }
    }

    $SaveSmokeScreenshot = {
        param(
            [string]$Name,
            [System.Windows.FrameworkElement]$Element = $Window
        )

        if (-not $SmokeTest) { return }
        if ([string]::IsNullOrWhiteSpace($ui["SmokeOutputPath"])) {
            $ui["SmokeOutputPath"] = (Join-Path ([System.IO.Path]::GetTempPath()) "WingetterUiSmoke")
        }
        New-Item -ItemType Directory -Path $ui["SmokeOutputPath"] -Force | Out-Null
        $safeName = ($Name -replace '[^\w\.-]', '_')
        if (!$safeName.EndsWith(".png", [System.StringComparison]::OrdinalIgnoreCase)) {
            $safeName = "$safeName.png"
        }
        $path = Join-Path $ui["SmokeOutputPath"] $safeName

        $Element.UpdateLayout()
        $width = [int][math]::Max(1, [math]::Ceiling($Element.ActualWidth))
        $height = [int][math]::Max(1, [math]::Ceiling($Element.ActualHeight))
        if ($width -lt 100 -or $height -lt 100) {
            & $AddSmokeFailure "Screenshot target '$Name' rendered at ${width}x${height}."
            return
        }

        $bitmap = [System.Windows.Media.Imaging.RenderTargetBitmap]::new(
            $width,
            $height,
            96,
            96,
            [System.Windows.Media.PixelFormats]::Pbgra32
        )
        $bitmap.Render($Element)
        $encoder = [System.Windows.Media.Imaging.PngBitmapEncoder]::new()
        $encoder.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
        $stream = [System.IO.File]::Create($path)
        try {
            $encoder.Save($stream)
        } finally {
            $stream.Dispose()
        }
        [void]$ui["SmokeScreenshots"].Add($path)
    }

    $AssertSmokeAccessibleName = {
        param(
            [string]$Name,
            [System.Windows.Controls.Control]$Control
        )

        if ($null -eq $Control) {
            & $AddSmokeFailure "Smoke control '$Name' was not found."
            return
        }

        $automationName = [System.Windows.Automation.AutomationProperties]::GetName($Control)
        $text = ""
        if ($Control.PSObject.Properties["Content"]) {
            $text = [string]$Control.Content
        } elseif ($Control.PSObject.Properties["Text"]) {
            $text = [string]$Control.Text
        }
        $toolTip = ""
        try { $toolTip = [string]$Control.ToolTip } catch {}

        if ([string]::IsNullOrWhiteSpace($automationName) -and
            [string]::IsNullOrWhiteSpace($text) -and
            [string]::IsNullOrWhiteSpace($toolTip)) {
            & $AddSmokeFailure "Smoke control '$Name' has no screen-reader label source."
        }
    }

    $GetSmokeBounds = {
        param([System.Windows.FrameworkElement]$Element)

        if ($null -eq $Element -or $null -eq $ui["Window"]) { return $null }
        if ($Element.Visibility -ne [System.Windows.Visibility]::Visible) { return $null }
        if ($Element.ActualWidth -le 0 -or $Element.ActualHeight -le 0) { return $null }
        try {
            $transform = $Element.TransformToAncestor($ui["Window"])
            return $transform.TransformBounds([System.Windows.Rect]::new(0, 0, $Element.ActualWidth, $Element.ActualHeight))
        } catch {
            return $null
        }
    }

    $AssertSmokeBounds = {
        param(
            [string]$Name,
            [System.Windows.FrameworkElement]$Element
        )

        $bounds = & $GetSmokeBounds $Element
        if ($null -eq $bounds) {
            & $AddSmokeFailure "Smoke control '$Name' did not produce visible bounds."
            return
        }
        if ($bounds.Width -lt 10 -or $bounds.Height -lt 10) {
            & $AddSmokeFailure "Smoke control '$Name' rendered too small ($([math]::Round($bounds.Width))x$([math]::Round($bounds.Height)))."
            return
        }
        $windowWidth = [math]::Max(1, $ui["Window"].ActualWidth)
        $windowHeight = [math]::Max(1, $ui["Window"].ActualHeight)
        if ($bounds.Right -gt ($windowWidth + 2) -or $bounds.Bottom -gt ($windowHeight + 2) -or $bounds.Left -lt -2 -or $bounds.Top -lt -2) {
            & $AddSmokeFailure "Smoke control '$Name' rendered outside the window bounds."
        }
    }

    $AssertSmokeNoOverlap = {
        param([object[]]$NamedControls)

        $visibleRects = [System.Collections.ArrayList]::new()
        foreach ($entry in @($NamedControls)) {
            $bounds = & $GetSmokeBounds $entry.Control
            if ($null -ne $bounds) {
                [void]$visibleRects.Add([PSCustomObject]@{ Name = [string]$entry.Name; Rect = $bounds })
            }
        }
        for ($i = 0; $i -lt $visibleRects.Count; $i++) {
            for ($j = $i + 1; $j -lt $visibleRects.Count; $j++) {
                $intersection = [System.Windows.Rect]::Intersect($visibleRects[$i].Rect, $visibleRects[$j].Rect)
                if (!$intersection.IsEmpty -and $intersection.Width -gt 2 -and $intersection.Height -gt 2) {
                    & $AddSmokeFailure "Smoke controls '$($visibleRects[$i].Name)' and '$($visibleRects[$j].Name)' overlap."
                }
            }
        }
    }

    $ClickSmokeButton = {
        param([System.Windows.Controls.Button]$Button)
        if ($null -eq $Button) {
            & $AddSmokeFailure "Smoke tried to click a missing button."
            return
        }
        $clickArgs = [System.Windows.RoutedEventArgs]::new([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent)
        $Button.RaiseEvent($clickArgs)
    }

    $AddSmokeInstalledFixtures = {
        $fixtureApps = [System.Collections.ArrayList]::new()
        foreach ($category in $Script:SoftwareDatabase.Keys) {
            foreach ($app in @($Script:SoftwareDatabase[$category])) {
                if ($fixtureApps.Count -lt 3) {
                    [void]$fixtureApps.Add($app)
                }
            }
            if ($fixtureApps.Count -ge 3) { break }
        }

        $fixtureIds = @{}
        foreach ($app in @($fixtureApps)) {
            $sourceName = Get-WingetterPackageCatalogSourceName -App $app -DefaultSource $ui["PackageSource"].Name
            $ui["InstalledIds"][[string]$app.WingetId] = [PSCustomObject]@{
                PackageId         = [string]$app.WingetId
                Name              = [string]$app.Name
                Source            = $sourceName
                SourceName        = $sourceName
                Scope             = "User"
                InstalledVersion  = "1.0.0"
                AvailableVersion  = "1.0.1"
                IsUpdateAvailable = $true
            }
            $fixtureIds[[string]$app.WingetId] = $true
        }

        $appIndex = 0
        $themeName = if ($ui["IsDark"]) { "Dark" } else { "Light" }
        $theme = $ui["Themes"][$themeName]
        $brush = [System.Windows.Media.BrushConverter]::new()
        foreach ($category in $Script:SoftwareDatabase.Keys) {
            foreach ($app in @($Script:SoftwareDatabase[$category])) {
                if ($fixtureIds.ContainsKey([string]$app.WingetId)) {
                    try {
                        $ui["Elements"]["InstalledDots"][$appIndex].Visibility = [System.Windows.Visibility]::Visible
                        $ui["Elements"]["AppLabels"][$appIndex].Foreground = $brush.ConvertFromString($theme["AppSubtleText"])
                        $ui["Elements"]["AppBorders"][$appIndex].Opacity = 0.55
                    } catch {}
                }
                $appIndex++
            }
        }
        & $ApplyFilter
    }

    $AssertSmokeBaseline = {
        foreach ($entry in @(
            @{ Name = "ModeBtn"; Control = $ModeBtn },
            @{ Name = "SearchBox"; Control = $SearchBox },
            @{ Name = "GalleryBtn"; Control = $GalleryBtn },
            @{ Name = "UpdateAllBtn"; Control = $UpdateAllBtn },
            @{ Name = "InstallBtn"; Control = $InstallBtn },
            @{ Name = "GroupCombo"; Control = $GroupCombo }
        )) {
            & $AssertSmokeAccessibleName $entry.Name $entry.Control
            & $AssertSmokeBounds $entry.Name $entry.Control
        }
        & $AssertSmokeNoOverlap @(
            @{ Name = "ModeBtn"; Control = $ModeBtn },
            @{ Name = "GalleryBtn"; Control = $GalleryBtn },
            @{ Name = "UpdateAllBtn"; Control = $UpdateAllBtn },
            @{ Name = "InstallBtn"; Control = $InstallBtn },
            @{ Name = "SearchBox"; Control = $SearchBox }
        )
    }

    $StartSmokeScenario = {
        if (-not $SmokeTest) { return $null }

        New-Item -ItemType Directory -Path $ui["SmokeOutputPath"] -Force | Out-Null
        $ui["SmokeScenarioState"] = @{ Step = 0; Detail = "starting"; GalleryOpened = $false }
        $ui["SmokeControls"] = @{
            ModeBtn          = $ModeBtn
            SearchBox        = $SearchBox
            GalleryBtn       = $GalleryBtn
            UpdateAllBtn     = $UpdateAllBtn
            InstallBtn       = $InstallBtn
            GroupCombo       = $GroupCombo
            EmptyStateBorder = $EmptyStateBorder
        }
        $Script:WingetterUiSmokeState = $ui
        $timer = New-Object System.Windows.Threading.DispatcherTimer
        $timer.Interval = [TimeSpan]::FromMilliseconds(250)
        $ui["SmokeTimer"] = $timer
        $timer.Add_Tick({
            param($tickSender, $tickArgs)
            [void]$tickArgs
            $smokeUi = $Script:WingetterUiSmokeState
            $smokeWindow = $smokeUi["Window"]
            $smokeState = $smokeUi["SmokeScenarioState"]
            $smokeControls = $smokeUi["SmokeControls"]
            try {
                $smokeWindow.UpdateLayout()
                switch ($smokeState.Step) {
                    0 {
                        $smokeState.Detail = "add installed fixtures"
                        $smokeUi["SmokeStep"] = "0 - add installed fixtures"
                        Add-WingetterUiSmokeInstalledFixtures -Ui $smokeUi
                        $smokeState.Detail = "initial layout"
                        $smokeUi["SmokeStep"] = "0 - initial layout"
                        $smokeWindow.UpdateLayout()
                        $smokeState.Detail = "baseline assertions"
                        $smokeUi["SmokeStep"] = "0 - baseline assertions"
                        Test-WingetterUiSmokeBaseline -Ui $smokeUi -Window $smokeWindow -Controls $smokeControls
                        $smokeState.Detail = "dark screenshot"
                        $smokeUi["SmokeStep"] = "0 - dark screenshot"
                        Save-WingetterUiSmokeScreenshot -Ui $smokeUi -Window $smokeWindow -Name "01-dark-main.png" -Element $smokeWindow
                    }
                    1 {
                        $smokeState.Detail = "theme toggle"
                        $smokeUi["SmokeStep"] = "1 - theme toggle"
                        Invoke-WingetterUiSmokeButtonClick -Ui $smokeUi -Button $smokeControls["ModeBtn"]
                        $smokeWindow.UpdateLayout()
                        if ($smokeUi["IsDark"]) { Add-WingetterUiSmokeFailure -Ui $smokeUi -Message "Theme toggle did not switch to light mode." }
                        $smokeState.Detail = "light baseline assertions"
                        $smokeUi["SmokeStep"] = "1 - light baseline assertions"
                        Test-WingetterUiSmokeBaseline -Ui $smokeUi -Window $smokeWindow -Controls $smokeControls
                        $smokeState.Detail = "light screenshot"
                        $smokeUi["SmokeStep"] = "1 - light screenshot"
                        Save-WingetterUiSmokeScreenshot -Ui $smokeUi -Window $smokeWindow -Name "02-light-main.png" -Element $smokeWindow
                    }
                    2 {
                        $smokeState.Detail = "empty search"
                        $smokeUi["SmokeStep"] = "2 - empty search"
                        $smokeControls["SearchBox"].Text = "__wingetter_no_smoke_match__"
                        $smokeWindow.UpdateLayout()
                        if ($smokeControls["EmptyStateBorder"].Visibility -ne [System.Windows.Visibility]::Visible) {
                            Add-WingetterUiSmokeFailure -Ui $smokeUi -Message "Search did not reveal the empty state."
                        }
                        Test-WingetterUiSmokeBounds -Ui $smokeUi -Window $smokeWindow -Name "EmptyStateBorder" -Element $smokeControls["EmptyStateBorder"]
                        $smokeState.Detail = "empty screenshot"
                        $smokeUi["SmokeStep"] = "2 - empty screenshot"
                        Save-WingetterUiSmokeScreenshot -Ui $smokeUi -Window $smokeWindow -Name "03-empty-state.png" -Element $smokeWindow
                    }
                    3 {
                        $smokeState.Detail = "open profile gallery"
                        $smokeUi["SmokeStep"] = "3 - open profile gallery"
                        $smokeUi["SmokeGalleryState"] = @{ Attempts = 0 }
                        $galleryCloseTimer = New-Object System.Windows.Threading.DispatcherTimer
                        $galleryCloseTimer.Interval = [TimeSpan]::FromMilliseconds(150)
                        $galleryCloseTimer.Add_Tick({
                            param($gallerySender, $galleryArgs)
                            [void]$galleryArgs
                            $smokeUiInner = $Script:WingetterUiSmokeState
                            $galleryState = $smokeUiInner["SmokeGalleryState"]
                            $galleryState.Attempts++
                            $ownedWindows = @($smokeUiInner["Window"].OwnedWindows | Where-Object { $_.Title -eq "Wingetter Profile Gallery" })
                            if ($ownedWindows.Count -gt 0) {
                                $smokeUiInner["SmokeScenarioState"].GalleryOpened = $true
                                $galleryWindow = $ownedWindows[0]
                                $galleryWindow.UpdateLayout()
                                Save-WingetterUiSmokeScreenshot -Ui $smokeUiInner -Window $smokeUiInner["Window"] -Name "04-profile-gallery.png" -Element $galleryWindow
                                $gallerySender.Stop()
                                $galleryWindow.Close()
                            } elseif ($galleryState.Attempts -gt 40) {
                                $gallerySender.Stop()
                            }
                        }.GetNewClosure())
                        $galleryCloseTimer.Start()
                        Invoke-WingetterUiSmokeButtonClick -Ui $smokeUi -Button $smokeControls["GalleryBtn"]
                        $galleryCloseTimer.Stop()
                        if (-not $smokeState.GalleryOpened) {
                            Add-WingetterUiSmokeFailure -Ui $smokeUi -Message "Profile gallery did not open."
                        }
                        $smokeWindow.UpdateLayout()
                        Save-WingetterUiSmokeScreenshot -Ui $smokeUi -Window $smokeWindow -Name "05-after-gallery.png" -Element $smokeWindow
                    }
                    4 {
                        $smokeState.Detail = "enter update mode"
                        $smokeUi["SmokeStep"] = "4 - enter update mode"
                        $smokeControls["SearchBox"].Clear()
                        $smokeWindow.UpdateLayout()
                        if ($smokeUi["InstalledIds"].Count -eq 0) {
                            Add-WingetterUiSmokeFailure -Ui $smokeUi -Message "Smoke fixture did not populate installed package records."
                        }
                        Invoke-WingetterUiSmokeButtonClick -Ui $smokeUi -Button $smokeControls["UpdateAllBtn"]
                        $smokeWindow.UpdateLayout()
                        if (-not $smokeUi["IsUpdateMode"]) {
                            Add-WingetterUiSmokeFailure -Ui $smokeUi -Message "Review Updates did not enter update mode."
                        }
                        if ($smokeControls["GalleryBtn"].Visibility -ne [System.Windows.Visibility]::Collapsed) {
                            Add-WingetterUiSmokeFailure -Ui $smokeUi -Message "Profile gallery button remained visible in update mode."
                        }
                        Test-WingetterUiSmokeBounds -Ui $smokeUi -Window $smokeWindow -Name "UpdateAllBtn" -Element $smokeControls["UpdateAllBtn"]
                        Save-WingetterUiSmokeScreenshot -Ui $smokeUi -Window $smokeWindow -Name "06-update-mode.png" -Element $smokeWindow
                    }
                    5 {
                        $smokeState.Detail = "exit update mode"
                        $smokeUi["SmokeStep"] = "5 - exit update mode"
                        Invoke-WingetterUiSmokeButtonClick -Ui $smokeUi -Button $smokeControls["UpdateAllBtn"]
                        $smokeWindow.UpdateLayout()
                        if ($smokeUi["IsUpdateMode"]) {
                            Add-WingetterUiSmokeFailure -Ui $smokeUi -Message "Back to Browse did not exit update mode."
                        }
                        if ($smokeControls["GalleryBtn"].Visibility -ne [System.Windows.Visibility]::Visible) {
                            Add-WingetterUiSmokeFailure -Ui $smokeUi -Message "Profile gallery button did not return after update mode."
                        }
                        Test-WingetterUiSmokeBaseline -Ui $smokeUi -Window $smokeWindow -Controls $smokeControls
                        Save-WingetterUiSmokeScreenshot -Ui $smokeUi -Window $smokeWindow -Name "07-browse-restored.png" -Element $smokeWindow
                    }
                    default {
                        $smokeState.Detail = "closing"
                        $smokeUi["SmokeStep"] = "closing"
                        $tickSender.Stop()
                        $smokeWindow.Close()
                    }
                }
                $smokeState.Step++
            } catch {
                Add-WingetterUiSmokeFailure -Ui $smokeUi -Message "Smoke scenario step $($smokeState.Step) ($($smokeState.Detail)) threw: $($_.Exception.Message)"
                $tickSender.Stop()
                $smokeWindow.Close()
            }
        }.GetNewClosure())
        $timer.Start()
        return $timer
    }

    Update-Splash $splash "Ready!" 100
    } finally {
        try { $splash.Window.Close() } catch {}
    }

    $installedTimer = $null
    $installedHandle = $null
    $installedPs = $null
    $installedRunspace = $null
    $iconTimer = $null
    $iconPool = $null
    $iconJobs = [System.Collections.ArrayList]::new()
    $smokeTimer = $null
    if ($SmokeTest) {
        $ui["SmokeControls"] = @{
            ModeBtn          = $ModeBtn
            SearchBox        = $SearchBox
            GalleryBtn       = $GalleryBtn
            UpdateAllBtn     = $UpdateAllBtn
            InstallBtn       = $InstallBtn
            GroupCombo       = $GroupCombo
            EmptyStateBorder = $EmptyStateBorder
        }
        $Script:WingetterUiSmokeState = $ui
        $Window.Tag = $ui
        $Window.Dispatcher.add_UnhandledException({
            param($smokeSender, $smokeArgs)
            [void]$smokeSender
            $smokeUi = $Script:WingetterUiSmokeState
            $smokeDetail = ""
            try {
                if ($smokeArgs.Exception.ErrorRecord -and $smokeArgs.Exception.ErrorRecord.InvocationInfo) {
                    $smokeDetail = " $($smokeArgs.Exception.ErrorRecord.InvocationInfo.PositionMessage)"
                }
            } catch {}
            $smokeStep = if ($smokeUi -and $smokeUi.ContainsKey("SmokeStep")) { [string]$smokeUi["SmokeStep"] } else { "unknown" }
            if ($smokeUi -and $smokeUi.ContainsKey("SmokeFailures")) {
                $smokeUi["SmokeFailures"].Add("Dispatcher exception during ${smokeStep}: $($smokeArgs.Exception.Message)$smokeDetail") | Out-Null
            }
            $smokeArgs.Handled = $true
            try {
                if ($smokeUi -and $smokeUi.ContainsKey("Window") -and $smokeUi["Window"]) {
                    $smokeUi["Window"].Close()
                }
            } catch {}
        }.GetNewClosure())
    }

    if (-not $SmokeTest) {
    # ==============================================================
    # ASYNC INSTALLED APP DETECTION - prefer Microsoft.WinGet.Client, fallback to winget list
    # ==============================================================
    $installedQueue = [System.Collections.Concurrent.ConcurrentQueue[object]]::new()
    $installedRunspace = [runspacefactory]::CreateRunspace()
    $installedRunspace.Open()
    $installedPs = [PowerShell]::Create()
    $installedPs.Runspace = $installedRunspace
    $catalogPackageIds = @()
    foreach ($cat in $Script:SoftwareDatabase.Keys) {
        foreach ($app in $Script:SoftwareDatabase[$cat]) { $catalogPackageIds += [string]$app.WingetId }
    }
    $sourceRootPath = Get-WingetterUiModuleDirectory
    $commonModulePath = Join-Path $sourceRootPath "Wingetter.Common.ps1"
    $winGetModulePath = Join-Path $sourceRootPath "Wingetter.WinGet.ps1"
    $sourcesModulePath = Join-Path $sourceRootPath "Wingetter.Sources.ps1"
    $packageSourceName = [string]$ui["PackageSource"].Name
    [void]$installedPs.AddScript({
        param($queue, $packageIds, $commonModulePath, $winGetModulePath, $sourcesModulePath, $packageSourceName)
        try {
            . $commonModulePath
            . $winGetModulePath
            . $sourcesModulePath
            $scan = Get-WingetterPackageSourceInstalledCatalogPackages -SourceName $packageSourceName -PackageIds $packageIds
            foreach ($package in @($scan.Packages.Values)) {
                $queue.Enqueue($package)
            }
            # Other package sources return a smaller scan record, so read the
            # failure fields only when they are there.
            $scanFailed = if ($scan.PSObject.Properties["Failed"]) { [bool]$scan.Failed } else { $false }
            $queue.Enqueue([PSCustomObject]@{
                Sentinel          = "__DONE__"
                ScannedAtUtc      = $scan.ScannedAtUtc
                DetectionMethod   = $scan.DetectionMethod
                CachePath         = $scan.CachePath
                Failed            = $scanFailed
                Error             = if ($scanFailed) { [string]$scan.Error } else { "" }
                IsStale           = if ($scan.PSObject.Properties["IsStale"]) { [bool]$scan.IsStale } else { $false }
                CacheScannedAtUtc = if ($scan.PSObject.Properties["CacheScannedAtUtc"]) { [string]$scan.CacheScannedAtUtc } else { "" }
            })
        } catch {
            $queue.Enqueue([PSCustomObject]@{
                Sentinel          = "__DONE__"
                ScannedAtUtc      = (Get-Date).ToUniversalTime().ToString("o")
                DetectionMethod   = "failed"
                CachePath         = ""
                Failed            = $true
                Error             = $_.Exception.Message
                IsStale           = $false
                CacheScannedAtUtc = ""
            })
        }
    })
    [void]$installedPs.AddArgument($installedQueue)
    [void]$installedPs.AddArgument($catalogPackageIds)
    [void]$installedPs.AddArgument($commonModulePath)
    [void]$installedPs.AddArgument($winGetModulePath)
    [void]$installedPs.AddArgument($sourcesModulePath)
    [void]$installedPs.AddArgument($packageSourceName)
    $installedHandle = $installedPs.BeginInvoke()

    # Build lookup: WingetId -> index in InstalledDots list
    $installedDotMap = @{}
    $dotIdx = 0
    foreach ($cat in $Script:SoftwareDatabase.Keys) {
        foreach ($app in $Script:SoftwareDatabase[$cat]) {
            $installedDotMap[$app.WingetId] = $dotIdx
            $dotIdx++
        }
    }

    $detailsTimer = New-Object System.Windows.Threading.DispatcherTimer
    $detailsTimer.Interval = [TimeSpan]::FromMilliseconds(100)
    $detailsTimer.Add_Tick({
        $detailItem = $null
        while ($ui["DetailsQueue"].TryDequeue([ref]$detailItem)) {
            try { & $ApplyDetailsResult $detailItem } catch {}
        }
    }.GetNewClosure())
    $detailsTimer.Start()

    $installedTimer = New-Object System.Windows.Threading.DispatcherTimer
    $installedTimer.Interval = [TimeSpan]::FromMilliseconds(200)
    $installedTimer.Add_Tick({
        $item = $null
        $batch = 0
        while ($batch -lt 50 -and $installedQueue.TryDequeue([ref]$item)) {
            if ($item.Sentinel -eq "__DONE__") {
                $installedTimer.Stop()
                try { $installedPs.EndInvoke($installedHandle) } catch {}
                $installedPs.Dispose(); $installedRunspace.Close()
                $count = $ui["InstalledIds"].Count
                $baselineText = "Choose apps to install or load a saved group to get started."
                $ui["InstalledScanState"] = if ([bool]$item.Failed) { "Failed" } else { "Done" }
                if ([bool]$item.Failed) {
                    # A failed scan must not look like a PC with nothing installed.
                    $LogPanelBorder.Visibility = [System.Windows.Visibility]::Visible
                    & $AddLogEntry "Installed-app scan" "FAILED" "" ([string]$item.Error)
                    if (-not [bool]$ui["OperationRunning"]) {
                        $ProgressText.Text = Get-WingetterInstalledScanFailureText -InstalledCount $count -IsStale ([bool]$item.IsStale) -CacheScannedAtUtc ([string]$item.CacheScannedAtUtc)
                    }
                } elseif (($ProgressText.Text -eq $baselineText) -or ($ProgressText.Text -eq "Installed-app scan complete.")) {
                    if ($count -gt 0) {
                        $methodText = if ($item.DetectionMethod) { " via $($item.DetectionMethod)" } else { "" }
                        $ProgressText.Text = "$count installed apps detected$methodText. Use Review Updates to focus on them."
                    } else {
                        $ProgressText.Text = "Installed-app scan complete."
                    }
                }
                break
            }
                $id = [string]$item.PackageId
                if ($installedDotMap.ContainsKey($id)) {
                    $ui["InstalledIds"][$id] = $item
                    $idx = $installedDotMap[$id]
                    try {
                        $ui["Elements"]["InstalledDots"][$idx].Visibility = [System.Windows.Visibility]::Visible
                        $lbl = $ui["Elements"]["AppLabels"][$idx]
                        $themeName = if ($ui["IsDark"]) { "Dark" } else { "Light" }
                        $theme = $ui["Themes"][$themeName]
                        $lbl.Foreground = (New-Object System.Windows.Media.BrushConverter).ConvertFromString($theme["AppSubtleText"])
                        $ui["Elements"]["AppBorders"][$idx].Opacity = 0.55
                    } catch {}
                }
            $batch++
        }
    }.GetNewClosure())
    $installedTimer.Start()

    # ==============================================================
    # UPDATE NOTICE - one small request a day, off the UI thread
    # ==============================================================
    $updateCheckTimer = $null
    $updateCheckPs = $null
    $updateCheckRunspace = $null
    if (-not $SmokeTest -and (Test-WingetterUpdateCheckDue -Settings $ui["Settings"])) {
        try {
            $updateCheckRunspace = [runspacefactory]::CreateRunspace()
            $updateCheckRunspace.Open()
            $updateCheckPs = [PowerShell]::Create()
            $updateCheckPs.Runspace = $updateCheckRunspace
            [void]$updateCheckPs.AddScript({
                param($commonModulePath, $appModulePath, $localBuildInfo)
                . $commonModulePath
                . $appModulePath
                Get-WingetterSelfUpdateStatus -LocalBuildInfo $localBuildInfo
            })
            [void]$updateCheckPs.AddArgument($commonModulePath)
            [void]$updateCheckPs.AddArgument((Join-Path $sourceRootPath "Wingetter.App.ps1"))
            [void]$updateCheckPs.AddArgument((Get-WingetterLocalBuildInfo))
            $updateCheckHandle = $updateCheckPs.BeginInvoke()
            $updateCheckTimer = New-Object System.Windows.Threading.DispatcherTimer
            $updateCheckTimer.Interval = [TimeSpan]::FromMilliseconds(500)
            $updateCheckTimer.Add_Tick({
                if (-not $updateCheckHandle.IsCompleted) { return }
                $updateCheckTimer.Stop()
                try {
                    $selfUpdateStatus = @($updateCheckPs.EndInvoke($updateCheckHandle)) | Select-Object -First 1
                    if ($null -ne $selfUpdateStatus) {
                        Write-WingetterSelfUpdateLog -SelfUpdateStatus $selfUpdateStatus
                        # A failed fetch leaves the date alone, so the next start tries again.
                        if ([string]$selfUpdateStatus.Status -ne "FetchFailed") {
                            $ui["Settings"] = Set-WingetterLastUpdateCheck
                        }
                        & $ShowUpdateNotice (Get-WingetterUpdateNotice -SelfUpdateStatus $selfUpdateStatus)
                    }
                } catch {
                    # The notice is a convenience. A broken check must not disturb the window.
                    [void]$_
                } finally {
                    try { $updateCheckPs.Dispose(); $updateCheckRunspace.Close() } catch {}
                }
            }.GetNewClosure())
            $updateCheckTimer.Start()
        } catch {
            [void]$_
        }
    }

    # ==============================================================
    # PARALLEL ICON LOADER - 4 concurrent runspaces via RunspacePool
    # ==============================================================
    $iconWork = [System.Collections.ArrayList]::new()
    for ($i = 0; $i -lt $ui["IconQueue"].Count; $i++) {
        $entry = $ui["IconQueue"][$i]
        $safeName = ($entry.Url -replace '[^\w]', '_')
        if ($safeName.Length -gt 80) { $safeName = $safeName.Substring(0, 80) }
        $safeName = $safeName + ".png"
        $cachePath = Join-Path $Script:IconCacheDir $safeName
        [void]$iconWork.Add(@{ Index = $i; Url = $entry.Url; CachePath = $cachePath; Name = $entry.Name; TtlDays = [int]$ui["Settings"].IconCacheTtlDays })
    }

    $doneQueue = [System.Collections.Concurrent.ConcurrentQueue[hashtable]]::new()
    $iconWorkCount = $iconWork.Count
    $iconDoneCount = [System.Collections.Concurrent.ConcurrentDictionary[string,int]]::new()
    [void]$iconDoneCount.TryAdd("count", 0)

    # Split work across 4 chunks for parallel download
    $chunkCount = 4
    $chunkSize = [math]::Ceiling($iconWorkCount / $chunkCount)
    # The workers get the icon download functions and nothing else from this
    # module, so every startup icon passes the same checks as any other fetch.
    $iconSessionState = [System.Management.Automation.Runspaces.InitialSessionState]::CreateDefault()
    foreach ($iconFunctionName in $Script:WingetterIconDownloadFunctions) {
        $iconFunctionBody = (Get-Command -Name $iconFunctionName -CommandType Function).Definition
        $iconSessionState.Commands.Add((New-Object System.Management.Automation.Runspaces.SessionStateFunctionEntry($iconFunctionName, $iconFunctionBody)))
    }
    $iconPool = [runspacefactory]::CreateRunspacePool($iconSessionState)
    [void]$iconPool.SetMaxRunspaces($chunkCount)
    $iconPool.Open()
    $iconJobs = [System.Collections.ArrayList]::new()

    $iconScript = {
        param($chunk, $done, $counter)
        foreach ($item in $chunk) {
            $path = $item.CachePath
            $fresh = $false
            if (Test-Path $path) {
                try {
                    $file = [System.IO.FileInfo]::new($path)
                    $ttlDays = [int]$item.TtlDays
                    $fresh = ($file.Length -gt 100 -and ($ttlDays -le 0 -or $file.LastWriteTimeUtc -ge [DateTime]::UtcNow.AddDays(-1 * $ttlDays)))
                } catch { $fresh = $false }
            }
            if ($fresh) {
                $done.Enqueue(@{ Index = $item.Index; Path = $path })
                [void]$counter.AddOrUpdate("count", 1, [Func[string,int,int]]{ param($k,$v) [void]$k; $v + 1 })
                continue
            }
            try {
                Save-WingetterIconDownload -Url ([string]$item.Url) -Path $path
                if ((Test-Path $path) -and ([System.IO.FileInfo]::new($path)).Length -gt 100) {
                    $done.Enqueue(@{ Index = $item.Index; Path = $path })
                }
            } catch {}
            [void]$counter.AddOrUpdate("count", 1, [Func[string,int,int]]{ param($k,$v) [void]$k; $v + 1 })
        }
    }

    for ($c = 0; $c -lt $chunkCount; $c++) {
        $start = $c * $chunkSize
        $end = [math]::Min($start + $chunkSize, $iconWorkCount) - 1
        if ($start -gt $end) { continue }
        $chunk = $iconWork[$start..$end]
        $ps = [PowerShell]::Create()
        $ps.RunspacePool = $iconPool
        [void]$ps.AddScript($iconScript)
        [void]$ps.AddArgument($chunk)
        [void]$ps.AddArgument($doneQueue)
        [void]$ps.AddArgument($iconDoneCount)
        [void]$iconJobs.Add(@{ PS = $ps; Handle = $ps.BeginInvoke() })
    }

    # DispatcherTimer polls doneQueue and updates Image controls on UI thread
    $iconTimer = New-Object System.Windows.Threading.DispatcherTimer
    $iconTimer.Interval = [TimeSpan]::FromMilliseconds(60)
    $iconTimer.Add_Tick({
        $batch = 0
        $result = $null
        while ($batch -lt 30 -and $doneQueue.TryDequeue([ref]$result)) {
            try {
                $entry = $ui["IconQueue"][$result.Index]
                $bitmap = New-Object System.Windows.Media.Imaging.BitmapImage
                $bitmap.BeginInit()
                $bitmap.UriSource = [Uri]::new($result.Path)
                $bitmap.CacheOption = [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad
                $bitmap.DecodePixelWidth = 20
                $bitmap.DecodePixelHeight = 20
                $bitmap.EndInit()
                if ($bitmap.PixelWidth -gt 0) { $entry.Image.Source = $bitmap }
            } catch {}
            $batch++
        }
        # Check if all workers are done
        $processed = 0; try { $processed = $iconDoneCount["count"] } catch {}
        if ($processed -ge $iconWorkCount) {
            $allDone = $true
            foreach ($j in $iconJobs) { if (-not $j.Handle.IsCompleted) { $allDone = $false; break } }
            if ($allDone) {
                $iconTimer.Stop()
                foreach ($j in $iconJobs) { try { $j.PS.EndInvoke($j.Handle) } catch {}; $j.PS.Dispose() }
                $iconPool.Close()
            }
        }
    }.GetNewClosure())
    $iconTimer.Start()
    }

    if ($SmokeTest) {
        New-Item -ItemType Directory -Path $ui["SmokeOutputPath"] -Force | Out-Null
        [void]$Window.Show()
        [void]$Window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
        $Window.UpdateLayout()
        & $UpdateCardLayout
        $Window.UpdateLayout()

        # The harness seeds the settings file; report what the run options
        # loaded as, then check that a change is written back.
        $ui["SmokeRunOptionsAtStart"] = "Silent=$([bool]$SilentCheck.IsChecked);Accept=$([bool]$AcceptCheck.IsChecked);IncludePinned=$([bool]$IncludePinnedCheck.IsChecked)"
        $smokeSavedSettings = Get-WingetterSettings
        $smokeSavedOptions = "Silent=$([bool]$smokeSavedSettings.RunSilent);Accept=$([bool]$smokeSavedSettings.RunAcceptAgreements);IncludePinned=$([bool]$smokeSavedSettings.RunIncludePinned)"
        if ($ui["SmokeRunOptionsAtStart"] -ne $smokeSavedOptions) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "The run options loaded as $($ui["SmokeRunOptionsAtStart"]) but the settings file says $smokeSavedOptions."
        }
        $smokeSilentBefore = [bool]$SilentCheck.IsChecked
        $SilentCheck.IsChecked = -not $smokeSilentBefore
        if ([bool](Get-WingetterSettings).RunSilent -ne (-not $smokeSilentBefore)) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Changing 'Install silently' wasn't saved to the settings file."
        }
        if ([bool]$ui["PageControls"]["SettingsSilentCheck"].IsChecked -ne (-not $smokeSilentBefore)) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "The Settings page copy of 'Install silently' didn't follow the change."
        }
        $SilentCheck.IsChecked = $smokeSilentBefore

        Add-WingetterUiSmokeInstalledFixtures -Ui $ui
        Test-WingetterUiSmokeBaseline -Ui $ui -Window $Window -Controls $ui["SmokeControls"]
        Save-WingetterUiSmokeScreenshot -Ui $ui -Window $Window -Name "01-dark-main.png" -Element $Window

        foreach ($readmeId in @("VideoLAN.VLC", "Discord.Discord", "7zip.7zip")) {
            if ($ui["AllCheckboxes"].ContainsKey($readmeId)) { $ui["AllCheckboxes"][$readmeId].IsChecked = $true }
        }
        $WinGetStatus.Text = "WinGet ready"
        [void]$Window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::Render)
        $Window.UpdateLayout()
        Save-WingetterUiSmokeScreenshot -Ui $ui -Window $Window -Name "08-readme.png" -Element $Window
        foreach ($readmeId in @("VideoLAN.VLC", "Discord.Discord", "7zip.7zip")) {
            if ($ui["AllCheckboxes"].ContainsKey($readmeId)) { $ui["AllCheckboxes"][$readmeId].IsChecked = $false }
        }
        $WinGetStatus.Text = "WinGet smoke"

        foreach ($pageCapture in @(
            @{ Button = $NavInstalledBtn; Name = "09-installed-page.png" },
            @{ Button = $NavUpdatesBtn; Name = "10-updates-page.png" },
            @{ Button = $NavProfilesBtn; Name = "11-profiles-page.png" },
            @{ Button = $NavPolicyBtn; Name = "12-policy-page.png" },
            @{ Button = $NavDiagnosticsBtn; Name = "13-diagnostics-page.png" },
            @{ Button = $NavSettingsBtn; Name = "14-settings-page.png" },
            @{ Button = $NavAboutBtn; Name = "15-about-page.png" }
        )) {
            Invoke-WingetterUiSmokeButtonClick -Ui $ui -Button $pageCapture.Button
            [void]$Window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
            $Window.UpdateLayout()
            if ($UtilityPageHost.Visibility -ne [System.Windows.Visibility]::Visible) {
                Add-WingetterUiSmokeFailure -Ui $ui -Message "Navigation page '$($pageCapture.Name)' did not open the workspace page host."
            }
            Save-WingetterUiSmokeScreenshot -Ui $ui -Window $Window -Name $pageCapture.Name -Element $Window
        }
        Invoke-WingetterUiSmokeButtonClick -Ui $ui -Button $NavExploreBtn
        [void]$Window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
        $Window.UpdateLayout()

        Invoke-WingetterUiSmokeButtonClick -Ui $ui -Button $ModeBtn
        [void]$Window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
        $Window.UpdateLayout()
        if ($ui["IsDark"]) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Theme toggle did not switch to light mode."
        }
        Test-WingetterUiSmokeBaseline -Ui $ui -Window $Window -Controls $ui["SmokeControls"]
        Save-WingetterUiSmokeScreenshot -Ui $ui -Window $Window -Name "02-light-main.png" -Element $Window

        $SearchBox.Text = "__wingetter_no_smoke_match__"
        [void]$Window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
        $Window.UpdateLayout()
        if ($EmptyStateBorder.Visibility -ne [System.Windows.Visibility]::Visible) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Search did not reveal the empty state."
        }
        Test-WingetterUiSmokeBounds -Ui $ui -Window $Window -Name "EmptyStateBorder" -Element $EmptyStateBorder
        Save-WingetterUiSmokeScreenshot -Ui $ui -Window $Window -Name "03-empty-state.png" -Element $Window

        $ui["SmokeGalleryOpened"] = $false
        $ui["SmokeGalleryAttempts"] = 0
        $Script:WingetterUiSmokeGalleryAction = [System.Action]{
            $smokeUi = $Script:WingetterUiSmokeState
            if (-not $smokeUi) { return }
            $smokeUi["SmokeGalleryAttempts"] = [int]$smokeUi["SmokeGalleryAttempts"] + 1
            $ownedWindows = @($smokeUi["Window"].OwnedWindows | Where-Object { $_.Title -eq "Wingetter Profile Gallery" })
            if ($ownedWindows.Count -gt 0) {
                $smokeUi["SmokeGalleryOpened"] = $true
                $galleryWindow = $ownedWindows[0]
                $galleryWindow.UpdateLayout()
                Save-WingetterUiSmokeScreenshot -Ui $smokeUi -Window $smokeUi["Window"] -Name "04-profile-gallery.png" -Element $galleryWindow
                $galleryWindow.Close()
            } elseif ([int]$smokeUi["SmokeGalleryAttempts"] -lt 20) {
                [void]$smokeUi["Window"].Dispatcher.BeginInvoke($Script:WingetterUiSmokeGalleryAction, [System.Windows.Threading.DispatcherPriority]::Background)
            }
        }
        [void]$Window.Dispatcher.BeginInvoke($Script:WingetterUiSmokeGalleryAction, [System.Windows.Threading.DispatcherPriority]::Background)
        Invoke-WingetterUiSmokeButtonClick -Ui $ui -Button $GalleryBtn
        [void]$Window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
        $Window.UpdateLayout()
        if (-not [bool]$ui["SmokeGalleryOpened"]) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Profile gallery did not open."
        }
        Save-WingetterUiSmokeScreenshot -Ui $ui -Window $Window -Name "05-after-gallery.png" -Element $Window

        $SearchBox.Clear()
        [void]$Window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
        $Window.UpdateLayout()
        if ($ui["InstalledIds"].Count -eq 0) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Smoke fixture did not populate installed package records."
        }

        # Type a query one character at a time: each keystroke has to filter,
        # rank and lay out the whole catalog well inside a typing rhythm.
        $searchClock = New-Object System.Diagnostics.Stopwatch
        $ui["SmokeSearchTimings"] = New-Object System.Collections.Generic.List[long]
        $typedQuery = ""
        foreach ($typedChar in "microsoft".ToCharArray()) {
            $typedQuery += $typedChar
            $searchClock.Restart()
            $SearchBox.Text = $typedQuery
            $Window.UpdateLayout()
            $searchClock.Stop()
            $ui["SmokeSearchTimings"].Add($searchClock.ElapsedMilliseconds)
            $shownMatches = Test-WingetterUiSmokeSearchResults -Ui $ui -Query $typedQuery
            $expectedCountText = if ($shownMatches -eq 1) { "1 match" } else { "$shownMatches matches" }
            if ($VisibleCountText.Text -ne $expectedCountText) {
                Add-WingetterUiSmokeFailure -Ui $ui -Message "Search '$typedQuery' reports '$($VisibleCountText.Text)' with $shownMatches rows on screen."
            }
        }
        if ($shownMatches -lt 1) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Search 'microsoft' matched nothing in the catalog."
        }
        $sortedSearchTimings = $ui["SmokeSearchTimings"].ToArray()
        [Array]::Sort($sortedSearchTimings)
        $medianSearchMs = $sortedSearchTimings[[int][math]::Floor($sortedSearchTimings.Length / 2)]
        if ($medianSearchMs -gt 400) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Search takes $medianSearchMs ms per keystroke (median of $($sortedSearchTimings.Length)); the budget is 400 ms."
        }
        $SearchBox.Clear()
        $Window.UpdateLayout()
        $restoredRows = Test-WingetterUiSmokeSearchResults -Ui $ui -Query ""
        if ($restoredRows -ne [int]$ui["TotalApps"]) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Clearing the search restored $restoredRows of $($ui["TotalApps"]) catalog rows."
        }

        # With the keyboard in the box, a burst of keystrokes costs one filter
        # pass, and it lands right after the last key.
        [void]$SearchBox.Focus()
        if (-not $SearchBox.IsKeyboardFocusWithin) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Search box did not take keyboard focus, so typed search could not be checked."
        } else {
            $countBeforeTyping = $VisibleCountText.Text
            $typedQuery = ""
            foreach ($typedChar in "firefox".ToCharArray()) {
                $typedQuery += $typedChar
                $SearchBox.Text = $typedQuery
            }
            if ($VisibleCountText.Text -ne $countBeforeTyping) {
                Add-WingetterUiSmokeFailure -Ui $ui -Message "Typed search filtered on a keystroke instead of waiting for a pause in typing."
            }
            $debounceClock = [System.Diagnostics.Stopwatch]::StartNew()
            while ($ui["SearchDebounceTimer"].IsEnabled -and $debounceClock.ElapsedMilliseconds -lt 5000) {
                [void]$Window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
                Start-Sleep -Milliseconds 10
            }
            $debounceClock.Stop()
            $ui["SmokeTypedSearchMs"] = $debounceClock.ElapsedMilliseconds
            $Window.UpdateLayout()
            $typedMatches = Test-WingetterUiSmokeSearchResults -Ui $ui -Query $typedQuery
            $expectedCountText = if ($typedMatches -eq 1) { "1 match" } else { "$typedMatches matches" }
            if ($typedMatches -lt 1 -or $VisibleCountText.Text -ne $expectedCountText) {
                Add-WingetterUiSmokeFailure -Ui $ui -Message "Typed search '$typedQuery' reports '$($VisibleCountText.Text)' with $typedMatches rows on screen $($debounceClock.ElapsedMilliseconds) ms after the last key."
            }

            # Select Visible straight after a keystroke works on that query's
            # rows, not on whatever was on screen before it.
            $SearchBox.Text = "chrome"
            Invoke-WingetterUiSmokeButtonClick -Ui $ui -Button $SelectAllBtn
            $Window.UpdateLayout()
            $pendingMatches = Test-WingetterUiSmokeSearchResults -Ui $ui -Query "chrome"
            if ($pendingMatches -lt 1 -or $SelectedCount.Text -ne [string]$pendingMatches) {
                Add-WingetterUiSmokeFailure -Ui $ui -Message "Select Visible right after typing 'chrome' selected $($SelectedCount.Text) apps; $pendingMatches match."
            }
            Invoke-WingetterUiSmokeButtonClick -Ui $ui -Button $ClearSelectionBtn
        }
        [System.Windows.Input.FocusManager]::SetFocusedElement($Window, $null)
        [System.Windows.Input.Keyboard]::ClearFocus()
        $SearchBox.Clear()
        $Window.UpdateLayout()
        $restoredRows = Test-WingetterUiSmokeSearchResults -Ui $ui -Query ""
        if ($SearchBox.IsKeyboardFocusWithin -or $restoredRows -ne [int]$ui["TotalApps"]) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Leaving the search box restored $restoredRows of $($ui["TotalApps"]) catalog rows (keyboard still in the box: $($SearchBox.IsKeyboardFocusWithin))."
        }

        # Bulk selection recounts once, not once per row: selecting the whole
        # catalog has to finish in well under the seconds it used to freeze for.
        $selectClock = [System.Diagnostics.Stopwatch]::StartNew()
        Invoke-WingetterUiSmokeButtonClick -Ui $ui -Button $SelectAllBtn
        $selectClock.Stop()
        $ui["SmokeSelectAllMs"] = $selectClock.ElapsedMilliseconds
        if ($SelectedCount.Text -ne [string]$ui["TotalApps"] -or -not $InstallBtn.IsEnabled) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Select Visible left the count at '$($SelectedCount.Text)' of $($ui["TotalApps"]) (install enabled: $($InstallBtn.IsEnabled))."
        }
        if ($selectClock.ElapsedMilliseconds -gt 1500) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Select Visible took $($selectClock.ElapsedMilliseconds) ms for $($ui["TotalApps"]) rows; the budget is 1500 ms."
        }
        Invoke-WingetterUiSmokeButtonClick -Ui $ui -Button $DeselectAllBtn
        if ($SelectedCount.Text -ne "0" -or $InstallBtn.IsEnabled) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Clear Visible left the count at '$($SelectedCount.Text)' (install enabled: $($InstallBtn.IsEnabled))."
        }
        $loadedPackages = & $ApplyPackageList @("VideoLAN.VLC", "Discord.Discord", "7zip.7zip")
        if ($loadedPackages -ne 3 -or $SelectedCount.Text -ne "3") {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Loading 3 packages reported '$loadedPackages' loaded and a count of '$($SelectedCount.Text)'."
        }
        $ui["AllCheckboxes"]["VideoLAN.VLC"].IsChecked = $false
        if ($SelectedCount.Text -ne "2") {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Unchecking one row left the count at '$($SelectedCount.Text)'; expected 2."
        }
        Invoke-WingetterUiSmokeButtonClick -Ui $ui -Button $ClearSelectionBtn
        if ($SelectedCount.Text -ne "0") {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Clear selection left the count at '$($SelectedCount.Text)'."
        }

        Invoke-WingetterUiSmokeButtonClick -Ui $ui -Button $UpdateAllBtn
        [void]$Window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
        $Window.UpdateLayout()
        if (-not $ui["IsUpdateMode"]) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Review Updates did not enter update mode."
        }
        if ($GalleryBtn.Visibility -ne [System.Windows.Visibility]::Collapsed) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Profile gallery button remained visible in update mode."
        }
        Test-WingetterUiSmokeBounds -Ui $ui -Window $Window -Name "UpdateAllBtn" -Element $UpdateAllBtn
        Save-WingetterUiSmokeScreenshot -Ui $ui -Window $Window -Name "06-update-mode.png" -Element $Window

        Invoke-WingetterUiSmokeButtonClick -Ui $ui -Button $UpdateAllBtn
        [void]$Window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
        $Window.UpdateLayout()
        if ($ui["IsUpdateMode"]) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Back to Browse did not exit update mode."
        }
        if ($GalleryBtn.Visibility -ne [System.Windows.Visibility]::Visible) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Profile gallery button did not return after update mode."
        }
        Test-WingetterUiSmokeBaseline -Ui $ui -Window $Window -Controls $ui["SmokeControls"]
        Save-WingetterUiSmokeScreenshot -Ui $ui -Window $Window -Name "07-browse-restored.png" -Element $Window

        # "Retry failed (N)" follows the last run's report. Of five rows, a
        # plain failure and a stopped one can be retried. "No such package" and
        # "invalid manifest" can't, and the tooltip says why.
        $smokeRetrySelected = @(
            [PSCustomObject]@{ Name = "VLC"; WingetId = "VideoLAN.VLC"; SourceName = "winget"; InstallOptions = [PSCustomObject]@{ Scope = "machine" } },
            [PSCustomObject]@{ Name = "Discord"; WingetId = "Discord.Discord"; SourceName = "winget"; InstallOptions = $null },
            [PSCustomObject]@{ Name = "Gone App"; WingetId = "Smoke.GoneApp"; SourceName = "winget"; InstallOptions = $null },
            [PSCustomObject]@{ Name = "Bad Manifest"; WingetId = "Smoke.BadManifest"; SourceName = "winget"; InstallOptions = $null },
            [PSCustomObject]@{ Name = "7-Zip"; WingetId = "7zip.7zip"; SourceName = "winget"; InstallOptions = $null }
        )
        $smokeRetryResults = @(foreach ($smokeRow in @(
            @("VideoLAN.VLC", "FAILED", 1603),
            @("Discord.Discord", "CANCELLED", 1),
            @("Smoke.GoneApp", "FAILED", -1978335212),
            @("Smoke.BadManifest", "FAILED", -1978335190),
            @("7zip.7zip", "SUCCESS", 0)
        )) {
            $smokeCodeInfo = Get-WinGetExitCodeInfo -ExitCode ([int]$smokeRow[2])
            [PSCustomObject]@{
                PackageId       = [string]$smokeRow[0]
                Status          = [string]$smokeRow[1]
                Action          = "Install"
                ExitCode        = [int]$smokeRow[2]
                ExitCodeMeaning = if ($smokeCodeInfo) { [string]$smokeCodeInfo.Meaning } else { "" }
                Detail          = if ($smokeCodeInfo) { [string]$smokeCodeInfo.Detail } else { "" }
                Retryable       = Test-WinGetResultRetryable -Status ([string]$smokeRow[1]) -ExitCode ([int]$smokeRow[2])
                Command         = "winget install --id $($smokeRow[0]) --exact"
                ResultPath      = ""
                StdOutExcerpt   = ""
                StdErrExcerpt   = ""
            }
        })
        $smokeRetryPlan = New-WingetterRunPlan -Action "install" -SelectedPackages $smokeRetrySelected -ProfileName "Smoke"
        $ui["LastRunReport"] = New-WingetterMigrationReport -ProfileName "Smoke" -SelectedPackages $smokeRetrySelected -RunResults $smokeRetryResults -RunPlan $smokeRetryPlan
        & $SetOperationRunningState $false
        $Window.UpdateLayout()
        if ($RetryFailedBtn.Visibility -ne [System.Windows.Visibility]::Visible -or -not $RetryFailedBtn.IsEnabled -or [string]$RetryFailedBtn.Content -ne "Retry failed (2)") {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Retry failed button shows '$($RetryFailedBtn.Content)' (visible: $($RetryFailedBtn.Visibility), enabled: $($RetryFailedBtn.IsEnabled)); expected an enabled 'Retry failed (2)'."
        }
        $smokeRetryTip = [string]$RetryFailedBtn.ToolTip
        if ($smokeRetryTip -notmatch 'Gone App \(WinGet has no package with this ID\.\)' -or $smokeRetryTip -notmatch 'Bad Manifest \(The package manifest is invalid\.\)') {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Retry failed tooltip does not name the rows that can't be retried with their reasons: '$smokeRetryTip'."
        }
        $smokeRetryPackages = @(Get-WingetterRetryPackagesFromReport -Report $ui["LastRunReport"])
        $smokeRetryVlc = @($smokeRetryPackages | Where-Object { $_.WingetId -eq "VideoLAN.VLC" })
        if ($smokeRetryPackages.Count -ne 2 -or $smokeRetryVlc.Count -ne 1 -or [string]$smokeRetryVlc[0].InstallOptions.Scope -ne "machine") {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Retry should load VLC and Discord with VLC's machine scope; got $(@($smokeRetryPackages | ForEach-Object { $_.WingetId }) -join ', ')."
        }
        Test-WingetterUiSmokeBounds -Ui $ui -Window $Window -Name "RetryFailedBtn" -Element $RetryFailedBtn
        Save-WingetterUiSmokeScreenshot -Ui $ui -Window $Window -Name "16-retry-failed.png" -Element $Window

        & $SetOperationRunningState $true
        if ($RetryFailedBtn.Visibility -ne [System.Windows.Visibility]::Collapsed -or $CancelBtn.Visibility -ne [System.Windows.Visibility]::Visible) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Retry failed stayed on screen while a run was in progress."
        }
        $ui["LastRunReport"] = New-WingetterMigrationReport -ProfileName "Smoke" -SelectedPackages @($smokeRetrySelected[4]) -RunResults @($smokeRetryResults[4])
        & $SetOperationRunningState $false
        if ($RetryFailedBtn.Visibility -ne [System.Windows.Visibility]::Collapsed -or $ExportReportBtn.Visibility -ne [System.Windows.Visibility]::Visible) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Retry failed showed after a run with no failures (export report visible: $($ExportReportBtn.Visibility))."
        }
        $ui["LastRunReport"] = $null
        & $SetOperationRunningState $false

        # A package that runs too long gets a Skip button. Its click must reach
        # the worker's token, and the button must go away when the run ends.
        $smokeSkipToken = [System.Collections.Concurrent.ConcurrentDictionary[string,bool]]::new()
        [void]$smokeSkipToken.TryAdd("SkipCurrent", $false)
        $ui["OperationCancelToken"] = $smokeSkipToken
        & $SetOperationRunningState $true
        & $SetSkipPackageOffer $true "Slow App" 20
        $Window.UpdateLayout()
        $smokeLongRunningRow = @($LogEntriesPanel.Children | Where-Object { [string]$_.Tag -eq "STILL RUNNING" })
        if ($SkipPackageBtn.Visibility -ne [System.Windows.Visibility]::Visible -or -not $SkipPackageBtn.IsEnabled -or $smokeLongRunningRow.Count -ne 1) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "A long-running package should show an enabled Skip button and one log row (visible: $($SkipPackageBtn.Visibility), rows: $($smokeLongRunningRow.Count))."
        }
        Test-WingetterUiSmokeBounds -Ui $ui -Window $Window -Name "SkipPackageBtn" -Element $SkipPackageBtn
        Save-WingetterUiSmokeScreenshot -Ui $ui -Window $Window -Name "17-skip-package.png" -Element $Window
        $SkipPackageBtn.RaiseEvent([System.Windows.RoutedEventArgs]::new([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent))
        if (-not [bool]$smokeSkipToken["SkipCurrent"] -or $SkipPackageBtn.IsEnabled) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Clicking Skip this package did not signal the worker (token: $([bool]$smokeSkipToken["SkipCurrent"]), still enabled: $($SkipPackageBtn.IsEnabled))."
        }
        $ui["OperationCancelToken"] = $null
        & $SetOperationRunningState $false
        if ($SkipPackageBtn.Visibility -ne [System.Windows.Visibility]::Collapsed) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Skip this package stayed on screen after the run ended."
        }

        # The update notice shows for a newer release and for nothing else. The
        # smoke makes no request; it feeds the notice the two states.
        & $ShowUpdateNotice (Get-WingetterUpdateNotice -SelfUpdateStatus ([PSCustomObject]@{ Status = "UpdateAvailable"; RemoteVersion = "v99.0.0" }))
        $Window.UpdateLayout()
        if ($UpdateNoticeText.Visibility -ne [System.Windows.Visibility]::Visible -or [string]$UpdateNoticeRun.Text -ne "Wingetter 99.0.0 is available" -or [string]$ui["UpdateNoticeUrl"] -ne "https://github.com/SysAdminDoc/Wingetter/releases/latest") {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "A newer release should show 'Wingetter 99.0.0 is available' with the release link; got '$($UpdateNoticeRun.Text)' (visible: $($UpdateNoticeText.Visibility), link: $($ui["UpdateNoticeUrl"]))."
        }
        Test-WingetterUiSmokeBounds -Ui $ui -Window $Window -Name "UpdateNoticeText" -Element $UpdateNoticeText
        Save-WingetterUiSmokeScreenshot -Ui $ui -Window $Window -Name "18-update-notice.png" -Element $Window
        & $ShowUpdateNotice (Get-WingetterUpdateNotice -SelfUpdateStatus ([PSCustomObject]@{ Status = "Current"; RemoteVersion = "v$Script:WingetterVersion" }))
        if ($UpdateNoticeText.Visibility -ne [System.Windows.Visibility]::Collapsed) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "The update notice stayed on screen for a copy that is current."
        }

        # Compare with this PC: a fixture group against a fixture installed
        # list. A queued action reads the dialog's counts, takes a screenshot
        # and clicks Select missing, the way the gallery step drives its window.
        $smokeSavedInstalled = $ui["InstalledIds"]
        $smokeSavedPins = $ui["PinnedIds"]
        $smokeSavedPolicy = $ui["SourcePolicy"]
        $ui["InstalledIds"] = @{
            "Google.Chrome"   = [PSCustomObject]@{ PackageId = "Google.Chrome"; InstalledVersion = "1.0"; AvailableVersion = ""; IsUpdateAvailable = $false; Source = "winget" }
            "Mozilla.Firefox" = [PSCustomObject]@{ PackageId = "Mozilla.Firefox"; InstalledVersion = "1.0"; AvailableVersion = "2.0"; IsUpdateAvailable = $true; Source = "winget" }
        }
        $ui["PinnedIds"] = @{}
        $ui["SourcePolicy"] = New-WingetterDefaultSourcePolicy
        $ui["SmokeCompareSummary"] = ""
        $ui["SmokeCompareAttempts"] = 0
        $Script:WingetterUiSmokeCompareAction = [System.Action]{
            $smokeUi = $Script:WingetterUiSmokeState
            if (-not $smokeUi) { return }
            $smokeUi["SmokeCompareAttempts"] = [int]$smokeUi["SmokeCompareAttempts"] + 1
            $compareWindows = @($smokeUi["Window"].OwnedWindows | Where-Object { $_.Title -eq "Compare with this PC" })
            if ($compareWindows.Count -gt 0) {
                $compareWindow = $compareWindows[0]
                $compareWindow.UpdateLayout()
                $compareSummary = [System.Windows.LogicalTreeHelper]::FindLogicalNode($compareWindow, "ComplianceSummaryText")
                $smokeUi["SmokeCompareSummary"] = if ($compareSummary) { [string]$compareSummary.Text } else { "" }
                Save-WingetterUiSmokeScreenshot -Ui $smokeUi -Window $smokeUi["Window"] -Name "19-compare-profile.png" -Element $compareWindow
                $compareSelect = [System.Windows.LogicalTreeHelper]::FindLogicalNode($compareWindow, "ComplianceSelectMissingBtn")
                if ($compareSelect) {
                    $compareSelect.RaiseEvent([System.Windows.RoutedEventArgs]::new([System.Windows.Controls.Primitives.ButtonBase]::ClickEvent))
                } else {
                    $compareWindow.Close()
                }
            } elseif ([int]$smokeUi["SmokeCompareAttempts"] -lt 20) {
                [void]$smokeUi["Window"].Dispatcher.BeginInvoke($Script:WingetterUiSmokeCompareAction, [System.Windows.Threading.DispatcherPriority]::Background)
            }
        }
        [void]$Window.Dispatcher.BeginInvoke($Script:WingetterUiSmokeCompareAction, [System.Windows.Threading.DispatcherPriority]::Background)
        $smokeCompareEntries = @(ConvertTo-WingetterGroupPackageEntries -PackageIds @("Google.Chrome", "Mozilla.Firefox", "Brave.Brave", "VideoLAN.VLC"))
        try {
            & $ShowGroupComparison "Smoke compare" $smokeCompareEntries
        } finally {
            $ui["InstalledIds"] = $smokeSavedInstalled
            $ui["PinnedIds"] = $smokeSavedPins
            $ui["SourcePolicy"] = $smokeSavedPolicy
        }
        $smokeExpectedSummary = "2 missing, 1 current, 1 with update, 0 pinned, 0 blocked by source policy, 0 unresolved."
        if ([string]$ui["SmokeCompareSummary"] -ne $smokeExpectedSummary) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Compare with this PC showed '$($ui["SmokeCompareSummary"])'; expected '$smokeExpectedSummary'."
        }
        $smokeTicked = @($ui["AllCheckboxes"].Keys | Where-Object { [bool]$ui["AllCheckboxes"][$_].IsChecked } | Sort-Object)
        if (($smokeTicked -join ",") -ne "Brave.Brave,VideoLAN.VLC") {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Select missing should tick Brave.Brave and VideoLAN.VLC only; ticked: $($smokeTicked -join ', ')."
        }
        $ui["SelectionBatchDepth"]++
        try {
            foreach ($smokeCheckbox in @($ui["AllCheckboxes"].Values)) { $smokeCheckbox.IsChecked = $false }
        } finally {
            $ui["SelectionBatchDepth"]--
            $null = & $UpdateSelectedCount
        }

        # Uninstall goes through the same review dialog. An installed app is
        # planned for removal and a ticked app that isn't installed is skipped.
        # The queued action reads the dialog and cancels it, so nothing runs.
        $smokeSavedInstalled = $ui["InstalledIds"]
        $ui["InstalledIds"] = @{
            "Google.Chrome" = [PSCustomObject]@{ PackageId = "Google.Chrome"; InstalledVersion = "1.0"; AvailableVersion = ""; IsUpdateAvailable = $false; Source = "winget" }
        }
        $ui["SmokeUninstallSummary"] = ""
        $ui["SmokeUninstallTexts"] = ""
        $ui["SmokeUninstallAttempts"] = 0
        $Script:WingetterUiSmokeUninstallAction = [System.Action]{
            $smokeUi = $Script:WingetterUiSmokeState
            if (-not $smokeUi) { return }
            $smokeUi["SmokeUninstallAttempts"] = [int]$smokeUi["SmokeUninstallAttempts"] + 1
            $planWindows = @($smokeUi["Window"].OwnedWindows | Where-Object { $_.Title -eq "Review Wingetter Run Plan" })
            if ($planWindows.Count -gt 0) {
                $planWindow = $planWindows[0]
                $planWindow.UpdateLayout()
                $planSummary = [System.Windows.LogicalTreeHelper]::FindLogicalNode($planWindow, "RunPlanSummaryText")
                $smokeUi["SmokeUninstallSummary"] = if ($planSummary) { [string]$planSummary.Text } else { "" }
                $planTexts = [System.Collections.Generic.List[string]]::new()
                $pending = [System.Collections.Generic.Queue[object]]::new()
                $pending.Enqueue($planWindow)
                while ($pending.Count -gt 0) {
                    $node = $pending.Dequeue()
                    if ($node -is [System.Windows.Controls.TextBlock]) { $planTexts.Add([string]$node.Text) }
                    if ($node -is [System.Windows.DependencyObject]) {
                        foreach ($child in [System.Windows.LogicalTreeHelper]::GetChildren($node)) { $pending.Enqueue($child) }
                    }
                }
                $smokeUi["SmokeUninstallTexts"] = $planTexts.ToArray() -join "|"
                Save-WingetterUiSmokeScreenshot -Ui $smokeUi -Window $smokeUi["Window"] -Name "20-uninstall-plan.png" -Element $planWindow
                $planWindow.Close()
            } elseif ([int]$smokeUi["SmokeUninstallAttempts"] -lt 20) {
                [void]$smokeUi["Window"].Dispatcher.BeginInvoke($Script:WingetterUiSmokeUninstallAction, [System.Windows.Threading.DispatcherPriority]::Background)
            }
        }
        [void]$Window.Dispatcher.BeginInvoke($Script:WingetterUiSmokeUninstallAction, [System.Windows.Threading.DispatcherPriority]::Background)
        $smokeLogRoot = Join-Path $env:APPDATA "Wingetter\logs"
        $smokeLogFoldersBefore = @(Get-ChildItem -LiteralPath $smokeLogRoot -Directory -ErrorAction SilentlyContinue).Count
        try {
            & $StartPackageRun @(
                [PSCustomObject]@{ Name = "Google Chrome"; WingetId = "Google.Chrome"; SourceName = "winget" },
                [PSCustomObject]@{ Name = "Brave"; WingetId = "Brave.Brave"; SourceName = "winget" }
            ) "uninstall" "Smoke uninstall"
        } finally {
            $ui["InstalledIds"] = $smokeSavedInstalled
        }
        if ([string]$ui["SmokeUninstallSummary"] -notlike "1 runnable, 1 skipped, *") {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "The uninstall plan should have 1 runnable and 1 skipped row; it showed '$($ui["SmokeUninstallSummary"])'."
        }
        if ([string]$ui["SmokeUninstallTexts"] -notmatch 'Ready to uninstall\.' -or [string]$ui["SmokeUninstallTexts"] -notmatch 'NOT_INSTALLED') {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "The uninstall plan should mark Chrome ready to uninstall and Brave NOT_INSTALLED."
        }
        if ([bool]$ui["OperationRunning"]) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Cancelling the uninstall review still started a run."
        }
        $smokeLogFoldersAfter = @(Get-ChildItem -LiteralPath $smokeLogRoot -Directory -ErrorAction SilentlyContinue).Count
        if ($smokeLogFoldersAfter -ne $smokeLogFoldersBefore) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Cancelling the review left a run log folder behind ($smokeLogFoldersBefore before, $smokeLogFoldersAfter after)."
        }

        # A package winget doesn't know gets a "Report this entry" link, and
        # About shows when the catalog was last checked against winget.
        & $AddLogEntry "Gone App" "FAILED" "" "WinGet has no package with this ID." "Gone.App"
        $smokeReportRow = $LogEntriesPanel.Children[$LogEntriesPanel.Children.Count - 1]
        $smokeReportLinks = @($smokeReportRow.Child.Children[0].Inlines | Where-Object { $_ -is [System.Windows.Documents.Hyperlink] })
        if ($smokeReportLinks.Count -ne 1 -or [string]$smokeReportLinks[0].Tag -notlike "https://github.com/SysAdminDoc/Wingetter/issues/new?title=Catalog%20entry%20not%20found%3A%20Gone.App&body=*") {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "A NOT FOUND log row should carry one 'Report this entry' link to a new issue."
        }
        $LogEntriesPanel.Children.Remove($smokeReportRow)
        if ([string]$ui["PageControls"]["AboutCatalogCheckedText"].Text -notlike "Catalog checked against winget on *") {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "About should say when the catalog was checked; it says '$($ui["PageControls"]["AboutCatalogCheckedText"].Text)'."
        }

        [void]$Window.Close()
    } else {
        $Window.ShowDialog() | Out-Null
    }

    # Cleanup if window closed before icons finished
    try { if ($smokeTimer) { $smokeTimer.Stop() } } catch {}
    try { if ($iconTimer) { $iconTimer.Stop() } } catch {}
    try { foreach ($j in @($iconJobs)) { try { if ($j.Handle -and -not $j.Handle.IsCompleted) { $j.PS.Stop() }; $j.PS.Dispose() } catch {} }; if ($iconPool) { $iconPool.Close() } } catch {}
    try { if ($installedTimer) { $installedTimer.Stop() } } catch {}
    try { if ($updateCheckTimer) { $updateCheckTimer.Stop() } } catch {}
    try { if ($installedPs) { if ($installedHandle -and -not $installedHandle.IsCompleted) { $installedPs.Stop() }; $installedPs.Dispose() }; if ($installedRunspace) { $installedRunspace.Close() } } catch {}
    try { if ($detailsTimer) { $detailsTimer.Stop() } } catch {}
    try { if ($ui["DetailsWorker"]) { if ($ui["DetailsHandle"] -and -not $ui["DetailsHandle"].IsCompleted) { $ui["DetailsWorker"].Stop() }; $ui["DetailsWorker"].Dispose() }; if ($ui["DetailsRunspace"]) { $ui["DetailsRunspace"].Close() } } catch {}
    try {
        if ($ui["OperationCancelToken"]) { $ui["OperationCancelToken"]["Cancelled"] = $true }
        if ($ui["OperationTimer"]) { $ui["OperationTimer"].Stop() }
        if ($ui["SearchDebounceTimer"]) { $ui["SearchDebounceTimer"].Stop() }
        if ($ui["OperationWorker"]) { & $DisposeOperationWorker $ui["OperationWorker"] }
    } catch {}

    if ($SmokeTest) {
        if ($ui["SmokeFailures"].Count -gt 0) {
            throw "Wingetter UI smoke failed: $($ui["SmokeFailures"] -join '; ')"
        }
        return [PSCustomObject]@{
            OutputPath  = [string]$ui["SmokeOutputPath"]
            Screenshots = [string[]]$ui["SmokeScreenshots"].ToArray()
            SearchKeystrokeMs = [long[]]$ui["SmokeSearchTimings"].ToArray()
            SelectAllMs = [long]$ui["SmokeSelectAllMs"]
            TypedSearchMs = [long]$ui["SmokeTypedSearchMs"]
            RunOptionsAtStart = [string]$ui["SmokeRunOptionsAtStart"]
        }
    }
}
