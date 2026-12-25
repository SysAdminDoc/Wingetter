# ============================================================================
# RUNTIME BOOTSTRAP
# ============================================================================

# Compares two release versions such as "v6.3.0" and "6.4.0". Returns "Newer"
# when the remote one is higher, "Older", "Same", or "Unknown" when either one
# can't be read as a version.
function Compare-WingetterReleaseVersion {
    param([string]$LocalVersion, [string]$RemoteVersion)

    $local = $null
    $remote = $null
    $localText = ([string]$LocalVersion).Trim().TrimStart("v", "V")
    $remoteText = ([string]$RemoteVersion).Trim().TrimStart("v", "V")
    if (![version]::TryParse($localText, [ref]$local) -or ![version]::TryParse($remoteText, [ref]$remote)) {
        return "Unknown"
    }
    if ($remote -gt $local) { return "Newer" }
    if ($remote -lt $local) { return "Older" }
    return "Same"
}

# What this copy of Wingetter is. The version always comes from the code. The
# bundle hash comes from release\manifest.json in a repo checkout, or from the
# running exe's file description, where tools\Build-WingetterExe.ps1 writes it.
# A downloaded Wingetter.exe has no manifest beside it, and a lone Wingetter.ps1
# has no bundle hash at all.
function Get-WingetterLocalBuildInfo {
    param(
        [string]$LocalManifestPath = "",
        [string]$ExeDescription = ""
    )

    $version = "v$Script:WingetterVersion"
    $bundleHash = ""
    $origin = "Code"
    $exePath = ""
    try {
        $manifestPath = $LocalManifestPath
        if ([string]::IsNullOrWhiteSpace($manifestPath)) {
            $root = Get-WingetterRootPath
            if ($root) { $manifestPath = Join-Path $root "release\manifest.json" }
        }
        if (![string]::IsNullOrWhiteSpace($manifestPath) -and (Test-Path -LiteralPath $manifestPath)) {
            $local = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
            # A manifest left over from another release says nothing about this code.
            if ((Compare-WingetterReleaseVersion -LocalVersion $version -RemoteVersion ([string]$local.version)) -eq "Same") {
                $bundleHash = [string]$local.build.bundle.sha256
                $origin = "Manifest"
                $exePath = Join-Path (Split-Path -Parent (Split-Path -Parent $manifestPath)) "Wingetter.exe"
            }
        }
    } catch {}

    if ($origin -eq "Code") {
        $hostPath = ""
        if (!$PSBoundParameters.ContainsKey("ExeDescription")) {
            try {
                $hostModule = [System.Diagnostics.Process]::GetCurrentProcess().MainModule
                $ExeDescription = [string]$hostModule.FileVersionInfo.FileDescription
                $hostPath = [string]$hostModule.FileName
            } catch {
                $ExeDescription = ""
            }
        }
        $hashMatch = [regex]::Match([string]$ExeDescription, 'Wingetter bundled launcher SHA256 (?<hash>[0-9A-Fa-f]{64})')
        if ($hashMatch.Success) {
            $bundleHash = $hashMatch.Groups["hash"].Value.ToUpperInvariant()
            $origin = "Exe"
            $exePath = $hostPath
        }
    }

    [PSCustomObject][ordered]@{
        Version    = $version
        BundleHash = $bundleHash
        Origin     = $origin
        ExePath    = $exePath
    }
}

