# Roadmap - Wingetter

Actionable work only. Historical and completed roadmap material is archived in CHANGELOG.md; blocked work is kept in Roadmap_Blocked.md.

## Actionable Items

- Make the first key of a broad search cheaper. One letter can match most of the catalog, and re-stacking those rows plus the WPF layout pass took 100 to 700 ms on a busy PC in the UI smoke. Typing isn't blocked, since filtering waits for a pause, but the first results could paint sooner. Worth trying UI virtualization for the catalog list, or reordering rows in place instead of removing and re-adding them.
- Give the exe a real version in diagnostics. `Get-WingetterSelfUpdateStatus` reads `release\manifest.json` and the diagnostics catalog summary reads the `.VERSION` header of `Wingetter.ps1`, both from the app's root folder. A downloaded `Wingetter.exe` has neither file, so its diagnostics bundle reports the version as unknown (blank in the catalog summary) and an update as available. `$Script:WingetterVersion` and the bundle hash in the exe's version info already have the answers.
- Apply to SignPath Foundation for free code signing, so SmartScreen stops warning about `Wingetter.exe`. That needs a code signing policy section in the README and one hand-started release workflow that builds the exe on a GitHub-hosted runner.
- Stop fetching app icons from Google by default. At startup Wingetter asks `https://www.google.com/s2/favicons` for all 765 app domains unless Private icon mode is on, so Google sees every launch. Ship the icons with the app (a sprite or a zip built from the catalog at release time) and keep the letter icons as the fallback, or make Private icon mode the default.
- Remove `$StartSmokeScenario` from `src\Wingetter.Ui.ps1`. It's left over from the old timer-driven smoke and nothing calls it. The live smoke is the `if ($SmokeTest)` block at the end of `Show-WinGetInstallerGUI`.
