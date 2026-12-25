# ============================================================================
# WINGET DETECTION AND INSTALLATION
# ============================================================================

function ConvertTo-WinGetProbeText {
    param([object[]]$Parts = @())

    ($Parts | Where-Object { $null -ne $_ } | ForEach-Object {
        if ($_ -is [System.Management.Automation.ErrorRecord]) {
            [string]$_.Exception.Message
        } else {
            [string]$_
        }
    }) -join "`n"
}

function Get-WinGetVersionTokenFromText {
    param([string]$Text)

    foreach ($line in @($Text -split "(`r`n|`n|`r)")) {
        $trimmed = $line.Trim()
        if ($trimmed -match '^(v?\d+(?:\.\d+){1,3})(?:\s|$)') {
            return $matches[1]
        }
    }
    return ""
}

function Test-WinGetPolicyBlockedText {
    param([string]$Text)

    if ([string]::IsNullOrWhiteSpace($Text)) { return $false }
    return ($Text -match '(?i)group\s+policy|disabled\s+by\s+(?:your\s+)?administrator|windows\s+package\s+manager\s+.*disabled|app\s+installer\s+.*disabled')
}

function New-WinGetAvailabilityStatus {
    param(
        [ValidateSet("Available", "Missing", "PolicyBlocked", "ConstrainedLanguage", "BrokenRegistration")]
        [string]$Status,
        [bool]$Installed,
        [string]$Version = "",
        [string]$Path = "",
        [string]$Message = "",
        [string]$Blocker = "",
        [bool]$CanRepair = $false,
        [string]$LanguageMode = "",
        [object]$ExitCode = $null,
        [string]$ProbeOutput = ""
    )

    @{
        Installed    = [bool]$Installed
        Version      = if ($null -ne $Version) { [string]$Version } else { "" }
        Path         = if ($null -ne $Path) { [string]$Path } else { "" }
        Status       = $Status
        Blocker      = $Blocker
        Message      = $Message
        CanRepair    = [bool]$CanRepair
        LanguageMode = $LanguageMode
        ExitCode     = $ExitCode
        ProbeOutput  = Get-TextExcerpt -Text $ProbeOutput -MaxLength 800
    }
}

function ConvertTo-WinGetAvailabilityStatus {
    param(
        [bool]$CommandFound,
        [string]$Path = "",
        [object[]]$VersionOutput = @(),
        [object[]]$ErrorOutput = @(),
        [object]$ExitCode = $null,
        [string]$ExceptionMessage = "",
        [string]$LanguageMode = ""
    )

    $probeText = ConvertTo-WinGetProbeText -Parts @($VersionOutput + $ErrorOutput + @($ExceptionMessage))
    $version = Get-WinGetVersionTokenFromText -Text $probeText
    if ($CommandFound -and $version -and (($null -eq $ExitCode) -or ([int]$ExitCode -eq 0))) {
        return New-WinGetAvailabilityStatus -Status "Available" -Installed $true -Version $version -Path $Path -Message "WinGet is available." -Blocker "None" -CanRepair $false -LanguageMode $LanguageMode -ExitCode $ExitCode -ProbeOutput $probeText
    }

    if (Test-WinGetPolicyBlockedText -Text $probeText) {
        return New-WinGetAvailabilityStatus -Status "PolicyBlocked" -Installed $false -Path $Path -Message "WinGet is disabled by policy or administrator settings." -Blocker "GroupPolicy" -CanRepair $false -LanguageMode $LanguageMode -ExitCode $ExitCode -ProbeOutput $probeText
    }

    if ($LanguageMode -eq "ConstrainedLanguage") {
        return New-WinGetAvailabilityStatus -Status "ConstrainedLanguage" -Installed $false -Path $Path -Message "PowerShell constrained language mode prevents automated WinGet repair." -Blocker "ConstrainedLanguage" -CanRepair $false -LanguageMode $LanguageMode -ExitCode $ExitCode -ProbeOutput $probeText
    }

    if ($CommandFound) {
        return New-WinGetAvailabilityStatus -Status "BrokenRegistration" -Installed $false -Path $Path -Message "WinGet was found but could not run; App Installer registration may be broken." -Blocker "AppInstallerRegistration" -CanRepair $true -LanguageMode $LanguageMode -ExitCode $ExitCode -ProbeOutput $probeText
    }

    return New-WinGetAvailabilityStatus -Status "Missing" -Installed $false -Message "WinGet was not found on PATH." -Blocker "Missing" -CanRepair $true -LanguageMode $LanguageMode -ExitCode $ExitCode -ProbeOutput $probeText
}

function Test-WinGet {
    $languageMode = try { [string]$ExecutionContext.SessionState.LanguageMode } catch { "" }
    try {
        $wingetPath = Get-Command winget -ErrorAction SilentlyContinue
        if ($wingetPath) {
            $output = @()
            $exitCode = $null
            try {
                $output = @(& $wingetPath.Source --version 2>&1)
                $exitCode = $LASTEXITCODE
            } catch {
                return ConvertTo-WinGetAvailabilityStatus -CommandFound $true -Path $wingetPath.Source -ErrorOutput @($_) -ExitCode $LASTEXITCODE -ExceptionMessage $_.Exception.Message -LanguageMode $languageMode
            }
            return ConvertTo-WinGetAvailabilityStatus -CommandFound $true -Path $wingetPath.Source -VersionOutput $output -ExitCode $exitCode -LanguageMode $languageMode
        }
    } catch {
        return ConvertTo-WinGetAvailabilityStatus -CommandFound $false -ErrorOutput @($_) -ExceptionMessage $_.Exception.Message -LanguageMode $languageMode
    }
    return ConvertTo-WinGetAvailabilityStatus -CommandFound $false -LanguageMode $languageMode
}

function New-WinGetBootstrapLogPath {
    $root = Join-Path $env:APPDATA "Wingetter\logs"
    if (!(Test-Path $root)) { New-Item -ItemType Directory -Path $root -Force | Out-Null }
    # Millisecond precision + short entropy so concurrent Install-WinGet calls
    # never share a log file. The Script-scope variable remains as the
    # "last log path" hint but the function's primary contract is the return.
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss-fff"
    $entropy = [System.Guid]::NewGuid().ToString("N").Substring(0, 4)
    $path = Join-Path $root ("winget-bootstrap-$stamp-$entropy.jsonl")
    $Script:LastBootstrapLogPath = $path
    return $path
}

function Write-WinGetBootstrapLog {
    param(
        [string]$Path,
        [string]$Step,
        [string]$Status,
        [string]$Message,
        [hashtable]$Data = @{}
    )
    $entry = [ordered]@{
        TimestampUtc = (Get-Date).ToUniversalTime().ToString("o")
        Step         = $Step
        Status       = $Status
        Message      = $Message
        Data         = $Data
    }
    $entry | ConvertTo-Json -Depth 6 -Compress | Add-Content -Path $Path -Encoding UTF8
}

function Install-WinGet {
    $wingetStatus = Test-WinGet
    if ($wingetStatus.Installed) { return $true }

    if ($wingetStatus.ContainsKey("CanRepair") -and -not [bool]$wingetStatus.CanRepair) {
        $logPath = New-WinGetBootstrapLogPath
        Write-WinGetBootstrapLog -Path $logPath -Step "blocked" -Status "blocked" -Message $wingetStatus.Message -Data $wingetStatus
        return $false
    }

    $logPath = New-WinGetBootstrapLogPath
    Write-WinGetBootstrapLog -Path $logPath -Step "start" -Status "info" -Message "Starting WinGet bootstrap." -Data @{
        Method = "App Installer registration, then Microsoft.WinGet.Client Repair-WinGetPackageManager fallback"
        ManualDownloads = "none"
    }

    try {
        Write-WinGetBootstrapLog -Path $logPath -Step "register-app-installer" -Status "start" -Message "Requesting App Installer package registration by family name." -Data @{
            Command = "Add-AppxPackage -RegisterByFamilyName -MainPackage Microsoft.DesktopAppInstaller_8wekyb3d8bbwe"
            Source = "Windows App Installer registration"
        }
        Add-AppxPackage -RegisterByFamilyName -MainPackage Microsoft.DesktopAppInstaller_8wekyb3d8bbwe -ErrorAction Stop
        Write-WinGetBootstrapLog -Path $logPath -Step "register-app-installer" -Status "ok" -Message "App Installer registration command completed."
    } catch {
        Write-WinGetBootstrapLog -Path $logPath -Step "register-app-installer" -Status "error" -Message $_.Exception.Message
    }

    $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
    Start-Sleep -Seconds 2
    $wingetStatus = Test-WinGet
    if ($wingetStatus.Installed) {
        Write-WinGetBootstrapLog -Path $logPath -Step "verify" -Status "ok" -Message "WinGet is available after App Installer registration." -Data $wingetStatus
        return $true
    }

    try {
        Write-WinGetBootstrapLog -Path $logPath -Step "install-module" -Status "start" -Message "Ensuring Microsoft.WinGet.Client module from PowerShell Gallery." -Data @{
            Module = "Microsoft.WinGet.Client"
            Repository = "PSGallery"
            Verification = "Import-Module and Repair-WinGetPackageManager availability"
        }
        if (!(Get-PackageProvider -Name NuGet -ErrorAction SilentlyContinue)) {
            Install-PackageProvider -Name NuGet -Force -ErrorAction Stop | Out-Null
        }
        if (!(Get-Module -ListAvailable -Name Microsoft.WinGet.Client)) {
            Install-Module -Name Microsoft.WinGet.Client -Force -Repository PSGallery -Scope CurrentUser -AllowClobber -ErrorAction Stop | Out-Null
        }
        Import-Module Microsoft.WinGet.Client -Force -ErrorAction Stop
        $repair = Get-Command Repair-WinGetPackageManager -ErrorAction Stop
        Write-WinGetBootstrapLog -Path $logPath -Step "install-module" -Status "ok" -Message "Microsoft.WinGet.Client module is available." -Data @{
            RepairCommand = $repair.Source
        }

        Write-WinGetBootstrapLog -Path $logPath -Step "repair-winget" -Status "start" -Message "Running Repair-WinGetPackageManager -Force -Latest."
        Repair-WinGetPackageManager -Force -Latest -ErrorAction Stop
        Write-WinGetBootstrapLog -Path $logPath -Step "repair-winget" -Status "ok" -Message "Repair-WinGetPackageManager completed."
    } catch {
        Write-WinGetBootstrapLog -Path $logPath -Step "repair-winget" -Status "error" -Message $_.Exception.Message
    }

    $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
    Start-Sleep -Seconds 2
    $wingetStatus = Test-WinGet
    if ($wingetStatus.Installed) {
        Write-WinGetBootstrapLog -Path $logPath -Step "verify" -Status "ok" -Message "WinGet is available after repair." -Data $wingetStatus
        return $true
    }

    try {
        Write-WinGetBootstrapLog -Path $logPath -Step "store-fallback" -Status "start" -Message "Opening Microsoft Store App Installer page as final manual fallback." -Data @{
            Uri = "ms-windows-store://pdp/?ProductId=9NBLGGH4NNS1"
        }
        Start-Process "ms-windows-store://pdp/?ProductId=9NBLGGH4NNS1"
    } catch {
        Write-WinGetBootstrapLog -Path $logPath -Step "store-fallback" -Status "error" -Message $_.Exception.Message
    }

    Write-WinGetBootstrapLog -Path $logPath -Step "verify" -Status "failed" -Message "WinGet was not available after bootstrap attempts."
    return $false
}

function Join-ProcessArguments {
    param([string[]]$Arguments)
    @($Arguments | ForEach-Object {
        $arg = [string]$_
        if ($arg -match '[\s"]') {
            $escaped = $arg -replace '"', '\"'
            $escaped = [regex]::Replace($escaped, '(\\+)(?=")', { param($m) $m.Groups[1].Value + $m.Groups[1].Value })
            $escaped = [regex]::Replace($escaped, '(\\+)$', { param($m) $m.Groups[1].Value + $m.Groups[1].Value })
            '"' + $escaped + '"'
        } else {
            $arg
        }
    }) -join " "
}

$Script:WingetterWinGetVersionText = $null