function Get-WingetterSelfUpdateStatus {
    param(
        [string]$ManifestUrl = "https://raw.githubusercontent.com/SysAdminDoc/Wingetter/main/release/manifest.json",
        [int]$TimeoutSeconds = 10,
        [string]$LocalManifestPath = "",
        # Reads the published manifest from a file instead of the network.
        [string]$RemoteManifestPath = "",
        [object]$LocalBuildInfo = $null
    )

    if ($null -eq $LocalBuildInfo) { $LocalBuildInfo = Get-WingetterLocalBuildInfo -LocalManifestPath $LocalManifestPath }
    $localVersion = [string]$LocalBuildInfo.Version
    $localBundleHash = [string]$LocalBuildInfo.BundleHash

    $remoteVersion = ""
    $remoteBundleHash = ""
    $fetchError = ""
    try {
        $remoteJson = if (![string]::IsNullOrWhiteSpace($RemoteManifestPath)) {
            Get-Content -LiteralPath $RemoteManifestPath -Raw -ErrorAction Stop
        } else {
            (Invoke-WebRequest -Uri $ManifestUrl -UseBasicParsing -TimeoutSec $TimeoutSeconds -ErrorAction Stop).Content
        }
        $remote = $remoteJson | ConvertFrom-Json
        $remoteVersion = [string]$remote.version
        $remoteBundleHash = [string]$remote.build.bundle.sha256
    } catch {
        $fetchError = $_.Exception.Message
    }

    $status = "Unknown"
    if (![string]::IsNullOrWhiteSpace($fetchError)) {
        $status = "FetchFailed"
    } else {
        switch (Compare-WingetterReleaseVersion -LocalVersion $localVersion -RemoteVersion $remoteVersion) {
            "Newer" { $status = "UpdateAvailable" }
            "Older" { $status = "Ahead" }
            "Same" {
                # A script launch has no bundle hash, so only the version can be compared.
                $bothHashes = (![string]::IsNullOrWhiteSpace($localBundleHash) -and ![string]::IsNullOrWhiteSpace($remoteBundleHash))
                $status = if ($bothHashes -and $localBundleHash -ne $remoteBundleHash) { "HashMismatch" } else { "Current" }
            }
        }
    }

    $authenticode = [PSCustomObject]@{ Status = "Unknown"; Subject = ""; Thumbprint = "" }
    try {
        $exePath = [string]$LocalBuildInfo.ExePath
        if (![string]::IsNullOrWhiteSpace($exePath) -and (Test-Path -LiteralPath $exePath)) {
            $sig = Get-AuthenticodeSignature -FilePath $exePath -ErrorAction SilentlyContinue
            if ($sig) {
                $authenticode = [PSCustomObject]@{
                    Status     = [string]$sig.Status
                    Subject    = if ($sig.SignerCertificate) { [string]$sig.SignerCertificate.Subject } else { "" }
                    Thumbprint = if ($sig.SignerCertificate) { [string]$sig.SignerCertificate.Thumbprint } else { "" }
                }
            }
        }
    } catch {}

    [PSCustomObject][ordered]@{
        Schema            = "Wingetter.SelfUpdateStatus.v1"
        CheckedAtUtc      = (Get-Date).ToUniversalTime().ToString("o")
        Status            = $status
        LocalVersion      = $localVersion
        LocalOrigin       = [string]$LocalBuildInfo.Origin
        RemoteVersion     = $remoteVersion
        LocalBundleHash   = $localBundleHash
        RemoteBundleHash  = $remoteBundleHash
        FetchError        = $fetchError
        Authenticode      = $authenticode
        ManifestUrl       = $ManifestUrl
    }
}

# The line the window shows when a newer release is published. Every other
# state returns nothing, so a failed fetch never puts anything on screen.
function Get-WingetterUpdateNotice {
    param([object]$SelfUpdateStatus)

    if ($null -eq $SelfUpdateStatus -or [string]$SelfUpdateStatus.Status -ne "UpdateAvailable") { return $null }
    $version = ([string]$SelfUpdateStatus.RemoteVersion).Trim().TrimStart("v", "V")
    if ([string]::IsNullOrWhiteSpace($version)) { return $null }
    [PSCustomObject][ordered]@{
        Version = $version
        Text    = "Wingetter $version is available"
        Url     = "https://github.com/SysAdminDoc/Wingetter/releases/latest"
    }
}

