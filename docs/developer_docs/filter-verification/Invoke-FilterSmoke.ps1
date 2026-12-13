param(
    [Parameter(Mandatory = $true)]
    [string] $RepoPath,

    [Parameter(Mandatory = $true)]
    [string] $EvidenceRoot,

    [switch] $UseLauncher
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'GuiHelpers.ps1')

Add-Type @'
using System;
using System.Runtime.InteropServices;

public static class FilterSmokeNative
{
    [StructLayout(LayoutKind.Sequential)]
    public struct RECT
    {
        public int Left;
        public int Top;
        public int Right;
        public int Bottom;
    }

    [DllImport("user32.dll")]
    public static extern bool GetWindowRect(IntPtr hWnd, out RECT rect);

    [DllImport("user32.dll")]
    public static extern bool PrintWindow(IntPtr hWnd, IntPtr hdcBlt, uint nFlags);

    [DllImport("user32.dll")]
    public static extern bool SetForegroundWindow(IntPtr hWnd);

    [DllImport("user32.dll")]
    public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
}
'@

function Save-WindowScreenshot {
    param($Element, [string] $Path)

    $handle = Get-ElementHandle -Element $Element
    if ($handle -eq [IntPtr]::Zero) {
        throw 'Window handle not found.'
    }

    [void] [FilterSmokeNative]::ShowWindow($handle, 9)
    [void] [FilterSmokeNative]::SetForegroundWindow($handle)
    Start-Sleep -Milliseconds 400

    $rect = New-Object 'FilterSmokeNative+RECT'
    if (-not [FilterSmokeNative]::GetWindowRect($handle, [ref] $rect)) {
        throw 'GetWindowRect failed.'
    }

    $width = $rect.Right - $rect.Left
    $height = $rect.Bottom - $rect.Top
    $bitmap = New-Object System.Drawing.Bitmap($width, $height)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    try {
        $hdc = $graphics.GetHdc()
        try {
            if (-not [FilterSmokeNative]::PrintWindow($handle, $hdc, 2)) {
                throw 'PrintWindow failed.'
            }
        }
        finally {
            $graphics.ReleaseHdc($hdc)
        }

        $bitmap.Save($Path, [System.Drawing.Imaging.ImageFormat]::Png)
    }
    finally {
        $graphics.Dispose()
        $bitmap.Dispose()
    }
}

function New-SmokeFile {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Path,

        [Parameter(Mandatory = $true)]
        [AllowEmptyString()]
        [string] $Content,

        [switch] $Hidden,

        [switch] $System
    )

    $folder = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $folder)) {
        [void] (New-Item -ItemType Directory -Path $folder -Force)
    }

    if ($Content.Length -eq 0) {
        [System.IO.File]::WriteAllBytes($Path, [byte[]] @())
    }
    else {
        [System.IO.File]::WriteAllText($Path, $Content, (New-Object System.Text.UTF8Encoding -ArgumentList $false))
    }

    $attributes = [System.IO.FileAttributes] 0
    if ($Hidden) { $attributes = $attributes -bor [System.IO.FileAttributes]::Hidden }
    if ($System) { $attributes = $attributes -bor [System.IO.FileAttributes]::System }
    if ($Hidden -or $System) {
        [System.IO.File]::SetAttributes($Path, $attributes)
    }
}

function Add-SmokePair {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Root,

        [Parameter(Mandatory = $true)]
        [string] $FolderA,

        [Parameter(Mandatory = $true)]
        [string] $FolderB,

        [Parameter(Mandatory = $true)]
        [string] $FileName,

        [Parameter(Mandatory = $true)]
        [AllowEmptyString()]
        [string] $Content,

        [switch] $Hidden,

        [switch] $System
    )

    New-SmokeFile -Path (Join-Path (Join-Path $Root $FolderA) $FileName) -Content $Content -Hidden:$Hidden -System:$System
    New-SmokeFile -Path (Join-Path (Join-Path $Root $FolderB) $FileName) -Content $Content -Hidden:$Hidden -System:$System
}

