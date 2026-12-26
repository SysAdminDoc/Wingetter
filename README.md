# Wingetter

A PowerShell GUI for picking Windows software and installing it in bulk with [Windows Package Manager (winget)](https://learn.microsoft.com/en-us/windows/package-manager/winget/). Think Ninite, but with 710 hand-picked apps and full winget integration. The Library page lists every other package in winget too, 17,672 right now.

![PowerShell](https://img.shields.io/badge/PowerShell-5.1+-blue?logo=powershell&logoColor=white)
![Version](https://img.shields.io/badge/version-v6.4.0-blue)
![Apps](https://img.shields.io/badge/Apps-710-green)
![Library](https://img.shields.io/badge/Library-17%2C672_packages-green)
![Categories](https://img.shields.io/badge/Categories-39-orange)
![License](https://img.shields.io/badge/License-MIT-yellow)

<p align="center">
  <a href="https://ko-fi.com/X8K126YVER">
    <img height="42" src="https://storage.ko-fi.com/cdn/kofi2.png?v=3" alt="Buy me a coffee on Ko-fi" />
  </a>
</p>

<p align="center">
  <sub><em>If this project helps you, a coffee helps me keep working on it.</em></sub>
</p>

![Wingetter's Explore page with three apps in the review queue](screenshot.png)

## Quick Launch

[**Download Wingetter.exe**](https://github.com/SysAdminDoc/Wingetter/releases/latest/download/Wingetter.exe) from the latest release, or grab [`Wingetter.ps1`](https://github.com/SysAdminDoc/Wingetter/releases/latest/download/Wingetter.ps1) if you'd rather run the plain script.

It's one file either way, so open it and take a look before you run it. Double-click the `.exe`, or right-click `Wingetter.ps1` and choose **Run with PowerShell**. The script fetches its own modules from GitHub and checks each one's SHA256 against the hashes baked into the launcher, so a tampered download won't load. There's nothing to install.

`Wingetter.exe` isn't code-signed yet (see [Code signing policy](#code-signing-policy)), so Windows SmartScreen may warn the first time you run it. Every release page lists the file's SHA256, and you can compare it with `Get-FileHash .\Wingetter.exe`.

## Features

Wingetter ships **710 applications** across **39 categories**, and its Library has the rest of the winget community source.

### Finding apps

- Dark and light themes. It starts dark, one click switches, and your pick is remembered. Settings can make it follow the Windows app theme and text size, and a Windows contrast theme is used automatically.
- A workspace rail with Explore, Library, Installed, Updates, Profiles, Policy, Diagnostics, Settings and About pages. They share one review queue and the same page actions.
- The Library page holds all 17,672 packages in the winget community source, the same list sites like winget.run show. You can search it by name, package ID, publisher or tag and narrow it to one category. Whatever you tick joins the review queue next to catalog apps. When a catalog search comes up empty, **Search all of WinGet** runs the same search in the Library.
- A catalog that fits one to four columns to the window's width, next to a selection panel that stays on screen, where you can drop single apps from the list you've reviewed.
- Ranked local search over names, package IDs, categories, built-in groups and the publisher part of the ID. It also matches installed state, source, scope, update state and pin state.
- A sidebar that jumps to any of the 39 categories, and category headers that collapse and expand when you click them.
- Select all or clear all, per category or for everything on screen. Hold Shift and click to select a range.
- 10 built-in groups that select a common setup in one click.
- App rows, category sections and sidebar jumps all work from the keyboard, with visible focus states and screen-reader labels for packages.
- Tooltips show the app name and its WingetId.
- App icons ship with Wingetter in `catalog/icons.zip`, so the window shows them without going online. The few apps the pack doesn't cover get a colored letter. Turn on **Fetch missing app icons from Google** if you'd like real icons for those too.
- A splash screen shows loading progress while the window is built.
- When a newer release is out, a link appears beside the version in the header. Wingetter learns that from one small request a day and never downloads or installs the new version by itself.

### Installing and updating

- Select any combination of apps and a background worker installs them one after another while the window stays usable.
- A preflight plan comes before every run. Review what will run and skip packages that are current, pinned, blocked or unresolved. The JSON plan is saved with the run logs.
- Update mode switches from installing to upgrading the apps you already have. When winget says an update worked but the old version is still listed afterwards, the log flags it instead of showing a plain success.
- To uninstall, tick the apps and click **Uninstall selected** on the Installed page. You get the same review plan first, and any ticked app that isn't installed is skipped.
- When winget has no package for a catalog app, its log row has a **Report this entry** link. It opens a new GitHub issue in your browser with the app, its ID and your versions filled in, and nothing is sent until you submit it. The About page shows the date the catalog was last checked against winget.
- Installed apps are detected in the background. The scan prefers `Microsoft.WinGet.Client`, falls back to `winget list`, and caches the versions it finds under `%APPDATA%\Wingetter`.
- WinGet pin controls let you see pin state, add standard, blocking or installed-version pins, remove pins, and opt into updating pinned packages.
- Silent install and accepting agreements are checkboxes, for hands-free deployment. These run options, including Include pinned updates, stay the way you left them for the next launch.
- **Remove new desktop shortcuts** (off by default) cleans up the icons installers drop on the desktop. It only deletes shortcuts that appeared during the run and point at an app the run wrote, and the log lists each one.
- Wingetter group profiles can keep vetted WinGet `version`, `scope`, `architecture`, `installer-type`, `locale`, `location` and `custom` options per package.
- An optional Windows scheduled task checks for available updates. Turn it on with **Check my apps for updates every day** on the Settings page, from the exe or the script. It respects pins, source policy, deferrals and maintenance windows, skips metered networks, rotates its logs, and never installs anything by itself.
- The offline cache downloads the selected installers in the background with `winget download`, writes an offline manifest, and generates a replay script for launching them later.
- A Windows notification tells you when a batch finishes.
- Wingetter checks for winget at launch. It tells missing, disabled, constrained and broken states apart, and reports whether the client is a stable, prerelease or old build, along with its feature gates. A WinGet version newer than the app knows about shows as unknown.
- WinGet repair goes through App Installer registration and `Microsoft.WinGet.Client`, with JSONL bootstrap logs, instead of raw package downloads. Repair is skipped when policy or constrained language mode would block it.

### Profiles, import and export

- Save a selection as a named group and load it again later.
- **Compare with this PC** checks a starter or saved group against the installed-app scan and lists what's missing, current, waiting for an update, pinned or blocked by source policy. **Select missing** ticks only the missing apps, ready for review. The comparison runs no winget command and changes nothing.
- **Profile gallery** lists the public profiles checked into this repo. It verifies their SHA256 hashes, shows every package ID and source for review, and imports only as a selection.
- Export a selection as a standalone PS1 installer script, a reusable Wingetter group profile, a file for `winget import`, or a declarative `.winget` configuration file.
- Import official WinGet export or import JSON, Wingetter group JSON, or a plain array of package IDs. Packages that aren't in the catalog are ticked through the Library, so a list exported from another PC comes across whole.
- Copy the raw `winget install` commands to the clipboard.

### Trust and policy

- Click an app to see its source, publisher, installed and latest version, installer type, URL, SHA256 and any metadata warnings.
- An optional allowed-source mode blocks packages from outside your trusted sources. It can export `winget source add` commands, including explicit `Microsoft.Rest` private sources.

### Logs and diagnostics

- The install log panel shows a color-coded result per app (success, skipped or failed) and a summary.
- Structured run logs go under `%APPDATA%\Wingetter\logs`, with stdout, stderr and a JSON result record per package. On WinGet 1.29+ the runs use the cleaner `--no-progress` output where it's supported.
- The diagnostics bundle is one redacted support ZIP. It holds catalog and version info, recent logs, update-check summaries, migration reports, WinGet info, source and pin lists, and redacted source policy data.
- A finished install or update run produces a migration report you can export as Markdown or JSON, with the preflight plan, summary counts, commands, result paths, versions and sources.

## Built-in Groups

Pre-configured package groups for common use cases:

| Group | Description |
|---|---|
| Essential PC Setup | Chrome, Firefox, 7-Zip, VLC, Notepad++, Everything, and more |
| Web Developer | VS Code, Git, Node.js, Docker, Postman, Windows Terminal |
| Python Developer | VS Code, Git, Python 3.13, Miniconda, PyCharm, DBeaver |
| Creative Suite | GIMP, Krita, Inkscape, Blender, OBS, Kdenlive |
| Gaming PC | Steam, Discord, Epic, GOG, Playnite, Moonlight, Sunshine |
| Privacy & Security | Firefox, Mullvad Browser, Bitwarden, ProtonVPN, VeraCrypt, simplewall |
| System Admin | PowerShell 7, Windows Terminal, WinSCP, PuTTY, Sysinternals |
| Streaming Setup | OBS, Streamlabs, VoiceMeeter, Discord, ShareX, FFmpeg |
| Office & Productivity | LibreOffice, Thunderbird, Bitwarden, Todoist, Obsidian, PDF24 |
| 3D Printing Workshop | Cura, PrusaSlicer, Bambu Studio, OrcaSlicer, FreeCAD, OpenSCAD |

## Categories

| Category | Apps | | Category | Apps |
|---|---:|---|---|---:|
| System Utilities | 50 | | Runtimes & SDKs | 46 |
| Developer Tools | 37 | | Messaging & Email | 36 |
| CLI Tools | 35 | | Code Editors & IDEs | 33 |
| Hardware & Diagnostics | 31 | | File Management | 30 |
| Networking & Remote | 30 | | Gaming | 26 |
| Imaging & Design | 22 | | Desktop Customization | 21 |
| Web Browsers | 20 | | Video Tools | 20 |
| Note-Taking | 20 | | Music & Audio | 16 |
| Cloud & DevOps | 16 | | Media Players | 15 |
| Science & Education | 15 | | VPN & Privacy | 14 |
| Documents & Office | 13 | | PDF & E-Books | 13 |
| Passwords & Encryption | 13 | | Other | 13 |
| Productivity | 12 | | Security | 11 |
| Screenshot & Recording | 10 | | Cloud Storage | 10 |
| 3D Printing & CAD | 10 | | Emulators | 10 |
| Terminals & Shells | 9 | | AI & LLM Tools | 9 |
| Audio Production | 9 | | VC++ Redistributables | 8 |
| Backup & Sync | 8 | | Database Tools | 8 |
| Compression | 5 | | Virtualization | 4 |
| Package Managers | 2 | | | |

## Requirements

- Windows 10 or 11
- Windows PowerShell 5.1, which ships with Windows 10 and up. `Wingetter.ps1` also runs under PowerShell 7 (tested with 7.6). `Wingetter.exe` and the daily update check always use Windows PowerShell 5.1.
- Windows Package Manager (winget). Wingetter detects it and offers to install it when it's missing.
- An internet connection, for installing packages

## Usage

### Quick Start

```powershell
# Run directly
.\Wingetter.ps1

# Or from anywhere
powershell -ExecutionPolicy Bypass -File "C:\Path\To\Wingetter.ps1"
```

### Workflow

1. Launch the script. A splash screen shows progress while the window loads.
2. Use the workspace rail to move between Explore, Installed, Updates, Profiles, Policy, Diagnostics, Settings and About.
3. Browse categories from the sidebar, or type in the search bar to find apps.
4. Check the boxes for everything you want to install. Shift-click selects a range.
5. Optionally turn on **Install silently when supported** and **Accept package and source agreements**.
6. Click **Review and install** to go over the preflight plan and remove anything that shouldn't run.
7. Start the reviewed plan and watch the results in the log panel, color-coded per app.
8. Save the selection as a named group for next time, or export it as a standalone PS1 or JSON file.

### Exporting and importing

**Export selection** writes the current selection in one of four formats.

- WinGet import JSON is an official `winget import` file with `Sources`, `Packages` and `PackageIdentifier` entries.
- Wingetter group JSON is a portable profile you can import back into Wingetter on any machine. It keeps the legacy `PackageIds` list for compatibility and adds `Packages` entries when a package carries vetted install options.
- PowerShell Script is a self-contained `.ps1` that installs your selected packages with no dependencies. Hand it to a coworker or drop it in your deployment pipeline. The script passes arguments as PowerShell arrays, so source names, install locations and custom installer values with spaces stay quoted correctly.
- WinGet Configuration is a declarative `.winget` file built on `Microsoft.WinGet.DSC/WinGetPackage` resources. Validate it with `winget configure validate -f .\configuration.winget --disable-interactivity` before you apply it on another machine.

**Export report** becomes available after an install or update run and writes a migration report as Markdown or JSON. The report lists the selected packages, status counts, commands, result log paths, installed and available versions, sources, scan timestamps, and any import warnings.

**Retry failed (N)** sits next to it when the last run left failures. It sends the failed, stopped and not-run packages back through the review dialog with the install options they had. A package that a retry can't fix, like an ID winget doesn't have, stays out, and the button's tooltip says why.

**Export diagnostics** on the Diagnostics page writes a redacted support ZIP, and `tools\Export-DiagnosticsBundle.ps1` does the same from the command line. The bundle holds catalog and version metadata, recent `%APPDATA%\Wingetter\logs` files, update-check summaries, the latest migration report when there is one, `winget --info`, `winget source list`, `winget pin list`, and source policy exports with private REST headers redacted.

**Import group** accepts official WinGet import or export JSON, Wingetter group JSON, or a plain JSON array of package IDs. Packages that aren't in the Wingetter catalog are reported and skipped. Safe package metadata such as WinGet `Version` and Wingetter `InstallOptions` is kept, with an import warning so you can review it before a run starts. Raw `Override` and arbitrary argument fields are rejected.

**Profile gallery** opens the read-only profile index checked in at `profiles/gallery.json`. Each profile file under `profiles/gallery/` has to match its SHA256 hash, and it may hold only package IDs, names and sources plus a constrained set of safe install options. A profile is imported only after you accept the package review dialog. A gallery import selects packages in Wingetter and never starts an install or update.

### Icons and source policy

App icons come from `catalog/icons.zip`, which holds one 32 px PNG per publisher domain in the catalog (536 of 553 right now). The launcher downloads it with the modules, checks its pinned SHA256 and keeps it for later launches, and `Wingetter.exe` carries it inside. By default nothing is fetched for the apps it leaves out. **Fetch missing app icons from Google**, in Trust and privacy and on the Settings page, changes that from the next launch on. It's saved in `%APPDATA%\Wingetter\settings.json`. Those downloads go over HTTPS to Google's favicon hosts and nowhere else, use short timeouts, and are cached for the configured TTL. A response over 256 KB, or one that isn't an image, is thrown away.

The only other request the window makes by itself is the update notice. At most once a day, at startup, it reads `release/manifest.json` from this repository on `raw.githubusercontent.com` and compares the version there with its own. Nothing about your PC is sent. Clear **Tell me when a newer Wingetter is out** on the Settings page to stop it. The choice is saved in the same settings file, and each check leaves one line in `%APPDATA%\Wingetter\logs\self-update-check.log`.

The corporate source policy is stored at `%APPDATA%\Wingetter\source-policy.json`. Turn on **Enforce trusted source policy** to refuse selected packages whose source isn't listed there. Sources can carry optional priority values, and **Export source report** on the Diagnostics page writes reproducible `winget source add` commands. It adds `--priority` only for WinGet 1.30 and later. WinGet 1.29 has the option too, but only as an experimental feature that's off by default. Private source headers are redacted by default. Use `Export-WingetterSourcePolicy -IncludeRawHeaders` only when you mean to create a policy file with secrets in it. `Get-WingetterSourcePolicyDrift` compares the policy's sources with live `winget source list` output and reports missing, extra, changed, explicit, trust and priority drift.

### Scheduled Update Checks

Run a one-time check without installing updates:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\Invoke-UpdateCheck.ps1 -SkipMeteredNetwork -Toast
```

The easy way to schedule it is **Check my apps for updates every day** on the Settings page. That registers a current-user task for 9:00 AM which runs `Wingetter.exe -UpdateCheck`, or for a script launch, a runner Wingetter copies to `%LOCALAPPDATA%\Wingetter\UpdateCheck` along with the modules it needs. Unticking the box removes the task. From a repo checkout you can also pick the time yourself:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\Register-UpdateWatcher.ps1 -DailyAt 09:00
```

Update-check logs are written under `%APPDATA%\Wingetter\logs\update-checks`. A check that fails adds a line to `update-check-errors.log` in the same folder.

Update policy is stored at `%APPDATA%\Wingetter\update-policy.json` or passed with `-UpdatePolicyPath`. It supports a global `GlobalNotBeforeUtc` and `MaxDeferrals`, local maintenance windows, and per-package `PackagePolicies` with `PackageId`, `NotBeforeUtc`, `MaxDeferrals` and `DeferralCount`. Updates that are deferred or fall outside a window are logged in the check result. Wingetter only reports updates and never installs them by itself.

### Offline Download Cache

Use **Download cache** in the toolbar, or run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\Invoke-OfflineCache.ps1 -PackageId Google.Chrome,Mozilla.Firefox -AcceptAgreements
```

The cache folder contains `offline-manifest.json`, per-package download metadata, and `install-offline.ps1`. The manifest records each cached installer's SHA256 and byte size, and the replay script refuses to launch a file that changed after download.

## Catalog Validation

The catalog lives in `catalog/` and the validation tools in `tools/`. One command runs every check:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\Invoke-Validation.ps1
```

`Invoke-Validation.ps1` runs the catalog, catalog ID, profile, gallery, WinGet runner, search, package-source, source-policy, update, diagnostics, offline-cache, icon-download, configuration, accessibility, UI smoke screenshot (once under Windows PowerShell 5.1 and again under PowerShell 7 when it's installed), release-artifact, launcher-manifest, bundle, XAML, and PSScriptAnalyzer checks. Pass `-SkipAnalyzerInstall` if the run should fail when PSScriptAnalyzer is missing instead of installing it.

`Wingetter.ps1` is the launcher, and the runtime code lives in the `Wingetter.*.ps1` modules under `src/`. When there's no `src/` folder next to it, the launcher downloads those modules, the catalog, the icon pack and the Library file from GitHub and checks their hashes. It asks for the files of its own release tag first, so a saved copy of a released launcher keeps working after `main` changes. A launcher taken from `main` between releases falls back to `main`'s files.

`catalog/winget.json` is the single source of truth for the app catalog, and `catalog/groups.json` is the source for the built-in groups. Local runs load the catalog JSON directly, and packaged runs embed a base64 snapshot generated from the same file. `Sync-EmbeddedCatalog.ps1` refreshes only the built-in group fallback and verifies that the catalog module uses the canonical JSON loader. `Test-Catalog.ps1` checks that the launcher and modules parse, that versions agree, that package IDs are unique, and that built-in group references, catalog loading, the README counts and the changelog format are all in order. It also reads `catalog/winget-library.tsv`, the Library's list, and checks that every catalog app is in it and that the Library page's search finds them.

`Test-CatalogIds.ps1` compares every package ID in the catalog, the built-in groups and the gallery profiles with the winget community source index. An ID that has left winget fails the check, and so does one that only differs in letter case, since winget's exact match is case-sensitive. The index is a 4 MB download from winget's CDN that's kept for 24 hours. With no network the check reports SKIPPED, and the validation summary says so instead of counting it as a pass. Run it with `-RecordCheckDate` before a release to write today's date into the catalog as `idsCheckedUtc`, then run `Sync-EmbeddedCatalog.ps1` and `Sync-LauncherManifest.ps1`, since the catalog's hash is pinned.

## Contributing

Pull requests are welcome, and a new app is the usual one. The whole catalog is `catalog/winget.json`. Add the app to the `apps` list of the category it fits:

```json
{
    "name": "Google Chrome",
    "wingetId": "Google.Chrome",
    "iconDomain": "google.com",
    "iconUrl": "https://www.google.com/s2/favicons?sz=32&domain=google.com"
}
```

`iconDomain` is the publisher's bare domain, and `iconUrl` is the favicon address for that same domain, written exactly as above. Raise the category's `count` and the file's `appCount` by one. This README repeats the app total in the badge, the Features line and the category table, so change those too.

Then add its icon to the pack, refresh the generated files and run the two catalog checks. `Build-IconPack.ps1` keeps the icons it already has and only fetches domains that are new. It asks Google first, and when Google has nothing it tries the icon the app's own site publishes:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\Build-IconPack.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\Sync-EmbeddedCatalog.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\Sync-LauncherManifest.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\Test-Catalog.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\Test-CatalogIds.ps1
```

`Test-Catalog.ps1` checks the counts, the icon address and duplicate IDs. `Test-CatalogIds.ps1` looks the ID up in the winget source index.

The Library's list is generated. To refresh it from today's winget index, run the generator (Python 3.10 or later with PyYAML) and pin the new file's hash:

```powershell
py -3 tools\build_winget_library.py
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\Sync-LauncherManifest.ps1
```

It reads the same index and manifest files the winget client downloads, and caches them, so the first run takes about eight minutes and later ones about two. A new catalog app needs this too, since every catalog app has to be in the Library.

A new entry gets reviewed on a few points:

- The ID resolves in the `winget` source with the same letter case. `winget show --id <ID> --exact --source winget` should find it.
- The domain belongs to the app's publisher. A download mirror doesn't count.
- The pull request says whether the app is free, paid or a trial, and what it costs.

## Code signing policy

Free code signing provided by [SignPath.io](https://about.signpath.io), certificate by [SignPath Foundation](https://signpath.org).

Signing is still being set up, so `Wingetter.exe` stays unsigned until the first signed release. From then on the exe on the release page is built from this repository by GitHub Actions ([the release workflow](.github/workflows/release-signed.yml), with the signing rules in [packaging/signpath](packaging/signpath/release.xml)), and each release is approved by hand before it's signed.

- Committers and reviewers: [SysAdminDoc](https://github.com/SysAdminDoc)
- Approvers: [SysAdminDoc](https://github.com/SysAdminDoc)

### Privacy

Wingetter collects no telemetry or analytics and never gives your PC an ID. These are the only connections it makes:

- winget, which Wingetter runs for every scan, install and update, talks to Microsoft's package sources and to each app publisher's download server.
- Once a day at startup the update notice reads `release/manifest.json` from `raw.githubusercontent.com`. The request carries nothing about your PC, and **Tell me when a newer Wingetter is out** on the Settings page turns it off. A diagnostics bundle reads the same file when you make one.
- `Wingetter.ps1` downloads its modules, catalog and icon pack from `raw.githubusercontent.com` when there's no `src` folder beside it. `Wingetter.exe` has them built in.
- With **Fetch missing app icons from Google** turned on (it's off by default), icons the app doesn't include come from Google's favicon service.

The release link and "Report this entry" open a page in your browser only when you click them, and a report is sent only if you submit it on GitHub.

## License

MIT

Made with PowerShell and too much caffeine.
