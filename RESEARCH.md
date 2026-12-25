# Research — Wingetter
Date: 2026-12-25. This replaces all earlier research.

Each finding carries one of four labels. **Verified** means the code, a live run or the cited page shows it. **Likely** means the evidence points that way but the failing case wasn't reproduced. **Assumption** and **Needs live validation** mean what they say.

## Executive Summary
Wingetter is a Windows PowerShell 5.1 + WPF app for setting up a PC. You pick from a curated catalog (710 apps, 39 categories, 10 built-in groups), review a preflight plan, and it runs `winget` installs or upgrades in a background runspace. Around that it has pins, profiles, a hashed profile gallery, exports (PS1, `winget import` JSON, `.winget` configuration), an offline download cache, a check-only update watcher, a source allow-list, diagnostics ZIPs and migration reports.

The 2026-12-24 pass found the catalog data and the reading of results to be the weak spots. Those are fixed on `main` and listed under Unreleased in the changelog: dead catalog IDs, misread exit codes, a launcher that depended on `main`, the WinGet channel label, locale-dependent parsing, the silent installed-scan failure, the slow `winget list` parser and a missing retry action. What's left sits at the edges. One export is rejected by winget itself, many failure codes still show as a bare number, a fresh or half-broken PC trips calls that the app doesn't guard, and several finished backend functions have no button.

Top opportunities, in priority order:
1. Make the `winget import` export valid. Every file Wingetter writes is refused by `winget import`, because `WinGetVersion` is written with a leading `v`.
2. Explain 18 more WinGet failure codes. Hash mismatch, failed download, no applicable installer, full disk and the rest show as FAILED with a number.
3. Pass the package's source on pin commands, and explain the Microsoft Store certificate error (`0x8A15005E`) that breaks source-less winget calls on freshly installed Windows 11.
4. Warn when the WinGet client is older than 1.29.280, the first release with the fix for CVE-2026-68821.
5. Tell users when a newer Wingetter is out. A saved launcher now stays on its own release, and nothing in the window mentions a newer one.
6. Compare this PC with a saved profile. `New-WingetterComplianceReport` already computes the answer and nothing calls it.
7. Give a stuck package a way out. A run waits on each winget process with no time limit.
8. Announce status changes to screen readers.
9. Find out what breaks under PowerShell 7. Microsoft deprecated Windows PowerShell 5.1 on 2026-11-17.
10. Finish the items already queued: elevation, uninstall, contribution rules with PR #2, and code signing.

## Product Map
- **Core workflows:**
  - Browse or search the catalog, select apps, review the preflight plan, run installs.
  - Update view: see installed apps that have updates, then run upgrades.
  - After a run with failures, send the failed packages back through the plan with "Retry failed (N)".
  - Save, load, import and export groups and profiles.
  - Offline cache and replay.
  - Diagnostics and migration-report export.
- **Personas:**
  - A person rebuilding their own PC (Ninite users).
  - Small IT or helpdesk staff who want a reviewed, repeatable setup with evidence but no agent or server.
  - Privacy- or policy-minded admins who need a source allow-list.
