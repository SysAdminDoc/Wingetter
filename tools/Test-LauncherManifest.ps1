param(
    [string]$LauncherPath = (Join-Path $PSScriptRoot "..\Wingetter.ps1"),
    [string]$SourceDir = (Join-Path $PSScriptRoot "..\src"),
    [string]$CatalogPath = (Join-Path $PSScriptRoot "..\catalog\winget.json"),
    [string]$IconPackPath = (Join-Path $PSScriptRoot "..\catalog\icons.zip"),
    [string]$LibraryPath = (Join-Path $PSScriptRoot "..\catalog\winget-library.tsv")
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$failures = New-Object System.Collections.Generic.List[string]

function Add-Failure {
    param([string]$Message)
    $script:failures.Add($Message)
}

function Get-WingetterFileSha256 {
    param([string]$Path)

    $hashCommand = Get-Command Get-FileHash -ErrorAction SilentlyContinue
    if ($hashCommand) {
        return (Get-FileHash -LiteralPath $Path -Algorithm SHA256 -ErrorAction Stop).Hash.ToUpperInvariant()
    }

    $resolvedPath = (Resolve-Path -LiteralPath $Path).Path
    $stream = [System.IO.File]::OpenRead($resolvedPath)
    try {
        $sha256 = [System.Security.Cryptography.SHA256]::Create()
        try {
            $hashBytes = $sha256.ComputeHash($stream)
            return ([System.BitConverter]::ToString($hashBytes)).Replace("-", "").ToUpperInvariant()
        } finally {
            if ($sha256 -is [System.IDisposable]) { $sha256.Dispose() }
        }
    } finally {
        $stream.Dispose()
    }
}

if (!(Test-Path $LauncherPath)) {
    Add-Failure "Missing launcher at $LauncherPath."
}
if (!(Test-Path $SourceDir)) {
    Add-Failure "Missing source directory at $SourceDir."
}
if (!(Test-Path $CatalogPath)) {
    Add-Failure "Missing canonical catalog at $CatalogPath."
}
if (!(Test-Path $IconPackPath)) {
    Add-Failure "Missing icon pack at $IconPackPath."
}
if (!(Test-Path $LibraryPath)) {
    Add-Failure "Missing WinGet library at $LibraryPath."
}

if ($failures.Count -eq 0) {
    $launcherText = Get-Content -Path $LauncherPath -Raw

    if ($launcherText -match 'WINGETTER_MODULE_BASE_URL') {
        Add-Failure "Launcher must use the canonical module source URL; environment-controlled redirects are not allowed."
    }

    # Extract the module file list.
    $listMatch = [regex]::Match($launcherText, '(?ms)\$Script:WingetterModuleFiles\s*=\s*@\((?<list>.*?)\)')
    if (-not $listMatch.Success) {
        Add-Failure "Launcher does not declare `$Script:WingetterModuleFiles."
    } else {
        $expectedFiles = @(
            ($listMatch.Groups['list'].Value -split ',') |
                ForEach-Object { $_.Trim().Trim('"').Trim("'") } |
                Where-Object { $_ -and $_.EndsWith('.ps1') }
        )

        # Extract the embedded hashtable.
        $hashesMatch = [regex]::Match($launcherText, '(?ms)\$Script:WingetterModuleHashes\s*=\s*@\{(?<body>.*?)\}')
        if (-not $hashesMatch.Success) {
            Add-Failure "Launcher does not declare `$Script:WingetterModuleHashes."
        } else {
            $body = $hashesMatch.Groups['body'].Value
            $entries = @{}
            foreach ($line in $body -split "`r?`n") {
                $entry = [regex]::Match($line, "^\s*'(?<file>[^']+)'\s*=\s*'(?<hash>[A-F0-9]+)'\s*$")
                if ($entry.Success) {
                    $entries[$entry.Groups['file'].Value] = $entry.Groups['hash'].Value.ToUpperInvariant()
                }
            }

            if ($entries.Count -ne $expectedFiles.Count) {
                Add-Failure "Launcher hashtable has $($entries.Count) entries but the module list has $($expectedFiles.Count)."
            }

            foreach ($file in $expectedFiles) {
                if (-not $entries.ContainsKey($file)) {
                    Add-Failure "Launcher hashtable is missing an entry for '$file'."
                    continue
                }
                $modulePath = Join-Path $SourceDir $file
                if (!(Test-Path $modulePath)) {
                    Add-Failure "Source module '$modulePath' does not exist."
                    continue
                }
                $actual = Get-WingetterFileSha256 -Path $modulePath
                if ($actual -ne $entries[$file]) {
                    Add-Failure "Launcher hashtable for '$file' is stale. Expected (from disk) $actual, embedded $($entries[$file]). Re-run tools\Sync-LauncherManifest.ps1."
                }
            }

            foreach ($entryKey in @($entries.Keys)) {
                if ($expectedFiles -notcontains $entryKey) {
                    Add-Failure "Launcher hashtable contains '$entryKey' which is not in the module list."
                }
            }
        }

        $catalogHashMatch = [regex]::Match($launcherText, '(?ms)\$Script:WingetterCatalogHash\s*=\s*\x27(?<hash>[A-F0-9]+)\x27')
        if (-not $catalogHashMatch.Success) {
            Add-Failure "Launcher does not declare a canonical catalog SHA256."
        } else {
            $actualCatalogHash = Get-WingetterFileSha256 -Path $CatalogPath
            if ($actualCatalogHash -ne $catalogHashMatch.Groups['hash'].Value.ToUpperInvariant()) {
                Add-Failure "Launcher catalog hash is stale. Expected (from disk) $actualCatalogHash, embedded $($catalogHashMatch.Groups['hash'].Value). Re-run tools\Sync-LauncherManifest.ps1."
            }
        }

        $iconPackHashMatch = [regex]::Match($launcherText, '(?m)^\$Script:WingetterIconPackHash\s*=\s*\x27(?<hash>[A-F0-9]{64})\x27')
        if (-not $iconPackHashMatch.Success) {
            Add-Failure "Launcher does not declare an icon pack SHA256."
        } else {
            $actualIconPackHash = Get-WingetterFileSha256 -Path $IconPackPath
            if ($actualIconPackHash -ne $iconPackHashMatch.Groups['hash'].Value) {
                Add-Failure "Launcher icon pack hash is stale. Expected (from disk) $actualIconPackHash, embedded $($iconPackHashMatch.Groups['hash'].Value). Re-run tools\Sync-LauncherManifest.ps1."
            }
        }

        $libraryHashMatch = [regex]::Match($launcherText, '(?m)^\$Script:WingetterLibraryHash\s*=\s*\x27(?<hash>[A-F0-9]{64})\x27')
        if (-not $libraryHashMatch.Success) {
            Add-Failure "Launcher does not declare a WinGet library SHA256."
        } else {
            $actualLibraryHash = Get-WingetterFileSha256 -Path $LibraryPath
            if ($actualLibraryHash -ne $libraryHashMatch.Groups['hash'].Value) {
                Add-Failure "Launcher WinGet library hash is stale. Expected (from disk) $actualLibraryHash, embedded $($libraryHashMatch.Groups['hash'].Value). Re-run tools\Sync-LauncherManifest.ps1."
            }
        }

        # Downloads come from the launcher's own release tag, so the ref has to
        # be the tag named by the .VERSION header.
        $versionMatch = [regex]::Match($launcherText, '(?m)^\s*\.VERSION\s*\r?\n\s*v?(?<version>\d+\.\d+\.\d+)')
        $sourceRefMatch = [regex]::Match($launcherText, "(?m)^\`$Script:WingetterSourceRef\s*=\s*'(?<ref>[^']*)'")
        if (-not $versionMatch.Success) {
            Add-Failure "Launcher has no .VERSION header."
        } elseif (-not $sourceRefMatch.Success) {
            Add-Failure "Launcher does not declare `$Script:WingetterSourceRef."
        } elseif ($sourceRefMatch.Groups['ref'].Value -ne "v$($versionMatch.Groups['version'].Value)") {
            Add-Failure "Launcher source ref '$($sourceRefMatch.Groups['ref'].Value)' does not match the .VERSION header (v$($versionMatch.Groups['version'].Value)). Re-run tools\Sync-LauncherManifest.ps1."
        }
        if ($launcherText -match 'SysAdminDoc/Wingetter/main/(src|catalog)') {
            Add-Failure "Launcher has a download URL fixed to 'main'. Module and catalog URLs must be built from `$Script:WingetterSourceRef."
        }
    }

    # Exercise the verifier directly: extract the embedded hashtable + the
    # Test-WingetterModuleHash function from the launcher into the current
    # scope, then call it against a real source file (positive) and a
    # deliberately tampered copy (negative). This proves the launcher's
    # verification path catches a hash mismatch.
    if ($failures.Count -eq 0) {
        $tampered = Join-Path ([System.IO.Path]::GetTempPath()) ("wingetter-tampered-" + [System.Guid]::NewGuid().ToString("N") + ".ps1")
        try {
            "# tampered content" | Set-Content -Path $tampered -Encoding UTF8

            $hashtableBlock = [regex]::Match($launcherText, '(?ms)\$Script:WingetterModuleHashes\s*=\s*@\{.*?\}').Value
            $catalogHashBlock = [regex]::Match($launcherText, '(?ms)\$Script:WingetterCatalogHash\s*=\s*\x27[^\x27]+\x27').Value
            $functionBlock = [regex]::Match($launcherText, '(?ms)function Test-WingetterModuleHash\s*\{.*?\n\}').Value
            $catalogFunctionBlock = [regex]::Match($launcherText, '(?ms)function Test-WingetterCatalogHash\s*\{.*?\n\}').Value
            if ([string]::IsNullOrWhiteSpace($hashtableBlock) -or [string]::IsNullOrWhiteSpace($catalogHashBlock) -or [string]::IsNullOrWhiteSpace($functionBlock) -or [string]::IsNullOrWhiteSpace($catalogFunctionBlock)) {
                Add-Failure "Could not extract launcher hash blocks or verifier functions for probe."
            } else {
                . ([scriptblock]::Create($hashtableBlock + "`n" + $catalogHashBlock + "`n" + $functionBlock + "`n" + $catalogFunctionBlock))

                $positiveOk = $false
                try {
                    Test-WingetterModuleHash -Path (Join-Path $SourceDir "Wingetter.Common.ps1") -FileName "Wingetter.Common.ps1"
                    $positiveOk = $true
                } catch {
                    Add-Failure "Test-WingetterModuleHash rejected a canonical module: $($_.Exception.Message)"
                }

                if ($positiveOk) {
                    $negativeOk = $false
                    try {
                        Test-WingetterModuleHash -Path $tampered -FileName "Wingetter.Common.ps1"
                    } catch {
                        if ($_.Exception.Message -match "SHA256 mismatch") {
                            $negativeOk = $true
                        } else {
                            Add-Failure "Test-WingetterModuleHash failed on a tampered file with unexpected message: $($_.Exception.Message)"
                        }
                    }
                    if (-not $negativeOk) {
                        Add-Failure "Test-WingetterModuleHash accepted a tampered file - the hash-pin defense is broken."
                    }
                }

                $catalogPositiveOk = $false
                try {
                    Test-WingetterCatalogHash -Path $CatalogPath
                    $catalogPositiveOk = $true
                } catch {
                    Add-Failure "Test-WingetterCatalogHash rejected the canonical catalog: $($_.Exception.Message)"
                }
                if ($catalogPositiveOk) {
                    $catalogNegativeOk = $false
                    try {
                        Test-WingetterCatalogHash -Path $tampered
                    } catch {
                        if ($_.Exception.Message -match "catalog SHA256 mismatch") {
                            $catalogNegativeOk = $true
                        } else {
                            Add-Failure "Test-WingetterCatalogHash failed on a tampered file with an unexpected message: $($_.Exception.Message)"
                        }
                    }
                    if (-not $catalogNegativeOk) {
                        Add-Failure "Test-WingetterCatalogHash accepted a tampered file - the catalog hash-pin defense is broken."
                    }
                }

                # Download order: the release tag first, then `main`. A stand-in
                # Invoke-WebRequest serves local files per URL, so the launcher's
                # own download function runs without touching the network.
                $saveFunctionBlock = [regex]::Match($launcherText, '(?ms)function Save-WingetterSourceFile\s*\{.*?\n\}').Value
                $sourceRefBlock = [regex]::Match($launcherText, "(?m)^\`$Script:WingetterSourceRef\s*=\s*'[^']*'").Value
                $sourceBaseBlock = [regex]::Match($launcherText, '(?m)^\$Script:WingetterSourceBaseUrl\s*=\s*"[^"]*"').Value
                if ([string]::IsNullOrWhiteSpace($saveFunctionBlock) -or [string]::IsNullOrWhiteSpace($sourceRefBlock) -or [string]::IsNullOrWhiteSpace($sourceBaseBlock)) {
                    Add-Failure "Could not extract the launcher's download function and source ref for the download-order probe."
                } else {
                    . ([scriptblock]::Create($sourceRefBlock + "`n" + $sourceBaseBlock + "`n" + $saveFunctionBlock))

                    $servedFiles = @{}
                    $requestedUrls = New-Object System.Collections.Generic.List[string]
                    function Invoke-WebRequest {
                        [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', 'UseBasicParsing', Justification = 'Declared so the launcher call binds the way it does on the real cmdlet.')]
                        [CmdletBinding()]
                        param([string]$Uri, [switch]$UseBasicParsing, [string]$OutFile)
                        $script:requestedUrls.Add($Uri)
                        if (-not $script:servedFiles.ContainsKey($Uri)) { throw "No stand-in file for $Uri." }
                        Copy-Item -LiteralPath $script:servedFiles[$Uri] -Destination $OutFile -Force
                    }

                    $probeDir = Join-Path ([System.IO.Path]::GetTempPath()) ("wingetter-download-probe-" + [System.Guid]::NewGuid().ToString("N"))
                    New-Item -ItemType Directory -Path $probeDir -Force | Out-Null
                    try {
                        $probeModule = "Wingetter.Common.ps1"
                        $realModule = Join-Path $SourceDir $probeModule
                        $realHash = Get-WingetterFileSha256 -Path $realModule
                        $changedModule = Join-Path $probeDir "changed.ps1"
                        ("# A different revision of the module." + ("`n# filler" * 20)) | Set-Content -Path $changedModule -Encoding UTF8
                        $tagUrl = "$Script:WingetterSourceBaseUrl/$Script:WingetterSourceRef/src/$probeModule"
                        $mainUrl = "$Script:WingetterSourceBaseUrl/main/src/$probeModule"

                        # A released launcher after `main` has moved on: the tag still has its module.
                        $servedFiles[$tagUrl] = $realModule
                        $servedFiles[$mainUrl] = $changedModule
                        $releasedTarget = Join-Path $probeDir "released.ps1"
                        try {
                            Save-WingetterSourceFile -RelativePath "src/$probeModule" -Target $releasedTarget -ModuleFileName $probeModule
                        } catch {
                            Add-Failure "A released launcher could not load its module from the release tag after main changed: $($_.Exception.Message)"
                        }
                        if ((Test-Path $releasedTarget) -and (Get-WingetterFileSha256 -Path $releasedTarget) -ne $realHash) {
                            Add-Failure "The download-order probe saved a module that does not match the launcher's hash."
                        }
                        if ($requestedUrls -contains $mainUrl) {
                            Add-Failure "The launcher asked main for a module its release tag already had."
                        }

                        # A launcher from `main` between releases: the tag has the older module, main has the current one.
                        $requestedUrls.Clear()
                        $servedFiles[$tagUrl] = $changedModule
                        $servedFiles[$mainUrl] = $realModule
                        $devTarget = Join-Path $probeDir "dev.ps1"
                        try {
                            Save-WingetterSourceFile -RelativePath "src/$probeModule" -Target $devTarget -ModuleFileName $probeModule
                        } catch {
                            Add-Failure "A launcher from main could not fall back to main's module: $($_.Exception.Message)"
                        }
                        if (!(Test-Path $devTarget) -or (Get-WingetterFileSha256 -Path $devTarget) -ne $realHash) {
                            Add-Failure "The main fallback did not save the module that matches the launcher's hash."
                        }

                        # Neither place has a matching module: nothing may be saved.
                        $servedFiles[$mainUrl] = $changedModule
                        $rejectedTarget = Join-Path $probeDir "rejected.ps1"
                        $rejected = $false
                        try {
                            Save-WingetterSourceFile -RelativePath "src/$probeModule" -Target $rejectedTarget -ModuleFileName $probeModule
                        } catch {
                            $rejected = $true
                        }
                        if (-not $rejected -or (Test-Path $rejectedTarget)) {
                            Add-Failure "The launcher kept a module that matched neither the release tag's nor main's expected hash."
                        }
                    } finally {
                        Remove-Item -Path $probeDir -Recurse -Force -ErrorAction SilentlyContinue
                    }
                }
            }
        } finally {
            Remove-Item -Path $tampered -Force -ErrorAction SilentlyContinue
        }
    }
}

if ($failures.Count -gt 0) {
    Write-Host "Launcher manifest validation failed:" -ForegroundColor Red
    foreach ($failure in $failures) {
        Write-Host " - $failure" -ForegroundColor Red
    }
    exit 1
}

Write-Host "Launcher manifest validation passed."
