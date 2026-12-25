# Research — Wingetter
Date: 2026-12-24. This replaces all earlier research.

## Executive Summary
Wingetter is a Windows PowerShell 5.1 + WPF app for setting up a PC. You pick from a curated catalog (765 apps, 39 categories, 10 built-in groups), review a preflight plan, and it runs `winget` installs or upgrades in a background runspace. Around that it has pins, profiles, a hashed profile gallery, exports (PS1, `winget import` JSON, `.winget` configuration), an offline download cache, a check-only update watcher, a source allow-list, diagnostics ZIPs and migration reports.

The code base is careful: atomic state writes, hash-pinned launcher downloads, locale fixtures and an 18-check validation suite. The weakest part is the data and the edge where results are read: 17.8% of the catalog no longer resolves in the winget source, several winget exit codes are misread, and the version tables are frozen at mid-2026 winget releases. The best return comes from making the catalog and run results truthful before adding features.

Top opportunities, in priority order:
1. Fix the 136 of 765 catalog IDs that are missing from the winget community source as of 2026-12-24. Six of the ten built-in groups and one gallery profile contain one.
2. Make validation reject a dead ID. Today the existence check is opt-in and looks at 25 apps per run.
3. Classify winget exit codes from the upstream table. `0x8A15002A` (invalid manifest) is currently reported as "UP TO DATE", and reboot-required and app-in-use results are reported as plain failures.
4. Download the launcher's modules from its own release tag instead of `main`, so a saved `Wingetter.ps1` keeps working after the next source change.
5. Fix the WinGet channel label. Stable 1.29.280 and newer, including the current stable 1.30.320, are shown as "Prerelease". Also move the source-priority gate to 1.30.
6. Route the startup icon loader through one hardened download helper.
7. Pass `--output-locale en-US` on parsed winget calls (1.30+), so package details work on non-English Windows.
8. Report installed-scan failures and fall back to the last good scan, and remove the per-line, per-catalog-ID function calls in the `winget list` fallback parser.
9. Add retry-failed, elevation awareness and uninstall on top of backend code that already exists.