- **Platforms and distribution:**
  - Windows 10/11, Windows PowerShell 5.1, MIT.
  - Two ways to get it:
    - `Wingetter.exe`: PS2EXE 1.0.18, unsigned, the only v6.3.0 release asset.
    - `Wingetter.ps1`, linked from `main` in the README. With no `src\` folder beside it, it downloads 14 modules and `catalog/winget.json`, asks for the files of its own release tag first, and checks each one against SHA256 values embedded in the launcher.
- **Integrations and data flows:**
  - `winget.exe` for install, upgrade, list, show, pin, source and download.
  - The optional `Microsoft.WinGet.Client` module for the installed scan. When the module is missing or fails, the scan falls back to `winget list`, and a failed scan keeps the last good one.
  - `%APPDATA%\Wingetter` holds settings, policies, groups, logs and caches.
  - Network: icons ship in `catalog/icons.zip`, and Google's favicon service is asked only for apps the pack lacks and only when **Fetch missing app icons from Google** is on (changed 2026-12-25). `raw.githubusercontent.com` serves the launcher's modules, catalog and icon pack, and the release manifest that the update notice and the diagnostics bundle read, and whatever winget itself contacts. There is no telemetry.

## Competitive Landscape
- **UniGetUI (Devolutions/UniGetUI, MIT, 27,981 stars; v2027.1.0 on 2026-12-09)**
  - *Strengths:* covers many package managers; per-package ignored updates and saved install options. v2027.1.0 names the program that blocks an update and offers to close it, and holds back unattended WinGet updates "when the installed program might not be the same app as the package". Its settings include "Only show updates that are at least the specified number of days old" and a warning "when the installer URL host changes between the installed version and the new version".
  - *Learn:* in-use handling, a minimum age for updates, the installer-host warning.
  - *Avoid:* telemetry that is on by default (its privacy page says the first-run banner's buttons "only dismiss" it), and showing updates winget can't install (issue #5597, 2026-10-24).
- **ChrisTitusTech/winutil (PowerShell WPF, MIT, 69,011 stars; release 26.12.13 on 2026-12-13)**
  - *Strengths:* the closest architectural analog. `Install-WinUtilProgramWinget.ps1` groups winget exit codes, including `$adminContextProhibited = -1978335107`. PR #5199 (closed 2026-11-03) bundles a 48 px icon per app after the favicon service returned the GitHub logo or a globe for some apps.
  - *Learn:* bundled icons.
  - *Avoid:* fixing dead IDs by hand after users hit them (PR #5270, OpenCode's ID).
- **Winget-AutoUpdate (Romanitho, MIT, 2,071 stars; v2.12.0 on 2026-05-11, v3.0.0-1 prerelease on 2026-09-08)**
  - *Strengths:* allow and block lists with wildcards, a metered-network guard, a locale setting for installs.
  - *Avoid:* unattended installs and the "update deadline prompt system" its 3.0 prerelease adds. Wingetter's watcher is check-only on purpose.
- **winget-tui (shanselman, 504 stars; v0.15.1 on 2026-12-01) and wintui (kts982, 43 stars; v2.12.1 on 2026-11-01)**
  - *Strengths:* winget-tui v0.15.0 added batch uninstall from the installed list. wintui's v2.12.1 notes explain two codes users mix up ("`0x8A150019` means "this action requires administrator privileges", and `0x8A150056` means the installer refuses to run elevated"), warn that winget can drop a portable package from PATH on upgrade, and describe elevation under Administrator protection.
  - *Learn:* scope-aware uninstall, plain-language elevation results.
- **AltairAppStore (dcryptoniun, 114 stars, created 2026-11-30; v0.6.3 on 2026-12-20)**
  - *Strengths:* a "Review Update Plan" step that shows "versions, source, scope, UAC, running apps, installer-host changes" before a batch upgrade. That is the same idea as Wingetter's preflight plan, with more columns.
  - *Learn:* scope and running-app columns in the plan.
  - *Avoid:* three releases in four days (v0.6.1 to v0.6.3). A setup tool earns trust by being boring.
- **OpenWin (fsamod, 37 stars) and AppForge (eliron8565/Better-then-ninite, 1 star)**
  - *Strengths:* OpenWin shows the date its catalog was last checked and "links to a pre-filled issue report for broken packages". AppForge's README says it was "inspired by features in UniGetUI, Patch My PC, winstall and Wingetter", and that when it imports a list "Unmatched apps are reported rather than fabricated".
  - *Learn:* the catalog check date and the report link.
- **WinGet Studio (microsoft/winget-studio, 73 stars; last release v0.100.329.0 on 2025-12-02)**
  - *Strengths:* Microsoft's own GUI for writing WinGet Configuration files.
  - *Learn:* nothing to copy yet. Its README says "This software should be considered experimental."
- **Homebrew Bundle (adjacent, macOS and Linux)**
  - *Strengths:* `brew bundle check` answers "does this machine match the file?" without changing anything, and `brew bundle cleanup` deals with what the file doesn't mention.
  - *Learn:* the check. Wingetter has the function and no button for it.
- **Ninite and Nintune**
  - *Strengths:* Nintune ($1 per machine per year) sells checkboxes to "disable apps' built-in auto updaters, stop desktop shortcuts from being created, or force apps to exit in order to be updated", but only for its Ninite-backed apps. Its page says its WinGet apps "don't have all the great features of Ninite apps" and calls WinGet uninstall "particularly spotty".
  - *Learn:* those paid checkboxes mark what a free tool can add.
- **Patch My PC Home Updater (free for non-commercial use)**
  - *Strengths:* bulk updates and uninstalls for a fixed app list. Its 5.4.6.2 notes (15-Dec-2026) fix "a compatibility issue where Windows 11 Smart App Control could prevent Home Updater from launching".
  - *Learn:* Smart App Control is now a launch problem for unsigned tools, not only a warning.
- **NinjaOne, PDQ, Chocolatey for Business, Intune**
  - *Strengths:* paid fleet tools. NinjaOne's WinGet patching doc says "If the manufacturer does not provide the release date, NinjaOne will use the first detected date instead" and "WinGet does not support force close". Chocolatey keeps pin reasons for its business edition.
  - *Learn:* first-detected date as the fallback for an update age rule.
  - *Avoid:* agents, remote push, deadlines.
- **Endstate GUI (143 stars) and Wingetix (65 stars)**
  - *Strengths:* Endstate verifies a machine against a manifest. Wingetix handles MSI 1603 failures and advertises no telemetry.
- **winstall.app**
  - *Strengths:* a web pack builder whose data refreshes from the winget index "every 15 minutes".
  - *Avoid:* accounts and ads.
- **Microsoft Dev Home**
  - Archived on GitHub. `winget configure` remains Microsoft's setup path, and Wingetter already exports `.winget` files.

## Reported Issues
- **#1 "Improve search speed"** (opened 2026-09-19): fixed in v6.3.0 and closed as completed on 2026-12-11. The roadmap's "first key of a broad search" item is the follow-up.
- **PR #2 "Add Klakk to the Music & Audio catalog"** (opened 2026-12-08, open):
  - It has had no comment or review for 17 days as of 2026-12-25.
  - It was written against the 765-app catalog (it sets the counts to 766) and touches `README.md`, `Wingetter.ps1` and `catalog/winget.json`, so it no longer applies to the 710-app catalog on `main` without a rebase.
  - The catalog check now requires every `iconUrl` to be the favicon URL for its `iconDomain`, which settles the mechanical objection the last pass raised about this PR's icon.
  - The README's Contributing section still shows the old `@{ Name; WingetId; Icon }` entry format, so the contributor had no rules to follow.
  - Whether a paid app with a trial, submitted by its own developer, belongs in the catalog is the owner's call.
- **Discussions:** enabled, 0 threads.

## Security, Privacy, and Reliability
- **The `winget import` export is invalid (Verified, live run on 2026-12-25 with WinGet 1.30.320)**
  - `Export-GroupAsWinGetJSON` (`src\Wingetter.Groups.ps1`) writes `WinGetVersion` straight from `winget --version`, which prints `v1.30.320`.
  - winget's `packages.schema.2.0.json` requires `^[0-9]+\.[0-9]+\.[0-9]+(\-preview)?$` for that field. `winget import` answered "JSON file is not valid", exit `-1978335178` (`0x8A150036`).
  - The same file without `WinGetVersion` imported cleanly (exit 0). winget's own export writes `"WinGetVersion" : "1.30.320"`.
  - The export also writes every package under a hard-coded `winget` source, whatever `SourceName` the group entry carries (Verified by reading the code).
  - No test passes an exported file to winget or checks it against the schema. Upstream, the same opaque message is the subject of winget-cli #6445 (closed 2026-08-23 without a stated cause), so users can't tell from the error what is wrong.
- **Failure codes without an explanation (Verified)**
  - `$Script:WinGetExitCodeTable` (`src\Wingetter.WinGet.ps1`) has 17 rows. Upstream `returnCodes.md` documents more that a setup run can meet: `0x8A150008` download failed, `0x8A150010` no applicable installer, `0x8A150011` hash mismatch, `0x8A150019` command requires administrator, `0x8A15005E` pinned certificate mismatch, `0x8A150068` package is pinned, `0x8A15008E` upgrade uses a different install technology, `0x8A150104` missing dependency, `0x8A150105` disk full, `0x8A150106` not enough memory, `0x8A150107` no network, `0x8A150108` contact support, `0x8A15010D` another version installed, `0x8A15010E` higher version installed, `0x8A150110` dependencies failed, `0x8A150112` invalid parameter, `0x8A150113` system not supported, `0x8A150114` installer can't upgrade in place.
  - Hash mismatches are common and can last. winget-pkgs #416541 (Sysinternals Suite, opened 2026-08-12) is still open with 16 comments, the latest asking "Why this issue still not fixed???".
- **Fresh Windows 11 and the Store certificate error (Likely)**
  - A 2026-01-26 r/sysadmin post documents `0x8a15005e : The server certificate did not match any of the expected values` on newly deployed Windows 11 25H2, raised as "Failed when searching source: msstore" by `winget pin add --id` and by upgrades. Commenters report it on fresh installs and on 24H2. Updating App Installer fixes it, and some avoid it with `--source winget`.
  - Wingetter passes `--source` on install, upgrade, show and download. `Invoke-WinGetPinOperation` and `Get-WinGetPinStatus` don't (Verified by reading the code), and `winget pin add`, `pin list` and `pin remove` all accept `-s,--source` on 1.30.320 (Verified with `--help`).
  - Not reproduced here: this PC's App Installer is current.
- **Old WinGet clients (Verified)**
  - CVE-2026-68821 is an elevation-of-privilege flaw in Windows Package Manager. Microsoft's advisory says an attacker "could gain SYSTEM privileges". A winget-cli maintainer wrote on 2026-08-21 that "v1.29.280+ has the fix" (issue #6476).
  - `Get-WinGetClientReadiness` only calls a client "Old" below 1.28.190, the oldest release in `$Script:WinGetKnownStableVersions`. A 1.28.240 client gets no warning.
- **A package that never returns (Verified by reading the code)**
  - `Invoke-WinGetPackageOperation` loops until the winget process exits or the user cancels the whole run. There is no time limit and no way to skip one package.
  - Upstream reports of silent hangs: winget-cli #6506 (hangs after "Starting:", 2026-09-04) and #6677 (a large download over a throttled proxy stalls with no error, 2026-11-11).
- **Upgrades that report success and change nothing (Likely)**
  - Nothing re-reads the installed version after an upgrade. `Get-WinGetInstalledVersion` is only called for the details panel.
  - A 2026-07-30 MSEndpointMgr review of winget says "Products that legitimately install side-by-side (VC++ Redistributables, .NET runtimes) can trap winget upgrade --all in perpetual reinstalls". winget-cli #6602 shows an upgrade installing a second instance.
- **Elevation (Verified by Grep)**
  - Nothing detects whether Wingetter is elevated: no `IsInRole`, `WindowsPrincipal` or `TokenElevation` in `src\`.
  - Microsoft Learn's winget overview: "When running WinGet without administrator privileges, some applications may require elevation to install", so a non-elevated run prompts per installer.
  - An elevated run meets winget's admin-context limits. WinGet 1.29.290's notes list "Block admin uninstall of user package"; #6754 asks to revert those blocks; #6701 reports user-scope portable upgrades failing; under Administrator protection, machine-scope installs aren't matched between the user and the elevated account (#6688).
  - The exit-code table already explains `0x8A15007D` and `0x8A150056`. The plan and diagnostics still say nothing about elevation.
  - `Microsoft.WinGet.Client` fails in an elevated session on 1.29.380 (#6560, open, 6 thumbs-up). Wingetter's scan already falls back to `winget list` there.
- **Supply-chain signals around winget**
  - A manifest passed review while pointing at "an unofficial, unauthorized third-party GitHub repository" (winget-pkgs #354250, JDownloader, 2026-03-31, closed 2026-04-08). Verified.
  - Cycode reported a token leak in winget-pkgs moderation tooling and says "Microsoft has since patched this vulnerability" (2026-11-18). The researcher's claim; Likely.
  - Compass Security showed that `.winget` configuration files run without a Mark of the Web check (March 2026). Wingetter writes `.winget` files and never applies one (Verified by Grep: no `configure` call in `src\`).
  - Users still pick winget to stay away from fake download pages: "I've started using winget to install my apps for exactly this reason" (Hacker News, 2026-02-14). The same thread worries that "the next "update all" will install whatever".
  - Devolutions' 2026-11-27 write-up on fake ads aimed at admin tools notes that "software that installs and updates other software carries high system trust".
- **Release integrity**
  - `Wingetter.exe` is an unsigned PS2EXE build. Smart App Control's FAQ says there is "no way to bypass Smart App Control protection for individual apps", and both UniGetUI and Patch My PC shipped Smart App Control fixes in December 2026. PS2EXE builds also draw antivirus detections (PS2EXE #153 "EXE Trigger AV quarantine", #103).
  - SignPath Foundation's terms require a published code signing policy, multi-factor authentication for the team, and that the software "already be released in the form that should be signed". Its GitHub integration expects builds on GitHub-hosted runners.
  - Copies of the v6.3.0 `Wingetter.ps1` saved before this work read their modules from `main` and check them against their own frozen hashes, so they stop starting once `src\` changes (Verified by reading the v6.3.0 launcher). The launcher on `main` asks for its own tag first. Only a new release gives script users a copy that lasts.
- **Windows PowerShell 5.1 is deprecated (Verified)**
  - KB5137172 (published 2026-11-17): "Windows Server 2025 and Windows 11, version 26H2 are the last versions of Windows to include PowerShell 5.1 enabled by default." The next Windows version ships it as a Feature on Demand, and a later one drops it.
  - Wingetter's launcher says `#Requires -Version 5.1` and has no edition check, the update watcher's task runs `powershell.exe`, and PS2EXE's README says it "can only compile Powershell 5.1 compatible scripts". Whether the window runs under PowerShell 7 is untested (Needs live validation).