function Get-WinGetCliVersionText {
    if ($null -ne $Script:WingetterWinGetVersionText) { return $Script:WingetterWinGetVersionText }
    $Script:WingetterWinGetVersionText = ""
    try {
        $winget = Get-Command winget -ErrorAction SilentlyContinue
        if ($winget) {
            $output = & $winget.Source --version 2>$null
            $Script:WingetterWinGetVersionText = [string](@($output) | Select-Object -First 1)
        }
    } catch {
        $Script:WingetterWinGetVersionText = ""
    }
    return $Script:WingetterWinGetVersionText
}

function ConvertTo-WinGetVersion {
    param([string]$VersionText)

    $match = [regex]::Match([string]$VersionText, '(?<major>\d+)\.(?<minor>\d+)(?:\.(?<patch>\d+))?')
    if (!$match.Success) { return $null }
    $patch = if ($match.Groups["patch"].Success) { [int]$match.Groups["patch"].Value } else { 0 }
    return [version]::new([int]$match.Groups["major"].Value, [int]$match.Groups["minor"].Value, $patch)
}

function Test-WinGetVersionAtLeast {
    param(
        [string]$VersionText,
        [version]$MinimumVersion
    )

    $version = ConvertTo-WinGetVersion -VersionText $VersionText
    return ($null -ne $version -and $version -ge $MinimumVersion)
}

function Test-WinGetCleanOutputSupported {
    param([string]$VersionText = "")

    if ([string]::IsNullOrWhiteSpace($VersionText)) {
        $VersionText = Get-WinGetCliVersionText
    }
    Test-WinGetVersionAtLeast -VersionText $VersionText -MinimumVersion ([version]"1.29.0")
}

function Add-WinGetCleanOutputArguments {
    param(
        [string[]]$Arguments,
        [string]$WinGetVersion = ""
    )

    $updated = @($Arguments)
    if ((Test-WinGetCleanOutputSupported -VersionText $WinGetVersion) -and $updated -notcontains "--no-progress") {
        $updated += "--no-progress"
    }
    return [string[]]$updated
}

function Add-WinGetParseLocaleArguments {
    # For calls whose output Wingetter parses by English labels or headers
    # ("Publisher", "Name  Argument"). WinGet 1.30 added --output-locale to
    # every command; an older client rejects the argument, so it gets none.
    # Not for install, upgrade or uninstall runs: the user reads that output.
    param(
        [string[]]$Arguments,
        [string]$WinGetVersion = ""
    )

    $updated = @($Arguments)
    if ([string]::IsNullOrWhiteSpace($WinGetVersion)) {
        $WinGetVersion = Get-WinGetCliVersionText
    }
    if ((Test-WinGetVersionAtLeast -VersionText $WinGetVersion -MinimumVersion ([version]"1.30.0")) -and $updated -notcontains "--output-locale") {
        $updated += "--output-locale"
        $updated += "en-US"
    }
    return [string[]]$updated
}

function ConvertFrom-WinGetSourceListText {
    param([string]$Text)

    $sources = [System.Collections.ArrayList]::new()
    if ([string]::IsNullOrWhiteSpace($Text)) { return [object[]]$sources.ToArray() }
    $lines = @($Text -split '(?:\r\n|\n|\r)')
    $headerIndex = -1
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match '^\s*Name\s+Argument') {
            $headerIndex = $i
            break
        }
    }
    if ($headerIndex -lt 0) { return [object[]]$sources.ToArray() }
    $header = $lines[$headerIndex]
    $argCol = $header.IndexOf("Argument")
    $typeCol = $header.IndexOf("Type")
    if ($argCol -lt 1) { return [object[]]$sources.ToArray() }
    $dataStart = $headerIndex + 1
    if ($dataStart -lt $lines.Count -and $lines[$dataStart] -match '^[-\s]+$') { $dataStart++ }
    for ($i = $dataStart; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        if ([string]::IsNullOrWhiteSpace($line)) { continue }
        if ($line.Length -le $argCol) { continue }
        $name = $line.Substring(0, [Math]::Min($argCol, $line.Length)).Trim()
        $argument = ""
        $type = ""
        if ($typeCol -gt $argCol -and $line.Length -gt $typeCol) {
            $argument = $line.Substring($argCol, $typeCol - $argCol).Trim()
            $type = $line.Substring($typeCol).Trim()
        } else {
            $argument = $line.Substring($argCol).Trim()
        }
        if ([string]::IsNullOrWhiteSpace($name)) { continue }
        [void]$sources.Add([PSCustomObject][ordered]@{
            Name     = $name
            Argument = $argument
            Type     = $type
        })
    }
    return [object[]]$sources.ToArray()
}

function Get-WingetterSourceHealthState {
    param(
        [string]$SourceName,
        [string]$StdOut = "",
        [string]$StdErr = "",
        [int]$ExitCode = 0,
        [bool]$TimedOut = $false
    )

    $combined = "$StdOut`n$StdErr"
    if ($TimedOut) {
        return [PSCustomObject][ordered]@{
            Status   = "Offline"
            Message  = "Source update timed out."
            Guidance = "Check network connectivity. If the source URL is unreachable, run: winget source reset --name '$SourceName' --force"
        }
    }
    if ($ExitCode -eq 0 -and $combined -notmatch '(?i)fail|error|corrupt') {
        return [PSCustomObject][ordered]@{
            Status   = "Ok"
            Message  = "Source is healthy."
            Guidance = ""
        }
    }
    if ($combined -match '(?i)corrupt|invalid\s*index|damaged|malformed') {
        return [PSCustomObject][ordered]@{
            Status   = "Corrupt"
            Message  = "Source index appears corrupted."
            Guidance = "Run: winget source reset --name '$SourceName' --force"
        }
    }
    if ($combined -match '(?i)authenticat|401|403|certificate.*error|credentials|access\s*denied') {
        return [PSCustomObject][ordered]@{
            Status   = "AuthRequired"
            Message  = "Source requires authentication or the token has expired."
            Guidance = "Re-add the source with a valid --header token: winget source remove --name '$SourceName' && winget source add --name '$SourceName' --arg <URL> --header <token>"
        }
    }
    if ($combined -match '(?i)connection|network|offline|unreachable|resolve|timeout|timed\s*out|WININET|could\s*not\s*connect') {
        return [PSCustomObject][ordered]@{
            Status   = "Offline"
            Message  = "Source is unreachable."
            Guidance = "Check network connectivity. For persistent failures: winget source reset --name '$SourceName' --force"
        }
    }
    [PSCustomObject][ordered]@{
        Status   = "Unknown"
        Message  = "Source update returned exit code $ExitCode."
        Guidance = "Inspect winget output. General reset: winget source reset --name '$SourceName' --force"
    }
}

function Get-WingetterSourceHealth {
    param(
        [int]$TimeoutSeconds = 10,
        [switch]$SkipLiveProbe,
        [object]$SourceListCapture = $null,
        [hashtable]$SourceUpdateCaptures = @{}
    )

    if ($null -eq $SourceListCapture -and -not $SkipLiveProbe) {
        $SourceListCapture = Invoke-WinGetCapture -Arguments (Add-WinGetParseLocaleArguments -Arguments @("source", "list", "--disable-interactivity")) -TimeoutSeconds $TimeoutSeconds
    }
    $parsedSources = if ($SourceListCapture) { ConvertFrom-WinGetSourceListText -Text $SourceListCapture.StdOut } else { @() }
    $results = [System.Collections.ArrayList]::new()

    foreach ($source in @($parsedSources)) {
        $capture = $null
        if ($SourceUpdateCaptures.ContainsKey($source.Name)) {
            $capture = $SourceUpdateCaptures[$source.Name]
        } elseif (-not $SkipLiveProbe) {
            $capture = Invoke-WinGetCapture -Arguments @("source", "update", "--name", $source.Name, "--disable-interactivity") -TimeoutSeconds $TimeoutSeconds
        }

        if ($null -ne $capture) {
            $health = Get-WingetterSourceHealthState -SourceName $source.Name -StdOut $capture.StdOut -StdErr $capture.StdErr -ExitCode $capture.ExitCode -TimedOut $capture.TimedOut
        } else {
            $health = [PSCustomObject][ordered]@{
                Status   = "Unchecked"
                Message  = "Live probe was skipped."
                Guidance = "Run: winget source update --name $($source.Name)"
            }
        }
        [void]$results.Add([PSCustomObject][ordered]@{
            Source   = [string]$source.Name
            Url      = [string]$source.Argument
            Type     = [string]$source.Type
            Status   = [string]$health.Status
            Message  = [string]$health.Message
            Guidance = [string]$health.Guidance
        })
    }

    $okCount = @($results | Where-Object { $_.Status -eq "Ok" }).Count
    $totalCount = $results.Count
    $summary = if ($totalCount -eq 0) { "No sources found" }
               elseif ($okCount -eq $totalCount) { "All $totalCount source(s) healthy" }
               else { "$okCount/$totalCount source(s) healthy" }

    [PSCustomObject][ordered]@{
        Schema  = "Wingetter.SourceHealth.v1"
        ProbeAt = (Get-Date).ToUniversalTime().ToString("o")
        Sources = [object[]]$results.ToArray()
        Summary = [string]$summary
    }
}

# WinGet client releases from 1.28 on, copied from the microsoft/winget-cli
# GitHub releases page on 2026-12-25. Refresh both lists when Wingetter is
# released. The channel is looked up here because the number alone does not
# tell: v1.30.310 and v1.29.250 are prereleases with no "-preview" suffix.
# Builds that do carry the suffix are recognized by it and are not listed.
$Script:WinGetKnownStableVersions = @("1.28.190", "1.28.240", "1.29.280", "1.29.290", "1.29.380", "1.30.320")
$Script:WinGetKnownPrereleaseVersions = @("1.28.220", "1.29.240", "1.29.250", "1.30.310")
# First WinGet release with the fix for CVE-2026-68821, an elevation of
# privilege flaw in Windows Package Manager (confirmed by a winget-cli
# maintainer in microsoft/winget-cli issue 6476). Older clients get a warning.
$Script:WinGetMinimumSecureVersion = "1.29.280"

