$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName UIAutomationClient
Add-Type -AssemblyName UIAutomationTypes
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Windows.Forms

Add-Type @'
using System;
using System.Runtime.InteropServices;

public static class DupliViewGuiNative
{
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern IntPtr SendMessage(IntPtr hWnd, uint Msg, IntPtr wParam, string lParam);

    [DllImport("user32.dll")]
    public static extern bool PostMessage(IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam);

    [DllImport("user32.dll")]
    public static extern bool SetForegroundWindow(IntPtr hWnd);

    [DllImport("user32.dll")]
    public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);

    [DllImport("user32.dll")]
    public static extern bool IsWindow(IntPtr hWnd);
}

public static class DupliViewGuiEnum
{
    public delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);

    [DllImport("user32.dll")]
    public static extern bool EnumWindows(EnumWindowsProc callback, IntPtr lParam);

    [DllImport("user32.dll")]
    public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint processId);

    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern int GetWindowText(IntPtr hWnd, System.Text.StringBuilder text, int count);

    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern int GetClassName(IntPtr hWnd, System.Text.StringBuilder text, int count);

    [DllImport("user32.dll")]
    public static extern bool IsWindowVisible(IntPtr hWnd);
}
'@

$script:Failures = New-Object System.Collections.ArrayList

function Write-Check {
    param([bool] $Condition, [string] $Message)

    if ($Condition) {
        Write-Host ('PASS: {0}' -f $Message)
        return
    }

    [void] $script:Failures.Add($Message)
    Write-Host ('FAIL: {0}' -f $Message)
}

function Get-TopLevelWindows {
    param([int] $ProcessId)

    $condition = New-Object System.Windows.Automation.PropertyCondition(
        [System.Windows.Automation.AutomationElement]::ProcessIdProperty,
        $ProcessId
    )
    return @([System.Windows.Automation.AutomationElement]::RootElement.FindAll(
        [System.Windows.Automation.TreeScope]::Children,
        $condition
    ))
}

function Get-ProcessWindows {
    param([int] $ProcessId)

    $script:GuiProcessWindows = New-Object System.Collections.ArrayList
    $callback = [DupliViewGuiEnum+EnumWindowsProc] {
        param([IntPtr] $WindowHandle, [IntPtr] $Unused)

        $windowProcessId = [uint32] 0
        [void] [DupliViewGuiEnum]::GetWindowThreadProcessId($WindowHandle, [ref] $windowProcessId)
        if ($windowProcessId -eq $ProcessId) {
            $titleBuilder = New-Object System.Text.StringBuilder 512
            $classBuilder = New-Object System.Text.StringBuilder 256
            [void] [DupliViewGuiEnum]::GetWindowText($WindowHandle, $titleBuilder, $titleBuilder.Capacity)
            [void] [DupliViewGuiEnum]::GetClassName($WindowHandle, $classBuilder, $classBuilder.Capacity)
            [void] $script:GuiProcessWindows.Add([pscustomobject] @{
                Handle = $WindowHandle
                Title = $titleBuilder.ToString()
                ClassName = $classBuilder.ToString()
                IsVisible = [DupliViewGuiEnum]::IsWindowVisible($WindowHandle)
            })
        }

        return $true
    }

    [void] [DupliViewGuiEnum]::EnumWindows($callback, [IntPtr]::Zero)
    return @($script:GuiProcessWindows)
}

function Get-Descendants {
    param($Root)

    return @($Root.FindAll(
        [System.Windows.Automation.TreeScope]::Descendants,
        [System.Windows.Automation.Condition]::TrueCondition
    ))
}

function Find-Control {
    param(
        $Root,
        [string] $Name,
        [System.Windows.Automation.ControlType] $ControlType
    )

    return @(Get-Descendants -Root $Root | Where-Object {
        $_.Current.Name -eq $Name -and $_.Current.ControlType -eq $ControlType
    } | Select-Object -First 1)
}

function Find-ControlsByType {
    param(
        $Root,
        [System.Windows.Automation.ControlType] $ControlType
    )

    return @(Get-Descendants -Root $Root | Where-Object {
        $_.Current.ControlType -eq $ControlType
    })
}