# One line per check, in %APPDATA%\Wingetter\logs\self-update-check.log.
function Write-WingetterSelfUpdateLog {
    param(
        [object]$SelfUpdateStatus,
        [string]$Path = ""
    )

    try {
        if ([string]::IsNullOrWhiteSpace($Path)) {
            $logRoot = Join-Path (Get-WingetterAppDataPath) "logs"
            if (!(Test-Path -LiteralPath $logRoot)) { New-Item -ItemType Directory -Path $logRoot -Force | Out-Null }
            $Path = Join-Path $logRoot "self-update-check.log"
        }
        $entry = [ordered]@{
            TimestampUtc  = (Get-Date).ToUniversalTime().ToString("o")
            Status        = [string]$SelfUpdateStatus.Status
            LocalVersion  = [string]$SelfUpdateStatus.LocalVersion
            RemoteVersion = [string]$SelfUpdateStatus.RemoteVersion
            Error         = [string]$SelfUpdateStatus.FetchError
        }
        $entry | ConvertTo-Json -Compress | Add-Content -LiteralPath $Path -Encoding UTF8
    } catch {}
}

function Initialize-WingetterRuntime {
    if (-not ("Native.Win32" -as [type])) {
        $memberDefinition = @(
            '[DllImport("kernel32.dll")] public static extern IntPtr GetConsoleWindow();',
            '[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);'
        ) -join [Environment]::NewLine
        Add-Type -Name Win32 -Namespace Native -MemberDefinition $memberDefinition
    }
    try {
        $hwnd = [Native.Win32]::GetConsoleWindow()
        if ($hwnd -ne [IntPtr]::Zero) { [Native.Win32]::ShowWindow($hwnd, 0) | Out-Null }
    } catch {}

    Add-Type -AssemblyName PresentationFramework
    Add-Type -AssemblyName PresentationCore
    Add-Type -AssemblyName WindowsBase
    Add-Type -AssemblyName System.Windows.Forms
}

function Start-Wingetter {
    Initialize-WingetterRuntime

    $mutexName = "Local\Wingetter_SingleInstance_$([System.Environment]::UserName)"
    $createdNew = $false
    $mutex = $null
    try {
        $mutex = [System.Threading.Mutex]::new($true, $mutexName, [ref]$createdNew)
    } catch {
        $createdNew = $false
    }

    if (-not $createdNew) {
        try {
            $existingProcesses = @(Get-Process | Where-Object {
                $_.MainWindowTitle -like "Wingetter*"
            } | Select-Object -First 1)
            if ($existingProcesses.Count -gt 0) {
                $hwnd = $existingProcesses[0].MainWindowHandle
                if ($hwnd -ne [IntPtr]::Zero) {
                    if (-not ("Native.Win32Activate" -as [type])) {
                        Add-Type -Name Win32Activate -Namespace Native -MemberDefinition @(
                            '[DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);',
                            '[DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);',
                            '[DllImport("user32.dll")] public static extern bool IsIconic(IntPtr hWnd);'
                        ) -join [Environment]::NewLine
                    }
                    if ([Native.Win32Activate]::IsIconic($hwnd)) {
                        [Native.Win32Activate]::ShowWindow($hwnd, 9) | Out-Null
                    }
                    [Native.Win32Activate]::SetForegroundWindow($hwnd) | Out-Null
                }
            }
        } catch {}
        [System.Windows.MessageBox]::Show(
            "Wingetter is already running. The existing window has been brought to the foreground.",
            "Wingetter",
            [System.Windows.MessageBoxButton]::OK,
            [System.Windows.MessageBoxImage]::Information
        ) | Out-Null
        return
    }

    try {
        Show-WinGetInstallerGUI *> $null
    } finally {
        if ($null -ne $mutex) {
            try { $mutex.ReleaseMutex() } catch {}
            $mutex.Dispose()
        }
    }
}