function Set-NumericValue {
    param($MainWindow, [string] $Value, [string] $Label)

    $spinners = @(Find-ControlsByType -Root $MainWindow -ControlType ([System.Windows.Automation.ControlType]::Spinner))
    Write-Check -Condition ($spinners.Count -ge 1) -Message ('{0}: spinner found' -f $Label)
    if ($spinners.Count -eq 0) {
        return
    }

    $spinners[0].SetFocus()
    Start-Sleep -Milliseconds 200
    if ($Value -le 0) {
        [System.Windows.Forms.SendKeys]::SendWait('{DOWN}')
    }
    else {
        [System.Windows.Forms.SendKeys]::SendWait('{UP}')
    }
    Start-Sleep -Milliseconds 300
    Write-Host ('{0}: sent {1} to the numeric control (UIA range value is stale; scan behavior verifies it)' -f $Label, $(if ($Value -le 0) { 'DOWN' } else { 'UP' }))
}

function Get-ExpectedNames {
    param([bool] $Hidden, [bool] $System, [bool] $Office)

    $names = New-Object System.Collections.ArrayList
    foreach ($name in @('visible.txt', '~$notes.txt', 'inside.txt', 'large.txt', 'small.txt')) {
        [void] $names.Add($name)
    }

    if ($Hidden) {
        [void] $names.Add('hidden.txt')
        [void] $names.Add('~$notes2.txt')
    }

    if ($System) {
        [void] $names.Add('system.txt')
    }

    if ($Hidden -and $System) {
        [void] $names.Add('both.txt')
    }

    if ($Office) {
        [void] $names.Add('~$Report.xlsx')
        [void] $names.Add('~$Visible.docx')
        [void] $names.Add('~$Upper.XLSX')
    }

    if ($Office -and $System) {
        [void] $names.Add('~$Locked.xlsx')
    }

    return @($names | Sort-Object -Unique)
}

function Assert-ScanCsv {
    param(
        [string] $Label,
        [string] $ReportPath,
        [string[]] $ExpectedNames,
        [string] $FixtureRoot
    )

    Write-Check -Condition (-not [string]::IsNullOrWhiteSpace($ReportPath)) -Message ('{0}: report path returned' -f $Label)
    if ([string]::IsNullOrWhiteSpace($ReportPath)) {
        return
    }

    Write-Check -Condition (Test-Path -LiteralPath $ReportPath -PathType Leaf) -Message ('{0}: report file exists' -f $Label)
    if (-not (Test-Path -LiteralPath $ReportPath -PathType Leaf)) {
        return
    }

    $lines = [System.IO.File]::ReadAllLines($ReportPath)
    $expectedHeader = '"DuplicateGroup","GroupFileCount","RootScanned","DriveOrSource","FileName","FileExtension","FolderPath","FullPath","SizeBytes","SizeMiB","Hash","LastModified","ExportedAt"'
    Write-Check -Condition ($lines.Count -gt 0 -and $lines[0] -eq $expectedHeader) -Message ('{0}: CSV header unchanged' -f $Label)

    $rows = @(Import-Csv -LiteralPath $ReportPath)
    $expectedGroups = $ExpectedNames.Count
    $actualNames = @($rows | ForEach-Object { $_.FileName } | Sort-Object -Unique)
    $unexpected = @(Compare-Object -ReferenceObject $ExpectedNames -DifferenceObject $actualNames)
    Write-Check -Condition ($unexpected.Count -eq 0) -Message ('{0}: file names match ({1})' -f $Label, ($actualNames -join ', '))
    if ($unexpected.Count -gt 0) {
        $unexpected | ForEach-Object { Write-Host ('UNEXPECTED: {0} {1}' -f $_.SideIndicator, $_.InputObject) }
    }

    $actualGroups = @($rows | ForEach-Object { $_.DuplicateGroup } | Sort-Object -Unique)
    Write-Check -Condition ($actualGroups.Count -eq $expectedGroups) -Message ('{0}: group count is {1} (expected {2})' -f $Label, $actualGroups.Count, $expectedGroups)
    Write-Check -Condition ($rows.Count -eq (2 * $expectedGroups)) -Message ('{0}: row count is {1} (expected {2})' -f $Label, $rows.Count, (2 * $expectedGroups))

    $allPathsInFixture = @($rows | Where-Object { -not $_.FullPath.StartsWith($FixtureRoot, [System.StringComparison]::OrdinalIgnoreCase) }).Count -eq 0
    Write-Check -Condition $allPathsInFixture -Message ('{0}: all report paths are inside the fixture root' -f $Label)

    $badGroupCounts = @($rows | Where-Object { [int] $_.GroupFileCount -ne 2 }).Count
    Write-Check -Condition ($badGroupCounts -eq 0) -Message ('{0}: every group reports two paths' -f $Label)
}