- **Privacy**
  - Google favicon requests are opt-in since the icon pack landed (2026-12-25). `www.google.com/s2/favicons` answers with a 301 to a `gstatic.com/faviconV2` address.
  - `Get-WingetterSelfUpdateStatus` fetches `release/manifest.json` from `raw.githubusercontent.com`, and only when the user exports a diagnostics bundle.
- **Disk use (Verified by reading the code)**
  - `New-WingetterRunLogDirectory` creates a folder under `%APPDATA%\Wingetter\logs` before the plan dialog opens, so a cancelled review leaves an empty folder. Update-check logs are trimmed to a keep count in `src\Wingetter.UpdateWatcher.ps1`. Run logs are never removed.

## Architecture Assessment
- **Built but not reachable from the app.** Tests cover these functions, and Grep of `src\Wingetter.Ui.ps1` finds no caller:
  - `New-WingetterComplianceReport`, `Export-WingetterRunLockfile` and `Compare-WingetterLockfile` (`src\Wingetter.Groups.ps1`)
  - `Get-WingetterPackageRiskWarnings` (`src\Wingetter.WinGet.ps1`)
  - `Get-WingetterSourcePolicyDrift` (`src\Wingetter.Sources.ps1`)
  - the uninstall adapter and plan path (`src\Wingetter.Sources.ps1`; `New-WingetterRunPlan -Action uninstall`). Grep for "uninstall" in the UI file finds nothing.
  - `Register-WingetterUpdateWatcherTask`, reachable only from `tools\Register-UpdateWatcher.ps1` in a repo checkout
  - `Get-WingetterSelfUpdateStatus` (`src\Wingetter.App.ps1`), called only by the diagnostics bundle

  Wire each one in or delete it. Unused code with passing tests reads as shipped features.
