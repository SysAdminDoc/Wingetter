# Roadmap - Wingetter

Actionable work only. Historical and completed roadmap material is archived in CHANGELOG.md; blocked work is kept in Roadmap_Blocked.md.

## Actionable Items

- Make the first key of a broad search cheaper. One letter can match most of the catalog, and re-stacking those rows plus the WPF layout pass took 100 to 700 ms on a busy PC in the UI smoke. Typing isn't blocked, since filtering waits for a pause, but the first results could paint sooner. Worth trying UI virtualization for the catalog list, or reordering rows in place instead of removing and re-adding them.
- Give the exe a real version in diagnostics. `Get-WingetterSelfUpdateStatus` reads `release\manifest.json` and the diagnostics catalog summary reads the `.VERSION` header of `Wingetter.ps1`, both from the app's root folder. A downloaded `Wingetter.exe` has neither file, so its diagnostics bundle reports the version as unknown (blank in the catalog summary) and an update as available. `$Script:WingetterVersion` and the bundle hash in the exe's version info already have the answers.
- Apply to SignPath Foundation for free code signing, so SmartScreen stops warning about `Wingetter.exe`. That needs a code signing policy section in the README and one hand-started release workflow that builds the exe on a GitHub-hosted runner.
- Stop fetching app icons from Google by default. At startup Wingetter asks `https://www.google.com/s2/favicons` for all 710 app domains unless Private icon mode is on, so Google sees every launch. Ship the icons with the app (a sprite or a zip built from the catalog at release time) and keep the letter icons as the fallback, or make Private icon mode the default.
- Remove `$StartSmokeScenario` from `src\Wingetter.Ui.ps1`. It's left over from the old timer-driven smoke and nothing calls it. The live smoke is the `if ($SmokeTest)` block at the end of `Show-WinGetInstallerGUI`.

## Research-Driven Additions

The evidence for each item is in RESEARCH.md.

### P1

- [ ] P1 — Write a `winget import` file that winget accepts
  Why: every file from the winget import export is refused by `winget import` with "JSON file is not valid", so the export doesn't work on a current client.
  Evidence:
  - Live run on 2026-12-25 with WinGet 1.30.320: exit `-1978335178` (`0x8A150036`), schema validation failed on `WinGetVersion`.
  - `Export-GroupAsWinGetJSON` writes `WinGetVersion` from `winget --version`, which prints `v1.30.320`. winget's `packages.schema.2.0.json` (tag v1.30.320) requires `^[0-9]+\.[0-9]+\.[0-9]+(\-preview)?$`.
  - The same file without that field imported with exit 0.
  - Every package is written under a hard-coded `winget` source, even when the group entry names another `SourceName`.
  Touches: `src\Wingetter.Groups.ps1` (`Export-GroupAsWinGetJSON`), `tools\Test-ProfileJson.ps1`, `Wingetter.ps1` (launcher hashes).
  Acceptance:
  - The exported `WinGetVersion` has no leading `v` and matches the schema pattern. When the client version can't be read in that form, the field is left out.
  - A package whose entry names a source other than `winget` is not written under the `winget` source. It goes under its own source's details, or it is left out and named in the export's status message.
  - `Test-ProfileJson.ps1` asserts the pattern and the required `Sources`, `SourceDetails` and `Packages` fields on an exported file.
  - `winget import --no-upgrade --ignore-unavailable` on an exported file that holds one installed package exits 0 on a PC with WinGet 1.30.
  Complexity: S

### P2

