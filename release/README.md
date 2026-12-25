# Release artifacts

`Wingetter.exe` and the bundled icons are checked into the repository so a contributor can verify and use the launcher without rebuilding it. The hashes in `manifest.json` are the contract. If an artifact changes in the working tree without a matching manifest update, local validation fails.

## Verifying

```powershell
pwsh -NoProfile -File .\tools\Test-ReleaseArtifact.ps1
```

The verifier reads `release/manifest.json` and recomputes the SHA256 of each listed `path`. It then regenerates the bundled launcher from the current modular source, checks that the manifest and the `Wingetter.exe` version metadata reference that bundle hash, and compares the recorded Authenticode status with the live EXE. The repository-level validation command runs this check too:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\Invoke-Validation.ps1
```

## Updating

When a new `Wingetter.exe` is checked in (typically at release tag time), update `release/manifest.json` with the new hash, size, bundled-source hash, PS2EXE version, EXE metadata, and Authenticode status. The same tool can regenerate the manifest for you:

```powershell
pwsh -NoProfile -File .\tools\Test-ReleaseArtifact.ps1 -Update
```

`-Update` rewrites `release/manifest.json` from the live file hashes and the current source bundle. Commit the result alongside the binary change.

## Building

`Wingetter.exe` is built from the bundled launcher with [PS2EXE](https://www.powershellgallery.com/packages/ps2exe) on a Windows host:

```powershell
Install-Module -Name PS2EXE -Scope CurrentUser
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\Build-WingetterExe.ps1 -RunPS2EXE
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\Test-ReleaseArtifact.ps1 -Update
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\Invoke-Validation.ps1
```

### Signed builds

Once the SignPath Foundation project is approved, the release exe comes from `.github/workflows/release-signed.yml` instead. Start it by hand from the Actions tab on the release commit, approve the signing request in SignPath, then download the `wingetter-signed` artifact, put its `Wingetter.exe` at the repository root and run `Test-ReleaseArtifact.ps1 -Update` so the manifest records the signed file. Until the `SIGNPATH_*` repository variables and the `SIGNPATH_API_TOKEN` secret exist, the workflow builds the same exe unsigned. `packaging/signpath/release.xml` is the artifact configuration to paste into the SignPath project whenever it changes.

## Publishing

`Wingetter.ps1` downloads its modules and the catalog from the tag named by its `.VERSION` header (`v6.3.0` for version 6.3.0) and checks them against the hashes it carries. Two things follow for a release:

- Tag the commit that holds both the launcher and the modules it hashes. Run `tools\Sync-LauncherManifest.ps1` after the version bump so the hashes and the source ref are current, and commit before tagging.
- Attach `Wingetter.ps1` to the GitHub release next to `Wingetter.exe`. That copy is the one that keeps working when `main` moves on.

`tools\Build-WingetterExe.ps1` rebuilds from the current modular source. It concatenates the `src\` modules into a bundled launcher, parser-checks it, and hands it to PS2EXE. The build embeds the bundled launcher's SHA256 in the EXE version metadata and signs with a local code-signing certificate when one is available. Without a certificate, keep the unsigned state explicit in `release\manifest.json` and rely on the checked SHA256, size, bundled-source hash, and Authenticode status.