## Product Map
- **Core workflows:**
  - Browse or search the catalog, select apps, review the preflight plan, run installs.
  - Update view: see installed apps that have updates, then run upgrades.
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
    - `Wingetter.ps1` linked from `main`. When there is no `src\` folder beside it, it downloads 14 modules and `catalog/winget.json` from `raw.githubusercontent.com/.../main/` and checks them against SHA256 values embedded in the launcher (`Wingetter.ps1` `Get-WingetterModuleDirectory`).
- **Integrations and data flows:**
  - `winget.exe` for install, upgrade, list, show, pin, source and download.
  - The optional `Microsoft.WinGet.Client` module for the installed scan. It is only installed by the WinGet repair path (`Install-WinGet`, `src\Wingetter.WinGet.ps1`), so most users fall back to `winget list`.
  - `%APPDATA%\Wingetter` holds settings, policies, groups, logs and caches.
  - Icons come from Google's favicon service, one request per app domain on first launch and again when the 30-day icon cache (`IconCacheTtlDays`) expires, unless Private icon mode is on. The default is off (`New-WingetterDefaultSettings`, `src\Wingetter.Common.ps1`).

## Competitive Landscape
- **UniGetUI (Devolutions/UniGetUI, MIT; v2027.1.0 on 2026-12-09)**
  - *Strengths:* covers many package managers; per-package ignored updates and saved install options; can ask for administrator rights once per batch. Since 2027.1.0 it names the program that blocks an update, offers to close it, and holds back unattended updates when the installed program may not be the same app.
  - *Learn:* in-use handling, per-package update holds, a history view that can show only failures.
  - *Avoid:*
    - Telemetry that is on by default. Its privacy page says the first-run banner's buttons "only dismiss" it.
    - An hourly update check.
    - UI churn. After the Devolutions acquisition was announced (discussion #4444, 2026-03-10), several issues objected to the new UI.
- **ChrisTitusTech/winutil (PowerShell WPF, MIT; release 26.12.13)**
  - *Strengths:* the closest architectural analog. It groups winget exit codes (already installed, reboot needed for 3010/1641/`-1978334967`, user-scope refusal `-1978335107`) in `Install-WinUtilProgramWinget.ps1`. PR #5199 (merged 2026-11-03 EST) bundles a 48 px icon per app because the favicon service returned wrong icons.
  - *Learn:* exit-code grouping, bundled icons.
  - *Avoid:*
    - Always running elevated. Its own source notes that elevated runs make every per-user app return `-1978335107`.
    - Fixing dead IDs by hand. PR #5270 replaced OpenCode's removed ID (`SST.opencode` → `Anomaly.OpenCode`) after the fact.
- **Winget-AutoUpdate (Romanitho, MIT; v2.12.0)**
  - *Strengths:* allow and block lists with wildcards, per-app mods and arguments, a user-context mode, a metered-network guard.
  - *Learn:* wildcard source and package rules, per-package `--locale` (its README notes that apps "revert to English" otherwise).
  - *Avoid:* unattended installs. Wingetter's watcher is check-only on purpose.
- **winget-tui (shanselman, v0.15.0 on 2026-11-07) and wintui (kts982)**
  - *Strengths:* batch uninstall from the installed list; scope shown and kept on upgrade; one UAC prompt per batch; a live preview of the exact winget command; a history filtered to failures; a "doctor" health check.
  - *Learn:* scope-aware uninstall, command preview in the plan, failed-only history.
- **winstall.app (now owned by Splashtop) and winget.run**
  - *Strengths:* web pack builders over the winget index.
  - *Learn:* their data refreshes from the live index ("every 15 minutes on weekdays"). The catalog should be checked against the same index.
  - *Avoid:* accounts and ads.
- **Ninite / Ninite Pro / Nintune**
  - *Strengths:* "skip any reboot requests" and "No toolbars". Nintune ($1 per machine per year, 17,620 WinGet apps) sells checkboxes to stop desktop shortcuts, force apps to exit before updating, and disable built-in auto-updaters, but only for its Ninite-backed apps (its WinGet apps "don't have all the great features of Ninite apps"), and admits WinGet uninstall is "particularly spotty".
  - *Learn:* those paid checkboxes mark what a free tool can add.
- **Patch My PC Home Updater (free)**
  - *Strengths:* about 500 apps; suppresses restarts, closes running programs, offers per-app skip and bulk uninstall.
  - *Learn:* restart and in-use handling count as basic features in this category.
- **PDQ Deploy, Chocolatey for Business, Intune Enterprise App Catalog**
  - *Strengths:* paid fleet tools. Intune documents a three-attempt, five-minute retry and restart-behavior options.
  - *Learn:* retry and restart policy are expected.
  - *Avoid:* fleet agent features.
- **Endstate GUI and Wingetix**
  - *Strengths:* Endstate does portable "reinstall your apps" manifests with a verify command. Wingetix retries per-machine MSI 1603 failures elevated and advertises no telemetry.
  - *Learn:* verify-against-manifest. Wingetter's `New-WingetterComplianceReport` already computes it, but nothing in the UI calls it.
- **Microsoft Dev Home**
  - Archived 2025-06-05, after its README said it "will be going away in May 2025". `winget configure` remains Microsoft's setup path, and Wingetter already exports `.winget` files.

## Reported Issues
- **#1 "Improve search speed"** (byteshaman, 2026-09-19): fixed in v6.3.0 and closed 2026-12-11 (completed). Don't reopen it. The roadmap's "first key of a broad search" item is the follow-up.
- **PR #2 "Add Klakk to the Music & Audio catalog"** (levindong2026, opened 2026-12-08, open, mergeable):
  - Klakk is a paid app with a three-day trial, submitted by its developer. The PR says the installer is unsigned. The ID `Klakk.Klakk` exists in the community index (1.4.5 on 2026-12-24).
  - Its `iconUrl` is the publisher's own `https://tryklakk.com/assets/images/logo.png`. Every other catalog entry uses the Google favicon URL. `iconUrl` takes precedence over `iconDomain` (`ConvertFrom-WingetterCatalogJsonText`, `src\Wingetter.Catalog.ps1`), so merging it would make every install with icons on contact a vendor server on first launch and whenever the 30-day icon cache expires.
  - The README's Contributing section gives no rules for including apps.
  - This is the only open outside contribution, and it is the trigger for the catalog-rules roadmap item.
- **Discussions:** enabled, 0 threads.

