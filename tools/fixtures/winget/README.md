# WinGet Output Fixtures

Captured and curated samples of WinGet CLI output. `tools\Test-WinGetRunner.ps1` uses them to check that classification and parsing don't depend on the locale. The files are plain text, so you can add a locale by capturing the output, redacting any user paths, and dropping the file here.

Each fixture pairs a representative piece of `winget` output with what the runner should make of it.

| Fixture | What it covers |
|---|---|
| `install-success-en.txt` | English install success with exit code 0. Expected status `SUCCESS`. |
| `upgrade-uptodate-en.txt` | English "No available upgrade found" with exit code 0. Expected status `UP TO DATE` through the text fallback. |
| `upgrade-uptodate-de.txt` | German "Es wurde kein verfügbares Upgrade gefunden" with exit code `-1978335189` (`0x8A15002B`, UPDATE_NOT_APPLICABLE). Expected status `UP TO DATE` through the exit code, since the text fallback doesn't match German prose. |
| `upgrade-uptodate-es.txt` | Spanish "No se encontró ninguna actualización aplicable" with the same exit code, `-1978335189`. Expected status `UP TO DATE` through the exit code. |
| `install-failure-en.txt` | English installer failure with a non-zero exit. Expected status `FAILED`. |
| `pin-list-blocking.txt` | A `winget pin list` row with `Blocking` in the pin type column. |
| `pin-list-gating.txt` | A `winget pin list` row with `Gating` in the pin type column. |
| `pin-list-pinning.txt` | A `winget pin list` row with `Pinning` (the default pin) in the pin type column. |
| `pin-list-empty.txt` | "There are no pins configured." |
| `list-updates-available.txt` | `winget list` with two catalog packages, one of which has an update available. |
| `show-full-en.txt` | `winget show` output with the full installer block (publisher, installer type, URL, SHA256 and homepage). |
| `list-name-collision.txt` | `winget list` with a package whose ID (`Test`) is a substring of another row's ID (`TestTools.Pro`) and of the column-name word "Test". It exercises the column-boundary matcher, so a substring match on the longer ID isn't mistaken for the shorter one. |
| `list-300-rows.txt` | A 300-row `winget list`. 120 rows carry a `Fixture.AppNNN` ID the test asks about, the rest are `Contoso.ToolNNN`, every seventh row has an available version, and row 3 prints its ID in lower case. The test parses it against 710 IDs and fails if that takes a second of CPU time. |

When you add a locale fixture for `UP TO DATE` classification, pair it with the exit code WinGet returns for that locale's run. Classification has to pass on the exit code alone. The English text fallback only runs when the exit code is 0, so it never rescues a failed run.
