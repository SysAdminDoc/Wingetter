param(
    [string]$ScriptPath = (Join-Path $PSScriptRoot "..\Wingetter.ps1"),
    [string]$SourceDir = (Join-Path $PSScriptRoot "..\src"),
    [string]$CatalogPath = (Join-Path $PSScriptRoot "..\catalog\winget.json"),
    [string]$GroupsPath = (Join-Path $PSScriptRoot "..\catalog\groups.json"),
    [string]$ReadmePath = (Join-Path $PSScriptRoot "..\README.md"),
    [string]$ChangelogPath = (Join-Path $PSScriptRoot "..\CHANGELOG.md"),
    [string]$ReleaseReadmePath = (Join-Path $PSScriptRoot "..\release\README.md"),
    [string]$ValidationScriptPath = (Join-Path $PSScriptRoot "Invoke-Validation.ps1"),
    [switch]$CheckWingetAvailability,
    [int]$AvailabilitySampleSize = 25
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$failures = New-Object System.Collections.Generic.List[string]

function Add-Failure {
    param([string]$Message)
    $script:failures.Add($Message)
}

function Read-JsonFile {
    param([string]$Path)
    if (!(Test-Path $Path)) {
        throw "Missing JSON file: $Path"
    }
    return (Get-Content -Path $Path -Raw | ConvertFrom-Json)
}

function Get-ScriptVersion {
    param([string]$Text)
    $versions = New-Object System.Collections.Generic.List[string]
    foreach ($pattern in @(
        '(?m)^\s*\.VERSION\s*\r?\n\s*(?<version>v?\d+\.\d+\.\d+)',
        '\$ver\.Text\s*=\s*"(?<version>v?\d+\.\d+\.\d+)"',
        'Title="Wingetter (?<version>v?\d+\.\d+\.\d+)',
        'HeaderVersion" Text="(?<version>v?\d+\.\d+\.\d+)"'
    )) {
        foreach ($match in [regex]::Matches($Text, $pattern)) {
            $version = $match.Groups["version"].Value
            if ($version -notmatch '^v') { $version = "v$version" }
            $versions.Add($version)
        }
    }
    return @($versions | Select-Object -Unique)
}

function Get-ReadmeCategoryCounts {
    param([string]$Readme)
    $counts = @{}
    $section = [regex]::Match($Readme, '(?ms)^## Categories\s*(?<body>.*?)(?=^## |\z)')
    if (!$section.Success) {
        Add-Failure "README.md is missing the Categories section."
        return $counts
    }

    $rowPattern = '^\|\s*(?<left>[^|]+?)\s*\|\s*(?<leftCount>\d+)\s*\|\s*\|\s*(?<right>[^|]*?)\s*\|\s*(?<rightCount>\d*)\s*\|'
    foreach ($match in [regex]::Matches($section.Groups["body"].Value, $rowPattern, [System.Text.RegularExpressions.RegexOptions]::Multiline)) {
        $left = $match.Groups["left"].Value.Trim()
        if ($left -and $left -ne "Category") {
            $counts[$left] = [int]$match.Groups["leftCount"].Value
        }
        $right = $match.Groups["right"].Value.Trim()
        $rightCount = $match.Groups["rightCount"].Value.Trim()
        if ($right -and $right -ne "Category" -and $rightCount) {
            $counts[$right] = [int]$rightCount
        }
    }
    return $counts
}

function Get-ReadmeGroupNames {
    param([string]$Readme)
    $names = New-Object System.Collections.Generic.List[string]
    $section = [regex]::Match($Readme, '(?ms)^## Built-in Groups\s*(?<body>.*?)(?=^## Categories)')
    if (!$section.Success) {
        Add-Failure "README.md is missing the Built-in Groups section."
        return @()
    }

    foreach ($match in [regex]::Matches($section.Groups["body"].Value, '^\|\s*(?<name>[^|]+?)\s*\|', [System.Text.RegularExpressions.RegexOptions]::Multiline)) {
        $name = $match.Groups["name"].Value.Trim()
        if ($name -and $name -ne "Group" -and $name -notmatch '^-+$') {
            $names.Add($name)
        }
    }
    return @($names)
}

function Get-CatalogAuditCachePath {
    Join-Path (Join-Path $env:APPDATA "Wingetter") "catalog-audit-cache.json"
}

function Get-CatalogAuditCache {
    $cachePath = Get-CatalogAuditCachePath
    if (Test-Path -LiteralPath $cachePath) {
        try {
            $data = Get-Content -LiteralPath $cachePath -Raw | ConvertFrom-Json
            $results = @{}
            foreach ($prop in $data.PSObject.Properties) {
                $results[$prop.Name] = $prop.Value
            }
            return $results
        } catch {}
    }
    return @{}
}

function Save-CatalogAuditCache {
    param([hashtable]$Cache)
    $cachePath = Get-CatalogAuditCachePath
    $parent = Split-Path -Parent $cachePath
    if (!(Test-Path $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
    $Cache | ConvertTo-Json -Depth 6 | Set-Content -Path $cachePath -Encoding UTF8
}

function Assert-PackageAvailability {
    param(
        [object[]]$Apps,
        [int]$SampleSize,
        [int]$CacheMaxAgeDays = 7
    )
    $winget = Get-Command winget -ErrorAction SilentlyContinue
    if (!$winget) {
        Add-Failure "winget availability sampling was requested, but winget is not on PATH."
        return
    }

    $cache = Get-CatalogAuditCache
    $cutoff = (Get-Date).AddDays(-$CacheMaxAgeDays).ToUniversalTime().ToString("o")
    $sampled = @($Apps | Where-Object {
        $id = [string]$_.wingetId
        $entry = if ($cache.ContainsKey($id)) { $cache[$id] } else { $null }
        $null -eq $entry -or [string]$entry.CheckedAtUtc -lt $cutoff
    } | Select-Object -First $SampleSize)

    if ($sampled.Count -eq 0) {
        Write-Host "  All sampled packages have fresh cache entries (within $CacheMaxAgeDays days)."
        return
    }

    $missing = 0
    $ok = 0
    foreach ($app in $sampled) {
        $stdoutPath = [System.IO.Path]::GetTempFileName()
        $stderrPath = [System.IO.Path]::GetTempFileName()
        try {
            $process = Start-Process -FilePath $winget.Source -ArgumentList @("show", "--id", $app.wingetId, "--exact", "--source", "winget", "--disable-interactivity") -NoNewWindow -Wait -PassThru -RedirectStandardOutput $stdoutPath -RedirectStandardError $stderrPath
            $stdout = if (Test-Path $stdoutPath) { (Get-Content -Path $stdoutPath -Raw).Trim() } else { "" }
            $stderr = if (Test-Path $stderrPath) { (Get-Content -Path $stderrPath -Raw).Trim() } else { "" }
            $status = "Ok"
            $detail = ""

            if ($process.ExitCode -ne 0) {
                if ($stderr -match '(?i)no package found' -or $stdout -match '(?i)no package found') {
                    $status = "Missing"
                    $detail = "Package not found in winget source."
                    $missing++
                } else {
                    $status = "Error"
                    $detail = if ($stderr.Length -gt 300) { $stderr.Substring(0, 300) } else { $stderr }
                }
                Add-Failure "winget show failed for '$($app.wingetId)': $status. $detail"
            } else {
                $ok++
            }

            $cache[[string]$app.wingetId] = [PSCustomObject]@{
                CheckedAtUtc = (Get-Date).ToUniversalTime().ToString("o")
                ExitCode     = $process.ExitCode
                Status       = $status
                Detail       = $detail
            }
        } finally {
            Remove-Item -Path $stdoutPath,$stderrPath -Force -ErrorAction SilentlyContinue
        }
    }

    Save-CatalogAuditCache -Cache $cache
    Write-Host "  Catalog freshness: $ok/$($sampled.Count) sampled packages resolved, $missing missing."
}

$scriptFiles = New-Object System.Collections.Generic.List[string]
if (Test-Path $ScriptPath) {
    $scriptFiles.Add((Resolve-Path $ScriptPath).Path)
} else {
    Add-Failure "Missing launcher script: $ScriptPath"
}
if (Test-Path $SourceDir) {
    foreach ($module in Get-ChildItem -Path $SourceDir -Filter "*.ps1" | Sort-Object Name) {
        $scriptFiles.Add($module.FullName)
    }
} else {
    Add-Failure "Missing source module directory: $SourceDir"
}

$scriptTextBuilder = New-Object System.Text.StringBuilder
foreach ($file in $scriptFiles) {
    $fileText = [System.IO.File]::ReadAllText($file)
    [void]$scriptTextBuilder.AppendLine($fileText)
    $tokens = $null
    $parseErrors = $null
    [System.Management.Automation.Language.Parser]::ParseInput($fileText, [ref]$tokens, [ref]$parseErrors) | Out-Null
    if ($parseErrors.Count -gt 0) {
        foreach ($parseError in $parseErrors) {
            Add-Failure "PowerShell parser error in '$file' at line $($parseError.Extent.StartLineNumber): $($parseError.Message)"
        }
    }
}
$scriptText = $scriptTextBuilder.ToString()

foreach ($moduleName in @(
    "Wingetter.Common.ps1",
    "Wingetter.Catalog.ps1",
    "Wingetter.WinGet.ps1",
    "Wingetter.Groups.ps1",
    "Wingetter.ProfileGallery.ps1",
    "Wingetter.Sources.ps1",
    "Wingetter.Scoop.ps1",
    "Wingetter.OfflineCache.ps1",
    "Wingetter.Configuration.ps1",
    "Wingetter.UpdateWatcher.ps1",
    "Wingetter.Diagnostics.ps1",
    "Wingetter.Resources.ps1",
    "Wingetter.Ui.ps1",
    "Wingetter.App.ps1"
)) {
    $modulePath = Join-Path $SourceDir $moduleName
    if (!(Test-Path $modulePath)) {
        Add-Failure "Missing source module '$moduleName'."
        continue
    }
    try {
        . (Resolve-Path $modulePath).Path
    } catch {
        Add-Failure "Could not import source module '$moduleName': $($_.Exception.Message)"
    }
}
if (!(Get-Command Start-Wingetter -ErrorAction SilentlyContinue)) {
    Add-Failure "Source module import did not expose Start-Wingetter."
}

$catalog = Read-JsonFile -Path $CatalogPath
$groups = Read-JsonFile -Path $GroupsPath

if ($catalog.schemaVersion -ne 1) { Add-Failure "catalog/winget.json schemaVersion must be 1." }
if ($groups.schemaVersion -ne 1) { Add-Failure "catalog/groups.json schemaVersion must be 1." }

$scriptVersions = @(Get-ScriptVersion -Text $scriptText)
if ($scriptVersions.Count -ne 1) {
    Add-Failure "Expected exactly one script version, found: $($scriptVersions -join ', ')"
} elseif ($catalog.version -ne $scriptVersions[0] -or $groups.version -ne $scriptVersions[0]) {
    Add-Failure "Version mismatch: script=$($scriptVersions[0]), catalog=$($catalog.version), groups=$($groups.version)."
}
$version = if ($scriptVersions.Count -eq 1) { $scriptVersions[0] } else { $catalog.version }

$allApps = New-Object System.Collections.ArrayList
$categoryCounts = @{}
foreach ($category in @($catalog.categories)) {
    if ([string]::IsNullOrWhiteSpace($category.name)) { Add-Failure "Catalog contains a category with an empty name." }
    if ($categoryCounts.ContainsKey($category.name)) { Add-Failure "Duplicate catalog category '$($category.name)'." }
    $categoryCounts[$category.name] = @($category.apps).Count
    if ([int]$category.count -ne @($category.apps).Count) {
        Add-Failure "Category '$($category.name)' count is $($category.count), but contains $(@($category.apps).Count) apps."
    }
    foreach ($app in @($category.apps)) {
        if ([string]::IsNullOrWhiteSpace($app.name)) { Add-Failure "Category '$($category.name)' contains an app with an empty name." }
        if ([string]::IsNullOrWhiteSpace($app.wingetId)) { Add-Failure "Category '$($category.name)' contains '$($app.name)' with an empty wingetId." }
        # The icon URL is always the favicon-service URL for iconDomain. The app
        # only downloads icons from that service, so anything else never loads.
        $expectedIconUrl = "https://www.google.com/s2/favicons?sz=32&domain=$($app.iconDomain)"
        if ([string]::IsNullOrWhiteSpace($app.iconDomain) -or [string]$app.iconDomain -match '[/\\?#&=%;:@\s<>"'']') {
            Add-Failure "App '$($app.name)' has an invalid iconDomain '$($app.iconDomain)'. Use the bare domain, for example 'videolan.org'."
        } elseif ([string]$app.iconUrl -cne $expectedIconUrl) {
            Add-Failure "App '$($app.name)' has iconUrl '$($app.iconUrl)', expected '$expectedIconUrl' (derived from iconDomain)."
        }
        [void]$allApps.Add($app)
    }
}

if ([int]$catalog.categoryCount -ne $categoryCounts.Count) {
    Add-Failure "Catalog categoryCount is $($catalog.categoryCount), but contains $($categoryCounts.Count) categories."
}
if ([int]$catalog.appCount -ne $allApps.Count) {
    Add-Failure "Catalog appCount is $($catalog.appCount), but contains $($allApps.Count) apps."
}

$duplicateIds = @($allApps | Group-Object wingetId | Where-Object { $_.Count -gt 1 })
foreach ($duplicate in $duplicateIds) {
    Add-Failure "Duplicate WingetId '$($duplicate.Name)' appears $($duplicate.Count) times."
}

$allIds = @{}
foreach ($app in $allApps) {
    $allIds[$app.wingetId] = $true
}

$groupNames = New-Object System.Collections.Generic.List[string]
foreach ($group in @($groups.groups)) {
    if ([string]::IsNullOrWhiteSpace($group.name)) { Add-Failure "Built-in group with empty name." }
    $groupNames.Add($group.name)
    $packageIds = @($group.packageIds)
    if ([int]$group.appCount -ne $packageIds.Count) {
        Add-Failure "Group '$($group.name)' appCount is $($group.appCount), but contains $($packageIds.Count) package IDs."
    }
    foreach ($id in $packageIds) {
        if (!$allIds.ContainsKey($id)) {
            Add-Failure "Group '$($group.name)' references missing package ID '$id'."
        }
    }
}

if ([int]$groups.groupCount -ne @($groups.groups).Count) {
    Add-Failure "groups.json groupCount is $($groups.groupCount), but contains $(@($groups.groups).Count) groups."
}

$exportScript = Join-Path $PSScriptRoot "Export-WingetterCatalog.ps1"
$syncScript = Join-Path $PSScriptRoot "Sync-EmbeddedCatalog.ps1"
& $syncScript -CatalogModulePath (Join-Path $SourceDir "Wingetter.Catalog.ps1") -GroupsModulePath (Join-Path $SourceDir "Wingetter.Groups.ps1") -CatalogPath $CatalogPath -GroupsPath $GroupsPath -Check
if ($LASTEXITCODE -ne 0) {
    Add-Failure "Embedded catalog fallback is stale."
}

& $exportScript -LauncherPath $ScriptPath -CatalogModulePath (Join-Path $SourceDir "Wingetter.Catalog.ps1") -GroupsModulePath (Join-Path $SourceDir "Wingetter.Groups.ps1") -CatalogPath $CatalogPath -GroupsPath $GroupsPath -Check
if ($LASTEXITCODE -ne 0) {
    Add-Failure "Generated catalog snapshots are stale."
}

$readme = Get-Content -Path $ReadmePath -Raw
$changelog = Get-Content -Path $ChangelogPath -Raw
$releaseReadme = if (Test-Path $ReleaseReadmePath) { Get-Content -Path $ReleaseReadmePath -Raw } else { "" }

if ($readme -notmatch "version-$([regex]::Escape($version))") {
    Add-Failure "README version badge does not mention $version."
}
if ($readme -notmatch [regex]::Escape("tools\Invoke-Validation.ps1")) {
    Add-Failure "README.md does not document the one-command local validation runner."
}
if ($readme -notmatch "Apps-$($catalog.appCount)") {
    Add-Failure "README apps badge does not mention $($catalog.appCount)."
}
if ($readme -notmatch "Categories-$($catalog.categoryCount)") {
    Add-Failure "README categories badge does not mention $($catalog.categoryCount)."
}
if ($readme -notmatch "\*\*$($catalog.appCount) applications\*\* across \*\*$($catalog.categoryCount) categories\*\*") {
    Add-Failure "README feature summary does not match catalog totals."
}
if ($changelog -notmatch "## \[$([regex]::Escape($version))\]") {
    Add-Failure "CHANGELOG.md does not contain an entry for $version."
}
if ($changelog -match '%Y-|HEAD ->|origin/main|origin/HEAD') {
    Add-Failure "CHANGELOG.md still contains malformed git/date text."
}
foreach ($doc in @(
    @{ Name = "README.md"; Text = $readme },
    @{ Name = "CHANGELOG.md"; Text = $changelog },
    @{ Name = "release/README.md"; Text = $releaseReadme }
)) {
    # The hand-started signing workflow is real, so only a workflow file that
    # no longer exists counts as a stale reference.
    $workflowDir = Join-Path (Split-Path -Parent $ReadmePath) ".github\workflows"
    foreach ($workflowMatch in [regex]::Matches([string]$doc.Text, '\.github[\\/]workflows[\\/](?<file>[A-Za-z0-9._-]+\.ya?ml)')) {
        $workflowFile = $workflowMatch.Groups['file'].Value
        if (!(Test-Path -LiteralPath (Join-Path $workflowDir $workflowFile))) {
            Add-Failure "$($doc.Name) references the GitHub workflow $workflowFile, which doesn't exist."
        }
    }
}

if (!(Test-Path $ValidationScriptPath)) {
    Add-Failure "Missing one-command validation runner at tools\Invoke-Validation.ps1."
} else {
    $validationRunner = Get-Content -Path $ValidationScriptPath -Raw
    foreach ($requiredScript in @(
        "Test-Catalog.ps1",
        "Test-ProfileJson.ps1",
        "Test-ProfileGallery.ps1",
        "Test-WinGetRunner.ps1",
        "Test-SearchMetadata.ps1",
        "Test-PackageSources.ps1",
        "Test-SourcePolicy.ps1",
        "Test-UpdateWatcher.ps1",
        "Test-OfflineCache.ps1",
        "Test-ConfigurationExport.ps1",
        "Test-VisualAccessibility.ps1",
        "Test-UiSmoke.ps1",
        "Test-ReleaseArtifact.ps1",
        "Test-LauncherManifest.ps1",
        "Test-Bundle.ps1",
        "Test-Xaml.ps1",
        "Test-Analyzer.ps1"
    )) {
        if ($validationRunner -notmatch [regex]::Escape($requiredScript)) {
            Add-Failure "Invoke-Validation.ps1 does not run $requiredScript."
        }
    }
}

$readmeCounts = Get-ReadmeCategoryCounts -Readme $readme
foreach ($categoryName in $categoryCounts.Keys) {
    if (!$readmeCounts.ContainsKey($categoryName)) {
        Add-Failure "README category table is missing '$categoryName'."
    } elseif ($readmeCounts[$categoryName] -ne $categoryCounts[$categoryName]) {
        Add-Failure "README category '$categoryName' count is $($readmeCounts[$categoryName]), expected $($categoryCounts[$categoryName])."
    }
}
foreach ($readmeCategory in $readmeCounts.Keys) {
    if (!$categoryCounts.ContainsKey($readmeCategory)) {
        Add-Failure "README category table includes unknown category '$readmeCategory'."
    }
}

$readmeGroups = Get-ReadmeGroupNames -Readme $readme
$missingReadmeGroups = @($groupNames | Where-Object { $readmeGroups -notcontains $_ })
foreach ($groupName in $missingReadmeGroups) {
    Add-Failure "README built-in group table is missing '$groupName'."
}
$unknownReadmeGroups = @($readmeGroups | Where-Object { $groupNames -notcontains $_ })
foreach ($groupName in $unknownReadmeGroups) {
    Add-Failure "README built-in group table includes unknown group '$groupName'."
}

# The WinGet library: every row has an ID and a known category, IDs are unique,
# every catalog app is in it and flagged, and the loader and search the
# Library page uses read it back.
$libraryFilePath = Join-Path (Split-Path -Parent $CatalogPath) "winget-library.tsv"
$libraryRowCount = 0
if (!(Test-Path -LiteralPath $libraryFilePath)) {
    Add-Failure "Missing catalog\winget-library.tsv. Build it with tools\build_winget_library.py."
} else {
    $libraryFileText = [System.IO.File]::ReadAllText((Resolve-Path -LiteralPath $libraryFilePath).Path, [System.Text.Encoding]::UTF8)
    $libraryLines = @($libraryFileText.Split("`n") | Where-Object { $_.Length -gt 0 -and $_[0] -ne '#' })
    $libraryHeader = if ($libraryLines.Count -gt 0) { $libraryLines[0].Split("`t") } else { @() }
    if (($libraryHeader -join ",") -ne "id,name,publisher,category,domain,curated,tags,description") {
        Add-Failure "winget-library.tsv header is '$($libraryHeader -join ",")'."
    } else {
        $libraryIds = New-Object 'System.Collections.Generic.Dictionary[string,bool]' ([System.StringComparer]::OrdinalIgnoreCase)
        for ($lineIndex = 1; $lineIndex -lt $libraryLines.Count; $lineIndex++) {
            $libraryCells = $libraryLines[$lineIndex].Split("`t")
            if ($libraryCells.Count -ne 8 -or [string]::IsNullOrWhiteSpace($libraryCells[0])) {
                Add-Failure "winget-library.tsv line $($lineIndex + 1) doesn't have an ID and 8 columns."
                continue
            }
            if ($libraryIds.ContainsKey($libraryCells[0])) { Add-Failure "winget-library.tsv lists '$($libraryCells[0])' twice." }
            $libraryIds[$libraryCells[0]] = ($libraryCells[5] -eq "1")
            if (-not $categoryCounts.ContainsKey($libraryCells[3])) { Add-Failure "winget-library.tsv puts '$($libraryCells[0])' in unknown category '$($libraryCells[3])'." }
        }
        $libraryRowCount = $libraryIds.Count
        if ($libraryRowCount -lt 15000) { Add-Failure "winget-library.tsv has $libraryRowCount packages; expected 15,000 or more." }
        foreach ($app in @($allApps)) {
            $libraryCurated = $false
            if (-not $libraryIds.TryGetValue([string]$app.wingetId, [ref]$libraryCurated)) {
                Add-Failure "Catalog app '$($app.wingetId)' is missing from winget-library.tsv. Rebuild it with tools\build_winget_library.py."
            } elseif (-not $libraryCurated) {
                Add-Failure "winget-library.tsv doesn't flag catalog app '$($app.wingetId)' as curated."
            }
        }
        $libraryLoaded = ConvertFrom-WingetterLibraryText -Text $libraryFileText
        if ($null -eq $libraryLoaded -or $libraryLoaded.Table.Rows.Count -ne $libraryRowCount) {
            Add-Failure "ConvertFrom-WingetterLibraryText didn't read back all $libraryRowCount library packages."
        } else {
            $vlcView = Get-WingetterLibraryView -Query "vlc media"
            $libraryLoaded.Table.Columns["Rank"].Expression = $vlcView.Rank
            $vlcRows = [System.Data.DataView]::new($libraryLoaded.Table, $vlcView.Filter, "Rank ASC, NameKey ASC", [System.Data.DataViewRowState]::CurrentRows)
            if ($vlcRows.Count -eq 0 -or [string]$vlcRows[0]["Id"] -ne "VideoLAN.VLC") {
                Add-Failure "A library search for 'vlc media' didn't put VideoLAN.VLC first."
            }
            $quoteView = Get-WingetterLibraryView -Query "[it's 100%*"
            try {
                [void][System.Data.DataView]::new($libraryLoaded.Table, $quoteView.Filter, "", [System.Data.DataViewRowState]::CurrentRows)
            } catch {
                Add-Failure "A library search with quotes, brackets and wildcards made an invalid filter: $($_.Exception.Message)"
            }
        }
    }
}

if ($CheckWingetAvailability) {
    Assert-PackageAvailability -Apps @($allApps) -SampleSize $AvailabilitySampleSize
}

if ($failures.Count -gt 0) {
    Write-Host "Catalog validation failed:" -ForegroundColor Red
    foreach ($failure in $failures) {
        Write-Host " - $failure" -ForegroundColor Red
    }
    exit 1
}

Write-Host "Catalog validation passed for ${version}: $($catalog.appCount) apps, $($catalog.categoryCount) categories, $($groups.groupCount) built-in groups, $libraryRowCount library packages."
