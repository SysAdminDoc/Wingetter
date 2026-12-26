# Changelog

All notable changes to Wingetter will be documented in this file.

## Unreleased

- Fixed: The theme you pick is remembered. Wingetter opened in the dark theme on every launch, whatever you'd switched to last time.
- Added: "Match the Windows app theme" in Settings follows the light or dark app mode from your Windows color settings, and picks up a change when you come back to the window. Switching the theme yourself turns it off.
- Added: Windows contrast themes are used automatically. While one is on, the main window and every dialog take their colors from it, including the primary buttons, checkboxes and focus ring.
- Added: Wingetter follows the Windows text size (Settings, Accessibility, Text size). Above 100% the whole window grows with it, as far as the window still fits on your screen, and "Follow the Windows text size" in Settings turns it off.
- Fixed: Screen readers such as Narrator now announce the category list on the left and the collapse button on each category card when they get keyboard focus. Before, both took focus with no name at all. Enter and Space work the same as before.
- Fixed: 20 more apps show their real icon instead of a letter, so the bundled pack now covers 536 of the catalog's 553 publisher domains. Four of them pointed at a site that's gone or isn't the publisher's: PotPlayer now uses potplayer.tv, FileSeek fileseek.ca, PS Remote Play playstation.com, and SageThumbs cherubicsoft.com instead of a download mirror.
- Added: `tools\Build-IconPack.ps1` asks the app's own site when Google has no icon for a domain. It reads the home page's icon links (and a github.io project page named by the WinGet ID), then `/favicon.ico`, over HTTPS only, and scales the best frame to 32 px. It decodes older .ico files itself, since Windows' decoder gets their transparency wrong, and never keeps an icon that comes out empty. This runs at build time only. The app still never contacts these sites.
- Added: A Library page lists every package in the WinGet community source, 17,672 of them right now, next to the 710 hand-picked apps. Search by name, package ID, publisher or tag, narrow it to one category, or show only what you've ticked. Anything ticked there joins the same review queue as the catalog, and apps that are also in the catalog stay ticked in both places.
- Added: When a catalog search finds nothing, a "Search all of WinGet" button opens the Library with the same words already typed in.
- Fixed: Importing a package list, group or profile kept only the apps in the catalog and quietly dropped the rest. Packages the catalog doesn't have are now ticked through the Library, so a list exported from another PC comes across whole.
- Added: The launcher downloads the Library file next to the catalog and checks its SHA256 hash before using it, and the exe carries a copy inside. When the download fails, Wingetter shows the catalog alone and says so.
- Added: `tools\build_winget_library.py` rebuilds `catalog\winget-library.tsv` from the WinGet source index and each package's newest manifest, guessing a category and a home page domain for packages outside the catalog.

## [v6.4.0] - 2026-12-25