- [ ] P2 — Detect elevation and explain its consequences in the preflight plan and results
  Why: Wingetter never checks whether it runs elevated.
  - Non-elevated runs show one UAC prompt per machine-scope installer.
  - Elevated runs fail on user-scope packages: `0x8A15007D` ADMIN_CONTEXT_ACTION_PROHIBITED.
  - Under Administrator Protection, machine-scope installs aren't matched between the user and the elevated account (#6688).
  Results already explain `0x8A15007D` and `0x8A150056`. The plan says nothing before the run, and diagnostics don't record the state.
  Evidence:
  - Grep finds no `IsInRole`, `WindowsPrincipal`, `RunAs` or `TokenElevation` in `src\` or `tools\`.
  - Microsoft Learn's winget overview: "When running WinGet without administrator privileges, some applications may require elevation to install".
  - winget-cli #2999 ("Run as admin to avoid UAC spam?"), #6754 (asks to revert the elevated uninstall blocks on user-scope packages), #6701, #6688.
  - winutil's source names the code: `$adminContextProhibited = -1978335107`.
  Touches: `src\Wingetter.WinGet.ps1` (a `Get-WingetterElevationState` helper, `New-WingetterRunPlan`), `Show-WingetterRunPlanDialog` in `src\Wingetter.Ui.ps1`, `src\Wingetter.Diagnostics.ps1`.
  Acceptance:
  - The plan header shows "Running as administrator" or "Not elevated: each machine-wide installer may ask for permission".
  - The diagnostics bundle records the elevation state.
  - No automatic relaunch is added.
  Complexity: S

- [ ] P2 — Expose uninstall from the Installed page through the existing preflight plan
  Why: the backend already supports uninstall, but the UI has no uninstall action. `New-WingetterRunPlan -Action uninstall` returns NOT_INSTALLED for missing packages, and the WinGet adapter has an `Uninstall` operation (`src\Wingetter.Sources.ps1`). The repo's working notes say uninstall exists. Grep for "uninstall" in `src\Wingetter.Ui.ps1` finds nothing.
  Evidence: winget-tui v0.15.0 (2026-11-07) added "Batch uninstall from Installed". Patch My PC Home Updater offers bulk uninstall. Nintune warns WinGet uninstall is "particularly spotty", and winget-cli #6754 shows elevated uninstall of user-scope packages being blocked, so results need the elevation work first.
  Touches: `src\Wingetter.Ui.ps1` (Installed page action, `Start-WingetterOperationWorker` action list), `src\Wingetter.WinGet.ps1` (`New-WinGetPackageOperationArguments` for uninstall, `--scope` when known), `src\Wingetter.Groups.ps1` (report), `tools\Test-UiSmoke.ps1`, README.
  Acceptance:
  - Selecting installed packages and choosing Uninstall builds an uninstall plan in the existing review dialog, runs it through the background worker, and writes a migration report with Uninstall rows.
  - Packages not detected as installed are skipped with NOT_INSTALLED.
  - The README feature list mentions uninstall.
  Complexity: M
  Depends on: the elevation item above.

- [ ] P2 — Write catalog contribution rules and answer PR #2
  Why: open PR #2 (2026-12-08, Klakk) has had no reply for 17 days as of 2026-12-25, and the README gives a contributor nothing to go on. Its Contributing section still documents `@{ Name; WingetId; Icon = "${f}domain" }` module entries that v6.2.1 removed. The PR was written against the 765-app catalog and needs a rebase onto the 710-app one.
  Evidence: PR #2 changes `README.md`, `Wingetter.ps1` and `catalog/winget.json` and sets the counts to 766. `tools\Test-Catalog.ps1` now requires every `iconUrl` to be the favicon URL for its `iconDomain`, and `tools\Test-CatalogIds.ps1` checks every ID against the winget source index, so the mechanical rules are enforced already. CHANGELOG v6.2.1 ("The duplicate 765-app PowerShell list was removed").
  Touches: README "Contributing", `catalog/winget.json` schema notes.
  Acceptance:
  - The README Contributing section shows the real JSON entry format, names the two checks a new entry has to pass, and lists the review criteria: the ID resolves in the `winget` source, the domain is the publisher's, and paid or trial status is stated in the PR.
  - PR #2 gets a reply that points at those rules and says what it needs.
  Complexity: S

- [ ] P2 — Explain 18 more WinGet failure codes in results
  Why: these codes show as FAILED with a bare number, so the user can't tell a full disk from a manifest that is behind the vendor's download.
  Evidence:
  - `$Script:WinGetExitCodeTable` has 17 rows. Upstream `returnCodes.md` also documents `0x8A150008` (download failed), `0x8A150010` (no applicable installer), `0x8A150011` (hash mismatch), `0x8A150019` (command requires administrator), `0x8A15005E` (pinned certificate mismatch), `0x8A150068` (package is pinned), `0x8A15008E` (different install technology), `0x8A150104`, `0x8A150105` (disk full), `0x8A150106`, `0x8A150107` (no network), `0x8A150108`, `0x8A15010D` (another version installed), `0x8A15010E` (higher version installed), `0x8A150110`, `0x8A150112`, `0x8A150113` (system not supported) and `0x8A150114` (installer can't upgrade in place).
  - winget-pkgs #416541: a Sysinternals Suite hash mismatch open since 2026-08-12.
  - UniGetUI #5597 quotes winget's own text for `0x8A150114`.
  Touches: `src\Wingetter.WinGet.ps1` (`$Script:WinGetExitCodeTable`), `tools\Test-WinGetRunner.ps1`.
  Acceptance:
  - `Get-WinGetExitCodeInfo` returns a meaning and a one-sentence detail for each of the 18 codes.
  - `0x8A150008` and `0x8A150107` are retryable. The other 16 are not.
  - The hash-mismatch detail says the vendor's file no longer matches winget's manifest and that the manifest has to catch up. No bypass is offered.
  - `0x8A15008E` says to uninstall the app and install it again.
  - One table-driven test covers all 18 rows.
  Complexity: S

- [ ] P2 — Pass the package's source on pin commands and explain the Store certificate error
  Why: on a freshly installed Windows 11 with an old App Installer, a winget call that searches every source fails at `msstore` with `0x8A15005E`. Wingetter's pin calls carry no `--source`, so pinning can fail there for a package that installs fine.
  Evidence:
  - r/sysadmin, 2026-01-26: `winget pin add --id` fails with "Failed when searching source: msstore ... 0x8a15005e" on new Windows 11 25H2 deployments. Updating App Installer fixes it.
  - `Invoke-WinGetPinOperation` and `Get-WinGetPinStatus` build `pin add`, `pin remove` and `pin list --id` without a source. Install, upgrade, show and download pass one.
  - `winget pin add --help`, `pin list --help` and `pin remove --help` on 1.30.320 all list `-s,--source`.
  - Not reproduced on a PC in the failing state (Likely).
  Touches: `src\Wingetter.WinGet.ps1` (`Invoke-WinGetPinOperation`, `Get-WinGetPinStatus`), their callers in `src\Wingetter.Ui.ps1`, `tools\Test-WinGetRunner.ps1`.
  Acceptance:
  - Pin add, remove and list calls for a package with a known source include `--source <name>`.
  - A pin result or capture with exit `-1978335138`, or with `0x8a15005e` in its text, logs "The Microsoft Store source failed its certificate check. Update App Installer, then try again."
  - A test asserts the arguments for all four pin operations.
  Complexity: S

- [ ] P2 — Warn when the WinGet client predates the CVE-2026-68821 fix
  Why: clients below 1.29.280 carry a known elevation-of-privilege flaw, and Wingetter runs winget on the user's behalf without saying so.
  Evidence: Microsoft's advisory for CVE-2026-68821 (Windows Package Manager, "could gain SYSTEM privileges"). A winget-cli maintainer in #6476 on 2026-08-21: "v1.29.280+ has the fix." `Get-WinGetClientReadiness` only marks a client "Old" below 1.28.190, so 1.28.240 shows as "Stable" with no warning.
  Touches: `src\Wingetter.WinGet.ps1` (`Get-WinGetClientReadiness`), the WinGet status text in `src\Wingetter.Ui.ps1`, `src\Wingetter.Diagnostics.ps1`, `tools\Test-WinGetRunner.ps1`.
  Acceptance:
  - For a client below 1.29.280, readiness carries the warning "WinGet <version> has a known security flaw (CVE-2026-68821). Update App Installer."
  - The WinGet status line shows it, and the existing update action is offered.
  - 1.29.280 and later get no such warning.
  - A test covers 1.28.240 and 1.29.280.
  Complexity: S

- [ ] P2 — Show a notice when a newer Wingetter release exists
  Why: a saved `Wingetter.ps1` now stays on its own release tag, and the exe never changed by itself. Nothing in the window says a newer version is out, so fixes like the catalog repair don't reach people who already have a copy.
  Evidence: `Get-WingetterSelfUpdateStatus` (`src\Wingetter.App.ps1`) is called only by the diagnostics bundle. Grep of `src\Wingetter.Ui.ps1` finds no caller. UniGetUI goes further and ships an "Update UniGetUI automatically" setting.
  Touches: `src\Wingetter.App.ps1`, `src\Wingetter.Ui.ps1` (status area, Settings), `src\Wingetter.Common.ps1` (setting), README (network list), `tools\Test-Diagnostics.ps1`.
  Acceptance:
  - At most once a day, at startup and off the UI thread, the app reads `release/manifest.json` from the repository. When that version is higher than `$Script:WingetterVersion`, the status area shows "Wingetter <version> is available" with a link to the release page.
  - Nothing is downloaded or replaced.
  - A Settings switch turns the check off and the choice is saved. The README lists the request next to the icon requests.
  - A failed fetch shows nothing and is logged.
  - A test covers newer, same and older versions from a local manifest, and the check is run once against the real manifest before a release.
  Complexity: M
  Depends on: "Give the exe a real version in diagnostics" above.

- [ ] P2 — Compare this PC with a saved profile
  Why: after a rebuild, or on a second PC, the question is "what from my list is missing here?". The function that answers it exists and has no button.
  Evidence: `New-WingetterComplianceReport` (`src\Wingetter.Groups.ps1`) returns Missing, Current, UpdateAvailable, Pinned, SourceBlocked and Unresolved counts for a package list, and Grep finds no caller outside its tests. Homebrew's `brew bundle check` does the same job, and Endstate verifies a machine against a manifest.
  Touches: `src\Wingetter.Ui.ps1` (groups and profiles menu, a result dialog), `src\Wingetter.Groups.ps1`, `tools\Test-UiSmoke.ps1`, README.
  Acceptance:
  - With a group or profile chosen, "Compare with this PC" shows the six counts and the packages in each state, using the installed scan already in memory.
  - "Select missing" ticks only the missing packages in the catalog, ready for the review dialog.
  - The comparison makes no winget call of its own and changes nothing on the PC.
  - The UI smoke opens the dialog with a fixture profile and checks the counts.
  Complexity: M

- [ ] P2 — Offer "Skip this package" when one install runs too long
  Why: a run waits on each winget process until it exits. If one installer hangs, the only way out is to cancel the whole run.
  Evidence: `Invoke-WinGetPackageOperation` loops on `HasExited` with no time limit and only checks the run-wide cancel flag. winget-cli #6506 (hangs after "Starting:", 2026-09-04) and #6677 (a download over a throttled proxy stalls with no error, 2026-11-11) are open reports of that state.
  Touches: `src\Wingetter.WinGet.ps1` (`Invoke-WinGetPackageOperation`), `src\Wingetter.Ui.ps1` (worker messages, a button beside Cancel), `src\Wingetter.Groups.ps1` (report status), `tools\Test-WinGetRunner.ps1`.
  Acceptance:
  - After 20 minutes on one package, the log says how long it has been running and a "Skip this package" button appears beside Cancel.
  - Skipping ends that winget process, records the package as SKIPPED (retryable, so "Retry failed" picks it up), and the run moves to the next package.
  - Nothing is ended without the user's click.
  - A test drives the wait loop with a stand-in process and a shortened limit.
  Complexity: M

- [ ] P2 — Announce status and progress changes to screen readers
  Why: a screen reader user hears nothing when a scan finishes, a run moves to the next package or an error replaces the status text.
  Evidence: Grep finds no `LiveSetting` or `RaiseAutomationEvent` in `src\`. The XAML names its controls (20 `AutomationProperties.Name` attributes, enforced by `tools\Test-VisualAccessibility.ps1`), so only the change notifications are missing. WPF has had `AutomationProperties.LiveSetting` since .NET Framework 4.7.1 (Microsoft Learn, "What's new in accessibility in .NET Framework").
  Touches: `src\Wingetter.Ui.ps1` (`ProgressText`, `WinGetStatus`, the status text setter), `tools\Test-VisualAccessibility.ps1`.
  Acceptance:
  - `ProgressText` and `WinGetStatus` are polite live regions, set from code only when `AutomationProperties` has a `LiveSettingProperty`.
  - Each text change raises `LiveRegionChanged` through the element's automation peer.
  - `Test-VisualAccessibility.ps1` fails when either control loses the setting.
  Complexity: S

### P3

- [ ] P3 — Optional: remove desktop shortcuts that a run created
  Why: installers and upgrades put shortcuts back on the desktop, and users have asked winget for an off switch for years. winget itself has no such option.
  Evidence: winget-cli #1545 "Disable adding a shortcut on the desktop for upgrades" (146 reactions, closed as not planned) and #6068 (2026-02-25). Nintune offers to "stop desktop shortcuts from being created", but only for its Ninite-backed apps; its page says its WinGet apps "don't have all the great features of Ninite apps". Grep for `.lnk`, "shortcut" and `DesktopDirectory` in `src\` finds nothing.
  Touches: `src\Wingetter.Ui.ps1` (run options), `src\Wingetter.WinGet.ps1` or a small new helper, `src\Wingetter.Common.ps1` (setting), `tools\Test-WinGetRunner.ps1`.
  Acceptance:
  - With "Remove new desktop shortcuts after the run" checked (off by default), the worker snapshots `.lnk` files in the user and public Desktop folders before the run.
  - After the run it deletes only shortcuts that are new and point into a folder the run touched, and logs each removal.
  - Public Desktop removals that need elevation are logged as skipped.
  - A test with a temp desktop folder covers it.
  Complexity: M

- [ ] P3 — Register the check-only update watcher from Settings, for the exe and raw-script launches
  Why: the README advertises an optional scheduled update check, but `Register-WingetterUpdateWatcherTask` is only reachable through `tools\Register-UpdateWatcher.ps1` in a repo checkout. The release exe and the downloaded launcher have no `tools\` folder.
  Evidence: `Register-WingetterUpdateWatcherTask` and `New-WingetterUpdateWatcherTaskActionArguments` (`src\Wingetter.UpdateWatcher.ps1`) build a `powershell.exe -File <ScriptPath>` action. Nothing in `src\Wingetter.Ui.ps1` calls them. WAU and Patch My PC Home Updater make the schedule a main feature.
  Touches: `src\Wingetter.UpdateWatcher.ps1`, `src\Wingetter.Ui.ps1` (Settings page), `Wingetter.ps1` / `tools\Build-WingetterExe.ps1` (a `-UpdateCheck` entry point the task can call), `tools\Test-UpdateWatcher.ps1`.
  Acceptance:
  - From Settings, a user of either launch type can turn the daily check on and off.
  - The task runs the same exe or a stable copy of the launcher with an update-check switch, and writes results under `%APPDATA%\Wingetter\logs\update-checks`.
  - Turning it off unregisters the task.
  Complexity: M

- [ ] P3 — Flag an upgrade that reported success but left the version unchanged
  Why: some packages upgrade "successfully" on every run because the new version installs beside the old one or the installer does nothing. The user sees SUCCESS and the same update again next time.
  Evidence: nothing re-reads the installed version after an upgrade; `Get-WinGetInstalledVersion` is only called for the details panel. MSEndpointMgr, 2026-07-30: side-by-side products "can trap winget upgrade --all in perpetual reinstalls". winget-cli #6602 shows an upgrade installing a second instance.
  Touches: `src\Wingetter.Ui.ps1` (worker result handling), `src\Wingetter.WinGet.ps1`, `src\Wingetter.Groups.ps1` (report row), `tools\Test-WinGetRunner.ps1`.
  Acceptance:
  - After an upgrade that exits 0, the worker reads the installed version once. When it equals the version from before the run, the row reads "SUCCESS (version unchanged)" with the detail "WinGet reported success but still lists <version>. This app may install side by side."
  - The run report carries the before and after versions.
  - Installs and uninstalls are not re-read.
  - A test covers changed and unchanged versions with captured `winget list` output.
  Complexity: M

- [ ] P3 — Remember the run options between sessions
  Why: "Install silently when supported", "Accept package and source agreements" and "Include pinned updates" go back to their defaults at every launch, so anyone who works differently has to untick them each time.
  Evidence: `New-WingetterDefaultSettings` (`src\Wingetter.Common.ps1`) stores the icon mode, icon cache age, window bounds and update sort. `SilentCheck` and `AcceptCheck` are `IsChecked="True"` in the XAML and `IncludePinnedCheck` is `IsChecked="False"`, with no load or save.
  Touches: `src\Wingetter.Common.ps1` (settings schema and defaults), `src\Wingetter.Ui.ps1` (load at startup, save on change), `tools\Test-UiSmoke.ps1`.
  Acceptance:
  - The three options are saved when changed and restored at the next launch.
  - A settings file without them loads with today's defaults.
  - The UI smoke starts from a settings file that turns two of them off and checks the boxes.
  Complexity: S

- [ ] P3 — Prune old run logs and stop creating a folder for a cancelled review
  Why: every review of a plan leaves a folder under `%APPDATA%\Wingetter\logs`, even when the user cancels, and nothing ever removes run logs.
  Evidence: `New-WingetterRunLogDirectory` (`src\Wingetter.WinGet.ps1`) is called before the plan dialog opens. Update-check logs are trimmed to a keep count in `src\Wingetter.UpdateWatcher.ps1`. Run logs have no such step.
  Touches: `src\Wingetter.WinGet.ps1`, `src\Wingetter.Ui.ps1` (the three call sites), `src\Wingetter.Common.ps1` (keep count), `tools\Test-WinGetRunner.ps1`.
  Acceptance:
  - The run log folder is created when a run starts, not when the review opens. A cancelled review leaves nothing behind.
  - At startup, run log folders beyond the newest 50 are deleted, and the count is a setting.
  - The folder of the report currently shown is never deleted.
  - A test with a temp log root covers the pruning.
  Complexity: S

- [ ] P3 — Add "Report this entry" to a not-found result and show the catalog's check date
  Why: catalog IDs go stale as publishers rename packages. 136 had gone by 2026-12-24, and the people who hit a dead one first are users.
  Evidence: OpenWin shows its catalog check date and "links to a pre-filled issue report for broken packages". winutil fixed OpenCode's renamed ID only after it broke (PR #5270). Wingetter's results already identify `0x8A150014` as "WinGet has no package with this ID", and `catalog/winget.json` has no check date field.
  Touches: `src\Wingetter.Ui.ps1` (result row action, About text), `src\Wingetter.Catalog.ps1`, `tools\Test-CatalogIds.ps1` (writes the date), `catalog/winget.json`, `src\Wingetter.Diagnostics.ps1`.
  Acceptance:
  - A NOT FOUND result has a "Report this entry" action that opens the browser on a new-issue page with the title, package ID, catalog version and WinGet version filled in. Nothing is sent until the user submits the form.
  - `Test-CatalogIds.ps1` records the date of its last passing run in `catalog/winget.json`, and the app shows "Catalog checked against winget on <date>" in its About text and diagnostics.
  Complexity: S

- [ ] P3 — Run the UI smoke under PowerShell 7 and record what breaks
  Why: Microsoft deprecated Windows PowerShell 5.1 on 2026-11-17. Windows 11 26H2 and Server 2025 are the last versions with it on by default, the next has it as a Feature on Demand, and a later one drops it. Nobody knows yet whether Wingetter's window runs under PowerShell 7.
  Evidence: KB5137172. `Wingetter.ps1` says `#Requires -Version 5.1` and has no edition check, the update watcher's task runs `powershell.exe`, and PS2EXE's README says it "can only compile Powershell 5.1 compatible scripts".
  Touches: `tools\Test-UiSmoke.ps1`, `tools\Invoke-Validation.ps1`, `Wingetter.ps1`, README (requirements).
  Acceptance:
  - The UI smoke has been run under `pwsh -STA` and either passes or each failure is listed here as its own item.
  - The README says which PowerShell versions the script launch supports.
  - When it passes, release validation runs the smoke under both hosts.
  Complexity: M