## Security, Privacy, and Reliability
- **Catalog rot (Verified 2026-12-24)**
  - 136 of 765 `wingetId` values are absent from `Public/index.db` in `https://cdn.winget.microsoft.com/cache/source2.msix`, which has 17,604 packages and an index write time of 2026-12-24.
  - About 71 have an obvious renamed successor in the index (name or ID-tail match), for example `MartiCliment.UniGetUI` → `Devolutions.UniGetUI`, `ProtonTechnologies.ProtonVPN` → `Proton.ProtonVPN`, `henrypp.simplewall` → `Henry++.simplewall`, `Zed.Zed` → `ZedIndustries.Zed`, `dbeaver.dbeaver` → `DBeaver.DBeaver.Community`. A few of those matches are spurious (Maven, PHP, Scala, FileZilla), so each needs review.
  - About 65 have no match: `Microsoft.Skype` (Skype retired 2025-05-05); `RustDesk.RustDesk` (removed from WinGet after an ESET PUA flag, 2026-03-25, see winget-cli #6107); `Scoop.Scoop`; `Gradle.Gradle`; and others.
  - The GitHub contents API confirmed that these manifest folders are absent from microsoft/winget-pkgs: RustDesk, Zed, Gradle, Scoop, FileZilla, Skype. For `MartiCliment/UniGetUI`, only `Pre-Release` remains.
  - Built-in groups with dead IDs: Python Developer, Creative Suite, Privacy & Security (2), System Admin, Streaming Setup, Office & Productivity. The `privacy-baseline` gallery profile also lists `ProtonTechnologies.ProtonVPN`.
  - Another 17 IDs differ from the index only by letter case (e.g. `tailscale.tailscale` vs `Tailscale.Tailscale`). Microsoft Learn says `--exact` checks case, so these may also fail (Needs live validation).
  - `New-WingetterRunPlan` marks a package UNRESOLVED only when its ID is empty, so a dead ID is planned as READY and fails at run time.
- **Exit-code misreads (Verified)**
  - `$Script:WinGetUpToDateExitCodes` (`src\Wingetter.WinGet.ps1`) maps `0x8A15002A` to "UPDATE_NOT_APPLICABLE". Upstream, `0x8A15002A` is `APPINSTALLER_CLI_ERROR_INVALID_MANIFEST`, and `UPDATE_NOT_APPLICABLE` is `0x8A15002B` (winget-cli `AppInstallerErrors.h` and `returnCodes.md`). The result is that an invalid manifest is reported as UP TO DATE. `tools\Test-WinGetRunner.ps1` pins the wrong mapping twice: the R-020 loop, and the Spanish fixture paired with `-1978335190`.
  - `Get-WinGetOperationStatus` applies its English text fallback ("already installed", …) before it checks for a non-zero exit, so a failed run whose output contains that text also reads as UP TO DATE (Likely).
  - Reboot-required (`0x8A150109`, `0x8A15010B`, installer 3010/1641), in-use (`0x8A150101`, `0x8A150103`, `0x8A150111`), install-in-progress (`0x8A150102`), no-package-found (`0x8A150014`) and admin-context (`0x8A15007D`) all fall through to FAILED. Grep over `src\` for reboot and restart found no reboot handling at all.
- **Launcher pinned to `main` (Verified by reading the code)**
  - `Get-WingetterModuleDirectory` always downloads from `raw.githubusercontent.com/SysAdminDoc/Wingetter/main/src`, but the hashes it checks are frozen into each copy of the launcher.
  - The first source commit after a user saves `Wingetter.ps1` makes their copy fail with a "SHA256 mismatch … after 3 attempts" error.
  - Raw URLs accept a tag: `.../v6.3.0/Wingetter.ps1` returned HTTP 200 on 2026-12-24.
  - The v6.3.0 release has no `Wingetter.ps1` asset; the README links `blob/main`.
- **Icon downloads (Verified)**
  - The startup loader (the `$iconScript` runspace block in `Show-WinGetInstallerGUI`, `src\Wingetter.Ui.ps1`) does not use `Save-WingetterIconDownload`, which is where the HTTPS-only check described in the v6.2.0 changelog lives. Neither the loader nor the helper caps the response size.
  - `Get-AppIcon`, the only caller of the checked helper, has no callers.
  - `tools\Test-Catalog.ps1` accepts any `^https?://` iconUrl.
  - No test covers icon downloads.
  - The catalog's hash pinning limits exposure to merged catalog changes, but the documented guard is missing on the path that runs.
- **Version tables frozen (Verified)**
  - `Get-WinGetClientReadiness` hard-codes `LatestStableVersion = "1.28.240"` and `LatestPrereleaseVersion = "1.29.280"`. GitHub releases show 1.29.280 (2026-06-24), 1.29.290 (2026-08-24), 1.29.380 (2026-09-21) and 1.30.320 (2026-12-08) as stable. Some prereleases carry no `-preview` suffix (1.30.310 on 2026-11-24, 1.29.250, 1.29.240), so a version-threshold rule cannot tell the channels apart. Every current user's tooltip and diagnostics therefore say "Prerelease", and `tools\Test-WinGetRunner.ps1` pins 1.29.280 as Prerelease.
  - `Test-WingetterWinGetSourcePrioritySupported` (`src\Wingetter.Sources.ps1`) emits `--priority` from 1.29.0. The 1.29.380 notes say source priority is "Experimental under `sourcePriority`; defaulted to disabled". It became generally available in 1.30, so exported `winget source add` commands can carry an argument a default 1.29 client rejects (Likely).
- **Locale (Verified by reading the code)**
  - `Get-WinGetShowField` parses English labels ("Publisher", "Installer Url", "Installer SHA256"), and `Get-WinGetPackageDetails` does not pass `--output-locale`. The two `source list` parsers (`ConvertFrom-WinGetSourceListText`, `ConvertFrom-WingetterWinGetSourceListText`) look for English `Name` and `Argument` headers. The `winget list` and `pin list` parsers work from ID tokens and do not depend on the display language.
  - On a non-English Windows display language, the details panel shows "Missing publisher metadata", "Missing installer type metadata" and similar for every package (Likely; Needs live validation).
  - winget 1.30 added `--output-locale` "on every command".
- **Installed scan**
  - A failed scan looks like an empty machine. The scan-done branch of the `$installedTimer` tick (`Show-WinGetInstallerGUI`) ignores the sentinel's `Error` and shows "Installed-app scan complete." `Get-WinGetInstalledCatalogPackages` writes `installed-cache.json` whatever the result, but nothing reads that file, so there is no last good state to show. When the `Microsoft.WinGet.Client` import fails first (the usual case), a non-zero `winget list` exit is never recorded, because `$errorMessage` already holds the import error. A broken winget day, like the 2026-10-23 Microsoft.PowerShell metadata bug in winget-cli #6613 that broke `winget list`, would show no Installed badges and no explanation.
  - The fallback parser `ConvertFrom-WinGetListText` calls `Find-WinGetPackageIdColumn` once per catalog ID for every output line, which is up to 765 × N function calls in Windows PowerShell 5.1. The repo's own notes record about 1 ms per call. This is Likely a cause of the slow installed badges; Needs live validation.
- **Elevation**
  - Nothing detects whether Wingetter is elevated (Grep for `IsInRole`, `WindowsPrincipal`, `RunAs`, `TokenElevation` found nothing).
  - A non-elevated run gets one UAC prompt per machine-scope installer (Microsoft Learn winget overview).
  - An elevated run now hits winget 1.30's admin-context limits on user-scope packages: `0x8A15007D`; #6754 asks to revert the elevated uninstall blocks; #6701 reports user-scope portable upgrades failing from a non-elevated terminal. With Administrator Protection on, an elevated winget runs under a separate account (#6688).
- **Privacy:** Google favicon requests (first launch, then every 30 days) are already on the roadmap. `www.google.com/s2/favicons` now answers with a 301 to `t0.gstatic.com/faviconV2`.
- **Release integrity:**
  - PS2EXE-built executables draw recurring antivirus false positives (PS2EXE issues #103 and #153; the maintainer calls it "the fate" of such programs).
  - The README already tells users to compare SHA256 values. Lookalike download sites are active for comparable tools (UniGetUI README warning; Check Point's 2026-07-27 report of 72 fake domains, reported by Windows Latest), so keeping the official URL and hash prominent matters.

## Architecture Assessment
- **Built but not reachable from the app.** Tests cover these functions, and Grep of `src\Wingetter.Ui.ps1` finds no caller:
  - `Get-WingetterRetryPackagesFromReport`, `New-WingetterComplianceReport`, `Export-WingetterRunLockfile` / `Compare-WingetterLockfile` (`src\Wingetter.Groups.ps1`)
  - `Get-WingetterPackageRiskWarnings` (`src\Wingetter.WinGet.ps1`)
  - `Get-WingetterSourcePolicyDrift` (`src\Wingetter.Sources.ps1`)
  - the uninstall adapter and plan path (`src\Wingetter.Sources.ps1` adapter `Uninstall`; `New-WingetterRunPlan -Action uninstall`)
  - the update-watcher task registration (`Register-WingetterUpdateWatcherTask`), which is only reachable from `tools\Register-UpdateWatcher.ps1` in a repo checkout and so not from the exe or the raw-script launch.

  Wire each one in or delete it. Unused code with passing tests reads as shipped features.
- **Stale working notes:** the repo's working notes say install/update/uninstall clicks build plans. The UI has no uninstall action (Grep "uninstall" in `src\Wingetter.Ui.ps1`: no matches).
- **Size:** `src\Wingetter.Ui.ps1` is 6,962 lines. New work should keep logic in the modules (`WinGet`, `Groups`, `Sources`) with thin WPF handlers.
- **Catalog list:** rows are built as `Border`/`Grid` children of a plain `StackPanel` per category (`Show-WinGetInstallerGUI`). WPF virtualization only applies when an `ItemsControl` generates its own containers (Microsoft Learn, "Optimizing performance: controls"), which bears on the existing first-key roadmap item.
- **Test gaps:**
  - No test covers icon downloads.
  - The exit-code tests pin a wrong HRESULT.
  - The readiness test pins a stable version as prerelease.
  - The catalog existence check (`Test-Catalog.ps1 -CheckWingetAvailability`) is opt-in, samples 25 IDs per run through `winget show`, and is not in `tools\Invoke-Validation.ps1`.
- **Docs:**
  - README "Contributing" still describes `@{ Name; WingetId; Icon = "${f}domain" }` module fallback entries. The v6.2.1 changelog says that duplicate PowerShell list was removed. `src\Wingetter.Catalog.ps1` has no such entries.
  - `work\smoke-*` holds 50 tracked v6.2.0-era screenshots.
- **i18n:** `src\Wingetter.Ui.ps1` has 6 `Get-WingetterString` calls, so translation remains impractical until strings are extracted.

## Rejected Ideas
- **Elevating once per batch (gsudo style) now:** winget 1.30 restricts admin-context operations on user-scope packages (`0x8A15007D`, winget-cli #6754, #6701), Administrator Protection splits the elevated profile (#6688), and UniGetUI #5843 shows gsudo still prompting more than once. Detect and explain elevation first (see roadmap).
- **Telemetry or usage analytics:** UniGetUI's on-by-default telemetry is a common complaint (Devolutions privacy page). Wingetter's lack of it is a selling point.
- **Scheduled auto-install of updates:** `src\Wingetter.UpdateWatcher.ps1` is check-only by design. WAU and Nintune fill that niche.
- **Translations now:** only 6 strings go through `Get-WingetterString`.
- **WinGet MCP server integration:** it serves AI agents (Microsoft Learn "WinGet MCP server"), not a reviewed-install GUI.
- **Parsing `winget list --format json`:** the PR (winget-cli #6346) is a draft and #184 is open. Keep `Microsoft.WinGet.Client` as the structured path.
- **"Download everything, then install" mode (UniGetUI #4533):** the offline cache plus `install-offline.ps1` already covers it.
- **Surfacing PUA, deprecated or no-license warnings from `Get-WingetterPackageRiskWarnings` as they are:** its patterns are substring matches (e.g. `(?i)…EOL…` also matches "geolocation"), and the PUA fixture is hand-written. winget handles flagged packages by removing them (RustDesk, #6107). Rework it or delete it rather than wiring it into the details panel.
- **Fleet agent or remote push (PDQ, Ninite Pro, Intune):** this would change the product. Wingetter is a local reviewed-run tool.

## Sources
WinGet platform:
- https://github.com/microsoft/winget-cli/releases/tag/v1.30.320
- https://github.com/microsoft/winget-cli/releases/tag/v1.29.380
- https://raw.githubusercontent.com/microsoft/winget-cli/master/doc/windows/package-manager/winget/returnCodes.md
- https://raw.githubusercontent.com/microsoft/winget-cli/master/src/AppInstallerSharedLib/Public/AppInstallerErrors.h
- https://learn.microsoft.com/en-us/windows/package-manager/winget/install
- https://learn.microsoft.com/en-us/windows/package-manager/winget/
- https://learn.microsoft.com/en-us/windows/package-manager/winget/mcp-server-overview
- https://cdn.winget.microsoft.com/cache/source2.msix
- https://github.com/microsoft/winget-pkgs
- https://raw.githubusercontent.com/microsoft/winget-cli/master/src/PowerShell/Microsoft.WinGet.Client.Engine/PSObjects/PSInstallResult.cs
- https://www.powershellgallery.com/api/v2/FindPackagesById()?id='Microsoft.WinGet.Client'
- https://learn.microsoft.com/en-us/windows/security/application-security/application-control/administrator-protection/

WinGet issues:
- https://github.com/microsoft/winget-cli/issues/6613
- https://github.com/microsoft/winget-cli/issues/6754
- https://github.com/microsoft/winget-cli/issues/6701
- https://github.com/microsoft/winget-cli/issues/6688
- https://github.com/microsoft/winget-cli/issues/6107
- https://github.com/microsoft/winget-cli/issues/6178
- https://github.com/microsoft/winget-cli/issues/1545
- https://github.com/microsoft/winget-cli/issues/6068
- https://github.com/microsoft/winget-cli/issues/2999
- https://github.com/microsoft/winget-cli/pull/6346

Competitors:
- https://github.com/Devolutions/UniGetUI
- https://github.com/Devolutions/UniGetUI/releases/tag/v2027.1.0
- https://github.com/Devolutions/UniGetUI/discussions/4444
- https://github.com/Devolutions/UniGetUI/issues/5843
- https://github.com/Devolutions/UniGetUI/issues/4528
- https://github.com/Devolutions/UniGetUI/issues/4533
- https://docs.devolutions.net/unigetui/guides/understand/privacy
- https://github.com/ChrisTitusTech/winutil
- https://raw.githubusercontent.com/ChrisTitusTech/winutil/main/functions/private/Install-WinUtilProgramWinget.ps1
- https://github.com/ChrisTitusTech/winutil/pull/5199
- https://github.com/ChrisTitusTech/winutil/pull/5270
- https://github.com/Romanitho/Winget-AutoUpdate
- https://github.com/shanselman/winget-tui/releases/tag/v0.15.0
- https://github.com/kts982/wintui
- https://winstall.app/about
- https://github.com/substrate-systems/endstate-gui
- https://github.com/joselyky/Wingetix
- https://github.com/microsoft/devhome

Commercial:
- https://ninite.com/pro
- https://ninite.com/nintune
- https://patchmypc.com/product/home-updater
- https://www.pdq.com/pricing/
- https://chocolatey.org/pricing
- https://learn.microsoft.com/en-us/intune/intune-service/apps/apps-add-enterprise-app

Community and security:
- https://hn.algolia.com/api/v1/items/47517071
- https://github.com/MScholtes/PS2EXE/issues/153
- https://www.windowslatest.com/2026/07/27/be-careful-downloading-windows-11-apps-from-google-70-fake-sites-are-pushing-malware-right-now/
- https://support.microsoft.com/en-us/skype/skype-is-retiring-in-may-2025-what-you-need-to-know-2a7d2501-427f-485e-8be0-2068a9f90472
- https://learn.microsoft.com/en-us/dotnet/desktop/wpf/advanced/optimizing-performance-controls
- https://docs.github.com/en/rest/repos/contents

## Open Questions
- **Minimum release age before an update is offered** (winget-cli #6178, 26 reactions; UniGetUI #4528, done there). The winget 1.30.320 notes list "Backport ReleaseDate projection to release 1.30 under contract 30" (PR #6730). This needs a check that `Microsoft.WinGet.Client` 1.30.320 exposes a release date on available versions in Windows PowerShell 5.1 before it can be planned.
- **Whether `winget install --id <id> --exact` really fails on a case-only mismatch.** Microsoft Learn says `--exact` is case-sensitive. The answer decides whether the 17 case-only differences go into the same fix as the 136 missing IDs.
- **Catalog inclusion policy for PR #2:** paid or trial software, developer-submitted entries, unsigned installers. This is the owner's call; the roadmap item covers only the mechanical checks.