function Wait-MainWindow {
    param([int] $ProcessId, [int] $TimeoutSeconds = 30)

    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while ((Get-Date) -lt $deadline) {
        $mainWindow = @(Get-TopLevelWindows -ProcessId $ProcessId | Where-Object {
            $_.Current.Name -eq 'DupliView' -and $_.Current.ClassName -ne '#32770'
        } | Select-Object -First 1)

        if ($mainWindow.Count -gt 0) {
            return $mainWindow[0]
        }

        Start-Sleep -Milliseconds 200
    }

    throw 'Timed out waiting for the DupliView main window.'
}

function Wait-Dialog {
    param([int] $ProcessId, [string] $Name, [int] $TimeoutSeconds = 30)

    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while ((Get-Date) -lt $deadline) {
        $dialog = @(Get-TopLevelWindows -ProcessId $ProcessId | Where-Object {
            $_.Current.Name -eq $Name
        } | Select-Object -First 1)

        if ($dialog.Count -gt 0) {
            return $dialog[0]
        }

        Start-Sleep -Milliseconds 200
    }

    throw ('Timed out waiting for the {0} dialog.' -f $Name)
}

function Wait-ProcessWindow {
    param([int] $ProcessId, [string] $Title, [int] $TimeoutSeconds = 15)

    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while ((Get-Date) -lt $deadline) {
        $window = @(Get-ProcessWindows -ProcessId $ProcessId | Where-Object {
            $_.Title -eq $Title -and $_.IsVisible
        } | Select-Object -First 1)

        if ($window.Count -gt 0) {
            return $window[0]
        }

        Start-Sleep -Milliseconds 100
    }

    throw ('Timed out waiting for the {0} window.' -f $Title)
}

function Wait-ProcessWindowClosed {
    param([int] $ProcessId, [string] $Title, [int] $TimeoutSeconds = 10)

    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while ((Get-Date) -lt $deadline) {
        $window = @(Get-ProcessWindows -ProcessId $ProcessId | Where-Object {
            $_.Title -eq $Title -and $_.IsVisible
        })

        if ($window.Count -eq 0) {
            return
        }

        Start-Sleep -Milliseconds 100
    }
}

function Wait-MessageBox {
    param([int] $ProcessId, $MainWindow, [int] $TimeoutSeconds = 90)

    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while ((Get-Date) -lt $deadline) {
        $messageBoxWindow = @(Get-ProcessWindows -ProcessId $ProcessId | Where-Object {
            $_.ClassName -eq '#32770' -and $_.IsVisible
        } | Select-Object -First 1)

        if ($messageBoxWindow.Count -gt 0) {
            return [System.Windows.Automation.AutomationElement]::FromHandle($messageBoxWindow[0].Handle)
        }

        if ($MainWindow) {
            $startButton = Find-Control -Root $MainWindow -Name 'Start Scan' -ControlType ([System.Windows.Automation.ControlType]::Button)
            $edits = Get-EditValues -Root $MainWindow
            $reportEntry = $edits | Where-Object { $_.Value -like '*.csv' } | Select-Object -First 1
            if ($startButton -and $startButton.Current.IsEnabled -and $reportEntry) {
                return $null
            }
        }

        Start-Sleep -Milliseconds 200
    }

    throw 'Timed out waiting for the scan completion message box.'
}

function Wait-MessageBoxClosed {
    param([int] $ProcessId, [int] $TimeoutSeconds = 10)

    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while ((Get-Date) -lt $deadline) {
        $messageBoxWindow = @(Get-ProcessWindows -ProcessId $ProcessId | Where-Object {
            $_.ClassName -eq '#32770' -and $_.IsVisible
        })
        if ($messageBoxWindow.Count -eq 0) {
            return
        }

        Start-Sleep -Milliseconds 100
    }
}

function Get-ElementHandle {
    param($Element)

    return [IntPtr] $Element.Current.NativeWindowHandle
}