function Get-WinGetClientReadiness {
    param(
        [object]$AvailabilityStatus,
        [string[]]$StableVersions = $Script:WinGetKnownStableVersions,
        [string[]]$PrereleaseVersions = $Script:WinGetKnownPrereleaseVersions
    )

    $installed = ($null -ne $AvailabilityStatus -and [bool]$AvailabilityStatus.Installed)
    $versionText = if ($installed -and $AvailabilityStatus.Version) { [string]$AvailabilityStatus.Version } else { "" }
    $version = ConvertTo-WinGetVersion -VersionText $versionText
    $stableKeys = @($StableVersions | ForEach-Object { ConvertTo-WinGetVersion -VersionText $_ } | Where-Object { $_ } | Sort-Object)
    $prereleaseKeys = @($PrereleaseVersions | ForEach-Object { ConvertTo-WinGetVersion -VersionText $_ } | Where-Object { $_ })
    $oldestStable = if ($stableKeys.Count -gt 0) { $stableKeys[0] } else { $null }
    $warnings = [System.Collections.ArrayList]::new()
    $channel = "Unavailable"
    $isStale = $false
    $isPrerelease = $false

    if ($installed) {
        if ($null -eq $version) {
            $channel = "Unknown"
            [void]$warnings.Add("Could not parse WinGet version '$versionText'.")
        } elseif ($oldestStable -and $version -lt $oldestStable) {
            $channel = "Old"
            $isStale = $true
            [void]$warnings.Add("Installed WinGet $versionText is older than $oldestStable, the oldest release Wingetter is checked against.")
        } elseif ($versionText -match '(?i)-preview' -or $prereleaseKeys -contains $version) {
            $channel = "Prerelease"
            $isPrerelease = $true
        } elseif ($stableKeys -contains $version) {
            $channel = "Stable"
        } else {
            $channel = "Unknown"
            [void]$warnings.Add("WinGet $versionText is not in this Wingetter version's list of WinGet releases, so it can't say whether it is a stable or a prerelease build.")
        }
    } elseif ($AvailabilityStatus -and $AvailabilityStatus.Status) {
        $channel = [string]$AvailabilityStatus.Status
        if ($AvailabilityStatus.Message) { [void]$warnings.Add([string]$AvailabilityStatus.Message) }
    }

    $securityWarning = ""
    $minimumSecureVersion = ConvertTo-WinGetVersion -VersionText $Script:WinGetMinimumSecureVersion
    if ($installed -and $null -ne $version -and $null -ne $minimumSecureVersion -and $version -lt $minimumSecureVersion) {
        $securityWarning = "WinGet $versionText has a known security flaw (CVE-2026-68821). Update App Installer."
        [void]$warnings.Add($securityWarning)
    }

    $features = [ordered]@{
        CleanOutputNoProgress = [bool]($installed -and (Test-WinGetCleanOutputSupported -VersionText $versionText))
        StableListSort        = [bool]($installed -and (Test-WinGetCleanOutputSupported -VersionText $versionText))
        # 1.29 has --priority only behind the experimental sourcePriority
        # feature, off by default. 1.30 is the first release with it on.
        SourcePriority        = [bool]($installed -and (Test-WinGetVersionAtLeast -VersionText $versionText -MinimumVersion ([version]"1.30.0")))
    }
    $supportedFeatures = @($features.GetEnumerator() | Where-Object { $_.Value } | ForEach-Object { $_.Key })
    $unsupportedFeatures = @($features.GetEnumerator() | Where-Object { -not $_.Value } | ForEach-Object { $_.Key })
    $updateCommand = "winget upgrade --id Microsoft.AppInstaller --exact --source msstore --accept-package-agreements --accept-source-agreements"
    $repairCommand = "Repair-WinGetPackageManager -Force -Latest"
    $summary = if ($installed -and $securityWarning) {
        "WinGet $versionText ($channel), security update needed"
    } elseif ($installed) {
        "WinGet $versionText ($channel)"
    } elseif ($AvailabilityStatus -and $AvailabilityStatus.Message) {
        [string]$AvailabilityStatus.Message
    } else {
        "WinGet unavailable"
    }
    $detail = New-Object System.Collections.Generic.List[string]
    $detail.Add($summary)
    $detail.Add("Supported features: $(if ($supportedFeatures.Count -gt 0) { $supportedFeatures -join ', ' } else { 'none' })")
    $detail.Add("Unsupported features: $(if ($unsupportedFeatures.Count -gt 0) { $unsupportedFeatures -join ', ' } else { 'none' })")
    $detail.Add("Update command: $updateCommand")
    $detail.Add("Repair command: $repairCommand")
    if ($warnings.Count -gt 0) { $detail.Add("Warnings: $($warnings -join ' ')") }

    [PSCustomObject][ordered]@{
        Installed           = [bool]$installed
        Status              = if ($AvailabilityStatus -and $AvailabilityStatus.Status) { [string]$AvailabilityStatus.Status } else { "" }
        VersionText         = $versionText
        ParsedVersion       = if ($version) { [string]$version } else { "" }
        Channel             = $channel
        IsPrerelease        = [bool]$isPrerelease
        IsStale             = [bool]$isStale
        Features            = [PSCustomObject]$features
        SupportedFeatures   = [string[]]$supportedFeatures
        UnsupportedFeatures = [string[]]$unsupportedFeatures
        UpdateCommand       = $updateCommand
        RepairCommand       = $repairCommand
        Warnings            = [string[]]$warnings.ToArray([string])
        SecurityWarning     = $securityWarning
        Summary             = $summary
        Detail              = [string[]]$detail.ToArray()
    }
}

function Set-ProcessArguments {
    param(
        [System.Diagnostics.ProcessStartInfo]$ProcessStartInfo,
        [string[]]$Arguments
    )
    $argumentListProperty = [System.Diagnostics.ProcessStartInfo].GetProperty("ArgumentList")
    if ($argumentListProperty) {
        foreach ($argument in $Arguments) {
            [void]$ProcessStartInfo.ArgumentList.Add($argument)
        }
    } else {
        $ProcessStartInfo.Arguments = Join-ProcessArguments -Arguments $Arguments
    }
}

function Invoke-WinGetCapture {
    param(
        [string[]]$Arguments,
        [int]$TimeoutSeconds = 20
    )

    $stdout = ""
    $stderr = ""
    $exitCode = -1
    $timedOut = $false
    $proc = $null

    try {
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = "winget"
        Set-ProcessArguments -ProcessStartInfo $psi -Arguments $Arguments
        $psi.UseShellExecute = $false
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true
        $psi.CreateNoWindow = $true

        $proc = [System.Diagnostics.Process]::Start($psi)
        $stdoutTask = $proc.StandardOutput.ReadToEndAsync()
        $stderrTask = $proc.StandardError.ReadToEndAsync()
        if (-not $proc.WaitForExit($TimeoutSeconds * 1000)) {
            $timedOut = $true
            try { $proc.Kill() } catch {}
            try { $proc.WaitForExit() } catch {}
        }
        # Kill() can race with the async ReadToEndAsync tasks, surfacing an
        # IOException or OperationCanceledException. Treat those as "no output
        # captured" rather than letting them propagate out of the capture path.
        try { $stdout = $stdoutTask.GetAwaiter().GetResult() } catch { $stdout = "" }
        try { $stderr = $stderrTask.GetAwaiter().GetResult() } catch { $stderr = "" }
        $exitCode = if ($timedOut) { -1 } else { $proc.ExitCode }
    } catch {
        $stderr = $_.Exception.Message
    } finally {
        if ($null -ne $proc) {
            try { $proc.Dispose() } catch {}
        }
    }

    return [PSCustomObject]@{
        StdOut   = $stdout
        StdErr   = $stderr
        ExitCode = $exitCode
        TimedOut = $timedOut
    }
}

function Get-SafeFileName {
    param([string]$Value)
    $safe = $Value
    foreach ($char in [System.IO.Path]::GetInvalidFileNameChars()) {
        $safe = $safe.Replace([string]$char, "_")
    }
    return ($safe -replace '[^\w\.-]', '_')
}

function New-WingetterRunLogDirectory {
    param([string]$Action)
    $root = Join-Path $env:APPDATA "Wingetter\logs"
    if (!(Test-Path $root)) { New-Item -ItemType Directory -Path $root -Force | Out-Null }
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss-fff"
    $entropy = [System.Guid]::NewGuid().ToString("N").Substring(0, 4)
    $path = Join-Path $root "$stamp-$entropy-$Action"
    New-Item -ItemType Directory -Path $path -Force | Out-Null
    return $path
}

