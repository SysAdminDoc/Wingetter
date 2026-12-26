# ============================================================================
# SOFTWARE CATALOG - catalog/winget.json is the canonical source of truth.
# ============================================================================

$f = "https://www.google.com/s2/favicons?sz=32&domain="

function ConvertFrom-WingetterCatalogJsonText {
    param(
        [string]$Json,
        [string]$SourceLabel = "catalog/winget.json"
    )

    if ([string]::IsNullOrWhiteSpace($Json)) { return $null }

    try {
        $catalog = $Json | ConvertFrom-Json
        if ($catalog.schemaVersion -ne 1 -or !$catalog.categories) { return $null }

        $database = [ordered]@{}
        foreach ($category in @($catalog.categories)) {
            $apps = @()
            foreach ($app in @($category.apps)) {
                $domain = [string]$app.iconDomain
                if (![string]::IsNullOrWhiteSpace($domain) -and $domain -match '[/\\?#&=%;:@\s<>"'']') { $domain = "" }
                $icon = if ($app.iconUrl) { [string]$app.iconUrl } elseif ($domain) { "${f}$domain" } else { "" }
                $entry = @{
                    Name       = [string]$app.name
                    WingetId   = [string]$app.wingetId
                    Icon       = $icon
                    IconDomain = $domain.ToLowerInvariant()
                }
                foreach ($sourceProperty in @("source", "sourceName", "sourceType", "sourceTrustLevel")) {
                    $prop = $app.PSObject.Properties[$sourceProperty]
                    if ($prop -and ![string]::IsNullOrWhiteSpace([string]$prop.Value)) {
                        switch ($sourceProperty) {
                            "source" { $entry["Source"] = [string]$prop.Value }
                            "sourceName" { $entry["Source"] = [string]$prop.Value }
                            "sourceType" { $entry["SourceType"] = [string]$prop.Value }
                            "sourceTrustLevel" { $entry["SourceTrustLevel"] = [string]$prop.Value }
                        }
                    }
                }
                $apps += $entry
            }
            if ($apps.Count -gt 0) {
                $database[[string]$category.name] = $apps
            }
        }

        if ($database.Keys.Count -gt 0) {
            $checkedProperty = $catalog.PSObject.Properties["idsCheckedUtc"]
            $versionProperty = $catalog.PSObject.Properties["version"]
            $Script:WingetterCatalogInfo = [PSCustomObject]@{
                Version       = if ($versionProperty) { [string]$versionProperty.Value } else { "" }
                IdsCheckedUtc = if ($checkedProperty) { [string]$checkedProperty.Value } else { "" }
            }
            return $database
        }
    } catch {
        Write-Warning "Could not load catalog from '$SourceLabel': $($_.Exception.Message)."
    }

    return $null
}

function ConvertFrom-WingetterCatalogJson {
    param([string]$Path)

    if ([string]::IsNullOrWhiteSpace($Path) -or !(Test-Path -LiteralPath $Path)) { return $null }
    try {
        $json = [System.IO.File]::ReadAllText((Resolve-Path -LiteralPath $Path).Path)
        return ConvertFrom-WingetterCatalogJsonText -Json $json -SourceLabel $Path
    } catch {
        Write-Warning "Could not read catalog from '$Path': $($_.Exception.Message)."
        return $null
    }
}

function Get-WingetterCatalogInfo {
    $info = Get-Variable -Name WingetterCatalogInfo -Scope Script -ValueOnly -ErrorAction SilentlyContinue
    if ($null -eq $info) { return [PSCustomObject]@{ Version = ""; IdsCheckedUtc = "" } }
    return $info
}

# tools\Test-CatalogIds.ps1 -RecordCheckDate writes idsCheckedUtc into the
# catalog after a passing run against the winget source index.
function Get-WingetterCatalogCheckedText {
    param([object]$CatalogInfo = (Get-WingetterCatalogInfo))

    $checked = [string](Get-WingetterObjectPropertyValue -InputObject $CatalogInfo -PropertyName "IdsCheckedUtc")
    if ([string]::IsNullOrWhiteSpace($checked)) { return "The catalog hasn't been checked against winget yet." }
    return "Catalog checked against winget on $checked."
}