function Invoke-Button {
    param($Element, [string] $Label)

    if (-not $Element) {
        throw ('Button not found: {0}' -f $Label)
    }

    $handle = Get-ElementHandle -Element $Element
    if ($handle -eq [IntPtr]::Zero) {
        $pattern = $Element.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern)
        $pattern.Invoke()
        return
    }

    [void] [DupliViewGuiNative]::PostMessage($handle, 0x00F5, [IntPtr]::Zero, [IntPtr]::Zero)
}

function Set-EditValue {
    param($Element, [string] $Value)

    $handle = Get-ElementHandle -Element $Element
    if ($handle -ne [IntPtr]::Zero) {
        [void] [DupliViewGuiNative]::SendMessage($handle, 0x000C, [IntPtr]::Zero, $Value)
        return
    }

    $pattern = $Element.GetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern)
    $pattern.SetValue($Value)
}

function Add-ListBoxItem {
    param($Element, [string] $Value)

    $handle = Get-ElementHandle -Element $Element
    if ($handle -eq [IntPtr]::Zero) {
        throw 'Scan locations list box has no window handle.'
    }

    [void] [DupliViewGuiNative]::SendMessage($handle, 0x0181, [IntPtr]::Zero, $Value)
}

function Get-EditValues {
    param($Root)

    $values = New-Object System.Collections.ArrayList
    foreach ($edit in (Find-ControlsByType -Root $Root -ControlType ([System.Windows.Automation.ControlType]::Edit))) {
        $value = $null
        try {
            $valuePattern = $edit.GetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern)
            $value = [string] $valuePattern.Current.Value
        }
        catch {
            try {
                $textPattern = $edit.GetCurrentPattern([System.Windows.Automation.TextPattern]::Pattern)
                $value = [string] $textPattern.DocumentRange.GetText(-1)
            }
            catch {
            }
        }

        [void] $values.Add([pscustomobject] @{
            Element = $edit
            Value = $value
        })
    }

    return $values
}

function Get-TextPatternValues {
    param($Root)

    $values = New-Object System.Collections.ArrayList
    foreach ($element in (Get-Descendants -Root $Root)) {
        try {
            $textPattern = $element.GetCurrentPattern([System.Windows.Automation.TextPattern]::Pattern)
            $text = [string] $textPattern.DocumentRange.GetText(-1)
            if (-not [string]::IsNullOrEmpty($text)) {
                [void] $values.Add([pscustomobject] @{
                    Element = $element
                    Value = $text
                })
            }
        }
        catch {
        }
    }

    return $values
}

function Dismiss-MessageBox {
    param($MessageBoxElement, [IntPtr] $MessageBoxHandle)

    $okButton = Find-Control -Root $MessageBoxElement -Name 'OK' -ControlType ([System.Windows.Automation.ControlType]::Button)
    if ($okButton) {
        $okHandle = Get-ElementHandle -Element $okButton
        if ($okHandle -ne [IntPtr]::Zero) {
            [void] [DupliViewGuiNative]::PostMessage($okHandle, 0x00F5, [IntPtr]::Zero, [IntPtr]::Zero)
        }
        else {
            try {
                $okButton.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke()
            }
            catch {
            }
        }
    }

    Start-Sleep -Milliseconds 500

    if ([DupliViewGuiNative]::IsWindow($MessageBoxHandle)) {
        [void] [DupliViewGuiNative]::PostMessage($MessageBoxHandle, 0x0010, [IntPtr]::Zero, [IntPtr]::Zero)
        Start-Sleep -Milliseconds 500
    }

    if ([DupliViewGuiNative]::IsWindow($MessageBoxHandle)) {
        [void] [DupliViewGuiNative]::PostMessage($MessageBoxHandle, 0x0111, [IntPtr] 1, [IntPtr]::Zero)
        Start-Sleep -Milliseconds 500
    }
}

function Wait-WindowDestroyed {
    param([IntPtr] $Handle, [int] $TimeoutSeconds = 10)

    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while ((Get-Date) -lt $deadline) {
        if (-not [DupliViewGuiNative]::IsWindow($Handle)) {
            return
        }

        Start-Sleep -Milliseconds 100
    }
}

