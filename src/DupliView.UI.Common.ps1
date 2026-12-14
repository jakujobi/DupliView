# Shared WinForms construction helpers for DupliView.
# Native controls and system colors are used throughout so Windows themes,
# high contrast, DPI scaling, and keyboard access keep working.

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$script:DupliViewBaseFont = New-Object System.Drawing.Font(
    [System.Drawing.SystemFonts]::MessageBoxFont.FontFamily,
    [float] 10,
    [System.Drawing.FontStyle]::Regular,
    [System.Drawing.GraphicsUnit]::Point
)

function New-DupliViewSize {
    param([int] $Width, [int] $Height)
    return New-Object System.Drawing.Size -ArgumentList $Width, $Height
}

function New-DupliViewPoint {
    param([int] $X, [int] $Y)
    return New-Object System.Drawing.Point -ArgumentList $X, $Y
}

function New-DupliViewPadding {
    param(
        [int] $Left,
        [int] $Top,
        [int] $Right,
        [int] $Bottom
    )

    return New-Object System.Windows.Forms.Padding -ArgumentList $Left, $Top, $Right, $Bottom
}

function New-DupliViewFont {
    param(
        [float] $Size,

        [System.Drawing.FontStyle] $Style = [System.Drawing.FontStyle]::Regular,

        [System.Drawing.FontFamily] $Family
    )

    if (-not $Family) {
        $Family = $script:DupliViewBaseFont.FontFamily
    }

    return New-Object System.Drawing.Font -ArgumentList @($Family, $Size, $Style, [System.Drawing.GraphicsUnit]::Point)
}

function New-DupliViewHeadingLabel {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Text,

        [float] $Size = 18
    )

    $label = New-Object System.Windows.Forms.Label
    $label.Text = $Text
    $label.AutoSize = $true
    $label.Font = New-DupliViewFont -Size $Size -Style ([System.Drawing.FontStyle]::Bold)
    $label.ForeColor = [System.Drawing.SystemColors]::WindowText
    $label.Margin = New-DupliViewPadding 0 0 0 2
    return $label
}

function New-DupliViewTextLabel {
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyString()]
        [string] $Text,

        [switch] $Muted,

        [switch] $Wrap,

        [int] $MaxWidth = 900
    )

    $label = New-Object System.Windows.Forms.Label
    $label.Text = $Text
    $label.AutoSize = $true
    $label.Font = $script:DupliViewBaseFont
    $label.ForeColor = $(if ($Muted) { [System.Drawing.SystemColors]::GrayText } else { [System.Drawing.SystemColors]::WindowText })
    $label.Margin = New-DupliViewPadding 0 0 0 2

    if ($Wrap) {
        $label.MaximumSize = New-DupliViewSize $MaxWidth 0
    }

    return $label
}

function New-DupliViewButton {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Text,

        [int] $Width = 112,

        [switch] $Primary
    )

    $button = New-Object System.Windows.Forms.Button
    $button.Text = $Text
    $button.Width = $Width
    $button.Height = 32
    $button.MinimumSize = New-DupliViewSize 0 32
    $button.Margin = New-DupliViewPadding 0 0 8 0
    $button.Font = $script:DupliViewBaseFont
    $button.UseVisualStyleBackColor = $true
    $button.AutoEllipsis = $true

    if ($Primary) {
        $button.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
        $button.FlatAppearance.BorderSize = 0
        $button.Font = New-DupliViewFont -Size $script:DupliViewBaseFont.Size -Style ([System.Drawing.FontStyle]::Bold)
        $button.BackColor = [System.Drawing.SystemColors]::Highlight
        $button.ForeColor = [System.Drawing.SystemColors]::HighlightText
        $button.Add_EnabledChanged({
            param($sender, $enabledEvent)

            if ($sender.Enabled) {
                $sender.BackColor = [System.Drawing.SystemColors]::Highlight
                $sender.ForeColor = [System.Drawing.SystemColors]::HighlightText
                $sender.FlatAppearance.BorderSize = 0
            }
            else {
                $sender.BackColor = [System.Drawing.SystemColors]::Control
                $sender.ForeColor = [System.Drawing.SystemColors]::GrayText
                $sender.FlatAppearance.BorderSize = 1
            }
        })
    }

    return $button
}

function New-DupliViewCard {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Text
    )

    # A flat window-colored surface reads more like a current Windows app
    # than an etched GroupBox. Keep the section name as a real heading and
    # expose the content host so callers do not need to know the layout.
    $card = New-Object System.Windows.Forms.TableLayoutPanel
    $card.Dock = 'Fill'
    $card.AutoSize = $true
    $card.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
    $card.ColumnCount = 1
    $card.RowCount = 2
    Add-DupliViewColumnStyle -Layout $card -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
    Add-DupliViewRowStyle -Layout $card -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $card -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    $card.BackColor = [System.Drawing.SystemColors]::Window
    $card.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
    $card.Padding = New-DupliViewPadding 14 10 14 12
    $card.Margin = New-DupliViewPadding 0 0 0 10
    $card.Font = $script:DupliViewBaseFont

    $heading = New-DupliViewHeadingLabel -Text $Text -Size 11.5
    $heading.Margin = New-DupliViewPadding 0 0 0 8
    [void] $card.Controls.Add($heading, 0, 0)

    $contentPanel = New-Object System.Windows.Forms.Panel
    $contentPanel.Dock = 'Fill'
    $contentPanel.AutoSize = $true
    $contentPanel.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
    $contentPanel.BackColor = [System.Drawing.SystemColors]::Window
    [void] $card.Controls.Add($contentPanel, 0, 1)

    $card | Add-Member -NotePropertyName ContentPanel -NotePropertyValue $contentPanel
    return $card
}