function Remove-OldWingetterRunLogs {
    # Keeps the newest $Keep run log folders (the ones New-WingetterRunLogDirectory
    # names yyyyMMdd-HHmmss-fff-xxxx-action) and deletes the rest. Folders in
    # $ProtectPaths, such as the run whose report is on screen, are always kept.
    # Other folders and files under logs, update-checks included, are left alone.
    param(
        [string]$LogRoot = (Join-Path $env:APPDATA "Wingetter\logs"),
        [int]$Keep = 50,
        [string[]]$ProtectPaths = @()
    )

    if ($Keep -lt 1 -or !(Test-Path -LiteralPath $LogRoot)) { return @() }
    $protected = @{}
    foreach ($protectPath in @($ProtectPaths)) {
        if (![string]::IsNullOrWhiteSpace($protectPath)) { $protected[$protectPath.TrimEnd('\').ToLowerInvariant()] = $true }
    }
    $runFolders = @(Get-ChildItem -LiteralPath $LogRoot -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match '^\d{8}-\d{6}-\d{3}-[0-9a-f]{4}-\w+$' } |
        Sort-Object Name -Descending)
    $removed = [System.Collections.Generic.List[string]]::new()
    foreach ($oldFolder in @($runFolders | Select-Object -Skip $Keep)) {
        if ($protected.ContainsKey($oldFolder.FullName.TrimEnd('\').ToLowerInvariant())) { continue }
        Remove-Item -LiteralPath $oldFolder.FullName -Recurse -Force -ErrorAction SilentlyContinue
        if (!(Test-Path -LiteralPath $oldFolder.FullName)) { $removed.Add($oldFolder.FullName) }
    }
    return [string[]]$removed.ToArray()
}

# Describes an elevation state for the preflight plan and diagnostics. Kept apart
# from the token check so both wordings can be tested from one process.
function New-WingetterElevationState {
    param(
        [bool]$IsElevated,
        [bool]$IsKnown = $true
    )

    $state = if (!$IsKnown) { "Unknown" } elseif ($IsElevated) { "Elevated" } else { "NotElevated" }
    $summary = ""
    $detail = ""
    switch ($state) {
        "Elevated" {
            $summary = "Running as administrator"
            $detail = "Machine-wide installers run without a permission prompt. A package that installs for one user can refuse to run from an administrator window."
        }
        "NotElevated" {
            $summary = "Not elevated: each machine-wide installer may ask for permission"
            $detail = "Windows shows a permission prompt for each installer that needs administrator rights. Stay near the PC, because an unanswered prompt holds up the run."
        }
    }

    [PSCustomObject][ordered]@{
        State      = $state
        IsElevated = [bool]($IsKnown -and $IsElevated)
        Summary    = $summary
        Detail     = $detail
    }
}

function Get-WingetterElevationState {
    try {
        $identity = [System.Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object System.Security.Principal.WindowsPrincipal($identity)
        $isElevated = $principal.IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)
        return New-WingetterElevationState -IsElevated ([bool]$isElevated)
    } catch {
        return New-WingetterElevationState -IsElevated $false -IsKnown $false
    }
}

function New-WingetterRunPlan {
    param(
        [ValidateSet("install", "upgrade", "uninstall")]
        [string]$Action,
        [object[]]$SelectedPackages,
        [hashtable]$InstalledRecords = @{},
        [object]$SourcePolicy = $null,
        [hashtable]$PinStatusesById = @{},
        [bool]$IncludePinned = $false,
        [string]$ProfileName = "Manual selection",
        [object]$ElevationState = $null
    )

    if ($null -eq $ElevationState) { $ElevationState = Get-WingetterElevationState }

    $items = New-Object System.Collections.ArrayList
    $summary = [ordered]@{
        total           = 0
        runnable        = 0
        skipped         = 0
        blocked         = 0
        unresolved      = 0
        current         = 0
        updateAvailable = 0
        pinned          = 0
    }

    foreach ($package in @($SelectedPackages)) {
        $summary.total++
        $packageId = if ($package.WingetId) { [string]$package.WingetId } elseif ($package.PackageId) { [string]$package.PackageId } else { "" }
        $name = if ($package.Name) { [string]$package.Name } else { $packageId }
        $sourceName = if ($package.SourceName) { [string]$package.SourceName } else { "winget" }
        $installOptions = if ($package.PSObject.Properties["InstallOptions"]) { ConvertTo-WingetterInstallOptions -InstallOptions $package.InstallOptions -AllowCustom $true } else { ConvertTo-WingetterInstallOptions -InstallOptions $null }
        $installOptionsSummary = ConvertTo-WingetterInstallOptionsSummary -InstallOptions $installOptions
        $installed = if ($InstalledRecords -and $InstalledRecords.ContainsKey($packageId)) { $InstalledRecords[$packageId] } else { $null }
        $pinStatus = if ($PinStatusesById -and $PinStatusesById.ContainsKey($packageId)) { $PinStatusesById[$packageId] } else { $null }
        $isInstalled = ($null -ne $installed)
        $isUpdateAvailable = ($isInstalled -and [bool]$installed.IsUpdateAvailable)
        $status = "READY"
        $plannedAction = if ($Action -eq "upgrade") { "Upgrade" } else { "Install" }
        $reason = "Ready to run."
        $canRun = $true
        $policyAllowed = $true
        $policyReason = ""

        if ([string]::IsNullOrWhiteSpace($packageId)) {
            $status = "UNRESOLVED"
            $plannedAction = "Skip"
            $reason = "Missing package identifier."
            $canRun = $false
        } elseif (Get-Command Test-WingetterPackageAllowedBySourcePolicy -ErrorAction SilentlyContinue) {
            $policyCheck = Test-WingetterPackageAllowedBySourcePolicy -Policy $SourcePolicy -PackageId $packageId -SourceName $sourceName
            $policyAllowed = [bool]$policyCheck.Allowed
            $policyReason = [string]$policyCheck.Reason
            if (!$policyAllowed) {
                $status = "BLOCKED"
                $plannedAction = "Skip"
                $reason = $policyReason
                $canRun = $false
            }
        }

        if ($canRun -and $Action -eq "uninstall") {
            if (!$isInstalled) {
                $status = "NOT_INSTALLED"
                $plannedAction = "Skip"
                $reason = "Package is not detected as installed."
                $canRun = $false
            } else {
                $plannedAction = "Uninstall"
                $reason = "Ready to uninstall."
            }
        } elseif ($canRun -and $Action -eq "upgrade") {
            if (!$isInstalled) {
                $status = "NOT_INSTALLED"
                $plannedAction = "Skip"
                $reason = "Package is not detected as installed."
                $canRun = $false
            } elseif (!$isUpdateAvailable) {
                $status = "CURRENT"
                $plannedAction = "Skip"
                $reason = "Installed package is already current."
                $canRun = $false
            }
        } elseif ($canRun -and $Action -eq "install" -and $isInstalled) {
            $status = if ($isUpdateAvailable) { "INSTALLED_UPDATE_AVAILABLE" } else { "INSTALLED_CURRENT" }
            $plannedAction = "Skip"
            $reason = if ($isUpdateAvailable) { "Already installed; update is available in update mode." } else { "Already installed." }
            $canRun = $false
        }

        if ($pinStatus -and $pinStatus.IsPinned) {
            $summary.pinned++
            if ($canRun -and $Action -eq "upgrade" -and !$IncludePinned) {
                $status = "PINNED"
                $plannedAction = "Skip"
                $reason = $pinStatus.Summary
                $canRun = $false
            }
        }

        if ($isUpdateAvailable) { $summary.updateAvailable++ }
        switch ($status) {
            "BLOCKED" { $summary.blocked++ }
            "UNRESOLVED" { $summary.unresolved++ }
            "CURRENT" { $summary.current++ }
            "INSTALLED_CURRENT" { $summary.current++ }
        }
        if ($canRun) { $summary.runnable++ } else { $summary.skipped++ }

        [void]$items.Add([PSCustomObject][ordered]@{
            Name             = $name
            PackageId        = $packageId
            SourceName       = $sourceName
            RequestedAction  = $Action
            PlannedAction    = $plannedAction
            Status           = $status
            Reason           = $reason
            CanRun           = [bool]$canRun
            SelectedForRun   = [bool]$canRun
            IsInstalled      = [bool]$isInstalled
            IsUpdateAvailable = [bool]$isUpdateAvailable
            InstalledVersion = if ($installed) { [string]$installed.InstalledVersion } else { "" }
            AvailableVersion = if ($installed) { [string]$installed.AvailableVersion } else { "" }
            PinStatus        = if ($pinStatus) { [string]$pinStatus.Summary } else { "" }
            PinType          = if ($pinStatus) { [string]$pinStatus.PinType } else { "None" }
            SourceAllowed    = [bool]$policyAllowed
            SourceReason     = $policyReason
            InstallOptions   = $installOptions
            InstallOptionsSummary = $installOptionsSummary
        })
    }

    [PSCustomObject][ordered]@{
        Schema          = "Wingetter.RunPlan.v1"
        GeneratedAtUtc  = (Get-Date).ToUniversalTime().ToString("o")
        ProfileName     = $ProfileName
        RequestedAction = $Action
        IncludePinned   = [bool]$IncludePinned
        Elevation       = [string]$ElevationState.State
        ElevationSummary = [string]$ElevationState.Summary
        ElevationDetail = [string]$ElevationState.Detail
        Summary         = [PSCustomObject]$summary
        Packages        = @($items)
    }
}

function Export-WingetterRunPlan {
    param(
        [object]$RunPlan,
        [string]$FilePath
    )

    $json = $RunPlan | ConvertTo-Json -Depth 8
    Set-WingetterFileAtomic -Path $FilePath -Content $json -Encoding UTF8
    return $FilePath
}

function Get-WinGetLogDirectory {
    $path = Join-Path $env:LOCALAPPDATA "Packages\Microsoft.DesktopAppInstaller_8wekyb3d8bbwe\LocalState\DiagOutputDir"
    if (Test-Path $path) { return $path }
    return $null
}

function Remove-WingetterProgressNoise {
    param([string]$Text)

    if ([string]::IsNullOrWhiteSpace($Text)) { return "" }
    $lines = @($Text -split '(?:\r\n|\n|\r)')
    $clean = [System.Collections.ArrayList]::new()
    $collapsedCount = 0
    foreach ($line in $lines) {
        $trimmed = $line.Trim()
        if ([string]::IsNullOrWhiteSpace($trimmed)) { continue }
        if ($trimmed -match '^[\|/\-\\]+$') { $collapsedCount++; continue }
        if ($trimmed -match '^\r') { $collapsedCount++; continue }
        if ($trimmed -match '(?:^[\s\x08]*[\|/\-\\][\s\x08]*$)') { $collapsedCount++; continue }
        if ($trimmed -match '^\[[\s=\-#>\.oO]*\]\s*\d+%?$') { $collapsedCount++; continue }
        if ($trimmed -match '^(?:\d{1,3}%|\.{2,}|={2,}|-{3,})$') { $collapsedCount++; continue }
        if ($trimmed -match '^\x1b\[') { $trimmed = $trimmed -replace '\x1b\[[0-9;]*[A-Za-z]', '' }
        $trimmed = $trimmed.Trim()
        if ([string]::IsNullOrWhiteSpace($trimmed)) { continue }
        [void]$clean.Add($trimmed)
    }
    $result = $clean -join "`n"
    if ($collapsedCount -gt 0 -and $clean.Count -gt 0) {
        $result += "`n[collapsed $collapsedCount progress line(s)]"
    }
    return $result
}

function Get-TextExcerpt {
    param([string]$Text, [int]$MaxLength = 1000)
    if ([string]::IsNullOrWhiteSpace($Text)) { return "" }
    $clean = (Remove-WingetterProgressNoise -Text $Text) -replace '\s+', ' '
    $clean = $clean.Trim()
    if ($clean.Length -le $MaxLength) { return $clean }
    return $clean.Substring(0, $MaxLength)
}

# WinGet and installer exit codes that Wingetter reports as something other than
# a plain failure. Names and meanings come from winget-cli's
# doc/windows/package-manager/winget/returnCodes.md and are the same in every
# WinGet display language. PowerShell surfaces $proc.ExitCode as an Int32 and
# stores these hex literals as Int32 too, so the keys compare equal to the signed
# values a WinGet process returns (the signed form is in each row's comment).
# 3010 and 1641 are the Windows Installer "restart needed" codes.
#
# Class picks the status: UpToDate gives "UP TO DATE", RestartNeeded gives
# "SUCCESS (restart needed)", every other class gives "FAILED". Retryable says
# whether running the same package again can work without changing anything
# outside the package first.
$Script:WinGetRestartNeededStatus = "SUCCESS (restart needed)"
$Script:WinGetExitCodeTable = @{}
foreach ($exitCodeRow in @(
    @(0x8A15002B, 'UPDATE_NOT_APPLICABLE', 'UpToDate', $false, ''),                                                                      # -1978335189
    @(0x8A150061, 'PACKAGE_ALREADY_INSTALLED', 'UpToDate', $false, ''),                                                                  # -1978335135
    @(0x8A150109, 'INSTALL_REBOOT_REQUIRED_TO_FINISH', 'RestartNeeded', $false, 'Restart Windows to finish the install.'),               # -1978334967
    @(0x8A15010B, 'INSTALL_REBOOT_INITIATED', 'RestartNeeded', $false, 'Windows is restarting to finish the install.'),                  # -1978334965
    @(3010, 'ERROR_SUCCESS_REBOOT_REQUIRED', 'RestartNeeded', $false, 'Restart Windows to finish the install.'),
    @(1641, 'ERROR_SUCCESS_REBOOT_INITIATED', 'RestartNeeded', $false, 'Windows is restarting to finish the install.'),
    @(0x8A150014, 'NO_APPLICATIONS_FOUND', 'NotFound', $false, 'WinGet has no package with this ID.'),                                   # -1978335212
    @(0x8A15002A, 'INVALID_MANIFEST', 'InvalidManifest', $false, 'The package manifest is invalid.'),                                    # -1978335190
    @(0x8A150056, 'INSTALLER_PROHIBITS_ELEVATION', 'AdminContext', $false, 'Run Wingetter without administrator rights for this package.'),   # -1978335146
    @(0x8A15007D, 'ADMIN_CONTEXT_ACTION_PROHIBITED', 'AdminContext', $false, 'Run Wingetter without administrator rights for this package.'), # -1978335107
    @(0x8A15010F, 'INSTALL_BLOCKED_BY_POLICY', 'BlockedByPolicy', $false, 'An organization policy blocked the install.'),                # -1978334961
    @(0x8A15010A, 'INSTALL_REBOOT_REQUIRED_FOR_INSTALL', 'RestartFirst', $false, 'Restart Windows, then install it again.'),             # -1978334966
    @(0x8A150101, 'INSTALL_PACKAGE_IN_USE', 'InUse', $true, 'The app is running. Close it and try again.'),                              # -1978334975
    @(0x8A150103, 'INSTALL_FILE_IN_USE', 'InUse', $true, 'One of its files is in use. Close the app and try again.'),                    # -1978334973
    @(0x8A150111, 'INSTALL_PACKAGE_IN_USE_BY_APPLICATION', 'InUse', $true, 'Another app is using it. Close that app and try again.'),    # -1978334959
    @(0x8A150102, 'INSTALL_INSTALL_IN_PROGRESS', 'InstallInProgress', $true, 'Another install is running. Try again when it finishes.'), # -1978334974
    @(0x8A15010C, 'INSTALL_CANCELLED_BY_USER', 'CancelledInInstaller', $true, 'The installer was cancelled.'),                           # -1978334964
    @(0x8A150008, 'DOWNLOAD_FAILED', 'DownloadFailed', $true, 'The installer download failed. Check the connection and try again.'),     # -1978335224
    @(0x8A150010, 'NO_APPLICABLE_INSTALLER', 'NoApplicableInstaller', $false, 'WinGet has no installer for this PC. The architecture, scope or Windows version does not match.'), # -1978335216
    @(0x8A150011, 'INSTALLER_HASH_MISMATCH', 'HashMismatch', $false, 'The download does not match the hash in WinGet''s manifest. The publisher has probably replaced the file, and the manifest has to catch up.'), # -1978335215
    @(0x8A150019, 'COMMAND_REQUIRES_ADMIN', 'NeedsAdmin', $false, 'WinGet needs administrator rights for this. Run Wingetter as administrator and try again.'), # -1978335207
    @(0x8A15005E, 'PINNED_CERTIFICATE_MISMATCH', 'StoreCertificate', $false, 'The Microsoft Store source failed its certificate check. Update App Installer, then try again.'), # -1978335138
    @(0x8A150068, 'PACKAGE_IS_PINNED', 'Pinned', $false, 'A pin holds this package back. Remove the pin, or include pinned updates.'),    # -1978335128
    @(0x8A15008E, 'UPDATE_INSTALL_TECHNOLOGY_MISMATCH', 'InstallTechnologyMismatch', $false, 'The new version uses a different installer type. Uninstall the app, then install it again.'), # -1978335090
    @(0x8A150104, 'INSTALL_MISSING_DEPENDENCY', 'MissingDependency', $false, 'Something this package depends on is missing from this PC.'), # -1978334972
    @(0x8A150105, 'INSTALL_DISK_FULL', 'DiskFull', $false, 'The disk is full. Free some space, then try again.'),                        # -1978334971
    @(0x8A150106, 'INSTALL_INSUFFICIENT_MEMORY', 'InsufficientMemory', $false, 'There is not enough free memory. Close other apps, then try again.'), # -1978334970
    @(0x8A150107, 'INSTALL_NO_NETWORK', 'NoNetwork', $true, 'The installer needs an internet connection. Connect and try again.'),       # -1978334969
    @(0x8A150108, 'INSTALL_CONTACT_SUPPORT', 'InstallerError', $false, 'The installer reported an error it did not explain. The publisher''s support is the next stop.'), # -1978334968
    @(0x8A15010D, 'INSTALL_ALREADY_INSTALLED', 'OtherVersionInstalled', $false, 'Another version of this app is already installed.'),    # -1978334963
    @(0x8A15010E, 'INSTALL_DOWNGRADE', 'NewerVersionInstalled', $false, 'A newer version of this app is already installed.'),            # -1978334962
    @(0x8A150110, 'INSTALL_DEPENDENCIES', 'DependenciesFailed', $false, 'One of this package''s dependencies failed to install.'),       # -1978334960
    @(0x8A150112, 'INSTALL_INVALID_PARAMETER', 'InvalidParameter', $false, 'The installer rejected one of its arguments. Check the custom install options.'), # -1978334958
    @(0x8A150113, 'INSTALL_SYSTEM_NOT_SUPPORTED', 'SystemNotSupported', $false, 'This PC does not meet the package''s requirements.'),   # -1978334957
    @(0x8A150114, 'INSTALL_UPGRADE_NOT_SUPPORTED', 'UpgradeNotSupported', $false, 'The installer cannot upgrade in place. Use the app''s own updater, or uninstall it and install it again.') # -1978334956
)) {
    $Script:WinGetExitCodeTable[[int]$exitCodeRow[0]] = [PSCustomObject]@{
        ExitCode  = [int]$exitCodeRow[0]
        Meaning   = [string]$exitCodeRow[1]
        Class     = [string]$exitCodeRow[2]
        Retryable = [bool]$exitCodeRow[3]
        Detail    = [string]$exitCodeRow[4]
    }
}

function Get-WinGetExitCodeInfo {
    param([int]$ExitCode)
    if ($Script:WinGetExitCodeTable.ContainsKey($ExitCode)) {
        return $Script:WinGetExitCodeTable[$ExitCode]
    }
    return $null
}

function Get-WinGetExitCodeMeaning {
    param([int]$ExitCode)
    $info = Get-WinGetExitCodeInfo -ExitCode $ExitCode
    if ($null -ne $info) { return [string]$info.Meaning }
    return $null
}

function Test-WinGetResultRetryable {
    param([string]$Status, [int]$ExitCode)
    if ($Status -in @("CANCELLED", "SKIPPED")) { return $true }
    if ($Status -ne "FAILED") { return $false }
    $info = Get-WinGetExitCodeInfo -ExitCode $ExitCode
    if ($null -ne $info) { return [bool]$info.Retryable }
    return $true
}

function Get-WinGetOperationStatus {
    param(
        [int]$ExitCode,
        [string]$StdOut,
        [string]$StdErr,
        [bool]$Cancelled,
        [ref]$Signal,
        [bool]$Skipped = $false
    )
    if ($PSBoundParameters.ContainsKey('Signal')) { $Signal.Value = 'None' }
    if ($Cancelled) {
        if ($PSBoundParameters.ContainsKey('Signal')) { $Signal.Value = 'Cancelled' }
        return "CANCELLED"
    }
    # The user gave up on this one package; the rest of the run carries on.
    if ($Skipped) {
        if ($PSBoundParameters.ContainsKey('Signal')) { $Signal.Value = 'Skipped' }
        return "SKIPPED"
    }

    $info = Get-WinGetExitCodeInfo -ExitCode $ExitCode
    if ($null -ne $info) {
        if ($PSBoundParameters.ContainsKey('Signal')) { $Signal.Value = 'ExitCode' }
        if ([string]$info.Class -eq 'UpToDate') { return "UP TO DATE" }
        if ([string]$info.Class -eq 'RestartNeeded') { return $Script:WinGetRestartNeededStatus }
        return "FAILED"
    }
    if ($ExitCode -ne 0) {
        if ($PSBoundParameters.ContainsKey('Signal')) { $Signal.Value = 'ExitCode' }
        return "FAILED"
    }

    # Exit code 0 only. Older WinGet builds exit 0 when there is nothing to do,
    # and the English wording is the one way to tell that from a real install.
    # A failed run that happens to print the same words stays FAILED.
    $combined = "$StdOut`n$StdErr"
    if ($combined -match "already installed|No available upgrade|No newer package|No applicable update") {
        if ($PSBoundParameters.ContainsKey('Signal')) { $Signal.Value = 'Text' }
        return "UP TO DATE"
    }
    if ($PSBoundParameters.ContainsKey('Signal')) { $Signal.Value = 'ExitCode' }
    return "SUCCESS"
}

function New-WinGetPackageOperationArguments {
    param(
        [string]$Action,
        [string]$PackageId,
        [string]$SourceName = "",
        [bool]$Silent,
        [bool]$AcceptAgreements,
        [bool]$IncludePinned,
        [object]$InstallOptions = $null,
        [string]$WinGetVersion = ""
    )

    $arguments = @($Action, "--id", $PackageId, "--exact", "--verbose-logs", "--disable-interactivity")
    if (![string]::IsNullOrWhiteSpace($SourceName) -and $Action -ne "uninstall") {
        $arguments += "--source"
        $arguments += $SourceName
    }
    $options = ConvertTo-WingetterInstallOptions -InstallOptions $InstallOptions -AllowCustom $true
    if ($Action -in @("install", "upgrade")) {
        if ($options.PSObject.Properties["Version"]) {
            $arguments += "--version"
            $arguments += [string]$options.Version
        }
        if ($options.PSObject.Properties["Scope"]) {
            $arguments += "--scope"
            $arguments += [string]$options.Scope
        }
        if ($options.PSObject.Properties["Architecture"]) {
            $arguments += "--architecture"
            $arguments += [string]$options.Architecture
        }
        if ($options.PSObject.Properties["InstallerType"]) {
            $arguments += "--installer-type"
            $arguments += [string]$options.InstallerType
        }
        if ($options.PSObject.Properties["Locale"]) {
            $arguments += "--locale"
            $arguments += [string]$options.Locale
        }
        if ($Action -eq "install" -and $options.PSObject.Properties["Location"]) {
            $arguments += "--location"
            $arguments += [string]$options.Location
        }
        if ($options.PSObject.Properties["Custom"]) {
            $arguments += "--custom"
            $arguments += [string]$options.Custom
        }
    }
    if ($Silent) { $arguments += "--silent" }
    if ($AcceptAgreements) {
        $arguments += "--accept-package-agreements"
        $arguments += "--accept-source-agreements"
    }
    if ($Action -eq "upgrade" -and $IncludePinned) {
        $arguments += "--include-pinned"
    }
    return Add-WinGetCleanOutputArguments -Arguments $arguments -WinGetVersion $WinGetVersion
}

# How long one package may run before the UI offers "Skip this package".
$Script:WinGetLongRunningAfterSeconds = 1200

# Waits for one winget process. Returns "Exited", "Cancelled" (the whole run was
# stopped) or "Skipped" (the user gave up on this package). The process is ended
# for the last two. $OnLongRunning is called once, with the whole minutes waited,
# when the wait passes $LongRunningAfterSeconds. The clock never ends a process.
function Wait-WinGetOperationProcess {
    param(
        [System.Diagnostics.Process]$Process,
        [scriptblock]$ShouldCancel = { $false },
        [scriptblock]$ShouldSkip = { $false },
        [scriptblock]$OnLongRunning = $null,
        [int]$LongRunningAfterSeconds = $Script:WinGetLongRunningAfterSeconds,
        [int]$PollMilliseconds = 100
    )

    $watch = [System.Diagnostics.Stopwatch]::StartNew()
    $longRunningReported = $false
    while (-not $Process.HasExited) {
        Start-Sleep -Milliseconds $PollMilliseconds
        if (& $ShouldCancel) {
            try { $Process.Kill() } catch {}
            return "Cancelled"
        }
        if (& $ShouldSkip) {
            try { $Process.Kill() } catch {}
            return "Skipped"
        }
        if (-not $longRunningReported -and $LongRunningAfterSeconds -gt 0 -and $watch.Elapsed.TotalSeconds -ge $LongRunningAfterSeconds) {
            $longRunningReported = $true
            if ($null -ne $OnLongRunning) {
                try { & $OnLongRunning ([int][math]::Floor($watch.Elapsed.TotalMinutes)) } catch {}
            }
        }
    }
    return "Exited"
}

function Invoke-WinGetPackageOperation {
    param(
        [string]$Action,
        [string]$PackageId,
        [string]$PackageName,
        [string]$SourceName = "",
        [bool]$Silent,
        [bool]$AcceptAgreements,
        [bool]$IncludePinned,
        [object]$InstallOptions = $null,
        [string]$RunLogDir,
        [scriptblock]$ShouldCancel = { $false },
        [scriptblock]$ShouldSkip = { $false },
        [scriptblock]$OnLongRunning = $null
    )

    $options = ConvertTo-WingetterInstallOptions -InstallOptions $InstallOptions -AllowCustom $true
    $arguments = New-WinGetPackageOperationArguments -Action $Action -PackageId $PackageId -SourceName $SourceName -Silent $Silent -AcceptAgreements $AcceptAgreements -IncludePinned $IncludePinned -InstallOptions $options

    $safeId = Get-SafeFileName -Value $PackageId
    # 7-digit fractional seconds (100-ns ticks) avoids collisions when two
    # operations launch within the same millisecond (e.g., from a UI that fans
    # out installs in a tight loop). Adding a short random suffix keeps the
    # path unique even if the clock has the same tick value across runs.
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss-fffffff"
    $entropy = [System.Guid]::NewGuid().ToString("N").Substring(0, 4)
    $stdoutPath = Join-Path $RunLogDir "$stamp-$entropy-$safeId.stdout.log"
    $stderrPath = Join-Path $RunLogDir "$stamp-$entropy-$safeId.stderr.log"
    $resultPath = Join-Path $RunLogDir "$stamp-$entropy-$safeId.result.json"

    $stdout = ""
    $stderr = ""
    $exitCode = $null
    $cancelled = $false
    $skipped = $false
    $proc = $null

    try {
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = "winget"
        Set-ProcessArguments -ProcessStartInfo $psi -Arguments $arguments
        $psi.UseShellExecute = $false
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true
        $psi.CreateNoWindow = $true

        $proc = [System.Diagnostics.Process]::Start($psi)
        $stdoutTask = $proc.StandardOutput.ReadToEndAsync()
        $stderrTask = $proc.StandardError.ReadToEndAsync()

        $waitOutcome = Wait-WinGetOperationProcess -Process $proc -ShouldCancel $ShouldCancel -ShouldSkip $ShouldSkip -OnLongRunning $OnLongRunning
        $cancelled = ($waitOutcome -eq "Cancelled")
        $skipped = ($waitOutcome -eq "Skipped")

        try { $proc.WaitForExit() } catch {}
        # Async stream readers can throw after Kill() races them; capture
        # whatever was buffered before cancellation rather than letting the
        # exception bubble out and abort the install loop.
        try { $stdout = $stdoutTask.GetAwaiter().GetResult() } catch { $stdout = "" }
        try { $stderr = $stderrTask.GetAwaiter().GetResult() } catch { $stderr = "" }
        $exitCode = if ($cancelled -or $skipped) { -1 } else { $proc.ExitCode }
    } catch {
        $stderr = $_.Exception.Message
        $exitCode = -1
    } finally {
        if ($null -ne $proc) {
            try { $proc.Dispose() } catch {}
        }
    }

    Set-Content -Path $stdoutPath -Value $stdout -Encoding UTF8
    Set-Content -Path $stderrPath -Value $stderr -Encoding UTF8

    $signal = 'None'
    $status = Get-WinGetOperationStatus -ExitCode ([int]$exitCode) -StdOut $stdout -StdErr $stderr -Cancelled $cancelled -Signal ([ref]$signal) -Skipped $skipped
    $exitCodeInfo = Get-WinGetExitCodeInfo -ExitCode ([int]$exitCode)
    $detail = if ($skipped) { "Skipped while it was still running. Retry failed runs it again." } elseif ($null -ne $exitCodeInfo) { [string]$exitCodeInfo.Detail } else { "" }
    $result = [ordered]@{
        TimestampUtc      = (Get-Date).ToUniversalTime().ToString("o")
        Action            = $Action
        PackageName       = $PackageName
        PackageId         = $PackageId
        SourceName        = $SourceName
        InstallOptions    = $options
        InstallOptionsSummary = ConvertTo-WingetterInstallOptionsSummary -InstallOptions $options
        Command           = "winget " + (Join-ProcessArguments -Arguments $arguments)
        ExitCode          = $exitCode
        ExitCodeMeaning   = if ($null -ne $exitCodeInfo) { [string]$exitCodeInfo.Meaning } else { $null }
        ExitCodeClass     = if ($null -ne $exitCodeInfo) { [string]$exitCodeInfo.Class } else { "" }
        Detail            = $detail
        Status            = $status
        StatusSignal      = $signal
        Retryable         = Test-WinGetResultRetryable -Status $status -ExitCode ([int]$exitCode)
        Cancelled         = $cancelled
        Skipped           = $skipped
        StdOutPath        = $stdoutPath
        StdErrPath        = $stderrPath
        StdOutExcerpt     = Get-TextExcerpt -Text $stdout
        StdErrExcerpt     = Get-TextExcerpt -Text $stderr
        RunLogDir         = $RunLogDir
        WinGetLogDir      = Get-WinGetLogDirectory
        ResultPath        = $resultPath
    }
    $result | ConvertTo-Json -Depth 8 | Set-Content -Path $resultPath -Encoding UTF8

    return [PSCustomObject]$result
}

function Get-WinGetShowField {
    param([string]$Text, [string]$Label)
    $pattern = "(?im)^\s*$([regex]::Escape($Label)):\s*(?<value>.+?)\s*$"
    $match = [regex]::Match($Text, $pattern)
    if ($match.Success) { return $match.Groups["value"].Value.Trim() }
    return ""
}

function Get-WingetterPackageRiskWarnings {
    param(
        [string]$ShowText,
        [object]$CatalogEntry = $null
    )

    $warnings = [System.Collections.ArrayList]::new()
    if ([string]::IsNullOrWhiteSpace($ShowText) -and $null -eq $CatalogEntry) { return [object[]]$warnings.ToArray() }

    if (![string]::IsNullOrWhiteSpace($ShowText)) {
        if ($ShowText -match '(?im)^\s*Installer SHA256:\s*$' -or $ShowText -match '(?i)no\s*hash|hash\s*missing|SHA256:\s*$') {
            [void]$warnings.Add([PSCustomObject][ordered]@{
                Severity = "Warning"
                Code     = "MISSING_HASH"
                Message  = "Installer hash is not published. The package cannot be verified at install time."
            })
        }
        if ($ShowText -match '(?i)potentially\s*unwanted|PUA|unwanted\s*application|unwanted\s*software') {
            [void]$warnings.Add([PSCustomObject][ordered]@{
                Severity = "Critical"
                Code     = "PUA_WARNING"
                Message  = "This package has been flagged as a potentially unwanted application."
            })
        }
        if ($ShowText -match '(?i)deprecated|end.of.life|EOL|no\s*longer\s*maintained') {
            [void]$warnings.Add([PSCustomObject][ordered]@{
                Severity = "Info"
                Code     = "DEPRECATED"
                Message  = "This package may be deprecated or no longer maintained."
            })
        }

        $license = Get-WinGetShowField -Text $ShowText -Label "License"
        if ([string]::IsNullOrWhiteSpace($license)) {
            [void]$warnings.Add([PSCustomObject][ordered]@{
                Severity = "Info"
                Code     = "NO_LICENSE"
                Message  = "No license information is published for this package."
            })
        }

        $installerUrl = Get-WinGetShowField -Text $ShowText -Label "Installer Url"
        if (![string]::IsNullOrWhiteSpace($installerUrl) -and $installerUrl -match '^http://') {
            [void]$warnings.Add([PSCustomObject][ordered]@{
                Severity = "Warning"
                Code     = "HTTP_INSTALLER"
                Message  = "Installer URL uses HTTP instead of HTTPS."
            })
        }
    }

    if ($null -ne $CatalogEntry) {
        $riskNotes = if ($CatalogEntry.PSObject.Properties["riskNotes"]) { $CatalogEntry.riskNotes } else { $null }
        if ($riskNotes) {
            foreach ($note in @($riskNotes)) {
                [void]$warnings.Add([PSCustomObject][ordered]@{
                    Severity = if ($note.PSObject.Properties["severity"]) { [string]$note.severity } else { "Info" }
                    Code     = if ($note.PSObject.Properties["code"]) { [string]$note.code } else { "CATALOG_NOTE" }
                    Message  = if ($note.PSObject.Properties["message"]) { [string]$note.message } else { [string]$note }
                })
            }
        }
    }

    return [object[]]$warnings.ToArray()
}

function Find-WinGetPackageIdColumn {
    param([string]$Line, [string]$PackageId)
    # Return the column index where $PackageId appears as a whitespace-delimited
    # token, or -1 if no such occurrence exists. WinGet's tabular output places
    # the Id column AFTER the Name column, so when a package id is a substring
    # of another row's name (e.g., "Test" inside "Other Test"), the real Id
    # column is the RIGHTMOST word-boundary occurrence; preferring the last
    # match instead of the first one keeps the parser correct on those rows.
    if ([string]::IsNullOrEmpty($Line) -or [string]::IsNullOrEmpty($PackageId)) { return -1 }
    $result = -1
    $startIndex = 0
    while ($startIndex -lt $Line.Length) {
        $found = $Line.IndexOf($PackageId, $startIndex, [System.StringComparison]::OrdinalIgnoreCase)
        if ($found -lt 0) { break }
        $before = if ($found -eq 0) { ' ' } else { $Line[$found - 1] }
        $afterPos = $found + $PackageId.Length
        $after = if ($afterPos -ge $Line.Length) { ' ' } else { $Line[$afterPos] }
        if ([char]::IsWhiteSpace([char]$before) -and ([char]::IsWhiteSpace([char]$after) -or $afterPos -eq $Line.Length)) {
            $result = $found
        }
        $startIndex = $found + 1
    }
    return $result
}

function Get-WinGetInstalledVersion {
    param(
        [string]$PackageId,
        [string]$SourceName = ""
    )

    $arguments = @("list", "--id", $PackageId, "--exact", "--disable-interactivity")
    if (![string]::IsNullOrWhiteSpace($SourceName)) {
        $arguments += "--source"
        $arguments += $SourceName
    }
    $capture = Invoke-WinGetCapture -Arguments $arguments -TimeoutSeconds 15
    if ($capture.ExitCode -ne 0 -or [string]::IsNullOrWhiteSpace($capture.StdOut)) { return "" }
    return ConvertFrom-WinGetInstalledVersionOutput -Output $capture.StdOut -PackageId $PackageId
}

function ConvertFrom-WinGetInstalledVersionOutput {
    # The Version column of the row for $PackageId in `winget list` output.
    param(
        [string]$Output,
        [string]$PackageId
    )

    foreach ($line in ($Output -split "`r?`n")) {
        # Skip separator rows so a package id that happens to contain only
        # hyphens (impossible in practice, but cheap to guard) cannot pick up
        # the dashed separator that follows the header row.
        if ($line -match '^\s*-+\s*$') { continue }
        $index = Find-WinGetPackageIdColumn -Line $line -PackageId $PackageId
        if ($index -ge 0) {
            $afterId = $line.Substring($index + $PackageId.Length).Trim()
            if ($afterId) {
                $parts = $afterId -split '\s+'
                if ($parts.Count -gt 0 -and $parts[0] -notmatch '^-+$') { return $parts[0] }
            }
        }
    }

    return ""
}

# Some packages "upgrade" on every run: the new version installs beside the old
# one, or the installer exits 0 without changing anything. The worker reads the
# installed version once after an upgrade that exited 0, and a version that
# didn't move is flagged instead of shown as a plain success.
$Script:WinGetVersionUnchangedStatus = "SUCCESS (version unchanged)"

function Set-WingetterUpgradeVersionCheck {
    param(
        [object]$Result,
        [string]$VersionBefore,
        [string]$VersionAfter
    )

    $Result | Add-Member -MemberType NoteProperty -Name VersionBefore -Value $VersionBefore -Force
    $Result | Add-Member -MemberType NoteProperty -Name VersionAfter -Value $VersionAfter -Force
    if ([string]$Result.Status -eq "SUCCESS" -and
        ![string]::IsNullOrWhiteSpace($VersionBefore) -and
        ![string]::IsNullOrWhiteSpace($VersionAfter) -and
        $VersionBefore.Trim() -eq $VersionAfter.Trim()) {
        $Result.Status = $Script:WinGetVersionUnchangedStatus
        $Result | Add-Member -MemberType NoteProperty -Name Detail -Value "WinGet reported success but still lists $($VersionAfter.Trim()). This app may install side by side." -Force
    }
    return $Result
}

function Get-WingetterInstalledCachePath {
    $root = Join-Path $env:APPDATA "Wingetter"
    if (!(Test-Path $root)) { New-Item -ItemType Directory -Path $root -Force | Out-Null }
    return (Join-Path $root "installed-cache.json")
}

function New-WinGetListArguments {
    param(
        [string]$SourceName = "",
        [string]$WinGetVersion = ""
    )

    $arguments = @("list", "--disable-interactivity")
    if (![string]::IsNullOrWhiteSpace($SourceName)) {
        $arguments += "--source"
        $arguments += $SourceName
    }
    if (Test-WinGetCleanOutputSupported -VersionText $WinGetVersion) {
        $arguments += "--sort"
        $arguments += "name"
        $arguments += "--ascending"
    }
    return Add-WinGetCleanOutputArguments -Arguments $arguments -WinGetVersion $WinGetVersion
}

function ConvertFrom-WinGetPackageObject {
    param(
        [object]$Package,
        [string]$ScannedAtUtc,
        [string]$DetectionMethod = "Microsoft.WinGet.Client"
    )

    $availableVersions = @()
    $availableProperty = $Package.PSObject.Properties["AvailableVersions"]
    if ($availableProperty -and $availableProperty.Value) {
        $availableVersions = @($availableProperty.Value | ForEach-Object { [string]$_ })
    }

    $installedVersion = [string]$Package.InstalledVersion
    $availableVersion = ""
    $updateProperty = $Package.PSObject.Properties["IsUpdateAvailable"]
    $isUpdateAvailable = ($updateProperty -and [bool]$updateProperty.Value)
    if ($isUpdateAvailable -and $availableVersions.Count -gt 0) {
        $availableVersion = @($availableVersions | Where-Object { $_ -and $_ -ne $installedVersion } | Select-Object -First 1)
        if (!$availableVersion) { $availableVersion = $availableVersions[0] }
    }

    $scope = ""
    $scopeProperty = $Package.PSObject.Properties["Scope"]
    if ($scopeProperty -and $scopeProperty.Value) { $scope = [string]$scopeProperty.Value }

    [PSCustomObject]@{
        PackageId        = [string]$Package.Id
        Name             = [string]$Package.Name
        InstalledVersion = $installedVersion
        AvailableVersion = [string]$availableVersion
        Source           = [string]$Package.Source
        Scope            = $scope
        IsUpdateAvailable = [bool]$isUpdateAvailable
        DetectionMethod  = $DetectionMethod
        ScannedAtUtc     = $ScannedAtUtc
    }
}

function ConvertFrom-WinGetListText {
    param(
        [string]$Text,
        [string[]]$PackageIds,
        [string]$ScannedAtUtc
    )

    $records = @{}
    if ([string]::IsNullOrWhiteSpace($Text)) { return $records }

    # Each line is split into whitespace tokens once, and each token is one
    # lookup in a case-insensitive table of the IDs asked for. The table hands
    # back the caller's spelling, which is the record's key. A function call per
    # ID per line cost several seconds on a full catalog under PowerShell 5.1.
    $idTable = New-Object 'System.Collections.Generic.Dictionary[string,string]' ([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($requestedId in $PackageIds) {
        if (![string]::IsNullOrEmpty($requestedId)) { $idTable[$requestedId] = $requestedId }
    }
    if ($idTable.Count -eq 0) { return $records }

    $tokenPattern = New-Object System.Text.RegularExpressions.Regex '\S+'
    foreach ($line in ($Text -split "`r?`n")) {
        $tokens = $tokenPattern.Matches($line)
        # A row needs an ID and a version after it. The dashed separator is one token.
        $tokenCount = $tokens.Count
        if ($tokenCount -lt 2) { continue }

        # More than one requested ID can sit on a row as a whole token: a short
        # ID inside the Name column and the real one in the Id column. The
        # LONGEST ID not yet recorded wins, and of two equally long ones the
        # rightmost, because the Id column is to the right of Name.
        $packageId = $null
        $idToken = -1
        for ($tokenIndex = 0; $tokenIndex -lt $tokenCount; $tokenIndex++) {
            $candidate = $null
            if (-not $idTable.TryGetValue($tokens[$tokenIndex].Value, [ref]$candidate)) { continue }
            if ($records.ContainsKey($candidate)) { continue }
            if ($null -eq $packageId -or $candidate.Length -ge $packageId.Length) {
                $packageId = $candidate
                $idToken = $tokenIndex
            }
        }
        if ($null -eq $packageId) { continue }

        $partCount = $tokenCount - $idToken - 1
        if ($partCount -lt 1) { continue }
        $installedVersion = [string]$tokens[$idToken + 1].Value
        if ($installedVersion -match '^-+$') { continue }

        $name = $line.Substring(0, $tokens[$idToken].Index).Trim()
        $source = ""
        $availableVersion = ""
        if ($partCount -ge 2) {
            $source = [string]$tokens[$tokenCount - 1].Value
            if ($partCount -ge 3) { $availableVersion = [string]$tokens[$idToken + 2].Value }
        }

        $records[$packageId] = [PSCustomObject]@{
            PackageId        = $packageId
            Name             = $name
            InstalledVersion = $installedVersion
            AvailableVersion = $availableVersion
            Source           = $source
            Scope            = ""
            IsUpdateAvailable = -not [string]::IsNullOrWhiteSpace($availableVersion)
            DetectionMethod  = "winget list"
            ScannedAtUtc     = $ScannedAtUtc
        }
    }

    return $records
}

function Read-WingetterInstalledCache {
    # The last installed scan written to installed-cache.json, or $null when
    # there is none or it can't be read. Packages is a hashtable keyed by ID.
    param([string]$Path = "")

    if ([string]::IsNullOrWhiteSpace($Path)) { $Path = Get-WingetterInstalledCachePath }
    if (!(Test-Path -LiteralPath $Path)) { return $null }
    try {
        $cache = Get-Content -LiteralPath $Path -Raw -ErrorAction Stop | ConvertFrom-Json
        $packages = @{}
        foreach ($package in @($cache.packages)) {
            if ($null -eq $package -or [string]::IsNullOrWhiteSpace([string]$package.PackageId)) { continue }
            $packages[[string]$package.PackageId] = $package
        }
        # PowerShell 7 hands an ISO timestamp back as a DateTime; 5.1 keeps the text.
        $scannedAt = $cache.scannedAtUtc
        $scannedAtText = if ($scannedAt -is [DateTime]) { $scannedAt.ToUniversalTime().ToString("o") } else { [string]$scannedAt }
        return [PSCustomObject]@{
            ScannedAtUtc    = $scannedAtText
            DetectionMethod = [string]$cache.detectionMethod
            SourceName      = [string]$cache.sourceName
            Packages        = $packages
        }
    } catch {
        return $null
    }
}

function Get-WinGetInstalledCatalogPackages {
    # Result fields: Failed and Error say the scan itself failed (an exception,
    # a timeout, a non-zero `winget list` exit or no package table in its
    # output). FallbackReason only says why Microsoft.WinGet.Client wasn't used;
    # falling back to `winget list` is normal and not a failure. After a failed
    # scan Packages holds the last good scan's records, IsStale is set and
    # CacheScannedAtUtc says when that scan ran.
    param(
        [string[]]$PackageIds,
        [string]$SourceName = "",
        # For tests: a canned `winget list` capture, a switch that skips the
        # Microsoft.WinGet.Client attempt, and a cache file to use.
        [object]$ListCapture = $null,
        [switch]$SkipClientModule,
        [string]$CachePath = ""
    )

    $scannedAtUtc = (Get-Date).ToUniversalTime().ToString("o")
    $packageIdSet = @{}
    foreach ($id in $PackageIds) { $packageIdSet[$id] = $true }

    $records = @{}
    $method = "Microsoft.WinGet.Client"
    $fallbackReason = ""
    $failure = ""

    $useListCommand = [bool]$SkipClientModule
    if (-not $useListCommand) {
        try {
            Import-Module Microsoft.WinGet.Client -Force -ErrorAction Stop
            foreach ($package in @(Get-WinGetPackage -ErrorAction Stop)) {
                $id = [string]$package.Id
                if ($packageIdSet.ContainsKey($id)) {
                    $records[$id] = ConvertFrom-WinGetPackageObject -Package $package -ScannedAtUtc $scannedAtUtc -DetectionMethod $method
                }
            }
        } catch {
            $useListCommand = $true
            $fallbackReason = $_.Exception.Message
            $records = @{}
        }
    }

    if ($useListCommand) {
        $method = "winget list"
        try {
            $capture = $ListCapture
            if ($null -eq $capture) {
                $listSource = if ([string]::IsNullOrWhiteSpace($SourceName)) { "winget" } else { $SourceName }
                $capture = Invoke-WinGetCapture -Arguments (New-WinGetListArguments -SourceName $listSource) -TimeoutSeconds 45
            }
            $listText = "$($capture.StdOut)`n$($capture.StdErr)"
            $listExitCode = [int]$capture.ExitCode
            if ($capture.PSObject.Properties["TimedOut"] -and [bool]$capture.TimedOut) {
                $failure = "winget list timed out."
            } elseif ($listExitCode -eq -1978335212) {
                # NO_APPLICATIONS_FOUND: nothing from this source is installed. A real answer, with no rows.
                $records = @{}
            } elseif ($listExitCode -ne 0) {
                $listMeaning = Get-WinGetExitCodeMeaning -ExitCode $listExitCode
                $failure = "winget list exited with code $listExitCode$(if ($listMeaning) { " ($listMeaning)" })."
                $listExcerpt = Get-TextExcerpt -Text $listText -MaxLength 300
                if ($listExcerpt) { $failure = "$failure $listExcerpt" }
            } elseif ($listText -notmatch '(?m)^\s*-{3,}\s*$') {
                $failure = "winget list printed no package table."
            } else {
                $records = ConvertFrom-WinGetListText -Text $listText -PackageIds $PackageIds -ScannedAtUtc $scannedAtUtc
            }
        } catch {
            $failure = $_.Exception.Message
        }
    }

    if ([string]::IsNullOrWhiteSpace($CachePath)) { $CachePath = Get-WingetterInstalledCachePath }
    $previous = Read-WingetterInstalledCache -Path $CachePath
    $isStale = $false
    $cacheScannedAtUtc = ""
    try {
        if (!$failure) {
            # A scan answers only for the IDs it was asked about. Records for
            # other IDs (a post-run scan asks for a few) stay as they were.
            $merged = @{}
            if ($null -ne $previous) {
                foreach ($cached in @($previous.Packages.Values)) {
                    if (-not $packageIdSet.ContainsKey([string]$cached.PackageId)) { $merged[[string]$cached.PackageId] = $cached }
                }
            }
            foreach ($record in @($records.Values)) { $merged[[string]$record.PackageId] = $record }
            $cacheData = [ordered]@{
                scannedAtUtc    = $scannedAtUtc
                detectionMethod = $method
                sourceName      = $SourceName
                error           = ""
                packages        = @($merged.Values)
            }
        } elseif ($null -ne $previous -and $previous.Packages.Count -gt 0) {
            # Keep the last good scan and note the failure beside it.
            $cacheData = [ordered]@{
                scannedAtUtc      = $previous.ScannedAtUtc
                detectionMethod   = $previous.DetectionMethod
                sourceName        = $previous.SourceName
                error             = ""
                lastError         = $failure
                lastFailedScanUtc = $scannedAtUtc
                packages          = @($previous.Packages.Values)
            }
            $isStale = $true
            $cacheScannedAtUtc = [string]$previous.ScannedAtUtc
            $records = @{}
            foreach ($cached in @($previous.Packages.Values)) {
                if ($packageIdSet.ContainsKey([string]$cached.PackageId)) { $records[[string]$cached.PackageId] = $cached }
            }
        } else {
            $cacheData = [ordered]@{
                scannedAtUtc      = $scannedAtUtc
                detectionMethod   = $method
                sourceName        = $SourceName
                error             = $failure
                lastError         = $failure
                lastFailedScanUtc = $scannedAtUtc
                packages          = @()
            }
        }
        Set-WingetterFileAtomic -Path $CachePath -Content (ConvertTo-Json -InputObject $cacheData -Depth 8) -Encoding UTF8
    } catch {
        Write-Warning "Failed to persist installed-cache.json: $($_.Exception.Message)"
    }

    [PSCustomObject]@{
        Packages          = $records
        ScannedAtUtc      = $scannedAtUtc
        DetectionMethod   = $method
        Failed            = ![string]::IsNullOrWhiteSpace($failure)
        Error             = $failure
        FallbackReason    = $fallbackReason
        IsStale           = $isStale
        CacheScannedAtUtc = $cacheScannedAtUtc
        CachePath         = $CachePath
    }
}

function Get-WinGetPinTypeFromColumnValue {
    param([string]$Value)
    # The WinGet CLI emits non-localized pin-type tokens in the "Pin type" column
    # (winget-cli source: Pinning::PinType ToString). Compare on the token directly
    # so localization of surrounding prose ("There is a pinned package...") cannot
    # mis-classify the pin.
    $token = ($Value -as [string]).Trim()
    if ([string]::IsNullOrWhiteSpace($token)) { return "" }
    switch -Regex ($token) {
        '^(?i)Blocking$'         { return "Blocking" }
        '^(?i)Gating$'           { return "Gating" }
        '^(?i)PinnedByManifest$' { return "PinnedByManifest" }
        '^(?i)Pinning$'          { return "Pinned" }
        '^(?i)Pinned$'           { return "Pinned" }
        default                  { return "" }
    }
}

function Get-WinGetPinRowFromText {
    param(
        [string]$Text,
        [string]$PackageId
    )
    if ([string]::IsNullOrWhiteSpace($Text)) { return $null }
    foreach ($line in ($Text -split "`r?`n")) {
        if ($line -match '^\s*-+\s*$') { continue }
        $index = Find-WinGetPackageIdColumn -Line $line -PackageId $PackageId
        if ($index -lt 0) { continue }
        $afterId = $line.Substring($index + $PackageId.Length).Trim()
        if ([string]::IsNullOrWhiteSpace($afterId)) { continue }
        $parts = @($afterId -split '\s+' | Where-Object { $_ -and $_ -notmatch '^-+$' })
        if ($parts.Count -lt 1) { continue }
        $pinTypeToken = $parts[$parts.Count - 1]
        return [PSCustomObject]@{
            Line         = $line
            PinTypeToken = [string]$pinTypeToken
            VersionToken = if ($parts.Count -ge 2) { [string]$parts[$parts.Count - 2] } else { "" }
        }
    }
    return $null
}

function Get-WinGetPinStatusFromText {
    param(
        [string]$Text,
        [string]$PackageId,
        [int]$ExitCode = 0,
        [bool]$TimedOut = $false
    )

    $combined = if ($null -eq $Text) { "" } else { $Text }
    $row = Get-WinGetPinRowFromText -Text $combined -PackageId $PackageId
    $isPinned = ($ExitCode -eq 0 -and $null -ne $row)
    $pinType = "None"
    $summary = "Not pinned"
    $signal = "None"

    if ($TimedOut) {
        $summary = "Pin lookup timed out"
        $signal = "Timeout"
    } elseif ($ExitCode -ne 0 -and -not $isPinned) {
        $summary = "Pin lookup failed"
        $failureDetail = Get-WinGetFailureDetail -ExitCode $ExitCode -Text $combined
        if ($failureDetail) { $summary = "Pin lookup failed. $failureDetail" }
        $signal = "ExitCode"
    } elseif ($isPinned) {
        $columnPinType = Get-WinGetPinTypeFromColumnValue -Value $row.PinTypeToken
        if ($columnPinType) {
            $pinType = $columnPinType
            $signal = "Column"
        } elseif ($combined -match "(?i)\bblocking\b") {
            $pinType = "Blocking"
            $signal = "Text"
        } elseif ($combined -match "(?i)\bgating\b") {
            $pinType = "Gating"
            $signal = "Text"
        } else {
            $pinType = "Pinned"
            $signal = "Text"
        }
        $summary = switch ($pinType) {
            "Blocking"          { "Blocking pin" }
            "Gating"            { "Version-gated pin" }
            "PinnedByManifest"  { "Manifest-pinned" }
            default             { "Pinned" }
        }
    }

    [PSCustomObject]@{
        PackageId = $PackageId
        IsPinned  = [bool]$isPinned
        PinType   = $pinType
        Summary   = $summary
        ExitCode  = $ExitCode
        Signal    = $signal
        Raw       = $combined
    }
}

function Get-WinGetFailureDetail {
    # What to tell the user about a failed winget call: the exit-code table's
    # detail, or the Store certificate text when winget printed that error
    # ("0x8a15005e : The server certificate did not match...") without
    # returning its code.
    param(
        [int]$ExitCode,
        [string]$Text = ""
    )

    $info = Get-WinGetExitCodeInfo -ExitCode $ExitCode
    if ($null -ne $info -and ![string]::IsNullOrWhiteSpace([string]$info.Detail)) { return [string]$info.Detail }
    if ($Text -match '(?i)0x8a15005e') {
        $storeInfo = Get-WinGetExitCodeInfo -ExitCode (0x8A15005E)
        if ($null -ne $storeInfo) { return [string]$storeInfo.Detail }
    }
    return ""
}

function New-WinGetPinArguments {
    # Arguments for one "winget pin" call. A pin command with no --source
    # searches every source, the Microsoft Store included, and fails there on a
    # PC whose App Installer is too old for the Store's certificate
    # (0x8A15005E). Naming the package's source keeps the Store out of it.
    param(
        [ValidateSet("Pin", "Block", "PinInstalled", "Remove", "List")]
        [string]$Operation,
        [string]$PackageId,
        [string]$SourceName = ""
    )

    switch ($Operation) {
        "List" {
            $arguments = @("pin", "list", "--id", $PackageId, "--exact", "--disable-interactivity")
        }
        "Remove" {
            $arguments = @("pin", "remove", "--id", $PackageId, "--exact", "--disable-interactivity")
        }
        "Block" {
            $arguments = @("pin", "add", "--id", $PackageId, "--exact", "--blocking", "--force", "--accept-source-agreements", "--disable-interactivity")
        }
        "PinInstalled" {
            $arguments = @("pin", "add", "--id", $PackageId, "--exact", "--installed", "--force", "--accept-source-agreements", "--disable-interactivity")
        }
        default {
            $arguments = @("pin", "add", "--id", $PackageId, "--exact", "--force", "--accept-source-agreements", "--disable-interactivity")
        }
    }
    if (![string]::IsNullOrWhiteSpace($SourceName)) {
        $arguments += "--source"
        $arguments += $SourceName
    }
    return [string[]]$arguments
}

function Get-WinGetPinStatus {
    param(
        [string]$PackageId,
        [string]$SourceName = ""
    )

    $arguments = Add-WinGetCleanOutputArguments -Arguments (New-WinGetPinArguments -Operation "List" -PackageId $PackageId -SourceName $SourceName)
    $capture = Invoke-WinGetCapture -Arguments $arguments -TimeoutSeconds 20
    $combined = "$($capture.StdOut)`n$($capture.StdErr)"
    return Get-WinGetPinStatusFromText -Text $combined -PackageId $PackageId -ExitCode $capture.ExitCode -TimedOut ([bool]$capture.TimedOut)
}

function Invoke-WinGetPinOperation {
    param(
        [string]$PackageId,
        [ValidateSet("Pin", "Block", "PinInstalled", "Remove")]
        [string]$Operation,
        [string]$SourceName = ""
    )

    $arguments = New-WinGetPinArguments -Operation $Operation -PackageId $PackageId -SourceName $SourceName
    $arguments = Add-WinGetCleanOutputArguments -Arguments $arguments
    $capture = Invoke-WinGetCapture -Arguments $arguments -TimeoutSeconds 60
    $combined = "$($capture.StdOut)`n$($capture.StdErr)".Trim()
    $succeeded = ($capture.ExitCode -eq 0 -and -not $capture.TimedOut)
    [PSCustomObject]@{
        PackageId = $PackageId
        Operation = $Operation
        Command   = "winget " + (Join-ProcessArguments -Arguments $arguments)
        ExitCode  = $capture.ExitCode
        Success   = $succeeded
        TimedOut  = [bool]$capture.TimedOut
        Output    = Get-TextExcerpt -Text $combined -MaxLength 600
        Detail    = if ($succeeded) { "" } else { Get-WinGetFailureDetail -ExitCode ([int]$capture.ExitCode) -Text $combined }
    }
}

function Get-WinGetPackageDetails {
    param(
        [string]$PackageId,
        [string]$SourceName = ""
    )

    $arguments = @("show", "--id", $PackageId, "--exact", "--disable-interactivity", "--accept-source-agreements")
    if (![string]::IsNullOrWhiteSpace($SourceName)) {
        $arguments += "--source"
        $arguments += $SourceName
    }
    $arguments = Add-WinGetCleanOutputArguments -Arguments $arguments
    $arguments = Add-WinGetParseLocaleArguments -Arguments $arguments
    $capture = Invoke-WinGetCapture -Arguments $arguments -TimeoutSeconds 20
    $combined = "$($capture.StdOut)`n$($capture.StdErr)"
    $warnings = [System.Collections.ArrayList]::new()
    if ($capture.TimedOut) { [void]$warnings.Add("winget show timed out.") }
    if ($capture.ExitCode -ne 0) { [void]$warnings.Add("winget show exited with code $($capture.ExitCode).") }

    $publisher = Get-WinGetShowField -Text $combined -Label "Publisher"
    $source = Get-WinGetShowField -Text $combined -Label "Source"
    if (!$source) { $source = "winget" }
    $installerType = Get-WinGetShowField -Text $combined -Label "Installer Type"
    $installerUrl = Get-WinGetShowField -Text $combined -Label "Installer Url"
    if (!$installerUrl) { $installerUrl = Get-WinGetShowField -Text $combined -Label "Installer URL" }
    $sha256 = Get-WinGetShowField -Text $combined -Label "Installer SHA256"
    $homepage = Get-WinGetShowField -Text $combined -Label "Homepage"
    $version = Get-WinGetShowField -Text $combined -Label "Version"
    $installedVersion = Get-WinGetInstalledVersion -PackageId $PackageId -SourceName $SourceName

    foreach ($required in @(
        @{ Name = "publisher"; Value = $publisher },
        @{ Name = "installer type"; Value = $installerType },
        @{ Name = "installer URL"; Value = $installerUrl },
        @{ Name = "installer SHA256"; Value = $sha256 }
    )) {
        if ([string]::IsNullOrWhiteSpace($required.Value)) {
            [void]$warnings.Add("Missing $($required.Name) metadata.")
        }
    }

    [PSCustomObject]@{
        PackageId        = $PackageId
        SourceName       = $SourceName
        Publisher        = $publisher
        Source           = $source
        LatestVersion    = $version
        InstalledVersion = $installedVersion
        InstallerType    = $installerType
        InstallerUrl     = $installerUrl
        InstallerSha256  = $sha256
        Homepage         = $homepage
        Warnings         = [string[]]$warnings.ToArray([string])
        ExitCode         = $capture.ExitCode
    }
}

# Installers and upgrades often put a shortcut back on the desktop, and winget
# has no switch to stop it. With the run option on, the worker lists the .lnk
# files on both desktops before the run and removes, afterwards, only the new
# ones that point at something the run wrote.
function Get-WingetterDesktopFolders {
    $folders = [System.Collections.Generic.List[string]]::new()
    foreach ($special in @("DesktopDirectory", "CommonDesktopDirectory")) {
        $path = [Environment]::GetFolderPath($special)
        if (![string]::IsNullOrWhiteSpace($path) -and (Test-Path -LiteralPath $path -PathType Container) -and !$folders.Contains($path)) {
            $folders.Add($path)
        }
    }
    return [string[]]$folders.ToArray()
}

function Get-WingetterDesktopShortcutSnapshot {
    param([string[]]$Folders)

    $snapshot = @{}
    foreach ($folder in @($Folders)) {
        if ([string]::IsNullOrWhiteSpace($folder) -or !(Test-Path -LiteralPath $folder -PathType Container)) { continue }
        foreach ($file in @(Get-ChildItem -LiteralPath $folder -Filter "*.lnk" -File -Force -ErrorAction SilentlyContinue)) {
            $snapshot[$file.FullName.ToLowerInvariant()] = $true
        }
    }
    return $snapshot
}

function Get-WingetterShortcutTargetPath {
    param([string]$ShortcutPath)

    $shell = $null
    try {
        $shell = New-Object -ComObject WScript.Shell
        return [Environment]::ExpandEnvironmentVariables([string]$shell.CreateShortcut($ShortcutPath).TargetPath)
    } catch {
        return ""
    } finally {
        if ($null -ne $shell) { [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($shell) }
    }
}

function Test-WingetterPathWrittenSince {
    # True when the target file, or the folder it sits in, was created or
    # written at or after the time given. A new install creates the folder; an
    # upgrade rewrites the files.
    param(
        [string]$TargetPath,
        [datetime]$SinceUtc
    )

    if ([string]::IsNullOrWhiteSpace($TargetPath)) { return $false }
    $folder = $null
    if (Test-Path -LiteralPath $TargetPath -PathType Leaf) {
        $file = Get-Item -LiteralPath $TargetPath -Force -ErrorAction SilentlyContinue
        if ($file -and ($file.LastWriteTimeUtc -ge $SinceUtc -or $file.CreationTimeUtc -ge $SinceUtc)) { return $true }
        $folder = Split-Path -Parent $TargetPath
    } elseif (Test-Path -LiteralPath $TargetPath -PathType Container) {
        $folder = $TargetPath
    } else {
        return $false
    }
    $folderItem = Get-Item -LiteralPath $folder -Force -ErrorAction SilentlyContinue
    return [bool]($folderItem -and ($folderItem.LastWriteTimeUtc -ge $SinceUtc -or $folderItem.CreationTimeUtc -ge $SinceUtc))
}

function Remove-WingetterNewDesktopShortcuts {
    param(
        [hashtable]$Snapshot,
        [string[]]$Folders,
        [datetime]$SinceUtc,
        [string[]]$AdminFolders = @([Environment]::GetFolderPath("CommonDesktopDirectory"))
    )

    $results = [System.Collections.ArrayList]::new()
    if ($null -eq $Snapshot) { return @() }
    foreach ($folder in @($Folders)) {
        if ([string]::IsNullOrWhiteSpace($folder) -or !(Test-Path -LiteralPath $folder -PathType Container)) { continue }
        $needsAdmin = @($AdminFolders | Where-Object { ![string]::IsNullOrWhiteSpace($_) -and $_.TrimEnd('\') -ieq $folder.TrimEnd('\') }).Count -gt 0
        foreach ($file in @(Get-ChildItem -LiteralPath $folder -Filter "*.lnk" -File -Force -ErrorAction SilentlyContinue)) {
            if ($Snapshot.ContainsKey($file.FullName.ToLowerInvariant())) { continue }
            $target = Get-WingetterShortcutTargetPath -ShortcutPath $file.FullName
            $name = [System.IO.Path]::GetFileNameWithoutExtension($file.Name)
            if (!(Test-WingetterPathWrittenSince -TargetPath $target -SinceUtc $SinceUtc)) {
                $why = if ([string]::IsNullOrWhiteSpace($target)) { "Kept: Wingetter couldn't read where it points." } else { "Kept: it points to $target, which this run didn't change." }
                [void]$results.Add([PSCustomObject]@{ Name = $name; Path = $file.FullName; Target = $target; Status = "KEPT"; Detail = $why })
                continue
            }
            try {
                [System.IO.File]::Delete($file.FullName)
                [void]$results.Add([PSCustomObject]@{ Name = $name; Path = $file.FullName; Target = $target; Status = "REMOVED"; Detail = "Removed the new desktop shortcut to $target." })
            } catch [System.UnauthorizedAccessException] {
                $why = if ($needsAdmin) { "Not removed: deleting a shortcut on the shared desktop needs administrator rights." } else { "Not removed: Windows refused access to $($file.FullName)." }
                [void]$results.Add([PSCustomObject]@{ Name = $name; Path = $file.FullName; Target = $target; Status = "SKIPPED"; Detail = $why })
            } catch {
                [void]$results.Add([PSCustomObject]@{ Name = $name; Path = $file.FullName; Target = $target; Status = "SKIPPED"; Detail = "Not removed: $($_.Exception.Message)" })
            }
        }
    }
    return @($results.ToArray())
}