function Wait-ScanControlsEnabled {
    param($MainWindow, [int] $TimeoutSeconds = 15)

    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while ((Get-Date) -lt $deadline) {
        $startButton = Find-Control -Root $MainWindow -Name 'Start Scan' -ControlType ([System.Windows.Automation.ControlType]::Button)
        if ($startButton -and $startButton.Current.IsEnabled) {
            return $true
        }

        Start-Sleep -Milliseconds 200
    }

    return $false
}

function Get-ToggleState {
    param($Element)

    $pattern = $Element.GetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern)
    return $pattern.Current.ToggleState
}

function Set-ToggleState {
    param($Element, [System.Windows.Automation.ToggleState] $State, [string] $Label)

    $pattern = $Element.GetCurrentPattern([System.Windows.Automation.TogglePattern]::Pattern)
    if ($pattern.Current.ToggleState -ne $State) {
        $handle = Get-ElementHandle -Element $Element
        if ($handle -ne [IntPtr]::Zero) {
            [void] [DupliViewGuiNative]::PostMessage($handle, 0x00F5, [IntPtr]::Zero, [IntPtr]::Zero)
            Start-Sleep -Milliseconds 400
        }

        if ($pattern.Current.ToggleState -ne $State) {
            $pattern.Toggle()
        }
    }

    Start-Sleep -Milliseconds 300
    Write-Check -Condition ($pattern.Current.ToggleState -eq $State) -Message ('{0} is {1}' -f $Label, $State)
}

function Write-AdvancedToggleStates {
    param($CheckBoxes)

    foreach ($checkBox in $CheckBoxes) {
        if ($checkBox.Current.Name -like 'Include*') {
            Write-Host ('TOGGLE: {0} = {1}' -f $checkBox.Current.Name, (Get-ToggleState -Element $checkBox))
        }
    }
}

function Get-MessageBoxText {
    param($MessageBox)

    return @((Find-ControlsByType -Root $MessageBox -ControlType ([System.Windows.Automation.ControlType]::Text)) | ForEach-Object {
        $_.Current.Name
    }) -join ' '
}

function Invoke-GuiScan {
    param(
        $MainWindow,
        [int] $ProcessId
    )

    foreach ($box in @(Get-ProcessWindows -ProcessId $ProcessId | Where-Object {
        $_.ClassName -eq '#32770' -and $_.IsVisible
    })) {
        $boxElement = [System.Windows.Automation.AutomationElement]::FromHandle($box.Handle)
        Dismiss-MessageBox -MessageBoxElement $boxElement -MessageBoxHandle $box.Handle
        Wait-WindowDestroyed -Handle $box.Handle
    }

    if (-not (Wait-ScanControlsEnabled -MainWindow $MainWindow)) {
        throw 'Scan controls did not become enabled before starting the next scan.'
    }

    $startButton = Find-Control -Root $MainWindow -Name 'Start Scan' -ControlType ([System.Windows.Automation.ControlType]::Button)
    Write-Host ('START SCAN ENABLED: {0}' -f $startButton.Current.IsEnabled)
    Invoke-Button -Element $startButton -Label 'Start Scan'

    $messageBox = Wait-MessageBox -ProcessId $ProcessId -MainWindow $MainWindow
    $messageText = ''
    $reportPath = $null

    if ($messageBox) {
        $messageBoxHandle = [IntPtr] $messageBox.Current.NativeWindowHandle
        Write-Host ('MESSAGE BOX HANDLE: {0}' -f $messageBoxHandle)
        $messageText = Get-MessageBoxText -MessageBox $messageBox
        Write-Host ('MESSAGE: {0}' -f ($messageText -replace "`r`n", ' | '))

        $match = [regex]::Match($messageText, 'Report saved to:\s*([^\r\n]+\.csv)')
        if ($match.Success) {
            $reportPath = $match.Groups[1].Value.Trim()
        }

        Dismiss-MessageBox -MessageBoxElement $messageBox -MessageBoxHandle $messageBoxHandle
        Wait-WindowDestroyed -Handle $messageBoxHandle
        Write-Host ('MESSAGE BOX CLOSED: {0}' -f (-not [DupliViewGuiNative]::IsWindow($messageBoxHandle)))
    }

    if (-not (Wait-ScanControlsEnabled -MainWindow $MainWindow)) {
        throw 'Scan controls did not become enabled after dismissing the completion message.'
    }

    if (-not $reportPath) {
        $edits = Get-EditValues -Root $MainWindow
        $reportEntry = $edits | Where-Object { $_.Value -like '*.csv' } | Select-Object -First 1
        if ($reportEntry) {
            $reportPath = $reportEntry.Value.Trim()
        }
    }

    if (-not $reportPath) {
        throw ('Scan finished without a report path. Message: {0}' -f $messageText)
    }

    $textValues = Get-TextPatternValues -Root $MainWindow
    $logEntry = $textValues | Where-Object { $_.Value -like '*Step 1:*' } | Sort-Object { $_.Value.Length } -Descending | Select-Object -First 1

    return [pscustomobject] @{
        Message = $messageText
        Log = [string] $logEntry.Value
        ReportPath = $reportPath
    }
}

