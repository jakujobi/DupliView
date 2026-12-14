$ErrorActionPreference = 'Stop'

# DupliView
# A safe, no-install Windows duplicate-file report tool.
#
# Safety policy:
# This tool is report-only. It reads files to compute hashes and writes CSV
# reports to the selected export folder. It must not modify scanned files.

# ============================================================
# USER CONFIGURATION
# ============================================================

$MinimumSizeMB = 0
$SkipEmptyFiles = $true
$CreateErrorLog = $false
$IncludeHiddenFiles = $false
$IncludeSystemFiles = $false
$IncludeOfficeLockFiles = $false
$DefaultReportFolderName = 'Reports'
$HashAlgorithm = 'SHA256'
$ReportOnlyMode = $true

$CsvColumns = @(
    'DuplicateGroup',
    'GroupFileCount',
    'RootScanned',
    'DriveOrSource',
    'FileName',
    'FileExtension',
    'FolderPath',
    'FullPath',
    'SizeBytes',
    'SizeMiB',
    'Hash',
    'LastModified',
    'ExportedAt'
)

# ============================================================

if (-not $ReportOnlyMode) {
    throw 'DupliView must run in report-only mode.'
}

if ([System.Threading.Thread]::CurrentThread.GetApartmentState() -ne [System.Threading.ApartmentState]::STA) {
    throw 'DupliView must run in a single-threaded apartment. Start it with "Run DupliView.cmd".'
}

# Use the current Windows visual style for native controls. This must run
# before any form or control is created.
Add-Type -AssemblyName System.Windows.Forms
[System.Windows.Forms.Application]::EnableVisualStyles()

$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$CoreScript = Join-Path $ScriptRoot 'src\DupliView.Core.ps1'
if (-not (Test-Path -LiteralPath $CoreScript -PathType Leaf)) {
    throw ('A required DupliView file is missing: {0}' -f $CoreScript)
}

. $CoreScript

foreach ($uiModule in @(
    'src\DupliView.UI.Common.ps1',
    'src\DupliView.UI.State.ps1',
    'src\DupliView.UI.Platform.ps1',
    'src\DupliView.UI.Setup.ps1',
    'src\DupliView.UI.Running.ps1',
    'src\DupliView.UI.Results.ps1',
    'src\DupliView.UI.ps1'
)) {
    $modulePath = Join-Path $ScriptRoot $uiModule
    if (-not (Test-Path -LiteralPath $modulePath -PathType Leaf)) {
        throw ('A required DupliView file is missing: {0}' -f $uiModule)
    }

    . $modulePath
}

$defaultReportFolder = Join-Path $ScriptRoot $DefaultReportFolderName
$defaultSettings = New-DupliViewDefaultSettings `
    -DefaultExportFolder $defaultReportFolder `
    -HashAlgorithm $HashAlgorithm `
    -CsvColumns $CsvColumns

# Preserve the configurable starting values without creating the folder.
$defaultSettings.MinimumSizeMB = [double] $MinimumSizeMB
$defaultSettings.SkipEmptyFiles = [bool] $SkipEmptyFiles
$defaultSettings.CreateErrorLog = [bool] $CreateErrorLog
$defaultSettings.IncludeHiddenFiles = [bool] $IncludeHiddenFiles
$defaultSettings.IncludeSystemFiles = [bool] $IncludeSystemFiles
$defaultSettings.IncludeOfficeLockFiles = [bool] $IncludeOfficeLockFiles

$uiConfiguration = [pscustomobject] @{
    ScriptRoot = $ScriptRoot
    CoreScriptPath = $CoreScript
    DefaultExportFolder = $defaultReportFolder
    HashAlgorithm = $HashAlgorithm
    CsvColumns = $CsvColumns
    Defaults = $defaultSettings
}

Show-DupliViewMainWindow -Configuration $uiConfiguration