# A catalog app that winget says doesn't exist gets a "Report this entry" link.
# It opens a new GitHub issue with the details filled in, and nothing is sent
# until the person submits the form.
function New-WingetterCatalogReportUrl {
    param(
        [string]$PackageId,
        [string]$PackageName = "",
        [string]$CatalogVersion = "",
        [string]$WinGetVersion = ""
    )

    $title = "Catalog entry not found: $PackageId"
    $body = @(
        "Wingetter's catalog lists this app, but WinGet says it has no package with this ID.",
        "",
        "- App: $PackageName",
        "- Package ID: $PackageId",
        "- Catalog version: $CatalogVersion",
        "- WinGet version: $WinGetVersion",
        "",
        "If you know the app's new ID, or that it left winget, add it here."
    ) -join "`n"
    return "https://github.com/SysAdminDoc/Wingetter/issues/new?title=$([uri]::EscapeDataString($title))&body=$([uri]::EscapeDataString($body))"
}

function Get-WingetterEmbeddedCatalogJson {
    $variable = Get-Variable -Name WingetterEmbeddedCatalogJsonBase64 -ErrorAction SilentlyContinue
    if ($null -eq $variable -or [string]::IsNullOrWhiteSpace([string]$variable.Value)) { return "" }

    try {
        $bytes = [Convert]::FromBase64String([string]$variable.Value)
        return [System.Text.Encoding]::UTF8.GetString($bytes)
    } catch {
        Write-Warning "Could not decode the packaged Wingetter catalog snapshot: $($_.Exception.Message)."
        return ""
    }
}

function ConvertFrom-WingetterGroupsJson {
    param([string]$Path)

    if ([string]::IsNullOrWhiteSpace($Path) -or !(Test-Path -LiteralPath $Path)) { return $null }

    try {
        $groupsJson = Get-Content -Path $Path -Raw | ConvertFrom-Json
        if ($groupsJson.schemaVersion -ne 1 -or !$groupsJson.groups) { return $null }

        $groups = [ordered]@{}
        foreach ($group in @($groupsJson.groups)) {
            $packageIds = @()
            foreach ($packageId in @($group.packageIds)) {
                $packageIds += [string]$packageId
            }
            if ($packageIds.Count -gt 0) {
                $groups[[string]$group.name] = $packageIds
            }
        }

        if ($groups.Keys.Count -gt 0) { return $groups }
    } catch {
        Write-Warning "Could not load built-in groups from '$Path': $($_.Exception.Message). Using embedded groups."
    }

    return $null
}

function ConvertTo-WingetterSearchText {
    param([string[]]$Values)

    $parts = New-Object System.Collections.Generic.List[string]
    foreach ($value in @($Values)) {
        if (![string]::IsNullOrWhiteSpace([string]$value)) { $parts.Add([string]$value) }
    }
    $joined = $parts -join " "
    return (($joined.ToLowerInvariant() -replace '[^a-z0-9]+', ' ') -replace '\s+', ' ').Trim()
}

# Search runs on every keystroke over the whole catalog, so the normalized text
# for each app is built once here and scoring never calls back into a function
# per app. Every text field is lowercase a-z0-9 words joined by single spaces.
function New-WingetterSearchIndex {
    param(
        [string]$Name,
        [string]$WingetId,
        [string]$Category = "",
        [string[]]$Groups = @()
    )

    $publisher = ""
    if ($WingetId -match '^(?<publisher>[^.]+)\.') { $publisher = $Matches.publisher }

    $index = @{
        NameText      = $Name
        IdText        = "$WingetId " + ($WingetId -replace '[.\-_]', ' ')
        CategoryText  = $Category
        GroupText     = ($Groups -join " ")
        PublisherText = $publisher
    }
    # This runs once per catalog app while the window is built, so the fields are
    # normalized inline (same rule as ConvertTo-WingetterSearchText) instead of
    # through five more function calls per app.
    $fields = New-Object System.Collections.Generic.List[string]
    foreach ($fieldName in @("NameText", "IdText", "CategoryText", "GroupText", "PublisherText")) {
        $text = (([string]$index[$fieldName]).ToLowerInvariant() -replace '[^a-z0-9]+', ' ').Trim()
        $index[$fieldName] = $text
        if ($text.Length -gt 0) { $fields.Add($text) }
    }
    $index["StaticText"] = $fields -join " "
    return $index
}

