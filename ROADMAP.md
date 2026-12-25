# Roadmap - Wingetter

Actionable work only. Historical and completed roadmap material is archived in CHANGELOG.md; blocked work is kept in Roadmap_Blocked.md.

## Actionable Items

- Make the first key of a broad search cheaper. One letter can match most of the catalog, and re-stacking those rows plus the WPF layout pass took 100 to 700 ms on a busy PC in the UI smoke. Typing isn't blocked, since filtering waits for a pause, but the first results could paint sooner. Worth trying UI virtualization for the catalog list, or reordering rows in place instead of removing and re-adding them.
- Apply to SignPath Foundation for free code signing, so SmartScreen stops warning about `Wingetter.exe`. That needs a code signing policy section in the README and one hand-started release workflow that builds the exe on a GitHub-hosted runner.
- Stop fetching app icons from Google by default. At startup Wingetter asks `https://www.google.com/s2/favicons` for all 710 app domains unless Private icon mode is on, so Google sees every launch. Ship the icons with the app (a sprite or a zip built from the catalog at release time) and keep the letter icons as the fallback, or make Private icon mode the default.
## Research-Driven Additions

The evidence for each item is in RESEARCH.md.

### Notes on existing items

- "Make the first key of a broad search cheaper": the catalog rows are `Border`/`Grid` children of a plain `StackPanel` per category in `Show-WinGetInstallerGUI`. Microsoft Learn ("Optimizing performance: controls") says virtualization is lost when "item containers are added directly to the ItemsControl". The virtualization route therefore means moving to an `ItemsControl`/`ListBox` over data items with `VirtualizingStackPanel` and `VirtualizingPanel.IsVirtualizingWhenGrouping`, not a property change.
- "Apply to SignPath Foundation": their terms ask for a published code signing policy, multi-factor authentication for the team, and software that has "already be released in the form that should be signed". Smart App Control raises the stakes: Microsoft's FAQ says there is "no way to bypass Smart App Control protection for individual apps", and UniGetUI (v2027.1.0) and Patch My PC Home Updater (5.4.6.2) both shipped fixes for it in December 2026. Ask SignPath whether a PS2EXE-wrapped script qualifies before building the workflow.
- "Stop fetching app icons from Google by default": winutil made the same change in PR #5199 (closed 2026-11-03), bundling a 48 px PNG per app because the favicon service returned the GitHub logo for some apps and a generic globe for others. `www.google.com/s2/favicons` answers with a 301 to a `gstatic.com/faviconV2` address. Icons are cached for 30 days (`IconCacheTtlDays` in `src\Wingetter.Common.ps1`), so Google is contacted on first launch and when the cache expires, not on every launch.