- Fixed: 136 catalog apps pointed at winget IDs that no longer exist. They were planned as ready and then failed with "No package found". 81 of them now use the ID their publisher ships under today, including UniGetUI, Proton VPN, Zed, DBeaver, PDF24 Creator, AnyDesk and simplewall. The other 55 have left the winget source and were removed, Skype, RustDesk and FileZilla among them. The catalog is now 710 apps.
- Fixed: 17 more IDs had the wrong letter case, for example `tailscale.tailscale` for `Tailscale.Tailscale`. winget's exact match is case-sensitive, so those installs failed too.
- Fixed: Six built-in groups and the Privacy Baseline gallery profile listed dead IDs. Python Developer, Privacy & Security, System Admin and Office & Productivity point at the current IDs, and Creative Suite and Streaming Setup lost DaVinci Resolve and VB-Cable, which winget no longer carries.
- Changed: ArmCord is listed as Legcord, Revolt as Stoat and Mendeley Desktop as Mendeley Reference Manager, following their publishers' renames. PHP now installs PHP 8.6 and Beyond Compare installs version 5.
- Fixed: Install results now follow winget's own exit codes. An invalid package manifest used to show as UP TO DATE, because that code was filed under the wrong name. An install that needs a restart shows "SUCCESS (restart needed)", and the finish line names those apps. Failures say why when winget does, for example when the app is running, another install is in progress, the ID wasn't found, a policy blocked it, or the package can't be installed from an administrator window.
- Fixed: A failed install is no longer reported as UP TO DATE just because its output says "already installed". That wording check now only applies when winget exits cleanly.
- Added: Run reports record each package's exit code meaning and whether a retry can work, plus a count of installs waiting on a restart.
- Added: A "Retry failed (N)" button appears next to Export report after a run with failures. It puts the failed, stopped and not-run packages back into the review dialog with the install options they had. Packages a retry can't fix, such as an ID winget doesn't have or an invalid manifest, are left out and named in the button's tooltip and the run log with the reason.
- Fixed: A saved copy of `Wingetter.ps1` no longer stops working when the project's code changes. It used to download its modules from `main` and check them against the hashes it was released with, so the first module change after your download ended in "SHA256 mismatch". The launcher now asks for the files of its own release tag first. A copy taken from `main` between releases still falls back to `main`.
- Fixed: Current WinGet clients are no longer labelled "Prerelease". Anything at or above 1.29.280 got that label, which covered the stable 1.29.280, 1.29.380 and 1.30.320 releases. The label now comes from a list of WinGet's real stable and prerelease versions, and a version the app doesn't know yet shows as Unknown.
- Fixed: Exported `winget source add` commands only include `--priority` for WinGet 1.30 and later. On 1.29 that option is experimental and off by default, so the exported command could fail there.
- Fixed: On WinGet 1.30 and later, the package details panel and the source checks ask winget for English output with `--output-locale en-US`. They read winget's English labels, so on another display language they could report missing publisher data or no sources. Install and update runs still print in your own language.
- Fixed: A failed installed-app scan no longer looks like a PC with nothing installed. When `winget list` errors out or prints no package table, the window keeps the installed marks from the last good scan, the status bar says which scan they're from, and the error goes to the log. The saved scan isn't overwritten by a failed one, and a scheduled update check reports the error instead of old results.
- Fixed: Installed marks show up sooner on PCs without the `Microsoft.WinGet.Client` module, which is most of them. Reading a 300-row `winget list` against the full catalog took about six seconds under Windows PowerShell 5.1. It now takes about 50 ms.
- Security: App icons load through one checked download path. The startup icon loader used to skip the HTTPS check and neither loader limited the response size. Icons now come over HTTPS from Google's favicon hosts only, each redirect is checked, and a response over 256 KB or one that isn't an image is discarded. The catalog check requires every `iconUrl` to be the favicon URL for its `iconDomain`.
- Added: `tools\Test-CatalogIds.ps1` checks every catalog, group and gallery package ID against the winget community source index, and `Invoke-Validation.ps1` runs it by default. A removed ID or a letter-case difference now fails validation instead of waiting for someone to hit it. Offline, the check reports SKIPPED.
- Fixed: The WinGet import export writes a file that winget accepts. It recorded the client version with its leading `v`, which winget's import schema refuses, so `winget import` answered "JSON file is not valid" for every exported file. Apps that belong to a source other than winget are now left out of the file and named in the status line, because the file only describes the winget source.
- Added: Results explain 18 more WinGet failure codes instead of showing a bare number. They cover a failed download, a hash that doesn't match the manifest, no installer for this PC, a full disk, no network, a pin holding the package back, an installer that can't upgrade in place and a new version that needs an uninstall first. A failed download or a lost connection counts as retryable, so "Retry failed" picks those up.
- Fixed: Pinning a package names its source, the way installs already did. Without one, winget searches every source for the pin and can fail at the Microsoft Store on a freshly installed PC whose App Installer is out of date (error `0x8a15005e`). When that error does come back, the details panel says to update App Installer instead of showing the raw output alone.
- Security: A WinGet client older than 1.29.280 now gets a warning. Those versions carry CVE-2026-68821, an elevation of privilege flaw that Microsoft fixed in 1.29.280. The WinGet status line reads "security update needed" with an amber dot, and its tooltip names the CVE and the command that updates App Installer.
- Added: The run plan now says whether Wingetter is running as administrator. Without elevation it warns that each machine-wide installer may ask for permission, so nobody walks away from a run that's waiting on a prompt. The saved plan and the diagnostics bundle record the state too. Wingetter doesn't relaunch itself elevated.
- Added: Screen readers now announce the status line and the WinGet line when they change. A finished scan, the next package in a run or an error used to pass in silence unless you went looking for the text.
- Added: A package that has run for 20 minutes gets a "Skip this package" button under Stop run, and the log says how long it has been going. Skipping ends that one winget process and the run moves on. The package is recorded as SKIPPED, so Retry failed picks it up later. Nothing is ended unless you click.
- Fixed: A diagnostics bundle from `Wingetter.exe` now shows the real version. The exe has no `Wingetter.ps1` or release manifest next to it, so the bundle left the version blank and reported an update as available. The version now comes from the running code and the bundle hash from the exe itself.
- Added: The header shows "Wingetter <version> is available" with a link to the release page when a newer release is out. The check is one small request to this repository, made at most once a day at startup and off the UI thread. It downloads and installs nothing. "Tell me when a newer Wingetter is out" on the Settings page switches it off, and a failed check shows nothing.
- Added: "Compare with this PC" next to Apply group shows which apps in a group are missing here, which are current, and which are waiting for an update, pinned or blocked by source policy. "Select missing" ticks just the missing ones for review. It works from the installed-app scan Wingetter already ran, so it calls no winget command and changes nothing.
- Added: "Uninstall selected" on the Installed page removes the ticked apps. It opens the same review plan as an install, where apps that aren't installed are skipped, and it uses the same log, Stop button and report. When it finishes, the removed apps lose their installed marks.
- Added: "Remove new desktop shortcuts" under Run options and on the Settings page. It's off by default and remembered once you change it. After an install or update run it deletes desktop shortcuts that weren't there before the run and point at an app the run just wrote. Shortcuts you already had stay put, and the log lists every shortcut it removed or kept. A shortcut on the shared Public desktop that needs administrator rights to delete is left in place and logged.
- Added: "Check my apps for updates every day" on the Settings page turns the daily update check on and off. It used to need `tools\Register-UpdateWatcher.ps1` from a repo checkout, which the exe and the downloaded script don't have. The task runs `Wingetter.exe -UpdateCheck`, or a small runner that a script launch copies to `%LOCALAPPDATA%\Wingetter\UpdateCheck` with the modules it needs. Either way it reports updates and installs nothing. A failed check writes `update-check-errors.log` instead of failing silently.
- Fixed: The scheduled update check no longer opens a PowerShell window on the desktop while it runs.
- Added: An update that winget calls a success but that leaves the same version installed now shows as "SUCCESS (version unchanged)" in amber, with a note that the app may install side by side. Before, it looked like a normal success and the same update came back next time. The run report keeps each upgrade's version from before and after, and counts these apart.
- Added: "Install silently when supported", "Accept package and source agreements" and "Include pinned updates" are remembered between launches. They used to go back to their defaults every time, so anyone who works differently had to untick them again.
- Fixed: Cancelling the run review no longer leaves an empty log folder behind. The folder under `%APPDATA%\Wingetter\logs` is created when a run starts. Run logs are also trimmed now. Only the newest 50 run folders are kept (`RunLogKeepCount` in settings), checked at startup and after each run, and the folder of the run you just finished is never removed.
- Added: When winget says it has no package for a catalog app, that log row gets a "Report this entry" link. It opens a new GitHub issue in your browser with the app name, package ID, catalog version and WinGet version filled in, and nothing is sent until you submit it. The About page and the diagnostics bundle now show when the catalog was last checked against winget. The current catalog was checked on 2026-12-25.
- Added: `Wingetter.ps1` is now checked under PowerShell 7 as well as Windows PowerShell 5.1. The window opens, works through the UI smoke and closes cleanly under 7.6, and release validation runs the smoke under both when PowerShell 7 is installed.
- Changed: App icons now ship with Wingetter instead of coming from Google. Every first launch, and every launch after the 30-day icon cache ran out, used to ask Google's favicon service for over 500 app domains. The icons for 516 of those domains now come from `catalog/icons.zip`. The launcher checks the pack against its pinned hash and keeps it between launches, and `Wingetter.exe` carries it inside. Apps without a bundled icon show a letter, and "Fetch missing app icons from Google" in Trust and privacy fetches those few when you want them. "Do not download app icons" is gone, since that's now the default.
- Fixed: `Wingetter.ps1` downloads its modules much faster under Windows PowerShell 5.1. The download progress bar was redrawn for every chunk received, which stretched the 450 KB interface module into minutes on a busy PC. The launcher now downloads without that progress bar.
- Fixed: The first letter typed into search shows results sooner. Re-ranking the catalog used to take every row out of its category and put it back, and now only the rows that change places move. In testing, the first key went from 1,823 ms to 248 ms.
- Fixed: The header looks right in the light theme. The version tag and the theme button's icon were nearly invisible, and the selection count and WinGet status sat in white boxes that clashed with the dark header.
- Changed: Buttons, checkboxes, menus and the workspace rail share one set of hover, pressed, disabled and keyboard focus states in both themes. A button no longer stays highlighted after you click it, ticked boxes fill with the accent color, and the page you're on gets an accent bar in the rail.
- Changed: The browse toolbar fits on one row at the default window size. Select visible and Clear visible sit next to search, and the Sources, Policy, Diagnostics and Export sources buttons left the toolbar, since the Policy and Diagnostics pages already have them.
- Changed: Toolbar buttons show their tooltip even while they're greyed out, and Delete says that starter groups can't be deleted.
- Changed: Labels use sentence case everywhere ("Select visible", "Export selection", "Profile gallery"). In the selection panel, the "Catalog mode" heading reads "Updates" while you browse and "Catalog" in update mode.
- Changed: The Installed, Updates, Profiles, Policy, Diagnostics, Settings and About pages have tidier tables and even spacing. An empty table says why it's empty and what to do next, and a cell that doesn't fit shows its full text on hover.
- Fixed: The Diagnostics page shows the real free space on your system drive, with a warning under 10 GB, and whether Wingetter runs as administrator. Its logs folder, settings folder and source report buttons work, and checking again says when it last checked. The Updates page no longer shows a Critical count that nothing filled in.
- Changed: Settings are grouped into Appearance, Run defaults and Privacy and updates, with a line under each option that says what it does.
- Fixed: Review updates with nothing waiting, and Update all before the installed-app scan is ready, now answer in the status line. One did nothing and the other opened a message box.
- Changed: Deleting a saved group happens right away, without a confirmation box, and the status line offers Undo.
- Changed: The run plan lists plain statuses such as "Will install", "Already current" and "Blocked by policy" instead of internal codes, which moved to the tooltip. The run plan, save group, source policy, update policy and compare windows share the main window's buttons and checkboxes, and the profile gallery got the same hover and focus states.
- Changed: The selection preview shows each app's icon, the About page has a short "How it works" list, and switching pages fades in unless Windows animations are turned off.
- Changed: Scroll bar thumbs are longer and a little wider, so they're easier to grab on the full catalog.
- Changed: Switching workspace pages is quicker. Every click used to re-apply the whole theme to all 710 catalog rows, and now it only updates the rail.
- Fixed: Importing a profile no longer stops to ask in a Yes/No box whether to save it as a group. The status line offers "Save as group" instead. An import warning now stays next to the result, where before the next message overwrote it.
- Fixed: Update mode uses the whole width. Hiding the category list left an empty strip on the left, and the installed apps now line up in one wider column with their badges.
- Changed: "Browse installed apps" uses an amber tint instead of a solid orange fill, so "Review and install" stays the main button.
- Changed: The source policy and update policy windows have sentence-case titles, clearer labels, rounded text boxes and the same buttons as the other windows. The trusted source checkbox uses the same name it has in the main window. Every dialog also gets dark-friendly scroll bars instead of the light gray Windows ones.
- Changed: A search with no results names what you searched for and suggests what to try.
- Changed: Run plan rows sit straight on the window background, and the compare list and the profile gallery's lists have rounded frames.
- Changed: Category counts and the Installed and pinned badges use slightly larger text and less rounded corners, and the progress bar has square ends.
- Changed: Select visible, Clear visible, the category checkboxes and loading a group no longer run any script for each row they tick. A row's highlight follows its checkbox on its own, and the selection count updates once when the change is done. Selecting the whole catalog now takes about 60 ms of processor time in the UI test.
- Changed: The catalog is one Tab stop per category. The arrow keys move between that category's apps, Space ticks the focused one, and Tab moves on to the next category. Each app used to be two Tab stops, so getting past a category took dozens of presses.
- Fixed: The Run options card in the selection panel was cut off halfway through a checkbox at the default window size. The panel's spacing is tighter, and a fade at the bottom shows when there's more to scroll to.
- Fixed: The Signal, GlazeWM and Gitify icons show in the light theme. They're drawn only in white, so they disappeared on white rows, and now sit on a dark tile. Amazon Games has its icon now too.