function Get-WingetterSearchStateText {
    param(
        [string]$Source = "",
        [string]$Scope = "",
        [bool]$IsInstalled = $false,
        [bool]$IsPinned = $false,
        [bool]$IsUpdateAvailable = $false
    )

    $terms = @($Source, $Scope)
    if ($IsInstalled) { $terms += "installed" }
    if ($IsPinned) { $terms += "pinned pin" }
    if ($IsUpdateAvailable) { $terms += "update available upgrade" }
    return ConvertTo-WingetterSearchText -Values $terms
}

function ConvertTo-WingetterSearchTokens {
    param([string]$Query)

    $normalized = ConvertTo-WingetterSearchText -Values @($Query)
    if ($normalized.Length -eq 0) { return , ([string[]]@()) }
    return , ([string[]]$normalized.Split([char]' '))
}

# Scores every entry in one call and returns how many matched. Each entry is a
# hashtable carrying SearchIndex (New-WingetterSearchIndex) and SearchStateText
# (Get-WingetterSearchStateText); SearchScore is written back, 0 for no match.
# Tokens never contain spaces, so a token is in the joined text exactly when it
# is in one of the fields.
function Invoke-WingetterSearchScoring {
    param(
        [string[]]$Tokens = @(),
        [object]$Entries
    )

    $matchCount = 0
    if ($null -eq $Tokens -or $Tokens.Count -eq 0) {
        foreach ($entry in $Entries) {
            $entry["SearchScore"] = 1
            $matchCount++
        }
        return $matchCount
    }

    foreach ($entry in $Entries) {
        $index = $entry["SearchIndex"]
        $stateText = [string]$entry["SearchStateText"]
        $staticText = [string]$index["StaticText"]
        $nameText = [string]$index["NameText"]
        $score = 0
        foreach ($token in $Tokens) {
            if (!$staticText.Contains($token) -and !$stateText.Contains($token)) { $score = 0; break }
            if ($nameText -eq $token) { $score += 90 }
            elseif ($nameText.StartsWith($token)) { $score += 70 }
            elseif ($nameText.Contains($token)) { $score += 50 }
            elseif (([string]$index["IdText"]).Contains($token)) { $score += 42 }
            elseif (([string]$index["PublisherText"]).Contains($token)) { $score += 34 }
            elseif (([string]$index["CategoryText"]).Contains($token)) { $score += 28 }
            elseif (([string]$index["GroupText"]).Contains($token)) { $score += 24 }
            elseif ($stateText.Contains($token)) { $score += 16 }
            else { $score += 5 }
        }
        $entry["SearchScore"] = $score
        if ($score -gt 0) { $matchCount++ }
    }
    return $matchCount
}

function Get-WingetterSearchScore {
    param(
        [string]$Query,
        [string]$Name,
        [string]$WingetId,
        [string]$Category = "",
        [string[]]$Groups = @(),
        [string]$Source = "",
        [string]$Scope = "",
        [bool]$IsInstalled = $false,
        [bool]$IsPinned = $false,
        [bool]$IsUpdateAvailable = $false
    )

    [string[]]$tokens = ConvertTo-WingetterSearchTokens -Query $Query
    $entry = @{
        SearchIndex     = New-WingetterSearchIndex -Name $Name -WingetId $WingetId -Category $Category -Groups $Groups
        SearchStateText = Get-WingetterSearchStateText -Source $Source -Scope $Scope -IsInstalled $IsInstalled -IsPinned $IsPinned -IsUpdateAvailable $IsUpdateAvailable
        SearchScore     = 0
    }
    [void](Invoke-WingetterSearchScoring -Tokens $tokens -Entries @($entry))
    return [int]$entry["SearchScore"]
}

