param(
    [string]$SourceDir = (Join-Path $PSScriptRoot "..\src")
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$failures = New-Object System.Collections.Generic.List[string]

function Add-Failure {
    param([string]$Message)
    $script:failures.Add($Message)
}

foreach ($moduleName in @("Wingetter.Common.ps1", "Wingetter.WinGet.ps1")) {
    $modulePath = Join-Path $SourceDir $moduleName
    if (!(Test-Path $modulePath)) {
        Add-Failure "Missing source module '$moduleName'."
    } else {
        try {
            . (Resolve-Path $modulePath).Path
        } catch {
            Add-Failure "Could not import '$moduleName': $($_.Exception.Message)"
        }
    }
}

$sourcesModulePath = Join-Path $SourceDir "Wingetter.Sources.ps1"
if (!(Test-Path $sourcesModulePath)) {
    Add-Failure "Missing source module 'Wingetter.Sources.ps1'."
} else {
    try {
        . (Resolve-Path $sourcesModulePath).Path
    } catch {
        Add-Failure "Could not import 'Wingetter.Sources.ps1': $($_.Exception.Message)"
    }
}

if ($failures.Count -eq 0) {
    $commonText = Get-Content -Path (Join-Path $SourceDir "Wingetter.Common.ps1") -Raw
    $restoreMatch = [regex]::Match($commonText, '(?ms)function Restore-WingetterWindowBounds\s*\{(?<body>.*?)^\}')
    if (!$restoreMatch.Success) {
        Add-Failure "Could not locate Restore-WingetterWindowBounds for assembly-order validation."
    } else {
        $restoreBody = $restoreMatch.Groups["body"].Value
        $loadIndex = $restoreBody.IndexOf("Add-Type -AssemblyName System.Windows.Forms", [System.StringComparison]::Ordinal)
        $screenIndex = $restoreBody.IndexOf("[System.Windows.Forms.Screen]", [System.StringComparison]::Ordinal)
        if ($loadIndex -lt 0 -or $screenIndex -lt 0 -or $loadIndex -gt $screenIndex) {
            Add-Failure "Restore-WingetterWindowBounds must load System.Windows.Forms before using Screen."
        }
    }

    $joined = Join-ProcessArguments -Arguments @("install", "--id", "Example.Package", "--exact", "--custom", "value with spaces")
    if ($joined -ne 'install --id Example.Package --exact --custom "value with spaces"') {
        Add-Failure "Join-ProcessArguments produced unexpected output: $joined"
    }

    $psi = New-Object System.Diagnostics.ProcessStartInfo
    Set-ProcessArguments -ProcessStartInfo $psi -Arguments @("show", "--id", "Google.Chrome")
    $argumentListProperty = [System.Diagnostics.ProcessStartInfo].GetProperty("ArgumentList")
    if ($argumentListProperty) {
        if ($psi.ArgumentList.Count -ne 3 -or $psi.ArgumentList[2] -ne "Google.Chrome") {
            Add-Failure "Set-ProcessArguments did not populate ArgumentList as expected."
        }
    } elseif ($psi.Arguments -ne "show --id Google.Chrome") {
        Add-Failure "Set-ProcessArguments did not populate Arguments as expected."
    }

    $safeName = Get-SafeFileName -Value "Publisher.Package:Beta/Canary"
    if ($safeName -match '[:/\\]') {
        Add-Failure "Get-SafeFileName did not remove path separators: $safeName"
    }

    $excerpt = Get-TextExcerpt -Text ("a" * 1100) -MaxLength 100
    if ($excerpt.Length -ne 100) {
        Add-Failure "Get-TextExcerpt did not honor MaxLength."
    }

    $settingsPath = Join-Path ([System.IO.Path]::GetTempPath()) ("wingetter-settings-" + [System.Guid]::NewGuid().ToString("N") + ".json")
    try {
        $defaultSettings = Get-WingetterSettings -Path $settingsPath
        if ($defaultSettings.Schema -ne "Wingetter.Settings.v1" -or $defaultSettings.DownloadMissingIcons -or $defaultSettings.IconCacheTtlDays -ne 30) {
            Add-Failure "Default Wingetter settings should not fetch missing icons and should keep the 30-day icon cache."
        }
        $savedSettings = Set-WingetterDownloadMissingIcons -Enabled $true -Path $settingsPath
        $loadedSettings = Get-WingetterSettings -Path $settingsPath
        if (-not $savedSettings.DownloadMissingIcons -or -not $loadedSettings.DownloadMissingIcons) {
            Add-Failure "The fetch-missing-icons setting did not persist."
        }
        [void](Set-WingetterDownloadMissingIcons -Enabled $false -Path $settingsPath)
        if ((Get-WingetterSettings -Path $settingsPath).DownloadMissingIcons) {
            Add-Failure "The fetch-missing-icons setting did not persist when disabled."
        }
        # A settings file from before the icon pack, written with remote icons on,
        # must not turn the Google fetch back on.
        [System.IO.File]::WriteAllText($settingsPath, '{"Schema":"Wingetter.Settings.v1","PrivateIconMode":false}')
        if ((Get-WingetterSettings -Path $settingsPath).DownloadMissingIcons) {
            Add-Failure "An old settings file with PrivateIconMode=false turned the Google icon fetch on."
        }
    } finally {
        Remove-Item -Path $settingsPath -Force -ErrorAction SilentlyContinue
    }

    if ((Get-WinGetOperationStatus -ExitCode 0 -StdOut "Successfully installed" -StdErr "" -Cancelled $false) -ne "SUCCESS") {
        Add-Failure "Status classifier did not classify success."
    }
    if ((Get-WinGetOperationStatus -ExitCode 0 -StdOut "No available upgrade" -StdErr "" -Cancelled $false) -ne "UP TO DATE") {
        Add-Failure "Status classifier did not classify up-to-date output."
    }
    if ((Get-WinGetOperationStatus -ExitCode 1 -StdOut "No available upgrade" -StdErr "" -Cancelled $false) -ne "FAILED") {
        Add-Failure "A non-zero exit should stay FAILED even when the output has the up-to-date wording."
    }
    # A package that runs too long: the wait reports it once, ends nothing by
    # itself, and a skip ends that one process and comes back retryable.
    $standInInfo = New-Object System.Diagnostics.ProcessStartInfo
    $standInInfo.FileName = "ping.exe"
    $standInInfo.Arguments = "-n 60 127.0.0.1"
    $standInInfo.UseShellExecute = $false
    $standInInfo.CreateNoWindow = $true
    $standInInfo.RedirectStandardOutput = $true
    $standIn = [System.Diagnostics.Process]::Start($standInInfo)
    try {
        $waitState = @{ Reports = 0; SkipChecksAfterReport = 0 }
        $waitWatch = [System.Diagnostics.Stopwatch]::StartNew()
        $waitOutcome = Wait-WinGetOperationProcess -Process $standIn -LongRunningAfterSeconds 1 -PollMilliseconds 50 `
            -OnLongRunning { param($minutes) [void]$minutes; $waitState.Reports++ } `
            -ShouldSkip {
                # The user clicks Skip a moment after the offer appears.
                if ($waitState.Reports -gt 0) { $waitState.SkipChecksAfterReport++ }
                $waitState.SkipChecksAfterReport -ge 5
            }
        $waitWatch.Stop()
        [void]$standIn.WaitForExit(5000)
        if ($waitOutcome -ne "Skipped" -or $waitState.Reports -ne 1 -or -not $standIn.HasExited) {
            Add-Failure "A skipped long-running process should report once and end; got outcome '$waitOutcome', reports $($waitState.Reports), exited $($standIn.HasExited)."
        }
        if ($waitWatch.Elapsed.TotalSeconds -lt 1) {
            Add-Failure "The wait ended a process after $([math]::Round($waitWatch.Elapsed.TotalSeconds, 2)) s, before the long-running limit and before any skip."
        }
    } finally {
        if (-not $standIn.HasExited) { try { $standIn.Kill() } catch {} }
        $standIn.Dispose()
    }
    if ((Get-WinGetOperationStatus -ExitCode -1 -StdOut "" -StdErr "" -Cancelled $false -Skipped $true) -ne "SKIPPED" -or -not (Test-WinGetResultRetryable -Status "SKIPPED" -ExitCode -1)) {
        Add-Failure "A skipped package should be recorded as SKIPPED and stay retryable."
    }

    if ((Get-WinGetOperationStatus -ExitCode -1 -StdOut "" -StdErr "" -Cancelled $true) -ne "CANCELLED") {
        Add-Failure "Status classifier did not classify cancellation."
    }
    if ((Get-WinGetOperationStatus -ExitCode 42 -StdOut "" -StdErr "boom" -Cancelled $false) -ne "FAILED") {
        Add-Failure "Status classifier did not classify failure."
    }

    # R-020: classification signal should report whether the verdict came from the
    # exit code, the English-text fallback, the cancel flag, or nothing.
    $signal = 'None'
    [void](Get-WinGetOperationStatus -ExitCode 0 -StdOut "Successfully installed" -StdErr "" -Cancelled $false -Signal ([ref]$signal))
    if ($signal -ne 'ExitCode') { Add-Failure "Status classifier signal should be ExitCode for plain success, got '$signal'." }
    $signal = 'None'
    [void](Get-WinGetOperationStatus -ExitCode 0 -StdOut "No available upgrade" -StdErr "" -Cancelled $false -Signal ([ref]$signal))
    if ($signal -ne 'Text') { Add-Failure "Status classifier signal should be Text when only English-text matches, got '$signal'." }
    $signal = 'None'
    [void](Get-WinGetOperationStatus -ExitCode -1 -StdOut "" -StdErr "" -Cancelled $true -Signal ([ref]$signal))
    if ($signal -ne 'Cancelled') { Add-Failure "Status classifier signal should be Cancelled when cancellation flag is set, got '$signal'." }

    # R-020: documented WinGet exit codes classify on the code alone, with no
    # English text in stdout/stderr, even when the user's WinGet is localized.
    # Signed values and names are from winget-cli's returnCodes.md; 3010 and 1641
    # are the Windows Installer restart codes. Columns: code, status, meaning,
    # retryable.
    $restartStatus = "SUCCESS (restart needed)"
    $exitCodeCases = @(
        @(-1978335189, "UP TO DATE", "UPDATE_NOT_APPLICABLE", $false),
        @(-1978335135, "UP TO DATE", "PACKAGE_ALREADY_INSTALLED", $false),
        @(-1978334967, $restartStatus, "INSTALL_REBOOT_REQUIRED_TO_FINISH", $false),
        @(-1978334965, $restartStatus, "INSTALL_REBOOT_INITIATED", $false),
        @(3010, $restartStatus, "ERROR_SUCCESS_REBOOT_REQUIRED", $false),
        @(1641, $restartStatus, "ERROR_SUCCESS_REBOOT_INITIATED", $false),
        @(-1978335212, "FAILED", "NO_APPLICATIONS_FOUND", $false),
        @(-1978335190, "FAILED", "INVALID_MANIFEST", $false),
        @(-1978335107, "FAILED", "ADMIN_CONTEXT_ACTION_PROHIBITED", $false),
        @(-1978334961, "FAILED", "INSTALL_BLOCKED_BY_POLICY", $false),
        @(-1978334975, "FAILED", "INSTALL_PACKAGE_IN_USE", $true),
        @(-1978334973, "FAILED", "INSTALL_FILE_IN_USE", $true),
        @(-1978334959, "FAILED", "INSTALL_PACKAGE_IN_USE_BY_APPLICATION", $true),
        @(-1978334974, "FAILED", "INSTALL_INSTALL_IN_PROGRESS", $true),
        @(-1978334964, "FAILED", "INSTALL_CANCELLED_BY_USER", $true),
        @(-1978335224, "FAILED", "DOWNLOAD_FAILED", $true),
        @(-1978335216, "FAILED", "NO_APPLICABLE_INSTALLER", $false),
        @(-1978335215, "FAILED", "INSTALLER_HASH_MISMATCH", $false),
        @(-1978335207, "FAILED", "COMMAND_REQUIRES_ADMIN", $false),
        @(-1978335138, "FAILED", "PINNED_CERTIFICATE_MISMATCH", $false),
        @(-1978335128, "FAILED", "PACKAGE_IS_PINNED", $false),
        @(-1978335090, "FAILED", "UPDATE_INSTALL_TECHNOLOGY_MISMATCH", $false),
        @(-1978334972, "FAILED", "INSTALL_MISSING_DEPENDENCY", $false),
        @(-1978334971, "FAILED", "INSTALL_DISK_FULL", $false),
        @(-1978334970, "FAILED", "INSTALL_INSUFFICIENT_MEMORY", $false),
        @(-1978334969, "FAILED", "INSTALL_NO_NETWORK", $true),
        @(-1978334968, "FAILED", "INSTALL_CONTACT_SUPPORT", $false),
        @(-1978334963, "FAILED", "INSTALL_ALREADY_INSTALLED", $false),
        @(-1978334962, "FAILED", "INSTALL_DOWNGRADE", $false),
        @(-1978334960, "FAILED", "INSTALL_DEPENDENCIES", $false),
        @(-1978334958, "FAILED", "INSTALL_INVALID_PARAMETER", $false),
        @(-1978334957, "FAILED", "INSTALL_SYSTEM_NOT_SUPPORTED", $false),
        @(-1978334956, "FAILED", "INSTALL_UPGRADE_NOT_SUPPORTED", $false),
        @(0, "SUCCESS", $null, $false),
        @(1603, "FAILED", $null, $true)
    )
    foreach ($case in $exitCodeCases) {
        $caseCode = [int]$case[0]
        $signal = 'None'
        $status = Get-WinGetOperationStatus -ExitCode $caseCode -StdOut "" -StdErr "" -Cancelled $false -Signal ([ref]$signal)
        if ($status -ne [string]$case[1] -or $signal -ne 'ExitCode') {
            Add-Failure "Exit code $caseCode should classify as '$($case[1])' via the ExitCode signal, got '$status'/'$signal'."
        }
        $meaning = Get-WinGetExitCodeMeaning -ExitCode $caseCode
        if ($meaning -ne $case[2]) {
            Add-Failure "Exit code $caseCode should mean '$($case[2])', got '$meaning'."
        }
        $retryable = Test-WinGetResultRetryable -Status $status -ExitCode $caseCode
        if ($retryable -ne [bool]$case[3]) {
            Add-Failure "Exit code $caseCode retryable flag should be $($case[3]), got $retryable."
        }
        if ([string]$case[1] -eq "FAILED" -and $null -ne $case[2]) {
            $caseInfo = Get-WinGetExitCodeInfo -ExitCode $caseCode
            if ([string]::IsNullOrWhiteSpace([string]$caseInfo.Detail)) {
                Add-Failure "Exit code $caseCode ($($case[2])) has no detail text to show the user."
            }
        }
    }
    # A hash mismatch is winget's protection working: the text explains it and
    # offers no way around it. A changed installer type names the one fix.
    $hashDetail = [string](Get-WinGetExitCodeInfo -ExitCode -1978335215).Detail
    if ($hashDetail -notmatch 'manifest' -or $hashDetail -match '(?i)ignore|bypass|skip') {
        Add-Failure "Hash mismatch detail should explain the manifest and offer no bypass, got '$hashDetail'."
    }
    $technologyDetail = [string](Get-WinGetExitCodeInfo -ExitCode -1978335090).Detail
    if ($technologyDetail -notmatch 'Uninstall the app, then install it again') {
        Add-Failure "Install technology mismatch detail should say to uninstall and install again, got '$technologyDetail'."
    }

    $availableStatus = ConvertTo-WinGetAvailabilityStatus -CommandFound $true -Path "C:\Windows\winget.exe" -VersionOutput @("v1.29.280") -ExitCode 0 -LanguageMode "FullLanguage"
    if (-not $availableStatus.Installed -or $availableStatus.Status -ne "Available" -or $availableStatus.Version -ne "v1.29.280") {
        Add-Failure "WinGet availability classifier did not classify an available client."
    }
    $missingStatus = ConvertTo-WinGetAvailabilityStatus -CommandFound $false -LanguageMode "FullLanguage"
    if ($missingStatus.Installed -or $missingStatus.Status -ne "Missing" -or -not $missingStatus.CanRepair) {
        Add-Failure "WinGet availability classifier did not classify a missing client as repairable."
    }
    $policyStatus = ConvertTo-WinGetAvailabilityStatus -CommandFound $true -Path "C:\Windows\winget.exe" -ErrorOutput @("This command has been disabled by your administrator through Group Policy.") -ExitCode 1 -LanguageMode "FullLanguage"
    if ($policyStatus.Installed -or $policyStatus.Status -ne "PolicyBlocked" -or $policyStatus.CanRepair -or $policyStatus.Blocker -ne "GroupPolicy") {
        Add-Failure "WinGet availability classifier did not classify a policy-disabled client."
    }
    $constrainedStatus = ConvertTo-WinGetAvailabilityStatus -CommandFound $false -LanguageMode "ConstrainedLanguage"
    if ($constrainedStatus.Installed -or $constrainedStatus.Status -ne "ConstrainedLanguage" -or $constrainedStatus.CanRepair) {
        Add-Failure "WinGet availability classifier did not classify constrained language mode as non-repairable."
    }
    $brokenStatus = ConvertTo-WinGetAvailabilityStatus -CommandFound $true -Path "C:\Windows\winget.exe" -ErrorOutput @("App Installer registration failed. Class not registered.") -ExitCode 1 -LanguageMode "FullLanguage"
    if ($brokenStatus.Installed -or $brokenStatus.Status -ne "BrokenRegistration" -or -not $brokenStatus.CanRepair -or $brokenStatus.Blocker -ne "AppInstallerRegistration") {
        Add-Failure "WinGet availability classifier did not classify broken App Installer registration as repairable."
    }

    $stableReadiness = Get-WinGetClientReadiness -AvailabilityStatus (New-WinGetAvailabilityStatus -Status "Available" -Installed $true -Version "v1.28.240" -Path "winget")
    if ($stableReadiness.Channel -ne "Stable" -or $stableReadiness.IsStale -or $stableReadiness.Features.CleanOutputNoProgress -or $stableReadiness.Features.SourcePriority) {
        Add-Failure "WinGet readiness did not classify v1.28.240 as stable without 1.29 feature gates."
    }
    # CVE-2026-68821 is fixed from 1.29.280. An older client gets a warning that
    # names the CVE and keeps the update command in reach, whatever its
    # channel. 1.29.280 and later get none.
    if ($stableReadiness.SecurityWarning -notmatch 'CVE-2026-68821' -or $stableReadiness.Summary -notmatch 'security update needed' -or ($stableReadiness.Warnings -join ' ') -notmatch 'CVE-2026-68821' -or ($stableReadiness.Detail -join "`n") -notmatch 'Update command:') {
        Add-Failure "WinGet readiness should warn about CVE-2026-68821 on v1.28.240, got summary '$($stableReadiness.Summary)'."
    }
    foreach ($secureVersion in @("v1.29.280", "v1.30.320")) {
        $secureReadiness = Get-WinGetClientReadiness -AvailabilityStatus (New-WinGetAvailabilityStatus -Status "Available" -Installed $true -Version $secureVersion -Path "winget")
        if ($secureReadiness.SecurityWarning -or $secureReadiness.Summary -match 'security' -or ($secureReadiness.Warnings -join ' ') -match 'CVE') {
            Add-Failure "WinGet readiness should not warn about CVE-2026-68821 on $secureVersion, got summary '$($secureReadiness.Summary)'."
        }
    }
    # Channels come from the shipped release lists, which follow the
    # microsoft/winget-cli releases page: 1.29.380 and 1.30.320 are stable,
    # 1.30.310 is a prerelease with no suffix, and a version in neither list is
    # Unknown. --priority is on by default from 1.30 only.
    $readinessCases = @(
        @("v1.29.380", "Stable", $false),
        @("v1.30.320", "Stable", $true),
        @("v1.30.310", "Prerelease", $true),
        @("v1.30.140-preview", "Prerelease", $true),
        @("v1.31.100", "Unknown", $true)
    )
    foreach ($readinessCase in $readinessCases) {
        $caseReadiness = Get-WinGetClientReadiness -AvailabilityStatus (New-WinGetAvailabilityStatus -Status "Available" -Installed $true -Version ([string]$readinessCase[0]) -Path "winget")
        if ($caseReadiness.Channel -ne [string]$readinessCase[1] -or $caseReadiness.IsPrerelease -ne ([string]$readinessCase[1] -eq "Prerelease") -or $caseReadiness.IsStale) {
            Add-Failure "WinGet readiness should report $($readinessCase[0]) as $($readinessCase[1]), got '$($caseReadiness.Channel)'."
        }
        if (-not $caseReadiness.Features.CleanOutputNoProgress -or [bool]$caseReadiness.Features.SourcePriority -ne [bool]$readinessCase[2]) {
            Add-Failure "WinGet readiness feature gates are wrong for $($readinessCase[0]): CleanOutputNoProgress=$($caseReadiness.Features.CleanOutputNoProgress), SourcePriority=$($caseReadiness.Features.SourcePriority)."
        }
    }
    $oldReadiness = Get-WinGetClientReadiness -AvailabilityStatus (New-WinGetAvailabilityStatus -Status "Available" -Installed $true -Version "v1.4.10173" -Path "winget")
    $oldReadinessDetail = $oldReadiness.Detail -join "`n"
    if ($oldReadiness.Channel -ne "Old" -or -not $oldReadiness.IsStale -or $oldReadiness.Warnings.Count -lt 1 -or $oldReadinessDetail -notmatch "Update command:") {
        Add-Failure "WinGet readiness did not classify old clients with a stale warning and update command."
    }
    $unknownReadiness = Get-WinGetClientReadiness -AvailabilityStatus (New-WinGetAvailabilityStatus -Status "Available" -Installed $true -Version "winget-preview" -Path "winget")
    $unknownReadinessDetail = $unknownReadiness.Detail -join "`n"
    if ($unknownReadiness.Channel -ne "Unknown" -or $unknownReadiness.Warnings.Count -lt 1 -or $unknownReadinessDetail -notmatch "Repair command:") {
        Add-Failure "WinGet readiness did not classify unparsable versions with warnings and repair command detail."
    }

    if (Test-WinGetCleanOutputSupported -VersionText "v1.28.240") {
        Add-Failure "WinGet clean-output support should be disabled for v1.28.240."
    }
    if (-not (Test-WinGetCleanOutputSupported -VersionText "v1.29.280")) {
        Add-Failure "WinGet clean-output support should be enabled for v1.29.280."
    }

    # R-021: fixture-based parser coverage.
    $fixtureRoot = Join-Path $PSScriptRoot "fixtures\winget"
    if (!(Test-Path $fixtureRoot)) {
        Add-Failure "Missing fixture directory '$fixtureRoot'."
    } else {
        function Get-Fixture {
            param([string]$Name)
            $path = Join-Path $fixtureRoot $Name
            if (!(Test-Path $path)) { throw "Missing fixture '$Name'." }
            return Get-Content -Path $path -Raw
        }

        $installSuccess = Get-Fixture "install-success-en.txt"
        if ((Get-WinGetOperationStatus -ExitCode 0 -StdOut $installSuccess -StdErr "" -Cancelled $false) -ne 'SUCCESS') {
            Add-Failure "install-success-en.txt fixture should classify as SUCCESS."
        }

        $uptodateEn = Get-Fixture "upgrade-uptodate-en.txt"
        $signal = 'None'
        $status = Get-WinGetOperationStatus -ExitCode 0 -StdOut $uptodateEn -StdErr "" -Cancelled $false -Signal ([ref]$signal)
        if ($status -ne 'UP TO DATE') {
            Add-Failure "upgrade-uptodate-en.txt fixture should classify as UP TO DATE."
        }

        # Locale-independence: German/Spanish fixtures should classify on the HRESULT alone.
        $uptodateDe = Get-Fixture "upgrade-uptodate-de.txt"
        $signal = 'None'
        $status = Get-WinGetOperationStatus -ExitCode -1978335189 -StdOut $uptodateDe -StdErr "" -Cancelled $false -Signal ([ref]$signal)
        if ($status -ne 'UP TO DATE' -or $signal -ne 'ExitCode') {
            Add-Failure "German up-to-date fixture should classify as UP TO DATE via ExitCode, got '$status'/'$signal'."
        }
        $uptodateEs = Get-Fixture "upgrade-uptodate-es.txt"
        $signal = 'None'
        $status = Get-WinGetOperationStatus -ExitCode -1978335189 -StdOut $uptodateEs -StdErr "" -Cancelled $false -Signal ([ref]$signal)
        if ($status -ne 'UP TO DATE' -or $signal -ne 'ExitCode') {
            Add-Failure "Spanish up-to-date fixture should classify as UP TO DATE via ExitCode, got '$status'/'$signal'."
        }

        $installFailure = Get-Fixture "install-failure-en.txt"
        if ((Get-WinGetOperationStatus -ExitCode 1603 -StdOut $installFailure -StdErr "" -Cancelled $false) -ne 'FAILED') {
            Add-Failure "install-failure-en.txt fixture should classify as FAILED."
        }

        $pinBlocking = Get-WinGetPinStatusFromText -Text (Get-Fixture "pin-list-blocking.txt") -PackageId "Google.Chrome"
        if (-not $pinBlocking.IsPinned -or $pinBlocking.PinType -ne 'Blocking' -or $pinBlocking.Signal -ne 'Column') {
            Add-Failure "pin-list-blocking.txt fixture should classify as Blocking via Column signal."
        }
        $pinGating = Get-WinGetPinStatusFromText -Text (Get-Fixture "pin-list-gating.txt") -PackageId "Mozilla.Firefox"
        if (-not $pinGating.IsPinned -or $pinGating.PinType -ne 'Gating' -or $pinGating.Signal -ne 'Column') {
            Add-Failure "pin-list-gating.txt fixture should classify as Gating via Column signal."
        }
        $pinPinning = Get-WinGetPinStatusFromText -Text (Get-Fixture "pin-list-pinning.txt") -PackageId "7zip.7zip"
        if (-not $pinPinning.IsPinned -or $pinPinning.PinType -ne 'Pinned' -or $pinPinning.Signal -ne 'Column') {
            Add-Failure "pin-list-pinning.txt fixture should classify as Pinned via Column signal."
        }
        $pinEmpty = Get-WinGetPinStatusFromText -Text (Get-Fixture "pin-list-empty.txt") -PackageId "Google.Chrome"
        if ($pinEmpty.IsPinned -or $pinEmpty.PinType -ne 'None') {
            Add-Failure "pin-list-empty.txt fixture should classify as not pinned."
        }

        $listText = Get-Fixture "list-updates-available.txt"
        $listRecords = ConvertFrom-WinGetListText -Text $listText -PackageIds @("Google.Chrome", "Mozilla.Firefox") -ScannedAtUtc "2026-05-17T00:00:00.0000000Z"
        if (-not $listRecords.ContainsKey("Google.Chrome") -or $listRecords["Google.Chrome"].AvailableVersion -ne "125.0") {
            Add-Failure "list-updates-available.txt fixture should expose Google.Chrome's available version."
        }
        if (-not $listRecords.ContainsKey("Mozilla.Firefox") -or $listRecords["Mozilla.Firefox"].IsUpdateAvailable) {
            Add-Failure "list-updates-available.txt fixture should mark Mozilla.Firefox as up to date."
        }

        $showFull = Get-Fixture "show-full-en.txt"
        if ((Get-WinGetShowField -Text $showFull -Label "Publisher") -ne "Google LLC") {
            Add-Failure "show-full-en.txt fixture should expose Publisher."
        }
        if ((Get-WinGetShowField -Text $showFull -Label "Installer Type") -ne "msi") {
            Add-Failure "show-full-en.txt fixture should expose indented Installer Type."
        }
        if ((Get-WinGetShowField -Text $showFull -Label "Installer SHA256") -ne "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa") {
            Add-Failure "show-full-en.txt fixture should expose indented Installer SHA256."
        }

        # Column-boundary collision: a package id that is a strict substring of
        # another row's id (Test vs TestTools.Pro) must classify the correct
        # row. Without word-boundary anchoring the parser would assign
        # TestTools.Pro's version to Test.
        $collisionText = Get-Fixture "list-name-collision.txt"
        $collisionRecords = ConvertFrom-WinGetListText -Text $collisionText -PackageIds @("Test", "TestTools.Pro") -ScannedAtUtc "2026-05-18T00:00:00.0000000Z"
        if (-not $collisionRecords.ContainsKey("Test") -or $collisionRecords["Test"].InstalledVersion -ne "1.0.0") {
            Add-Failure "list-name-collision.txt fixture: 'Test' package version was not isolated from TestTools.Pro."
        }
        if (-not $collisionRecords.ContainsKey("TestTools.Pro") -or $collisionRecords["TestTools.Pro"].InstalledVersion -ne "2.0.0") {
            Add-Failure "list-name-collision.txt fixture: 'TestTools.Pro' row was not parsed correctly."
        }
        # And the helper itself: substring-only matches do not count.
        if ((Find-WinGetPackageIdColumn -Line "Other Test       Test            1.0.0             winget" -PackageId "TestTools") -ne -1) {
            Add-Failure "Find-WinGetPackageIdColumn returned a positive index for a non-token substring."
        }
        if ((Find-WinGetPackageIdColumn -Line "Other Test       Test            1.0.0             winget" -PackageId "Test") -lt 0) {
            Add-Failure "Find-WinGetPackageIdColumn did not find a real token-boundary match."
        }

        # A catalog-sized ID list against a long `winget list`. 120 of the 300
        # rows carry an ID from the list, and the parse has to stay fast under
        # Windows PowerShell 5.1.
        $bulkIds = New-Object System.Collections.Generic.List[string]
        foreach ($row in 1..300) {
            if (($row % 5) -eq 1 -or ($row % 5) -eq 3) { $bulkIds.Add(("Fixture.App{0:000}" -f $row)) }
        }
        foreach ($row in 1..590) { $bulkIds.Add(("Absent.Package{0:000}" -f $row)) }
        $bulkText = Get-Fixture "list-300-rows.txt"
        # Bounded on CPU time: the wall clock runs several times slower when the
        # suite shares its cores with another job.
        $bulkProcess = [System.Diagnostics.Process]::GetCurrentProcess()
        $bulkCpuBefore = $bulkProcess.TotalProcessorTime
        $bulkTimer = [System.Diagnostics.Stopwatch]::StartNew()
        $bulkRecords = ConvertFrom-WinGetListText -Text $bulkText -PackageIds $bulkIds.ToArray() -ScannedAtUtc "2026-12-25T00:00:00.0000000Z"
        $bulkTimer.Stop()
        $bulkProcess.Refresh()
        $bulkCpuMs = [int]($bulkProcess.TotalProcessorTime - $bulkCpuBefore).TotalMilliseconds
        Write-Host ("winget list parse: 300 rows against {0} IDs took {1} ms ({2} ms of CPU)." -f $bulkIds.Count, $bulkTimer.ElapsedMilliseconds, $bulkCpuMs)
        if ($bulkRecords.Count -ne 120) {
            Add-Failure "list-300-rows.txt fixture should yield 120 records, got $($bulkRecords.Count)."
        }
        if (-not $bulkRecords.ContainsKey("Fixture.App001") -or $bulkRecords["Fixture.App001"].InstalledVersion -ne "2.1.1" -or $bulkRecords["Fixture.App001"].Name -ne "Fixture App 1 Suite") {
            Add-Failure "list-300-rows.txt fixture: Fixture.App001 was not parsed as 'Fixture App 1 Suite' 2.1.1."
        }
        if (-not $bulkRecords.ContainsKey("Fixture.App021") -or $bulkRecords["Fixture.App021"].AvailableVersion -ne "5.0.21" -or $bulkRecords["Fixture.App021"].Source -ne "winget") {
            Add-Failure "list-300-rows.txt fixture: Fixture.App021 should have available version 5.0.21 from winget."
        }
        if (-not $bulkRecords.ContainsKey("Fixture.App003") -or $bulkRecords["Fixture.App003"].PackageId -cne "Fixture.App003") {
            Add-Failure "list-300-rows.txt fixture: a row printed as 'fixture.app003' should be recorded under the requested spelling."
        }
        if ($bulkCpuMs -ge 1000) {
            Add-Failure "ConvertFrom-WinGetListText used $bulkCpuMs ms of CPU for 300 rows; it should stay under 1000 ms."
        }
    }

    # A failed installed scan keeps the last good scan and hands it back marked as stale.
    $scanCacheDir = Join-Path ([System.IO.Path]::GetTempPath()) ("wingetter-scan-cache-test-" + [System.Guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path $scanCacheDir -Force | Out-Null
    try {
        $scanCachePath = Join-Path $scanCacheDir "installed-cache.json"
        $scanIds = @("Google.Chrome", "Mozilla.Firefox")
        $goodCapture = [PSCustomObject]@{ ExitCode = 0; StdOut = (Get-Fixture "list-updates-available.txt"); StdErr = ""; TimedOut = $false }
        $goodScan = Get-WinGetInstalledCatalogPackages -PackageIds $scanIds -SkipClientModule -ListCapture $goodCapture -CachePath $scanCachePath
        if ($goodScan.Failed -or $goodScan.IsStale -or $goodScan.Packages.Count -ne 2) {
            Add-Failure "A good 'winget list' fallback scan should not be a failure. Failed=$($goodScan.Failed) IsStale=$($goodScan.IsStale) Packages=$($goodScan.Packages.Count)"
        }

        $failingCapture = [PSCustomObject]@{ ExitCode = 1; StdOut = "An unexpected error occurred while executing the command."; StdErr = ""; TimedOut = $false }
        $failedScan = Get-WinGetInstalledCatalogPackages -PackageIds $scanIds -SkipClientModule -ListCapture $failingCapture -CachePath $scanCachePath
        if (-not $failedScan.Failed -or $failedScan.Error -notmatch 'code 1') {
            Add-Failure "A non-zero 'winget list' exit should fail the scan and name the exit code. Error='$($failedScan.Error)'"
        }
        if (-not $failedScan.IsStale -or $failedScan.CacheScannedAtUtc -ne $goodScan.ScannedAtUtc) {
            Add-Failure "A failed scan with a cache should be marked stale with the cached scan's time."
        }
        if ($failedScan.Packages.Count -ne 2 -or $failedScan.Packages["Google.Chrome"].AvailableVersion -ne "125.0") {
            Add-Failure "A failed scan should return the cached packages. Got $($failedScan.Packages.Count)."
        }
        $keptCache = Get-Content -LiteralPath $scanCachePath -Raw | ConvertFrom-Json
        if (@($keptCache.packages).Count -ne 2) {
            Add-Failure "A failed scan overwrote the cached packages."
        }
        if ([string]::IsNullOrWhiteSpace([string]$keptCache.lastError) -or [string]::IsNullOrWhiteSpace([string]$keptCache.lastFailedScanUtc)) {
            Add-Failure "A failed scan should add lastError and lastFailedScanUtc to the cache."
        }

        $noTableCapture = [PSCustomObject]@{ ExitCode = 0; StdOut = "Something that is not a package table."; StdErr = ""; TimedOut = $false }
        $noTableScan = Get-WinGetInstalledCatalogPackages -PackageIds $scanIds -SkipClientModule -ListCapture $noTableCapture -CachePath (Join-Path $scanCacheDir "empty-cache.json")
        if (-not $noTableScan.Failed -or $noTableScan.IsStale -or $noTableScan.Packages.Count -ne 0) {
            Add-Failure "Unparsable 'winget list' output with no cache should fail with no packages and no stale mark."
        }
    } finally {
        Remove-Item -Path $scanCacheDir -Recurse -Force -ErrorAction SilentlyContinue
    }

    $atomicDir = Join-Path ([System.IO.Path]::GetTempPath()) ("wingetter-atomic-test-" + [System.Guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path $atomicDir -Force | Out-Null
    try {
        $atomicTarget = Join-Path $atomicDir "atomic.json"
        Set-WingetterFileAtomic -Path $atomicTarget -Content '{"ok":true}' -Encoding UTF8
        if (-not (Test-Path $atomicTarget)) { Add-Failure "Set-WingetterFileAtomic did not write the target file." }
        $stragglers = @(Get-ChildItem -Path $atomicDir -Filter ".*.tmp" -Force -ErrorAction SilentlyContinue)
        if ($stragglers.Count -gt 0) { Add-Failure "Set-WingetterFileAtomic left $($stragglers.Count) temp file(s) behind." }

        Set-WingetterFileAtomic -Path $atomicTarget -Content '{"version":2}' -Encoding UTF8
        $overwritten = Get-Content -Path $atomicTarget -Raw
        if ($overwritten -notmatch '"version"') { Add-Failure "Set-WingetterFileAtomic did not overwrite existing file." }

        $subDir = Join-Path $atomicDir "nested\deep"
        $nestedTarget = Join-Path $subDir "auto.json"
        Set-WingetterFileAtomic -Path $nestedTarget -Content '{"nested":true}' -Encoding UTF8
        if (-not (Test-Path $nestedTarget)) { Add-Failure "Set-WingetterFileAtomic did not auto-create nested directories." }
    } finally {
        Remove-Item -Path $atomicDir -Recurse -Force -ErrorAction SilentlyContinue
    }

    $corruptDir = Join-Path ([System.IO.Path]::GetTempPath()) ("wingetter-corrupt-test-" + [System.Guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path $corruptDir -Force | Out-Null
    try {
        $corruptTarget = Join-Path $corruptDir "settings.json"
        Set-Content -Path $corruptTarget -Value "NOT-VALID-JSON{{{{" -Encoding UTF8
        $settings = Get-WingetterSettings -Path $corruptTarget
        if ($null -eq $settings) { Add-Failure "Get-WingetterSettings returned null on corrupt input." }
        if ($settings.Schema -ne "Wingetter.Settings.v1") { Add-Failure "Get-WingetterSettings did not return default schema on corrupt input." }
        $corruptBackup = "$corruptTarget.corrupt"
        if (-not (Test-Path $corruptBackup)) { Add-Failure "Move-WingetterCorruptFileAside did not create .corrupt backup." }
        if (Test-Path $corruptTarget) { Add-Failure "Move-WingetterCorruptFileAside did not remove the original corrupt file." }

        $settingsPath = Join-Path $corruptDir "roundtrip.json"
        $saved = Save-WingetterSettings -Settings ([PSCustomObject]@{ DownloadMissingIcons = $true }) -Path $settingsPath
        if (-not (Test-Path $settingsPath)) { Add-Failure "Save-WingetterSettings did not write via atomic path." }
        $reloaded = Get-WingetterSettings -Path $settingsPath
        if (-not $reloaded.DownloadMissingIcons) { Add-Failure "Save-WingetterSettings round-trip lost DownloadMissingIcons value." }
        $tmpLeftover = @(Get-ChildItem -Path $corruptDir -Filter ".*.tmp" -Force -ErrorAction SilentlyContinue)
        if ($tmpLeftover.Count -gt 0) { Add-Failure "Save-WingetterSettings left $($tmpLeftover.Count) temp file(s) behind." }
    } finally {
        Remove-Item -Path $corruptDir -Recurse -Force -ErrorAction SilentlyContinue
    }

    $upgradeArgs = New-WinGetPackageOperationArguments -Action "upgrade" -PackageId "Google.Chrome" -Silent $true -AcceptAgreements $true -IncludePinned $true
    if ($upgradeArgs -notcontains "--include-pinned") {
        Add-Failure "Upgrade arguments did not include --include-pinned when requested."
    }
    $installArgs = New-WinGetPackageOperationArguments -Action "install" -PackageId "Google.Chrome" -Silent $false -AcceptAgreements $false -IncludePinned $true
    if ($installArgs -contains "--include-pinned") {
        Add-Failure "Install arguments unexpectedly included --include-pinned."
    }
    $sourceArgs = New-WinGetPackageOperationArguments -Action "install" -PackageId "Internal.Tool" -SourceName "corp" -Silent $false -AcceptAgreements $true -IncludePinned $false
    if ($sourceArgs -notcontains "--source" -or $sourceArgs -notcontains "corp") {
        Add-Failure "Install arguments did not include an explicit source."
    }
    $legacyArgs = New-WinGetPackageOperationArguments -Action "install" -PackageId "Google.Chrome" -Silent $false -AcceptAgreements $false -IncludePinned $false -WinGetVersion "v1.28.240"
    if ($legacyArgs -contains "--no-progress") {
        Add-Failure "WinGet 1.28 install arguments unexpectedly included --no-progress."
    }
    $cleanArgs = New-WinGetPackageOperationArguments -Action "install" -PackageId "Google.Chrome" -Silent $false -AcceptAgreements $false -IncludePinned $false -WinGetVersion "v1.29.280"
    if ($cleanArgs -notcontains "--no-progress") {
        Add-Failure "WinGet 1.29 install arguments did not include --no-progress."
    }

    # Parsed calls ask for English output from 1.30 on; install runs never do.
    $showArgs = @("show", "--id", "Google.Chrome", "--exact")
    $legacyLocaleArgs = Add-WinGetParseLocaleArguments -Arguments $showArgs -WinGetVersion "v1.29.380"
    if (($legacyLocaleArgs -join " ") -ne ($showArgs -join " ")) {
        Add-Failure "WinGet 1.29 parsed-call arguments should be unchanged, got: $($legacyLocaleArgs -join ' ')"
    }
    $localeArgs = Add-WinGetParseLocaleArguments -Arguments $showArgs -WinGetVersion "v1.30.320"
    if (($localeArgs -join " ") -ne (($showArgs + @("--output-locale", "en-US")) -join " ")) {
        Add-Failure "WinGet 1.30 parsed-call arguments should end with --output-locale en-US, got: $($localeArgs -join ' ')"
    }
    $currentInstallArgs = New-WinGetPackageOperationArguments -Action "install" -PackageId "Google.Chrome" -Silent $false -AcceptAgreements $false -IncludePinned $false -WinGetVersion "v1.30.320"
    if ($currentInstallArgs -contains "--output-locale") {
        Add-Failure "Install arguments must not force an output locale; the user reads that output."
    }
    $optionArgs = New-WinGetPackageOperationArguments `
        -Action "install" `
        -PackageId "Example.Tool" `
        -SourceName "corp" `
        -Silent $true `
        -AcceptAgreements $true `
        -IncludePinned $false `
        -InstallOptions ([PSCustomObject]@{
            Version       = "1.2.3"
            Scope         = "machine"
            Architecture  = "x64"
            InstallerType = "msi"
            Locale        = "en-US"
            Location      = "C:\Program Files\Example Tool"
            Custom        = "/NoDesktopShortcut"
        })
    foreach ($expectedOptionArg in @("--version", "1.2.3", "--scope", "machine", "--architecture", "x64", "--installer-type", "msi", "--locale", "en-US", "--location", "C:\Program Files\Example Tool", "--custom", "/NoDesktopShortcut")) {
        if ($optionArgs -notcontains $expectedOptionArg) {
            Add-Failure "Install arguments with options did not include '$expectedOptionArg'."
        }
    }
    $optionCommand = "winget " + (Join-ProcessArguments -Arguments $optionArgs)
    if ($optionCommand -notlike '*--location "C:\Program Files\Example Tool"*') {
        Add-Failure "Install command preview did not quote a location containing spaces: $optionCommand"
    }
    $trailingBackslash = Join-ProcessArguments -Arguments @("--location", "C:\path to\")
    if ($trailingBackslash -ne '--location "C:\path to\\"') {
        Add-Failure "Join-ProcessArguments did not double trailing backslash: got '$trailingBackslash'"
    }
    $noTrailing = Join-ProcessArguments -Arguments @("--id", "Google.Chrome")
    if ($noTrailing -ne "--id Google.Chrome") {
        Add-Failure "Join-ProcessArguments mangled simple arguments: got '$noTrailing'"
    }

    $unsafeOptionsRejected = $false
    try {
        New-WinGetPackageOperationArguments -Action "install" -PackageId "Bad.Tool" -Silent $false -AcceptAgreements $false -IncludePinned $false -InstallOptions ([PSCustomObject]@{ Override = "/danger" }) | Out-Null
    } catch {
        $unsafeOptionsRejected = ($_.Exception.Message -match "not supported")
    }
    if (-not $unsafeOptionsRejected) {
        Add-Failure "WinGet operation arguments accepted unsafe Override install options."
    }
    $legacyListArgs = New-WinGetListArguments -SourceName "winget" -WinGetVersion "v1.28.240"
    if ($legacyListArgs -contains "--no-progress" -or $legacyListArgs -contains "--sort") {
        Add-Failure "WinGet 1.28 list arguments unexpectedly included clean-output/sort arguments."
    }
    $cleanListArgs = New-WinGetListArguments -SourceName "winget" -WinGetVersion "v1.29.280"
    foreach ($expectedListArg in @("--no-progress", "--sort", "name", "--ascending")) {
        if ($cleanListArgs -notcontains $expectedListArg) {
            Add-Failure "WinGet 1.29 list arguments did not include '$expectedListArg'."
        }
    }

    $policy = [PSCustomObject]@{
        CorporateMode        = $true
        RequireAllowedSource = $true
        AllowedSources       = @([PSCustomObject]@{ Name = "winget"; Type = "Microsoft.PreIndexed.Package"; Argument = ""; TrustLevel = "Trusted"; Explicit = $false; Private = $false; Header = "" })
        PrivateSources       = @()
    }
    $installedRecords = @{
        "Google.Chrome" = [PSCustomObject]@{
            PackageId = "Google.Chrome"; InstalledVersion = "124.0"; AvailableVersion = "125.0"; IsUpdateAvailable = $true
            Source = "winget"; Scope = "machine"; DetectionMethod = "fixture"; ScannedAtUtc = "2026-06-27T00:00:00.0000000Z"
        }
        "Mozilla.Firefox" = [PSCustomObject]@{
            PackageId = "Mozilla.Firefox"; InstalledVersion = "115.0"; AvailableVersion = ""; IsUpdateAvailable = $false
            Source = "winget"; Scope = "user"; DetectionMethod = "fixture"; ScannedAtUtc = "2026-06-27T00:00:00.0000000Z"
        }
    }
    $pinStatuses = @{
        "Google.Chrome" = [PSCustomObject]@{ PackageId = "Google.Chrome"; IsPinned = $true; PinType = "Blocking"; Summary = "Blocking pin" }
    }
    $planPackages = @(
        [PSCustomObject]@{ Name = "Google Chrome"; WingetId = "Google.Chrome"; SourceName = "winget" },
        [PSCustomObject]@{ Name = "Mozilla Firefox"; WingetId = "Mozilla.Firefox"; SourceName = "winget" },
        [PSCustomObject]@{ Name = "Internal Tool"; WingetId = "Internal.Tool"; SourceName = "corp" },
        [PSCustomObject]@{ Name = "New App"; WingetId = "Example.NewApp"; SourceName = "winget"; InstallOptions = [PSCustomObject]@{ Scope = "user"; Architecture = "x64" } }
    )
    $installPlan = New-WingetterRunPlan -Action "install" -SelectedPackages $planPackages -InstalledRecords $installedRecords -SourcePolicy $policy -PinStatusesById $pinStatuses -IncludePinned $false -ProfileName "Fixture"
    $installById = @{}
    foreach ($item in @($installPlan.Packages)) { $installById[[string]$item.PackageId] = $item }
    if (!$installById["Example.NewApp"].CanRun -or $installById["Example.NewApp"].PlannedAction -ne "Install") {
        Add-Failure "Install preflight plan did not mark a new allowed package as runnable."
    }
    if ($installById["Example.NewApp"].InstallOptions.Scope -ne "user" -or $installById["Example.NewApp"].InstallOptionsSummary -notmatch "Architecture=x64") {
        Add-Failure "Install preflight plan did not preserve per-package install options."
    }
    if ($installById["Mozilla.Firefox"].CanRun -or $installById["Mozilla.Firefox"].Status -ne "INSTALLED_CURRENT") {
        Add-Failure "Install preflight plan did not skip an already installed/current package."
    }
    if ($installById["Internal.Tool"].CanRun -or $installById["Internal.Tool"].Status -ne "BLOCKED" -or $installById["Internal.Tool"].SourceAllowed) {
        Add-Failure "Install preflight plan did not block a disallowed corporate source package."
    }

    # The plan says before the run whether installers will ask for permission.
    $elevatedPlan = New-WingetterRunPlan -Action "install" -SelectedPackages $planPackages -ProfileName "Fixture" -ElevationState (New-WingetterElevationState -IsElevated $true)
    if ($elevatedPlan.Elevation -ne "Elevated" -or $elevatedPlan.ElevationSummary -ne "Running as administrator") {
        Add-Failure "An elevated run plan should say 'Running as administrator', got '$($elevatedPlan.ElevationSummary)'."
    }
    $standardPlan = New-WingetterRunPlan -Action "install" -SelectedPackages $planPackages -ProfileName "Fixture" -ElevationState (New-WingetterElevationState -IsElevated $false)
    if ($standardPlan.Elevation -ne "NotElevated" -or $standardPlan.ElevationSummary -ne "Not elevated: each machine-wide installer may ask for permission") {
        Add-Failure "A non-elevated run plan should warn about permission prompts, got '$($standardPlan.ElevationSummary)'."
    }
    $processIsAdmin = (New-Object System.Security.Principal.WindowsPrincipal([System.Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)
    $expectedElevation = if ($processIsAdmin) { "Elevated" } else { "NotElevated" }
    if ($installPlan.Elevation -ne $expectedElevation) {
        Add-Failure "A run plan built without an elevation state should detect this process as $expectedElevation, got '$($installPlan.Elevation)'."
    }

    $upgradePlan = New-WingetterRunPlan -Action "upgrade" -SelectedPackages $planPackages -InstalledRecords $installedRecords -SourcePolicy $policy -PinStatusesById $pinStatuses -IncludePinned $false -ProfileName "Fixture"
    $upgradeById = @{}
    foreach ($item in @($upgradePlan.Packages)) { $upgradeById[[string]$item.PackageId] = $item }
    if ($upgradeById["Google.Chrome"].CanRun -or $upgradeById["Google.Chrome"].Status -ne "PINNED") {
        Add-Failure "Upgrade preflight plan did not skip a pinned update when include-pinned is disabled."
    }
    if ($upgradeById["Mozilla.Firefox"].CanRun -or $upgradeById["Mozilla.Firefox"].Status -ne "CURRENT") {
        Add-Failure "Upgrade preflight plan did not skip a current installed package."
    }
    $includePinnedPlan = New-WingetterRunPlan -Action "upgrade" -SelectedPackages @($planPackages[0]) -InstalledRecords $installedRecords -SourcePolicy $policy -PinStatusesById $pinStatuses -IncludePinned $true -ProfileName "Fixture"
    if (-not $includePinnedPlan.Packages[0].CanRun -or $includePinnedPlan.Packages[0].PlannedAction -ne "Upgrade") {
        Add-Failure "Upgrade preflight plan did not allow a pinned update when include-pinned is enabled."
    }
    $uninstallPlan = New-WingetterRunPlan -Action "uninstall" -SelectedPackages $planPackages -InstalledRecords $installedRecords -SourcePolicy $policy -PinStatusesById $pinStatuses -IncludePinned $false -ProfileName "Fixture"
    $uninstallById = @{}
    foreach ($item in @($uninstallPlan.Packages)) { $uninstallById[[string]$item.PackageId] = $item }
    if (-not $uninstallById["Google.Chrome"].CanRun -or $uninstallById["Google.Chrome"].PlannedAction -ne "Uninstall") {
        Add-Failure "Uninstall plan did not mark installed package as runnable."
    }
    if ($uninstallById["Example.NewApp"].CanRun -or $uninstallById["Example.NewApp"].Status -ne "NOT_INSTALLED") {
        Add-Failure "Uninstall plan did not skip non-installed package."
    }
    if ($uninstallById["Internal.Tool"].CanRun -or $uninstallById["Internal.Tool"].Status -ne "BLOCKED") {
        Add-Failure "Uninstall plan did not block disallowed source package."
    }

    $planPath = Join-Path ([System.IO.Path]::GetTempPath()) ("wingetter-plan-" + [System.Guid]::NewGuid().ToString("N") + ".json")
    try {
        Export-WingetterRunPlan -RunPlan $installPlan -FilePath $planPath | Out-Null
        $savedPlan = Get-Content -Path $planPath -Raw | ConvertFrom-Json
        if ($savedPlan.Schema -ne "Wingetter.RunPlan.v1" -or $savedPlan.Summary.blocked -lt 1) {
            Add-Failure "Exported preflight plan JSON did not preserve schema and summary."
        }
    } finally {
        Remove-Item -Path $planPath -Force -ErrorAction SilentlyContinue
    }

    $showSample = @"
Version: 1.2.3
Publisher: Example Publisher
Installer:
  Installer Type: wix
  Installer Url: https://example.com/app.msi
  Installer SHA256: abcdef
"@
    if ((Get-WinGetShowField -Text $showSample -Label "Publisher") -ne "Example Publisher") {
        Add-Failure "Get-WinGetShowField did not parse Publisher."
    }
    if ((Get-WinGetShowField -Text $showSample -Label "Installer Url") -ne "https://example.com/app.msi") {
        Add-Failure "Get-WinGetShowField did not parse indented Installer Url."
    }

    $objectPackage = [PSCustomObject]@{
        Id                = "Google.Chrome"
        Name              = "Google Chrome"
        InstalledVersion  = "124.0"
        IsUpdateAvailable = $true
        Source            = "winget"
        AvailableVersions = @("125.0", "124.0")
    }
    $objectRecord = ConvertFrom-WinGetPackageObject -Package $objectPackage -ScannedAtUtc "2026-05-17T00:00:00.0000000Z"
    if ($objectRecord.PackageId -ne "Google.Chrome" -or $objectRecord.InstalledVersion -ne "124.0" -or $objectRecord.AvailableVersion -ne "125.0" -or $objectRecord.Source -ne "winget") {
        Add-Failure "ConvertFrom-WinGetPackageObject did not preserve object-based installed package fields."
    }

    $listSample = @"
Name            Id               Version Available Source
----------------------------------------------------------
Google Chrome   Google.Chrome    124.0   125.0     winget
Mozilla Firefox Mozilla.Firefox  123.0             winget
"@
    $listRecords = ConvertFrom-WinGetListText -Text $listSample -PackageIds @("Google.Chrome", "Mozilla.Firefox") -ScannedAtUtc "2026-05-17T00:00:00.0000000Z"
    if (!$listRecords.ContainsKey("Google.Chrome") -or $listRecords["Google.Chrome"].InstalledVersion -ne "124.0" -or $listRecords["Google.Chrome"].AvailableVersion -ne "125.0") {
        Add-Failure "ConvertFrom-WinGetListText did not parse installed and available versions."
    }

    $pinSample = @"
Name          Id            Version Pin type
---------------------------------------------
Google Chrome Google.Chrome 124.0   Blocking
"@
    $pinStatus = Get-WinGetPinStatusFromText -Text $pinSample -PackageId "Google.Chrome"
    if (!$pinStatus.IsPinned -or $pinStatus.PinType -ne "Blocking") {
        Add-Failure "Get-WinGetPinStatusFromText did not parse a blocking pin."
    }
    $noPinStatus = Get-WinGetPinStatusFromText -Text "There are no pins configured." -PackageId "Google.Chrome"
    if ($noPinStatus.IsPinned -or $noPinStatus.PinType -ne "None") {
        Add-Failure "Get-WinGetPinStatusFromText did not parse an unpinned package."
    }

    # Pin commands name the package's source. Without one, winget searches
    # every source and fails at the Microsoft Store on a PC whose App Installer
    # is too old for the Store's certificate (0x8A15005E).
    $pinVerbs = @{ Pin = "add"; Block = "add"; PinInstalled = "add"; Remove = "remove"; List = "list" }
    $pinFlags = @{ Block = "--blocking"; PinInstalled = "--installed" }
    foreach ($pinOperation in @("Pin", "Block", "PinInstalled", "Remove", "List")) {
        $pinArguments = @(New-WinGetPinArguments -Operation $pinOperation -PackageId "Git.Git" -SourceName "winget")
        $pinSourceIndex = [array]::IndexOf($pinArguments, "--source")
        if ($pinSourceIndex -lt 0 -or $pinArguments[$pinSourceIndex + 1] -ne "winget") {
            Add-Failure "Pin operation '$pinOperation' should pass --source winget, got: $($pinArguments -join ' ')"
        }
        if ($pinArguments[0] -ne "pin" -or $pinArguments[1] -ne $pinVerbs[$pinOperation] -or $pinArguments -notcontains "Git.Git" -or $pinArguments -notcontains "--exact") {
            Add-Failure "Pin operation '$pinOperation' built the wrong command: $($pinArguments -join ' ')"
        }
        if ($pinFlags.ContainsKey($pinOperation) -and $pinArguments -notcontains $pinFlags[$pinOperation]) {
            Add-Failure "Pin operation '$pinOperation' lost its $($pinFlags[$pinOperation]) flag."
        }
        if (@(New-WinGetPinArguments -Operation $pinOperation -PackageId "Git.Git") -contains "--source") {
            Add-Failure "Pin operation '$pinOperation' should add no --source when the package has none."
        }
    }
    $storeCertificateText = "Failed when searching source: msstore`nAn unexpected error occurred while executing the command:`n0x8a15005e : The server certificate did not match any of the expected values."
    $storeCertificateDetail = "The Microsoft Store source failed its certificate check. Update App Installer, then try again."
    if ((Get-WinGetFailureDetail -ExitCode -1978335138 -Text "") -ne $storeCertificateDetail) {
        Add-Failure "Exit code -1978335138 should explain the Store certificate failure."
    }
    if ((Get-WinGetFailureDetail -ExitCode 1 -Text $storeCertificateText) -ne $storeCertificateDetail) {
        Add-Failure "Output holding 0x8a15005e should explain the Store certificate failure whatever the exit code."
    }
    if ((Get-WinGetFailureDetail -ExitCode 1 -Text "No package found matching input criteria.") -ne "") {
        Add-Failure "An unknown failure should get no invented detail."
    }
    $storePinStatus = Get-WinGetPinStatusFromText -Text $storeCertificateText -PackageId "Git.Git" -ExitCode -1978335138
    if ($storePinStatus.IsPinned -or $storePinStatus.Summary -ne "Pin lookup failed. $storeCertificateDetail") {
        Add-Failure "A pin lookup that hit the Store certificate failure should say so, got '$($storePinStatus.Summary)'."
    }

    $sourceListFixture = Get-Content -Path (Join-Path $PSScriptRoot "fixtures\winget\source-list-default.txt") -Raw
    $parsedSources = ConvertFrom-WinGetSourceListText -Text $sourceListFixture
    if (@($parsedSources).Count -ne 2) { Add-Failure "ConvertFrom-WinGetSourceListText did not parse 2 sources from fixture (got $(@($parsedSources).Count))." }
    if ($parsedSources[0].Name -ne "winget") { Add-Failure "ConvertFrom-WinGetSourceListText first source name mismatch." }
    if ($parsedSources[1].Name -ne "msstore") { Add-Failure "ConvertFrom-WinGetSourceListText second source name mismatch." }
    if ($parsedSources[0].Type -ne "Microsoft.PreIndexed.Package") { Add-Failure "ConvertFrom-WinGetSourceListText first source type mismatch." }
    $emptySources = ConvertFrom-WinGetSourceListText -Text ""
    if (@($emptySources).Count -ne 0) { Add-Failure "ConvertFrom-WinGetSourceListText did not return empty for blank input." }

    $okHealth = Get-WingetterSourceHealthState -SourceName "winget" -StdOut "Updating all sources...Done." -ExitCode 0
    if ($okHealth.Status -ne "Ok") { Add-Failure "Source health Ok classification failed (got $($okHealth.Status))." }
    $corruptHealth = Get-WingetterSourceHealthState -SourceName "winget" -StdErr "The source data is corrupted or invalid index." -ExitCode 1
    if ($corruptHealth.Status -ne "Corrupt") { Add-Failure "Source health Corrupt classification failed (got $($corruptHealth.Status))." }
    $authHealth = Get-WingetterSourceHealthState -SourceName "corp" -StdErr "HTTP 401 authentication required." -ExitCode 1
    if ($authHealth.Status -ne "AuthRequired") { Add-Failure "Source health AuthRequired classification failed (got $($authHealth.Status))." }
    $offlineHealth = Get-WingetterSourceHealthState -SourceName "winget" -StdErr "A connection attempt failed because the connected party did not respond." -ExitCode 1
    if ($offlineHealth.Status -ne "Offline") { Add-Failure "Source health Offline classification failed (got $($offlineHealth.Status))." }
    $timeoutHealth = Get-WingetterSourceHealthState -SourceName "winget" -TimedOut $true -ExitCode -1
    if ($timeoutHealth.Status -ne "Offline") { Add-Failure "Source health timeout classification failed (got $($timeoutHealth.Status))." }
    $unknownHealth = Get-WingetterSourceHealthState -SourceName "winget" -StdErr "Something unusual happened." -ExitCode 42
    if ($unknownHealth.Status -ne "Unknown") { Add-Failure "Source health Unknown classification failed (got $($unknownHealth.Status))." }
    foreach ($h in @($okHealth, $corruptHealth, $authHealth, $offlineHealth, $timeoutHealth, $unknownHealth)) {
        if ([string]::IsNullOrWhiteSpace($h.Message)) { Add-Failure "Source health state '$($h.Status)' has empty Message." }
    }
    foreach ($h in @($corruptHealth, $authHealth, $offlineHealth, $timeoutHealth, $unknownHealth)) {
        if ([string]::IsNullOrWhiteSpace($h.Guidance)) { Add-Failure "Source health state '$($h.Status)' has empty Guidance." }
    }

    $fakeListCapture = [PSCustomObject]@{ StdOut = $sourceListFixture; StdErr = ""; ExitCode = 0; TimedOut = $false }
    $fakeUpdateCaptures = @{
        "winget"  = [PSCustomObject]@{ StdOut = "Updating all sources...Done."; StdErr = ""; ExitCode = 0; TimedOut = $false }
        "msstore" = [PSCustomObject]@{ StdOut = ""; StdErr = "A connection attempt failed."; ExitCode = 1; TimedOut = $false }
    }
    $healthResult = Get-WingetterSourceHealth -SkipLiveProbe -SourceListCapture $fakeListCapture -SourceUpdateCaptures $fakeUpdateCaptures
    if ($healthResult.Schema -ne "Wingetter.SourceHealth.v1") { Add-Failure "Source health result schema mismatch." }
    if (@($healthResult.Sources).Count -ne 2) { Add-Failure "Source health result did not return 2 sources." }
    $wingetSource = $healthResult.Sources | Where-Object { $_.Source -eq "winget" }
    $msstoreSource = $healthResult.Sources | Where-Object { $_.Source -eq "msstore" }
    if ($wingetSource.Status -ne "Ok") { Add-Failure "Source health winget source not classified as Ok." }
    if ($msstoreSource.Status -ne "Offline") { Add-Failure "Source health msstore source not classified as Offline." }
    if ($healthResult.Summary -ne "1/2 source(s) healthy") { Add-Failure "Source health summary mismatch: $($healthResult.Summary)." }

    $cleanShow = Get-Content -Path (Join-Path $PSScriptRoot "fixtures\winget\show-full-en.txt") -Raw
    $cleanWarnings = Get-WingetterPackageRiskWarnings -ShowText $cleanShow
    if (@($cleanWarnings).Count -ne 0) { Add-Failure "Clean show fixture should have no risk warnings (got $(@($cleanWarnings).Count))." }

    $puaShow = Get-Content -Path (Join-Path $PSScriptRoot "fixtures\winget\show-pua-warning.txt") -Raw
    $puaWarnings = Get-WingetterPackageRiskWarnings -ShowText $puaShow
    $puaCodes = @($puaWarnings | ForEach-Object { $_.Code })
    if ($puaCodes -notcontains "PUA_WARNING") { Add-Failure "PUA show fixture did not trigger PUA_WARNING." }
    if ($puaCodes -notcontains "MISSING_HASH") { Add-Failure "PUA show fixture did not trigger MISSING_HASH." }
    if ($puaCodes -notcontains "HTTP_INSTALLER") { Add-Failure "PUA show fixture did not trigger HTTP_INSTALLER." }

    $emptyWarnings = Get-WingetterPackageRiskWarnings -ShowText ""
    if (@($emptyWarnings).Count -ne 0) { Add-Failure "Empty show text should have no risk warnings." }

    $catalogEntry = [PSCustomObject]@{
        riskNotes = @([PSCustomObject]@{ severity = "Warning"; code = "KNOWN_ISSUE"; message = "Known telemetry concern." })
    }
    $catalogWarnings = Get-WingetterPackageRiskWarnings -ShowText "" -CatalogEntry $catalogEntry
    if (@($catalogWarnings).Count -ne 1) { Add-Failure "Catalog risk note should produce 1 warning." }
    if ($catalogWarnings[0].Code -ne "KNOWN_ISSUE") { Add-Failure "Catalog risk note code mismatch." }

    $noisy = "Installing Google Chrome...`n|`n/`n-`n\`nSuccessfully installed."
    $cleanedNoisy = Remove-WingetterProgressNoise -Text $noisy
    if ($cleanedNoisy -notmatch "Installing Google Chrome") { Add-Failure "Progress noise removal lost meaningful line." }
    if ($cleanedNoisy -notmatch "Successfully installed") { Add-Failure "Progress noise removal lost success line." }
    if ($cleanedNoisy -match '^\|$') { Add-Failure "Progress noise removal did not collapse spinner characters." }
    if ($cleanedNoisy -notmatch "\[collapsed") { Add-Failure "Progress noise removal did not report collapsed count." }

    $progressBar = "Downloading...`n[=====>     ] 50%`n[==========>] 100%`nDone."
    $cleanedBar = Remove-WingetterProgressNoise -Text $progressBar
    if ($cleanedBar -notmatch "Downloading") { Add-Failure "Progress bar removal lost label." }
    if ($cleanedBar -notmatch "Done") { Add-Failure "Progress bar removal lost final status." }

    $emptyResult = Remove-WingetterProgressNoise -Text ""
    if ($emptyResult -ne "") { Add-Failure "Progress noise removal on empty input should return empty." }

    $meaningfulOnly = "Line one`nLine two"
    $cleanedMeaningful = Remove-WingetterProgressNoise -Text $meaningfulOnly
    if ($cleanedMeaningful -match "\[collapsed") { Add-Failure "Progress noise removal falsely reported collapsed lines on clean input." }

    $excerpt = Get-TextExcerpt -Text "Status: ok`n|`n/`n-`n\`nDone." -MaxLength 100
    if ($excerpt -match '^\|$') { Add-Failure "Get-TextExcerpt did not filter spinner lines." }
    if ($excerpt -notmatch "Status: ok") { Add-Failure "Get-TextExcerpt lost meaningful content." }

    $boundsDir = Join-Path ([System.IO.Path]::GetTempPath()) ("wingetter-bounds-test-" + [System.Guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path $boundsDir -Force | Out-Null
    try {
        $boundsPath = Join-Path $boundsDir "settings.json"
        $defaults = New-WingetterDefaultSettings
        if ($null -ne $defaults.WindowWidth) { Add-Failure "Default settings should have null WindowWidth." }
        if ($null -ne $defaults.WindowLeft) { Add-Failure "Default settings should have null WindowLeft." }

        $boundsSettings = New-WingetterDefaultSettings
        $boundsSettings.WindowLeft = -5000
        $boundsSettings.WindowTop = -5000
        $boundsSettings.WindowWidth = 1450
        $boundsSettings.WindowHeight = 920
        Save-WingetterSettings -Settings $boundsSettings -Path $boundsPath | Out-Null
        $reloaded = Get-WingetterSettings -Path $boundsPath
        if ($reloaded.WindowLeft -ne -5000) { Add-Failure "WindowLeft round-trip failed." }
        if ($reloaded.WindowWidth -ne 1450) { Add-Failure "WindowWidth round-trip failed." }

        $tooSmall = New-WingetterDefaultSettings
        $tooSmall.WindowWidth = 100
        $tooSmall.WindowHeight = 100
        Save-WingetterSettings -Settings $tooSmall -Path $boundsPath | Out-Null
        $reloadedSmall = Get-WingetterSettings -Path $boundsPath
        if ($reloadedSmall.WindowWidth -ne 100) { Add-Failure "Small bounds round-trip failed." }
    } finally {
        Remove-Item -Path $boundsDir -Recurse -Force -ErrorAction SilentlyContinue
    }

    $bootstrapLogPath = Join-Path ([System.IO.Path]::GetTempPath()) ("wingetter-bootstrap-test-" + [System.Guid]::NewGuid().ToString("N") + ".jsonl")
    try {
        Write-WinGetBootstrapLog -Path $bootstrapLogPath -Step "test" -Status "ok" -Message "bootstrap log smoke" -Data @{ ManualDownloads = "none" }
        $entry = Get-Content -Path $bootstrapLogPath -Raw | ConvertFrom-Json
        if ($entry.Step -ne "test" -or $entry.Data.ManualDownloads -ne "none") {
            Add-Failure "Write-WinGetBootstrapLog did not write the expected JSONL entry."
        }
    } finally {
        Remove-Item -Path $bootstrapLogPath -Force -ErrorAction SilentlyContinue
    }
}

# Run log pruning keeps the newest folders and the protected one, and leaves
# folders and files it didn't create alone.
$pruneRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("wingetter-prune-" + [System.Guid]::NewGuid().ToString("N"))
try {
    $runFolderNames = @("20261201-090000-000-aaaa-install", "20261202-090000-000-bbbb-upgrade", "20261203-090000-000-cccc-install", "20261204-090000-000-dddd-uninstall", "20261205-090000-000-eeee-download")
    foreach ($folderName in $runFolderNames + @("update-checks")) { [void](New-Item -ItemType Directory -Path (Join-Path $pruneRoot $folderName) -Force) }
    Set-Content -LiteralPath (Join-Path $pruneRoot "self-update-check.log") -Value "x" -Encoding ASCII
    $protectedFolder = Join-Path $pruneRoot $runFolderNames[0]
    $removedFolders = @(Remove-OldWingetterRunLogs -LogRoot $pruneRoot -Keep 2 -ProtectPaths @($protectedFolder))
    $leftNames = @(Get-ChildItem -LiteralPath $pruneRoot | ForEach-Object { $_.Name } | Sort-Object)
    $expectedLeft = @($runFolderNames[0], $runFolderNames[3], $runFolderNames[4], "self-update-check.log", "update-checks") | Sort-Object
    if (($leftNames -join ",") -ne ($expectedLeft -join ",") -or $removedFolders.Count -ne 2) {
        Add-Failure "Run log pruning left '$($leftNames -join ", ")' and removed $($removedFolders.Count) folders."
    }
} finally {
    Remove-Item -LiteralPath $pruneRoot -Recurse -Force -ErrorAction SilentlyContinue
}

# After an upgrade that exited 0 the installed version is read once from
# `winget list`. Captured output stands in for the before and after reads.
$listHeader = "Name            Id              Version Available Source`r`n------------------------------------------------------------`r`n"
$listBefore = $listHeader + "Mozilla Firefox Mozilla.Firefox 133.0.3 134.0     winget"
$listMoved = $listHeader + "Mozilla Firefox Mozilla.Firefox 134.0             winget"
$versionBefore = ConvertFrom-WinGetInstalledVersionOutput -Output $listBefore -PackageId "Mozilla.Firefox"
if ($versionBefore -ne "133.0.3") { Add-Failure "The installed version read from winget list was '$versionBefore'." }
$moved = Set-WingetterUpgradeVersionCheck -Result ([PSCustomObject]@{ Status = "SUCCESS"; Detail = "" }) -VersionBefore $versionBefore -VersionAfter (ConvertFrom-WinGetInstalledVersionOutput -Output $listMoved -PackageId "Mozilla.Firefox")
if ($moved.Status -ne "SUCCESS" -or $moved.VersionAfter -ne "134.0") {
    Add-Failure "An upgrade that moved the version should stay SUCCESS (got $($moved.Status), after '$($moved.VersionAfter)')."
}
$stuck = Set-WingetterUpgradeVersionCheck -Result ([PSCustomObject]@{ Status = "SUCCESS"; Detail = "" }) -VersionBefore $versionBefore -VersionAfter (ConvertFrom-WinGetInstalledVersionOutput -Output $listBefore -PackageId "Mozilla.Firefox")
if ($stuck.Status -ne "SUCCESS (version unchanged)" -or $stuck.Detail -ne "WinGet reported success but still lists 133.0.3. This app may install side by side.") {
    Add-Failure "An upgrade that left the version alone should read SUCCESS (version unchanged) (got $($stuck.Status): $($stuck.Detail))."
}
$restart = Set-WingetterUpgradeVersionCheck -Result ([PSCustomObject]@{ Status = "SUCCESS (restart needed)"; Detail = "" }) -VersionBefore "1.0" -VersionAfter "1.0"
if ($restart.Status -ne "SUCCESS (restart needed)") { Add-Failure "A restart-needed upgrade isn't judged on its version before the restart." }

if (Get-Command Remove-WingetterNewDesktopShortcuts -ErrorAction SilentlyContinue) {
    # A temp folder stands in for the desktop. An old app folder is stamped in
    # 2020 so only the app "installed" after the snapshot counts as touched.
    $shortcutRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("wingetter-shortcuts-" + [guid]::NewGuid().ToString("N"))
    $desk = Join-Path $shortcutRoot "Desktop"
    $oldApp = Join-Path $shortcutRoot "OldApp"
    $newApp = Join-Path $shortcutRoot "NewApp"
    $shell = New-Object -ComObject WScript.Shell
    try {
        foreach ($dir in @($desk, $oldApp)) { [void](New-Item -ItemType Directory -Path $dir -Force) }
        $oldExe = Join-Path $oldApp "old.exe"
        Set-Content -LiteralPath $oldExe -Value "old" -Encoding ASCII
        $longAgo = [datetime]::new(2020, 1, 1, 0, 0, 0, [DateTimeKind]::Utc)
        [System.IO.File]::SetCreationTimeUtc($oldExe, $longAgo); [System.IO.File]::SetLastWriteTimeUtc($oldExe, $longAgo)
        [System.IO.Directory]::SetCreationTimeUtc($oldApp, $longAgo); [System.IO.Directory]::SetLastWriteTimeUtc($oldApp, $longAgo)
        $makeLink = {
            param([string]$LinkPath, [string]$Target)
            $link = $shell.CreateShortcut($LinkPath)
            $link.TargetPath = $Target
            $link.Save()
        }
        & $makeLink (Join-Path $desk "Had before.lnk") $oldExe
        $snapshot = Get-WingetterDesktopShortcutSnapshot -Folders @($desk)
        $since = [datetime]::UtcNow

        [void](New-Item -ItemType Directory -Path $newApp -Force)
        $newExe = Join-Path $newApp "new.exe"
        Set-Content -LiteralPath $newExe -Value "new" -Encoding ASCII
        & $makeLink (Join-Path $desk "New App.lnk") $newExe
        & $makeLink (Join-Path $desk "Unrelated.lnk") $oldExe
        $results = @(Remove-WingetterNewDesktopShortcuts -Snapshot $snapshot -Folders @($desk) -SinceUtc $since -AdminFolders @())
        $byName = @{}
        foreach ($row in $results) { $byName[[string]$row.Name] = $row }

        if (!$byName.ContainsKey("New App") -or $byName["New App"].Status -ne "REMOVED" -or (Test-Path -LiteralPath (Join-Path $desk "New App.lnk"))) {
            Add-Failure "A new shortcut to an app written during the run should be removed."
        }
        if (!$byName.ContainsKey("Unrelated") -or $byName["Unrelated"].Status -ne "KEPT" -or !(Test-Path -LiteralPath (Join-Path $desk "Unrelated.lnk"))) {
            Add-Failure "A new shortcut to a folder the run didn't touch should be kept."
        }
        if ($byName.ContainsKey("Had before") -or !(Test-Path -LiteralPath (Join-Path $desk "Had before.lnk"))) {
            Add-Failure "A shortcut that was on the desktop before the run must not be touched."
        }

        # A shortcut Windows won't let us delete is reported, not fatal. The
        # read-only flag stands in for the shared desktop's admin-only ACL.
        $lockedLink = Join-Path $desk "Locked.lnk"
        & $makeLink $lockedLink $newExe
        Set-ItemProperty -LiteralPath $lockedLink -Name IsReadOnly -Value $true
        $locked = @(Remove-WingetterNewDesktopShortcuts -Snapshot $snapshot -Folders @($desk) -SinceUtc $since -AdminFolders @($desk) | Where-Object { $_.Name -eq "Locked" })
        if ($locked.Count -ne 1 -or $locked[0].Status -ne "SKIPPED" -or $locked[0].Detail -notlike "*needs administrator rights*" -or !(Test-Path -LiteralPath $lockedLink)) {
            Add-Failure "A shortcut on the shared desktop that can't be deleted should be logged as skipped for administrator rights."
        }
    } finally {
        [void][System.Runtime.InteropServices.Marshal]::ReleaseComObject($shell)
        Set-ItemProperty -LiteralPath (Join-Path $desk "Locked.lnk") -Name IsReadOnly -Value $false -ErrorAction SilentlyContinue
        Remove-Item -LiteralPath $shortcutRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
} else {
    Add-Failure "Remove-WingetterNewDesktopShortcuts is missing."
}

if ($failures.Count -gt 0) {
    Write-Host "WinGet runner validation failed:" -ForegroundColor Red
    foreach ($failure in $failures) {
        Write-Host " - $failure" -ForegroundColor Red
    }
    exit 1
}

Write-Host "WinGet runner validation passed."