function Get-LogCount {
    param([string] $LogText, [string] $Label)

    $match = [regex]::Match($LogText, ('{0}:\s*([0-9,]+)\.' -f [regex]::Escape($Label)))
    if (-not $match.Success) {
        return -1
    }

    return [int] ($match.Groups[1].Value -replace ',', '')
}

function Assert-ScanResult {
    param(
        [string] $Label,
        $Scan,
        [int] $ExpectedReadable,
        [int] $ExpectedDuplicates,
        [string[]] $ExpectedNames
    )

    Write-Check -Condition ($null -ne $Scan.ReportPath) -Message ('{0}: report path was returned' -f $Label)
    if (-not $Scan.ReportPath) {
        return
    }

    $readable = Get-LogCount -LogText $Scan.Log -Label 'Readable files'
    $duplicates = Get-LogCount -LogText $Scan.Log -Label 'Duplicate groups'
    Write-Check -Condition ($readable -eq $ExpectedReadable) -Message ('{0}: readable files is {1} (expected {2})' -f $Label, $readable, $ExpectedReadable)
    Write-Check -Condition ($duplicates -eq $ExpectedDuplicates) -Message ('{0}: duplicate groups is {1} (expected {2})' -f $Label, $duplicates, $ExpectedDuplicates)
    Write-Check -Condition (Test-Path -LiteralPath $Scan.ReportPath) -Message ('{0}: report CSV exists' -f $Label)

    $rows = @(Import-Csv -LiteralPath $Scan.ReportPath)
    $names = @($rows | Select-Object -ExpandProperty FileName | Sort-Object -Unique)
    $reportItem = Get-Item -LiteralPath $Scan.ReportPath
    Write-Host ('REPORT: {0} | rows={1} | names={2} | written={3}' -f $Scan.ReportPath, $rows.Count, ($names -join ', '), $reportItem.LastWriteTime.ToString('HH:mm:ss.fff'))
    Write-Check -Condition ($rows.Count -eq (2 * $ExpectedDuplicates)) -Message ('{0}: report has {1} rows (expected {2})' -f $Label, $rows.Count, (2 * $ExpectedDuplicates))
    $unexpected = @(Compare-Object -ReferenceObject $ExpectedNames -DifferenceObject $names)
    Write-Check -Condition ($unexpected.Count -eq 0) -Message ('{0}: report file names are {1}' -f $Label, ($names -join ', '))
}

function Save-WindowScreenshot {
    param($Element, [string] $Path)

    $handle = Get-ElementHandle -Element $Element
    if ($handle -ne [IntPtr]::Zero) {
        [void] [DupliViewGuiNative]::ShowWindow($handle, 9)
        [void] [DupliViewGuiNative]::SetForegroundWindow($handle)
        Start-Sleep -Milliseconds 500
    }

    $rect = $Element.Current.BoundingRectangle
    $bitmap = New-Object System.Drawing.Bitmap([int] $rect.Width, [int] $rect.Height)
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    try {
        $graphics.CopyFromScreen([int] $rect.X, [int] $rect.Y, 0, 0, $bitmap.Size)
        $bitmap.Save($Path, [System.Drawing.Imaging.ImageFormat]::Png)
    }
    finally {
        $graphics.Dispose()
        $bitmap.Dispose()
    }
}