# The WinGet library is every package in the WinGet community source, built by
# tools\build_winget_library.py into catalog\winget-library.tsv. The curated
# catalog above stays the default list; the Library page shows the rest.
# Wingetter.exe carries the file gzip-compressed.
function Get-WingetterLibraryText {
    param([string]$RootPath = (Get-WingetterRootPath))

    $embedded = Get-Variable -Name WingetterEmbeddedLibraryGzipBase64 -ErrorAction SilentlyContinue
    if ($embedded -and -not [string]::IsNullOrWhiteSpace([string]$embedded.Value)) {
        try {
            $compressed = New-Object System.IO.MemoryStream (, [Convert]::FromBase64String([string]$embedded.Value))
            $gzip = New-Object System.IO.Compression.GZipStream($compressed, [System.IO.Compression.CompressionMode]::Decompress)
            $reader = New-Object System.IO.StreamReader($gzip, [System.Text.Encoding]::UTF8)
            try { return $reader.ReadToEnd() } finally { $reader.Dispose() }
        } catch {
            Write-Warning "Could not decode the packaged WinGet library: $($_.Exception.Message)."
        }
    }
    if ([string]::IsNullOrWhiteSpace($RootPath)) { return "" }
    $libraryPath = Join-Path $RootPath "catalog\winget-library.tsv"
    if (!(Test-Path -LiteralPath $libraryPath)) { return "" }
    return [System.IO.File]::ReadAllText($libraryPath, [System.Text.Encoding]::UTF8)
}

function ConvertFrom-WingetterLibraryText {
    # Reads the library file into a DataTable for the Library page. The page
    # filters it with a DataView RowFilter, which runs no PowerShell per row,
    # so 17,000 packages search about as fast as the curated 700. Search and
    # NameKey hold lower-case text, so filters can use a case-sensitive LIKE.
    # Icons maps a lower-case domain to a frozen bitmap; rows with that domain
    # get the icon, every other row a letter tile. CuratedIds, when given, says
    # which packages are in the catalog, so an app added to the catalog after
    # the file was built is marked too; without it the file's own column is
    # used. Returns $null when the text has no header with the expected columns.
    param([string]$Text, [hashtable]$Icons = @{}, [hashtable]$CuratedIds = $null)

    if ([string]::IsNullOrWhiteSpace($Text)) { return $null }
    $table = New-Object System.Data.DataTable "WingetLibrary"
    $table.CaseSensitive = $true
    $table.Locale = [System.Globalization.CultureInfo]::InvariantCulture
    foreach ($columnName in @("Id", "Name", "Publisher", "Category", "Domain", "Description", "Search", "NameKey", "IdKey", "Initial")) {
        [void]$table.Columns.Add($columnName, [string])
    }
    foreach ($columnName in @("Curated", "Selected", "HasIcon")) {
        [void]$table.Columns.Add($columnName, [bool])
    }
    [void]$table.Columns.Add("Tint", [int])
    [void]$table.Columns.Add("Icon", [object])
    $table.PrimaryKey = @($table.Columns["IdKey"])

    $columnIndex = $null
    $indexDate = ""
    $categoryCounts = @{}
    $table.BeginLoadData()
    try {
        foreach ($line in $Text.Split("`n")) {
            if ($line.Length -eq 0) { continue }
            if ($line[0] -eq '#') {
                $stamp = [regex]::Match($line, 'lastwritetime=(\d+)')
                if ($stamp.Success) {
                    $indexDate = [DateTimeOffset]::FromUnixTimeSeconds([long]$stamp.Groups[1].Value).LocalDateTime.ToString("MMM d, yyyy", [System.Globalization.CultureInfo]::InvariantCulture)
                }
                continue
            }
            $cells = $line.TrimEnd("`r").Split("`t")
            if ($null -eq $columnIndex) {
                $columnIndex = @{}
                for ($i = 0; $i -lt $cells.Count; $i++) { $columnIndex[$cells[$i]] = $i }
                foreach ($required in @("id", "name", "publisher", "category", "domain", "curated", "tags", "description")) {
                    if (-not $columnIndex.ContainsKey($required)) {
                        Write-Warning "The WinGet library has no '$required' column."
                        return $null
                    }
                }
                $width = $cells.Count
                $idAt = $columnIndex["id"]; $nameAt = $columnIndex["name"]; $publisherAt = $columnIndex["publisher"]
                $categoryAt = $columnIndex["category"]; $domainAt = $columnIndex["domain"]; $curatedAt = $columnIndex["curated"]
                $tagsAt = $columnIndex["tags"]; $descriptionAt = $columnIndex["description"]
                continue
            }
            if ($cells.Count -lt $width) { continue }
            $id = $cells[$idAt].Trim()
            if ($id.Length -eq 0) { continue }
            $name = $cells[$nameAt].Trim()
            if ($name.Length -eq 0) { $name = $id }
            $publisher = $cells[$publisherAt]
            $category = $cells[$categoryAt]
            if ([string]::IsNullOrWhiteSpace($category)) { $category = "Other" }
            $domain = $cells[$domainAt].ToLowerInvariant()
            $description = $cells[$descriptionAt]
            # A bitmap that came out of a function is wrapped in a PSObject. A
            # WPF property setter unwraps it, but LoadDataRow would store the
            # wrapper and the row's Image would stay blank.
            $icon = $null
            if ($domain.Length -gt 0 -and $Icons.ContainsKey($domain)) { $icon = $Icons[$domain].psobject.BaseObject }
            $search = "$id $name $publisher $($cells[$tagsAt]) $description".ToLowerInvariant()
            $isCurated = if ($null -ne $CuratedIds) { $CuratedIds.ContainsKey($id) } else { $cells[$curatedAt] -eq "1" }
            [void]$table.LoadDataRow(@(
                $id, $name, $publisher, $category, $domain, $description, $search, $name.ToLowerInvariant(), $id.ToLowerInvariant(),
                $name.Substring(0, 1).ToUpperInvariant(), $isCurated, $false, ($null -ne $icon),
                (([int][char]$name[0] + $name.Length) % 8), $icon
            ), $true)
            $categoryCounts[$category] = 1 + [int]$categoryCounts[$category]
        }
    } finally {
        $table.EndLoadData()
    }
    if ($null -eq $columnIndex -or $table.Rows.Count -eq 0) { return $null }
    [void]$table.Columns.Add("Rank", [int], "IIF(Curated = true, 0, 1)")
    return [PSCustomObject]@{ Table = $table; CategoryCounts = $categoryCounts; IndexDate = $indexDate }
}

