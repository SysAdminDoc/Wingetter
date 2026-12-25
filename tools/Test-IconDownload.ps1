param(
    [string]$UiModulePath = (Join-Path $PSScriptRoot "..\src\Wingetter.Ui.ps1")
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$failures = New-Object System.Collections.Generic.List[string]

function Add-Failure {
    param([string]$Message)
    $script:failures.Add($Message)
}

function Assert-Refused {
    param([string]$Label, [scriptblock]$Action, [string]$ExpectedMessage)
    try {
        [void](& $Action)
        Add-Failure "$Label was not refused."
    } catch {
        if ($_.Exception.Message -notmatch $ExpectedMessage) {
            Add-Failure "$Label was refused for an unexpected reason: $($_.Exception.Message)"
        }
    }
}

Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase

# Load the icon download functions the way the startup icon loader does: by
# name, with nothing else from the UI module beside them.
$moduleText = [System.IO.File]::ReadAllText((Resolve-Path -LiteralPath $UiModulePath).Path)
$listMatch = [regex]::Match($moduleText, '\$Script:WingetterIconDownloadFunctions\s*=\s*@\((?<list>[^)]*)\)')
if (-not $listMatch.Success) {
    Write-Host "Could not find `$Script:WingetterIconDownloadFunctions in $UiModulePath." -ForegroundColor Red
    exit 1
}
$functionNames = @($listMatch.Groups["list"].Value -split ',' | ForEach-Object { $_.Trim().Trim('"') } | Where-Object { $_ })
$tokens = $null
$parseErrors = $null
$ast = [System.Management.Automation.Language.Parser]::ParseInput($moduleText, [ref]$tokens, [ref]$parseErrors)
foreach ($functionName in $functionNames) {
    $definition = $ast.Find({
        param($node)
        $node -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq $functionName
    }, $true)
    if ($null -eq $definition) {
        Write-Host "The UI module lists '$functionName' as an icon download function but does not define it." -ForegroundColor Red
        exit 1
    }
    . ([scriptblock]::Create($definition.Extent.Text))
}

$target = Join-Path ([System.IO.Path]::GetTempPath()) ("wingetter-icon-test-" + [System.Guid]::NewGuid().ToString("N") + ".png")
try {
    # None of these reach the network: the URL is refused before a request is made.
    Assert-Refused "A file:// icon URL" { Save-WingetterIconDownload -Url "file:///C:/Windows/win.ini" -Path $target } "HTTPS"
    Assert-Refused "An http:// icon URL" { Save-WingetterIconDownload -Url "http://www.google.com/s2/favicons?sz=32&domain=example.com" -Path $target } "HTTPS"
    Assert-Refused "An icon URL on a host that is not the favicon service" { Save-WingetterIconDownload -Url "https://example.com/favicon.ico" -Path $target } "not a favicon host"
    if (Test-Path -LiteralPath $target) { Add-Failure "A refused icon URL still wrote a file." }

    $oversized = New-Object byte[] 300000
    Assert-Refused "An oversized icon without a length header" { Read-WingetterIconBytes -Stream (New-Object System.IO.MemoryStream (, $oversized)) } "larger than"
    Assert-Refused "An icon whose length header is over the cap" { Read-WingetterIconBytes -Stream ([System.IO.Stream]::Null) -ContentLength 300000 } "larger than"

    $notAnImage = [System.Text.Encoding]::UTF8.GetBytes("<html><body>Sign in to continue</body></html>")
    Assert-Refused "A response that is not an image" { Read-WingetterIconBytes -Stream (New-Object System.IO.MemoryStream (, $notAnImage)) } "not an image"

    $pixels = New-Object byte[] 16
    $bitmap = [System.Windows.Media.Imaging.BitmapSource]::Create(2, 2, 96, 96, [System.Windows.Media.PixelFormats]::Bgra32, $null, $pixels, 8)
    $encoder = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
    $encoder.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
    $pngStream = New-Object System.IO.MemoryStream
    $encoder.Save($pngStream)
    $png = $pngStream.ToArray()
    $pngStream.Dispose()
    try {
        $accepted = Read-WingetterIconBytes -Stream (New-Object System.IO.MemoryStream (, $png))
        if ($accepted.Length -ne $png.Length) { Add-Failure "A valid PNG icon came back as $($accepted.Length) bytes, expected $($png.Length)." }
    } catch {
        Add-Failure "A valid PNG icon was refused: $($_.Exception.Message)"
    }
} finally {
    Remove-Item -LiteralPath $target -Force -ErrorAction SilentlyContinue
}

if ($failures.Count -gt 0) {
    Write-Host "Icon download validation failed:" -ForegroundColor Red
    foreach ($failure in $failures) { Write-Host " - $failure" -ForegroundColor Red }
    exit 1
}

Write-Host "Icon download validation passed."