- **Size:** `src\Wingetter.Ui.ps1` is 7,134 lines. New work should keep logic in the modules with thin WPF handlers.
- **Catalog list:** rows are `Border`/`Grid` children of a plain `StackPanel` per category. Microsoft Learn says virtualization is lost when "item containers are added directly to the ItemsControl", which bears on the first-key search item.
- **Settings:** `New-WingetterDefaultSettings` keeps the icon mode, the icon cache age, the window bounds and the update sort. The run options (`SilentCheck`, `AcceptCheck`, `IncludePinnedCheck`) reset on every launch.
- **Accessibility:** the XAML has 20 `AutomationProperties.Name` attributes, generated rows get names in code, and `tools\Test-VisualAccessibility.ps1` enforces them. There is no live region, so a screen reader isn't told when the status or progress text changes. WPF has supported `AutomationProperties.LiveSetting` since .NET Framework 4.7.1. Nothing reads `SystemParameters.HighContrast`, and the XAML sets 61 colors as literals.
- **Tests:** `tools\Invoke-Validation.ps1` runs 20 checks, the catalog ID check among them. Gaps:
  - no test passes an exported import file to winget or its schema
  - nothing runs under PowerShell 7
  - the self-update status is never exercised against the real manifest
- **Docs and repo:**
  - README "Contributing" still describes `@{ Name; WingetId; Icon = "${f}domain" }` entries. The catalog is JSON.
  - `work\` holds 52 tracked files, about 10 MB of design mockups and old smoke screenshots. Nothing in `README.md`, `src\` or `tools\` refers to them, and the UI smoke writes to the temp folder.
- **i18n:** `src\Wingetter.Ui.ps1` has 6 `Get-WingetterString` calls, so translation stays impractical until strings are extracted. Parsed winget calls ask for English output on 1.30 and later.
- **Deliberately not planned:**
  - A plugin API. The catalog JSON, groups and the profile gallery are the extension points.
  - Mobile. This is a Windows desktop tool.
  - Multi-user features beyond the elevation work. State is per user under `%APPDATA%`.

## Rejected Ideas
- **Elevating once per batch (gsudo style):** winget restricts admin-context operations on user-scope packages (winget-cli #6754, #6701), Administrator protection splits the elevated profile (#6688), and UniGetUI #5843 shows gsudo still prompting more than once. Detect and explain elevation first.
- **Telemetry or usage analytics:** UniGetUI's on-by-default telemetry needs a privacy page to explain. Wingetter's lack of it is a selling point.
- **Scheduled auto-install of updates, and update deadlines:** the watcher is check-only by design. Winget-AutoUpdate 3.0's "update deadline prompt system" and Nintune fill that niche.
- **Replacing the running exe with a downloaded update:** the exe is unsigned, so a silent swap would be the least trustworthy thing the app does. A notice with a link is enough.
- **More package managers:** UniGetUI covers that ground with a far larger team. Wingetter's value is the reviewed, curated run.
- **`--include-unknown` on upgrades by default:** winget-cli #6602 shows it installing a second instance.
- **A button to ignore a hash mismatch:** the mismatch is the protection working. winget-pkgs #416541 shows how long one can last, and the right answer is to say so.
- **Applying `.winget` files inside Wingetter:** Compass Security's write-up shows why running one unreviewed is risky. Exporting stays; applying is winget's job.
- **Pin reasons and pin expiry:** Chocolatey keeps pin reasons for its business edition, and winget pins have no note field to store one in.
- **Translations now:** only 6 strings go through `Get-WingetterString`.
- **WinGet MCP server integration:** it serves AI agents (Microsoft Learn "WinGet MCP server"), not a reviewed-install GUI.
- **Parsing `winget list` JSON:** the PR that adds it (winget-cli #6346) is still open, as is the request (#184, 56 thumbs-up). Keep `Microsoft.WinGet.Client` as the structured path.
- **"Download everything, then install" mode (UniGetUI #4533):** the offline cache already covers it.
- **Surfacing `Get-WingetterPackageRiskWarnings` as it is:** its patterns are substring matches and its fixture is hand-written. winget-cli #6107 shows how contested the "PUA" label is. Rework it or delete it.
- **Fleet agent or remote push (PDQ, NinjaOne, Intune):** this would change the product.

## Sources
WinGet platform:
- https://github.com/microsoft/winget-cli/releases/tag/v1.30.320
- https://github.com/microsoft/winget-cli/releases/tag/v1.29.290
- https://github.com/microsoft/winget-cli/releases/tag/v1.29.280
- https://raw.githubusercontent.com/microsoft/winget-cli/master/doc/windows/package-manager/winget/returnCodes.md
- https://raw.githubusercontent.com/microsoft/winget-cli/v1.30.320/schemas/JSON/packages/packages.schema.2.0.json
- https://learn.microsoft.com/en-us/windows/package-manager/winget/
- https://learn.microsoft.com/en-us/windows/package-manager/winget/import
- https://learn.microsoft.com/en-us/windows/package-manager/winget/mcp-server-overview
- https://www.powershellgallery.com/api/v2/FindPackagesById()?id='Microsoft.WinGet.Client'

WinGet issues:
- https://github.com/microsoft/winget-cli/issues/6476
- https://github.com/microsoft/winget-cli/issues/6445
- https://github.com/microsoft/winget-cli/issues/6506
- https://github.com/microsoft/winget-cli/issues/6677
- https://github.com/microsoft/winget-cli/issues/6602
- https://github.com/microsoft/winget-cli/issues/6560
- https://github.com/microsoft/winget-cli/issues/6754
- https://github.com/microsoft/winget-cli/issues/6701
- https://github.com/microsoft/winget-cli/issues/6688
- https://github.com/microsoft/winget-cli/issues/6363
- https://github.com/microsoft/winget-cli/issues/2999
- https://github.com/microsoft/winget-cli/issues/6178
- https://github.com/microsoft/winget-cli/issues/1545
- https://github.com/microsoft/winget-cli/issues/6068
- https://github.com/microsoft/winget-cli/issues/1045
- https://github.com/microsoft/winget-cli/issues/6107
- https://github.com/microsoft/winget-cli/issues/184
- https://github.com/microsoft/winget-cli/pull/6346
- https://github.com/microsoft/winget-cli/pull/6730
- https://github.com/microsoft/winget-pkgs/issues/354250
- https://github.com/microsoft/winget-pkgs/issues/416541

Windows platform and signing:
- https://support.microsoft.com/en-us/servicing/os/windows/docs/2026/11/kb5137172-windows-powershell-5-1-deprecation
- https://api.msrc.microsoft.com/sug/v2.0/en-US/vulnerability/CVE-2026-68821
- https://support.microsoft.com/en-us/windows/security/threat-malware-protection/smart-app-control-frequently-asked-questions
- https://learn.microsoft.com/en-us/windows/security/application-security/application-control/administrator-protection/
- https://learn.microsoft.com/en-us/dotnet/framework/whats-new/whats-new-in-accessibility
- https://learn.microsoft.com/en-us/dotnet/api/system.windows.systemparameters.highcontrast
- https://learn.microsoft.com/en-us/dotnet/desktop/wpf/advanced/optimizing-performance-controls
- https://signpath.org/terms
- https://docs.signpath.io/trusted-build-systems/github
- https://raw.githubusercontent.com/MScholtes/PS2EXE/master/README.md
- https://github.com/MScholtes/PS2EXE/issues/153
- https://github.com/MScholtes/PS2EXE/issues/103

Competitors:
- https://github.com/Devolutions/UniGetUI/releases/tag/v2027.1.0
- https://raw.githubusercontent.com/Devolutions/UniGetUI/main/src/Languages/lang_en.json
- https://github.com/Devolutions/UniGetUI/issues/5597
- https://github.com/Devolutions/UniGetUI/issues/5843
- https://github.com/Devolutions/UniGetUI/issues/4533
- https://github.com/Devolutions/UniGetUI/issues/4528
- https://docs.devolutions.net/unigetui/guides/understand/privacy
- https://raw.githubusercontent.com/ChrisTitusTech/winutil/main/functions/private/Install-WinUtilProgramWinget.ps1
- https://github.com/ChrisTitusTech/winutil/pull/5199
- https://github.com/ChrisTitusTech/winutil/pull/5270
- https://raw.githubusercontent.com/Romanitho/Winget-AutoUpdate/main/README.md
- https://github.com/Romanitho/Winget-AutoUpdate/releases/tag/v3.0.0-0
- https://github.com/shanselman/winget-tui/releases/tag/v0.15.0
- https://github.com/kts982/wintui/releases/tag/v2.12.1
- https://raw.githubusercontent.com/dcryptoniun/AltairAppStore/main/README.md
- https://raw.githubusercontent.com/fsamod/openwin/main/README.md
- https://raw.githubusercontent.com/eliron8565/Better-then-ninite/main/README.md
- https://raw.githubusercontent.com/microsoft/winget-studio/main/README.md
- https://raw.githubusercontent.com/substrate-systems/endstate-gui/main/README.md
- https://raw.githubusercontent.com/joselyky/Wingetix/main/README.md
- https://github.com/microsoft/devhome
- https://winstall.app/about

Commercial and adjacent:
- https://ninite.com/nintune
- https://patchmypc.com/home-updater-release-notes
- https://patchmypc.com/product/home-updater/
- https://www.ninjaone.com/docs/patch-management/winget/
- https://raw.githubusercontent.com/chocolatey/docs/master/src/content/docs/en-us/choco/commands/pin.mdx
- https://raw.githubusercontent.com/Homebrew/brew/main/docs/Brew-Bundle-and-Brewfile.md
- https://mpm.run/cooldown/

Community and security:
- https://old.reddit.com/r/sysadmin/comments/1qn1csw/solution_winget_certificate_error_0x8a15005e/
- https://hn.algolia.com/api/v1/items/47014995
- https://msendpointmgr.com/2026/07/30/is-winget-enterprise-ready/
- https://devolutions.net/blog/malvertising-how-fake-ads-target-sysadmin-tools/
- https://blog.compass-security.com/2026/03/winget-desired-state-initial-access-established/
- https://cycode.com/blog/winget-zero-click-supply-chain-vulnerability/

## Open Questions
- **Release v6.4.0.** The unreleased fixes are user-facing, and script users need a release that carries `Wingetter.ps1` as an asset before the README can link to a copy that lasts. This waits on the owner.
- **PR #2 and the catalog's inclusion policy:** paid or trial software, developer-submitted entries, unsigned installers. The owner's call. The roadmap item covers the written rules and the reply.
- **A minimum age before an update is offered.** winget-cli #6178 asks for it (26 thumbs-up) and UniGetUI shipped it (#4528, closed 2026-04-16). The 1.30.320 notes include the `ReleaseDate` backport (PR #6730). NinjaOne falls back to the first-detected date, and mpm's documentation calls the manifest date "author-supplied too and no sounder". Before planning it, check whether Windows PowerShell 5.1 can read a release date for an available version, or settle for first-detected.
- **An installer-host warning in the plan.** UniGetUI and AltairAppStore show one, and winget-pkgs #354250 is the case for it. It needs a stored baseline per package and a `winget show` per package at plan time, which would slow the review of a large selection.
- **Packages outside the catalog.** The Installed and Updates pages only know the 710 catalog IDs. Showing everything winget sees would move Wingetter toward UniGetUI and into the mis-identification problem in winget-cli #6475.
- **Does the Store certificate failure also hit pin calls that carry `--source winget`?** The Reddit thread disagrees with itself. It needs a PC in that state.
- **Will SignPath Foundation accept a PS2EXE-wrapped script?** Their terms don't say. Ask before building the workflow.