$fixtureRoot = Join-Path $EvidenceRoot 'Fixture'
$cancelRoot = Join-Path $EvidenceRoot 'CancelFixture'
$exportRoot = Join-Path $EvidenceRoot 'Reports'
$screenshotRoot = Join-Path $EvidenceRoot 'Screenshots'

foreach ($directory in @($fixtureRoot, $cancelRoot, $exportRoot, $screenshotRoot)) {
    [void] (New-Item -ItemType Directory -Path $directory -Force)
}

Write-Host 'Creating smoke fixtures...'
Add-SmokePair -Root $fixtureRoot -FolderA 'VisibleA' -FolderB 'VisibleB' -FileName 'visible.txt' -Content 'visible duplicate content'
Add-SmokePair -Root $fixtureRoot -FolderA 'TildeA' -FolderB 'TildeB' -FileName '~$notes.txt' -Content 'tilde duplicate content'
Add-SmokePair -Root $fixtureRoot -FolderA 'HiddenA' -FolderB 'HiddenB' -FileName 'hidden.txt' -Content 'hidden duplicate content' -Hidden
Add-SmokePair -Root $fixtureRoot -FolderA 'SystemA' -FolderB 'SystemB' -FileName 'system.txt' -Content 'system duplicate content' -System
Add-SmokePair -Root $fixtureRoot -FolderA 'BothA' -FolderB 'BothB' -FileName 'both.txt' -Content 'both duplicate content' -Hidden -System
Add-SmokePair -Root $fixtureRoot -FolderA 'LockA' -FolderB 'LockB' -FileName '~$Report.xlsx' -Content ('r' * 165) -Hidden
Add-SmokePair -Root $fixtureRoot -FolderA 'SystemLockA' -FolderB 'SystemLockB' -FileName '~$Locked.xlsx' -Content ('l' * 165) -Hidden -System
Add-SmokePair -Root $fixtureRoot -FolderA 'VisibleLockA' -FolderB 'VisibleLockB' -FileName '~$Visible.docx' -Content ('v' * 165)
Add-SmokePair -Root $fixtureRoot -FolderA 'UpperLockA' -FolderB 'UpperLockB' -FileName '~$Upper.XLSX' -Content ('u' * 165) -Hidden
Add-SmokePair -Root $fixtureRoot -FolderA 'HiddenNotesA' -FolderB 'HiddenNotesB' -FileName '~$notes2.txt' -Content 'hidden tilde duplicate content' -Hidden
Add-SmokePair -Root $fixtureRoot -FolderA 'HiddenDirA' -FolderB 'HiddenDirB' -FileName 'inside.txt' -Content 'inside hidden directory duplicate content'
Add-SmokePair -Root $fixtureRoot -FolderA 'LargeA' -FolderB 'LargeB' -FileName 'large.txt' -Content ('L' * 1200000)
Add-SmokePair -Root $fixtureRoot -FolderA 'SmallA' -FolderB 'SmallB' -FileName 'small.txt' -Content 'small duplicate content'
Add-SmokePair -Root $fixtureRoot -FolderA 'EmptyA' -FolderB 'EmptyB' -FileName 'empty.txt' -Content ''

foreach ($hiddenDirectory in @('HiddenDirA', 'HiddenDirB')) {
    [System.IO.File]::SetAttributes((Join-Path $fixtureRoot $hiddenDirectory), [System.IO.FileAttributes]::Directory -bor [System.IO.FileAttributes]::Hidden)
}

Write-Host 'Creating cancellation fixture (20,000 files)...'
for ($directoryIndex = 0; $directoryIndex -lt 100; $directoryIndex++) {
    $directory = Join-Path $cancelRoot ('Folder{0:000}' -f $directoryIndex)
    [void] (New-Item -ItemType Directory -Path $directory -Force)
    for ($fileIndex = 0; $fileIndex -lt 200; $fileIndex++) {
        $path = Join-Path $directory ('file_{0:000}.txt' -f $fileIndex)
        [System.IO.File]::WriteAllText($path, ('cancel fixture {0}-{1}' -f $directoryIndex, $fileIndex), [System.Text.Encoding]::UTF8)
    }
}