function Set-DupliViewSurfaceBackground {
    param(
        [Parameter(Mandatory = $true)]
        [System.Windows.Forms.Control] $Control
    )

    # Nested layout panels default to the Control surface color. Inside a
    # card that reads as a stray gray band around margins and spacing.
    foreach ($child in $Control.Controls) {
        if ($child -is [System.Windows.Forms.Panel]) {
            $child.BackColor = [System.Drawing.SystemColors]::Window
        }

        Set-DupliViewSurfaceBackground -Control $child
    }
}

function Add-DupliViewRowStyle {
    param(
        [Parameter(Mandatory = $true)]
        [System.Windows.Forms.TableLayoutPanel] $Layout,

        [Parameter(Mandatory = $true)]
        [System.Windows.Forms.SizeType] $SizeType,

        [float] $Height = 0
    )

    $style = New-Object System.Windows.Forms.RowStyle
    $style.SizeType = $SizeType
    $style.Height = $Height
    [void] $Layout.RowStyles.Add($style)
}

function Add-DupliViewColumnStyle {
    param(
        [Parameter(Mandatory = $true)]
        [System.Windows.Forms.TableLayoutPanel] $Layout,

        [Parameter(Mandatory = $true)]
        [System.Windows.Forms.SizeType] $SizeType,

        [float] $Width = 0
    )

    $style = New-Object System.Windows.Forms.ColumnStyle
    $style.SizeType = $SizeType
    $style.Width = $Width
    [void] $Layout.ColumnStyles.Add($style)
}

function New-DupliViewInfoBanner {
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyString()]
        [string] $Text,

        [switch] $Warning
    )

    $label = New-Object System.Windows.Forms.Label
    $label.Text = $Text
    $label.Dock = 'Fill'
    $label.AutoSize = $false
    $label.Height = 38
    $label.MinimumSize = New-DupliViewSize 0 38
    $label.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft
    $label.Padding = New-DupliViewPadding 10 4 10 4
    $label.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
    $label.Font = $script:DupliViewBaseFont

    if ($Warning) {
        $label.BackColor = [System.Drawing.SystemColors]::Info
        $label.ForeColor = [System.Drawing.SystemColors]::InfoText
    }
    else {
        $label.BackColor = [System.Drawing.SystemColors]::Control
        $label.ForeColor = [System.Drawing.SystemColors]::WindowText
    }

    return $label
}

function Set-DupliViewLogMessage {
    param(
        [Parameter(Mandatory = $true)]
        [System.Windows.Forms.TextBox] $LogTextBox,

        [Parameter(Mandatory = $true)]
        [string] $Message
    )

    $line = '[{0}] {1}' -f (Get-Date -Format 'HH:mm:ss'), $Message
    $LogTextBox.AppendText($line + [Environment]::NewLine)

    if ($LogTextBox.TextLength -gt 200000) {
        $lines = $LogTextBox.Lines
        if ($lines.Count -gt 2500) {
            $LogTextBox.Lines = $lines[($lines.Count - 2000)..($lines.Count - 1)]
        }
    }

    $LogTextBox.SelectionStart = $LogTextBox.TextLength
    $LogTextBox.ScrollToCaret()
}

function Add-DupliViewHelpParagraph {
    param(
        [Parameter(Mandatory = $true)]
        [System.Windows.Forms.RichTextBox] $Box,

        [Parameter(Mandatory = $true)]
        [AllowEmptyString()]
        [string] $Text,

        [float] $Size = 10,

        [System.Drawing.FontStyle] $Style = [System.Drawing.FontStyle]::Regular,

        [System.Drawing.Color] $Color = [System.Drawing.SystemColors]::WindowText
    )

    $start = $Box.TextLength
    $Box.AppendText($Text)
    $Box.Select($start, $Text.Length)
    $Box.SelectionFont = New-DupliViewFont -Size $Size -Style $Style
    $Box.SelectionColor = $Color
    $Box.Select($Box.TextLength, 0)
}

