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

# App icons ship in catalog\icons.zip, one <domain>.png per catalog icon
# domain, built by tools\Build-IconPack.ps1. Wingetter.exe carries the same
# file embedded. Google is only asked for icons the pack lacks, and only when
# "Fetch missing app icons from Google" is on.
function Get-WingetterIconPackBytes {
    param([string]$RootPath = (Get-WingetterRootPath))

    $embedded = Get-Variable -Name WingetterEmbeddedIconPackBase64 -ErrorAction SilentlyContinue
    if ($embedded -and -not [string]::IsNullOrWhiteSpace([string]$embedded.Value)) {
        return , [Convert]::FromBase64String([string]$embedded.Value)
    }
    if ([string]::IsNullOrWhiteSpace($RootPath)) { return $null }
    $packPath = Join-Path $RootPath "catalog\icons.zip"
    if (!(Test-Path -LiteralPath $packPath)) { return $null }
    return , [System.IO.File]::ReadAllBytes($packPath)
}

function Read-WingetterIconPack {
    # Returns a hashtable of lower-case domain -> PNG bytes. Entries with any
    # other name, or larger than an icon download may be, are skipped. A
    # missing or unreadable pack gives an empty table, so apps fall back to
    # their letter icons.
    param([byte[]]$Bytes, [int]$MaxEntryBytes = 262144)

    $icons = @{}
    if ($null -eq $Bytes -or $Bytes.Length -eq 0) { return $icons }
    Add-Type -AssemblyName System.IO.Compression
    $packStream = New-Object System.IO.MemoryStream (, $Bytes)
    try {
        $zip = New-Object System.IO.Compression.ZipArchive($packStream, [System.IO.Compression.ZipArchiveMode]::Read)
        try {
            foreach ($entry in $zip.Entries) {
                $nameMatch = [regex]::Match($entry.FullName, '^(?<domain>[a-z0-9][a-z0-9.-]*\.[a-z]{2,})\.png$')
                if (-not $nameMatch.Success -or $entry.Length -le 0 -or $entry.Length -gt $MaxEntryBytes) { continue }
                $entryStream = $entry.Open()
                $entryMemory = New-Object System.IO.MemoryStream
                try {
                    $entryStream.CopyTo($entryMemory)
                    $icons[$nameMatch.Groups["domain"].Value] = $entryMemory.ToArray()
                } finally {
                    $entryStream.Dispose()
                    $entryMemory.Dispose()
                }
            }
        } finally {
            $zip.Dispose()
        }
    } catch {
        Write-Warning "Wingetter could not read its icon pack, so letter icons are shown instead: $($_.Exception.Message)"
        return @{}
    } finally {
        $packStream.Dispose()
    }
    return $icons
}

function Set-WingetterShownChildOrder {
    # Puts the visible rows of a panel into the order given while moving as few
    # as possible. A moved row is detached from the visual tree and attached
    # again, which re-resolves its theme resources, so the longest run of rows
    # already in the right relative order stays where it is. Collapsed rows are
    # left wherever they sit. Returns how many rows moved.
    param(
        [System.Windows.Controls.UIElementCollection]$Children,
        [System.Collections.Generic.List[object]]$ShownOrder
    )

    $rankOf = New-Object 'System.Collections.Generic.Dictionary[object,int]'
    for ($rank = 0; $rank -lt $ShownOrder.Count; $rank++) { $rankOf[$ShownOrder[$rank]] = $rank }

    # The target rank of each shown row, in the order the rows sit now.
    $currentRanks = New-Object System.Collections.Generic.List[int]
    foreach ($child in $Children) {
        $rank = 0
        if ($rankOf.TryGetValue($child, [ref]$rank)) { $currentRanks.Add($rank) }
    }

    # Longest increasing run of those ranks (patience sorting): these rows stay.
    $count = $currentRanks.Count
    $tailIndex = New-Object 'int[]' ($count + 1)
    $previousIndex = New-Object 'int[]' ([math]::Max(1, $count))
    $runLength = 0
    for ($i = 0; $i -lt $count; $i++) {
        $low = 1
        $high = $runLength
        while ($low -le $high) {
            $mid = [int][math]::Floor(($low + $high) / 2)
            if ($currentRanks[$tailIndex[$mid]] -lt $currentRanks[$i]) { $low = $mid + 1 } else { $high = $mid - 1 }
        }
        $previousIndex[$i] = if ($low -gt 1) { $tailIndex[$low - 1] } else { -1 }
        $tailIndex[$low] = $i
        if ($low -gt $runLength) { $runLength = $low }
    }
    $keep = New-Object 'bool[]' ([math]::Max(1, $ShownOrder.Count))
    $walk = if ($runLength -gt 0) { $tailIndex[$runLength] } else { -1 }
    while ($walk -ge 0) {
        $keep[$currentRanks[$walk]] = $true
        $walk = $previousIndex[$walk]
    }

    # Every other shown row goes right after the shown row ranked before it.
    $moved = 0
    for ($rank = 0; $rank -lt $ShownOrder.Count; $rank++) {
        if ($keep[$rank]) { continue }
        $row = $ShownOrder[$rank]
        $Children.Remove($row)
        $insertAt = if ($rank -eq 0) { 0 } else { $Children.IndexOf($ShownOrder[$rank - 1]) + 1 }
        $Children.Insert($insertAt, $row)
        $moved++
    }
    return $moved
}

function ConvertTo-WingetterIconBitmap {
    # A frozen 20 px bitmap from PNG bytes, safe to share between rows.
    param([byte[]]$Bytes)

    $bitmapStream = New-Object System.IO.MemoryStream (, $Bytes)
    try {
        $bitmap = New-Object System.Windows.Media.Imaging.BitmapImage
        $bitmap.BeginInit()
        $bitmap.CacheOption = [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad
        $bitmap.StreamSource = $bitmapStream
        $bitmap.DecodePixelWidth = 20
        $bitmap.DecodePixelHeight = 20
        $bitmap.EndInit()
        $bitmap.Freeze()
        return $bitmap
    } finally {
        $bitmapStream.Dispose()
    }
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
        AccentPrimary = "#3f57c5"; AccentPrimaryHover = "#3047ad"
        ProgressBg = "#e4ecf4"; ProgressText = "#1c3246"
        SecBtnBg = "#f5f7fc"; SecBtnBorder = "#8fa0b8"; SecBtnText = "#22364d"
        CheckboxText = "#22384d"
        SearchBg = "#ffffff"; SearchBorder = "#899ab1"; SearchText = "#12243b"; SearchPlaceholder = "#5c6f86"; SearchFocus = "#3f57c5"
        CountText = "#1c3246"
        GroupBtnBg = "#eef4fa"; GroupBtnBorder = "#d2dde8"; GroupBtnText = "#22384d"
        ComboBg = "#ffffff"; ComboBorder = "#899ab1"; ComboPopupBg = "#ffffff"; ComboArrow = "#53677f"
        ComboItemHover = "#edf2fb"; ComboItemText = "#17243a"; ComboDisabledText = "#667a91"
        ScrollThumbBg = "#8fa2ba"; ScrollThumbHover = "#6f849f"
        DividerColor = "#a8b6ca"; CountBadgeBg = "#e8edf6"; CountBadgeText = "#465b72"
        ChkBorder = "#6f829b"; ChkBorderHover = "#3f57c5"; ChkMark = "#3f57c5"; ChkText = "#22364d"
        SearchIcon = "#53677f"
        SidebarBg = "#f6f8fc"; SidebarText = "#2e435a"; SidebarHover = "#e9eef8"; SidebarActive = "#dce5fb"
        SidebarBorder = "#9eacc0"; SidebarCountText = "#52667d"; SidebarSubtitle = "#52667d"
        LogBg = "#f8fbff"; LogBorder = "#dbe6f0"; LogSuccess = "#198754"; LogFail = "#dc3545"; LogSkip = "#b7791f"; LogText = "#1f3447"; LogEntryBg = "#ffffff"
        InstalledDot = "#1aa56b"; InstalledBadgeBg = "#e7f8ef"; InstalledBadgeText = "#167d53"
        PinBadgeBg = "#fef3cd"; PinBadgeBorder = "#e0c97a"; PinBadgeText = "#856404"
        UpdateBtnBg = "#fff4e6"; UpdateBtnHover = "#ffe6c7"; UpdateBtnText = "#8a4300"; UpdateBtnBorder = "#e9b97a"; BtnDisabledBg = "#9aa9bc"
        CollapseArrow = "#6e8296"
        EmptyStateBg = "#ffffff"; EmptyStateBorder = "#dbe6f0"; EmptyStateTitle = "#12263a"; EmptyStateText = "#60778b"
        SurfaceBg = "#f8faff"; SurfaceRaisedBg = "#ffffff"; SurfaceBorder = "#a8b6ca"
        PrimaryText = "#17243a"; SecondaryText = "#50637a"; AccentText = "#314aa8"
        HoverOverlay = "#0b1a33"; FocusRing = "#2f49c0"; ChkFill = "#3f57c5"; ChkMarkOnFill = "#ffffff"; SectionLabel = "#50637a"
        HeaderPillBg = "#1b2540"; HeaderPillBorder = "#3a4a6b"; HeaderPillText = "#e3e9f6"; HeaderAccent = "#9db5ff"
        HeaderTitleStart = "#ffffff"; HeaderTitleEnd = "#d6e2ee"
        AccentBarStart = "#2563eb"; AccentBarMid = "#60a5fa"; AccentBarEnd = "#16a34a"
        LogSuccessBg = "#ecfaf2"; LogWarnBg = "#fff8ea"; LogFailBg = "#fdf0f2"; LogNeutralBg = "#f4f7fb"
        OnAccentText = "#ffffff"
    }
    Dark = @{
        WindowBg = "#080b14"; HeaderBg = "#0b1020"; HeaderText = "#f8f9ff"; HeaderSubText = "#aeb9ce"
        ToolbarBg = "#0e1526"; ToolbarBorder = "#435572"
        CategoryCardBg = "#111a2d"; CategoryCardBorder = "#52688b"
        CategoryHeaderBg = "#16223a"; CategoryHeaderBorder = "#52688b"
        CategoryTitle = "#9db5ff"; CategoryAllText = "#b0bdd2"
        AppText = "#f1f4fb"; AppSubtleText = "#aebbd0"; AppHoverBg = "#192744"; AppSelectedBg = "#1d3058"
        FooterBg = "#0e1526"; FooterBorder = "#435572"; FooterText = "#aebbd0"
        AccentPrimary = "#4c63d2"; AccentPrimaryHover = "#3c51b7"
        ProgressBg = "#132132"; ProgressText = "#c8d8e8"
        SecBtnBg = "#151f35"; SecBtnBorder = "#52688b"; SecBtnText = "#e4eaf6"
        CheckboxText = "#dbe7f1"
        SearchBg = "#0a1020"; SearchBorder = "#52688b"; SearchText = "#f3f6fc"; SearchPlaceholder = "#9baac2"; SearchFocus = "#8ca6ff"
        CountText = "#dce8f3"
        GroupBtnBg = "#102133"; GroupBtnBorder = "#23374c"; GroupBtnText = "#dbe7f1"
        ComboBg = "#0a1020"; ComboBorder = "#52688b"; ComboPopupBg = "#111a2d"; ComboArrow = "#a5b3c9"
        ComboItemHover = "#192744"; ComboItemText = "#edf1f9"; ComboDisabledText = "#8090aa"
        ScrollThumbBg = "#52688b"; ScrollThumbHover = "#6d86ad"
        DividerColor = "#435572"; CountBadgeBg = "#1a2741"; CountBadgeText = "#b6c2d6"
        ChkBorder = "#61799f"; ChkBorderHover = "#9db5ff"; ChkMark = "#9db5ff"; ChkText = "#edf1f9"
        SearchIcon = "#a5b3c9"
        SidebarBg = "#0b1020"; SidebarText = "#c4cee0"; SidebarHover = "#17243e"; SidebarActive = "#20345f"
        SidebarBorder = "#435572"; SidebarCountText = "#9cabc2"; SidebarSubtitle = "#9cabc2"
        LogBg = "#071019"; LogBorder = "#1d2a3a"; LogSuccess = "#2dd58f"; LogFail = "#ff6b6b"; LogSkip = "#ffbf69"; LogText = "#dbe7f2"; LogEntryBg = "#0d1825"
        InstalledDot = "#1fd389"; InstalledBadgeBg = "#103526"; InstalledBadgeText = "#78ddb1"
        PinBadgeBg = "#3a2a10"; PinBadgeBorder = "#604315"; PinBadgeText = "#ffbf69"
        UpdateBtnBg = "#2a1d0f"; UpdateBtnHover = "#3a2812"; UpdateBtnText = "#ffc77d"; UpdateBtnBorder = "#7a5322"; BtnDisabledBg = "#4d5b71"
        CollapseArrow = "#6f879e"
        EmptyStateBg = "#0b1724"; EmptyStateBorder = "#1f3145"; EmptyStateTitle = "#f0f6fb"; EmptyStateText = "#90a4b8"
        SurfaceBg = "#0e1526"; SurfaceRaisedBg = "#111a2d"; SurfaceBorder = "#52688b"
        PrimaryText = "#f1f4fb"; SecondaryText = "#aebbd0"; AccentText = "#9db5ff"
        HoverOverlay = "#ffffff"; FocusRing = "#9db5ff"; ChkFill = "#9db5ff"; ChkMarkOnFill = "#0b1020"; SectionLabel = "#9cabc2"
        HeaderPillBg = "#151f35"; HeaderPillBorder = "#52688b"; HeaderPillText = "#dce4f4"; HeaderAccent = "#9db5ff"
        HeaderTitleStart = "#8cd2ff"; HeaderTitleEnd = "#d3f1ff"
        AccentBarStart = "#3da4ff"; AccentBarMid = "#7dd3fc"; AccentBarEnd = "#22c55e"
        LogSuccessBg = "#183a2c"; LogWarnBg = "#3d3119"; LogFailBg = "#3d2024"; LogNeutralBg = "#132132"
        OnAccentText = "#ffffff"
    }
}
$Script:BaseThemes = $Script:Themes
$Script:WingetterHighContrast = $false

# A Windows contrast theme replaces both palettes with one built from the
# user's system colors. Surfaces take the window color, text and borders the
# window text color, and accents the highlight pair. Row hover and selection
# stay on the window color, since text on them keeps the window text color.
function New-WingetterHighContrastTheme {
    $toHex = { param([System.Windows.Media.Color]$color) "#{0:x2}{1:x2}{2:x2}" -f $color.R, $color.G, $color.B }
    $windowColor = & $toHex ([System.Windows.SystemColors]::WindowColor)
    $textColor = & $toHex ([System.Windows.SystemColors]::WindowTextColor)
    $highlight = & $toHex ([System.Windows.SystemColors]::HighlightColor)
    $highlightText = & $toHex ([System.Windows.SystemColors]::HighlightTextColor)
    $grayText = & $toHex ([System.Windows.SystemColors]::GrayTextColor)
    $special = @{
        AccentPrimary = $highlight; AccentPrimaryHover = $highlight; FocusRing = $highlight; SearchFocus = $highlight
        ChkFill = $highlight; ChkMark = $highlight; ChkBorderHover = $highlight; ScrollThumbHover = $highlight
        AccentBarStart = $highlight; AccentBarMid = $highlight; AccentBarEnd = $highlight; HoverOverlay = $highlight
        ChkMarkOnFill = $highlightText; OnAccentText = $highlightText
        ScrollThumbBg = $textColor; BtnDisabledBg = $grayText; ComboDisabledText = $grayText
    }
    $theme = @{}
    foreach ($key in $Script:BaseThemes["Dark"].Keys) {
        $theme[$key] = if ($special.ContainsKey($key)) {
            $special[$key]
        } elseif ($key -like "*Bg" -or $key -like "*Hover" -or $key -like "*Active") {
            $windowColor
        } else {
            $textColor
        }
    }
    return $theme
}

# Points $Script:Themes at the contrast palette while a contrast theme is on,
# and back at the normal palettes when it's off.
function Update-WingetterThemeSet {
    param([bool]$HighContrast)
    $Script:WingetterHighContrast = $HighContrast
    if ($HighContrast) {
        $contrastTheme = New-WingetterHighContrastTheme
        $Script:Themes = @{ Dark = $contrastTheme; Light = $contrastTheme }
    } else {
        $Script:Themes = $Script:BaseThemes
    }
    return $Script:Themes
}

# Dialogs set their own colors, so under a contrast theme every brush set on
# an element of the tree is swapped for its system color: accent fills for
# the highlight pair, other fills for the window color, text and borders for
# the window text color. Transparent fills stay transparent.
function Set-WingetterHighContrastColors {
    param([System.Windows.DependencyObject]$Root)
    if ($null -eq $Root) { return }
    $accentFills = @("#FF4C63D2", "#FF3F57C5", "#FF3C51B7", "#FF3047AD")
    $pending = [System.Collections.Generic.Stack[object]]::new()
    $pending.Push(@($Root, $false))
    while ($pending.Count -gt 0) {
        $entry = $pending.Pop()
        $node = $entry[0]
        $onAccent = [bool]$entry[1]
        $fillProperty = $null
        $foregroundProperty = $null
        $borderProperty = $null
        if ($node -is [System.Windows.Controls.Control]) {
            $fillProperty = [System.Windows.Controls.Control]::BackgroundProperty
            $foregroundProperty = [System.Windows.Controls.Control]::ForegroundProperty
            $borderProperty = [System.Windows.Controls.Control]::BorderBrushProperty
        } elseif ($node -is [System.Windows.Controls.Border]) {
            $fillProperty = [System.Windows.Controls.Border]::BackgroundProperty
            $borderProperty = [System.Windows.Controls.Border]::BorderBrushProperty
        } elseif ($node -is [System.Windows.Controls.Panel]) {
            $fillProperty = [System.Windows.Controls.Panel]::BackgroundProperty
        } elseif ($node -is [System.Windows.Controls.TextBlock]) {
            $foregroundProperty = [System.Windows.Controls.TextBlock]::ForegroundProperty
        }
        if ($fillProperty) {
            $fill = $node.ReadLocalValue($fillProperty)
            if ($fill -is [System.Windows.Media.SolidColorBrush] -and $fill.Color.A -gt 0) {
                $isAccentFill = $accentFills -contains $fill.Color.ToString()
                if ($isAccentFill) { $onAccent = $true }
                $node.SetValue($fillProperty, $(if ($isAccentFill) { [System.Windows.SystemColors]::HighlightBrush } else { [System.Windows.SystemColors]::WindowBrush }))
            } elseif ($fill -is [System.Windows.Media.GradientBrush]) {
                $node.SetValue($fillProperty, [System.Windows.SystemColors]::WindowBrush)
            }
        }
        if ($foregroundProperty -and $node.ReadLocalValue($foregroundProperty) -is [System.Windows.Media.Brush]) {
            $node.SetValue($foregroundProperty, $(if ($onAccent) { [System.Windows.SystemColors]::HighlightTextBrush } else { [System.Windows.SystemColors]::WindowTextBrush }))
        }
        if ($borderProperty) {
            $border = $node.ReadLocalValue($borderProperty)
            if ($border -is [System.Windows.Media.SolidColorBrush] -and $border.Color.A -gt 0) {
                $node.SetValue($borderProperty, $(if ($onAccent) { [System.Windows.SystemColors]::HighlightBrush } else { [System.Windows.SystemColors]::WindowTextBrush }))
            }
        }
        if ($node -is [System.Windows.Media.Visual] -or $node -is [System.Windows.Media.Media3D.Visual3D]) {
            $childCount = [System.Windows.Media.VisualTreeHelper]::GetChildrenCount($node)
            for ($childIndex = 0; $childIndex -lt $childCount; $childIndex++) {
                $pending.Push(@([System.Windows.Media.VisualTreeHelper]::GetChild($node, $childIndex), $onAccent))
            }
        }
    }
}

function Get-WingetterLogRowBackground {
    # The tint behind one log row: green for success, amber for skipped or
    # unchanged, red for failures. New rows and a theme switch both use it.
    param([hashtable]$Theme, [string]$StatusKind)
    switch ($StatusKind) {
        "SUCCESS" { return $Theme["LogSuccessBg"] }
        "DOWNLOADED" { return $Theme["LogSuccessBg"] }
        "UP TO DATE" { return $Theme["LogWarnBg"] }
        "CANCELLED" { return $Theme["LogWarnBg"] }
        "FAILED" { return $Theme["LogFailBg"] }
        "ERROR" { return $Theme["LogFailBg"] }
        default { return $Theme["LogNeutralBg"] }
    }
}

function Get-WingetterDialogResourceXaml {
    # Shared look for every dialog: rounded buttons with hover and press
    # feedback, a keyboard-only focus ring, filled checkboxes and a themed
    # caret. Buttons keep whatever colors the dialog sets on them, because the
    # template binds to them; only the chrome and the states come from here.
    param([bool]$IsDark)
    $t = $Script:Themes[$(if ($IsDark) { "Dark" } else { "Light" })]
    @"
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
    <Style x:Key="DialogFocusRing">
        <Setter Property="Control.Template">
            <Setter.Value>
                <ControlTemplate>
                    <Border Margin="-3" CornerRadius="10" BorderThickness="2" BorderBrush="$($t.FocusRing)" SnapsToDevicePixels="True"/>
                </ControlTemplate>
            </Setter.Value>
        </Setter>
    </Style>
    <Style x:Key="DialogFocusRingSmall">
        <Setter Property="Control.Template">
            <Setter.Value>
                <ControlTemplate>
                    <Border Margin="-3,-2" CornerRadius="6" BorderThickness="2" BorderBrush="$($t.FocusRing)" SnapsToDevicePixels="True"/>
                </ControlTemplate>
            </Setter.Value>
        </Setter>
    </Style>
    <Style TargetType="Button">
        <Setter Property="Background" Value="$($t.SecBtnBg)"/>
        <Setter Property="Foreground" Value="$($t.SecBtnText)"/>
        <Setter Property="BorderBrush" Value="$($t.SecBtnBorder)"/>
        <Setter Property="BorderThickness" Value="1"/>
        <Setter Property="Padding" Value="16,8"/>
        <Setter Property="MinHeight" Value="34"/>
        <Setter Property="Cursor" Value="Hand"/>
        <Setter Property="FocusVisualStyle" Value="{StaticResource DialogFocusRing}"/>
        <Setter Property="Template">
            <Setter.Value>
                <ControlTemplate TargetType="Button">
                    <Grid>
                        <Border x:Name="bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="8" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center" RecognizesAccessKey="True"/>
                        </Border>
                        <Border x:Name="hover" Background="$($t.HoverOverlay)" CornerRadius="8" Opacity="0" IsHitTestVisible="False"/>
                    </Grid>
                    <ControlTemplate.Triggers>
                        <Trigger Property="IsMouseOver" Value="True">
                            <Setter TargetName="hover" Property="Opacity" Value="0.08"/>
                        </Trigger>
                        <Trigger Property="IsPressed" Value="True">
                            <Setter TargetName="hover" Property="Opacity" Value="0.16"/>
                        </Trigger>
                        <Trigger Property="IsEnabled" Value="False">
                            <Setter TargetName="bd" Property="Opacity" Value="0.45"/>
                        </Trigger>
                    </ControlTemplate.Triggers>
                </ControlTemplate>
            </Setter.Value>
        </Setter>
    </Style>
    <Style x:Key="DialogPrimaryButton" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
        <Setter Property="Background" Value="$($t.AccentPrimary)"/>
        <Setter Property="Foreground" Value="$($t.OnAccentText)"/>
        <Setter Property="BorderBrush" Value="$($t.AccentPrimary)"/>
        <Setter Property="FontWeight" Value="SemiBold"/>
    </Style>
    <Style TargetType="CheckBox">
        <Setter Property="Foreground" Value="$($t.ChkText)"/>
        <Setter Property="FocusVisualStyle" Value="{StaticResource DialogFocusRingSmall}"/>
        <Setter Property="Template">
            <Setter.Value>
                <ControlTemplate TargetType="CheckBox">
                    <StackPanel Orientation="Horizontal" VerticalAlignment="Center" Background="Transparent">
                        <Border x:Name="box" Width="18" Height="18" Background="Transparent" BorderBrush="$($t.ChkBorder)" BorderThickness="1.5" CornerRadius="4" VerticalAlignment="Center">
                            <Path x:Name="mark" Data="M3.5,8.5 L6.8,11.8 L13,5" Stroke="$($t.ChkMarkOnFill)" StrokeThickness="2" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round" Visibility="Collapsed"/>
                        </Border>
                        <ContentPresenter Margin="8,0,0,0" VerticalAlignment="Center" RecognizesAccessKey="True"/>
                    </StackPanel>
                    <ControlTemplate.Triggers>
                        <Trigger Property="IsChecked" Value="True">
                            <Setter TargetName="mark" Property="Visibility" Value="Visible"/>
                            <Setter TargetName="box" Property="Background" Value="$($t.ChkFill)"/>
                            <Setter TargetName="box" Property="BorderBrush" Value="$($t.ChkFill)"/>
                        </Trigger>
                        <Trigger Property="IsMouseOver" Value="True">
                            <Setter TargetName="box" Property="BorderBrush" Value="$($t.ChkBorderHover)"/>
                        </Trigger>
                        <Trigger Property="IsEnabled" Value="False">
                            <Setter Property="Opacity" Value="0.5"/>
                        </Trigger>
                    </ControlTemplate.Triggers>
                </ControlTemplate>
            </Setter.Value>
        </Setter>
    </Style>
    <Style x:Key="DialogThumb" TargetType="Thumb">
        <Setter Property="Template">
            <Setter.Value>
                <ControlTemplate TargetType="Thumb">
                    <Border x:Name="tb" Background="$($t.ScrollThumbBg)" CornerRadius="4" Margin="1"/>
                    <ControlTemplate.Triggers>
                        <Trigger Property="IsMouseOver" Value="True">
                            <Setter TargetName="tb" Property="Background" Value="$($t.ScrollThumbHover)"/>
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
                                <Track.Thumb><Thumb Style="{StaticResource DialogThumb}"/></Track.Thumb>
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
                                <Track.Thumb><Thumb Style="{StaticResource DialogThumb}"/></Track.Thumb>
                            </Track>
                        </ControlTemplate>
                    </Setter.Value>
                </Setter>
            </Trigger>
        </Style.Triggers>
    </Style>
    <Style TargetType="TextBox">
        <Setter Property="CaretBrush" Value="$($t.PrimaryText)"/>
        <Setter Property="SelectionBrush" Value="$($t.AccentPrimary)"/>
        <Setter Property="Template">
            <Setter.Value>
                <ControlTemplate TargetType="TextBox">
                    <Border x:Name="bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="6" SnapsToDevicePixels="True">
                        <ScrollViewer x:Name="PART_ContentHost" Padding="{TemplateBinding Padding}" Focusable="False"/>
                    </Border>
                    <ControlTemplate.Triggers>
                        <Trigger Property="IsMouseOver" Value="True">
                            <Setter TargetName="bd" Property="BorderBrush" Value="$($t.ChkBorderHover)"/>
                        </Trigger>
                        <Trigger Property="IsKeyboardFocused" Value="True">
                            <Setter TargetName="bd" Property="BorderBrush" Value="$($t.FocusRing)"/>
                        </Trigger>
                        <Trigger Property="IsEnabled" Value="False">
                            <Setter TargetName="bd" Property="Opacity" Value="0.5"/>
                        </Trigger>
                    </ControlTemplate.Triggers>
                </ControlTemplate>
            </Setter.Value>
        </Setter>
    </Style>
</ResourceDictionary>
"@
}

