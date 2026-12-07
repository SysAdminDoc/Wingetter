param(
    [string]$SourceDir = (Join-Path $PSScriptRoot "..\src")
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$failures = New-Object System.Collections.Generic.List[string]

function Add-Failure {
    param([string]$Message)
    $script:failures.Add($Message)
}

foreach ($moduleName in @("Wingetter.Common.ps1", "Wingetter.Catalog.ps1")) {
    $modulePath = Join-Path $SourceDir $moduleName
    if (!(Test-Path $modulePath)) {
        Add-Failure "Missing source module '$moduleName'."
        continue
    }
    try {
        . (Resolve-Path $modulePath).Path
    } catch {
        Add-Failure "Could not import '$moduleName': $($_.Exception.Message)"
    }
}

if ($failures.Count -eq 0) {
    $cases = @(
        @{
            Name = "category plus group tokens"
            Query = "vpn privacy"
            Args = @{
                Name = "Mullvad VPN"; WingetId = "MullvadVPN.MullvadVPN"; Category = "VPN & Privacy"; Groups = @("Privacy & Security")
            }
        },
        @{
            Name = "developer language intent"
            Query = "developer python"
            Args = @{
                Name = "Python"; WingetId = "Python.Python.3.12"; Category = "Developer Tools"; Groups = @("Python Developer")
            }
        },
        @{
            Name = "publisher-like id token"
            Query = "google"
            Args = @{
                Name = "Chrome"; WingetId = "Google.Chrome"; Category = "Web Browsers"; Groups = @()
            }
        },
        @{
            Name = "source scope and state"
            Query = "winget machine update"
            Args = @{
                Name = "PowerShell"; WingetId = "Microsoft.PowerShell"; Category = "Developer Tools"; Groups = @(); Source = "winget"; Scope = "machine"; IsInstalled = $true; IsUpdateAvailable = $true
            }
        }
    )

    foreach ($case in $cases) {
        $parameters = $case.Args
        $score = Get-WingetterSearchScore -Query $case.Query @parameters
        if ($score -le 0) {
            Add-Failure "Search case '$($case.Name)' did not match query '$($case.Query)'."
        }
    }

    $miss = Get-WingetterSearchScore -Query "definitely absent" -Name "Chrome" -WingetId "Google.Chrome" -Category "Web Browsers" -Groups @()
    if ($miss -ne 0) {
        Add-Failure "Unrelated search query unexpectedly matched."
    }

    $direct = Get-WingetterSearchScore -Query "chrome" -Name "Google Chrome" -WingetId "Google.Chrome" -Category "Web Browsers" -Groups @()
    $categoryOnly = Get-WingetterSearchScore -Query "browser" -Name "Google Chrome" -WingetId "Google.Chrome" -Category "Web Browsers" -Groups @()
    if ($direct -le $categoryOnly) {
        Add-Failure "Direct name matches should rank above category-only matches."
    }
}

# Frozen copy of the per-app ranking that shipped through v6.2.2. The indexed
# batch scorer must rank every catalog app exactly the same way.
function ConvertTo-ReferenceSearchText {
    param([string[]]$Values)

    $joined = (@($Values) | Where-Object { ![string]::IsNullOrWhiteSpace([string]$_) }) -join " "
    return (($joined.ToLowerInvariant() -replace '[^a-z0-9]+', ' ') -replace '\s+', ' ').Trim()
}

function Get-ReferenceSearchScore {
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

    if ([string]::IsNullOrWhiteSpace($Query)) { return 1 }
    $tokens = @((ConvertTo-ReferenceSearchText -Values @($Query)) -split '\s+' | Where-Object { $_ })
    if ($tokens.Count -eq 0) { return 1 }

    $publisher = ""
    if ($WingetId -match '^(?<publisher>[^.]+)\.') { $publisher = $Matches.publisher }
    $stateTerms = @()
    if ($IsInstalled) { $stateTerms += "installed" }
    if ($IsPinned) { $stateTerms += "pinned pin" }
    if ($IsUpdateAvailable) { $stateTerms += "update available upgrade" }

    $nameText = ConvertTo-ReferenceSearchText -Values @($Name)
    $idText = ConvertTo-ReferenceSearchText -Values @($WingetId, ($WingetId -replace '[.\-_]', ' '))
    $categoryText = ConvertTo-ReferenceSearchText -Values @($Category)
    $groupText = ConvertTo-ReferenceSearchText -Values $Groups
    $publisherText = ConvertTo-ReferenceSearchText -Values @($publisher)
    $stateText = ConvertTo-ReferenceSearchText -Values @($Source, $Scope, $stateTerms)
    $allText = ConvertTo-ReferenceSearchText -Values @($nameText, $idText, $categoryText, $groupText, $publisherText, $stateText)

    $score = 0
    foreach ($token in $tokens) {
        if (!$allText.Contains($token)) { return 0 }
        if ($nameText -eq $token) { $score += 90; continue }
        if ($nameText.StartsWith($token)) { $score += 70; continue }
        if ($nameText.Contains($token)) { $score += 50; continue }
        if ($idText.Contains($token)) { $score += 42; continue }
        if ($publisherText.Contains($token)) { $score += 34; continue }
        if ($categoryText.Contains($token)) { $score += 28; continue }
        if ($groupText.Contains($token)) { $score += 24; continue }
        if ($stateText.Contains($token)) { $score += 16; continue }
        $score += 5
    }
    return $score
}

if ($failures.Count -eq 0) {
    try {
        $groupsPath = Join-Path $SourceDir "..\catalog\groups.json"
        $groupsByPackage = @{}
        $builtInGroups = ConvertFrom-WingetterGroupsJson -Path $groupsPath
        if ($builtInGroups) {
            foreach ($groupName in $builtInGroups.Keys) {
                foreach ($packageId in @($builtInGroups[$groupName])) {
                    if (!$groupsByPackage.ContainsKey($packageId)) { $groupsByPackage[$packageId] = New-Object System.Collections.Generic.List[string] }
                    $groupsByPackage[$packageId].Add([string]$groupName)
                }
            }
        }

        $catalogEntries = New-Object System.Collections.Generic.List[hashtable]
        $indexClock = [System.Diagnostics.Stopwatch]::StartNew()
        foreach ($categoryName in $Script:SoftwareDatabase.Keys) {
            foreach ($app in $Script:SoftwareDatabase[$categoryName]) {
                $packageId = [string]$app.WingetId
                [string[]]$appGroups = if ($groupsByPackage.ContainsKey($packageId)) { $groupsByPackage[$packageId].ToArray() } else { @() }
                $catalogEntries.Add(@{
                    Name = [string]$app.Name; WingetId = $packageId; Category = [string]$categoryName; Groups = $appGroups
                    SearchIndex = New-WingetterSearchIndex -Name ([string]$app.Name) -WingetId $packageId -Category ([string]$categoryName) -Groups $appGroups
                    SearchStateText = Get-WingetterSearchStateText -Source "winget"
                    SearchScore = -1
                })
            }
        }
        $indexClock.Stop()
        if ($catalogEntries.Count -lt 100) {
            Add-Failure "Catalog only produced $($catalogEntries.Count) search entries; expected the full catalog."
        }
        Write-Host ("Indexed {0} catalog apps in {1} ms." -f $catalogEntries.Count, $indexClock.ElapsedMilliseconds)

        # Whole-catalog parity with the shipped ranking, default (not installed) state.
        $parityMismatches = 0
        foreach ($query in @("c", "chr", "chrome", "vpn privacy", "microsoft", "dev tools", "7zip", "zzzz", "!!!", "  ")) {
            [string[]]$queryTokens = ConvertTo-WingetterSearchTokens -Query $query
            $matchCount = Invoke-WingetterSearchScoring -Tokens $queryTokens -Entries $catalogEntries
            $expectedMatches = 0
            foreach ($entry in $catalogEntries) {
                $expected = Get-ReferenceSearchScore -Query $query -Name $entry["Name"] -WingetId $entry["WingetId"] -Category $entry["Category"] -Groups $entry["Groups"] -Source "winget"
                if ($expected -gt 0) { $expectedMatches++ }
                if ([int]$entry["SearchScore"] -ne $expected) {
                    $parityMismatches++
                    if ($parityMismatches -le 5) {
                        Add-Failure "Query '$query' scored '$($entry["WingetId"])' $($entry["SearchScore"]); the shipped ranking gives $expected."
                    }
                }
            }
            if ([int]$matchCount -ne $expectedMatches) {
                Add-Failure "Query '$query' reported $matchCount matches; the shipped ranking matches $expectedMatches apps."
            }
        }
        if ($parityMismatches -gt 5) {
            Add-Failure "$parityMismatches catalog scores differ from the shipped ranking in total."
        }

        # Installed, pinned and update state terms on a slice of the catalog.
        $stateCases = @(
            @{ Source = "winget"; Scope = "machine"; IsInstalled = $true; IsPinned = $false; IsUpdateAvailable = $true },
            @{ Source = "msstore"; Scope = "user"; IsInstalled = $true; IsPinned = $true; IsUpdateAvailable = $false },
            @{ Source = "winget"; Scope = ""; IsInstalled = $false; IsPinned = $true; IsUpdateAvailable = $false }
        )
        $slice = New-Object System.Collections.Generic.List[hashtable]
        for ($i = 0; $i -lt $catalogEntries.Count; $i += 15) { $slice.Add($catalogEntries[$i]) }
        $stateMismatches = 0
        foreach ($stateCase in $stateCases) {
            $stateText = Get-WingetterSearchStateText @stateCase
            foreach ($entry in $slice) { $entry["SearchStateText"] = $stateText }
            foreach ($query in @("installed", "pinned", "upgrade", "machine user", "msstore", "update chrome", "winget")) {
                [string[]]$queryTokens = ConvertTo-WingetterSearchTokens -Query $query
                [void](Invoke-WingetterSearchScoring -Tokens $queryTokens -Entries $slice)
                foreach ($entry in $slice) {
                    $expected = Get-ReferenceSearchScore -Query $query -Name $entry["Name"] -WingetId $entry["WingetId"] -Category $entry["Category"] -Groups $entry["Groups"] @stateCase
                    if ([int]$entry["SearchScore"] -ne $expected) {
                        $stateMismatches++
                        if ($stateMismatches -le 5) {
                            Add-Failure "State query '$query' scored '$($entry["WingetId"])' $($entry["SearchScore"]); the shipped ranking gives $expected."
                        }
                    }
                }
            }
        }

        # Typing budget: scoring the whole catalog for one keystroke has to stay
        # far below what a user notices (the per-app version took over a second).
        $stateText = Get-WingetterSearchStateText -Source "winget"
        foreach ($entry in $catalogEntries) { $entry["SearchStateText"] = $stateText }
        $keystrokeTimes = New-Object System.Collections.Generic.List[long]
        foreach ($query in @("v", "vs", "vsc", "vsco", "vscod", "vscode", "g", "go", "goo", "goog")) {
            [string[]]$queryTokens = ConvertTo-WingetterSearchTokens -Query $query
            $clock = [System.Diagnostics.Stopwatch]::StartNew()
            [void](Invoke-WingetterSearchScoring -Tokens $queryTokens -Entries $catalogEntries)
            $clock.Stop()
            $keystrokeTimes.Add($clock.ElapsedMilliseconds)
        }
        $sortedTimes = $keystrokeTimes.ToArray()
        [Array]::Sort($sortedTimes)
        $medianMs = $sortedTimes[[int][math]::Floor($sortedTimes.Length / 2)]
        Write-Host ("Whole-catalog scoring per keystroke: median {0} ms, slowest {1} ms." -f $medianMs, $sortedTimes[-1])
        if ($medianMs -gt 150) {
            Add-Failure "Scoring the catalog takes $medianMs ms per keystroke (median); the typing budget is 150 ms."
        }
    } catch {
        Add-Failure "Indexed search scoring threw: $($_.Exception.Message)"
    }
}

if ($failures.Count -gt 0) {
    Write-Host "Search metadata validation failed:" -ForegroundColor Red
    foreach ($failure in $failures) {
        Write-Host " - $failure" -ForegroundColor Red
    }
    exit 1
}

Write-Host "Search metadata validation passed."