function Show-DupliViewHelpDialog {
    param(
        [System.Windows.Forms.IWin32Window] $Owner
    )

    $dialog = New-Object System.Windows.Forms.Form
    $dialog.Text = 'DupliView help'
    $dialog.StartPosition = 'CenterParent'
    $dialog.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedDialog
    $dialog.MaximizeBox = $false
    $dialog.MinimizeBox = $false
    $dialog.ShowInTaskbar = $false
    $dialog.ClientSize = New-DupliViewSize 720 540
    $dialog.Font = $script:DupliViewBaseFont
    $dialog.BackColor = [System.Drawing.SystemColors]::Control
    $dialog.AccessibleName = 'DupliView help'

    $layout = New-Object System.Windows.Forms.TableLayoutPanel
    $layout.Dock = 'Fill'
    $layout.Padding = New-DupliViewPadding 16 14 16 14
    $layout.ColumnCount = 1
    $layout.RowCount = 3
    Add-DupliViewColumnStyle -Layout $layout -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
    Add-DupliViewRowStyle -Layout $layout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $layout -SizeType ([System.Windows.Forms.SizeType]::Percent) -Height 100
    Add-DupliViewRowStyle -Layout $layout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    [void] $dialog.Controls.Add($layout)

    $heading = New-DupliViewHeadingLabel -Text 'How to use DupliView' -Size 16
    $heading.Margin = New-DupliViewPadding 0 0 0 8
    [void] $layout.Controls.Add($heading, 0, 0)

    $helpText = New-Object System.Windows.Forms.RichTextBox
    $helpText.Dock = 'Fill'
    $helpText.Multiline = $true
    $helpText.ReadOnly = $true
    $helpText.BorderStyle = [System.Windows.Forms.BorderStyle]::None
    $helpText.ScrollBars = [System.Windows.Forms.RichTextBoxScrollBars]::Vertical
    $helpText.WordWrap = $true
    $helpText.DetectUrls = $false
    $helpText.BackColor = [System.Drawing.SystemColors]::Window
    $helpText.ForeColor = [System.Drawing.SystemColors]::WindowText
    $helpText.Font = $script:DupliViewBaseFont
    $helpText.AccessibleName = 'DupliView help text'
    $helpText.TabIndex = 1
    [void] $layout.Controls.Add($helpText, 0, 1)

    Add-DupliViewHelpParagraph -Box $helpText -Text 'DupliView compares files by their contents. It only reads scanned files and writes CSV reports. It never deletes, moves, renames, or changes them.'
    Add-DupliViewHelpParagraph -Box $helpText -Text ([Environment]::NewLine + [Environment]::NewLine)

    $sections = @(
        @{
            Heading = '1. Choose what to scan'
            Body = 'Use Add drives, Add folders, or Enter path. You can select more than one folder, drive, or network path. DupliView does not scan anything until you choose Start scan.'
        },
        @{
            Heading = '2. Choose where the report is saved'
            Body = 'The default is the Reports folder next to DupliView. Use Browse if you want another folder. A new CSV file is created when the scan finishes; existing reports are not overwritten.'
        },
        @{
            Heading = '3. Start the scan'
            Body = 'The progress screen shows what phase the scan is in and how many files have been observed. You can stop the scan with Stop scan. Closing the window while a scan is running asks before stopping.'
        },
        @{
            Heading = '4. Review the results'
            Body = 'Duplicate groups have two or more paths with identical contents. The first path is not marked as the original, and names and dates may differ. DupliView does not choose which copy to keep. Open a group to see every matching path. Use Copy group paths to copy them, or double-click a path to open its folder.'
        },
        @{
            Heading = '5. Check Coverage'
            Body = 'Coverage separates intentional exclusions from files that could not be read. If a location or file could not be read, the result covers only what was readable. Windows does not report the size of an inaccessible folder, so that total is unknown, not zero.'
        },
        @{
            Heading = 'Privacy'
            Body = 'Reports contain full file paths, which may include staff names or sensitive file names. Share reports only with authorized people. DupliView does not upload anything or contact the internet.'
        }
    )

    foreach ($section in $sections) {
        Add-DupliViewHelpParagraph -Box $helpText -Text $section.Heading -Size 11.5 -Style ([System.Drawing.FontStyle]::Bold)
        Add-DupliViewHelpParagraph -Box $helpText -Text ([Environment]::NewLine)
        Add-DupliViewHelpParagraph -Box $helpText -Text $section.Body
        Add-DupliViewHelpParagraph -Box $helpText -Text ([Environment]::NewLine + [Environment]::NewLine)
    }

    $buttonPanel = New-Object System.Windows.Forms.FlowLayoutPanel
    $buttonPanel.Dock = 'Fill'
    $buttonPanel.FlowDirection = [System.Windows.Forms.FlowDirection]::RightToLeft
    $buttonPanel.WrapContents = $false
    $buttonPanel.Padding = New-DupliViewPadding 0 10 0 0
    [void] $layout.Controls.Add($buttonPanel, 0, 2)

    $closeButton = New-DupliViewButton -Text 'Close' -Width 88 -Primary
    $closeButton.DialogResult = [System.Windows.Forms.DialogResult]::OK
    $closeButton.TabIndex = 0
    [void] $buttonPanel.Controls.Add($closeButton)
    $dialog.AcceptButton = $closeButton
    $dialog.CancelButton = $closeButton
    $dialog.ActiveControl = $closeButton

    [void] $dialog.ShowDialog($Owner)
    $dialog.Dispose()
}