function Add-WingetterDialogStyles {
    # Call right after creating a dialog window, before its content is built.
    param([System.Windows.Window]$Window, [bool]$IsDark)
    if ($null -eq $Window) { return }
    $dictionary = [System.Windows.Markup.XamlReader]::Parse((Get-WingetterDialogResourceXaml -IsDark $IsDark))
    [void]$Window.Resources.MergedDictionaries.Add($dictionary)
    if ($Script:WingetterHighContrast) {
        # Recolor once the content is built, and again for list rows a
        # scroll brings into view.
        $Window.Add_Loaded({ Set-WingetterHighContrastColors -Root $args[0] })
        $Window.AddHandler([System.Windows.Controls.ScrollViewer]::ScrollChangedEvent, [System.Windows.Controls.ScrollChangedEventHandler]{
            Set-WingetterHighContrastColors -Root $args[1].OriginalSource
        })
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

    $win = New-Object System.Windows.Window
    $win.Title = "Source Policy Editor"
    $win.Width = 640
    $win.Height = 500
    $win.MinWidth = 520
    $win.MinHeight = 420
    $win.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterScreen
    $win.Background = $bc.ConvertFromString($winBg)
    Add-WingetterDialogStyles -Window $win -IsDark $IsDark
    $win.FontFamily = [System.Windows.Media.FontFamily]::new("Segoe UI")
    if ($Owner) { $win.Owner = $Owner; $win.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterOwner }

    $root = New-Object System.Windows.Controls.DockPanel
    $root.Margin = [System.Windows.Thickness]::new(22)
    $win.Content = $root

    $title = New-Object System.Windows.Controls.TextBlock
    $title.Text = "Corporate source policy"
    $title.FontSize = 18; $title.FontWeight = [System.Windows.FontWeights]::SemiBold
    $title.Foreground = $bc.ConvertFromString($titleFg)
    $title.Margin = [System.Windows.Thickness]::new(0, 0, 0, 4)
    [System.Windows.Controls.DockPanel]::SetDock($title, [System.Windows.Controls.Dock]::Top)
    [void]$root.Children.Add($title)

    $subtitle = New-Object System.Windows.Controls.TextBlock
    $subtitle.Text = "Choose which sources packages may come from, and add private REST sources."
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
    $saveBtn.Content = "Save policy"
    $saveBtn.Margin = [System.Windows.Thickness]::new(0, 0, 8, 0); $saveBtn.IsDefault = $true
    $saveBtn.Style = $win.FindResource("DialogPrimaryButton")
    [void]$buttonBar.Children.Add($saveBtn)

    $cancelBtn = New-Object System.Windows.Controls.Button
    $cancelBtn.Content = "Cancel"
    $cancelBtn.IsCancel = $true
    [void]$buttonBar.Children.Add($cancelBtn)

    $scroll = New-Object System.Windows.Controls.ScrollViewer
    $scroll.VerticalScrollBarVisibility = [System.Windows.Controls.ScrollBarVisibility]::Auto
    [void]$root.Children.Add($scroll)

    $form = New-Object System.Windows.Controls.StackPanel
    $form.Margin = [System.Windows.Thickness]::new(0, 0, 8, 0)
    $scroll.Content = $form

    $NewLabel = { param([string]$Text)
        $lbl = New-Object System.Windows.Controls.TextBlock
        $lbl.Text = $Text; $lbl.FontSize = 12; $lbl.FontWeight = [System.Windows.FontWeights]::SemiBold; $lbl.Foreground = $bc.ConvertFromString($labelFg)
        $lbl.Margin = [System.Windows.Thickness]::new(0, 14, 0, 6)
        $lbl
    }

    $corpCheck = New-Object System.Windows.Controls.CheckBox
    $corpCheck.Content = "Enforce trusted source policy (refuse packages from sources not listed below)"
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
            if ([string]::IsNullOrWhiteSpace($name)) { [void]$errors.Add("A source name can't be empty."); continue }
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
            if ([string]::IsNullOrWhiteSpace($name)) { [void]$errors.Add("A private source name can't be empty."); continue }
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

    $win = New-Object System.Windows.Window
    $win.Title = "Update Policy Editor"
    $win.Width = 600
    $win.Height = 510
    $win.MinWidth = 480
    $win.MinHeight = 400
    $win.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterScreen
    $win.Background = $bc.ConvertFromString($winBg)
    Add-WingetterDialogStyles -Window $win -IsDark $IsDark
    $win.FontFamily = [System.Windows.Media.FontFamily]::new("Segoe UI")
    if ($Owner) { $win.Owner = $Owner; $win.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterOwner }

    $root = New-Object System.Windows.Controls.DockPanel
    $root.Margin = [System.Windows.Thickness]::new(22)
    $win.Content = $root

    $title = New-Object System.Windows.Controls.TextBlock
    $title.Text = "Scheduled update policy"
    $title.FontSize = 18; $title.FontWeight = [System.Windows.FontWeights]::SemiBold
    $title.Foreground = $bc.ConvertFromString($titleFg)
    $title.Margin = [System.Windows.Thickness]::new(0, 0, 0, 4)
    [System.Windows.Controls.DockPanel]::SetDock($title, [System.Windows.Controls.Dock]::Top)
    [void]$root.Children.Add($title)

    $subtitle = New-Object System.Windows.Controls.TextBlock
    $subtitle.Text = "Hold updates back until a date, cap how often they can be put off, and set when checks may run."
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
    $saveBtn.Content = "Save policy"
    $saveBtn.Margin = [System.Windows.Thickness]::new(0, 0, 8, 0); $saveBtn.IsDefault = $true
    $saveBtn.Style = $win.FindResource("DialogPrimaryButton")
    [void]$buttonBar.Children.Add($saveBtn)

    $cancelBtn = New-Object System.Windows.Controls.Button
    $cancelBtn.Content = "Cancel"
    $cancelBtn.IsCancel = $true
    [void]$buttonBar.Children.Add($cancelBtn)

    $scroll = New-Object System.Windows.Controls.ScrollViewer
    $scroll.VerticalScrollBarVisibility = [System.Windows.Controls.ScrollBarVisibility]::Auto
    [void]$root.Children.Add($scroll)

    $form = New-Object System.Windows.Controls.StackPanel
    $form.Margin = [System.Windows.Thickness]::new(0, 0, 8, 0)
    $scroll.Content = $form

    $NewLabel = { param([string]$Text)
        $lbl = New-Object System.Windows.Controls.TextBlock
        $lbl.Text = $Text; $lbl.FontSize = 12; $lbl.FontWeight = [System.Windows.FontWeights]::SemiBold; $lbl.Foreground = $bc.ConvertFromString($labelFg)
        $lbl.Margin = [System.Windows.Thickness]::new(0, 14, 0, 6)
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

    [void]$form.Children.Add((& $NewLabel "Hold all updates until (UTC, for example 2026-08-01T00:00:00Z, or leave empty)"))
    $globalNotBeforeBox = & $NewTextBox ([string]$Policy.GlobalNotBeforeUtc) "Global not-before UTC"
    [void]$form.Children.Add($globalNotBeforeBox)

    [void]$form.Children.Add((& $NewLabel "Max deferrals per package (0 means no limit)"))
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
        param($changedElement)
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
    $listBd    = if ($IsDark) { "#52688b" } else { "#a8b6ca" }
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
    Add-WingetterDialogStyles -Window $window -IsDark $IsDark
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

    $listFrame = New-Object System.Windows.Controls.Border
    $listFrame.Background = $bc.ConvertFromString($scrollBg)
    $listFrame.BorderBrush = $bc.ConvertFromString($listBd)
    $listFrame.BorderThickness = [System.Windows.Thickness]::new(1)
    $listFrame.CornerRadius = [System.Windows.CornerRadius]::new(10)
    $listFrame.Padding = [System.Windows.Thickness]::new(14, 10, 14, 10)
    [void]$root.Children.Add($listFrame)
    $scroll = New-Object System.Windows.Controls.ScrollViewer
    $scroll.VerticalScrollBarVisibility = [System.Windows.Controls.ScrollBarVisibility]::Auto
    $listFrame.Child = $scroll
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

function Get-WingetterRunPlanStatusLabel {
    # Plain words for a run plan row's right-hand status, instead of the raw codes.
    param([object]$Item)
    if ([bool]$Item.CanRun) {
        switch ([string]$Item.PlannedAction) {
            "Upgrade" { return "Will update" }
            "Uninstall" { return "Will uninstall" }
            default { return "Will install" }
        }
    }
    switch ([string]$Item.Status) {
        "NOT_INSTALLED" { return "Not installed" }
        "CURRENT" { return "Already current" }
        "INSTALLED_CURRENT" { return "Already installed" }
        "INSTALLED_UPDATE_AVAILABLE" { return "Installed, update available" }
        "BLOCKED" { return "Blocked by policy" }
        "UNRESOLVED" { return "Unknown package" }
        "PINNED" { return "Pinned" }
        default { return "Skipped" }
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
    $rowBorder = if ($IsDark) { "#52688b" } else { "#a8b6ca" }
    $rowBgRun  = if ($IsDark) { "#111a2d" } else { "#ffffff" }
    $rowBgSkip = if ($IsDark) { "#151f35" } else { "#f5f7fc" }
    $nameFg    = if ($IsDark) { "#f1f4fb" } else { "#17243a" }
    $reasonOk  = if ($IsDark) { "#9db5ff" } else { "#314aa8" }
    $reasonWarn = if ($IsDark) { "#ffbf69" } else { "#b7791f" }
    $statusOk  = if ($IsDark) { "#78ddb1" } else { "#198754" }
    $window = New-Object System.Windows.Window
    $window.Title = "Review Wingetter Run Plan"
    $window.Width = 860
    $window.Height = 560
    $window.MinWidth = 720
    $window.MinHeight = 440
    $window.WindowStartupLocation = [System.Windows.WindowStartupLocation]::CenterScreen
    $window.Background = $bc.ConvertFromString($winBg)
    Add-WingetterDialogStyles -Window $window -IsDark $IsDark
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
    $title.Text = "Review the run plan"
    $title.FontSize = 20
    $title.FontWeight = [System.Windows.FontWeights]::SemiBold
    $title.Foreground = $bc.ConvertFromString($titleFg)
    [void]$header.Children.Add($title)

    $summary = New-Object System.Windows.Controls.TextBlock
    $summary.Margin = [System.Windows.Thickness]::new(0, 6, 0, 0)
    $summary.FontSize = 12
    $summary.Foreground = $bc.ConvertFromString($subtleFg)
    $summary.Text = "$($RunPlan.Summary.runnable) runnable, $($RunPlan.Summary.skipped) skipped, $($RunPlan.Summary.blocked) blocked, $($RunPlan.Summary.current) current. Untick anything you want to leave out."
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
    $runButton.Content = "Run selected"
    $runButton.Margin = [System.Windows.Thickness]::new(0, 0, 8, 0)
    $runButton.IsDefault = $true
    $runButton.Style = $window.FindResource("DialogPrimaryButton")
    [void]$buttonBar.Children.Add($runButton)

    $cancelButton = New-Object System.Windows.Controls.Button
    $cancelButton.Content = "Cancel"
    $cancelButton.IsCancel = $true
    [void]$buttonBar.Children.Add($cancelButton)

    # Each package row is its own card, so the list sits on the window background.
    $scroll = New-Object System.Windows.Controls.ScrollViewer
    $scroll.VerticalScrollBarVisibility = [System.Windows.Controls.ScrollBarVisibility]::Auto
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
        $nameText.Text = "$($item.Name)  ($($item.PackageId))"
        $nameText.Foreground = $bc.ConvertFromString($nameFg)
        $nameText.FontWeight = [System.Windows.FontWeights]::SemiBold
        $nameText.TextWrapping = [System.Windows.TextWrapping]::Wrap
        [void]$textStack.Children.Add($nameText)

        $detailText = New-Object System.Windows.Controls.TextBlock
        $itemOptionsSummary = if ($item.PSObject.Properties["InstallOptionsSummary"]) { [string]$item.InstallOptionsSummary } else { "" }
        $optionsText = if (![string]::IsNullOrWhiteSpace($itemOptionsSummary)) { "  Options: $itemOptionsSummary" } else { "" }
        $detailParts = [System.Collections.Generic.List[string]]::new()
        if ($item.SourceName) { $detailParts.Add("Source: $($item.SourceName)") }
        if ($item.InstalledVersion) { $detailParts.Add("Installed: $($item.InstalledVersion)") }
        if ($item.AvailableVersion) { $detailParts.Add("Available: $($item.AvailableVersion)") }
        if ($item.PinStatus -and [string]$item.PinType -ne "None") { $detailParts.Add("Pin: $($item.PinStatus)") }
        $detailText.Text = ($detailParts -join "   ") + $optionsText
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
        $status.Text = Get-WingetterRunPlanStatusLabel -Item $item
        $status.ToolTip = "$($item.PlannedAction) / $($item.Status)"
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

function Get-WingetterUiSmokeThreadCpuMs {
    # CPU time the calling (UI) thread has used. The smoke's speed budgets use
    # it instead of the wall clock, which a busy PC stretches several times
    # over. Returns -1 when the thread can't be found. On PowerShell 7,
    # AppDomain.GetCurrentThreadId returns the managed thread id, which never
    # matches an OS thread, so the id comes from kernel32 there.
    if ($PSVersionTable.PSVersion.Major -ge 6) {
        $nativeThread = 'Wingetter.SmokeNativeThread' -as [type]
        if ($null -eq $nativeThread) {
            Add-Type -Namespace Wingetter -Name SmokeNativeThread -MemberDefinition '[System.Runtime.InteropServices.DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();'
            $nativeThread = 'Wingetter.SmokeNativeThread' -as [type]
        }
        $threadId = [int]$nativeThread::GetCurrentThreadId()
    } else {
        $threadId = [System.AppDomain]::GetCurrentThreadId()
    }
    foreach ($thread in [System.Diagnostics.Process]::GetCurrentProcess().Threads) {
        if ($thread.Id -eq $threadId) { return [long]$thread.TotalProcessorTime.TotalMilliseconds }
    }
    return [long]-1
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

    # Render at the window's own DPI. Layout rounds edges to device pixels,
    # so a 96 DPI capture on a scaled display lands some 1 px borders between
    # pixels and washes them out.
    $dpi = [System.Windows.Media.VisualTreeHelper]::GetDpi($Element)
    # A window draws only its client area, which is smaller than ActualWidth
    # and ActualHeight by the frame and title bar, so size the capture to the
    # client content (a scaled layout included).
    $captureWidth = $Element.ActualWidth
    $captureHeight = $Element.ActualHeight
    if ($Element -is [System.Windows.Window] -and $Element.Content -is [System.Windows.FrameworkElement]) {
        $clientContent = $Element.Content
        $clientRect = $clientContent.TransformToAncestor($Element).TransformBounds([System.Windows.Rect]::new(0, 0, $clientContent.ActualWidth, $clientContent.ActualHeight))
        $captureWidth = $clientRect.Right
        $captureHeight = $clientRect.Bottom
    }
    $bitmap = [System.Windows.Media.Imaging.RenderTargetBitmap]::new(
        [int][math]::Ceiling($captureWidth * $dpi.DpiScaleX),
        [int][math]::Ceiling($captureHeight * $dpi.DpiScaleY),
        $dpi.PixelsPerInchX,
        $dpi.PixelsPerInchY,
        [System.Windows.Media.PixelFormats]::Pbgra32
    )
    $drawing = New-Object System.Windows.Media.DrawingVisual
    $context = $drawing.RenderOpen()
    try {
        $brush = New-Object System.Windows.Media.VisualBrush($Element)
        $brush.Stretch = [System.Windows.Media.Stretch]::Fill
        # Map exactly that rectangle. With the default bounding-box mapping,
        # Fill stretched the client area over the whole window size.
        $brush.ViewboxUnits = [System.Windows.Media.BrushMappingMode]::Absolute
        $brush.Viewbox = [System.Windows.Rect]::new(0, 0, $captureWidth, $captureHeight)
        $context.DrawRectangle($brush, $null, [System.Windows.Rect]::new(0, 0, $captureWidth, $captureHeight))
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
        # Packages ticked on the Library page that aren't in the catalog. Each
        # has an off-screen checkbox in AllCheckboxes too, so every plan,
        # export and group path treats it like a catalog app.
        LibraryCheckboxes = [ordered]@{}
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
        xmlns:sys="clr-namespace:System;assembly=mscorlib"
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
        <SolidColorBrush x:Key="UpdateBtnText" Color="#ffc77d"/>
        <SolidColorBrush x:Key="UpdateBtnBorder" Color="#7a5322"/>
        <SolidColorBrush x:Key="AccentGreenBg" Color="#1fb879"/>
        <SolidColorBrush x:Key="OnAccentText" Color="#ffffff"/>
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
        <SolidColorBrush x:Key="SecBtnBg" Color="#151f35"/>
        <SolidColorBrush x:Key="SecBtnBorder" Color="#52688b"/>
        <SolidColorBrush x:Key="SecBtnText" Color="#e4eaf6"/>
        <SolidColorBrush x:Key="HoverOverlay" Color="#ffffff"/>
        <SolidColorBrush x:Key="FocusRingBrush" Color="#9db5ff"/>
        <SolidColorBrush x:Key="ChkFill" Color="#9db5ff"/>
        <SolidColorBrush x:Key="AppRowHoverBg" Color="#192744"/>
        <SolidColorBrush x:Key="AppRowSelectedBg" Color="#1d3058"/>
        <LinearGradientBrush x:Key="PanelFade" StartPoint="0,0" EndPoint="0,1">
            <GradientStop Color="#000e1526" Offset="0"/>
            <GradientStop Color="#0e1526" Offset="1"/>
        </LinearGradientBrush>
        <!-- Catalog rows: the highlight comes from the row's own checkbox (Tag), so ticking
             a row runs no PowerShell. Selected wins over hover. -->
        <Style x:Key="AppRowBorder" TargetType="Border">
            <Setter Property="Background" Value="Transparent"/>
            <Style.Triggers>
                <Trigger Property="IsMouseOver" Value="True">
                    <Setter Property="Background" Value="{DynamicResource AppRowHoverBg}"/>
                </Trigger>
                <DataTrigger Binding="{Binding Path=Tag.IsChecked, RelativeSource={RelativeSource Self}}" Value="True">
                    <Setter Property="Background" Value="{DynamicResource AppRowSelectedBg}"/>
                </DataTrigger>
            </Style.Triggers>
        </Style>
        <SolidColorBrush x:Key="ChkMarkOnFill" Color="#0b1020"/>
        <SolidColorBrush x:Key="SectionLabelText" Color="#9cabc2"/>
        <SolidColorBrush x:Key="HeaderPillBg" Color="#151f35"/>
        <SolidColorBrush x:Key="HeaderPillBorder" Color="#52688b"/>
        <SolidColorBrush x:Key="HeaderPillText" Color="#dce4f4"/>
        <SolidColorBrush x:Key="HeaderAccentBrush" Color="#9db5ff"/>
        <!-- A scroll thumb never shrinks below half of this, so long lists keep a thumb you can grab. -->
        <sys:Double x:Key="{x:Static SystemParameters.VerticalScrollBarButtonHeightKey}">72</sys:Double>
        <sys:Double x:Key="{x:Static SystemParameters.HorizontalScrollBarButtonWidthKey}">72</sys:Double>
        <!-- Keyboard focus ring. WPF draws it only for keyboard focus, so a mouse click never leaves a highlight behind. -->
        <Style x:Key="FocusRing">
            <Setter Property="Control.Template">
                <Setter.Value>
                    <ControlTemplate>
                        <Border Margin="-3" CornerRadius="12" BorderThickness="2" BorderBrush="{DynamicResource FocusRingBrush}" SnapsToDevicePixels="True"/>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <Style x:Key="SidebarRowButton" TargetType="Button">
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="Padding" Value="12,8,12,8"/>
            <Setter Property="Margin" Value="6,2,6,2"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
            <Setter Property="FocusVisualStyle" Value="{StaticResource FocusRing}"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border Background="{TemplateBinding Background}" CornerRadius="10" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}" VerticalAlignment="Center"/>
                        </Border>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <Style x:Key="FocusRingSmall">
            <Setter Property="Control.Template">
                <Setter.Value>
                    <ControlTemplate>
                        <Border Margin="-3,-2" CornerRadius="6" BorderThickness="2" BorderBrush="{DynamicResource FocusRingBrush}" SnapsToDevicePixels="True"/>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <Style TargetType="TextBox">
            <Setter Property="CaretBrush" Value="{DynamicResource PrimaryText}"/>
            <Setter Property="SelectionBrush" Value="{DynamicResource AccentGreenBg}"/>
        </Style>
        <!-- Toolbar / secondary button style -->
        <Style x:Key="ToolBtn" TargetType="Button">
            <Setter Property="Background" Value="{DynamicResource SecBtnBg}"/>
            <Setter Property="Foreground" Value="{DynamicResource SecBtnText}"/>
            <Setter Property="BorderBrush" Value="{DynamicResource SecBtnBorder}"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Padding" Value="12,8"/>
            <Setter Property="MinHeight" Value="34"/>
            <Setter Property="FontSize" Value="11.5"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="FocusVisualStyle" Value="{StaticResource FocusRing}"/>
            <Setter Property="ToolTipService.ShowOnDisabled" Value="True"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Grid>
                            <Border x:Name="bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="10" Padding="{TemplateBinding Padding}">
                                <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                            </Border>
                            <Border x:Name="hover" Background="{DynamicResource HoverOverlay}" Opacity="0" CornerRadius="10" IsHitTestVisible="False"/>
                            <Border x:Name="press" Background="{DynamicResource HoverOverlay}" Opacity="0" CornerRadius="10" IsHitTestVisible="False"/>
                        </Grid>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Trigger.EnterActions>
                                    <BeginStoryboard><Storyboard><DoubleAnimation Storyboard.TargetName="hover" Storyboard.TargetProperty="Opacity" To="0.07" Duration="0:0:0.12"/></Storyboard></BeginStoryboard>
                                </Trigger.EnterActions>
                                <Trigger.ExitActions>
                                    <BeginStoryboard><Storyboard><DoubleAnimation Storyboard.TargetName="hover" Storyboard.TargetProperty="Opacity" To="0" Duration="0:0:0.12"/></Storyboard></BeginStoryboard>
                                </Trigger.ExitActions>
                                <Setter TargetName="bd" Property="BorderBrush" Value="{DynamicResource ChkBorderHover}"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter TargetName="press" Property="Opacity" Value="0.08"/>
                            </Trigger>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter TargetName="bd" Property="Opacity" Value="0.42"/>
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
                <Border x:Name="hv" Grid.ColumnSpan="2" Background="{DynamicResource HoverOverlay}" Opacity="0" CornerRadius="10" IsHitTestVisible="False"/>
                <Path x:Name="arrow" Grid.Column="1" Fill="{DynamicResource ComboArrow}" HorizontalAlignment="Center" VerticalAlignment="Center" Data="M0,0 L4,4 L8,0 Z"/>
            </Grid>
            <ControlTemplate.Triggers>
                <Trigger Property="IsMouseOver" Value="True">
                    <Setter TargetName="hv" Property="Opacity" Value="0.06"/>
                    <Setter TargetName="bd" Property="BorderBrush" Value="{DynamicResource ChkBorderHover}"/>
                </Trigger>
                <Trigger Property="IsChecked" Value="True">
                    <Setter TargetName="bd" Property="BorderBrush" Value="{DynamicResource ChkBorderHover}"/>
                </Trigger>
            </ControlTemplate.Triggers>
        </ControlTemplate>
        <!-- Full ComboBox ControlTemplate (dark mode safe - popup + togglebutton + items) -->
        <Style TargetType="ComboBox">
            <Setter Property="Foreground" Value="{DynamicResource ComboItemText}"/>
            <Setter Property="SnapsToDevicePixels" Value="True"/>
            <Setter Property="Height" Value="36"/>
            <Setter Property="FocusVisualStyle" Value="{StaticResource FocusRing}"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ComboBox">
                        <Grid>
                            <ToggleButton x:Name="ToggleButton" Template="{StaticResource ComboToggle}" Focusable="False" IsChecked="{Binding IsDropDownOpen, Mode=TwoWay, RelativeSource={RelativeSource TemplatedParent}}" ClickMode="Press"/>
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
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsEnabled" Value="False">
                                <Setter Property="Opacity" Value="0.5"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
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
                            <Trigger Property="IsSelected" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="{DynamicResource ComboItemHover}"/>
                                <Setter Property="FontWeight" Value="SemiBold"/>
                            </Trigger>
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
                        <Border x:Name="tb" Background="{DynamicResource ScrollThumbBg}" CornerRadius="4" Margin="1"/>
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
        <!-- Flat ProgressBar -->
        <Style TargetType="ProgressBar">
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ProgressBar">
                        <Grid>
                            <Border x:Name="PART_Track" Background="{TemplateBinding Background}" CornerRadius="0"/>
                            <Border x:Name="PART_Indicator" HorizontalAlignment="Left" CornerRadius="0" Background="{TemplateBinding Foreground}"/>
                        </Grid>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <!-- Dark CheckBox -->
        <Style TargetType="CheckBox">
            <Setter Property="Foreground" Value="{DynamicResource ChkText}"/>
            <Setter Property="FocusVisualStyle" Value="{StaticResource FocusRingSmall}"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="CheckBox">
                        <StackPanel Orientation="Horizontal" VerticalAlignment="Center" Background="Transparent">
                            <Grid Width="18" Height="18" VerticalAlignment="Center">
                                <Border x:Name="box" Background="Transparent" BorderBrush="{DynamicResource ChkBorder}" BorderThickness="1.5" CornerRadius="4"/>
                                <Border x:Name="fill" Background="{DynamicResource ChkFill}" CornerRadius="4" Padding="1.5" Visibility="Collapsed">
                                    <Path Data="M3.5,8.5 L6.8,11.8 L13,5" Stroke="{DynamicResource ChkMarkOnFill}" StrokeThickness="2" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
                                </Border>
                            </Grid>
                            <ContentPresenter Margin="8,0,0,0" VerticalAlignment="Center" RecognizesAccessKey="True"/>
                        </StackPanel>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsChecked" Value="True">
                                <Setter TargetName="fill" Property="Visibility" Value="Visible"/>
                            </Trigger>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="box" Property="BorderBrush" Value="{DynamicResource ChkBorderHover}"/>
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
            <Setter Property="BorderBrush" Value="Transparent"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="FocusVisualStyle" Value="{StaticResource FocusRing}"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Grid>
                            <Border x:Name="bd" Background="{TemplateBinding Background}" CornerRadius="8" Padding="{TemplateBinding Padding}">
                                <ContentPresenter HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}" VerticalAlignment="Center"/>
                            </Border>
                            <Border x:Name="indicator" Width="3" HorizontalAlignment="Left" Margin="0,8" CornerRadius="0" Background="{TemplateBinding BorderBrush}"/>
                        </Grid>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="bd" Property="Background" Value="{DynamicResource SidebarHover}"/>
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
            <Setter Property="Margin" Value="8,0,0,0"/>
            <Setter Property="VerticalAlignment" Value="Center"/>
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
                    <Border x:Name="NavBrandMark" Width="36" Height="36" HorizontalAlignment="Left" CornerRadius="8" Background="#4c63d2">
                        <TextBlock Text="W" FontSize="20" FontWeight="Bold" Foreground="{DynamicResource OnAccentText}" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                    </Border>
                    <TextBlock x:Name="NavBrandTitle" Text="Wingetter" FontSize="12" FontWeight="SemiBold" Foreground="#f1f4fb" Margin="2,10,0,0"/>
                    <TextBlock x:Name="NavBrandVersion" Text="v$Script:WingetterVersion" FontSize="10.5" Foreground="#9cabc2" Margin="2,2,0,0"/>
                </StackPanel>
                <StackPanel Grid.Row="1">
                    <TextBlock Text="WORKSPACE" FontSize="10.5" FontWeight="SemiBold" Foreground="{DynamicResource SectionLabelText}" Margin="18,2,0,8"/>
                    <Button x:Name="NavExploreBtn" Style="{StaticResource NavBtn}" AutomationProperties.Name="Explore page">
                        <StackPanel Orientation="Horizontal"><TextBlock Text="&#xE80F;" FontFamily="Segoe MDL2 Assets" FontSize="13" Width="20"/><TextBlock Text="Explore" FontSize="11.5"/></StackPanel>
                    </Button>
                    <Button x:Name="NavLibraryBtn" Style="{StaticResource NavBtn}" AutomationProperties.Name="Library page, every WinGet package">
                        <StackPanel Orientation="Horizontal"><TextBlock Text="&#xE8F1;" FontFamily="Segoe MDL2 Assets" FontSize="13" Width="20"/><TextBlock Text="Library" FontSize="11.5"/></StackPanel>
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
                        <Border x:Name="VersionPill" Margin="12,4,0,0" Padding="8,3" CornerRadius="6" VerticalAlignment="Center" Background="{DynamicResource HeaderPillBg}" BorderBrush="{DynamicResource HeaderPillBorder}" BorderThickness="1">
                            <TextBlock x:Name="HeaderVersion" Text="v$Script:WingetterVersion" FontSize="11" FontWeight="SemiBold" Foreground="{DynamicResource HeaderPillText}"/>
                        </Border>
                        <TextBlock x:Name="UpdateNoticeText" Margin="12,0,0,5" VerticalAlignment="Bottom" FontSize="11.5" Visibility="Collapsed"><Hyperlink x:Name="UpdateNoticeLink" Foreground="#8fc4ff" ToolTip="Open the release page in your browser"><Run x:Name="UpdateNoticeRun" Text="A newer Wingetter is available"/></Hyperlink></TextBlock>
                    </StackPanel>
                    <TextBlock x:Name="HeaderSubtitle" Text="Install and update Windows apps from a curated WinGet catalog, and see the plan before anything runs." FontSize="13" Foreground="#8ca0b7" Margin="0,8,0,0"/>
                </StackPanel>
                <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Top">
                    <Border x:Name="CountPill" Height="44" Background="{DynamicResource HeaderPillBg}" BorderBrush="{DynamicResource HeaderPillBorder}" BorderThickness="1" CornerRadius="10" Padding="14,0" Margin="0,0,10,0">
                        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                            <TextBlock x:Name="CountLabel1" Text="Selected" Foreground="{DynamicResource HeaderPillText}" FontSize="12" Margin="0,0,7,0" VerticalAlignment="Center"/>
                            <TextBlock x:Name="SelectedCount" Text="0" Foreground="#2bd28f" FontSize="14" FontWeight="Bold" VerticalAlignment="Center"/>
                        </StackPanel>
                    </Border>
                    <Border x:Name="StatusPill" Height="44" Background="{DynamicResource HeaderPillBg}" BorderBrush="{DynamicResource HeaderPillBorder}" BorderThickness="1" CornerRadius="10" Padding="14,0" Margin="0,0,10,0">
                        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                            <Ellipse x:Name="WinGetDot" Width="10" Height="10" Fill="#ff9d2f" Margin="0,0,8,0" VerticalAlignment="Center"/>
                            <TextBlock x:Name="WinGetStatus" Text="Checking WinGet..." Foreground="{DynamicResource HeaderPillText}" FontSize="12.5" VerticalAlignment="Center"/>
                        </StackPanel>
                    </Border>
                    <Button x:Name="ModeBtn" Width="44" Height="44" Cursor="Hand" ToolTip="Switch between dark and light mode" AutomationProperties.Name="Switch between dark and light mode" FocusVisualStyle="{StaticResource FocusRing}">
                        <Button.Template>
                            <ControlTemplate TargetType="Button">
                                <Grid>
                                    <Border x:Name="modeBorder" Background="{DynamicResource HeaderPillBg}" BorderBrush="{DynamicResource HeaderPillBorder}" BorderThickness="1" CornerRadius="10"/>
                                    <Border x:Name="modeHover" Background="White" CornerRadius="10" Opacity="0"/>
                                    <TextBlock x:Name="modeIcon" Text="&#xE706;" FontFamily="Segoe MDL2 Assets" FontSize="16" Foreground="{DynamicResource HeaderPillText}" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                                </Grid>
                                <ControlTemplate.Triggers>
                                    <Trigger Property="IsMouseOver" Value="True">
                                        <Setter TargetName="modeBorder" Property="BorderBrush" Value="{DynamicResource HeaderAccentBrush}"/>
                                        <Setter TargetName="modeHover" Property="Opacity" Value="0.06"/>
                                    </Trigger>
                                    <Trigger Property="IsPressed" Value="True">
                                        <Setter TargetName="modeHover" Property="Opacity" Value="0.12"/>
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
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>
                    <StackPanel Grid.Column="0">
                        <TextBlock x:Name="WorkspaceTitle" Text="Discover apps" FontSize="22" FontWeight="SemiBold" Foreground="#f1f4fb"/>
                        <TextBlock x:Name="WorkspaceSubtitle" Text="Browse and select from 710 curated packages ready for WinGet." FontSize="12" Foreground="#aebbd0" Margin="0,4,0,0"/>
                    </StackPanel>
                    <Border x:Name="ToolbarHintBorder" Grid.Column="1" Background="Transparent" BorderThickness="0" Padding="0" Margin="16,0,0,1" VerticalAlignment="Bottom" MaxWidth="420">
                        <TextBlock x:Name="ToolbarHintText" Text="Click an app for its source and installer details. Shift+click ticks a range." FontSize="11.5" Foreground="#94a7bc" TextWrapping="Wrap" TextAlignment="Right"/>
                    </Border>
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
                    <Border x:Name="VisibleCountBorder" Grid.Column="1" Background="Transparent" BorderThickness="0" Padding="4,0" VerticalAlignment="Center">
                        <TextBlock x:Name="VisibleCountText" Text="710 apps available" FontSize="12" FontWeight="SemiBold" Foreground="#dce8f3"/>
                    </Border>
                    <StackPanel Grid.Column="3" Orientation="Horizontal" VerticalAlignment="Center">
                        <Button x:Name="SelectAllBtn" Style="{StaticResource ToolBtn}" Content="Select visible" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand" ToolTip="Tick every app the current search and filters show"/>
                        <Button x:Name="DeselectAllBtn" Style="{StaticResource ToolBtn}" Content="Clear visible" FontSize="11.5" Cursor="Hand" ToolTip="Untick every app the current search and filters show"/>
                    </StackPanel>
                </Grid>
                <Grid Grid.Row="2" Margin="0,14,0,0">
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="Auto"/>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="Auto"/>
                    </Grid.ColumnDefinitions>
                    <WrapPanel Grid.Column="0" Grid.ColumnSpan="3" Orientation="Horizontal">
                        <ComboBox x:Name="GroupCombo" Width="220" FontSize="11.5" Margin="0,0,8,0" VerticalAlignment="Center" AutomationProperties.Name="Saved package groups"/>
                        <Button x:Name="LoadGroupBtn" Style="{StaticResource ToolBtn}" Content="Apply group" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand" ToolTip="Tick every app in the chosen group"/>
                        <Button x:Name="CompareGroupBtn" Style="{StaticResource ToolBtn}" Content="Compare with this PC" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand" ToolTip="Show which apps in the chosen group are missing, current or waiting for an update here"/>
                        <Button x:Name="SaveGroupBtn" Style="{StaticResource ToolBtn}" Content="Save group" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand" ToolTip="Save the ticked apps as a group you can apply later"/>
                        <Button x:Name="DeleteGroupBtn" Style="{StaticResource ToolBtn}" Content="Delete" Margin="0,0,12,0" FontSize="11.5" Cursor="Hand" ToolTip="Delete the chosen saved group. Starter groups can't be deleted."/>
                        <Border x:Name="Divider1" Background="{DynamicResource DividerBrush}" Width="1" Margin="0,2,12,2"/>
                        <Button x:Name="ExportBtn" Style="{StaticResource ToolBtn}" Content="Export selection" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand" ToolTip="Save the ticked apps as JSON, a PowerShell script or a WinGet configuration file"/>
                        <!-- Source, policy and diagnostics actions live on their own pages; these stay as hidden command targets. -->
                        <Button x:Name="ExportSourcesBtn" Style="{StaticResource ToolBtn}" Content="Export sources" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand" Visibility="Collapsed" ToolTip="Export source policy and redacted winget source commands"/>
                        <Button x:Name="EditSourcePolicyBtn" Style="{StaticResource ToolBtn}" Content="Sources" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand" Visibility="Collapsed" ToolTip="Edit the corporate source policy allowlist and private sources" AutomationProperties.Name="Edit source policy"/>
                        <Button x:Name="DiagnosticsBtn" Style="{StaticResource ToolBtn}" Content="Diagnostics" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand" Visibility="Collapsed" ToolTip="Export a redacted diagnostics ZIP for support and recovery" AutomationProperties.Name="Export diagnostics bundle"/>
                        <Button x:Name="UpdatePolicyBtn" Style="{StaticResource ToolBtn}" Content="Policy" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand" Visibility="Collapsed" ToolTip="Edit scheduled update check deferrals and maintenance windows" AutomationProperties.Name="Edit update policy"/>
                        <Button x:Name="DownloadCacheBtn" Style="{StaticResource ToolBtn}" Content="Download cache" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand" ToolTip="Download the ticked apps' installers for offline use, with a manifest of what was saved"/>
                        <Button x:Name="ImportBtn" Style="{StaticResource ToolBtn}" Content="Import group" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand" ToolTip="Import a group from a WinGet export, a Wingetter group file or a list of package IDs"/>
                        <Button x:Name="GalleryBtn" Style="{StaticResource ToolBtn}" Content="Profile gallery" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand" ToolTip="Browse hashed public profiles and review every package before import"/>
                        <Button x:Name="CopyCommandBtn" Style="{StaticResource ToolBtn}" Content="Copy commands" FontSize="11.5" Cursor="Hand" ToolTip="Copy the winget commands for the ticked apps"/>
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
                <ColumnDefinition Width="Auto"/>
                <ColumnDefinition Width="*"/>
            </Grid.ColumnDefinitions>
            <!-- Category Sidebar: the Auto column closes up when update mode hides it -->
            <Border x:Name="SidebarBorder" Grid.Column="0" Width="215" Background="#08131f" BorderBrush="#1d2a3a" BorderThickness="0,0,1,0">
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
                        <TextBlock x:Name="EmptyStateEyebrow" Text="&#xE721;" FontFamily="Segoe MDL2 Assets" FontSize="24" Foreground="#8cd2ff" HorizontalAlignment="Center" AutomationProperties.Name="No results"/>
                        <TextBlock x:Name="EmptyStateTitle" Text="No apps to show" FontSize="18" FontWeight="SemiBold" Foreground="#f0f6fb" Margin="0,12,0,0" TextAlignment="Center" TextWrapping="Wrap"/>
                        <TextBlock x:Name="EmptyStateBody" Text="Try fewer letters, or search by package ID, category or source." FontSize="12.5" Foreground="#90a4b8" Margin="0,10,0,0" TextAlignment="Center" TextWrapping="Wrap"/>
                        <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,18,0,0">
                            <Button x:Name="EmptyStateLibraryBtn" Style="{StaticResource ToolBtn}" Content="Search all of WinGet" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand" AutomationProperties.Name="Search every WinGet package in the Library"/>
                            <Button x:Name="EmptyStateClearBtn" Style="{StaticResource ToolBtn}" Content="Clear search" Margin="0,0,8,0" FontSize="11.5" Cursor="Hand"/>
                            <Button x:Name="EmptyStateResetModeBtn" Style="{StaticResource ToolBtn}" Content="Back to browse" FontSize="11.5" Cursor="Hand" Visibility="Collapsed"/>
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
                    <Button x:Name="PinBlockingBtn" Style="{StaticResource ToolBtn}" Content="Block updates" Padding="9,4" Margin="0,0,6,0" FontSize="10.5" Cursor="Hand"/>
                    <Button x:Name="PinInstalledBtn" Style="{StaticResource ToolBtn}" Content="Pin installed" Padding="9,4" Margin="0,0,6,0" FontSize="10.5" Cursor="Hand"/>
                    <Button x:Name="RemovePinBtn" Style="{StaticResource ToolBtn}" Content="Remove pin" Padding="9,4" FontSize="10.5" Cursor="Hand"/>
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

                <Grid Grid.Row="1" Margin="0,14,0,14">
                    <ScrollViewer x:Name="SelectionScroll" VerticalScrollBarVisibility="Auto">
                        <StackPanel>
                            <Border Background="{DynamicResource SurfaceRaisedBg}" BorderBrush="{DynamicResource SurfaceBorder}" BorderThickness="1" CornerRadius="10" Padding="12">
                                <StackPanel>
                                    <TextBlock Text="Review queue" Foreground="{DynamicResource AccentText}" FontSize="11.5" FontWeight="SemiBold"/>
                                    <TextBlock x:Name="SelectionEmptyText" Text="Select apps from the catalog to build a reviewed install plan." Foreground="{DynamicResource SecondaryText}" FontSize="11.5" TextWrapping="Wrap" Margin="0,8,0,0"/>
                                    <StackPanel x:Name="SelectionPreviewPanel" Margin="0,4,0,0"/>
                                </StackPanel>
                            </Border>

                            <TextBlock x:Name="ViewSwitchTitle" Text="Updates" Foreground="{DynamicResource PrimaryText}" FontSize="12.5" FontWeight="SemiBold" Margin="0,14,0,8"/>
                            <Button x:Name="UpdateAllBtn" Content="Browse installed apps" FontSize="11.5" FontWeight="SemiBold" Padding="14,9" Cursor="Hand" Foreground="{DynamicResource UpdateBtnText}" FocusVisualStyle="{StaticResource FocusRing}" ToolTip="Show installed apps from this catalog so you can choose what to update.">
                                <Button.Template>
                                    <ControlTemplate TargetType="Button">
                                        <Border x:Name="updateAllBorder" CornerRadius="10" Padding="{TemplateBinding Padding}" Background="{DynamicResource UpdateBtnBg}" BorderBrush="{DynamicResource UpdateBtnBorder}" BorderThickness="1">
                                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                                        </Border>
                                        <ControlTemplate.Triggers>
                                            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="updateAllBorder" Property="Background" Value="{DynamicResource UpdateBtnHover}"/></Trigger>
                                            <Trigger Property="IsEnabled" Value="False"><Setter TargetName="updateAllBorder" Property="Background" Value="{DynamicResource BtnDisabledBg}"/><Setter TargetName="updateAllBorder" Property="Opacity" Value="0.72"/></Trigger>
                                        </ControlTemplate.Triggers>
                                    </ControlTemplate>
                                </Button.Template>
                            </Button>

                            <TextBlock Text="Run options" Foreground="{DynamicResource PrimaryText}" FontSize="12.5" FontWeight="SemiBold" Margin="0,14,0,8"/>
                            <Border Background="{DynamicResource SurfaceRaisedBg}" BorderBrush="{DynamicResource SurfaceBorder}" BorderThickness="1" CornerRadius="10" Padding="12">
                                <StackPanel>
                                    <CheckBox x:Name="SilentCheck" Content="Install silently when supported" IsChecked="True" FontSize="12" Margin="0,0,0,12"/>
                                    <CheckBox x:Name="AcceptCheck" Content="Accept package and source agreements" IsChecked="True" FontSize="12" Margin="0,0,0,12"/>
                                    <CheckBox x:Name="RemoveShortcutsCheck" Content="Remove new desktop shortcuts" IsChecked="False" FontSize="12" ToolTip="After an install or update run, deletes desktop shortcuts that appeared during the run and point at an app the run wrote. Shortcuts you already had are never touched, and each removal is listed in the log."/>
                                    <CheckBox x:Name="IncludePinnedCheck" Content="Include pinned updates" IsChecked="False" FontSize="12" Margin="0,12,0,0" Visibility="Collapsed" ToolTip="Applies --include-pinned to update runs. Blocking pins still cannot be overridden."/>
                                </StackPanel>
                            </Border>

                            <TextBlock Text="Trust and privacy" Foreground="{DynamicResource PrimaryText}" FontSize="12.5" FontWeight="SemiBold" Margin="0,14,0,8"/>
                            <Border Background="{DynamicResource SurfaceRaisedBg}" BorderBrush="{DynamicResource SurfaceBorder}" BorderThickness="1" CornerRadius="10" Padding="12">
                                <StackPanel>
                                    <CheckBox x:Name="DownloadIconsCheck" Content="Fetch missing app icons from Google" IsChecked="False" FontSize="12" Margin="0,0,0,12" ToolTip="Most app icons ship with Wingetter. When this is on, the few it doesn't include are fetched from Google's favicon service on the next launch."/>
                                    <CheckBox x:Name="CorporateModeCheck" Content="Enforce trusted source policy" IsChecked="False" FontSize="12" ToolTip="Refuse packages whose source is not listed in the Wingetter source policy."/>
                                </StackPanel>
                            </Border>

                            <StackPanel Margin="0,14,0,0">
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
                    <Border x:Name="SelectionScrollFade" Height="40" VerticalAlignment="Bottom" Margin="0,0,12,0" Background="{DynamicResource PanelFade}" IsHitTestVisible="False" Visibility="Collapsed" AutomationProperties.Name="More options below"/>
                </Grid>

                <StackPanel Grid.Row="2">
                    <Button x:Name="InstallWinGetBtn" Style="{StaticResource ToolBtn}" Content="Install WinGet" Margin="0,0,0,8" FontSize="11.5" Cursor="Hand" Visibility="Collapsed"/>
                    <Grid x:Name="UtilityActionsGrid" Margin="0,0,0,8" Visibility="Collapsed">
                        <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
                        <Button x:Name="ExportReportBtn" Grid.Column="0" Style="{StaticResource ToolBtn}" Content="Export report" Margin="0,0,4,0" FontSize="11.5" Cursor="Hand" IsEnabled="False" Visibility="Collapsed" ToolTip="Export the most recent install or update migration report"/>
                        <Button x:Name="RetryFailedBtn" Grid.Column="1" Style="{StaticResource ToolBtn}" Content="Retry failed" Margin="4,0,0,0" FontSize="11.5" Cursor="Hand" IsEnabled="False" Visibility="Collapsed"/>
                        <Button x:Name="CancelBtn" Grid.Column="1" Style="{StaticResource ToolBtn}" Content="Stop run" Margin="4,0,0,0" FontSize="11.5" Cursor="Hand" IsEnabled="False" Visibility="Collapsed"/>
                    </Grid>
                    <Button x:Name="SkipPackageBtn" Style="{StaticResource ToolBtn}" Content="Skip this package" Margin="0,0,0,8" FontSize="11.5" Cursor="Hand" Visibility="Collapsed" ToolTip="End the package that is still running and carry on with the rest. Retry failed can run it again."/>
                    <Button x:Name="InstallBtn" Content="Review &amp; install" FontSize="14" FontWeight="SemiBold" Padding="22,13" Cursor="Hand" Foreground="{DynamicResource OnAccentText}" IsEnabled="False" FocusVisualStyle="{StaticResource FocusRing}" ToolTipService.ShowOnDisabled="True">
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

    # Hover fades follow the Windows "show animations" setting.
    if (-not [System.Windows.SystemParameters]::ClientAreaAnimation) {
        $XAML = $XAML.Replace('Duration="0:0:0.12"', 'Duration="0:0:0"')
    }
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
    $SelectionScroll  = $Window.FindName("SelectionScroll")
    $SelectionScrollFade = $Window.FindName("SelectionScrollFade")
    # The fade at the bottom of the selection panel shows only while more of it
    # sits below the fold, so a half-hidden card reads as "scroll for more".
    $SelectionScroll.Add_ScrollChanged({
        param($source)
        $moreBelow = ($source.ScrollableHeight - $source.VerticalOffset) -gt 1
        $SelectionScrollFade.Visibility = if ($moreBelow) { [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }
    }.GetNewClosure())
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
    $DownloadIconsCheck = $Window.FindName("DownloadIconsCheck")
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
    $EmptyStateLibraryBtn = $Window.FindName("EmptyStateLibraryBtn")
    $NavRail          = $Window.FindName("NavRail")
    $NavBrandMark     = $Window.FindName("NavBrandMark")
    $NavBrandTitle    = $Window.FindName("NavBrandTitle")
    $NavBrandVersion  = $Window.FindName("NavBrandVersion")
    $NavExploreBtn    = $Window.FindName("NavExploreBtn")
    $NavLibraryBtn    = $Window.FindName("NavLibraryBtn")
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
    $ui["EmptyStateLibraryBtn"] = $EmptyStateLibraryBtn
    $ui["ClearSelectionBtn"] = $ClearSelectionBtn
    $ui["SelectionSummaryText"] = $SelectionSummaryText
    $ui["SelectionEmptyText"] = $SelectionEmptyText
    $ui["SelectionPreviewPanel"] = $SelectionPreviewPanel
    $ui["UtilityActionsGrid"] = $UtilityActionsGrid
    $ui["NavRail"] = $NavRail
    $ui["NavBrandMark"] = $NavBrandMark
    $ui["NavBrandTitle"] = $NavBrandTitle
    $ui["NavBrandVersion"] = $NavBrandVersion
    $ui["NavButtons"] = @($NavExploreBtn, $NavLibraryBtn, $NavInstalledBtn, $NavUpdatesBtn, $NavProfilesBtn, $NavPolicyBtn, $NavDiagnosticsBtn, $NavSettingsBtn, $NavAboutBtn)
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
    $ui["HighContrast"]        = [bool][System.Windows.SystemParameters]::HighContrast
    $ui["ContrastColors"]      = if ($ui["HighContrast"]) { "{0}{1}{2}" -f [System.Windows.SystemColors]::WindowColor, [System.Windows.SystemColors]::WindowTextColor, [System.Windows.SystemColors]::HighlightColor } else { "" }
    $ui["Themes"]              = Update-WingetterThemeSet -HighContrast $ui["HighContrast"]
    $ui["IsDark"]              = Resolve-WingetterIsDarkTheme -Settings $ui["Settings"]
    $ui["DownloadMissingIcons"] = [bool]$ui["Settings"].DownloadMissingIcons
    $ui["IconPack"]            = Read-WingetterIconPack -Bytes (Get-WingetterIconPackBytes)
    $ui["IconBitmaps"]         = @{}
    $sortOptions = @("Name", "Category", "Installed Version")
    foreach ($opt in $sortOptions) { [void]$UpdateSortCombo.Items.Add($opt) }
    $savedSort = [string]$ui["Settings"].UpdateSortBy
    $sortIdx = [array]::IndexOf($sortOptions, $savedSort)
    $UpdateSortCombo.SelectedIndex = if ($sortIdx -ge 0) { $sortIdx } else { 0 }
    $CorporateModeCheck.IsChecked = [bool]$ui["SourcePolicy"].CorporateMode
    $DownloadIconsCheck.IsChecked = [bool]$ui["DownloadMissingIcons"]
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
    foreach ($chk in @($SilentCheck, $AcceptCheck, $RemoveShortcutsCheck, $IncludePinnedCheck, $DownloadIconsCheck, $CorporateModeCheck)) {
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
            # Name the search in the title so it's clear what came up empty.
            $emptyQuery = ([string]$ui["SearchBox"].Text).Trim()
            if ($emptyQuery.Length -gt 40) { $emptyQuery = $emptyQuery.Substring(0, 40) + "..." }
            if ($ui["IsUpdateMode"]) {
                $ui["EmptyStateTitle"].Text = if ($emptyQuery) { "No installed apps match '$emptyQuery'" } else { "No installed apps to show" }
                $ui["EmptyStateBody"].Text = "Try another search, or go back to the full catalog to browse everything Wingetter can install."
                $ui["EmptyStateResetModeBtn"].Visibility = [System.Windows.Visibility]::Visible
                $ui["EmptyStateLibraryBtn"].Visibility = [System.Windows.Visibility]::Collapsed
            } else {
                $ui["EmptyStateTitle"].Text = if ($emptyQuery) { "Nothing matches '$emptyQuery'" } else { "No apps to show" }
                $ui["EmptyStateBody"].Text = if ($emptyQuery) {
                    "The catalog is a hand-picked list. The Library has every package in WinGet, so it may have this one."
                } else {
                    "Try fewer letters, or search by package ID, category or source."
                }
                $ui["EmptyStateResetModeBtn"].Visibility = [System.Windows.Visibility]::Collapsed
                $ui["EmptyStateLibraryBtn"].Visibility = if ($emptyQuery) { [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }
            }
        }
    }
    # Every checkbox change lands here, and one pass walks all checkboxes and
    # rebuilds the preview. Row checkboxes reach it through one Checked and
    # Unchecked handler on the catalog panel. A bulk change (select all, load a
    # group, enter update view) runs between EnterSelectionBatch and
    # ExitSelectionBatch: the panel handler is detached meanwhile, so flipping
    # 710 rows runs no PowerShell per row, and the caller recounts once.
    $ui["SelectionBatchDepth"] = 0
    $ui["RowCheckAttached"] = $false
    $EnterSelectionBatch = {
        $handler = $ui["RowCheckHandler"]
        if ([int]$ui["SelectionBatchDepth"] -le 0 -and $null -ne $handler -and [bool]$ui["RowCheckAttached"]) {
            $ui["RowCheckHost"].RemoveHandler([System.Windows.Controls.Primitives.ToggleButton]::CheckedEvent, $handler)
            $ui["RowCheckHost"].RemoveHandler([System.Windows.Controls.Primitives.ToggleButton]::UncheckedEvent, $handler)
            $ui["RowCheckAttached"] = $false
        }
        $ui["SelectionBatchDepth"] = [int]$ui["SelectionBatchDepth"] + 1
    }
    $ExitSelectionBatch = {
        $ui["SelectionBatchDepth"] = [math]::Max(0, [int]$ui["SelectionBatchDepth"] - 1)
        $handler = $ui["RowCheckHandler"]
        if ([int]$ui["SelectionBatchDepth"] -eq 0 -and $null -ne $handler -and -not [bool]$ui["RowCheckAttached"]) {
            $ui["RowCheckHost"].AddHandler([System.Windows.Controls.Primitives.ToggleButton]::CheckedEvent, $handler)
            $ui["RowCheckHost"].AddHandler([System.Windows.Controls.Primitives.ToggleButton]::UncheckedEvent, $handler)
            $ui["RowCheckAttached"] = $true
        }
    }
    $UpdateSelectedCount = {
        if ([int]$ui["SelectionBatchDepth"] -gt 0) { return }
        $count = 0
        foreach ($cb in $ui["AllCheckboxes"].Values) { if ($cb.IsChecked -eq $true) { $count++ } }
        $SelectedCount.Text = $count.ToString()
        $theme = if ($ui["IsDark"]) { $ui["Themes"]["Dark"] } else { $ui["Themes"]["Light"] }
        # The count pill sits on the header, which stays dark in both themes.
        $pillConverter = [System.Windows.Media.BrushConverter]::new()
        if ($count -gt 0) {
            $accentBrush = $pillConverter.ConvertFromString($theme["HeaderAccent"])
            $CountPill.BorderBrush = $accentBrush
            $SelectedCount.Foreground = $accentBrush
        } else {
            $CountPill.BorderBrush = $pillConverter.ConvertFromString($theme["HeaderPillBorder"])
            $SelectedCount.Foreground = $pillConverter.ConvertFromString($theme["HeaderPillText"])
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
            # Up to four ticked apps, catalog apps first in catalog order, then
            # packages ticked on the Library page in the order they were ticked.
            $previewApps = New-Object System.Collections.Generic.List[object]
            foreach ($category in $Script:SoftwareDatabase.Keys) {
                foreach ($catalogApp in $Script:SoftwareDatabase[$category]) {
                    if ($previewApps.Count -ge 4) { break }
                    $catalogCheckbox = $ui["AllCheckboxes"][[string]$catalogApp.WingetId]
                    if ($null -ne $catalogCheckbox -and $catalogCheckbox.IsChecked -eq $true) { $previewApps.Add($catalogApp) }
                }
                if ($previewApps.Count -ge 4) { break }
            }
            foreach ($libraryCheckbox in @($ui["LibraryCheckboxes"].Values)) {
                if ($previewApps.Count -ge 4) { break }
                if ($libraryCheckbox.IsChecked -eq $true) { $previewApps.Add($libraryCheckbox.Tag) }
            }
            $shown = 0
            foreach ($app in $previewApps) {
                    $packageId = [string]$app.WingetId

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
                    $glyph.Margin = [System.Windows.Thickness]::new(0, 0, 9, 0)
                    # Same icon as the catalog row when the bundled pack has it.
                    $previewDomain = ([string](Get-WingetterObjectPropertyValue -InputObject $app -PropertyName "IconDomain")).ToLowerInvariant()
                    if ($previewDomain -and $ui["IconBitmaps"].ContainsKey($previewDomain)) {
                        $glyph.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString($theme["SurfaceRaisedBg"])
                        $glyphImage = New-Object System.Windows.Controls.Image
                        $glyphImage.Source = $ui["IconBitmaps"][$previewDomain]
                        $glyphImage.Width = 18; $glyphImage.Height = 18
                        $glyph.Child = $glyphImage
                    } else {
                        $glyph.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString((Get-LetterColor $app.Name))
                        $glyphText = New-Object System.Windows.Controls.TextBlock
                        $glyphText.Text = $app.Name.Substring(0, 1).ToUpperInvariant(); $glyphText.Foreground = [System.Windows.Media.Brushes]::White
                        $glyphText.FontSize = 12; $glyphText.FontWeight = [System.Windows.FontWeights]::SemiBold
                        $glyphText.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Center; $glyphText.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
                        $glyph.Child = $glyphText
                    }
                    [System.Windows.Controls.Grid]::SetColumn($glyph, 0)

                    $text = New-Object System.Windows.Controls.StackPanel
                    $name = New-Object System.Windows.Controls.TextBlock
                    $name.Text = [string]$app.Name; $name.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString($theme["PrimaryText"])
                    $name.FontSize = 11.5; $name.FontWeight = [System.Windows.FontWeights]::SemiBold; $name.TextTrimming = [System.Windows.TextTrimming]::CharacterEllipsis
                    $id = New-Object System.Windows.Controls.TextBlock
                    $id.Text = $packageId; $id.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString($theme["SecondaryText"])
                    $id.FontSize = 10.5; $id.Margin = [System.Windows.Thickness]::new(0, 2, 0, 0); $id.TextTrimming = [System.Windows.TextTrimming]::CharacterEllipsis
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
        # A tick made anywhere else shows on the Library page while it's open.
        if ([string]$ui["ActivePage"] -eq "Library" -and $null -ne $ui["SyncLibraryTicks"]) { & $ui["SyncLibraryTicks"] }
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

            # Moving a row detaches and re-attaches it, which is the expensive
            # part of a keystroke. Hidden rows can sit anywhere, so rows move only
            # when the ones on screen are out of order, and then as few as possible.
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
                    $ui["SearchRowsMoved"] = [int]$ui["SearchRowsMoved"] + (Set-WingetterShownChildOrder -Children $stackChildren -ShownOrder $shownOrder)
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

    # Highlights the active page in the workspace rail. Page switches call
    # this on its own: re-applying the whole theme there re-resolved every
    # catalog row's brushes on each click.
    $UpdateNavState = {
        $t = $ui["Themes"][$(if ($ui["IsDark"]) { "Dark" } else { "Light" })]
        $bc = [System.Windows.Media.BrushConverter]::new()
        foreach ($navButton in @($ui["NavButtons"])) {
            if ($null -eq $navButton) { continue }
            $isActiveNav = ([string]$navButton.Tag -eq [string]$ui["ActivePage"])
            $navButton.Foreground = $bc.ConvertFromString($(if ($isActiveNav) { $t["PrimaryText"] } else { $t["SidebarText"] }))
            $navButton.Background = if ($isActiveNav) { $bc.ConvertFromString($t["SidebarActive"]) } else { [System.Windows.Media.Brushes]::Transparent }
            $navButton.BorderBrush = if ($isActiveNav) { $bc.ConvertFromString($t["AccentPrimary"]) } else { [System.Windows.Media.Brushes]::Transparent }
            $navButton.FontWeight = if ($isActiveNav) { [System.Windows.FontWeights]::SemiBold } else { [System.Windows.FontWeights]::Normal }
        }
    }

    # ========================================================
    # APPLY THEME
    # ========================================================
    $ApplyTheme = {
        $themeName = if ($ui["IsDark"]) { "Dark" } else { "Light" }
        $t = $ui["Themes"][$themeName]
        $bc = [System.Windows.Media.BrushConverter]::new()

        $ui["Window"].Background              = $bc.ConvertFromString($t["WindowBg"])
        $ui["HeaderBorder"].Background        = $bc.ConvertFromString($t["HeaderBg"])
        # Header title gradient (matches splash screen)
        $titleGrad = New-Object System.Windows.Media.LinearGradientBrush
        $titleGrad.StartPoint = [System.Windows.Point]::new(0, 0)
        $titleGrad.EndPoint = [System.Windows.Point]::new(1, 0)
        $titleGrad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString($t["HeaderTitleStart"]), 0)))
        $titleGrad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString($t["HeaderTitleEnd"]), 1)))
        $ui["HeaderTitle"].Foreground         = $titleGrad
        $accentGrad = New-Object System.Windows.Media.LinearGradientBrush
        $accentGrad.StartPoint = [System.Windows.Point]::new(0, 0)
        $accentGrad.EndPoint = [System.Windows.Point]::new(1, 0)
        $accentGrad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString($t["AccentBarStart"]), 0)))
        $accentGrad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString($t["AccentBarMid"]), 0.58)))
        $accentGrad.GradientStops.Add((New-Object System.Windows.Media.GradientStop([System.Windows.Media.ColorConverter]::ConvertFromString($t["AccentBarEnd"]), 1)))
        $ui["AccentBar"].Background           = $accentGrad
        $ui["HeaderSubtitle"].Foreground      = $bc.ConvertFromString($t["HeaderSubText"])
        $ui["WorkspaceTitle"].Foreground      = $bc.ConvertFromString($t["PrimaryText"])
        $ui["WorkspaceSubtitle"].Foreground   = $bc.ConvertFromString($t["SecondaryText"])
        $ui["ToolbarBorder"].Background       = $bc.ConvertFromString($t["ToolbarBg"])
        $ui["ToolbarBorder"].BorderBrush      = $bc.ConvertFromString($t["ToolbarBorder"])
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
        $ui["VisibleCountText"].Foreground   = $bc.ConvertFromString($t["CountText"])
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
        $res["UpdateBtnText"]    = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["UpdateBtnText"]))
        $res["UpdateBtnBorder"]  = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["UpdateBtnBorder"]))
        $res["AccentGreenBg"]    = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["AccentPrimary"]))
        $res["AccentGreenHover"] = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["AccentPrimaryHover"]))
        $res["OnAccentText"]     = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["OnAccentText"]))
        $res["SurfaceBg"]        = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["SurfaceBg"]))
        $res["SurfaceRaisedBg"]  = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["SurfaceRaisedBg"]))
        $res["SurfaceBorder"]    = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["SurfaceBorder"]))
        $res["PrimaryText"]      = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["PrimaryText"]))
        $res["SecondaryText"]    = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["SecondaryText"]))
        $res["AccentText"]       = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["AccentText"]))
        $res["SidebarText"]      = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["SidebarText"]))
        $res["SidebarHover"]     = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["SidebarHover"]))
        $res["SidebarActive"]    = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["SidebarActive"]))
        $res["SecBtnBg"]         = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["SecBtnBg"]))
        $res["SecBtnBorder"]     = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["SecBtnBorder"]))
        $res["SecBtnText"]       = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["SecBtnText"]))
        $res["HoverOverlay"]     = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["HoverOverlay"]))
        $res["FocusRingBrush"]   = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["FocusRing"]))
        $res["ChkFill"]          = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["ChkFill"]))
        $res["AppRowHoverBg"]    = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["AppHoverBg"]))
        $res["AppRowSelectedBg"] = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["AppSelectedBg"]))
        $footerColor = & $toColor $t["FooterBg"]
        # ::new(), not New-Object: the resource indexer takes [object], so a
        # New-Object result would be stored as its PSObject wrapper.
        $panelFade = [System.Windows.Media.LinearGradientBrush]::new()
        $panelFade.StartPoint = [System.Windows.Point]::new(0, 0)
        $panelFade.EndPoint = [System.Windows.Point]::new(0, 1)
        $panelFade.GradientStops.Add([System.Windows.Media.GradientStop]::new([System.Windows.Media.Color]::FromArgb(0, $footerColor.R, $footerColor.G, $footerColor.B), 0))
        $panelFade.GradientStops.Add([System.Windows.Media.GradientStop]::new($footerColor, 1))
        $res["PanelFade"]        = $panelFade
        $res["ChkMarkOnFill"]    = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["ChkMarkOnFill"]))
        $res["SectionLabelText"] = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["SectionLabel"]))
        $res["HeaderPillBg"]     = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["HeaderPillBg"]))
        $res["HeaderPillBorder"] = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["HeaderPillBorder"]))
        $res["HeaderPillText"]   = [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["HeaderPillText"]))
        $res["HeaderAccentBrush"]= [System.Windows.Media.SolidColorBrush]::new((& $toColor $t["HeaderAccent"]))

        # Search icon
        $ui["SearchIcon"].Foreground = $bc.ConvertFromString($t["SearchIcon"])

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
        foreach ($chk in $el["FooterChecks"]) { $chk.Foreground = $bc.ConvertFromString($t["CheckboxText"]) }
        try {
            [void]$ModeBtn.ApplyTemplate()
            $modeIcon = $ModeBtn.Template.FindName("modeIcon", $ModeBtn)
            if ($modeIcon) { $modeIcon.Text = if ($ui["IsDark"]) { [string][char]0xE706 } else { [string][char]0xE708 } }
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
            & $UpdateNavState
            if ($ui["PageControls"] -and $ui["PageControls"]["SettingsThemeText"]) {
                $ui["PageControls"]["SettingsThemeText"].Text = if ($ui["HighContrast"]) { "Windows contrast theme" } elseif ($ui["IsDark"]) { "Dark theme" } else { "Light theme" }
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
                $logBg = Get-WingetterLogRowBackground -Theme $t -StatusKind $logStatus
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
        $countBadge.CornerRadius = [System.Windows.CornerRadius]::new(6)
        $countBadge.Padding = [System.Windows.Thickness]::new(8, 3, 8, 3)
        $countBadge.Margin = [System.Windows.Thickness]::new(6, 0, 6, 0)
        $countBadge.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
        $countText = New-Object System.Windows.Controls.TextBlock
        $countText.Text = $catCount.ToString()
        $countText.FontSize = 10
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

        # The arrow and title sit in a flat Button so keyboard focus lands on
        # something screen readers can see and invoke (a Border has no peer).
        $headerToggleGrid = New-Object System.Windows.Controls.Grid
        $headerToggleGrid.ColumnDefinitions.Add((New-Object System.Windows.Controls.ColumnDefinition -Property @{ Width = [System.Windows.GridLength]::Auto }))
        $headerToggleGrid.ColumnDefinitions.Add((New-Object System.Windows.Controls.ColumnDefinition -Property @{ Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star) }))
        [void]$headerToggleGrid.Children.Add($collapseArrow); [void]$headerToggleGrid.Children.Add($categoryTitle)
        $headerToggle = New-Object System.Windows.Controls.Button
        $headerToggle.Style = $ui["Window"].FindResource("SidebarRowButton")
        $headerToggle.Padding = [System.Windows.Thickness]::new(0)
        $headerToggle.Margin = [System.Windows.Thickness]::new(0)
        $headerToggle.Content = $headerToggleGrid
        [System.Windows.Automation.AutomationProperties]::SetName($headerToggle, "Collapse or expand $category")
        [System.Windows.Controls.Grid]::SetColumn($headerToggle, 0)
        [System.Windows.Controls.Grid]::SetColumnSpan($headerToggle, 2)

        [void]$headerGrid.Children.Add($headerToggle); [void]$headerGrid.Children.Add($countBadge); [void]$headerGrid.Children.Add($catSelectAll)
        $headerBorder.Child = $headerGrid
        $headerBorder.Cursor = [System.Windows.Input.Cursors]::Hand
        [void]$categoryStack.Children.Add($headerBorder)

        $appsStack = New-Object System.Windows.Controls.StackPanel
        $appsStack.Margin = [System.Windows.Thickness]::new(8, 6, 8, 8)
        # One Tab stop per category: Tab moves between cards, the arrow keys
        # move between its rows, and Space ticks the focused row.
        [System.Windows.Input.KeyboardNavigation]::SetTabNavigation($appsStack, [System.Windows.Input.KeyboardNavigationMode]::Once)
        [System.Windows.Input.KeyboardNavigation]::SetDirectionalNavigation($appsStack, [System.Windows.Input.KeyboardNavigationMode]::Contained)
        $appRowStyle = $ui["Window"].FindResource("AppRowBorder")
        $catData["AppsStack"] = $appsStack
        $categoryCheckboxList = [System.Collections.ArrayList]::new()

        foreach ($app in $Script:SoftwareDatabase[$category]) {
            $appNum++

            $appBorder = New-Object System.Windows.Controls.Border
            $appBorder.CornerRadius = [System.Windows.CornerRadius]::new(10)
            $appBorder.Padding = [System.Windows.Thickness]::new(8, 6, 8, 6)
            $appBorder.Margin = [System.Windows.Thickness]::new(0, 2, 0, 2)
            $appBorder.Cursor = [System.Windows.Input.Cursors]::Hand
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
            $checkbox.Uid = "AppRowCheck"
            [System.Windows.Automation.AutomationProperties]::SetName($checkbox, "Select $($app.Name)")
            [System.Windows.Automation.AutomationProperties]::SetHelpText($checkbox, [string]$app.WingetId)
            [System.Windows.Controls.Grid]::SetColumn($checkbox, 0)

            $iconImage = New-Object System.Windows.Controls.Image
            $iconImage.Width = 18; $iconImage.Height = 18
            $iconImage.Margin = [System.Windows.Thickness]::new(10, 0, 8, 0)
            $iconImage.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
            [System.Windows.Controls.Grid]::SetColumn($iconImage, 2)

            # The bundled pack's icon when it has one. Otherwise a letter icon,
            # replaced after the window opens only if missing icons may be fetched.
            $packIcon = $null
            $iconDomain = [string](Get-WingetterObjectPropertyValue -InputObject $app -PropertyName "IconDomain")
            if (-not [string]::IsNullOrWhiteSpace($iconDomain)) {
                $iconDomain = $iconDomain.ToLowerInvariant()
                if ($ui["IconBitmaps"].ContainsKey($iconDomain)) {
                    $packIcon = $ui["IconBitmaps"][$iconDomain]
                } elseif ($ui["IconPack"].ContainsKey($iconDomain)) {
                    try {
                        $packIcon = ConvertTo-WingetterIconBitmap -Bytes $ui["IconPack"][$iconDomain]
                        $ui["IconBitmaps"][$iconDomain] = $packIcon
                    } catch { $packIcon = $null }
                }
            }
            if ($null -ne $packIcon) {
                $iconImage.Source = $packIcon
            } else {
                $iconImage.Source = New-LetterIcon -Letter $app.Name[0] -ColorHex (Get-LetterColor $app.Name)
                if ([bool]$ui["DownloadMissingIcons"] -and -not [string]::IsNullOrWhiteSpace([string]$app.Icon)) {
                    [void]$ui["IconQueue"].Add(@{ Image = $iconImage; Url = $app.Icon; Name = $app.Name })
                }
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
            $installedBadge.CornerRadius = [System.Windows.CornerRadius]::new(6)
            $installedBadge.Padding = [System.Windows.Thickness]::new(7, 2, 7, 2)
            $installedBadge.Margin = [System.Windows.Thickness]::new(8, 0, 0, 0)
            $installedBadge.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
            $installedBadge.Visibility = [System.Windows.Visibility]::Collapsed
            $installedBadge.ToolTip = "Already installed"
            [System.Windows.Controls.Grid]::SetColumn($installedBadge, 4)

            $installedText = New-Object System.Windows.Controls.TextBlock
            $installedText.Text = "Installed"
            $installedText.FontSize = 10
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
            $pinBadge.CornerRadius = [System.Windows.CornerRadius]::new(6)
            $pinBadge.Padding = [System.Windows.Thickness]::new(7, 2, 7, 2)
            $pinBadge.Margin = [System.Windows.Thickness]::new(6, 0, 0, 0)
            $pinBadge.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
            $pinBadge.Visibility = [System.Windows.Visibility]::Collapsed
            $pinBadge.ToolTip = "Pinned"

            $pinText = New-Object System.Windows.Controls.TextBlock
            $pinText.Text = "Pinned"
            $pinText.FontSize = 10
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
            $appBorder.Tag = $checkbox
            $appBorder.Style = $appRowStyle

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
                        & $EnterSelectionBatch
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
                            & $ExitSelectionBatch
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
            & $EnterSelectionBatch
            try {
                foreach ($cb in $catCbList) { if ($cb.Parent.Parent.Visibility -eq 'Visible') { $cb.IsChecked = $isChecked } }
            } finally {
                & $ExitSelectionBatch
                & $UpdateSelectedCount
            }
        }.GetNewClosure())

        # Collapse/expand on header click
        $localAppsStack = $appsStack
        $localArrow = $collapseArrow
        $toggleCategory = {
            if ($localAppsStack.Visibility -eq [System.Windows.Visibility]::Visible) {
                $localAppsStack.Visibility = [System.Windows.Visibility]::Collapsed
                $localArrow.Text = [string][char]0x25B6
            } else {
                $localAppsStack.Visibility = [System.Windows.Visibility]::Visible
                $localArrow.Text = [string][char]0x25BC
            }
        }.GetNewClosure()
        # The Button covers mouse, Enter, Space and screen reader invoke. Clicks
        # on the rest of the header (count badge, padding) still toggle.
        $headerToggle.Add_Click({ & $toggleCategory }.GetNewClosure())
        $headerBorder.Add_MouseLeftButtonDown({
            param($source, $e)
            [void]$source
            & $toggleCategory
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
    $sidebarRowStyle = $ui["Window"].FindResource("SidebarRowButton")
    foreach ($category in $Script:SoftwareDatabase.Keys) {
        $catCount = $Script:SoftwareDatabase[$category].Count
        $localIdx = $catIdx
        $localCard = $ui["Categories"][$catIdx]["Card"]

        # A Button, not a focusable Border: Border has no automation peer, so a
        # screen reader couldn't see the row when it had keyboard focus.
        $sideBtn = New-Object System.Windows.Controls.Button
        $sideBtn.Style = $sidebarRowStyle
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
        $sideBtnCount.FontSize = 10
        $sideBtnCount.Foreground = (& $toBrush "#6e859a")
        $sideBtnCount.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
        $sideBtnCount.Margin = [System.Windows.Thickness]::new(6, 0, 0, 0)
        [System.Windows.Controls.Grid]::SetColumn($sideBtnCount, 1)

        [void]$sideBtnGrid.Children.Add($sideBtnText); [void]$sideBtnGrid.Children.Add($sideBtnCount)
        $sideBtn.Content = $sideBtnGrid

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
        # Click covers the mouse, Enter, Space and a screen reader's invoke.
        $sideBtn.Add_Click({
            param($s)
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

    # A single click, or code that ticks one row, recounts through this one
    # handler on the catalog panel instead of a handler on every row.
    $ui["RowCheckHost"] = $CategoriesPanel
    $ui["RowCheckHandler"] = [System.Windows.RoutedEventHandler]({
        # The sender is always CategoriesPanel, so only the event args are read.
        $routedArgs = $args[1]
        if ([string]$routedArgs.OriginalSource.Uid -eq "AppRowCheck") { & $UpdateSelectedCount }
    }.GetNewClosure())
    $CategoriesPanel.AddHandler([System.Windows.Controls.Primitives.ToggleButton]::CheckedEvent, $ui["RowCheckHandler"])
    $CategoriesPanel.AddHandler([System.Windows.Controls.Primitives.ToggleButton]::UncheckedEvent, $ui["RowCheckHandler"])
    $ui["RowCheckAttached"] = $true

    # Dark mode
    # Windows' text size (Settings > Accessibility > Text size) scales the
    # whole window, as far as the scaled minimum size still fits the screen.
    $ApplyTextScale = {
        if ($null -eq $ui["BaseMinSize"]) { $ui["BaseMinSize"] = @($ui["Window"].MinWidth, $ui["Window"].MinHeight) }
        $requested = if ($null -ne $ui["TextScaleOverride"]) {
            [double]$ui["TextScaleOverride"]
        } elseif ([bool]$ui["Settings"].FollowWindowsTextSize) {
            Get-WingetterWindowsTextScale
        } else {
            1.0
        }
        $workArea = [System.Windows.SystemParameters]::WorkArea
        $fits = [math]::Min($workArea.Width / $ui["BaseMinSize"][0], $workArea.Height / $ui["BaseMinSize"][1])
        $applied = [math]::Round([math]::Max(1.0, [math]::Min($requested, $fits)), 2)
        if ($applied -eq [double]$ui["TextScale"]) { return }
        $ui["TextScale"] = $applied
        $ui["Window"].Content.LayoutTransform = if ($applied -gt 1) { [System.Windows.Media.ScaleTransform]::new($applied, $applied) } else { [System.Windows.Media.Transform]::Identity }
        $ui["Window"].MinWidth = $ui["BaseMinSize"][0] * $applied
        $ui["Window"].MinHeight = $ui["BaseMinSize"][1] * $applied
    }

    # Coming back to the window picks up a contrast theme, a new Windows app
    # theme (when matching it) and a new text size changed in Settings.
    $RefreshWindowsAppearance = {
        $highContrast = [bool][System.Windows.SystemParameters]::HighContrast
        $contrastColors = if ($highContrast) { "{0}{1}{2}" -f [System.Windows.SystemColors]::WindowColor, [System.Windows.SystemColors]::WindowTextColor, [System.Windows.SystemColors]::HighlightColor } else { "" }
        $isDark = if ([bool]$ui["Settings"].MatchWindowsTheme) { Resolve-WingetterIsDarkTheme -Settings $ui["Settings"] } else { [bool]$ui["IsDark"] }
        if ($highContrast -ne [bool]$ui["HighContrast"] -or $contrastColors -ne [string]$ui["ContrastColors"] -or $isDark -ne [bool]$ui["IsDark"]) {
            $ui["HighContrast"] = $highContrast
            $ui["ContrastColors"] = $contrastColors
            $ui["Themes"] = Update-WingetterThemeSet -HighContrast $highContrast
            $ui["IsDark"] = $isDark
            & $ApplyTheme
            & $UpdateSelectedCount
        }
        & $ApplyTextScale
    }
    $Window.Add_Activated({ & $RefreshWindowsAppearance }.GetNewClosure())

    $ModeBtn.Add_Click({
        $ui["IsDark"] = -not $ui["IsDark"]
        & $ApplyTheme
        & $UpdateSelectedCount
        $wasMatching = [bool]$ui["Settings"].MatchWindowsTheme
        $themeWord = if ($ui["IsDark"]) { "dark" } else { "light" }
        try {
            $ui["Settings"] = Set-WingetterAppearance -Theme $themeWord -MatchWindowsTheme $false
        } catch {
            $ProgressText.Text = "Could not save the theme: $($_.Exception.Message)"
            return
        }
        if ($ui["PageControls"] -and $ui["PageControls"]["SettingsMatchThemeCheck"]) { $ui["PageControls"]["SettingsMatchThemeCheck"].IsChecked = $false }
        if ($ui["HighContrast"]) {
            $ProgressText.Text = "A Windows contrast theme is on, so its colors stay. The $themeWord theme applies once it's off."
        } elseif ($wasMatching) {
            $ProgressText.Text = "Switched to the $themeWord theme. Wingetter no longer follows the Windows theme."
        }
    }.GetNewClosure())
    $ClearSelectionBtn.Add_Click({
        & $EnterSelectionBatch
        try {
            foreach ($cb in @($ui["AllCheckboxes"].Values)) { $cb.IsChecked = $false }
        } finally {
            & $ExitSelectionBatch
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
        & $EnterSelectionBatch
        try {
            foreach ($cat in $ui["Categories"]) {
                foreach ($appEntry in $cat["Apps"]) {
                    if ($appEntry["Border"].Visibility -eq 'Visible') {
                        $ui["AllCheckboxes"][$appEntry["WingetId"]].IsChecked = $true
                    }
                }
            }
        } finally {
            & $ExitSelectionBatch
            & $UpdateSelectedCount
        }
    }.GetNewClosure())

    $DeselectAllBtn.Add_Click({
        if ($ui["SearchDebounceTimer"].IsEnabled) { & $ApplyFilter }
        & $EnterSelectionBatch
        try {
            foreach ($cat in $ui["Categories"]) {
                foreach ($appEntry in $cat["Apps"]) {
                    if ($appEntry["Border"].Visibility -eq 'Visible') {
                        $ui["AllCheckboxes"][$appEntry["WingetId"]].IsChecked = $false
                    }
                }
            }
        } finally {
            & $ExitSelectionBatch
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

    $DownloadIconsCheck.Add_Click({
        try {
            $enabled = [bool]$DownloadIconsCheck.IsChecked
            $ui["Settings"] = Set-WingetterDownloadMissingIcons -Enabled $enabled
            $ui["DownloadMissingIcons"] = [bool]$ui["Settings"].DownloadMissingIcons
            if ($enabled) {
                $ProgressText.Text = Get-WingetterString "ProgressIconsOn"
            } else {
                foreach ($entry in @($ui["IconQueue"])) {
                    try {
                        $entry.Image.Source = New-LetterIcon -Letter ([string]$entry.Name)[0] -ColorHex (Get-LetterColor ([string]$entry.Name))
                    } catch {}
                }
                $ProgressText.Text = Get-WingetterString "ProgressIconsOff"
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
        & $EnterSelectionBatch
        try {
            foreach ($cb in $ui["AllCheckboxes"].Values) { $cb.IsChecked = $false }
            $ui["SelectedInstallOptionsById"] = @{}
            $entries = ConvertTo-WingetterGroupPackageEntries -PackageEntries @($Packages) -AllowCustomInstallOptions
            foreach ($entry in @($entries)) {
                $id = [string]$entry.PackageIdentifier
                # A package outside the catalog is ticked through the Library
                # when the WinGet library has it, instead of being dropped.
                if (-not $ui["AllCheckboxes"].ContainsKey($id) -and $null -ne $ui["AddLibraryPackage"]) {
                    $null = & $ui["AddLibraryPackage"] $id
                }
                if ($ui["AllCheckboxes"].ContainsKey($id)) {
                    $ui["AllCheckboxes"][$id].IsChecked = $true
                    if ($entry.PSObject.Properties["InstallOptions"] -and !(Test-WingetterInstallOptionsEmpty -InstallOptions $entry.InstallOptions)) {
                        $ui["SelectedInstallOptionsById"][$id] = $entry.InstallOptions
                    }
                    $loaded++
                }
            }
        } finally {
            & $ExitSelectionBatch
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
        $d = if ($ui["IsDark"]) { @{ WinBg="#080b14"; TitleFg="#f1f4fb"; SubFg="#aebbd0"; LabelFg="#dce4f4"; BoxBg="#111a2d"; BoxFg="#f3f6fc"; BoxBd="#52688b"; NoteFg="#aebbd0"; ErrorFg="#ff6b6b" } } else { @{ WinBg="#f1f4fa"; TitleFg="#17243a"; SubFg="#50637a"; LabelFg="#25364e"; BoxBg="#ffffff"; BoxFg="#12243b"; BoxBd="#899ab1"; NoteFg="#50637a"; ErrorFg="#b4232e" } }
        $inputXaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Save group" SizeToContent="WidthAndHeight" WindowStartupLocation="CenterOwner"
        ResizeMode="NoResize" Background="$($d.WinBg)" MinWidth="420">
    <Window.Resources>
$(Get-WingetterDialogResourceXaml -IsDark ([bool]$ui["IsDark"]))
    </Window.Resources>
    <StackPanel Margin="24,22,24,22">
        <TextBlock Text="Save the ticked apps as a group" Foreground="$($d.TitleFg)" FontSize="15" FontWeight="SemiBold" Margin="0,0,0,6"/>
        <TextBlock Text="The exact package IDs are kept, so applying the group later ticks the same apps." Foreground="$($d.SubFg)" FontSize="12" Margin="0,0,0,14" TextWrapping="Wrap" MaxWidth="360"/>
        <TextBlock Text="Group name" Foreground="$($d.LabelFg)" FontSize="12" Margin="0,0,0,6"/>
        <TextBox x:Name="GroupNameBox" FontSize="13" Padding="10,8" Background="$($d.BoxBg)" Foreground="$($d.BoxFg)" BorderBrush="$($d.BoxBd)" BorderThickness="1" AutomationProperties.Name="Group name"/>
        <TextBlock x:Name="ValidationText" Text="Give the group a name first." Foreground="$($d.ErrorFg)" FontSize="11" Margin="0,6,0,0" Visibility="Collapsed"/>
        <TextBlock Text="$(if ($sel.Count -eq 1) { "1 app will be saved." } else { "$($sel.Count) apps will be saved." })" Foreground="$($d.NoteFg)" FontSize="11.5" Margin="0,10,0,0"/>
        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,18,0,0">
            <Button x:Name="OkBtn" Content="Save group" Margin="0,0,8,0" FontSize="12" IsDefault="True" Style="{StaticResource DialogPrimaryButton}"/>
            <Button x:Name="CancelDlgBtn" Content="Cancel" FontSize="12" IsCancel="True"/>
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
                $ProgressText.Text = "Starter groups can't be deleted."
                return
            }
            $gName = $selected.Tag["Name"]
            # Delete right away and offer an undo in the status line instead of asking first.
            $removedRecord = Remove-GroupFromFile -Name $gName
            & $RefreshGroupCombo
            $ProgressText.Text = "Deleted '$gName'. "
            if ($null -ne $removedRecord) {
                $undoLink = [System.Windows.Documents.Hyperlink]::new([System.Windows.Documents.Run]::new("Undo"))
                $undoLink.SetResourceReference([System.Windows.Documents.TextElement]::ForegroundProperty, "AccentText")
                [System.Windows.Automation.AutomationProperties]::SetName($undoLink, "Undo deleting $gName")
                $undoName = $gName
                $undoRecord = $removedRecord
                $undoLink.Add_Click({
                    try {
                        Restore-GroupToFile -Name $undoName -Record $undoRecord
                        & $RefreshGroupCombo
                        $ProgressText.Text = "Restored '$undoName'."
                    } catch {
                        $ProgressText.Text = "Couldn't restore '$undoName': $($_.Exception.Message)"
                    }
                }.GetNewClosure())
                [void]$ProgressText.Inlines.Add($undoLink)
            }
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

            $g = if ($ui["IsDark"]) { @{ WinBg="#080b14"; TitleFg="#f1f4fb"; SubFg="#aebbd0"; ListBg="#0e1526"; ListFg="#e4eaf6"; ListBd="#52688b"; PanelBg="#111a2d"; PanelBd="#52688b"; BoxBg="#0a1020"; BoxFg="#edf1f9"; BoxBd="#435572"; BtnBg="#4c63d2"; CancelBg="#151f35"; CancelFg="#e4eaf6"; CancelBd="#52688b"; HoverBg="#192744"; SelectedBg="#20345f"; HoverOverlay="#ffffff"; FocusRing="#9db5ff" } } else { @{ WinBg="#f1f4fa"; TitleFg="#17243a"; SubFg="#50637a"; ListBg="#ffffff"; ListFg="#17243a"; ListBd="#899ab1"; PanelBg="#ffffff"; PanelBd="#a8b6ca"; BoxBg="#f8faff"; BoxFg="#17243a"; BoxBd="#a8b6ca"; BtnBg="#3f57c5"; CancelBg="#f5f7fc"; CancelFg="#22364d"; CancelBd="#8fa0b8"; HoverBg="#edf2fb"; SelectedBg="#dce5fb"; HoverOverlay="#0b1a33"; FocusRing="#2f49c0" } }
            $galleryXaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Wingetter Profile Gallery" Height="640" Width="900" MinHeight="520" MinWidth="780"
        WindowStartupLocation="CenterOwner" ResizeMode="CanResize" Background="$($g.WinBg)"
        FontFamily="Segoe UI" SnapsToDevicePixels="True" UseLayoutRounding="True">
    <Window.Resources>
        <Style x:Key="GalleryFocusRing">
            <Setter Property="Control.Template">
                <Setter.Value>
                    <ControlTemplate>
                        <Border Margin="-3" CornerRadius="10" BorderThickness="2" BorderBrush="$($g.FocusRing)" SnapsToDevicePixels="True"/>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <Style x:Key="DialogButton" TargetType="Button">
            <Setter Property="Padding" Value="18,8"/>
            <Setter Property="MinHeight" Value="34"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="FocusVisualStyle" Value="{StaticResource GalleryFocusRing}"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Grid>
                            <Border x:Name="ButtonBorder" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="8" Padding="{TemplateBinding Padding}">
                                <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                            </Border>
                            <Border x:Name="ButtonHover" Background="$($g.HoverOverlay)" CornerRadius="8" Opacity="0" IsHitTestVisible="False"/>
                        </Grid>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="ButtonHover" Property="Opacity" Value="0.08"/></Trigger>
                            <Trigger Property="IsPressed" Value="True"><Setter TargetName="ButtonHover" Property="Opacity" Value="0.16"/></Trigger>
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
            <Setter Property="FocusVisualStyle" Value="{StaticResource GalleryFocusRing}"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="ListBoxItem">
                        <Border x:Name="ItemBorder" Background="Transparent" CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="ItemBorder" Property="Background" Value="$($g.HoverBg)"/></Trigger>
                            <Trigger Property="IsSelected" Value="True"><Setter TargetName="ItemBorder" Property="Background" Value="$($g.SelectedBg)"/></Trigger>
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
            <TextBlock Text="Profile gallery" Foreground="$($g.TitleFg)" FontSize="20" FontWeight="SemiBold"/>
            <TextBlock Text="Picking a profile checks its hash. Importing one only ticks its apps, so you still review everything before it runs." Foreground="$($g.SubFg)" FontSize="12.5" Margin="0,4,0,0" TextWrapping="Wrap"/>
        </StackPanel>
        <Grid Grid.Row="1">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="270"/>
                <ColumnDefinition Width="16"/>
                <ColumnDefinition Width="*"/>
            </Grid.ColumnDefinitions>
            <Border Grid.Column="0" Background="$($g.ListBg)" BorderBrush="$($g.ListBd)" BorderThickness="1" CornerRadius="8" Padding="4">
                <ListBox x:Name="ProfilesList" Background="Transparent" Foreground="$($g.ListFg)" BorderThickness="0" AutomationProperties.Name="Available profile gallery profiles"/>
            </Border>
            <Border Grid.Column="2" Background="$($g.PanelBg)" BorderBrush="$($g.PanelBd)" BorderThickness="1" CornerRadius="8" Padding="14">
                <Grid>
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>
                    <TextBlock x:Name="ProfileTitle" Text="Choose a profile" Foreground="$($g.TitleFg)" FontSize="15" FontWeight="SemiBold" Margin="0,0,0,10"/>
                    <Border Grid.Row="1" Background="$($g.BoxBg)" BorderThickness="1" CornerRadius="6">
                        <Border.Style>
                            <Style TargetType="Border">
                                <Setter Property="BorderBrush" Value="$($g.BoxBd)"/>
                                <Style.Triggers>
                                    <Trigger Property="IsKeyboardFocusWithin" Value="True"><Setter Property="BorderBrush" Value="$($g.FocusRing)"/></Trigger>
                                </Style.Triggers>
                            </Style>
                        </Border.Style>
                        <TextBox x:Name="PreviewBox" IsReadOnly="True" AcceptsReturn="True" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto" Background="Transparent" Foreground="$($g.BoxFg)" BorderThickness="0" FontFamily="Consolas" FontSize="12.5" Padding="10" AutomationProperties.Name="Profile package review"/>
                    </Border>
                </Grid>
            </Border>
        </Grid>
        <Grid Grid.Row="2" Margin="0,16,0,0">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="*"/>
                <ColumnDefinition Width="Auto"/>
            </Grid.ColumnDefinitions>
            <TextBlock x:Name="GalleryStatus" Grid.Column="0" Text="Pick a profile to check its hash and see its package IDs." Foreground="$($g.SubFg)" FontSize="12" VerticalAlignment="Center" TextWrapping="Wrap"/>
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
            # Themed scroll bars and text box chrome; the gallery's own button styles still win.
            Add-WingetterDialogStyles -Window $galleryWin -IsDark $ui["IsDark"]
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
                    $ProgressText.Text = "Imported gallery profile '$($imported.Name)' and selected $loaded of $($ids.Count) apps. $missing aren't in the Wingetter catalog."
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
                $ui["LastImportWarnings"] = @($import.Warnings)

                $loaded = & $ApplyPackageList ([object[]]$import.PackageEntries)
                $missing = $ids.Count - $loaded
                $sourceSuffix = if ($import.SourceNames.Count -gt 0) { " Sources: $(@($import.SourceNames | Select-Object -Unique) -join ', ')." } else { "" }
                # The first warning stays in the status line next to the result, so it isn't overwritten.
                $warningSuffix = if ($import.Warnings.Count -gt 0) { " Check before running: $($import.Warnings[0])" } else { "" }
                if ($missing -gt 0) {
                    $ProgressText.Text = "Imported '$($import.GroupName)' ($($import.Format)) and selected $loaded of $($ids.Count) apps. $missing aren't in the Wingetter catalog.$sourceSuffix$warningSuffix"
                } else {
                    $ProgressText.Text = "Imported '$($import.GroupName)' ($($import.Format)) and selected all $loaded apps.$sourceSuffix$warningSuffix"
                }

                # Offer saving as a group in the status line instead of a Yes/No box.
                $saveLink = [System.Windows.Documents.Hyperlink]::new([System.Windows.Documents.Run]::new("Save as group"))
                $saveLink.SetResourceReference([System.Windows.Documents.TextElement]::ForegroundProperty, "AccentText")
                [System.Windows.Automation.AutomationProperties]::SetName($saveLink, "Save $($import.GroupName) as a group")
                $saveName = [string]$import.GroupName
                $saveIds = $ids
                $saveEntries = [object[]]$import.PackageEntries
                $saveLink.Add_Click({
                    try {
                        Save-GroupToFile -Name $saveName -PackageIds $saveIds -PackageEntries $saveEntries
                        & $RefreshGroupCombo
                        $ProgressText.Text = "Saved '$saveName' as a group."
                    } catch {
                        $ProgressText.Text = "Couldn't save '$saveName': $($_.Exception.Message)"
                    }
                }.GetNewClosure())
                [void]$ProgressText.Inlines.Add([System.Windows.Documents.Run]::new(" "))
                [void]$ProgressText.Inlines.Add($saveLink)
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
        $theme = if ($ui["IsDark"]) { $ui["Themes"]["Dark"] } else { $ui["Themes"]["Light"] }
        $statusBg = Get-WingetterLogRowBackground -Theme $theme -StatusKind $statusKind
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
        $statusBadge.CornerRadius = [System.Windows.CornerRadius]::new(6)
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
        $statusText.Text = $Status; $statusText.FontSize = 10.5; $statusText.FontWeight = [System.Windows.FontWeights]::SemiBold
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
        # The Library's ticks lock with the catalog's while a run is going.
        if ($null -ne $ui["LibraryList"]) { $ui["LibraryList"].IsEnabled = -not $pkgRunning }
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
        & $EnterSelectionBatch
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
                    # One readable column: wide enough for the name and its badge, not the whole pane.
                    $card.Width = 600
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
            & $ExitSelectionBatch
        }

        $UpdateAllBtn.Content = "Back to catalog"
        $UpdateAllBtn.ToolTip = "Return to the full install catalog."
        $Window.FindName("ViewSwitchTitle").Text = "Catalog"
        $ui["WorkspaceTitle"].Text = "Installed apps"
        $ui["WorkspaceSubtitle"].Text = "Review detected catalog apps and choose which packages to update."
        $SearchPlaceholder.Text = "Search installed apps"
        $IncludePinnedCheck.Visibility = [System.Windows.Visibility]::Visible
        $ProgressText.Text = "$installedCount installed apps are ready to review. Uncheck anything you want to skip."
        $ToolbarHintText.Text = Get-WingetterString "UpdateReviewHint"

        $SelectAllBtn.Content = "Select visible"
        $DeselectAllBtn.Content = "Clear visible"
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
        & $EnterSelectionBatch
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
            & $ExitSelectionBatch
        }

        $UpdateAllBtn.Content = "Browse installed apps"
        $UpdateAllBtn.ToolTip = "Show installed apps from this catalog so you can choose what to update."
        $Window.FindName("ViewSwitchTitle").Text = "Updates"
        $ui["WorkspaceTitle"].Text = "Discover apps"
        $ui["WorkspaceSubtitle"].Text = "Browse and select from $($ui["TotalApps"]) curated packages ready for WinGet."
        $SearchPlaceholder.Text = "Search apps or Winget IDs"
        $IncludePinnedCheck.Visibility = [System.Windows.Visibility]::Collapsed
        $SelectAllBtn.Content = Get-WingetterString "SelectVisible"
        $DeselectAllBtn.Content = Get-WingetterString "ClearVisible"
        $ToolbarHintText.Text = Get-WingetterString "BrowseHint"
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
        [void]$stack.Children.Add((& $NewPageText $Label 11 "SecondaryText" "SemiBold"))
        $valueText = & $NewPageText $Value 22 "PrimaryText" "SemiBold"
        $valueText.Margin = [System.Windows.Thickness]::new(0, 6, 0, 0)
        $valueText.TextTrimming = [System.Windows.TextTrimming]::CharacterEllipsis
        $valueText.TextWrapping = [System.Windows.TextWrapping]::NoWrap
        [void]$stack.Children.Add($valueText)
        $captionText = & $NewPageText $Caption 11 "SecondaryText"
        $captionText.Margin = [System.Windows.Thickness]::new(0, 3, 0, 0)
        [void]$stack.Children.Add($captionText)
        # Even gutters on both sides; the row helper pulls the outer edges back flush.
        $card = & $NewPageCard $stack ([System.Windows.Thickness]::new(5, 0, 5, 0)) ([System.Windows.Thickness]::new(14))
        return [PSCustomObject]@{ Card = $card; Value = $valueText; Caption = $captionText }
    }
    $NewPageMetricRow = {
        param([object[]]$Metrics)
        $row = New-Object System.Windows.Controls.Primitives.UniformGrid
        $row.Rows = 1
        $row.Columns = @($Metrics).Count
        $row.Margin = [System.Windows.Thickness]::new(-5, 0, -5, 0)
        foreach ($metric in @($Metrics)) { [void]$row.Children.Add($metric.Card) }
        return $row
    }
    # A titled card that sits below the previous block with the standard gap.
    $NewPageSection = {
        param([string]$Title, [string]$Subtitle = "", [string]$TitleResource = "PrimaryText")
        $stack = New-Object System.Windows.Controls.StackPanel
        [void]$stack.Children.Add((& $NewPageText $Title 14 $TitleResource "SemiBold"))
        if ($Subtitle) {
            $subtitleText = & $NewPageText $Subtitle 11.5 "SecondaryText"
            $subtitleText.Margin = [System.Windows.Thickness]::new(0, 4, 0, 10)
            [void]$stack.Children.Add($subtitleText)
        }
        $card = & $NewPageCard $stack ([System.Windows.Thickness]::new(0, 16, 0, 0))
        return [PSCustomObject]@{ Card = $card; Body = $stack }
    }
    $NewPageTable = {
        param([string[]]$Headers, [object[]]$Rows, [string]$EmptyText = "Nothing here yet.")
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
        $headerBorder.CornerRadius = [System.Windows.CornerRadius]::new(6, 6, 0, 0)
        for ($i = 0; $i -lt $Headers.Count; $i++) {
            $headerText = & $NewPageText $Headers[$i] 11 "SecondaryText" "SemiBold"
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
                # The first column names the row, so it reads in the primary color; the rest are details.
                $cell = & $NewPageText $cellText 11.5 $(if ($i -eq 0) { "PrimaryText" } else { "SecondaryText" })
                $cell.Margin = [System.Windows.Thickness]::new(10, 9, 10, 9)
                $cell.TextWrapping = [System.Windows.TextWrapping]::NoWrap
                $cell.TextTrimming = [System.Windows.TextTrimming]::CharacterEllipsis
                if ($cellText.Length -gt 24) { $cell.ToolTip = $cellText }
                [System.Windows.Controls.Grid]::SetColumn($cell, $i)
                [void]$rowGrid.Children.Add($cell)
            }
            # Rows are separated by a hairline divider instead of each being its own boxed card.
            $rowBorder = New-Object System.Windows.Controls.Border
            & $SetPageResource $rowBorder ([System.Windows.Controls.Border]::BorderBrushProperty) "DividerBrush"
            $rowBorder.BorderThickness = [System.Windows.Thickness]::new(0, 0, 0, 1)
            $rowBorder.Background = [System.Windows.Media.Brushes]::Transparent
            $rowBorder.Child = $rowGrid
            [void]$table.Children.Add($rowBorder)
        }
        if ($rowCount -eq 0) {
            $empty = & $NewPageText $EmptyText 11.5 "SecondaryText"
            $empty.Margin = [System.Windows.Thickness]::new(10, 16, 10, 8)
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
        $actions.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
        $actions.Margin = [System.Windows.Thickness]::new(16, 0, 0, 0)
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
    $profilesPage = & $NewPageShell "Profiles" "Saved groups of apps you can apply in one step, on this PC or the next one."
    $profilesGalleryBtn = & $NewPageButton "Profile gallery" "Browse the public profiles. Each one is hash-checked before you see it."
    $profilesImportBtn = & $NewPageButton "Import profile" "Import a group from a WinGet export, a Wingetter group file or a list of package IDs."
    $profilesNewBtn = & $NewPageButton "Save selection" "Save the apps you've ticked as a new profile."
    foreach ($profileAction in @($profilesGalleryBtn, $profilesImportBtn, $profilesNewBtn)) { [void]$profilesPage.Actions.Children.Add($profileAction) }
    $profilesBuiltInMetric = & $NewPageMetric "Starter groups" "0" "Ready-made sets that ship with Wingetter"
    $profilesSavedMetric = & $NewPageMetric "Saved profiles" "0" "Groups you've saved on this PC"
    $profilesCatalogMetric = & $NewPageMetric "Catalog apps" "$($ui["TotalApps"])" "Apps a profile can include"
    [void]$profilesPage.Body.Children.Add((& $NewPageMetricRow @($profilesBuiltInMetric, $profilesSavedMetric, $profilesCatalogMetric)))
    $profilesSection = & $NewPageSection "Profiles and groups" "Choose one from the group list on Explore to tick its apps before anything runs."
    $profilesTableHost = New-Object System.Windows.Controls.StackPanel
    $profilesTableHost.Tag = "ProfilesTableHost"
    [void]$profilesSection.Body.Children.Add($profilesTableHost)
    [void]$profilesPage.Body.Children.Add($profilesSection.Card)
    $profilesInfo = & $NewPageSection "How profiles work" "" "AccentText"
    foreach ($step in @(
        "1. On Explore, pick a starter group or a saved profile from the group list and choose Apply group.",
        "2. Check the ticked apps and their sources, and untick anything you don't want.",
        "3. Choose Review & install. You'll see the full plan before anything changes."
    )) {
        $stepText = & $NewPageText $step 11.5 "SecondaryText"
        $stepText.Margin = [System.Windows.Thickness]::new(0, 8, 0, 0)
        [void]$profilesInfo.Body.Children.Add($stepText)
    }
    [void]$profilesPage.Body.Children.Add($profilesInfo.Card)
    $ui["PageControls"]["ProfilesTableHost"] = $profilesTableHost
    $ui["PageControls"]["ProfilesBuiltInValue"] = $profilesBuiltInMetric.Value
    $ui["PageControls"]["ProfilesSavedValue"] = $profilesSavedMetric.Value
    & $RegisterPage "Profiles" $profilesPage

    # Installed apps page
    $installedPage = & $NewPageShell "Installed" "Catalog apps Wingetter found on this PC."
    $installedCatalogBtn = & $NewPageButton "Browse catalog" "Go back to the Explore page."
    $installedUpdatesBtn = & $NewPageButton "Review updates" "See which installed apps have a newer version."
    $installedUninstallBtn = & $NewPageButton "Uninstall selected" "Review an uninstall plan for the ticked apps that are installed."
    foreach ($installedAction in @($installedCatalogBtn, $installedUpdatesBtn, $installedUninstallBtn)) { [void]$installedPage.Actions.Children.Add($installedAction) }
    $installedTotalMetric = & $NewPageMetric "Installed apps" "0" "Catalog apps found on this PC"
    $installedUpdatesMetric = & $NewPageMetric "Updates available" "0" "Newer versions ready to review"
    $installedSourcesMetric = & $NewPageMetric "Sources" "0" "Where they were installed from"
    $installedSelectedMetric = & $NewPageMetric "Selected" "0" "Apps in the review queue"
    [void]$installedPage.Body.Children.Add((& $NewPageMetricRow @($installedTotalMetric, $installedUpdatesMetric, $installedSourcesMetric, $installedSelectedMetric)))
    $installedSection = & $NewPageSection "Installed catalog apps" "Only apps in the Wingetter catalog show up here. Hover a cut-off value to see all of it."
    $installedTableHost = New-Object System.Windows.Controls.StackPanel
    [void]$installedSection.Body.Children.Add($installedTableHost)
    [void]$installedPage.Body.Children.Add($installedSection.Card)
    $ui["PageControls"]["InstalledTableHost"] = $installedTableHost
    $ui["PageControls"]["InstalledTotalValue"] = $installedTotalMetric.Value
    $ui["PageControls"]["InstalledUpdatesValue"] = $installedUpdatesMetric.Value
    $ui["PageControls"]["InstalledSourcesValue"] = $installedSourcesMetric.Value
    $ui["PageControls"]["InstalledSelectedValue"] = $installedSelectedMetric.Value
    & $RegisterPage "Installed" $installedPage

    # Updates page
    $updatesPage = & $NewPageShell "Updates" "Installed apps with a newer version. You pick which ones run."
    $updatesRunBtn = & $NewPageButton "Review updates" "Open these apps on Explore, ticked, so you can untick any you want to skip."
    $updatesPolicyBtn = & $NewPageButton "Update policy" "Set deferrals and maintenance windows for scheduled update checks."
    foreach ($updatesAction in @($updatesRunBtn, $updatesPolicyBtn)) { [void]$updatesPage.Actions.Children.Add($updatesAction) }
    $updatesAvailableMetric = & $NewPageMetric "Updates available" "0" "Apps with a newer version"
    $updatesCurrentMetric = & $NewPageMetric "Up to date" "0" "Installed catalog apps on the latest version"
    $updatesSelectedMetric = & $NewPageMetric "Selected" "0" "Apps in the review queue"
    [void]$updatesPage.Body.Children.Add((& $NewPageMetricRow @($updatesAvailableMetric, $updatesCurrentMetric, $updatesSelectedMetric)))
    $updatesSection = & $NewPageSection "Available updates" "Review updates ticks these apps on Explore. Nothing runs until you confirm the plan."
    $updatesTableHost = New-Object System.Windows.Controls.StackPanel
    [void]$updatesSection.Body.Children.Add($updatesTableHost)
    $updatesStatusText = & $NewPageText "" 11.5 "AccentText" "SemiBold"
    $updatesStatusText.Margin = [System.Windows.Thickness]::new(0, 10, 0, 0)
    $updatesStatusText.Visibility = [System.Windows.Visibility]::Collapsed
    [void]$updatesSection.Body.Children.Add($updatesStatusText)
    [void]$updatesPage.Body.Children.Add($updatesSection.Card)
    $ui["PageControls"]["UpdatesTableHost"] = $updatesTableHost
    $ui["PageControls"]["UpdatesStatusText"] = $updatesStatusText
    $ui["PageControls"]["UpdatesAvailableValue"] = $updatesAvailableMetric.Value
    $ui["PageControls"]["UpdatesCurrentValue"] = $updatesCurrentMetric.Value
    $ui["PageControls"]["UpdatesSelectedValue"] = $updatesSelectedMetric.Value
    & $RegisterPage "Updates" $updatesPage

    # Trust and source policy page
    $policyPage = & $NewPageShell "Policy" "Choose which package sources you trust and when update checks may run."
    $policySourceBtn = & $NewPageButton "Edit sources" "Edit the trusted source list and any private sources."
    $policyUpdateBtn = & $NewPageButton "Update policy" "Set deferrals and maintenance windows for scheduled update checks."
    foreach ($policyAction in @($policySourceBtn, $policyUpdateBtn)) { [void]$policyPage.Actions.Children.Add($policyAction) }
    $policyTrustedMetric = & $NewPageMetric "Trusted sources" "0" "Allowed by your source policy"
    $policyPrivateMetric = & $NewPageMetric "Private sources" "0" "Company or internal sources"
    $policyEnforcedMetric = & $NewPageMetric "Enforcement" "Off" "When on, untrusted sources are refused"
    [void]$policyPage.Body.Children.Add((& $NewPageMetricRow @($policyTrustedMetric, $policyPrivateMetric, $policyEnforcedMetric)))
    $policyGrid = New-Object System.Windows.Controls.Grid
    $policyGrid.Margin = [System.Windows.Thickness]::new(0, 16, 0, 0)
    [void]$policyGrid.ColumnDefinitions.Add((New-Object System.Windows.Controls.ColumnDefinition))
    $policyGrid.ColumnDefinitions[0].Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
    $policySummaryColumn = New-Object System.Windows.Controls.ColumnDefinition
    $policySummaryColumn.Width = [System.Windows.GridLength]::new(0.42, [System.Windows.GridUnitType]::Star)
    [void]$policyGrid.ColumnDefinitions.Add($policySummaryColumn)
    $policySourceSection = & $NewPageSection "Sources" "The same list every run checks before it installs anything."
    $policySourceSection.Card.Margin = [System.Windows.Thickness]::new(0, 0, 8, 0)
    $policySourceTableHost = New-Object System.Windows.Controls.StackPanel
    [void]$policySourceSection.Body.Children.Add($policySourceTableHost)
    [System.Windows.Controls.Grid]::SetColumn($policySourceSection.Card, 0)
    [void]$policyGrid.Children.Add($policySourceSection.Card)
    $policySummary = & $NewPageSection "Policy summary" "" "AccentText"
    $policySummary.Card.Margin = [System.Windows.Thickness]::new(8, 0, 0, 0)
    $policySummaryText = & $NewPageText "Loading policy state..." 11.5 "PrimaryText"
    $policySummaryText.Margin = [System.Windows.Thickness]::new(0, 10, 0, 10)
    $policySummaryText.LineHeight = 20
    [void]$policySummary.Body.Children.Add($policySummaryText)
    $policySummaryNote = & $NewPageText "Use the buttons above to make changes. Every install, update and uninstall checks the active policy again right before it runs." 11 "SecondaryText"
    [void]$policySummary.Body.Children.Add($policySummaryNote)
    [System.Windows.Controls.Grid]::SetColumn($policySummary.Card, 1)
    [void]$policyGrid.Children.Add($policySummary.Card)
    [void]$policyPage.Body.Children.Add($policyGrid)
    $ui["PageControls"]["PolicySourceTableHost"] = $policySourceTableHost
    $ui["PageControls"]["PolicyTrustedValue"] = $policyTrustedMetric.Value
    $ui["PageControls"]["PolicyPrivateValue"] = $policyPrivateMetric.Value
    $ui["PageControls"]["PolicyEnforcedValue"] = $policyEnforcedMetric.Value
    $ui["PageControls"]["PolicySummaryText"] = $policySummaryText
    & $RegisterPage "Policy" $policyPage

    # Diagnostics page
    $diagnosticsPage = & $NewPageShell "Diagnostics" "Check WinGet, your sources and this PC when an install won't go through."
    $diagnosticsRunBtn = & $NewPageButton "Run health checks" "Check WinGet, the configured sources, free disk space and permissions again."
    $diagnosticsExportBtn = & $NewPageButton "Export diagnostics" "Save a redacted diagnostics ZIP you can send to support."
    foreach ($diagnosticsAction in @($diagnosticsRunBtn, $diagnosticsExportBtn)) { [void]$diagnosticsPage.Actions.Children.Add($diagnosticsAction) }
    $diagWinGetMetric = & $NewPageMetric "WinGet" "Checking" "Client readiness"
    $diagSourceMetric = & $NewPageMetric "Sources" "Checking" "Configured sources"
    $diagDiskMetric = & $NewPageMetric "Free disk space" "-" "On the Windows drive"
    $diagPermissionMetric = & $NewPageMetric "Permissions" "-" "This Wingetter window"
    [void]$diagnosticsPage.Body.Children.Add((& $NewPageMetricRow @($diagWinGetMetric, $diagSourceMetric, $diagDiskMetric, $diagPermissionMetric)))
    $diagnosticsStatusText = & $NewPageText "Checked when this page opened." 11 "SecondaryText"
    $diagnosticsStatusText.Margin = [System.Windows.Thickness]::new(0, 10, 0, 0)
    [void]$diagnosticsPage.Body.Children.Add($diagnosticsStatusText)
    $diagnosticsGrid = New-Object System.Windows.Controls.Grid
    $diagnosticsGrid.Margin = [System.Windows.Thickness]::new(0, 6, 0, 0)
    [void]$diagnosticsGrid.ColumnDefinitions.Add((New-Object System.Windows.Controls.ColumnDefinition))
    $diagnosticsGrid.ColumnDefinitions[0].Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
    $diagnosticsToolsColumn = New-Object System.Windows.Controls.ColumnDefinition
    $diagnosticsToolsColumn.Width = [System.Windows.GridLength]::new(0.42, [System.Windows.GridUnitType]::Star)
    [void]$diagnosticsGrid.ColumnDefinitions.Add($diagnosticsToolsColumn)
    $diagnosticsRecent = & $NewPageSection "Recent activity" "The latest package run and the installed-app scan."
    $diagnosticsRecent.Card.Margin = [System.Windows.Thickness]::new(0, 10, 8, 0)
    $diagnosticsActivityHost = New-Object System.Windows.Controls.StackPanel
    [void]$diagnosticsRecent.Body.Children.Add($diagnosticsActivityHost)
    [System.Windows.Controls.Grid]::SetColumn($diagnosticsRecent.Card, 0)
    [void]$diagnosticsGrid.Children.Add($diagnosticsRecent.Card)
    $diagnosticsTools = & $NewPageSection "Tools" "Open the files support usually asks for." "AccentText"
    $diagnosticsTools.Card.Margin = [System.Windows.Thickness]::new(8, 10, 0, 0)
    $diagnosticsLogsBtn = & $NewPageButton "Open logs folder" "Open the folder with a log for every install, update and uninstall run."
    $diagnosticsSourceReportBtn = & $NewPageButton "Export source report" "Save your source policy and the winget source commands, redacted."
    $diagnosticsSettingsFolderBtn = & $NewPageButton "Open settings folder" "Open the folder that holds your settings, groups and policies."
    foreach ($toolButton in @($diagnosticsLogsBtn, $diagnosticsSourceReportBtn, $diagnosticsSettingsFolderBtn)) {
        $toolButton.Margin = [System.Windows.Thickness]::new(0, 8, 0, 0)
        $toolButton.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Stretch
        [void]$diagnosticsTools.Body.Children.Add($toolButton)
    }
    [System.Windows.Controls.Grid]::SetColumn($diagnosticsTools.Card, 1)
    [void]$diagnosticsGrid.Children.Add($diagnosticsTools.Card)
    [void]$diagnosticsPage.Body.Children.Add($diagnosticsGrid)
    $ui["PageControls"]["DiagnosticsRunBtn"] = $diagnosticsRunBtn
    $ui["PageControls"]["DiagnosticsExportBtn"] = $diagnosticsExportBtn
    $ui["PageControls"]["DiagnosticsWinGetValue"] = $diagWinGetMetric.Value
    $ui["PageControls"]["DiagnosticsSourceValue"] = $diagSourceMetric.Value
    $ui["PageControls"]["DiagnosticsDiskValue"] = $diagDiskMetric.Value
    $ui["PageControls"]["DiagnosticsDiskCaption"] = $diagDiskMetric.Caption
    $ui["PageControls"]["DiagnosticsPermissionValue"] = $diagPermissionMetric.Value
    $ui["PageControls"]["DiagnosticsPermissionCaption"] = $diagPermissionMetric.Caption
    $ui["PageControls"]["DiagnosticsStatusText"] = $diagnosticsStatusText
    $ui["PageControls"]["DiagnosticsActivityHost"] = $diagnosticsActivityHost
    & $RegisterPage "Diagnostics" $diagnosticsPage

    # Settings page
    $settingsPage = & $NewPageShell "Settings" "Appearance, run defaults and privacy for this PC."
    # A checkbox with a short explanation under it, lined up with the label text.
    $NewSettingsOption = {
        param([object]$Panel, [object]$Check, [string]$Help, [bool]$First = $false)
        $Check.Margin = [System.Windows.Thickness]::new(0, $(if ($First) { 12 } else { 16 }), 0, 0)
        [void]$Panel.Children.Add($Check)
        $helpText = & $NewPageText $Help 11 "SecondaryText"
        $helpText.Margin = [System.Windows.Thickness]::new(26, 3, 0, 0)
        [void]$Panel.Children.Add($helpText)
    }
    $settingsGrid = New-Object System.Windows.Controls.Grid
    [void]$settingsGrid.ColumnDefinitions.Add((New-Object System.Windows.Controls.ColumnDefinition))
    $settingsGrid.ColumnDefinitions[0].Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
    $settingsRightColumn = New-Object System.Windows.Controls.ColumnDefinition
    $settingsRightColumn.Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
    [void]$settingsGrid.ColumnDefinitions.Add($settingsRightColumn)
    $settingsLeft = New-Object System.Windows.Controls.StackPanel
    $settingsLeft.Margin = [System.Windows.Thickness]::new(0, 0, 8, 0)
    [System.Windows.Controls.Grid]::SetColumn($settingsLeft, 0)
    [void]$settingsGrid.Children.Add($settingsLeft)
    $settingsRight = New-Object System.Windows.Controls.StackPanel
    $settingsRight.Margin = [System.Windows.Thickness]::new(8, 0, 0, 0)
    [System.Windows.Controls.Grid]::SetColumn($settingsRight, 1)
    [void]$settingsGrid.Children.Add($settingsRight)

    $appearanceSection = & $NewPageSection "Appearance"
    $appearanceSection.Card.Margin = [System.Windows.Thickness]::new(0)
    $appearanceRow = New-Object System.Windows.Controls.Grid
    $appearanceRow.Margin = [System.Windows.Thickness]::new(0, 10, 0, 0)
    [void]$appearanceRow.ColumnDefinitions.Add((New-Object System.Windows.Controls.ColumnDefinition))
    $appearanceRow.ColumnDefinitions[0].Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
    $appearanceButtonColumn = New-Object System.Windows.Controls.ColumnDefinition
    $appearanceButtonColumn.Width = [System.Windows.GridLength]::Auto
    [void]$appearanceRow.ColumnDefinitions.Add($appearanceButtonColumn)
    $appearanceText = New-Object System.Windows.Controls.StackPanel
    $settingsThemeText = & $NewPageText "Dark theme" 12 "AccentText" "SemiBold"
    [void]$appearanceText.Children.Add($settingsThemeText)
    $appearanceDescription = & $NewPageText "The theme button in the header switches it too." 11 "SecondaryText"
    $appearanceDescription.Margin = [System.Windows.Thickness]::new(0, 3, 0, 0)
    [void]$appearanceText.Children.Add($appearanceDescription)
    [void]$appearanceRow.Children.Add($appearanceText)
    $settingsThemeBtn = & $NewPageButton "Switch theme" "Switch between the dark and light themes."
    [System.Windows.Controls.Grid]::SetColumn($settingsThemeBtn, 1)
    [void]$appearanceRow.Children.Add($settingsThemeBtn)
    [void]$appearanceSection.Body.Children.Add($appearanceRow)
    $settingsMatchThemeCheck = New-Object System.Windows.Controls.CheckBox
    $settingsMatchThemeCheck.Content = "Match the Windows app theme"
    $settingsMatchThemeCheck.IsChecked = [bool]$ui["Settings"].MatchWindowsTheme
    $settingsTextSizeCheck = New-Object System.Windows.Controls.CheckBox
    $settingsTextSizeCheck.Content = "Follow the Windows text size"
    $settingsTextSizeCheck.IsChecked = [bool]$ui["Settings"].FollowWindowsTextSize
    & $NewSettingsOption $appearanceSection.Body $settingsMatchThemeCheck "Uses the light or dark app mode from your Windows color settings. Switching the theme yourself turns this off."
    & $NewSettingsOption $appearanceSection.Body $settingsTextSizeCheck "When Text size in Windows accessibility settings is above 100%, the whole window grows with it, as far as it still fits on screen."
    $contrastNote = & $NewPageText "A Windows contrast theme always wins. While one is on, Wingetter uses its colors." 11 "SecondaryText"
    $contrastNote.Margin = [System.Windows.Thickness]::new(0, 16, 0, 0)
    [void]$appearanceSection.Body.Children.Add($contrastNote)
    [void]$settingsLeft.Children.Add($appearanceSection.Card)

    $settingsSilentCheck = New-Object System.Windows.Controls.CheckBox
    $settingsSilentCheck.Content = "Install silently when supported"
    $settingsSilentCheck.IsChecked = [bool]$SilentCheck.IsChecked
    $settingsAgreementsCheck = New-Object System.Windows.Controls.CheckBox
    $settingsAgreementsCheck.Content = "Accept package and source agreements"
    $settingsAgreementsCheck.IsChecked = [bool]$AcceptCheck.IsChecked
    $settingsShortcutCheck = New-Object System.Windows.Controls.CheckBox
    $settingsShortcutCheck.Content = "Remove new desktop shortcuts"
    $settingsShortcutCheck.IsChecked = [bool]$RemoveShortcutsCheck.IsChecked
    $settingsShortcutCheck.ToolTip = $RemoveShortcutsCheck.ToolTip
    $runDefaultsSection = & $NewPageSection "Run defaults" "Used for every install and update run. The same switches sit beside the review queue."
    & $NewSettingsOption $runDefaultsSection.Body $settingsSilentCheck "Runs installers without their setup windows when the package allows it." $true
    & $NewSettingsOption $runDefaultsSection.Body $settingsAgreementsCheck "Accepts package and source license terms so a run doesn't stop to ask."
    & $NewSettingsOption $runDefaultsSection.Body $settingsShortcutCheck "After a run, deletes desktop shortcuts the run created. Shortcuts you already had stay."
    [void]$settingsLeft.Children.Add($runDefaultsSection.Card)

    $settingsIconCheck = New-Object System.Windows.Controls.CheckBox
    $settingsIconCheck.Content = "Fetch missing app icons from Google"
    $settingsIconCheck.IsChecked = [bool]$DownloadIconsCheck.IsChecked
    $settingsUpdateCheck = New-Object System.Windows.Controls.CheckBox
    $settingsUpdateCheck.Content = "Tell me when a newer Wingetter is out"
    $settingsUpdateCheck.IsChecked = [bool]$ui["Settings"].CheckForUpdates
    $settingsUpdateCheck.ToolTip = "Once a day at startup, Wingetter reads one small file from its GitHub repository and compares versions. Nothing is downloaded or installed."
    $settingsWatcherCheck = New-Object System.Windows.Controls.CheckBox
    $settingsWatcherCheck.Content = "Check my apps for updates every day"
    $settingsWatcherCheck.IsChecked = [bool]$ui["Settings"].UpdateWatcherEnabled
    $settingsWatcherCheck.ToolTip = "Adds a Windows scheduled task that runs at 9:00 AM, or at your next sign-in if the PC was off. It lists which catalog apps have updates, shows a notification, and saves the result under %APPDATA%\Wingetter\logs\update-checks. It never installs anything and skips metered networks. Turning this off removes the task."
    $settingsCorporateCheck = New-Object System.Windows.Controls.CheckBox
    $settingsCorporateCheck.Content = "Enforce trusted source policy"
    $settingsCorporateCheck.IsChecked = [bool]$CorporateModeCheck.IsChecked
    $privacySection = & $NewPageSection "Privacy and updates"
    $privacySection.Card.Margin = [System.Windows.Thickness]::new(0)
    & $NewSettingsOption $privacySection.Body $settingsIconCheck "Most icons ship with Wingetter. This asks Google's favicon service for the few that don't." $true
    & $NewSettingsOption $privacySection.Body $settingsUpdateCheck "Once a day at startup, reads one small version file from GitHub. Nothing is downloaded or installed."
    & $NewSettingsOption $privacySection.Body $settingsWatcherCheck "A scheduled task checks your catalog apps at 9:00 AM and shows a notification. It never installs anything."
    & $NewSettingsOption $privacySection.Body $settingsCorporateCheck "Refuses any package whose source isn't on your trusted source list."
    $settingsStatusText = & $NewPageText "Changes are saved to this PC's Wingetter settings as you make them." 11 "SecondaryText"
    $settingsStatusText.Margin = [System.Windows.Thickness]::new(0, 16, 0, 0)
    [void]$privacySection.Body.Children.Add($settingsStatusText)
    [void]$settingsRight.Children.Add($privacySection.Card)
    [void]$settingsPage.Body.Children.Add($settingsGrid)
    $settingsInfo = & $NewPageSection "Local state" "Settings, policies, logs, caches and reports stay on this PC unless you export a file or a diagnostics bundle."
    [void]$settingsPage.Body.Children.Add($settingsInfo.Card)
    $ui["PageControls"]["SettingsThemeBtn"] = $settingsThemeBtn
    $ui["PageControls"]["SettingsThemeText"] = $settingsThemeText
    $ui["PageControls"]["SettingsMatchThemeCheck"] = $settingsMatchThemeCheck
    $ui["PageControls"]["SettingsTextSizeCheck"] = $settingsTextSizeCheck
    $ui["PageControls"]["SettingsIconCheck"] = $settingsIconCheck
    $ui["PageControls"]["SettingsCorporateCheck"] = $settingsCorporateCheck
    $ui["PageControls"]["SettingsSilentCheck"] = $settingsSilentCheck
    $ui["PageControls"]["SettingsAgreementsCheck"] = $settingsAgreementsCheck
    $ui["PageControls"]["SettingsShortcutCheck"] = $settingsShortcutCheck
    $ui["PageControls"]["SettingsWatcherCheck"] = $settingsWatcherCheck
    $ui["PageControls"]["SettingsStatusText"] = $settingsStatusText
    & $RegisterPage "Settings" $settingsPage

    # About page
    $aboutPage = & $NewPageShell "About" "What Wingetter is and how it treats your PC."
    $aboutContent = New-Object System.Windows.Controls.StackPanel
    $aboutBrandRow = New-Object System.Windows.Controls.Grid
    [void]$aboutBrandRow.ColumnDefinitions.Add((New-Object System.Windows.Controls.ColumnDefinition))
    $aboutBrandRow.ColumnDefinitions[0].Width = [System.Windows.GridLength]::Auto
    $aboutTextColumn = New-Object System.Windows.Controls.ColumnDefinition
    $aboutTextColumn.Width = [System.Windows.GridLength]::new(1, [System.Windows.GridUnitType]::Star)
    [void]$aboutBrandRow.ColumnDefinitions.Add($aboutTextColumn)
    $aboutMark = New-Object System.Windows.Controls.Border
    $aboutMark.Width = 56; $aboutMark.Height = 56; $aboutMark.CornerRadius = [System.Windows.CornerRadius]::new(12)
    $aboutMark.VerticalAlignment = [System.Windows.VerticalAlignment]::Top
    & $SetPageResource $aboutMark ([System.Windows.Controls.Border]::BackgroundProperty) "AccentGreenBg"
    $aboutMarkText = & $NewPageText "W" 28 "" "Bold"
    $aboutMarkText.Foreground = [System.Windows.Media.Brushes]::White
    $aboutMarkText.HorizontalAlignment = [System.Windows.HorizontalAlignment]::Center
    $aboutMarkText.VerticalAlignment = [System.Windows.VerticalAlignment]::Center
    $aboutMark.Child = $aboutMarkText
    [void]$aboutBrandRow.Children.Add($aboutMark)
    $aboutBrand = New-Object System.Windows.Controls.StackPanel
    $aboutBrand.Margin = [System.Windows.Thickness]::new(16, 0, 0, 0)
    [System.Windows.Controls.Grid]::SetColumn($aboutBrand, 1)
    $aboutTitle = & $NewPageText "Wingetter" 24 "PrimaryText" "SemiBold"
    [void]$aboutBrand.Children.Add($aboutTitle)
    $aboutVersion = & $NewPageText "Version $Script:WingetterVersion" 12 "AccentText" "SemiBold"
    $aboutVersion.Margin = [System.Windows.Thickness]::new(0, 2, 0, 0)
    [void]$aboutBrand.Children.Add($aboutVersion)
    $aboutCatalogChecked = & $NewPageText (Get-WingetterCatalogCheckedText) 11.5 "SecondaryText"
    $aboutCatalogChecked.Margin = [System.Windows.Thickness]::new(0, 4, 0, 0)
    [void]$aboutBrand.Children.Add($aboutCatalogChecked)
    $ui["PageControls"]["AboutCatalogCheckedText"] = $aboutCatalogChecked
    $aboutDescription = & $NewPageText "Wingetter installs and updates Windows apps from a curated WinGet catalog. You see the plan before anything runs, and what it records stays on this PC." 12 "SecondaryText"
    $aboutDescription.Margin = [System.Windows.Thickness]::new(0, 12, 0, 0)
    [void]$aboutBrand.Children.Add($aboutDescription)
    [void]$aboutBrandRow.Children.Add($aboutBrand)
    [void]$aboutContent.Children.Add((& $NewPageCard $aboutBrandRow))
    $aboutCatalogMetric = & $NewPageMetric "Catalog" "$($ui["TotalApps"])" "Curated apps"
    $aboutCategoryMetric = & $NewPageMetric "Categories" "$($Script:SoftwareDatabase.Keys.Count)" "Ways to browse them"
    $aboutGroupMetric = & $NewPageMetric "Starter groups" "$($ui["BuiltInGroups"].Count)" "Ready-made app sets"
    $aboutMetrics = & $NewPageMetricRow @($aboutCatalogMetric, $aboutCategoryMetric, $aboutGroupMetric)
    $aboutMetrics.Margin = [System.Windows.Thickness]::new(-5, 16, -5, 0)
    [void]$aboutContent.Children.Add($aboutMetrics)
    $aboutTrust = & $NewPageSection "How it works"
    foreach ($principle in @(
        "Nothing runs until you've seen the plan. Installs, updates and uninstalls each open a review first.",
        "Settings, logs, caches and reports stay on this PC. There's no telemetry.",
        "The update notice and icon downloads are optional, and both are listed in Settings.",
        "Source policies, profile hashes and exports are plain files you can open and check."
    )) {
        $principleText = & $NewPageText $principle 11.5 "SecondaryText"
        $principleText.Margin = [System.Windows.Thickness]::new(0, 8, 0, 0)
        [void]$aboutTrust.Body.Children.Add($principleText)
    }
    [void]$aboutContent.Children.Add($aboutTrust.Card)
    [void]$aboutPage.Body.Children.Add($aboutContent)
    & $RegisterPage "About" $aboutPage

    # ========================================================
    # LIBRARY PAGE: every package in the WinGet community source
    # ========================================================
    # The catalog is a hand-picked list. The Library lists every package in
    # WinGet's community source (catalog\winget-library.tsv). It loads in the
    # background the first time the page opens, filters through a DataView so
    # no PowerShell runs per row, and draws only the rows on screen. Ticking a
    # package outside the catalog gives it an off-screen checkbox in
    # AllCheckboxes, so the plan, export, group and command paths all see it.
    $libraryPage = & $NewPageShell "Library" "Every package in the WinGet community source. Anything you tick joins the same review queue as the catalog."
    [void]$libraryPage.Root.Children.Remove($libraryPage.Body.Parent)
    $libraryTintTriggers = New-Object System.Text.StringBuilder
    $libraryTints = @("#b03a2e", "#a04000", "#1f618d", "#7d3c98", "#1e8449", "#117a65", "#2c3e50", "#6c3483")
    for ($tintIndex = 0; $tintIndex -lt $libraryTints.Count; $tintIndex++) {
        [void]$libraryTintTriggers.Append("<DataTrigger Binding=`"{Binding Tint}`" Value=`"$tintIndex`"><Setter Property=`"Background`" Value=`"$($libraryTints[$tintIndex])`"/></DataTrigger>")
    }
    $libraryXaml = @"
<Grid xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" Margin="0,16,0,14">
    <Grid.RowDefinitions>
        <RowDefinition Height="Auto"/>
        <RowDefinition Height="Auto"/>
        <RowDefinition Height="*"/>
    </Grid.RowDefinitions>
    <Grid>
        <Grid.ColumnDefinitions>
            <ColumnDefinition Width="*"/>
            <ColumnDefinition Width="Auto"/>
            <ColumnDefinition Width="Auto"/>
        </Grid.ColumnDefinitions>
        <Border Background="{DynamicResource SurfaceRaisedBg}" BorderBrush="{DynamicResource SurfaceBorder}" BorderThickness="1" CornerRadius="10" Padding="12,0" Height="40">
            <Grid>
                <Grid.ColumnDefinitions>
                    <ColumnDefinition Width="Auto"/>
                    <ColumnDefinition Width="*"/>
                </Grid.ColumnDefinitions>
                <TextBlock Text="&#xE721;" FontFamily="Segoe MDL2 Assets" FontSize="14" Foreground="{DynamicResource SecondaryText}" VerticalAlignment="Center" Margin="0,0,8,0" IsHitTestVisible="False"/>
                <TextBlock x:Name="LibrarySearchHint" Grid.Column="1" Text="Search by name, package ID, publisher or tag" Foreground="{DynamicResource SecondaryText}" FontSize="12.5" VerticalAlignment="Center" IsHitTestVisible="False"/>
                <TextBox x:Name="LibrarySearchBox" Grid.Column="1" Background="Transparent" BorderThickness="0" FontSize="12.5" Foreground="{DynamicResource PrimaryText}" VerticalAlignment="Center" Padding="0,7" AutomationProperties.Name="Search the WinGet library"/>
            </Grid>
        </Border>
        <ComboBox x:Name="LibraryCategoryCombo" Grid.Column="1" Width="230" Margin="12,0,0,0" VerticalAlignment="Center" AutomationProperties.Name="Filter the library by category"/>
        <CheckBox x:Name="LibraryTickedOnly" Grid.Column="2" Content="Ticked only" Margin="16,0,4,0" VerticalAlignment="Center" AutomationProperties.Name="Show only the library packages you've ticked"/>
    </Grid>
    <TextBlock x:Name="LibraryStatusText" Grid.Row="1" Margin="2,10,0,8" FontSize="11.5" Foreground="{DynamicResource SecondaryText}" TextWrapping="Wrap" Text="Loading the WinGet library..."/>
    <Border Grid.Row="2" BorderBrush="{DynamicResource SurfaceBorder}" BorderThickness="1" CornerRadius="10" Background="{DynamicResource SurfaceRaisedBg}" Padding="4">
        <ListBox x:Name="LibraryList" Background="Transparent" BorderThickness="0" SelectionMode="Single"
                 VirtualizingPanel.IsVirtualizing="True" VirtualizingPanel.VirtualizationMode="Recycling" VirtualizingPanel.ScrollUnit="Pixel"
                 ScrollViewer.HorizontalScrollBarVisibility="Disabled" ScrollViewer.CanContentScroll="True"
                 AutomationProperties.Name="WinGet library packages. Space or Enter ticks the package.">
            <ListBox.ItemContainerStyle>
                <Style TargetType="ListBoxItem">
                    <Setter Property="Padding" Value="8,0"/>
                    <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
                    <Setter Property="FocusVisualStyle" Value="{DynamicResource FocusRing}"/>
                    <Setter Property="AutomationProperties.Name" Value="{Binding Name}"/>
                    <Setter Property="AutomationProperties.HelpText" Value="{Binding Id}"/>
                    <Setter Property="Template">
                        <Setter.Value>
                            <ControlTemplate TargetType="ListBoxItem">
                                <Border x:Name="RowBorder" Background="Transparent" CornerRadius="8" Padding="{TemplateBinding Padding}">
                                    <ContentPresenter/>
                                </Border>
                                <ControlTemplate.Triggers>
                                    <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="RowBorder" Property="Background" Value="{DynamicResource AppRowHoverBg}"/></Trigger>
                                    <DataTrigger Binding="{Binding Selected}" Value="True"><Setter TargetName="RowBorder" Property="Background" Value="{DynamicResource AppRowSelectedBg}"/></DataTrigger>
                                </ControlTemplate.Triggers>
                            </ControlTemplate>
                        </Setter.Value>
                    </Setter>
                </Style>
            </ListBox.ItemContainerStyle>
            <ListBox.ItemTemplate>
                <DataTemplate>
                    <Grid Height="46">
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="30"/>
                            <ColumnDefinition Width="38"/>
                            <ColumnDefinition Width="*"/>
                            <ColumnDefinition Width="220"/>
                            <ColumnDefinition Width="170"/>
                        </Grid.ColumnDefinitions>
                        <CheckBox VerticalAlignment="Center" Focusable="False" IsChecked="{Binding Selected, Mode=TwoWay, UpdateSourceTrigger=PropertyChanged}" AutomationProperties.Name="{Binding Name, StringFormat='Select {0}'}"/>
                        <Border Grid.Column="1" Width="28" Height="28" CornerRadius="6" HorizontalAlignment="Left" VerticalAlignment="Center">
                            <Border.Style>
                                <Style TargetType="Border">
                                    <Setter Property="Background" Value="$($libraryTints[0])"/>
                                    <Style.Triggers>
                                        $libraryTintTriggers
                                        <DataTrigger Binding="{Binding HasIcon}" Value="True"><Setter Property="Background" Value="{DynamicResource SurfaceBg}"/></DataTrigger>
                                    </Style.Triggers>
                                </Style>
                            </Border.Style>
                            <Grid>
                                <TextBlock Text="{Binding Initial}" Foreground="White" FontSize="12" FontWeight="SemiBold" HorizontalAlignment="Center" VerticalAlignment="Center">
                                    <TextBlock.Style>
                                        <Style TargetType="TextBlock">
                                            <Style.Triggers>
                                                <DataTrigger Binding="{Binding HasIcon}" Value="True"><Setter Property="Visibility" Value="Collapsed"/></DataTrigger>
                                            </Style.Triggers>
                                        </Style>
                                    </TextBlock.Style>
                                </TextBlock>
                                <Image Width="18" Height="18" HorizontalAlignment="Center" VerticalAlignment="Center">
                                    <Image.Style>
                                        <Style TargetType="Image">
                                            <Style.Triggers>
                                                <DataTrigger Binding="{Binding HasIcon}" Value="True"><Setter Property="Source" Value="{Binding Icon}"/></DataTrigger>
                                            </Style.Triggers>
                                        </Style>
                                    </Image.Style>
                                </Image>
                            </Grid>
                        </Border>
                        <StackPanel Grid.Column="2" VerticalAlignment="Center" Margin="2,0,14,0">
                            <TextBlock Text="{Binding Name}" FontSize="12" FontWeight="SemiBold" Foreground="{DynamicResource PrimaryText}" TextTrimming="CharacterEllipsis"/>
                            <TextBlock Text="{Binding Description}" FontSize="11" Foreground="{DynamicResource SecondaryText}" TextTrimming="CharacterEllipsis" Margin="0,2,0,0"/>
                        </StackPanel>
                        <StackPanel Grid.Column="3" VerticalAlignment="Center" Margin="0,0,14,0">
                            <TextBlock Text="{Binding Publisher}" FontSize="11" Foreground="{DynamicResource PrimaryText}" TextTrimming="CharacterEllipsis"/>
                            <TextBlock Text="{Binding Id}" FontSize="10.5" Foreground="{DynamicResource SecondaryText}" TextTrimming="CharacterEllipsis" Margin="0,2,0,0"/>
                        </StackPanel>
                        <StackPanel Grid.Column="4" VerticalAlignment="Center">
                            <TextBlock Text="{Binding Category}" FontSize="11" Foreground="{DynamicResource SecondaryText}" TextTrimming="CharacterEllipsis"/>
                            <TextBlock Text="In the catalog" FontSize="10.5" Foreground="{DynamicResource AccentText}" Margin="0,2,0,0">
                                <TextBlock.Style>
                                    <Style TargetType="TextBlock">
                                        <Setter Property="Visibility" Value="Collapsed"/>
                                        <Style.Triggers>
                                            <DataTrigger Binding="{Binding Curated}" Value="True"><Setter Property="Visibility" Value="Visible"/></DataTrigger>
                                        </Style.Triggers>
                                    </Style>
                                </TextBlock.Style>
                            </TextBlock>
                        </StackPanel>
                    </Grid>
                </DataTemplate>
            </ListBox.ItemTemplate>
        </ListBox>
    </Border>
</Grid>
"@
    $libraryBody = [System.Windows.Markup.XamlReader]::Parse($libraryXaml)
    [System.Windows.Controls.Grid]::SetRow($libraryBody, 1)
    [void]$libraryPage.Root.Children.Add($libraryBody)
    & $RegisterPage "Library" $libraryPage
    $LibrarySearchBox = $libraryBody.FindName("LibrarySearchBox")
    $LibrarySearchHint = $libraryBody.FindName("LibrarySearchHint")
    $LibraryCategoryCombo = $libraryBody.FindName("LibraryCategoryCombo")
    $LibraryTickedOnly = $libraryBody.FindName("LibraryTickedOnly")
    $LibraryStatusText = $libraryBody.FindName("LibraryStatusText")
    $LibraryList = $libraryBody.FindName("LibraryList")
    $ui["LibraryList"] = $LibraryList
    $ui["LibraryState"] = "NotLoaded"

    $UpdateLibraryStatus = {
        $libraryTable = $ui["LibraryTable"]
        $libraryView = $ui["LibraryView"]
        if ($null -eq $libraryTable -or $null -eq $libraryView) { return }
        $libraryQuery = ([string]$LibrarySearchBox.Text).Trim()
        $libraryCategoryItem = $LibraryCategoryCombo.SelectedItem
        $libraryCategory = if ($null -ne $libraryCategoryItem) { [string]$libraryCategoryItem.Tag } else { "" }
        $tickedCount = @($libraryTable.Select("Selected = true")).Count
        $statusLine = if (-not $libraryQuery -and -not $libraryCategory -and $LibraryTickedOnly.IsChecked -ne $true) {
            $indexNote = if ($ui["LibraryIndexDate"]) { ", indexed $($ui["LibraryIndexDate"])" } else { "" }
            "$('{0:N0}' -f $libraryTable.Rows.Count) packages from the WinGet community source$indexNote."
        } elseif ($libraryView.Count -eq 0) {
            if ($libraryQuery) { "Nothing in the library matches '$libraryQuery'. Try fewer letters, or All categories." } else { "No package fits these filters." }
        } else {
            "$('{0:N0}' -f $libraryView.Count) of $('{0:N0}' -f $libraryTable.Rows.Count) packages match."
        }
        if ($tickedCount -eq 1) { $statusLine += " 1 is ticked." } elseif ($tickedCount -gt 1) { $statusLine += " $tickedCount are ticked." }
        $LibraryStatusText.Text = $statusLine
    }
    $ApplyLibraryFilter = {
        $ui["LibrarySearchTimer"].Stop()
        $libraryTable = $ui["LibraryTable"]
        if ($null -eq $libraryTable) { return }
        $libraryCategoryItem = $LibraryCategoryCombo.SelectedItem
        $libraryCategory = if ($null -ne $libraryCategoryItem) { [string]$libraryCategoryItem.Tag } else { "" }
        $libraryQueryView = Get-WingetterLibraryView -Query ([string]$LibrarySearchBox.Text) -Category $libraryCategory -SelectedOnly:($LibraryTickedOnly.IsChecked -eq $true)
        try {
            $libraryTable.Columns["Rank"].Expression = $libraryQueryView.Rank
            $libraryView = [System.Data.DataView]::new($libraryTable, $libraryQueryView.Filter, "Rank ASC, NameKey ASC", [System.Data.DataViewRowState]::CurrentRows)
        } catch {
            $LibraryStatusText.Text = "That search couldn't run: $($_.Exception.Message)"
            return
        }
        $previousLibraryView = $ui["LibraryView"]
        $ui["LibraryView"] = $libraryView
        $LibraryList.ItemsSource = $libraryView
        if ($null -ne $previousLibraryView) { $previousLibraryView.Dispose() }
        if ($LibraryList.Items.Count -gt 0) { $LibraryList.ScrollIntoView($LibraryList.Items[0]) }
        & $UpdateLibraryStatus
    }
    # Sets one library row's tick without echoing the change back.
    $SyncLibraryRow = {
        param([string]$PackageId, [bool]$IsTicked)
        $libraryTable = $ui["LibraryTable"]
        if ($null -eq $libraryTable) { return }
        $libraryRow = $libraryTable.Rows.Find($PackageId.ToLowerInvariant())
        if ($null -eq $libraryRow -or [bool]$libraryRow["Selected"] -eq $IsTicked) { return }
        $ui["LibrarySyncing"] = $true
        try { $libraryRow["Selected"] = $IsTicked } finally { $ui["LibrarySyncing"] = $false }
    }
    # Makes the library's ticks match the real selection: Explore, groups,
    # profiles, Clear selection and the selection panel all change it.
    $SyncLibraryTicks = {
        $libraryTable = $ui["LibraryTable"]
        if ($null -eq $libraryTable) { return }
        foreach ($tickedRow in @($libraryTable.Select("Selected = true"))) {
            $tickedCheckbox = $ui["AllCheckboxes"][[string]$tickedRow["Id"]]
            if ($null -eq $tickedCheckbox -or $tickedCheckbox.IsChecked -ne $true) { & $SyncLibraryRow ([string]$tickedRow["Id"]) $false }
        }
        foreach ($selectionCheckbox in @($ui["AllCheckboxes"].Values)) {
            if ($selectionCheckbox.IsChecked -eq $true) { & $SyncLibraryRow ([string]$selectionCheckbox.Tag.WingetId) $true }
        }
        & $UpdateLibraryStatus
    }
    $ui["SyncLibraryTicks"] = $SyncLibraryTicks
    # The off-screen checkbox that carries a ticked package from outside the
    # catalog through every selection path.
    $NewLibraryCheckbox = {
        param([System.Data.DataRow]$PackageRow)
        $libraryApp = @{
            Name       = [string]$PackageRow["Name"]
            WingetId   = [string]$PackageRow["Id"]
            Icon       = ""
            IconDomain = [string]$PackageRow["Domain"]
        }
        $libraryCheckbox = New-Object System.Windows.Controls.CheckBox
        $libraryCheckbox.Tag = $libraryApp
        $libraryCheckbox.Uid = "LibraryCheck"
        [System.Windows.Automation.AutomationProperties]::SetName($libraryCheckbox, "Select $($libraryApp.Name)")
        $libraryCheckbox.AddHandler([System.Windows.Controls.Primitives.ToggleButton]::CheckedEvent, $ui["LibraryCheckHandler"])
        $libraryCheckbox.AddHandler([System.Windows.Controls.Primitives.ToggleButton]::UncheckedEvent, $ui["LibraryCheckHandler"])
        $ui["AllCheckboxes"][$libraryApp.WingetId] = $libraryCheckbox
        $ui["LibraryCheckboxes"][$libraryApp.WingetId] = $libraryCheckbox
        return $libraryCheckbox
    }
    # A tick on a library row ticks the catalog app's own checkbox, or the
    # package's off-screen one.
    $ApplyLibraryTick = {
        param([System.Data.DataRow]$TickedRow)
        $isTicked = [bool]$TickedRow["Selected"]
        $tickCheckbox = $ui["AllCheckboxes"][[string]$TickedRow["Id"]]
        if ($null -eq $tickCheckbox) {
            if (-not $isTicked) { return }
            $tickCheckbox = & $NewLibraryCheckbox $TickedRow
        }
        if (($tickCheckbox.IsChecked -eq $true) -ne $isTicked) { $tickCheckbox.IsChecked = $isTicked }
        # The table finishes this change after the handler returns, so the
        # ticked count is read once it has.
        [void]$Window.Dispatcher.BeginInvoke($ui["LibraryStatusAction"], [System.Windows.Threading.DispatcherPriority]::Background)
    }
    $FinishLibraryLoad = {
        param([object]$LoadResult, [string]$LoadError = "")
        if ($null -eq $LoadResult -or $null -eq $LoadResult.Table) {
            $ui["LibraryState"] = "Failed"
            $failureNote = if ($LoadError) { " ($LoadError)" } else { "" }
            $LibraryStatusText.Text = "The WinGet library couldn't be loaded$failureNote. The catalog on Explore still works."
            return
        }
        $ui["LibraryTable"] = $LoadResult.Table
        $ui["LibraryIndexDate"] = [string]$LoadResult.IndexDate
        $ui["LibraryState"] = "Ready"
        $LoadResult.Table.add_ColumnChanged($ui["LibraryColumnHandler"])
        $ui["LibraryFilling"] = $true
        try {
            $LibraryCategoryCombo.Items.Clear()
            $allCategoriesItem = New-Object System.Windows.Controls.ComboBoxItem
            $allCategoriesItem.Content = "All categories ($('{0:N0}' -f $LoadResult.Table.Rows.Count))"
            $allCategoriesItem.Tag = ""
            [void]$LibraryCategoryCombo.Items.Add($allCategoriesItem)
            foreach ($libraryCategoryName in @($LoadResult.CategoryCounts.Keys | Sort-Object @{ Expression = { $_ -eq "Other" } }, @{ Expression = { $_ } })) {
                $libraryCategoryItem = New-Object System.Windows.Controls.ComboBoxItem
                $libraryCategoryItem.Content = "$libraryCategoryName ($('{0:N0}' -f [int]$LoadResult.CategoryCounts[$libraryCategoryName]))"
                $libraryCategoryItem.Tag = [string]$libraryCategoryName
                [void]$LibraryCategoryCombo.Items.Add($libraryCategoryItem)
            }
            $LibraryCategoryCombo.SelectedIndex = 0
        } finally {
            $ui["LibraryFilling"] = $false
        }
        & $SyncLibraryTicks
        & $ApplyLibraryFilter
    }
    # Hands the background load's table to the page, waiting for it first if
    # it's still running.
    $CompleteLibraryLoad = {
        $libraryLoad = $ui["LibraryLoad"]
        if ($null -eq $libraryLoad) { return }
        $ui["LibraryLoad"] = $null
        $ui["LibraryLoadTimer"].Stop()
        $loadResult = $null
        $loadError = ""
        try {
            $loadOutput = $libraryLoad.PS.EndInvoke($libraryLoad.Handle)
            if ($loadOutput.Count -gt 0) { $loadResult = $loadOutput[$loadOutput.Count - 1] }
            if ($null -eq $loadResult -and $libraryLoad.PS.Streams.Error.Count -gt 0) { $loadError = [string]$libraryLoad.PS.Streams.Error[0] }
        } catch {
            $loadError = $_.Exception.Message
        } finally {
            $libraryLoad.PS.Dispose()
            $libraryLoad.Runspace.Dispose()
        }
        & $FinishLibraryLoad $loadResult $loadError
    }
    $StartLibraryLoad = {
        if ([string]$ui["LibraryState"] -ne "NotLoaded") { return }
        $ui["LibraryState"] = "Loading"
        $LibraryStatusText.Text = "Loading the WinGet library..."
        $libraryText = ""
        try { $libraryText = Get-WingetterLibraryText } catch { $libraryText = "" }
        if ([string]::IsNullOrWhiteSpace($libraryText)) {
            & $FinishLibraryLoad $null "the library file is missing"
            return
        }
        $libraryRunspace = [runspacefactory]::CreateRunspace()
        $libraryRunspace.Open()
        $libraryPs = [PowerShell]::Create()
        $libraryPs.Runspace = $libraryRunspace
        $catalogIds = @{}
        foreach ($catalogCategory in $Script:SoftwareDatabase.Keys) {
            foreach ($catalogApp in $Script:SoftwareDatabase[$catalogCategory]) { $catalogIds[[string]$catalogApp.WingetId] = $true }
        }
        [void]$libraryPs.AddScript({
            param($functionText, $text, $icons, $curatedIds)
            Set-Item -Path "function:ConvertFrom-WingetterLibraryText" -Value ([scriptblock]::Create($functionText))
            ConvertFrom-WingetterLibraryText -Text $text -Icons $icons -CuratedIds $curatedIds
        })
        [void]$libraryPs.AddArgument(${function:ConvertFrom-WingetterLibraryText}.ToString())
        [void]$libraryPs.AddArgument($libraryText)
        [void]$libraryPs.AddArgument($ui["IconBitmaps"])
        [void]$libraryPs.AddArgument($catalogIds)
        $ui["LibraryLoad"] = @{ PS = $libraryPs; Runspace = $libraryRunspace; Handle = $libraryPs.BeginInvoke() }
        $ui["LibraryLoadTimer"].Start()
    }
    # Loads the library now if it isn't loaded yet. Returns whether it's ready.
    $EnsureLibraryLoaded = {
        & $StartLibraryLoad
        if ($null -ne $ui["LibraryLoad"]) { & $CompleteLibraryLoad }
        return ($null -ne $ui["LibraryTable"])
    }
    # Ticks a package outside the catalog by its ID, for imported groups and
    # profiles. Returns its checkbox, or $null when the library doesn't have it.
    $ui["AddLibraryPackage"] = {
        param([string]$PackageId)
        if ([string]::IsNullOrWhiteSpace($PackageId) -or -not (& $EnsureLibraryLoaded)) { return $null }
        $libraryRow = $ui["LibraryTable"].Rows.Find($PackageId.ToLowerInvariant())
        if ($null -eq $libraryRow) { return $null }
        $existingCheckbox = $ui["AllCheckboxes"][[string]$libraryRow["Id"]]
        if ($null -ne $existingCheckbox) { return $existingCheckbox }
        return (& $NewLibraryCheckbox $libraryRow)
    }

    $ui["LibraryStatusAction"] = [System.Action]({ & $UpdateLibraryStatus }.GetNewClosure())
    $ui["LibraryCheckHandler"] = [System.Windows.RoutedEventHandler]({
        $changedCheckbox = $args[0]
        & $SyncLibraryRow ([string]$changedCheckbox.Tag.WingetId) ($changedCheckbox.IsChecked -eq $true)
        & $UpdateSelectedCount
    }.GetNewClosure())
    $ui["LibraryColumnHandler"] = [System.Data.DataColumnChangeEventHandler]({
        $columnArgs = $args[1]
        if ([string]$columnArgs.Column.ColumnName -ne "Selected" -or [bool]$ui["LibrarySyncing"]) { return }
        & $ApplyLibraryTick $columnArgs.Row
    }.GetNewClosure())
    $libraryLoadTimer = New-Object System.Windows.Threading.DispatcherTimer
    $libraryLoadTimer.Interval = [TimeSpan]::FromMilliseconds(120)
    $ui["LibraryLoadTimer"] = $libraryLoadTimer
    $libraryLoadTimer.Add_Tick({
        $pendingLoad = $ui["LibraryLoad"]
        if ($null -eq $pendingLoad) { $ui["LibraryLoadTimer"].Stop(); return }
        if ($pendingLoad.Handle.IsCompleted) { & $CompleteLibraryLoad }
    }.GetNewClosure())
    # Typing waits for a short pause, like the Explore search; text set by code
    # filters right away.
    $librarySearchTimer = New-Object System.Windows.Threading.DispatcherTimer
    $librarySearchTimer.Interval = [TimeSpan]::FromMilliseconds(200)
    $ui["LibrarySearchTimer"] = $librarySearchTimer
    $librarySearchTimer.Add_Tick({ & $ApplyLibraryFilter }.GetNewClosure())
    $LibrarySearchBox.Add_TextChanged({
        $LibrarySearchHint.Visibility = if ([string]::IsNullOrEmpty($LibrarySearchBox.Text)) { [System.Windows.Visibility]::Visible } else { [System.Windows.Visibility]::Collapsed }
        if ($LibrarySearchBox.IsKeyboardFocused) {
            $ui["LibrarySearchTimer"].Stop()
            $ui["LibrarySearchTimer"].Start()
        } else {
            & $ApplyLibraryFilter
        }
    }.GetNewClosure())
    $LibraryCategoryCombo.Add_SelectionChanged({ if (-not [bool]$ui["LibraryFilling"]) { & $ApplyLibraryFilter } }.GetNewClosure())
    $LibraryTickedOnly.Add_Click({ & $ApplyLibraryFilter }.GetNewClosure())
    # Space or Enter ticks the row with keyboard focus; a click anywhere on a
    # row ticks it. The row's own checkbox handles clicks on itself.
    $LibraryList.Add_PreviewKeyDown({
        param($source, $keyArgs)
        [void]$source
        if ($keyArgs.Key -ne [System.Windows.Input.Key]::Space -and $keyArgs.Key -ne [System.Windows.Input.Key]::Enter) { return }
        $focusedRow = [System.Windows.Input.Keyboard]::FocusedElement
        if ($focusedRow -is [System.Windows.Controls.ListBoxItem] -and $focusedRow.DataContext -is [System.Data.DataRowView]) {
            $focusedRow.DataContext.Row["Selected"] = -not [bool]$focusedRow.DataContext.Row["Selected"]
            $keyArgs.Handled = $true
        }
    }.GetNewClosure())
    $LibraryList.Add_MouseLeftButtonUp({
        param($source, $mouseArgs)
        [void]$source
        $hitElement = $mouseArgs.OriginalSource -as [System.Windows.DependencyObject]
        while ($null -ne $hitElement -and $hitElement -isnot [System.Windows.Controls.ListBoxItem]) {
            if ($hitElement -is [System.Windows.Controls.Primitives.ButtonBase] -or $hitElement -is [System.Windows.Controls.Primitives.ScrollBar]) { return }
            $hitElement = if ($hitElement -is [System.Windows.Media.Visual]) { [System.Windows.Media.VisualTreeHelper]::GetParent($hitElement) } else { [System.Windows.LogicalTreeHelper]::GetParent($hitElement) }
        }
        if ($null -ne $hitElement -and $hitElement.DataContext -is [System.Data.DataRowView]) {
            $hitElement.DataContext.Row["Selected"] = -not [bool]$hitElement.DataContext.Row["Selected"]
        }
    }.GetNewClosure())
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
            [void]$profileRows.Add(@($groupName, "Starter group", "$(@($ui["BuiltInGroups"][$groupName]).Count) apps"))
        }
        $savedGroups = $null
        try { $savedGroups = Get-SavedGroups } catch { $savedGroups = $null }
        $savedCount = 0
        if ($savedGroups) {
            foreach ($property in @($savedGroups.PSObject.Properties)) {
                $savedCount++
                $savedEntries = @()
                try { $savedEntries = @(Get-WingetterGroupRecordPackageIds -GroupRecord $property.Value) } catch {}
                [void]$profileRows.Add(@([string]$property.Name, "Saved on this PC", "$($savedEntries.Count) apps"))
            }
        }
        $profilesTableHost = $ui["PageControls"]["ProfilesTableHost"]
        $profilesTableHost.Children.Clear()
        [void]$profilesTableHost.Children.Add((& $NewPageTable @("Profile", "Type", "Apps") $profileRows.ToArray() "No profiles yet. Tick some apps on Explore and choose Save group."))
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
            @($name, [string]$record.InstalledVersion, [string]$record.AvailableVersion, [string]$record.Source)
        }
        $scanStateText = [string]$ui["InstalledScanState"]
        $installedEmptyText = switch ($scanStateText) {
            "Running" { "Looking for installed catalog apps. This list fills in when the scan finishes."; break }
            "Failed" { "The installed-app scan didn't finish. Run health checks on the Diagnostics page to see why."; break }
            default { "No catalog apps were found on this PC." }
        }
        $updatesEmptyText = if ($installedRecords.Count -eq 0) { $installedEmptyText } else { "Every catalog app on this PC is up to date." }
        $ui["PageControls"]["InstalledTableHost"].Children.Clear()
        [void]$ui["PageControls"]["InstalledTableHost"].Children.Add((& $NewPageTable @("Name", "Package ID", "Installed", "Source", "Status") $installedRows $installedEmptyText))
        $ui["PageControls"]["UpdatesTableHost"].Children.Clear()
        [void]$ui["PageControls"]["UpdatesTableHost"].Children.Add((& $NewPageTable @("Name", "Installed", "Available", "Source") $updateRows $updatesEmptyText))
        $ui["PageControls"]["InstalledTotalValue"].Text = "$($installedRecords.Count)"
        $ui["PageControls"]["InstalledUpdatesValue"].Text = "$($updateRecords.Count)"
        $ui["PageControls"]["InstalledSourcesValue"].Text = "$($sourceNames.Count)"
        $ui["PageControls"]["InstalledSelectedValue"].Text = "$($SelectedCount.Text)"
        $ui["PageControls"]["UpdatesAvailableValue"].Text = "$($updateRecords.Count)"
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
        [void]$ui["PageControls"]["PolicySourceTableHost"].Children.Add((& $NewPageTable @("Source", "Type", "Trust", "State") $policyRows "No sources are listed in the policy yet. Choose Edit sources to add one."))
        $ui["PageControls"]["PolicyTrustedValue"].Text = "$($sourceDefinitions.Count)"
        $ui["PageControls"]["PolicyPrivateValue"].Text = "$privateCount"
        $ui["PageControls"]["PolicyEnforcedValue"].Text = if ([bool]$ui["SourcePolicy"].CorporateMode) { "On" } else { "Off" }
        try {
            $updatePolicy = Get-WingetterUpdatePolicy
            $ui["PageControls"]["PolicySummaryText"].Text = "Enforcement: $($ui["PageControls"]["PolicyEnforcedValue"].Text)`nMax deferrals: $($updatePolicy.MaxDeferrals)`nMaintenance windows: $(@($updatePolicy.MaintenanceWindows).Count)"
        } catch {
            $ui["PageControls"]["PolicySummaryText"].Text = "The update policy file couldn't be read: $($_.Exception.Message)"
        }

        # Diagnostics activity
        $ui["PageControls"]["DiagnosticsActivityHost"].Children.Clear()
        $activityRows = @()
        if ($ui["LastRunReport"]) {
            $activityRows += @(@("Last package run", "Finished", [string]$ui["LastRunReport"].Path))
        } else {
            $activityRows += @(@("Package runs", "None yet", "Your next run's results show up here"))
        }
        $scanState = switch ($scanStateText) { "Running" { "Running"; break } "Failed" { "Failed"; break } default { "Done" } }
        $activityRows += @(@("Installed-app scan", $scanState, "$($installedRecords.Count) catalog apps found"))
        [void]$ui["PageControls"]["DiagnosticsActivityHost"].Children.Add((& $NewPageTable @("Activity", "State", "Detail") $activityRows))
        try {
            $systemDrive = [System.IO.DriveInfo]::new([string]$env:SystemDrive)
            $freeGb = [math]::Floor($systemDrive.AvailableFreeSpace / 1GB)
            $ui["PageControls"]["DiagnosticsDiskValue"].Text = "$freeGb GB"
            $ui["PageControls"]["DiagnosticsDiskCaption"].Text = if ($freeGb -lt 10) { "Low on $($env:SystemDrive). Large installers may fail." } else { "Free on $($env:SystemDrive)" }
        } catch {
            $ui["PageControls"]["DiagnosticsDiskValue"].Text = "Unknown"
            $ui["PageControls"]["DiagnosticsDiskCaption"].Text = "Couldn't read $($env:SystemDrive): $($_.Exception.Message)"
        }
        $currentPrincipal = [System.Security.Principal.WindowsPrincipal]::new([System.Security.Principal.WindowsIdentity]::GetCurrent())
        if ($currentPrincipal.IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)) {
            $ui["PageControls"]["DiagnosticsPermissionValue"].Text = "Administrator"
            $ui["PageControls"]["DiagnosticsPermissionCaption"].Text = "Running elevated"
        } else {
            $ui["PageControls"]["DiagnosticsPermissionValue"].Text = "Standard"
            $ui["PageControls"]["DiagnosticsPermissionCaption"].Text = "Machine-wide installers ask for approval"
        }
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
            & $UpdateNavState
            return
        }
        $UtilityPageContent.Children.Clear()
        [void]$UtilityPageContent.Children.Add($ui["PageViews"][$Name])
        $UtilityPageHost.Visibility = [System.Windows.Visibility]::Visible
        if (-not $SmokeTest -and [System.Windows.SystemParameters]::ClientAreaAnimation) {
            $pageFade = [System.Windows.Media.Animation.DoubleAnimation]::new(0.0, 1.0, [System.Windows.Duration]::new([TimeSpan]::FromMilliseconds(160)))
            $pageFade.EasingFunction = [System.Windows.Media.Animation.CubicEase]@{ EasingMode = [System.Windows.Media.Animation.EasingMode]::EaseOut }
            $UtilityPageContent.BeginAnimation([System.Windows.UIElement]::OpacityProperty, $pageFade)
        }
        $ui["ActivePage"] = $Name
        $page = $ui["PageControls"][$Name]
        $ui["PageControls"]["QueueCount"] = $page.QueueCount
        $ui["PageControls"]["QueueRunBtn"] = $page.QueueRunBtn
        & $RefreshWorkspacePages
        & $UpdateNavState
        & $UpdateSelectedCount
        if ($Name -eq "Library") { & $StartLibraryLoad }
    }
    $NavExploreBtn.Tag = "Explore"
    $NavLibraryBtn.Tag = "Library"
    $NavInstalledBtn.Tag = "Installed"
    $NavUpdatesBtn.Tag = "Updates"
    $NavProfilesBtn.Tag = "Profiles"
    $NavPolicyBtn.Tag = "Policy"
    $NavDiagnosticsBtn.Tag = "Diagnostics"
    $NavSettingsBtn.Tag = "Settings"
    $NavAboutBtn.Tag = "About"
    foreach ($navEntry in @(
        @{ Button = $NavExploreBtn; Page = "Explore" },
        @{ Button = $NavLibraryBtn; Page = "Library" },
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
    # "Search all of WinGet" on an empty Explore search carries the search over.
    $EmptyStateLibraryBtn.Add_Click({
        $carriedQuery = ([string]$SearchBox.Text).Trim()
        & $ShowWorkspacePage "Library"
        $LibrarySearchBox.Text = $carriedQuery
        [void]$LibrarySearchBox.Focus()
        $LibrarySearchBox.CaretIndex = $LibrarySearchBox.Text.Length
    }.GetNewClosure())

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
        $updatesStatus = $ui["PageControls"]["UpdatesStatusText"]
        $pendingUpdates = @($ui["InstalledIds"].Values | Where-Object { [bool]$_.IsUpdateAvailable }).Count
        if ($pendingUpdates -eq 0) {
            $updatesStatus.Text = if ($ui["InstalledIds"].Count -eq 0) { "There's nothing to review until the installed-app scan finds catalog apps." } else { "There are no updates to review right now." }
            $updatesStatus.Visibility = [System.Windows.Visibility]::Visible
            return
        }
        $updatesStatus.Visibility = [System.Windows.Visibility]::Collapsed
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
            & $RefreshWorkspacePages
            if ($readiness -and $readiness.Summary) { $ui["PageControls"]["DiagnosticsWinGetValue"].Text = [string]$readiness.Summary }
            $ui["PageControls"]["DiagnosticsStatusText"].Text = "Checked again at $((Get-Date).ToString('h:mm tt'))."
        } catch {
            $ui["PageControls"]["DiagnosticsStatusText"].Text = "The health checks couldn't finish: $($_.Exception.Message)"
        }
    }.GetNewClosure())
    $settingsThemeBtn.Add_Click({ & $InvokeWorkspaceButton $ModeBtn }.GetNewClosure())
    $settingsMatchThemeCheck.Add_Click({
        $matchOn = [bool]$settingsMatchThemeCheck.IsChecked
        $windowsTheme = if ($matchOn) { Get-WingetterWindowsAppTheme } else { $null }
        if ($windowsTheme -and (($windowsTheme -eq "Dark") -ne [bool]$ui["IsDark"])) {
            $ui["IsDark"] = ($windowsTheme -eq "Dark")
            & $ApplyTheme
            & $UpdateSelectedCount
        }
        $themeWord = if ($ui["IsDark"]) { "dark" } else { "light" }
        try {
            $ui["Settings"] = Set-WingetterAppearance -MatchWindowsTheme $matchOn -Theme $themeWord
        } catch {
            $settingsStatusText.Text = "Could not save the theme setting: $($_.Exception.Message)"
            return
        }
        $settingsStatusText.Text = if (-not $matchOn) {
            "Wingetter keeps the $themeWord theme from now on."
        } elseif ($windowsTheme) {
            "Following the Windows app theme, which is $themeWord right now."
        } else {
            "Windows didn't report an app theme, so the $themeWord theme stays until it does."
        }
    }.GetNewClosure())
    $settingsTextSizeCheck.Add_Click({
        try {
            $ui["Settings"] = Set-WingetterAppearance -FollowWindowsTextSize ([bool]$settingsTextSizeCheck.IsChecked)
        } catch {
            $settingsStatusText.Text = "Could not save the text size setting: $($_.Exception.Message)"
            return
        }
        & $ApplyTextScale
        $settingsStatusText.Text = if ([double]$ui["TextScale"] -gt 1) {
            "The window is scaled to {0:P0} to follow the Windows text size." -f [double]$ui["TextScale"]
        } elseif ([bool]$settingsTextSizeCheck.IsChecked) {
            "Following the Windows text size, which is at 100% or doesn't leave room to grow on this screen."
        } else {
            "The window stays at its normal size."
        }
    }.GetNewClosure())
    $diagnosticsLogsBtn.Add_Click({
        try {
            $logsPath = Join-Path (Get-WingetterAppDataPath) "logs"
            if (!(Test-Path -LiteralPath $logsPath)) { New-Item -ItemType Directory -Path $logsPath -Force | Out-Null }
            Start-Process -FilePath "explorer.exe" -ArgumentList "`"$logsPath`""
            $ui["PageControls"]["DiagnosticsStatusText"].Text = "Opened $logsPath"
        } catch {
            $ui["PageControls"]["DiagnosticsStatusText"].Text = "Couldn't open the logs folder: $($_.Exception.Message)"
        }
    }.GetNewClosure())
    $diagnosticsSourceReportBtn.Add_Click({ & $InvokeWorkspaceButton $ExportSourcesBtn }.GetNewClosure())
    $diagnosticsSettingsFolderBtn.Add_Click({
        try {
            $settingsFolder = Get-WingetterAppDataPath
            Start-Process -FilePath "explorer.exe" -ArgumentList "`"$settingsFolder`""
            $ui["PageControls"]["DiagnosticsStatusText"].Text = "Opened $settingsFolder"
        } catch {
            $ui["PageControls"]["DiagnosticsStatusText"].Text = "Couldn't open the settings folder: $($_.Exception.Message)"
        }
    }.GetNewClosure())
    $settingsIconCheck.Add_Click({ $DownloadIconsCheck.IsChecked = $settingsIconCheck.IsChecked; & $InvokeWorkspaceButton $DownloadIconsCheck }.GetNewClosure())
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
    foreach ($pageName in @("Library", "Profiles", "Installed", "Updates", "Policy", "Diagnostics", "Settings", "About")) {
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
            $ProgressText.Text = if ([string]$ui["InstalledScanState"] -eq "Running") {
                "Still looking for installed catalog apps. Try again when the scan finishes."
            } else {
                "No installed catalog apps were found, so there's nothing to update yet."
            }
            return
        }
        & $EnterUpdateView
    }.GetNewClosure())

    & $ApplyTheme
    & $ApplyTextScale
    & $UpdateSelectedCount
    & $UpdateCardLayout
    & $ApplyFilter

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

        # Icons come from the bundled pack, and with the default settings no
        # row is queued for a download from Google.
        if ($ui["IconPack"].Count -lt 400 -or $ui["IconBitmaps"].Count -lt 400) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "The icon pack gave $($ui["IconPack"].Count) icons and the rows used $($ui["IconBitmaps"].Count); expected 400 or more of each."
        }
        if ([bool]$DownloadIconsCheck.IsChecked -or $ui["IconQueue"].Count -ne 0) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "With default settings no icon should be fetched, but $($ui["IconQueue"].Count) rows were queued for download."
        }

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

        # The same workspace pages in the light theme.
        foreach ($pageCapture in @(
            @{ Button = $NavInstalledBtn; Name = "21-light-installed-page.png" },
            @{ Button = $NavUpdatesBtn; Name = "22-light-updates-page.png" },
            @{ Button = $NavProfilesBtn; Name = "23-light-profiles-page.png" },
            @{ Button = $NavPolicyBtn; Name = "24-light-policy-page.png" },
            @{ Button = $NavDiagnosticsBtn; Name = "25-light-diagnostics-page.png" },
            @{ Button = $NavSettingsBtn; Name = "26-light-settings-page.png" },
            @{ Button = $NavAboutBtn; Name = "27-light-about-page.png" }
        )) {
            Invoke-WingetterUiSmokeButtonClick -Ui $ui -Button $pageCapture.Button
            [void]$Window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
            $Window.UpdateLayout()
            Save-WingetterUiSmokeScreenshot -Ui $ui -Window $Window -Name $pageCapture.Name -Element $Window
        }
        Invoke-WingetterUiSmokeButtonClick -Ui $ui -Button $NavExploreBtn
        [void]$Window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
        $Window.UpdateLayout()

        # The header's theme pick is saved for the next launch.
        if ((Get-WingetterSettings).Theme -ne "Light") {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Switching to the light theme was not saved to settings."
        }

        # A Windows contrast theme: surfaces take the system window color and
        # the primary button's text the highlight text color.
        $ui["Themes"] = Update-WingetterThemeSet -HighContrast $true
        $ui["HighContrast"] = $true
        & $ApplyTheme
        & $UpdateSelectedCount
        $Window.UpdateLayout()
        $contrastWindowColor = [System.Windows.SystemColors]::WindowColor
        if ($Window.Background.Color -ne $contrastWindowColor -or $ui["ToolbarBorder"].Background.Color -ne $contrastWindowColor) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "The contrast theme left the window or toolbar off the system window color."
        }
        if ($Window.Resources["OnAccentText"].Color -ne [System.Windows.SystemColors]::HighlightTextColor) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "The contrast theme left the primary button text off the system highlight text color."
        }
        Save-WingetterUiSmokeScreenshot -Ui $ui -Window $Window -Name "28-contrast-main.png" -Element $Window
        # Dialog recoloring, on a tree shaped like a dialog with its primary button.
        $contrastProbe = [System.Windows.Controls.StackPanel]::new()
        $contrastProbe.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#080b14")
        $contrastProbeButton = [System.Windows.Controls.Border]::new()
        $contrastProbeButton.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString("#3f57c5")
        $contrastProbeText = [System.Windows.Controls.TextBlock]::new()
        $contrastProbeText.Foreground = [System.Windows.Media.Brushes]::White
        $contrastProbeButton.Child = $contrastProbeText
        [void]$contrastProbe.Children.Add($contrastProbeButton)
        Set-WingetterHighContrastColors -Root $contrastProbe
        if ($contrastProbe.Background.Color -ne $contrastWindowColor -or $contrastProbeButton.Background.Color -ne [System.Windows.SystemColors]::HighlightColor -or $contrastProbeText.Foreground.Color -ne [System.Windows.SystemColors]::HighlightTextColor) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Dialog recoloring for contrast themes missed the panel, the accent button or its text."
        }
        $ui["HighContrast"] = [bool][System.Windows.SystemParameters]::HighContrast
        $ui["Themes"] = Update-WingetterThemeSet -HighContrast $ui["HighContrast"]
        & $ApplyTheme
        & $UpdateSelectedCount

        # Windows text size at 125%: the window scales by that much, or by as
        # much as its 1080 x 720 minimum still fits the work area.
        $ui["TextScaleOverride"] = 1.25
        & $ApplyTextScale
        $Window.UpdateLayout()
        $workArea = [System.Windows.SystemParameters]::WorkArea
        $expectedScale = [math]::Round([math]::Max(1.0, [math]::Min(1.25, [math]::Min($workArea.Width / 1080, $workArea.Height / 720))), 2)
        $shownScale = if ($Window.Content.LayoutTransform -is [System.Windows.Media.ScaleTransform]) { $Window.Content.LayoutTransform.ScaleX } else { 1.0 }
        if ([math]::Abs($shownScale - $expectedScale) -gt 0.001 -or [math]::Abs($Window.MinWidth - (1080 * $expectedScale)) -gt 0.5) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Text size 125% scaled the window to $shownScale with a minimum width of $($Window.MinWidth); expected $expectedScale."
        }
        Save-WingetterUiSmokeScreenshot -Ui $ui -Window $Window -Name "29-text-size.png" -Element $Window
        $ui["TextScaleOverride"] = $null
        & $ApplyTextScale
        $Window.UpdateLayout()

        # Keyboard walk with Tab from the first stop: every stop needs a name a
        # screen reader can read and a focus ring. WPF draws the ring only
        # after real keyboard input, so its internal always-show switch stands
        # in for that while the walk runs.
        $navType = [System.Windows.Input.KeyboardNavigation]
        $navFlags = [System.Reflection.BindingFlags]'NonPublic,Static,Instance'
        $alwaysShowFocus = $navType.GetProperty("AlwaysShowFocusVisual", $navFlags)
        $navCurrent = $navType.GetProperty("Current", $navFlags).GetValue($null)
        $showFocusVisual = $navType.GetMethods($navFlags) | Where-Object { $_.Name -eq "ShowFocusVisual" -and $_.GetParameters().Count -eq 0 } | Select-Object -First 1
        $alwaysShowFocus.SetValue($null, $true)
        try {
            [void]$Window.MoveFocus([System.Windows.Input.TraversalRequest]::new([System.Windows.Input.FocusNavigationDirection]::First))
            $visitedStops = [System.Collections.Generic.HashSet[object]]::new()
            $unnamedStops = [System.Collections.Generic.List[string]]::new()
            $ringlessStops = [System.Collections.Generic.List[string]]::new()
            for ($tabStep = 0; $tabStep -lt 200; $tabStep++) {
                $focusedStop = [System.Windows.Input.Keyboard]::FocusedElement
                if ($null -eq $focusedStop -or -not $visitedStops.Add($focusedStop)) { break }
                [void]$showFocusVisual.Invoke($navCurrent, @())
                $Window.UpdateLayout()
                $stopText = if ($focusedStop -is [System.Windows.Controls.ContentControl] -and $focusedStop.Content -is [string]) { $focusedStop.Content } elseif ($focusedStop -is [System.Windows.FrameworkElement]) { $focusedStop.Name } else { "" }
                if ([string]::IsNullOrWhiteSpace($stopText) -and $focusedStop -is [System.Windows.Media.Visual]) {
                    # Name an unnamed stop in the failure by the first text inside it.
                    $textSearch = [System.Collections.Generic.Queue[object]]::new()
                    $textSearch.Enqueue($focusedStop)
                    while ($textSearch.Count -gt 0 -and [string]::IsNullOrWhiteSpace($stopText)) {
                        $textNode = $textSearch.Dequeue()
                        if ($textNode -is [System.Windows.Controls.TextBlock] -and -not [string]::IsNullOrWhiteSpace($textNode.Text)) { $stopText = "text: $($textNode.Text)"; break }
                        for ($textChild = 0; $textChild -lt [System.Windows.Media.VisualTreeHelper]::GetChildrenCount($textNode); $textChild++) {
                            $textSearch.Enqueue([System.Windows.Media.VisualTreeHelper]::GetChild($textNode, $textChild))
                        }
                    }
                }
                $stopLabel = "$($focusedStop.GetType().Name) '$stopText'"
                # A Hyperlink is a content element: it gets its own kind of peer
                # and draws its focus state itself.
                $stopPeer = if ($focusedStop -is [System.Windows.UIElement]) {
                    [System.Windows.Automation.Peers.UIElementAutomationPeer]::CreatePeerForElement($focusedStop)
                } elseif ($focusedStop -is [System.Windows.ContentElement]) {
                    [System.Windows.Automation.Peers.ContentElementAutomationPeer]::CreatePeerForElement($focusedStop)
                } else {
                    $null
                }
                if ($null -eq $stopPeer -or [string]::IsNullOrWhiteSpace($stopPeer.GetName())) { $unnamedStops.Add($stopLabel) }
                if ($focusedStop -is [System.Windows.UIElement] -and $focusedStop -isnot [System.Windows.Controls.TextBox]) {
                    $stopLayer = [System.Windows.Documents.AdornerLayer]::GetAdornerLayer($focusedStop)
                    # Count inside the branch: an if expression unrolls a one-item array.
                    $stopRingCount = if ($stopLayer) { @($stopLayer.GetAdorners($focusedStop) | Where-Object { $_ }).Count } else { 0 }
                    if ($stopRingCount -eq 0) { $ringlessStops.Add($stopLabel) }
                }
                if ($focusedStop -eq $SelectAllBtn) { Save-WingetterUiSmokeScreenshot -Ui $ui -Window $Window -Name "30-focus-ring.png" -Element $Window }
                [void]$focusedStop.MoveFocus([System.Windows.Input.TraversalRequest]::new([System.Windows.Input.FocusNavigationDirection]::Next))
            }
            $ui["SmokeTabStops"] = $visitedStops.Count
            if ($visitedStops.Count -lt 20) {
                Add-WingetterUiSmokeFailure -Ui $ui -Message "The Tab walk stopped after $($visitedStops.Count) stops."
            }
            if (-not $visitedStops.Contains($SelectAllBtn)) {
                Add-WingetterUiSmokeFailure -Ui $ui -Message "The Tab walk never reached Select visible."
            }
            if ($unnamedStops.Count -gt 0) {
                Add-WingetterUiSmokeFailure -Ui $ui -Message "Tab stops with no screen reader name: $(($unnamedStops | Select-Object -First 10) -join '; ')"
            }
            if ($ringlessStops.Count -gt 0) {
                Add-WingetterUiSmokeFailure -Ui $ui -Message "Tab stops with no focus ring: $(($ringlessStops | Select-Object -First 10) -join '; ')"
            }
            # A screen reader invokes a category row through its automation peer.
            $firstCategoryRow = $ui["Elements"]["SidebarRows"][0]
            $categoryRowPeer = [System.Windows.Automation.Peers.UIElementAutomationPeer]::CreatePeerForElement($firstCategoryRow)
            $categoryRowInvoke = if ($categoryRowPeer) { $categoryRowPeer.GetPattern([System.Windows.Automation.Peers.PatternInterface]::Invoke) } else { $null }
            if ($null -eq $categoryRowInvoke) {
                Add-WingetterUiSmokeFailure -Ui $ui -Message "The first category row offers screen readers no way to invoke it."
            } else {
                $categoryRowInvoke.Invoke()
                [void]$Window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
                if ($ui["ActiveSidebarRow"] -ne $firstCategoryRow) {
                    Add-WingetterUiSmokeFailure -Ui $ui -Message "Invoking the first category row didn't make it the active category."
                }
            }
        } finally {
            $alwaysShowFocus.SetValue($null, $false)
            [System.Windows.Input.FocusManager]::SetFocusedElement($Window, $null)
            [System.Windows.Input.Keyboard]::ClearFocus()
        }

        $SearchBox.Text = "__wingetter_no_smoke_match__"
        [void]$Window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
        $Window.UpdateLayout()
        if ($EmptyStateBorder.Visibility -ne [System.Windows.Visibility]::Visible) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Search did not reveal the empty state."
        }
        Test-WingetterUiSmokeBounds -Ui $ui -Window $Window -Name "EmptyStateBorder" -Element $EmptyStateBorder
        Save-WingetterUiSmokeScreenshot -Ui $ui -Window $Window -Name "03-empty-state.png" -Element $Window

        # The Library: an empty catalog search offers it and carries the search
        # over, a package outside the catalog can be found and ticked, and the
        # tick reaches the shared selection.
        if ($EmptyStateLibraryBtn.Visibility -ne [System.Windows.Visibility]::Visible) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "An empty catalog search didn't offer to search the Library."
        }
        Invoke-WingetterUiSmokeButtonClick -Ui $ui -Button $EmptyStateLibraryBtn
        if ([string]$ui["ActivePage"] -ne "Library" -or [string]$LibrarySearchBox.Text -ne ([string]$SearchBox.Text).Trim()) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Search all of WinGet didn't open the Library with the search carried over."
        }
        if (-not (& $EnsureLibraryLoaded)) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "The WinGet library didn't load: $($LibraryStatusText.Text)"
        } else {
            if ($ui["LibraryTable"].Rows.Count -lt 15000) {
                Add-WingetterUiSmokeFailure -Ui $ui -Message "The WinGet library has $($ui["LibraryTable"].Rows.Count) packages; expected 15,000 or more."
            }
            # The box has focus from the carry-over, so typing waits for the
            # debounce; run the pending filter now.
            $LibrarySearchBox.Text = "wget"
            & $ApplyLibraryFilter
            $smokeLibraryRow = $null
            for ($smokeRowIndex = 0; $smokeRowIndex -lt [math]::Min(10, $ui["LibraryView"].Count); $smokeRowIndex++) {
                if ([string]$ui["LibraryView"][$smokeRowIndex]["Id"] -eq "GNU.Wget2") { $smokeLibraryRow = $ui["LibraryView"][$smokeRowIndex].Row }
            }
            if ($ui["LibraryView"].Count -eq 0 -or [string]$ui["LibraryView"][0]["Id"] -ne "JernejSimoncic.Wget") {
                Add-WingetterUiSmokeFailure -Ui $ui -Message "A Library search for wget didn't put the catalog's Wget (JernejSimoncic.Wget) first."
            }
            if ($null -eq $smokeLibraryRow) {
                Add-WingetterUiSmokeFailure -Ui $ui -Message "A Library search for wget didn't list GNU.Wget2 near the top."
            } else {
                $smokeCountBefore = [int]$SelectedCount.Text
                $smokeLibraryRow["Selected"] = $true
                [void]$Window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
                $Window.UpdateLayout()
                if ([int]$SelectedCount.Text -ne $smokeCountBefore + 1 -or @(& $GetSelectedIds) -notcontains "GNU.Wget2") {
                    Add-WingetterUiSmokeFailure -Ui $ui -Message "Ticking GNU.Wget2 in the Library didn't add it to the selection."
                }
                # The screenshot: a search with catalog icons and letter tiles,
                # one more package outside the catalog ticked.
                $LibrarySearchBox.Text = "obs"
                & $ApplyLibraryFilter
                $smokeSecondRow = $null
                for ($smokeRowIndex = 0; $smokeRowIndex -lt [math]::Min(10, $ui["LibraryView"].Count); $smokeRowIndex++) {
                    if ($null -eq $smokeSecondRow -and -not [bool]$ui["LibraryView"][$smokeRowIndex]["Curated"]) { $smokeSecondRow = $ui["LibraryView"][$smokeRowIndex].Row }
                }
                if ($null -ne $smokeSecondRow) { $smokeSecondRow["Selected"] = $true }
                [void]$Window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
                $Window.UpdateLayout()
                Save-WingetterUiSmokeScreenshot -Ui $ui -Window $Window -Name "31-library.png" -Element $Window
                if ($null -ne $smokeSecondRow) { $smokeSecondRow["Selected"] = $false }
                $smokeLibraryRow["Selected"] = $false
                if ([int]$SelectedCount.Text -ne $smokeCountBefore) {
                    Add-WingetterUiSmokeFailure -Ui $ui -Message "Unticking the Library packages left them in the selection."
                }
            }
            $LibrarySearchBox.Text = ""
            # An imported list keeps a package that's only in the library.
            $smokeImported = & $ApplyPackageList @("GNU.Wget2", "VideoLAN.VLC")
            if ([int]$smokeImported -ne 2 -or @(& $GetSelectedIds) -notcontains "GNU.Wget2") {
                Add-WingetterUiSmokeFailure -Ui $ui -Message "Importing a list with GNU.Wget2 dropped the package that's only in the library."
            }
            $null = & $ApplyPackageList @()
        }
        Invoke-WingetterUiSmokeButtonClick -Ui $ui -Button $NavExploreBtn
        [void]$Window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
        $Window.UpdateLayout()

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
        $ui["SmokeSearchCpuTimings"] = New-Object System.Collections.Generic.List[long]
        $typedQuery = ""
        $ui["SearchRowsMoved"] = 0
        foreach ($typedChar in "microsoft".ToCharArray()) {
            $typedQuery += $typedChar
            $searchCpuBefore = Get-WingetterUiSmokeThreadCpuMs
            $searchClock.Restart()
            $SearchBox.Text = $typedQuery
            $Window.UpdateLayout()
            $searchClock.Stop()
            $searchCpuAfter = Get-WingetterUiSmokeThreadCpuMs
            $ui["SmokeSearchTimings"].Add($searchClock.ElapsedMilliseconds)
            $ui["SmokeSearchCpuTimings"].Add($(if ($searchCpuBefore -ge 0) { $searchCpuAfter - $searchCpuBefore } else { $searchClock.ElapsedMilliseconds }))
            $shownMatches = Test-WingetterUiSmokeSearchResults -Ui $ui -Query $typedQuery
            if ($typedQuery.Length -eq 1) {
                $ui["SmokeFirstKeyRowsMoved"] = "$([int]$ui["SearchRowsMoved"]) of $shownMatches shown rows"
            }
            $expectedCountText = if ($shownMatches -eq 1) { "1 match" } else { "$shownMatches matches" }
            if ($VisibleCountText.Text -ne $expectedCountText) {
                Add-WingetterUiSmokeFailure -Ui $ui -Message "Search '$typedQuery' reports '$($VisibleCountText.Text)' with $shownMatches rows on screen."
            }
        }
        if ($shownMatches -lt 1) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Search 'microsoft' matched nothing in the catalog."
        }
        $sortedSearchTimings = $ui["SmokeSearchCpuTimings"].ToArray()
        [Array]::Sort($sortedSearchTimings)
        $medianSearchMs = $sortedSearchTimings[[int][math]::Floor($sortedSearchTimings.Length / 2)]
        if ($medianSearchMs -gt 400) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Search takes $medianSearchMs ms of UI-thread CPU per keystroke (median of $($sortedSearchTimings.Length)); the budget is 400 ms."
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
        $selectCpuBefore = Get-WingetterUiSmokeThreadCpuMs
        $selectClock = [System.Diagnostics.Stopwatch]::StartNew()
        Invoke-WingetterUiSmokeButtonClick -Ui $ui -Button $SelectAllBtn
        $selectClock.Stop()
        $selectCpuAfter = Get-WingetterUiSmokeThreadCpuMs
        $ui["SmokeSelectAllMs"] = $selectClock.ElapsedMilliseconds
        $ui["SmokeSelectAllCpuMs"] = if ($selectCpuBefore -ge 0) { $selectCpuAfter - $selectCpuBefore } else { $selectClock.ElapsedMilliseconds }
        if ($SelectedCount.Text -ne [string]$ui["TotalApps"] -or -not $InstallBtn.IsEnabled) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Select Visible left the count at '$($SelectedCount.Text)' of $($ui["TotalApps"]) (install enabled: $($InstallBtn.IsEnabled))."
        }
        if ([long]$ui["SmokeSelectAllCpuMs"] -gt 500) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Select Visible used $($ui["SmokeSelectAllCpuMs"]) ms of UI-thread CPU for $($ui["TotalApps"]) rows; the budget is 500 ms."
        }
        Invoke-WingetterUiSmokeButtonClick -Ui $ui -Button $DeselectAllBtn
        if ($SelectedCount.Text -ne "0" -or $InstallBtn.IsEnabled) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "Clear Visible left the count at '$($SelectedCount.Text)' (install enabled: $($InstallBtn.IsEnabled))."
        }

        # Rows recount through the catalog panel's handler, and a bulk change
        # leaves that handler attached again when it ends.
        $firstAppsStack = $ui["CategoryAppsStacks"][0]
        $rowChecks = @(foreach ($rowBorder in $firstAppsStack.Children) {
            $rowCheck = $rowBorder.Child.Children[0]
            if ($rowBorder.IsVisible -and $rowCheck.IsEnabled) { $rowCheck }
        })
        if ($rowChecks.Count -lt 2) {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "The first category shows $($rowChecks.Count) enabled rows; the keyboard checks need two."
        } else {
            $rowChecks[0].IsChecked = $true
            $tickedRowBg = $rowChecks[0].Parent.Parent.Background
            if ($SelectedCount.Text -ne "1" -or -not [bool]$ui["RowCheckAttached"]) {
                Add-WingetterUiSmokeFailure -Ui $ui -Message "Ticking one row left the count at '$($SelectedCount.Text)' (panel handler attached: $($ui["RowCheckAttached"]))."
            }
            if ($null -eq $tickedRowBg -or $tickedRowBg.Color -ne $Window.Resources["AppRowSelectedBg"].Color) {
                Add-WingetterUiSmokeFailure -Ui $ui -Message "A ticked row didn't take the selected row color."
            }
            $rowChecks[0].IsChecked = $false
            if ($SelectedCount.Text -ne "0") {
                Add-WingetterUiSmokeFailure -Ui $ui -Message "Unticking the row left the count at '$($SelectedCount.Text)'."
            }

            # One Tab stop per category: the arrow keys move between its rows,
            # Tab leaves the card, and the row itself is no second stop.
            $predicted = $rowChecks[0].PredictFocus([System.Windows.Input.FocusNavigationDirection]::Down)
            if (-not [object]::ReferenceEquals($predicted, $rowChecks[1])) {
                Add-WingetterUiSmokeFailure -Ui $ui -Message "Down arrow from the first row doesn't move to the next row (it goes to '$predicted')."
            }
            if ($firstAppsStack.Children[0].Focusable) {
                Add-WingetterUiSmokeFailure -Ui $ui -Message "Catalog rows are a second Tab stop beside their checkbox."
            }
            [void]$rowChecks[1].Focus()
            if (-not $rowChecks[1].IsKeyboardFocused) {
                Add-WingetterUiSmokeFailure -Ui $ui -Message "A catalog row checkbox didn't take keyboard focus, so Tab couldn't be checked."
            } else {
                [void]$rowChecks[1].MoveFocus([System.Windows.Input.TraversalRequest]::new([System.Windows.Input.FocusNavigationDirection]::Next))
                $tabbedTo = [System.Windows.Input.Keyboard]::FocusedElement
                if ([object]::ReferenceEquals($tabbedTo, $rowChecks[1]) -or $rowChecks -contains $tabbedTo) {
                    Add-WingetterUiSmokeFailure -Ui $ui -Message "Tab from a catalog row stayed inside the category instead of moving on."
                }
            }
            [System.Windows.Input.FocusManager]::SetFocusedElement($Window, $null)
            [System.Windows.Input.Keyboard]::ClearFocus()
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
        & $EnterSelectionBatch
        try {
            foreach ($smokeCheckbox in @($ui["AllCheckboxes"].Values)) { $smokeCheckbox.IsChecked = $false }
        } finally {
            & $ExitSelectionBatch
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
        if ([string]$ui["SmokeUninstallTexts"] -notmatch 'Will uninstall' -or [string]$ui["SmokeUninstallTexts"] -notmatch 'Not installed') {
            Add-WingetterUiSmokeFailure -Ui $ui -Message "The uninstall plan should mark Chrome 'Will uninstall' and Brave 'Not installed'."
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
            FirstKeyRowsMoved = [string]$ui["SmokeFirstKeyRowsMoved"]
            SelectAllMs = [long]$ui["SmokeSelectAllMs"]
            SelectAllCpuMs = [long]$ui["SmokeSelectAllCpuMs"]
            SearchKeystrokeCpuMs = [long[]]$ui["SmokeSearchCpuTimings"].ToArray()
            TypedSearchMs = [long]$ui["SmokeTypedSearchMs"]
            RunOptionsAtStart = [string]$ui["SmokeRunOptionsAtStart"]
        }
    }
}