- [ ] P3 — Remove the unreferenced `work\` folder from the repository
  Why: 52 tracked files, about 10 MB of design mockups and v6.2.0-era smoke screenshots, come down with every clone and nothing uses them.
  Evidence: `git ls-files work` lists 52 files. Grep finds no reference to `work\` in `README.md`, `src\` or `tools\`, and `tools\Test-UiSmoke.ps1` writes to the temp folder by default.
  Touches: `work\`, `.gitignore`.
  Acceptance:
  - `git ls-files work` prints nothing and `.gitignore` lists `work/`.
  - `tools\Invoke-Validation.ps1` still passes.
  Complexity: S

### Notes on existing items

- "Make the first key of a broad search cheaper": the catalog rows are `Border`/`Grid` children of a plain `StackPanel` per category in `Show-WinGetInstallerGUI`. Microsoft Learn ("Optimizing performance: controls") says virtualization is lost when "item containers are added directly to the ItemsControl". The virtualization route therefore means moving to an `ItemsControl`/`ListBox` over data items with `VirtualizingStackPanel` and `VirtualizingPanel.IsVirtualizingWhenGrouping`, not a property change.
- "Give the exe a real version in diagnostics": raw-script launches have the same gap. `Get-WingetterModuleDirectory` sets `$Script:WingetterRoot` to `%TEMP%\Wingetter`, which has neither `release\manifest.json` nor `Wingetter.ps1`, so `Get-WingetterSelfUpdateStatus` and `Get-WingetterDiagnosticsCatalogInfo` report unknown or blank there too. The new-release notice above needs this fixed first.
- "Apply to SignPath Foundation": their terms ask for a published code signing policy, multi-factor authentication for the team, and software that has "already be released in the form that should be signed". Smart App Control raises the stakes: Microsoft's FAQ says there is "no way to bypass Smart App Control protection for individual apps", and UniGetUI (v2027.1.0) and Patch My PC Home Updater (5.4.6.2) both shipped fixes for it in December 2026. Ask SignPath whether a PS2EXE-wrapped script qualifies before building the workflow.
- "Stop fetching app icons from Google by default": winutil made the same change in PR #5199 (closed 2026-11-03), bundling a 48 px PNG per app because the favicon service returned the GitHub logo for some apps and a generic globe for others. `www.google.com/s2/favicons` answers with a 301 to a `gstatic.com/faviconV2` address. Icons are cached for 30 days (`IconCacheTtlDays` in `src\Wingetter.Common.ps1`), so Google is contacted on first launch and when the cache expires, not on every launch.
- "Expose uninstall from the Installed page": WinGet 1.29.290 added "Block admin uninstall of user package", so an elevated Wingetter can't remove a user-scope app. MSEndpointMgr's 2026-07-30 review says of winget manifests that "Uninstall is not validated", so confirm each removal from the installed scan after the run instead of trusting exit 0.
- "Optional: remove desktop shortcuts": winget-cli #1045 ("Add a flag to install/upgrade packages without creating desktop shortcuts") is still open with 55 thumbs-up.
- "Register the check-only update watcher from Settings": the task action runs `powershell.exe`, which ties it to Windows PowerShell 5.1. Keep that in mind with the PowerShell 7 item above.
