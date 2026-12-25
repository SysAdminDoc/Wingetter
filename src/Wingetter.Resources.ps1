# ============================================================================
# UI STRING RESOURCES
# ============================================================================

$Script:WingetterStrings = @{
    WindowTitle          = "Wingetter v$Script:WingetterVersion - Curated Windows App Installs and Updates"
    SplashTitle          = "Wingetter"
    SplashLoading        = "Loading Wingetter..."
    SplashBuilding       = "Building interface..."
    SplashReady          = "Ready!"

    SearchPlaceholder    = "Search apps or Winget IDs"
    SearchA11yName       = "Search apps by name, package ID, category, group, source, or state"
    ClearSearchA11y      = "Clear search filter"

    InstallSelected      = "Install selected"
    UpdateSelected       = "Update selected"
    SelectVisible        = "Select visible"
    ClearVisible         = "Clear visible"
    BackToBrowse         = "Back to browse"

    ProgressDefault      = "Choose apps to install or load a saved group to get started."
    ProgressRepairStart  = "Repairing WinGet/App Installer..."
    ProgressRepairBlock  = "WinGet repair blocked: {0}"
    ProgressRepairDone   = "WinGet is ready.{0}"
    ProgressRepairFail   = "WinGet repair needs manual follow-up: {0}{1}"

    ProgressIconsOn      = "Icons Wingetter doesn't include will be fetched from Google on the next launch."
    ProgressIconsOff     = "Missing icons won't be fetched. Apps without a bundled icon show a letter."
    ProgressCorpOn       = "Corporate source policy enabled: {0}."
    ProgressCorpOff      = "Corporate source policy disabled."

    ProgressNoApps       = "Select at least one app before {0}."
    ProgressApplied      = "Applied '{0}' and selected {1} of {2} apps."
    ProgressSaved        = "Saved '{0}' with {1} selected apps."
    ProgressDeleted      = "Deleted '{0}'."

    EmptySearchTitle     = "No apps match your search"
    EmptySearchText      = "Try a different keyword, category name, package ID, source, or state."
    EmptyUpdateTitle     = "No installed apps with updates"
    EmptyUpdateText      = "All detected apps appear to be current. Re-scan or go back to browse."

    DialogSaveTitle      = "Save package group"
    DialogPlanTitle      = "Review the run plan"
    DialogGalleryTitle   = "Profile gallery"
    DialogPolicyTitle    = "Scheduled update policy"
    DialogSourceTitle    = "Corporate source policy"

    ToastComplete        = "Wingetter Complete"
    ToastUpdateCheck     = "Wingetter Update Check"

    BrowseHint           = "Click an app for its source and installer details. Shift+click ticks a range."
    UpdateReviewHint     = "Review mode shows only apps already detected on this PC."
}

function Get-WingetterString {
    param(
        [Parameter(Mandatory)][string]$Key,
        [string[]]$FormatArgs = @()
    )

    $value = $Script:WingetterStrings[$Key]
    if ($null -eq $value) { return $Key }
    if ($FormatArgs.Count -gt 0) {
        try { return [string]::Format($value, [object[]]$FormatArgs) } catch { return $value }
    }
    return $value
}
