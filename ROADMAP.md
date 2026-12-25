# Roadmap - Wingetter

Actionable work only. Historical and completed roadmap material is archived in CHANGELOG.md; blocked work is kept in Roadmap_Blocked.md.

## Actionable Items

- Make the first key of a broad search cheaper. One letter can match most of the catalog, and re-stacking those rows plus the WPF layout pass took 100 to 700 ms on a busy PC in the UI smoke. Typing isn't blocked, since filtering waits for a pause, but the first results could paint sooner. Worth trying UI virtualization for the catalog list, or reordering rows in place instead of removing and re-adding them.
- Give the exe a real version in diagnostics. `Get-WingetterSelfUpdateStatus` reads `release\manifest.json` and the diagnostics catalog summary reads the `.VERSION` header of `Wingetter.ps1`, both from the app's root folder. A downloaded `Wingetter.exe` has neither file, so its diagnostics bundle reports the version as unknown (blank in the catalog summary) and an update as available. `$Script:WingetterVersion` and the bundle hash in the exe's version info already have the answers.
- Apply to SignPath Foundation for free code signing, so SmartScreen stops warning about `Wingetter.exe`. That needs a code signing policy section in the README and one hand-started release workflow that builds the exe on a GitHub-hosted runner.
- Stop fetching app icons from Google by default. At startup Wingetter asks `https://www.google.com/s2/favicons` for all 765 app domains unless Private icon mode is on, so Google sees every launch. Ship the icons with the app (a sprite or a zip built from the catalog at release time) and keep the letter icons as the fallback, or make Private icon mode the default.
- Remove `$StartSmokeScenario` from `src\Wingetter.Ui.ps1`. It's left over from the old timer-driven smoke and nothing calls it. The live smoke is the `if ($SmokeTest)` block at the end of `Show-WinGetInstallerGUI`.

## Research-Driven Additions

Research pass of 2026-12-24. The evidence is in RESEARCH.md.

### P0