## [v6.3.0] - 2026-12-07

- Fixed: `Wingetter.exe` opens again. Since at least v6.2.0 it showed "Could not locate Wingetter module directory for background operation worker." at startup and closed without a window. The background workers load the app's modules from files, and the exe had none to give them. It now carries its modules and unpacks them once per session into your temp folder.
- Fixed: Search no longer lags while you type. Every keystroke used to re-score all 765 apps one function call at a time and rebuild every category card, which took about a second on the UI thread. Matching now runs against a search index built when the window loads, cards are only re-stacked when their visible rows change order, and fast typing waits for a short pause before filtering. A keystroke now costs a few milliseconds once the list narrows. (#1)
- Fixed: Select Visible and Clear Visible no longer freeze the window on a long list. Each row that changed used to recount the whole selection and rebuild the preview, so selecting the full catalog took several seconds. The count now updates once per action. Loading a group or profile, a category's select-all, shift-click ranges and switching to the update view got the same fix.
- Fixed: `tools\Sync-EmbeddedCatalog.ps1` keeps the line endings `src\Wingetter.Groups.ps1` already has. It used to write the group block with Windows line endings, so a sync with no group change marked the whole block as modified and changed the module's hash.
- Added: The window now has a workspace rail with Explore, Installed, Updates, Profiles, Policy, Diagnostics, Settings and About pages. The pages share one review queue, show live catalog summaries, and each has its own actions.
- Changed: The README now says app icons come from Google's favicon service, that `Wingetter.exe` isn't code-signed, and that the catalog fits one to four columns to the window.
- Changed: New README screenshot showing the workspace rail.
- Fixed: `tools\Test-ReleaseArtifact.ps1 -Update` now takes the manifest version from the launcher header. It used to copy the number from the old manifest, so a rebuilt `release/manifest.json` kept the previous release's version.

## [v6.2.2] - 2026-09-28

- Changed: The README no longer asks anyone to paste an `irm | iex` one-liner. Quick Launch now links to the release `.exe` and the plain `.ps1` file, with a note to read the script before you run it.

## [v6.2.1] - 2026-08-12

- Security: Diagnostics bundles now redact bearer credentials, API keys and token-like query parameters wherever they show up in captured output. That covers stderr and JSON log lines too.
- Security: The plain script now downloads its modules only from the project's own GitHub URL. The `WINGETTER_MODULE_BASE_URL` override was removed, so those downloads can't be pointed at an untrusted mirror.
- Refactored: Removed the unused `PumpUi` callback from package-source and offline-cache workers. Their polling loops now only check for cancellation.
- Changed: `catalog/winget.json` is now the one source for the catalog. Local runs load it directly, script launches download it and check its SHA256, and the exe embeds a snapshot generated from the same file. The duplicate 765-app PowerShell list was removed.
- Fixed: `Restore-WingetterWindowBounds` now loads System.Windows.Forms itself before it enumerates screens, so it no longer depends on a later startup step in App.ps1.

## [v6.2.0] - 2026-07-09

- Changed: Reimagined the main WPF shell around a premium discovery workspace with a full-width command area, responsive search, denser three-column catalog, and a persistent selection and run-options panel.
- Added: Live reviewed-selection queue with package names, IDs, compact identity marks, per-package remove actions, clear-all action, count-aware install/update calls to action, and helpful empty guidance.
- Fixed: Light theme now updates every new action-panel surface, border, primary/secondary text, and accent resource instead of retaining unreadable dark-theme values.
- Changed: Unified primary actions around an indigo accent while preserving semantic green for WinGet readiness and installed state and amber for update navigation.
- Changed: Refined catalog, empty, installed-app, profile-gallery, save-group, source-policy, update-policy, and run-plan surfaces with a shared navy/indigo visual language and bounded radius scale.
- Added: Keyboard activation and automation labels for app rows, category headers, category select-all controls, sidebar destinations, and selected-package remove actions.
- Fixed: Background UI smoke no longer opens the centered topmost splash, and screenshot rendering now uses a deterministic visual brush so theme and mode transitions are captured without black regions.
- Changed: Disabled report/stop utilities stay hidden until they are relevant, update-only pin options stay hidden in browse mode, and microcopy now describes actions and privacy/source behavior directly.

- Fixed: Top accent gradient bar now uses theme-appropriate colors in light mode (darker blues/greens) instead of the fixed dark-mode palette.
- Fixed: Run Plan dialog checkboxes now use a fully themed ControlTemplate (custom border, hover highlight, checkmark color) instead of default WPF chrome.
- Fixed: `Get-WingetterString` format string calls now wrapped in try/catch to prevent unhandled FormatException when callers pass mismatched argument counts.
- Removed: Stale codex-branding comments and fixed indentation in icon-loading section.
- Fixed: Run Plan dialog buttons now use proper themed background/foreground/border styling instead of default WPF chrome. Previously the computed theme colors were calculated but never applied to the button controls.
- Fixed: DOWNLOADED log entries now render with success-green background at creation time, matching the ApplyTheme re-theme behavior. Previously they fell through to the default neutral background.
- Fixed: Shift-click range selection in app list now wrapped in try/catch to prevent unhandled exceptions from crashing the WPF dispatcher thread.
- Fixed: Details background worker now stores its async handle and calls Stop() before Dispose() during cleanup, preventing potential hangs and leaked async results.
- Fixed: During cache downloads, selection-dependent toolbar buttons (Install, Export, Copy Commands) now stay enabled correctly instead of flickering between enabled/disabled states due to conflicting OperationRunning checks.
- Fixed: `$ui["HoverBg"]` and `$ui["SelectedBg"]` initialization now matches the dark theme's actual `AppHoverBg`/`AppSelectedBg` values instead of non-theme colors.
- Fixed: Offline cache download log filenames now include GUID entropy suffix (matching install/update log pattern) to prevent timestamp collisions.
- Fixed: WinGet Configuration YAML export now writes UTF-8 without BOM via `Set-WingetterFileAtomic -NoBom`, preventing `winget configure` rejections on systems that don't accept BOM-prefixed YAML.
- Fixed: Configuration resource IDs now include an index suffix (`_1`, `_2`, etc.) to prevent duplicate IDs when package names differ only in characters that get normalized to underscores (e.g., `Foo.Bar` vs `Foo-Bar`).
- Fixed: Compliance report now correctly classifies packages with blank/malformed IDs as "Unresolved" instead of always falling through to "Missing" or "Current".
- Fixed: Diagnostics redaction now checks `$env:APPDATA` before `$env:USERPROFILE` so APPDATA paths get the correct `<appdata>` label instead of the less-specific `<user-profile>` label.
- Fixed: WinGet status dot colors now use theme tokens (`AccentGreen`, `LogSkip`, `LogFail`) instead of hardcoded hex values, adapting to light/dark mode.
- Fixed: "Review Updates" button and "Install Selected" button now use DynamicResource bindings (`UpdateBtnBg`/`UpdateBtnHover`, `AccentGreenBg`) so their colors update when the theme toggles, instead of staying fixed amber/green in both modes.
- Removed: Dead `Color` field from background worker log messages — these hex values were computed but discarded by `$AddLogEntry`.
- Security: External catalog `iconDomain` validation now also rejects semicolons, colons, at-signs, whitespace, angle brackets, and quotes in addition to the existing URL metacharacter checks.
- Fixed: Log entry rows now update their background, text, and status badge colors when the user toggles dark/light mode mid-session, instead of showing stale colors from the original render.
- Fixed: Generated PS1 install scripts now check for "already installed" text before checking exit code, correctly counting re-installs as skipped instead of newly installed.
- Fixed: Toolbar buttons "Diag", "Policy", "Sources" now have descriptive `AutomationProperties.Name` attributes for screen readers ("Export diagnostics bundle", "Edit update policy", "Edit source policy").
- Refactored: Version string is now defined once in `$Script:WingetterVersion` (Common.ps1) and referenced by Resources.ps1, splash screen, header badge, and window title. Version bumps now require changing only one line.
- Fixed: `Save-WingetterSettings` no longer re-reads settings from disk before writing, eliminating the read-modify-write race condition where two rapid saves could lose one change. Settings values (including null) are now written directly from the caller's object.
- Fixed: XAML ControlTemplate trigger colors (hover/focus borders, disabled button backgrounds) now use DynamicResource bindings to the theme system instead of hardcoded dark-mode hex values. Light mode hover borders now use the correct blue, and disabled Install/Update buttons use theme-appropriate muted backgrounds.
- Changed: Clicking a package row now loads details asynchronously in a background runspace instead of blocking the UI thread for 2-10+ seconds. The detail panel shows "loading..." placeholders immediately and fills in metadata when the background fetch completes. Rapid clicks on different packages correctly discard stale results via fetch-ID tracking.
- Fixed: Offline download error now correctly clears `CacheDownloadRunning` instead of `PackageOperationRunning`, preventing the UI from becoming permanently locked after a failed cache download.
- Fixed: All UI event handlers that call external functions (WinGet repair, settings save, group load/save/delete, package details, pin operations, corporate mode toggle) are now wrapped in try/catch to prevent unhandled exceptions from killing the WPF dispatcher thread.
- Fixed: Run log directory names now include millisecond precision and GUID entropy, consistent with other timestamped paths, preventing directory collision on rapid successive runs.
- Fixed: `Invoke-WingetterUpdateCheck` package ID collection now uses ArrayList instead of O(n^2) string array concatenation for 700+ packages.
- Removed: Dead code block in `Export-WingetterRunLockfile` that read result files and matched version patterns but never used the captured values.
- Removed: Dead `$ui["OperationMode"]` state that was set but never read.
- Fixed: Pin badges now use theme-system colors (`PinBadgeBg`, `PinBadgeBorder`, `PinBadgeText`) and are updated when the user toggles dark/light mode. Previously they used hardcoded dark-mode colors that were invisible in light mode.
- Fixed: Empty state eyebrow text (`"Nothing to show"`) is now themed via `CategoryTitle` instead of hardcoded `#8cd2ff`.
- Fixed: Sidebar internal header border is now themed via `SidebarBorder` instead of hardcoded `#1d2a3a`.
- Fixed: Update sort label is now themed via `FooterText` instead of hardcoded `#94a7bc`.
- Fixed: Version pill badge in the header now uses `StatusPillBg`/`StatusPillBorder` theme tokens instead of hardcoded dark-mode colors.
- Fixed: Source health guidance strings now quote `$SourceName` in generated shell commands to prevent issues with special characters when users copy-paste the suggested commands.
- Fixed: Tooltip ID text now uses `AppSubtleText` theme token instead of hardcoded `#6c7a89`.
- Fixed: Log entry status text colors now use the theme's `LogSuccess`/`LogFail`/`LogSkip` values instead of hardcoded worker-sent colors that didn't match any theme. Status badge background uses `LogEntryBg`.
- Added: `Wingetter.Resources.ps1` centralizes user-facing UI strings into a keyed `$Script:WingetterStrings` hashtable with `Get-WingetterString` accessor supporting `[string]::Format` placeholders. Initial extraction covers progress bar defaults, button labels, update view hints, and empty-state text. The pattern is established for incremental extraction of remaining strings.
- Added: WinGet DSC v3 `PackageList` export support. `ConvertTo-WingetterConfigurationYaml` accepts a `-ResourceFormat` parameter (`Auto`, `PerPackage`, `PackageList`). Auto-detection probes for `Microsoft.WinGet.DSC` v3+ and falls back to per-package `WinGetPackage` resources when unavailable. The `PackageList` format emits a single resource with a packages array instead of one resource per package.
- Added: Source Policy editor dialog accessible via the toolbar "Sources" button. Edits corporate mode toggle, allowed sources (Name,Type,URL,TrustLevel per line), and private REST sources (Name,URL per line). Validates source names and field counts before saving. The dialog respects the current theme and refreshes the corporate mode checkbox on save.
- Added: Update Policy editor dialog accessible via the toolbar "Update Policy" button. Edits global not-before UTC, max deferrals, and maintenance windows (Name,Days,Start,End format). Validates datetime format and time ranges before saving. The dialog respects the current theme and preserves existing per-package policies.
- Added: Update view now has a sort control (Name, Category, Installed Version) that persists the selected sort order in `settings.json` under `UpdateSortBy`. The sort is applied when entering update mode and when changed, and falls back to "Name" for invalid saved values.
- Changed: Install/update and offline-cache operations now use separate state tracking (`PackageOperationRunning` / `CacheDownloadRunning`). Package operations block all controls as before. Cache downloads block only install/update/download buttons but allow browsing, selection, search, export, and group management to continue. Both types prevent starting the other type concurrently.
- Added: Read-only Scoop source adapter (`Wingetter.Scoop.ps1`). Detects Scoop installation via `$env:SCOOP` or `~/scoop`, discovers installed apps from the apps directory with version/bucket metadata, and registers as a package source with `InstalledScan` capability. All mutating operations (install/upgrade/uninstall) throw as expected for a read-only adapter. Tests verify adapter contract, capabilities, and availability status.
- Fixed: XmlReader and StringReader instances for the main window, save-group dialog, and profile gallery dialog are now disposed after `XamlReader.Load()` returns, preventing native resource leaks during a session.
- Refactored: `Get-WingetterFileSha256` in `Wingetter.Common.ps1` is now guarded by `Get-Command` so the launcher's pre-existing definition is reused instead of silently shadowed. Eliminates the fragile manual-sync requirement between the two identical copies.
- Fixed: ProgressBar fill gradient is now theme-aware. Dark mode uses `#1fb879`-`#34d399`; light mode uses `#198754`-`#20a76e`. The ControlTemplate now binds to `Foreground` so `ApplyTheme` can update the gradient at runtime.
- Security: External catalog `iconDomain` values are now validated to reject URL-encoding tricks and injected query parameters (`/`, `\`, `?`, `#`, `&`, `=`, `%`). Invalid domains fall back to an empty icon URL.
- Fixed: Offline download process streams now use try/catch around `GetAwaiter().GetResult()` after `Kill()`, preventing `IOException`/`OperationCanceledException` from aborting the download loop on cancel. Process is also properly disposed in a `finally` block.
- Fixed: Background installed-scan runspace now loads `Wingetter.Common.ps1` so `Set-WingetterFileAtomic`, `Get-WingetterAppDataPath`, and other Common helpers are available. Previously the installed-cache file was silently never persisted from background scans.
- Fixed: Toast notification XML now escapes interpolated values via `SecurityElement.Escape()` so source names or statuses containing `&`, `<`, `>` cannot break the XML.
- Fixed: `Join-ProcessArguments` now doubles trailing backslashes before the closing quote per MSVC CRT argument parsing convention. Paths like `C:\path to\` no longer produce broken arguments where the backslash escapes the closing quote.
- Fixed: `Export-WingetterConfigurationFile` now uses `Set-WingetterFileAtomic` instead of direct `Set-Content`, consistent with all other file-writing paths.
- Fixed: Maintenance window with equal start and end times is now skipped (zero-width window) instead of matching for one second. End boundary is now exclusive to match standard interval semantics.
- Fixed: Icon cache filename is now derived from the URL instead of the display name, preventing cache collisions between apps whose names differ only in non-word characters.
- Security: Icon downloads now validate that URLs use HTTPS scheme before fetching, preventing SSRF via crafted external catalog entries with `file://` or internal HTTP URLs.
- Fixed: Markdown migration report tables now pipe-escape all fields (name, ID, status, versions, source), not just the command and reason columns.
- Fixed: JSON import flow rejects files larger than 5 MB before parsing to prevent OOM on oversized inputs.
- Fixed: Splash window is now closed in a `finally` block so it cannot remain orphaned on screen if an exception occurs during initialization.
- Fixed: Replaced `System.Windows.Forms.Application.DoEvents()` with `Dispatcher.Invoke` to prevent reentrancy during package detail loading and pin operations.
- Fixed: `ClearSearchBtn` now has `AutomationProperties.Name="Clear search filter"` for screen reader users.
- Fixed: Launcher now cleans up stale `%TEMP%\Wingetter\src-*` download directories, keeping only the 3 most recent.
- Fixed: Plan review, profile gallery, and save group dialogs now respect the current theme (dark/light) instead of using hardcoded dark-mode colors. All three dialogs derive their background, text, border, input, and button colors from the active theme state.
- Fixed: `Export-GroupAsPS1` now escapes the group name via `ConvertTo-WingetterPowerShellSingleQuotedString` in the generated script, preventing syntax errors when group names contain backticks, dollar signs, or quotes.
- Added: Uninstall preflight plan support in `New-WingetterRunPlan`. The `uninstall` action validates that packages are installed before marking them runnable, refuses non-installed packages (NOT_INSTALLED skip), applies source-policy blocking, and generates a reviewed plan with the same schema as install/upgrade plans.
- Added: `Export-WingetterRunLockfile` generates a lockfile from a migration report with package ID, source, installed version, available version, and install options for all successful packages. `Compare-WingetterLockfile` checks a lockfile against current installed state and reports Missing/VersionChanged/None drift per entry.
- Added: `Get-WingetterPackageRiskWarnings` parses `winget show` output and catalog risk notes into structured severity-coded warnings: PUA_WARNING (Critical), MISSING_HASH/HTTP_INSTALLER (Warning), DEPRECATED/NO_LICENSE/CATALOG_NOTE (Info). Fixture tests cover PUA, missing hash, HTTP installer, catalog risk notes, and benign package output.
- Added: `New-WingetterComplianceReport` generates a no-mutation drift report comparing desired profile packages against installed state, classifying each as Current/Missing/UpdateAvailable/Pinned/SourceBlocked with installed version, available version, source, and pin details. Fixture tests cover pinned, blocked, missing, and current states.
- Added: `Get-WingetterRetryPackagesFromReport` extracts failed, cancelled, and not-run packages from a migration report for retry. Preserves original install options from the run plan and marks each package with its prior status. Tests cover all-success, partial-failure, and null report inputs.
- Added: `Get-WingetterSelfUpdateStatus` non-mutating self-update check. Fetches the remote `release/manifest.json` with a timeout, compares version and bundle hash against the local manifest, checks Authenticode signature on `Wingetter.exe`, and reports Current/UpdateAvailable/HashMismatch/FetchFailed status. Included in the diagnostics bundle as `metadata/self-update-status.json`. Never replaces files.
- Added: Catalog freshness audit with result caching. The `-CheckWingetAvailability` flag in `Test-Catalog.ps1` now runs `winget show --id --exact --source winget` probes, caches results per package in `%APPDATA%\Wingetter\catalog-audit-cache.json` with a configurable TTL (default 7 days), skips already-cached packages, and reports missing/error status per failed ID.
- Added: `tools\Compare-WingetterCatalog.ps1` diff tool that compares the current catalog against a git baseline (default `HEAD`) and reports added, removed, renamed, and category-moved packages plus gallery profile impact. Removed packages referenced by gallery profiles are flagged as breaking.
- Added: Single-instance guard with activation handoff. `Start-Wingetter` acquires a user-scoped named mutex; a second launch detects the existing instance, brings it to the foreground (restoring from minimized if needed), shows an informational message, and exits without starting package operations.
- Added: `Remove-WingetterProgressNoise` collapses spinner (`|/-\`), progress bar (`[====]`), percentage-only, and ANSI escape lines from captured WinGet stdout/stderr while preserving meaningful installer output. `Get-TextExcerpt` now filters through it so GUI log summaries and migration report excerpts show only actionable text; raw logs remain unmodified on disk.
- Added: Window bounds persistence with DPI and monitor safety. The main window saves its position, size, and state to `settings.json` on close and restores them on next launch; saved bounds are only applied when they overlap a current monitor working area by at least 50px and meet minimum dimension requirements.
- Added: WinGet source-health diagnostics. `ConvertFrom-WinGetSourceListText` parses `winget source list` column output, `Get-WingetterSourceHealthState` classifies per-source update results into Ok/Corrupt/AuthRequired/Offline/Unknown states with non-mutating reset/repair guidance, `Get-WingetterSourceHealth` runs bounded probes and returns a structured summary, and the diagnostics bundle now includes a `source-health/source-health.json` file. Fixture-based tests cover all classification paths.
- Changed: `Set-WingetterFileAtomic` moved from `Wingetter.WinGet.ps1` to `Wingetter.Common.ps1` so all modules use it directly without `Get-Command` fallback guards. Settings, groups, source policy, update policy, update-check results, run-plan exports, migration reports, group exports, offline-cache manifests, and source-policy exports now all write via temp-file-plus-rename, preventing partial files from concurrent writes or interrupted saves.
- Added: Scheduled update policy controls. Update checks now load `%APPDATA%\Wingetter\update-policy.json`, support global and per-package `NotBeforeUtc` deferrals, max-deferral limits, maintenance windows, deferred/outside-window counts, and scheduled-task propagation through `-UpdatePolicyPath`.
- Added: Redacted diagnostics bundle export. The GUI **Diagnostics** action and `tools\Export-DiagnosticsBundle.ps1` write a ZIP with catalog/version metadata, recent logs, update-check summaries, migration report evidence, `winget --info`, source and pin captures, and source policy data with private headers redacted.
- Added: Private icon mode. A persisted `settings.json` flag disables remote favicon fetches, keeps deterministic letter icons, and the non-private icon loader now uses cache TTL checks plus short network timeouts.
- Added: WinGet client readiness reporting now labels stable, prerelease, old, and unparsable clients, exposes supported feature gates for clean output/list sorting/source priority, and shows exact update and repair commands in the GUI status tooltip.
- Changed: WinGet availability detection now returns structured states for available, missing, disabled-by-policy, constrained-language, and broken App Installer registration cases. The GUI surfaces the exact blocker and skips automated repair when policy or constrained language mode makes repair impossible.
- Added: Per-package install options in Wingetter profiles and command generation. Wingetter group JSON now preserves vetted `Version`, `Scope`, `Architecture`, `InstallerType`, `Locale`, `Location`, and explicitly allow-listed `Custom` options, official WinGet imports preserve safe package metadata with review warnings, public gallery profiles still reject raw installer argument fields, run plans/results show option summaries, and generated WinGet/PS1 commands use argument arrays so option values with spaces stay quoted correctly.
- Added: Source policy priority and drift audit support. Source definitions can carry optional WinGet 1.29+ `Priority`, exported `winget source add` commands include `--priority` only when supported, policy trust summaries show priority, and `Get-WingetterSourcePolicyDrift` compares policy sources against live `winget source list` data for missing, extra, changed, explicit, trust, and priority drift.
- Changed: Release artifact verification now regenerates the bundled launcher, records and verifies its SHA256/size in `release\manifest.json`, checks that `Wingetter.exe` version metadata references the same bundle hash, records PS2EXE version metadata, and stores the live Authenticode status with an explicit unsigned reason when no code-signing certificate is available.
- Added: STA UI smoke validation in `tools\Test-UiSmoke.ps1`. It launches the real WPF surface with fixture installed-package data, toggles dark/light themes, verifies empty search state, opens the profile gallery, enters/exits update mode, captures nonblank PNG screenshots, and is wired into `tools\Invoke-Validation.ps1`.
- Added: Preflight run plans for install/update. Wingetter now writes a JSON `preflight-plan.json`, shows a review dialog with per-package action/status/reason/source/pin/version fields, skips blocked/current/unresolved rows before execution, and embeds the plan in migration reports.
- Changed: Install, update, and offline-cache runs now execute in a background runspace with queued UI progress/log updates and a shared cancellation token, keeping Stop responsive without `DoEvents` pumping and preventing reentry while a run is active.
- Added: WinGet 1.29 clean-output support. Command builders feature-detect 1.29+ before adding `--no-progress`, and fallback `winget list` scans use stable `--sort name --ascending` arguments when available while keeping 1.28-compatible fallback behavior.
- Fixed: Offline cache manifests now record cached installer SHA256 and byte size, and `install-offline.ps1` refuses to launch files whose size or hash no longer matches the manifest.
- Fixed: Source policy export now redacts private REST `Header` values and generated `winget source add --header` arguments by default; raw headers require the explicit `-IncludeRawHeaders` export switch.
- Added: `tools\Invoke-Validation.ps1` as the single local validation contract. It runs catalog, profile, gallery, WinGet runner, search, package-source, source-policy, update, offline-cache, configuration, accessibility, release-artifact, launcher-manifest, bundle, XAML, and PSScriptAnalyzer checks from one command.
- Changed: README, release notes, project context, and validation guardrails now describe local validation and local release builds instead of removed GitHub workflow paths.
- Fixed: Launcher, profile gallery, release-artifact, and launcher-manifest SHA256 checks now fall back to a .NET SHA256 stream helper when `Get-FileHash` is unavailable in Windows PowerShell.
- Changed: Rebuilt `Wingetter.exe` locally with `tools\Build-WingetterExe.ps1` and refreshed `release\manifest.json` build notes for the bundled-launcher path.
- Changed: `ExportBtn` selection-export now drives the SaveFileDialog filter and dispatch from a single `$exportFormats` array (Label/Extension/DefaultFileName/Handler), so adding or reordering an export format is a one-line edit instead of three separately maintained parts. The four existing formats produce byte-identical output.
- Added: Hash-pinned launcher module downloads. `Wingetter.ps1` carries an embedded `$Script:WingetterModuleHashes` table with the canonical SHA256 of every `src\Wingetter.*.ps1` module and refuses to dot-source any downloaded module whose hash differs (catches tampered mirrors, redirected URLs, and `%TEMP%` cache poisoning). `tools\Sync-LauncherManifest.ps1` regenerates the table; `tools\Test-LauncherManifest.ps1` enforces it in local validation and probes both the positive and negative verification paths.
- Removed: Remote release workflow references; release builds and artifact publication are local-only.
- Added: Automated accessibility sweep in `tools\Test-VisualAccessibility.ps1` over every named focusable XAML control (Button / TextBox / ComboBox / CheckBox / ToggleButton / ListBox / RadioButton); requires an accessible label source on every control and refuses `Focusable="False"` / `IsTabStop="False"` outside style template parts.
- Added: `AutomationProperties.Name` on `GroupCombo` ("Saved package groups"), `GroupNameBox` ("Group name"), `ProfilesList` ("Available profile gallery profiles"), and `PreviewBox` ("Profile package review") so screen readers can describe these previously-unlabeled controls.
- Fixed: `Invoke-WinGetCapture` and `Invoke-WinGetPackageOperation` now dispose the launched process in a `finally` block and tolerate async stream-reader exceptions thrown when `Kill()` races the redirected stdout/stderr readers, so a cancelled or timed-out install no longer leaks file handles or surfaces a raw `OperationCanceledException`.
- Fixed: Per-package install/upgrade log files, the WinGet bootstrap log, and update-check logs all use 7-digit fractional-second timestamps plus a short GUID suffix; concurrent installs or a manual+scheduled update check colliding on the same second can no longer overwrite each other's logs.
- Fixed: `ConvertFrom-WinGetListText`, `Get-WinGetInstalledVersion`, and `Get-WinGetPinRowFromText` now anchor package-id matches to whitespace column boundaries via a new `Find-WinGetPackageIdColumn` helper and pick the LONGEST unconsumed match on each row, so a short id that happens to be a substring of another row's Name column no longer steals that row's version. Added a `list-name-collision.txt` fixture.
- Added: `Set-WingetterFileAtomic` helper that writes JSON to a sibling temp file and renames it into place. Used for `installed-cache.json`, `groups.json`, and `source-policy.json` so concurrent writers cannot leave a partially-written file behind.
- Added: `Move-WingetterCorruptFileAside` helper that renames an unparseable settings file to `<file>.corrupt` and surfaces a warning; `Get-SavedGroups` and `Get-WingetterSourcePolicy` now use it instead of silently falling back to defaults.
- Added: Profile gallery file-size cap (1 MB) and per-profile package-count cap (2000); `Import-PackageIdsFromJSON` rejects payloads above 5000 packages so an oversized or malicious profile cannot run the UI out of memory.
- Fixed: `Wingetter.Configuration.ps1` rejects package identifiers that fall outside `^[A-Za-z0-9][A-Za-z0-9._+\-]*$` and collapses CR/LF inside YAML single-quoted scalars; the generated `.winget` file is guaranteed to be parser-safe.
- Fixed: The offline-cache replay script generated by `Export-WingetterOfflineReplayScript` now requires `-Confirm` before launching anything, refuses installer paths that fall outside the manifest's `CacheDirectory`, and restricts launches to a fixed installer-extension allow-list.
- Fixed: `CopyCommandBtn` in the UI catches clipboard contention (`CLIPBRD_E_CANT_OPEN`) and tells the user to retry instead of falsely reporting "copied".
- Fixed: `Wingetter.ps1` launcher downloads each module to a per-launch random subdirectory via a `.partial` staging file with a head-line sanity check and 3 retries with backoff; a partial or empty download is never dot-sourced.
- Changed: Group-export JSON and per-package install/upgrade result files now use `ConvertTo-Json -Depth 8` (was 5) for parity with the rest of the codebase.
- Fixed: `Import-PackageIdsFromJSON` no longer throws `Unrecognized JSON format` for valid WinGet exports with an explicitly empty `Sources` or `Packages` array; classification now keys off property presence via a new `Test-JsonPropertyPresence` helper.
- Added: Adversarial test coverage for `Import-PackageIdsFromJSON` (duplicate IDs, missing `PackageIdentifier`, missing `SourceDetails.Name`, empty `Sources`, mixed `PackageIds`+`Sources`, multi-source, flat `Packages`, unrecognized payloads) in `tools\Test-ProfileJson.ps1`.
- Added: `tools\Build-WingetterExe.ps1` to concatenate the dot-sourced `src\` modules into a single bundled launcher (and optionally run PS2EXE), plus `tools\Test-Bundle.ps1` that parses the bundle and verifies module-section presence; covered by local validation.
- Added: Verifiable release artifact manifest at `release\manifest.json` with SHA256 hashes for `Wingetter.exe`, `Wingetter.ico`, and `icon.ico`, plus `tools\Test-ReleaseArtifact.ps1` (with `-Update` mode) and a local validation step that fails on unexplained binary changes.
- Added: `release\README.md` documenting how to verify, update, and (re)build the checked-in `Wingetter.exe` from `Wingetter.ps1` via PS2EXE.
- Added: PSScriptAnalyzer local validation gate with a project-tuned `PSScriptAnalyzerSettings.psd1` and `tools\Test-Analyzer.ps1` runner that enforces `PSAvoidAssignmentToAutomaticVariable`, `PSReviewUnusedParameter`, and security/correctness rules.
- Changed: Renamed shadowed `$profile`, `$error`, `$args`, and `$sender` variables across modules and tools; documented intentionally inert adapter/symmetry parameters with `[void]$param` markers.
- Added: Locale-independent WinGet result classification using documented HRESULTs, with the matched signal (`ExitCode`/`Text`/`Cancelled`/`None`) and exit-code meaning persisted on per-package result records.
- Added: Pin classification driven by the `Pin type` column token (`Blocking` / `Gating` / `Pinning` / `PinnedByManifest`) instead of English keywords, with text-pattern fallback.
- Added: `tools\fixtures\winget\` with English, German, and Spanish output samples for install/upgrade outcomes, multiple pin types, `winget list`, and `winget show`; `tools\Test-WinGetRunner.ps1` consumes the fixtures and verifies classification and parsed field extraction.
- Added: Generated catalog snapshots in `catalog/winget.json` and `catalog/groups.json`.
- Added: Catalog sync, export, and validation tools for package counts, duplicate IDs, built-in group references, embedded fallback freshness, README count drift, and changelog formatting.
- Added: Official WinGet import/export JSON support using `Sources`, `Packages`, and `PackageIdentifier`.
- Added: Profile JSON smoke tests for official WinGet JSON, Wingetter group JSON, and simple package ID arrays.
- Added: Structured install/update run logging with per-package stdout, stderr, JSON result records, command capture, exit code capture, and WinGet verbose log directory hints.
- Added: WinGet runner smoke tests for process argument handling and status classification.
- Added: Package detail panel backed by `winget show` and `winget list` for source, publisher, version, installer type, installer URL, SHA256, and metadata warnings.
- Added: Audited WinGet bootstrap logging under `%APPDATA%\Wingetter\logs`.
- Added: Local validation for catalog, profile JSON, WinGet runner helpers, and WPF XAML loading.
- Added: Source modules under `src/` for common helpers, catalog data, WinGet operations, group/profile helpers, UI, and runtime bootstrap.
- Added: WinGet pin state lookup plus package detail controls for standard pins, blocking pins, installed-version pins, and pin removal.
- Added: Include pinned updates checkbox that passes `--include-pinned` during update runs.
- Added: Object-based installed package detection through `Microsoft.WinGet.Client` with `winget list` fallback and `%APPDATA%\Wingetter\installed-cache.json` scan caching.
- Added: Migration report generation for install/update runs, including GUI export to Markdown or JSON.
- Added: Metadata-rich local search scoring across names, IDs, categories, built-in groups, publisher-like ID prefixes, source/scope state, installed/update state, and pin state.
- Added: Search metadata validation script and local validation coverage.
- Added: Visual/accessibility validation that rejects `CornerRadius=999` regressions and checks baseline automation names for key controls.
- Added: Package-source adapter contract with WinGet as the first registered backend and validation for the adapter/UI boundary.
- Added: Corporate source policy profile at `%APPDATA%\Wingetter\source-policy.json`, including allowed-source enforcement, explicit-source command generation, and `Microsoft.Rest` private source support.
- Added: Source policy export from the GUI and source policy validation coverage.
- Added: Scheduled update-check workflow with no auto-upgrades, metered-network skip support, pin/source-policy classification, JSON logs, log rotation, toast summaries, and scheduled-task registration scripts.
- Added: Offline download cache workflow using `winget download`, with GUI and CLI entry points, per-package download logs, `offline-manifest.json`, and generated `install-offline.ps1` replay script.
- Added: WinGet Configuration export using `Microsoft.WinGet.DSC/WinGetPackage` resources, with GUI and CLI entry points plus local validation coverage.
- Added: Public profile gallery with hashed checked-in profile files, package/source review, GUI import, and validation coverage.
- Changed: Local repo runs now prefer the generated catalog and group JSON when present, while retaining embedded module data as fallback.
- Changed: `Wingetter.ps1` is now a thin launcher that loads local modules or downloads the module set for raw GitHub quick-launch runs.
- Changed: `catalog/winget.json` and `catalog/groups.json` are now the curation source files; `tools/Sync-EmbeddedCatalog.ps1` regenerates the embedded module fallbacks.
- Changed: Profile JSON, WinGet runner, catalog, and XAML tests now validate the module split rather than extracting helpers from the launcher.
- Changed: WinGet runner tests now cover pin parsing and update argument generation for pinned updates.
- Changed: Installed app scan now tracks installed version, available version, source, scope when available, detection method, and scan timestamp instead of only package IDs.
- Changed: Profile JSON tests now cover migration report summary, package state, JSON export, and Markdown rendering.
- Changed: Search results are ranked inside each category when a query is active, while default catalog ordering is restored for empty searches.
- Changed: Replaced remaining pill-style text-bearing UI radii with bounded rectangular radii and added accessible names to the theme toggle and search box.
- Changed: GUI package details, official source profile import/export, install/update execution, installed scans, pin controls, and copied install commands now route through the package-source adapter instead of calling WinGet helpers directly.
- Changed: WinGet install/update/detail helpers can pass explicit `--source` values from catalog/source policy metadata.
- Changed: Local validation now validates update watcher summary classification, scheduled-task action arguments, and update-check log rotation.
- Changed: Local validation now validates offline cache argument generation, manifest export, replay script generation, and cache file delta tracking.
- Changed: Local validation now validates WinGet Configuration YAML generation.
- Changed: Local validation now validates profile gallery hashes, catalog references, preview text, and rejection of unsupported install-argument fields.
- Changed: Install/update execution now uses structured process arguments where available, captures stderr, passes `--verbose-logs`, and surfaces the run log directory after completion or cancellation.
- Changed: WinGet repair now prefers App Installer registration and `Microsoft.WinGet.Client` `Repair-WinGetPackageManager` instead of downloading GitHub/AppX assets directly.
- Changed: Synced README version badge, built-in groups, and category counts with the v6.1.0 script catalog.

## [v6.1.0] - 2026-03-13

- Added: Screenshot to README.
- Changed: Audit fixes and usability improvements.
- Changed: Flat single-column update view and fixed upgrade detection.
- Changed: Redesigned Update All as an update view with selectable installed apps.
- Changed: Grayed out installed apps and added an Update All button.
- Removed: Runtime `Write-Host` calls that caused popups in compiled EXE builds.
- Fixed: EXE compilation issues around Ellipse namespace usage and `.Add()` output.

## [v6.0.0] - 2026-03-13

- Changed: Major UI overhaul and new features.

## Roadmap archive — 2026-08-10 — ROADMAP.md

<details>
<summary>Original roadmap snapshot</summary>

```markdown
# Roadmap - Wingetter

## Audit-Driven Items

### P2

- [ ] P2 - Diagnostics bundle may miss header tokens in non-standard log positions
  Why: Header tokens in run log files are redacted via regex patterns, but tokens appearing in unexpected positions (e.g., stderr output, URL query parameters) may slip through the generic patterns.
  Where: `src\Wingetter.Diagnostics.ps1` redaction patterns

- [ ] P2 - WINGETTER_MODULE_BASE_URL env var enables download-source information leak
  Why: Any same-user process can set this env var to redirect module download requests to an attacker server. SHA256 hash verification prevents code execution but the attacker learns the user's IP and Wingetter usage.
  Where: `Wingetter.ps1` download path

### P3

- [ ] P3 - `$PumpUi` scriptblock is dead logic in background worker
  Why: The PumpUi parameter defaults to an empty scriptblock and is never set to anything useful by the UI tier. The 100ms polling loop serves only for cancel-checking.
  Where: `src\Wingetter.WinGet.ps1` Invoke-WinGetPackageOperation

- [ ] P3 - Embedded SoftwareDatabase in Catalog.ps1 can drift from external catalog JSON
  Why: The 765-app database is maintained both as PowerShell literals in source code and as JSON at catalog/winget.json. Sync requires running tools/Sync-EmbeddedCatalog.ps1 manually.
  Where: `src\Wingetter.Catalog.ps1`, `catalog\winget.json`

- [ ] P3 - `Restore-WingetterWindowBounds` depends on System.Windows.Forms loaded by App.ps1
  Why: Common.ps1 references `[System.Windows.Forms.Screen]::AllScreens` but is loaded before App.ps1 calls `Add-Type -AssemblyName System.Windows.Forms`. Works in practice because the function is only called after runtime init, but is a latent ordering dependency.
  Where: `src\Wingetter.Common.ps1`, `src\Wingetter.App.ps1`
```

</details>