function ConvertTo-WingetterLikeText {
    # Escapes text for a DataView LIKE pattern: brackets and wildcards go in
    # brackets, quotes are doubled.
    param([string]$Text)
    return ([regex]::Replace($Text, '[\[\]*%]', '[$0]')).Replace("'", "''")
}

function Get-WingetterLibraryView {
    # The RowFilter and Rank expression for a Library search. Every word has to
    # appear in the package's ID, name, publisher, tags or description. Rank
    # puts an exact name first, then IDs that end with the search (".vlc" for
    # "vlc", ".visualstudiocode" for "visual studio code"), then names that
    # start with it, then names that hold it, then the rest, with curated apps
    # first at each level.
    param([string]$Query = "", [string]$Category = "", [switch]$SelectedOnly)

    $conditions = New-Object System.Collections.Generic.List[string]
    $words = @(([string]$Query).ToLowerInvariant().Split([char[]]@(' ', "`t"), [System.StringSplitOptions]::RemoveEmptyEntries))
    foreach ($word in $words) { $conditions.Add("Search LIKE '%$(ConvertTo-WingetterLikeText -Text $word)%'") }
    if (-not [string]::IsNullOrWhiteSpace($Category)) { $conditions.Add("Category = '$($Category.Replace("'", "''"))'") }
    if ($SelectedOnly) { $conditions.Add("Selected = true") }

    $rank = "IIF(Curated = true, 0, 1)"
    if ($words.Count -gt 0) {
        $phrase = $words -join " "
        $pattern = ConvertTo-WingetterLikeText -Text $phrase
        $idTail = ConvertTo-WingetterLikeText -Text ($words -join "")
        $rank = "IIF(NameKey = '$($phrase.Replace("'", "''"))', 0, IIF(IdKey LIKE '%.$idTail', 2, IIF(NameKey LIKE '$pattern%', 4, IIF(NameKey LIKE '%$pattern%', 6, 8)))) + IIF(Curated = true, 0, 1)"
    }
    return [PSCustomObject]@{ Filter = ($conditions -join " AND "); Rank = $rank }
}

$catalog = $null
$wingetterRoot = Get-WingetterRootPath
if (![string]::IsNullOrWhiteSpace($wingetterRoot)) {
    $catalogPath = Join-Path $wingetterRoot "catalog\winget.json"
    $catalog = ConvertFrom-WingetterCatalogJson -Path $catalogPath
}
if ($null -eq $catalog) {
    $catalog = ConvertFrom-WingetterCatalogJsonText -Json (Get-WingetterEmbeddedCatalogJson) -SourceLabel "packaged catalog snapshot"
}
if ($null -eq $catalog) {
    throw "Could not load the canonical Wingetter catalog from catalog/winget.json or the packaged snapshot."
}
$Script:SoftwareDatabase = $catalog