- [ ] P0 — Replace or remove the 136 catalog IDs that no longer exist in the winget community source
  Why: 136 of the 765 apps (17.8%) are planned as READY and then fail with "no package found", because `New-WingetterRunPlan` only marks an empty ID as UNRESOLVED. Six of the ten built-in groups and the `privacy-baseline` gallery profile include at least one of these IDs. Another 17 IDs differ from the index only in letter case, and Microsoft Learn documents `--exact` as case-sensitive.
  Evidence:
  - The ID cross-check against `Public/index.db` in `https://cdn.winget.microsoft.com/cache/source2.msix` (2026-12-24, 17,604 packages) finds the 136 missing IDs.
  - About 71 have a renamed successor. Examples: `MartiCliment.UniGetUI` → `Devolutions.UniGetUI`, `ProtonTechnologies.ProtonVPN` → `Proton.ProtonVPN`, `henrypp.simplewall` → `Henry++.simplewall`, `Zed.Zed` → `ZedIndustries.Zed`, `dbeaver.dbeaver` and the group's `DBeaver.DBeaver` → `DBeaver.DBeaver.Community`, `geek.PDF24Creator` → `geeksoftwareGmbH.PDF24Creator`, `angryip.ipscan` → `angryziber.AngryIPScanner`.
  - About 65 are gone, for example `Microsoft.Skype` (Skype retired 2025-05-05) and `RustDesk.RustDesk` (removed after a PUA flag, winget-cli #6107).
  - microsoft/winget-pkgs has no manifest folder for RustDesk, Zed, Gradle, Scoop, FileZilla or Skype.
  Touches: `catalog/winget.json`, `catalog/groups.json`, `profiles/gallery/privacy-baseline.wingetter.json` plus its hash in `profiles/gallery.json`, README counts and category table (pinned by `tools/Test-Catalog.ps1`), `tools/Sync-EmbeddedCatalog.ps1`, `tools/Sync-LauncherManifest.ps1` (catalog hash), CHANGELOG.
  Acceptance:
  - Every `wingetId` in the catalog, the groups and the gallery profiles exists in the current `source2.msix` index, with letter case matching the index's `id` column.
  - Each rename is checked by publisher and homepage, not by name alone. Spurious name matches such as Maven, PHP, Scala and FileZilla are resolved by hand.
  - Removed apps are dropped, and the README badge, totals and category counts match the new numbers.
  Complexity: M

### P1

- [ ] P1 — Classify winget exit codes from the upstream return-code table
  Why: the current mapping hides failures and misreports results. `$Script:WinGetUpToDateExitCodes` in `src\Wingetter.WinGet.ps1` maps `0x8A15002A` to "UPDATE_NOT_APPLICABLE", but upstream that code is `APPINSTALLER_CLI_ERROR_INVALID_MANIFEST`, so an invalid manifest shows as UP TO DATE. Reboot-required, app-in-use, not-found and admin-context results all show as plain FAILED.
  Evidence:
  - winget-cli `src/AppInstallerSharedLib/Public/AppInstallerErrors.h` (`0x8A15002A` INVALID_MANIFEST, `0x8A15002B` UPDATE_NOT_APPLICABLE) and `doc/.../returnCodes.md`. The codes needed: `0x8A150109`/`0x8A15010B` reboot; `0x8A150101`/`0x8A150103`/`0x8A150111` in use; `0x8A150102` install in progress; `0x8A150014` no package found; `0x8A15007D` admin context; `0x8A15010F` blocked by policy; `0x8A15010C` cancelled by user.
  - winutil's `Install-WinUtilProgramWinget.ps1` treats 3010 and 1641 as "a restart is needed".
  - `tools\Test-WinGetRunner.ps1` currently asserts that `-1978335190` means UP TO DATE (in the R-020 loop and the Spanish fixture check).
  Touches: `src\Wingetter.WinGet.ps1` (`$Script:WinGetUpToDateExitCodes`, `Get-WinGetExitCodeMeaning`, `Get-WinGetOperationStatus`), the run-summary and log colouring in `src\Wingetter.Ui.ps1`, `src\Wingetter.Groups.ps1` (migration report counts), `tools\Test-WinGetRunner.ps1`, `tools\fixtures\winget\README.md`.
  Acceptance:
  - A table-driven test covers each code above, plus 3010, 1641, 0 and 1603.
  - `0x8A15002A` classifies as FAILED.
  - Reboot codes give a "SUCCESS (restart needed)" status, and the run summary names the packages that need a restart.
  - In-use and install-in-progress results are marked retryable.
  - The English text fallback only runs when the exit code is 0.
  - The Spanish fixture is paired with `-1978335189`.
  Complexity: S

- [ ] P1 — Make catalog ID existence a default validation check, using the winget source index
  Why: the opt-in `-CheckWingetAvailability` sampler in `tools\Test-Catalog.ps1` (`Assert-PackageAvailability`) runs `winget show` on 25 IDs per run and is not part of `tools\Invoke-Validation.ps1`. That is how 136 dead IDs built up.
  Evidence: `Assert-PackageAvailability` and the `$CheckWingetAvailability` switch in `tools\Test-Catalog.ps1`. The `source2.msix` index holds every community ID in one 4.3 MB download (`packages.id`). winutil also has no ID check, and its PR #5270 replaced a removed ID (`SST.opencode` → `Anomaly.OpenCode`) after the fact.
  Touches: a new `tools\Test-CatalogIds.ps1`, or a `-SourceIndexPath` mode in `tools\Test-Catalog.ps1`. Also `tools\Invoke-Validation.ps1` and the README "Catalog Validation" text.
  Acceptance:
  - Validation downloads or reuses a cached `source2.msix` (cache under 24 hours old).
  - It reads `Public/index.db` with `System.Data.SQLite`-free parsing or a bundled reader, and fails on any catalog, group or gallery ID that is absent or differs in case.
  - With the network unavailable, it reports SKIPPED rather than passing.
  - A fixture index with one removed ID makes it fail.
  Complexity: M

- [ ] P1 — Download launcher modules and the catalog from the launcher's own release tag, not `main`
  Why: `Get-WingetterModuleDirectory` in `Wingetter.ps1` always fetches `raw.githubusercontent.com/SysAdminDoc/Wingetter/main/src/*` but checks the downloads against hashes frozen into that copy of the launcher. Any saved `Wingetter.ps1` stops starting ("SHA256 mismatch … after 3 attempts") at the first `src\` commit after it was downloaded.
  Evidence:
  - The `$baseUrl` and `$catalogUrl` literals in `Wingetter.ps1`.
  - Raw URLs accept tags: `https://raw.githubusercontent.com/SysAdminDoc/Wingetter/v6.3.0/Wingetter.ps1` returned HTTP 200 on 2026-12-24.
  - The v6.3.0 release has only `Wingetter.exe` as an asset, and the README links `blob/main/Wingetter.ps1`.
  Touches: `Wingetter.ps1` (URL built from the `.VERSION` header or a synced ref constant), `tools\Sync-LauncherManifest.ps1`, `tools\Test-LauncherManifest.ps1`, README Quick Launch, `release\README.md`, the release checklist (attach `Wingetter.ps1`).
  Acceptance:
  - A launcher saved from a release keeps starting after `main`'s modules change. Test this by serving a modified module at the `main` path and the release module at the tag path.
  - `Test-LauncherManifest.ps1` fails when the URL ref and the `.VERSION` header disagree.
  - README Quick Launch links `releases/latest/download/Wingetter.ps1`.
  Complexity: M

- [ ] P1 — Send all icon downloads through one hardened download helper
  Why: the startup icon loader skips the URL scheme check that the documented helper has, and neither of them caps the response size. The helper it bypasses is unused (flaw class: missing input validation on outbound fetches).
  Evidence: the `$iconScript` runspace block in `Show-WinGetInstallerGUI` (`src\Wingetter.Ui.ps1`) calls `WebRequest.Create` directly. `Save-WingetterIconDownload` has the https check but also reads the body to the end, and its only caller `Get-AppIcon` is never called. The v6.2.0 CHANGELOG says icon downloads are HTTPS-only. `tools\Test-Catalog.ps1` accepts any `^https?://` `iconUrl`.
  Touches: `src\Wingetter.Ui.ps1` (`Save-WingetterIconDownload`, `Get-AppIcon`, the `$iconScript` loader), `tools\Test-Catalog.ps1`, plus a new icon-download test wired into `tools\Invoke-Validation.ps1`.
  Acceptance:
  - Startup icons and every other icon fetch use one helper that requires https, caps the body (for example 256 KB), checks that the bytes decode as an image, and only contacts the favicon host or bundled icons.
  - `Get-AppIcon` is deleted or becomes that helper.
  - A test shows the helper refusing `file://`, `http://` and an oversized response.
  Complexity: S

- [ ] P1 — Stop calling every current WinGet client "Prerelease", and gate `--priority` on 1.30
  Why:
  - `Get-WinGetClientReadiness` in `src\Wingetter.WinGet.ps1` defaults to `LatestStableVersion = "1.28.240"` and `LatestPrereleaseVersion = "1.29.280"`. Stable 1.29.280, 1.29.380 and 1.30.320 users therefore see "Prerelease" in the status tooltip and diagnostics.
  - `Test-WingetterWinGetSourcePrioritySupported` (`src\Wingetter.Sources.ps1`) and the `SourcePriority` feature flag enable `--priority` from 1.29.0, but in 1.29 the feature is experimental and off by default.
  Evidence:
  - GitHub releases: v1.29.280 (2026-06-24), v1.29.290 (2026-08-24), v1.29.380 (2026-09-21) and v1.30.320 (2026-12-08) are not prereleases. v1.30.310 (2026-11-24), v1.29.250 and v1.29.240 are prereleases without a `-preview` suffix.
  - The v1.29.380 notes say "Experimental under `sourcePriority`; defaulted to disabled". The v1.30.320 notes say source priority "is now available without enabling an experimental feature".
  - `tools\Test-WinGetRunner.ps1` asserts that v1.29.280 is Prerelease.
  Touches: `src\Wingetter.WinGet.ps1` (`Get-WinGetClientReadiness`), `src\Wingetter.Sources.ps1` (`Test-WingetterWinGetSourcePrioritySupported`), `tools\Test-WinGetRunner.ps1`, `tools\Test-SourcePolicy.ps1`.
  Acceptance:
  - The channel comes from shipped lists of known stable and known prerelease versions, taken from the GitHub releases at release time, not from "at or above the 1.29.280 constant". A version-only rule would misread suffixless prereleases such as v1.30.310. `Get-WinGetClientReadiness` stays offline.
  - The stable list ends at 1.30.320. A version in neither list reports the existing "Unknown" channel, not Prerelease.
  - The tests expect v1.30.320 and v1.29.380 to be Stable, and v1.30.310 and v1.30.140-preview to be Prerelease.
  - `--priority` is only emitted for 1.30.0 and later, and a test builds a 1.29.380 command without it.
  Complexity: S

### P2

- [ ] P2 — Pass `--output-locale en-US` on every winget call whose output Wingetter parses (winget 1.30+)
  Why: `Get-WinGetShowField` matches English labels ("Publisher", "Installer Url", "Installer SHA256"). On a non-English display language the details panel will probably warn "Missing publisher metadata" for every package (needs live validation). The two `source list` parsers look for the English `Name` and `Argument` headers. The `winget list` and `pin list` parsers work from ID tokens and need no change.
  Evidence: the v1.30.320 release notes describe `--output-locale`, "available on every command … takes precedence over" the `output.locale` setting. Code: `Get-WinGetPackageDetails` (the `show` call and its `Get-WinGetShowField` reads), `ConvertFrom-WinGetSourceListText` used by `Get-WingetterSourceHealth` in `src\Wingetter.WinGet.ps1`, and `ConvertFrom-WingetterWinGetSourceListText` used by `Get-WingetterSourcePolicyDrift` in `src\Wingetter.Sources.ps1`.
  Touches: `src\Wingetter.WinGet.ps1` (one `Add-WinGetParseLocaleArguments` helper beside `Add-WinGetCleanOutputArguments`), `src\Wingetter.Sources.ps1`, `src\Wingetter.Diagnostics.ps1`, `tools\Test-WinGetRunner.ps1`.
  Acceptance:
  - For winget 1.30 and later, every `show` and `source list` call whose output is parsed includes `--output-locale en-US`. Older clients get no new argument.
  - Install and upgrade runs, whose output the user reads, are not forced to English.
  - A unit test checks the argument builder at 1.29.380 and 1.30.320.
  Complexity: S

- [ ] P2 — Report installed-scan failures, and fall back to the last good scan
  Why: a failed installed scan looks like a machine with nothing installed.
  - The scan-done branch of the `$installedTimer` tick in `Show-WinGetInstallerGUI` (`src\Wingetter.Ui.ps1`) never reads the sentinel's `Error` and shows "Installed-app scan complete." with zero badges.
  - `Get-WinGetInstalledCatalogPackages` (`src\Wingetter.WinGet.ps1`) writes `installed-cache.json` whatever the result, but nothing reads that file, so there is no last good state to fall back on.
  - In the same function a non-zero `winget list` exit is never recorded when the `Microsoft.WinGet.Client` import failed first (the usual case, since only the repair path installs the module), because `$errorMessage` already holds the import error.
  - A winget outage such as the 2026-10-23 Microsoft.PowerShell metadata bug (winget-cli #6613, which broke `winget list` for everyone with PowerShell 7) therefore shows no Installed badges and an empty Update view with no explanation.
  Evidence: the `__DONE__` branch of the `$installedTimer` tick; the cache write and the `if ($capture.ExitCode -ne 0 -and !$errorMessage)` line in `Get-WinGetInstalledCatalogPackages`. Grep for `installed-cache` and `Get-WingetterInstalledCachePath` in `src\` and `tools\` finds only the writer. winget-cli #6613 (opened 2026-10-23, closed 2026-10-24).
  Touches: `src\Wingetter.WinGet.ps1` (`Get-WinGetInstalledCatalogPackages`, a cache reader), the `$installedTimer` handler in `src\Wingetter.Ui.ps1`, `tools\Test-WinGetRunner.ps1`.
  Acceptance:
  - The scan result tells "fell back to `winget list`" apart from "scan failed" (exception, non-zero `winget list` exit, or no parsable output).
  - A failed scan does not overwrite a cache that has packages; it adds `lastError` and `lastFailedScanUtc` to it.
  - After a failed scan the UI shows the cached packages, the status bar says they are from the earlier scan's time and that the new scan failed, and the log panel gets the error.
  - A test with a failing capture stub keeps the old cache and returns its packages marked as stale.
  Complexity: S

- [ ] P2 — Remove the per-line, per-catalog-ID function calls from the `winget list` fallback parser
  Why: most users have no `Microsoft.WinGet.Client`, because only the repair path installs it. `ConvertFrom-WinGetListText` calls `Find-WinGetPackageIdColumn` for every unmatched catalog ID on every output line, which is up to 765 × N function calls under Windows PowerShell 5.1. The repo's own notes put that at about 1 ms per call, so installed badges probably arrive late (needs live validation).
  Evidence: `ConvertFrom-WinGetListText` and `Find-WinGetPackageIdColumn` in `src\Wingetter.WinGet.ps1`. The repo's working note of 2026-12-07 ("Don't put a function call or a pipeline per app back into the keystroke path").
  Touches: `src\Wingetter.WinGet.ps1`, `tools\Test-WinGetRunner.ps1`, `tools\fixtures\winget\`.
  Acceptance:
  - Each line is split into whitespace tokens once, and tokens are looked up in a case-insensitive `HashSet[string]` of catalog IDs, keeping the "rightmost, longest ID wins" rule.
  - `list-name-collision.txt` and `list-updates-available.txt` still pass.
  - A new 300-row fixture parses in under 1 s under Windows PowerShell 5.1, measured before and after in the test output.
  Complexity: S

- [ ] P2 — Add "Retry failed" after a run, using the existing report helper and the new exit-code classes
  Why: a failed run leaves the user to find and re-select the failed rows by hand. `Get-WingetterRetryPackagesFromReport` already extracts failed, cancelled and not-run packages with their install options, but no UI calls it.
  Evidence:
  - `Get-WingetterRetryPackagesFromReport` in `src\Wingetter.Groups.ps1` is called only from `tools\Test-ProfileJson.ps1`.
  - Competitors retry by cause: wintui's result screen retries "elevated when needed, plain retry for process-in-use failures", Wingetix retries MSI 1603 elevated, and UniGetUI 2027.1.0 names the blocking program.
  - The Intune Enterprise App Catalog retries three times, five minutes apart.
  Touches: `src\Wingetter.Ui.ps1` (a button next to "Export report", and `$ApplyPackageOperationDone`), `src\Wingetter.Groups.ps1`, `src\Wingetter.WinGet.ps1` (the retryable flag from the exit-code item), `tools\Test-UiSmoke.ps1`.
  Acceptance:
  - After a run with failures, a "Retry failed (N)" action loads exactly the retryable rows, with their original install options, into the normal preflight plan.
  - NOT_FOUND and INVALID_MANIFEST rows are listed as not retryable, with the reason.
  - The UI smoke covers the button state with a fixture report.
  Complexity: M

- [ ] P2 — Detect elevation and explain its consequences in the preflight plan and results
  Why: Wingetter never checks whether it runs elevated.
  - Non-elevated runs show one UAC prompt per machine-scope installer.
  - Elevated runs now fail on user-scope packages: `0x8A15007D` ADMIN_CONTEXT_ACTION_PROHIBITED.
  - Under Administrator Protection, machine-scope installs aren't matched between the user and the elevated account (#6688).
  Users currently see an unexplained FAILED.
  Evidence:
  - Grep finds no `IsInRole`, `WindowsPrincipal`, `RunAs` or `TokenElevation` in `src\` or `tools\`.
  - Microsoft Learn's winget overview: non-elevated runs prompt per app.
  - winget-cli #2999 ("Run as admin to avoid UAC spam?"), #6754 (asks to revert the elevated uninstall blocks on user-scope packages), #6701, #6688.
  - winutil's source says always-elevated runs make "every per-user app" return `-1978335107`.
  Touches: `src\Wingetter.WinGet.ps1` (a `Get-WingetterElevationState` helper, `New-WingetterRunPlan`), `Show-WingetterRunPlanDialog` in `src\Wingetter.Ui.ps1`, `src\Wingetter.Diagnostics.ps1`.
  Acceptance:
  - The plan header shows "Running as administrator" or "Not elevated: each machine-wide installer may ask for permission".
  - Results with `0x8A15007D` or `0x8A150056` show "Run Wingetter without administrator rights for this package".
  - The diagnostics bundle records the elevation state.
  - No automatic relaunch is added.
  Complexity: S

- [ ] P2 — Expose uninstall from the Installed page through the existing preflight plan
  Why: the backend already supports uninstall, but the UI has no uninstall action. `New-WingetterRunPlan -Action uninstall` returns NOT_INSTALLED for missing packages, and the WinGet adapter has an `Uninstall` operation (`src\Wingetter.Sources.ps1`). The repo's working notes say uninstall exists. Grep for "uninstall" in `src\Wingetter.Ui.ps1` finds nothing.
  Evidence: winget-tui v0.15.0 (2026-11-07) added "Batch uninstall from Installed". Patch My PC Home Updater offers bulk uninstall. Nintune warns WinGet uninstall is "particularly spotty", and winget-cli #6754 shows elevated uninstall of user-scope packages being blocked, so results need the elevation and exit-code work first.
  Touches: `src\Wingetter.Ui.ps1` (Installed page action, `Start-WingetterOperationWorker` action list), `src\Wingetter.WinGet.ps1` (`New-WinGetPackageOperationArguments` for uninstall, `--scope` when known), `src\Wingetter.Groups.ps1` (report), `tools\Test-UiSmoke.ps1`, README.
  Acceptance:
  - Selecting installed packages and choosing Uninstall builds an uninstall plan in the existing review dialog, runs it through the background worker, and writes a migration report with Uninstall rows.
  - Packages not detected as installed are skipped with NOT_INSTALLED.
  - The README feature list mentions uninstall.
  Complexity: M
  Depends on: the exit-code and elevation items above.

- [ ] P2 — Write catalog contribution rules and enforce the mechanical ones, starting with PR #2
  Why: open PR #2 (2026-12-08, Klakk) sets `iconUrl` to the publisher's own server. `iconUrl` overrides `iconDomain` in `ConvertFrom-WingetterCatalogJsonText`, so merging it would add a vendor host that every Wingetter with icons on contacts on first launch and again whenever the 30-day icon cache (`IconCacheTtlDays`) expires. `tools\Test-Catalog.ps1` accepts any `^https?://` value. The README's Contributing section still documents `@{ Name; WingetId; Icon = "${f}domain" }` module entries that v6.2.1 removed.
  Evidence: PR #2 diff (`"iconUrl": "https://tryklakk.com/assets/images/logo.png"`). All 765 current `iconUrl` values are `https://www.google.com/s2/favicons?sz=32&domain=<iconDomain>`. CHANGELOG v6.2.1 ("The duplicate 765-app PowerShell list was removed").
  Touches: `tools\Test-Catalog.ps1`, README "Contributing", `catalog/winget.json` schema notes.
  Acceptance:
  - `Test-Catalog.ps1` fails when `iconUrl` is not exactly the URL derived from `iconDomain`, or drops `iconUrl` from the schema.
  - It fails on an ID missing from the source index (see the P1 index check).
  - The README Contributing section shows the real JSON entry format and lists the review criteria: the ID resolves in the `winget` source, the domain is the publisher's, and paid or trial status is stated in the PR.
  - PR #2 gets a decision against those rules.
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

### Notes on existing items

- "Make the first key of a broad search cheaper": the catalog rows are `Border`/`Grid` children of a plain `StackPanel` per category in `Show-WinGetInstallerGUI`. Microsoft Learn ("Optimizing performance: controls") says virtualization is lost when "item containers are added directly to the ItemsControl". The virtualization route therefore means moving to an `ItemsControl`/`ListBox` over data items with `VirtualizingStackPanel` and `VirtualizingPanel.IsVirtualizingWhenGrouping`, not a property change.
- "Give the exe a real version in diagnostics": raw-script launches have the same gap. `Get-WingetterModuleDirectory` sets `$Script:WingetterRoot` to `%TEMP%\Wingetter`, which has neither `release\manifest.json` nor `Wingetter.ps1`, so `Get-WingetterSelfUpdateStatus` and `Get-WingetterDiagnosticsCatalogInfo` report unknown or blank there too.
- "Stop fetching app icons from Google by default": winutil made the same change in PR #5199 (merged 2026-11-03 EST), bundling a 48 px PNG per app because the favicon service returned the GitHub logo for 17 apps and a generic globe for 9. `www.google.com/s2/favicons` now answers with a 301 to `t0.gstatic.com/faviconV2`. Icons are cached for 30 days (`IconCacheTtlDays` in `src\Wingetter.Common.ps1`), so Google is contacted on first launch and when the cache expires rather than on every launch. Do the P0 catalog fix first, so the bundle isn't built for dead entries.