Write-Host 'Launching DupliView...'
if ($UseLauncher) {
    $launcherProcess = Start-Process -FilePath (Join-Path $RepoPath 'Run DupliView.cmd') -WorkingDirectory $RepoPath -PassThru
    $launcherDeadline = (Get-Date).AddSeconds(30)
    $appProcess = $null
    while ((Get-Date) -lt $launcherDeadline) {
        $childProcess = Get-CimInstance Win32_Process -Filter ("ParentProcessId = {0}" -f $launcherProcess.Id) |
            Where-Object { $_.Name -eq 'powershell.exe' } |
            Select-Object -First 1
        if ($childProcess) {
            $appProcess = Get-Process -Id $childProcess.ProcessId -ErrorAction SilentlyContinue
            if ($appProcess) { break }
        }
        Start-Sleep -Milliseconds 200
    }
    if (-not $appProcess) {
        throw 'Timed out waiting for the launcher to start DupliView.'
    }
} else {
    $appProcess = Start-Process -FilePath 'powershell.exe' -ArgumentList @(
        '-NoProfile',
        '-STA',
        '-ExecutionPolicy', 'Bypass',
        '-File', (Join-Path $RepoPath 'DupliView.ps1')
    ) -PassThru
}

try {
    $mainWindow = Wait-MainWindow -ProcessId $appProcess.Id
    Start-Sleep -Milliseconds 800

    $checkBoxes = Find-ControlsByType -Root $mainWindow -ControlType ([System.Windows.Automation.ControlType]::CheckBox)
    $optionBoxes = @{}
    foreach ($optionName in @('Include hidden files', 'Include Windows System files', 'Include Office lock files')) {
        $optionBoxes[$optionName] = @($checkBoxes | Where-Object { $_.Current.Name -eq $optionName } | Select-Object -First 1)[0]
        Write-Check -Condition ($null -ne $optionBoxes[$optionName]) -Message ('Checkbox exists: {0}' -f $optionName)
    }

    $skipEmptyBox = @($checkBoxes | Where-Object { $_.Current.Name -eq 'Skip empty files' } | Select-Object -First 1)[0]
    Write-Check -Condition ($null -ne $skipEmptyBox) -Message 'Skip empty files checkbox exists'

    $exportEdits = @(Get-EditValues -Root $mainWindow | Where-Object { $_.Value -like '*\Reports' })
    Write-Check -Condition ($exportEdits.Count -eq 1) -Message 'Report destination text box found'
    Set-EditValue -Element $exportEdits[0].Element -Value $exportRoot

    $addManualPathButton = Find-Control -Root $mainWindow -Name 'Add Manual Path' -ControlType ([System.Windows.Automation.ControlType]::Button)
    Invoke-Button -Element $addManualPathButton -Label 'Add Manual Path'
    $manualDialogWindow = Wait-ProcessWindow -ProcessId $appProcess.Id -Title 'Add Manual Path'
    $manualDialog = [System.Windows.Automation.AutomationElement]::FromHandle($manualDialogWindow.Handle)
    $manualEdits = @(Find-ControlsByType -Root $manualDialog -ControlType ([System.Windows.Automation.ControlType]::Edit))
    Set-EditValue -Element $manualEdits[0] -Value $fixtureRoot
    $manualOk = Find-Control -Root $manualDialog -Name 'OK' -ControlType ([System.Windows.Automation.ControlType]::Button)
    Invoke-Button -Element $manualOk -Label 'Manual path OK'
    Wait-ProcessWindowClosed -ProcessId $appProcess.Id -Title 'Add Manual Path'
    Start-Sleep -Milliseconds 500

    Save-WindowScreenshot -Element $mainWindow -Path (Join-Path $screenshotRoot '01-defaults.png')
    Write-Host 'Saved 01-defaults.png'

    $matrix = @(
        @{ Name = '000'; Hidden = $false; System = $false; Office = $false },
        @{ Name = '100'; Hidden = $true;  System = $false; Office = $false },
        @{ Name = '010'; Hidden = $false; System = $true;  Office = $false },
        @{ Name = '001'; Hidden = $false; System = $false; Office = $true },
        @{ Name = '110'; Hidden = $true;  System = $true;  Office = $false },
        @{ Name = '101'; Hidden = $true;  System = $false; Office = $true },
        @{ Name = '011'; Hidden = $false; System = $true;  Office = $true },
        @{ Name = '111'; Hidden = $true;  System = $true;  Office = $true }
    )

    foreach ($case in $matrix) {
        $label = 'Hidden={0} System={1} Office={2}' -f ([int] $case.Hidden), ([int] $case.System), ([int] $case.Office)
        Write-Host ('Running matrix case {0} ({1})...' -f $case.Name, $label)
        Set-ToggleState -Element $optionBoxes['Include hidden files'] -State ([System.Windows.Automation.ToggleState]([int] $case.Hidden)) -Label 'Include hidden files'
        Set-ToggleState -Element $optionBoxes['Include Windows System files'] -State ([System.Windows.Automation.ToggleState]([int] $case.System)) -Label 'Include Windows System files'
        Set-ToggleState -Element $optionBoxes['Include Office lock files'] -State ([System.Windows.Automation.ToggleState]([int] $case.Office)) -Label 'Include Office lock files'

        $scan = Invoke-GuiScan -MainWindow $mainWindow -ProcessId $appProcess.Id
        $expected = Get-ExpectedNames -Hidden $case.Hidden -System $case.System -Office $case.Office
        Assert-ScanCsv -Label ('matrix ' + $case.Name) -ReportPath $scan.ReportPath -ExpectedNames $expected -FixtureRoot $fixtureRoot
    }

    Save-WindowScreenshot -Element $mainWindow -Path (Join-Path $screenshotRoot '02-completion-all-on.png')
    Write-Host 'Saved 02-completion-all-on.png'

    Write-Host 'Running minimum size and empty-file checks...'
    Set-ToggleState -Element $optionBoxes['Include hidden files'] -State ([System.Windows.Automation.ToggleState]::Off) -Label 'Include hidden files'
    Set-ToggleState -Element $optionBoxes['Include Windows System files'] -State ([System.Windows.Automation.ToggleState]::Off) -Label 'Include Windows System files'
    Set-ToggleState -Element $optionBoxes['Include Office lock files'] -State ([System.Windows.Automation.ToggleState]::Off) -Label 'Include Office lock files'
    Set-ToggleState -Element $skipEmptyBox -State ([System.Windows.Automation.ToggleState]::On) -Label 'Skip empty files'
    Set-NumericValue -MainWindow $mainWindow -Value '1' -Label 'Minimum size (MB)'

    $minSizeScan = Invoke-GuiScan -MainWindow $mainWindow -ProcessId $appProcess.Id
    Assert-ScanCsv -Label 'minimum size 1 MB' -ReportPath $minSizeScan.ReportPath -ExpectedNames @('large.txt') -FixtureRoot $fixtureRoot

    Set-NumericValue -MainWindow $mainWindow -Value '0' -Label 'Minimum size (MB)'
    Set-ToggleState -Element $skipEmptyBox -State ([System.Windows.Automation.ToggleState]::Off) -Label 'Skip empty files'
    $skipEmptyScan = Invoke-GuiScan -MainWindow $mainWindow -ProcessId $appProcess.Id
    Assert-ScanCsv -Label 'skip empty off' -ReportPath $skipEmptyScan.ReportPath -ExpectedNames @('empty.txt', 'inside.txt', 'large.txt', 'small.txt', 'visible.txt', '~$notes.txt') -FixtureRoot $fixtureRoot

    Set-ToggleState -Element $skipEmptyBox -State ([System.Windows.Automation.ToggleState]::On) -Label 'Skip empty files'

    Write-Host 'Adding cancellation fixture...'
    Invoke-Button -Element $addManualPathButton -Label 'Add Manual Path'
    $manualDialogWindow = Wait-ProcessWindow -ProcessId $appProcess.Id -Title 'Add Manual Path'
    $manualDialog = [System.Windows.Automation.AutomationElement]::FromHandle($manualDialogWindow.Handle)
    $manualEdits = @(Find-ControlsByType -Root $manualDialog -ControlType ([System.Windows.Automation.ControlType]::Edit))
    Set-EditValue -Element $manualEdits[0] -Value $cancelRoot
    $manualOk = Find-Control -Root $manualDialog -Name 'OK' -ControlType ([System.Windows.Automation.ControlType]::Button)
    Invoke-Button -Element $manualOk -Label 'Manual path OK'
    Wait-ProcessWindowClosed -ProcessId $appProcess.Id -Title 'Add Manual Path'
    Start-Sleep -Milliseconds 500

    Write-Host 'Starting cancellation scan...'
    $startButton = Find-Control -Root $mainWindow -Name 'Start Scan' -ControlType ([System.Windows.Automation.ControlType]::Button)
    Invoke-Button -Element $startButton -Label 'Start Scan'
    Start-Sleep -Milliseconds 500

    $startButton = Find-Control -Root $mainWindow -Name 'Start Scan' -ControlType ([System.Windows.Automation.ControlType]::Button)
    $cancelButton = Find-Control -Root $mainWindow -Name 'Cancel Scan' -ControlType ([System.Windows.Automation.ControlType]::Button)
    $addButton = Find-Control -Root $mainWindow -Name 'Add Folder' -ControlType ([System.Windows.Automation.ControlType]::Button)
    Write-Check -Condition (-not $startButton.Current.IsEnabled) -Message 'Start Scan is disabled while scanning'
    Write-Check -Condition ($cancelButton.Current.IsEnabled) -Message 'Cancel Scan is enabled while scanning'
    Write-Check -Condition (-not $addButton.Current.IsEnabled) -Message 'Add Folder is disabled while scanning'
    Write-Check -Condition (-not $optionBoxes['Include hidden files'].Current.IsEnabled) -Message 'Advanced checkbox is disabled while scanning'

    Save-WindowScreenshot -Element $mainWindow -Path (Join-Path $screenshotRoot '03-controls-disabled.png')
    Write-Host 'Saved 03-controls-disabled.png'

    Invoke-Button -Element $cancelButton -Label 'Cancel Scan'
    Start-Sleep -Milliseconds 800
    $phaseText = @(Find-ControlsByType -Root $mainWindow -ControlType ([System.Windows.Automation.ControlType]::Text))
    $stopped = @($phaseText | Where-Object { $_.Current.Name -eq 'Stopped' }).Count -gt 0
    Write-Check -Condition $stopped -Message 'Cancel changes phase to Stopped'
    $startButton = Find-Control -Root $mainWindow -Name 'Start Scan' -ControlType ([System.Windows.Automation.ControlType]::Button)
    Write-Check -Condition ($startButton.Current.IsEnabled) -Message 'Start Scan is enabled after cancel'

    Save-WindowScreenshot -Element $mainWindow -Path (Join-Path $screenshotRoot '04-cancelled.png')
    Write-Host 'Saved 04-cancelled.png'

    Write-Host 'Starting a second scan for close confirmation...'
    Invoke-Button -Element $startButton -Label 'Start Scan'
    Start-Sleep -Milliseconds 500
    $closeButton = Find-Control -Root $mainWindow -Name 'Close' -ControlType ([System.Windows.Automation.ControlType]::Button)
    Invoke-Button -Element $closeButton -Label 'Close'
    Start-Sleep -Milliseconds 700

    $confirmation = Wait-MessageBox -ProcessId $appProcess.Id -MainWindow $mainWindow
    Write-Check -Condition ($null -ne $confirmation) -Message 'Close while scanning asks for confirmation'
    if ($confirmation) {
        Save-WindowScreenshot -Element $confirmation -Path (Join-Path $screenshotRoot '05-close-confirmation.png')
        Write-Host 'Saved 05-close-confirmation.png'
        $yesButton = Find-Control -Root $confirmation -Name 'Yes' -ControlType ([System.Windows.Automation.ControlType]::Button)
        Invoke-Button -Element $yesButton -Label 'Yes'
    }

    Start-Sleep -Milliseconds 1500
    Write-Check -Condition ($appProcess.HasExited) -Message 'Application exits after confirming close during a scan'
}
finally {
    if (-not $appProcess.HasExited) {
        [void] $appProcess.CloseMainWindow()
        Start-Sleep -Milliseconds 800
    }

    if (-not $appProcess.HasExited) {
        $appProcess.Kill()
    }

    $appProcess.WaitForExit(5000) | Out-Null
    $appProcess.Dispose()
}

if ($script:Failures.Count -gt 0) {
    Write-Host ('FILTER SMOKE FAILURES: {0}' -f $script:Failures.Count)
    foreach ($failure in $script:Failures) {
        Write-Host (' - {0}' -f $failure)
    }
    exit 1
}

Write-Host 'FILTER SMOKE PASSED'
exit 0
