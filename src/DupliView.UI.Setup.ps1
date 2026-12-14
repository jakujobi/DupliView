# Setup view: selected locations, report destination, advanced options,
# validation, and native drive/path dialogs.

function New-DupliViewSetupView {
    param(
        [Parameter(Mandatory = $true)]
        $Defaults,

        [Parameter(Mandatory = $true)]
        [string] $DefaultExportFolder,

        $Drives = @()
    )

    $panel = New-Object System.Windows.Forms.Panel
    $panel.Dock = 'Fill'
    $panel.AutoScroll = $true
    $panel.Padding = New-DupliViewPadding 0 0 0 0

    $content = New-Object System.Windows.Forms.TableLayoutPanel
    $content.Dock = 'Top'
    $content.AutoSize = $true
    $content.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
    $content.ColumnCount = 1
    $content.RowCount = 5
    $content.Padding = New-DupliViewPadding 0 0 0 0
    Add-DupliViewColumnStyle -Layout $content -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
    for ($contentRowIndex = 0; $contentRowIndex -lt 5; $contentRowIndex++) {
        Add-DupliViewRowStyle -Layout $content -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    }
    [void] $panel.Controls.Add($content)

    $heading = New-DupliViewHeadingLabel -Text 'Choose what to scan'
    [void] $content.Controls.Add($heading, 0, 0)

    $introPanel = New-Object System.Windows.Forms.FlowLayoutPanel
    $introPanel.Dock = 'Fill'
    $introPanel.AutoSize = $true
    $introPanel.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
    $introPanel.FlowDirection = 'TopDown'
    $introPanel.WrapContents = $false
    $introPanel.Margin = New-DupliViewPadding 0 0 0 10
    [void] $content.Controls.Add($introPanel, 0, 1)

    $intro = New-DupliViewTextLabel -Text 'Compare folders and drives for files with identical contents. DupliView reads files to compare them and never changes scanned files.' -Wrap
    $intro.Font = New-DupliViewFont -Size 10
    [void] $introPanel.Controls.Add($intro)

    $locationsCard = New-DupliViewCard -Text 'Where should we look?'
    [void] $content.Controls.Add($locationsCard, 0, 2)

    $locationsLayout = New-Object System.Windows.Forms.TableLayoutPanel
    $locationsLayout.Dock = 'Top'
    $locationsLayout.AutoSize = $true
    $locationsLayout.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
    $locationsLayout.ColumnCount = 1
    $locationsLayout.RowCount = 6
    Add-DupliViewColumnStyle -Layout $locationsLayout -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
    Add-DupliViewRowStyle -Layout $locationsLayout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $locationsLayout -SizeType ([System.Windows.Forms.SizeType]::Absolute) -Height 120
    Add-DupliViewRowStyle -Layout $locationsLayout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $locationsLayout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $locationsLayout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $locationsLayout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    [void] $locationsCard.ContentPanel.Controls.Add($locationsLayout)

    $locationsHeader = New-Object System.Windows.Forms.FlowLayoutPanel
    $locationsHeader.Dock = 'Fill'
    $locationsHeader.AutoSize = $true
    $locationsHeader.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
    $locationsHeader.FlowDirection = 'LeftToRight'
    $locationsHeader.WrapContents = $false
    $locationsHeader.Margin = New-DupliViewPadding 0 0 0 6
    [void] $locationsLayout.Controls.Add($locationsHeader, 0, 0)

    $locationCountLabel = New-DupliViewTextLabel -Text 'No locations selected'
    $locationCountLabel.Font = New-DupliViewFont -Size $script:DupliViewBaseFont.Size -Style ([System.Drawing.FontStyle]::Bold)
    $locationCountLabel.Margin = New-DupliViewPadding 0 6 12 0
    [void] $locationsHeader.Controls.Add($locationCountLabel)

    $emptyHintLabel = New-DupliViewTextLabel -Text 'Add a drive, folder, or network path to begin.' -Muted
    $emptyHintLabel.Margin = New-DupliViewPadding 0 6 0 0
    [void] $locationsHeader.Controls.Add($emptyHintLabel)

    $locationsListView = New-Object System.Windows.Forms.ListView
    $locationsListView.Dock = 'Fill'
    $locationsListView.View = [System.Windows.Forms.View]::Details
    $locationsListView.FullRowSelect = $true
    $locationsListView.MultiSelect = $true
    $locationsListView.HideSelection = $false
    $locationsListView.ShowItemToolTips = $true
    $locationsListView.HeaderStyle = [System.Windows.Forms.ColumnHeaderStyle]::Nonclickable
    $locationsListView.Margin = New-DupliViewPadding 0 0 0 4
    $locationsListView.AccessibleName = 'Selected scan locations'
    $locationsListView.AccessibleDescription = 'Select a location to remove. Use Add drives, Add folders, or Enter path to add another location.'
    [void] $locationsListView.Columns.Add('Location', 560)
    [void] $locationsListView.Columns.Add('Type', 135)
    [void] $locationsListView.Columns.Add('Status', 120)
    $script:DupliViewLocationResizeGuard = $false
    $resizeLocationColumns = {
        param($sender, $eventArgs)

        # Changing Scrollable recalculates the native scrollbar range, but it
        # also raises ClientSizeChanged. Do not let that re-enter this handler.
        if ($script:DupliViewLocationResizeGuard) { return }
        $script:DupliViewLocationResizeGuard = $true
        try {
            $availableWidth = $sender.ClientSize.Width - $sender.Columns[1].Width - $sender.Columns[2].Width - 24
            if ($availableWidth -gt 300) {
                $sender.Columns[0].Width = $availableWidth
            }

            # The native ListView can keep its old scroll range after the
            # window shrinks, leaving a horizontal bar over content that now
            # fits. Toggling Scrollable forces the range to be recalculated.
            $wasScrollable = $sender.Scrollable
            $sender.Scrollable = $false
            $sender.Scrollable = $wasScrollable
        }
        finally {
            $script:DupliViewLocationResizeGuard = $false
        }
    }
    $locationsListView.Add_SizeChanged($resizeLocationColumns)
    $locationsListView.Add_ClientSizeChanged($resizeLocationColumns)
    [void] $locationsLayout.Controls.Add($locationsListView, 0, 1)

    $locationsButtons = New-Object System.Windows.Forms.FlowLayoutPanel
    $locationsButtons.Dock = 'Fill'
    $locationsButtons.AutoSize = $true
    $locationsButtons.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
    $locationsButtons.FlowDirection = 'LeftToRight'
    $locationsButtons.WrapContents = $false
    $locationsButtons.Margin = New-DupliViewPadding 0 0 0 2
    [void] $locationsLayout.Controls.Add($locationsButtons, 0, 2)

    $addDrivesButton = New-DupliViewButton -Text '&Add drives...' -Width 112
    $addFoldersButton = New-DupliViewButton -Text 'Add &folders...' -Width 112
    $enterPathButton = New-DupliViewButton -Text '&Enter path...' -Width 112
    $removeSelectedButton = New-DupliViewButton -Text '&Remove selected' -Width 132
    $clearAllButton = New-DupliViewButton -Text 'Clear a&ll' -Width 92
    [void] $locationsButtons.Controls.Add($addDrivesButton)
    [void] $locationsButtons.Controls.Add($addFoldersButton)
    [void] $locationsButtons.Controls.Add($enterPathButton)
    [void] $locationsButtons.Controls.Add($removeSelectedButton)
    [void] $locationsButtons.Controls.Add($clearAllButton)

    $overlapLabel = New-DupliViewInfoBanner -Text '' -Warning
    $overlapLabel.Visible = $false
    $overlapLabel.Height = 54
    $overlapLabel.MinimumSize = New-DupliViewSize 0 54
    $overlapLabel.Margin = New-DupliViewPadding 0 4 0 0
    [void] $locationsLayout.Controls.Add($overlapLabel, 0, 3)

    $validationLabel = New-Object System.Windows.Forms.Label
    $validationLabel.Text = ''
    $validationLabel.Dock = 'Fill'
    $validationLabel.AutoSize = $false
    $validationLabel.Height = 52
    $validationLabel.MinimumSize = New-DupliViewSize 0 52
    $validationLabel.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft
    $validationLabel.Font = New-DupliViewFont -Size $script:DupliViewBaseFont.Size -Style ([System.Drawing.FontStyle]::Bold)
    $validationLabel.ForeColor = [System.Drawing.SystemColors]::WindowText
    $validationLabel.Visible = $false
    $validationLabel.AccessibleName = 'Setup validation message'
    $validationLabel.AccessibleRole = [System.Windows.Forms.AccessibleRole]::Alert
    $validationLabel.Margin = New-DupliViewPadding 0 4 0 0
    [void] $locationsLayout.Controls.Add($validationLabel, 0, 4)

    $privacyLabel = New-DupliViewTextLabel -Text 'Reports contain file paths, which may include staff names. Share them only with authorized people.' -Muted -Wrap -MaxWidth 780
    $privacyLabel.Margin = New-DupliViewPadding 0 4 0 0
    [void] $locationsLayout.Controls.Add($privacyLabel, 0, 5)

    $destinationCard = New-DupliViewCard -Text 'Save report to'
    [void] $content.Controls.Add($destinationCard, 0, 3)

    $destinationLayout = New-Object System.Windows.Forms.TableLayoutPanel
    $destinationLayout.Dock = 'Top'
    $destinationLayout.AutoSize = $true
    $destinationLayout.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
    $destinationLayout.ColumnCount = 1
    $destinationLayout.RowCount = 3
    Add-DupliViewColumnStyle -Layout $destinationLayout -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
    Add-DupliViewRowStyle -Layout $destinationLayout -SizeType ([System.Windows.Forms.SizeType]::Absolute) -Height 32
    Add-DupliViewRowStyle -Layout $destinationLayout -SizeType ([System.Windows.Forms.SizeType]::Absolute) -Height 38
    Add-DupliViewRowStyle -Layout $destinationLayout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    [void] $destinationCard.ContentPanel.Controls.Add($destinationLayout)

    $exportFolderTextBox = New-Object System.Windows.Forms.TextBox
    $exportFolderTextBox.Dock = 'Fill'
    $exportFolderTextBox.ReadOnly = $true
    $exportFolderTextBox.Text = $DefaultExportFolder
    $exportFolderTextBox.Font = $script:DupliViewBaseFont
    $exportFolderTextBox.BackColor = [System.Drawing.SystemColors]::Window
    $exportFolderTextBox.ForeColor = [System.Drawing.SystemColors]::WindowText
    $exportFolderTextBox.Margin = New-DupliViewPadding 0 0 10 4
    $exportFolderTextBox.AccessibleName = 'Report folder'
    [void] $destinationLayout.Controls.Add($exportFolderTextBox, 0, 0)

    $exportButtons = New-Object System.Windows.Forms.FlowLayoutPanel
    $exportButtons.Dock = 'Fill'
    $exportButtons.FlowDirection = 'LeftToRight'
    $exportButtons.WrapContents = $false
    $exportButtons.AutoSize = $true
    [void] $destinationLayout.Controls.Add($exportButtons, 0, 1)

    $browseExportButton = New-DupliViewButton -Text '&Browse...' -Width 96
    $copyExportButton = New-DupliViewButton -Text 'Copy &path' -Width 100
    [void] $exportButtons.Controls.Add($browseExportButton)
    [void] $exportButtons.Controls.Add($copyExportButton)

    $destinationHelp = New-DupliViewTextLabel -Text 'A CSV report is created when the scan finishes. Existing reports are not overwritten.' -Muted -Wrap -MaxWidth 780
    $destinationHelp.Margin = New-DupliViewPadding 0 4 0 0
    [void] $destinationLayout.Controls.Add($destinationHelp, 0, 2)

    $advancedCard = New-DupliViewCard -Text 'Scan settings'
    $advancedCard.Margin = New-DupliViewPadding 0 0 0 0
    [void] $content.Controls.Add($advancedCard, 0, 4)

    $advancedLayout = New-Object System.Windows.Forms.TableLayoutPanel
    $advancedLayout.Dock = 'Top'
    $advancedLayout.AutoSize = $true
    $advancedLayout.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
    $advancedLayout.ColumnCount = 1
    $advancedLayout.RowCount = 2
    Add-DupliViewColumnStyle -Layout $advancedLayout -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
    Add-DupliViewRowStyle -Layout $advancedLayout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $advancedLayout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    [void] $advancedCard.ContentPanel.Controls.Add($advancedLayout)

    $advancedHeader = New-Object System.Windows.Forms.FlowLayoutPanel
    $advancedHeader.Dock = 'Fill'
    $advancedHeader.AutoSize = $true
    $advancedHeader.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
    $advancedHeader.FlowDirection = 'LeftToRight'
    $advancedHeader.WrapContents = $true
    $advancedHeader.Margin = New-DupliViewPadding 0 0 0 4
    [void] $advancedLayout.Controls.Add($advancedHeader, 0, 0)

    $advancedToggleButton = New-DupliViewButton -Text 'Show advanced scan options' -Width 210
    $advancedSummaryLabel = New-DupliViewTextLabel -Text 'Skips hidden, System, and Office lock files | Skip empty files | Minimum 0 MB' -Muted
    $advancedSummaryLabel.Margin = New-DupliViewPadding 0 8 0 0
    [void] $advancedHeader.Controls.Add($advancedToggleButton)
    [void] $advancedHeader.Controls.Add($advancedSummaryLabel)

    $advancedPanel = New-Object System.Windows.Forms.TableLayoutPanel
    $advancedPanel.Dock = 'Top'
    $advancedPanel.AutoSize = $true
    $advancedPanel.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
    $advancedPanel.ColumnCount = 2
    $advancedPanel.RowCount = 9
    Add-DupliViewColumnStyle -Layout $advancedPanel -SizeType ([System.Windows.Forms.SizeType]::Absolute) -Width 280
    Add-DupliViewColumnStyle -Layout $advancedPanel -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
    for ($rowIndex = 0; $rowIndex -lt 9; $rowIndex++) {
        Add-DupliViewRowStyle -Layout $advancedPanel -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    }
    $advancedPanel.Visible = $false
    $advancedPanel.Margin = New-DupliViewPadding 0 0 0 4
    [void] $advancedLayout.Controls.Add($advancedPanel, 0, 1)

    $skipEmptyFilesCheckBox = New-Object System.Windows.Forms.CheckBox
    $skipEmptyFilesCheckBox.Text = 'Skip empty files'
    $skipEmptyFilesCheckBox.Checked = [bool] $Defaults.SkipEmptyFiles
    $skipEmptyFilesCheckBox.AutoSize = $true
    $skipEmptyFilesCheckBox.Margin = New-DupliViewPadding 0 4 8 4
    [void] $advancedPanel.Controls.Add($skipEmptyFilesCheckBox, 0, 0)

    $skipEmptyHelp = New-DupliViewTextLabel -Text 'Zero-byte files are not compared.' -Muted -Wrap -MaxWidth 600
    $skipEmptyHelp.Margin = New-DupliViewPadding 0 7 0 4
    [void] $advancedPanel.Controls.Add($skipEmptyHelp, 1, 0)

    $minimumSizePanel = New-Object System.Windows.Forms.FlowLayoutPanel
    $minimumSizePanel.AutoSize = $true
    $minimumSizePanel.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
    $minimumSizePanel.FlowDirection = 'LeftToRight'
    $minimumSizePanel.WrapContents = $false
    $minimumSizePanel.Margin = New-DupliViewPadding 0 0 0 0
    [void] $advancedPanel.Controls.Add($minimumSizePanel, 0, 1)

    $minimumSizeLabel = New-Object System.Windows.Forms.Label
    $minimumSizeLabel.Text = 'Minimum file size (MB)'
    $minimumSizeLabel.AutoSize = $true
    $minimumSizeLabel.Margin = New-DupliViewPadding 0 7 8 4
    [void] $minimumSizePanel.Controls.Add($minimumSizeLabel)

    $minimumSizeControl = New-Object System.Windows.Forms.NumericUpDown
    $minimumSizeControl.DecimalPlaces = 2
    $minimumSizeControl.Minimum = 0
    $minimumSizeControl.Maximum = 1048576
    $minimumSizeControl.Increment = 1
    $minimumSizeControl.Value = [decimal] $Defaults.MinimumSizeMB
    $minimumSizeControl.Width = 92
    $minimumSizeControl.Margin = New-DupliViewPadding 0 4 8 4
    $minimumSizeControl.AccessibleName = 'Minimum file size in megabytes'
    [void] $minimumSizePanel.Controls.Add($minimumSizeControl)

    $minimumSizeHelp = New-DupliViewTextLabel -Text 'Only files at least this large are compared. 0 includes every size.' -Muted -Wrap -MaxWidth 600
    $minimumSizeHelp.Margin = New-DupliViewPadding 0 7 0 4
    [void] $advancedPanel.Controls.Add($minimumSizeHelp, 1, 1)

    $includeHiddenFilesCheckBox = New-Object System.Windows.Forms.CheckBox
    $includeHiddenFilesCheckBox.Text = 'Include hidden files'
    $includeHiddenFilesCheckBox.Checked = [bool] $Defaults.IncludeHiddenFiles
    $includeHiddenFilesCheckBox.AutoSize = $true
    $includeHiddenFilesCheckBox.Margin = New-DupliViewPadding 0 4 8 4
    [void] $advancedPanel.Controls.Add($includeHiddenFilesCheckBox, 0, 2)

    $hiddenHelp = New-DupliViewTextLabel -Text 'Compare files that Windows marks as hidden. Office lock files need their own option.' -Muted -Wrap -MaxWidth 600
    $hiddenHelp.Margin = New-DupliViewPadding 0 7 0 4
    [void] $advancedPanel.Controls.Add($hiddenHelp, 1, 2)

    $includeSystemFilesCheckBox = New-Object System.Windows.Forms.CheckBox
    $includeSystemFilesCheckBox.Text = 'Include Windows System files'
    $includeSystemFilesCheckBox.Checked = [bool] $Defaults.IncludeSystemFiles
    $includeSystemFilesCheckBox.AutoSize = $true
    $includeSystemFilesCheckBox.Margin = New-DupliViewPadding 0 4 8 4
    [void] $advancedPanel.Controls.Add($includeSystemFilesCheckBox, 0, 3)

    $systemHelp = New-DupliViewTextLabel -Text 'Compare files that Windows marks as System. This option always applies, even to Office lock files.' -Muted -Wrap -MaxWidth 600
    $systemHelp.Margin = New-DupliViewPadding 0 7 0 4
    [void] $advancedPanel.Controls.Add($systemHelp, 1, 3)

    $includeOfficeLockFilesCheckBox = New-Object System.Windows.Forms.CheckBox
    $includeOfficeLockFilesCheckBox.Text = 'Include Office lock files'
    $includeOfficeLockFilesCheckBox.Checked = [bool] $Defaults.IncludeOfficeLockFiles
    $includeOfficeLockFilesCheckBox.AutoSize = $true
    $includeOfficeLockFilesCheckBox.Margin = New-DupliViewPadding 0 4 8 4
    [void] $advancedPanel.Controls.Add($includeOfficeLockFilesCheckBox, 0, 4)

    $officeHelp = New-DupliViewTextLabel -Text 'Compare temporary ~$ files that Office creates while a document is open. A hidden lock file is included by this option.' -Muted -Wrap -MaxWidth 600
    $officeHelp.Margin = New-DupliViewPadding 0 7 0 4
    [void] $advancedPanel.Controls.Add($officeHelp, 1, 4)

    $createErrorCsvCheckBox = New-Object System.Windows.Forms.CheckBox
    $createErrorCsvCheckBox.Text = 'Create error CSV'
    $createErrorCsvCheckBox.Checked = [bool] $Defaults.CreateErrorLog
    $createErrorCsvCheckBox.AutoSize = $true
    $createErrorCsvCheckBox.Margin = New-DupliViewPadding 0 4 8 4
    [void] $advancedPanel.Controls.Add($createErrorCsvCheckBox, 0, 5)

    $errorHelp = New-DupliViewTextLabel -Text 'Save a second CSV listing files that could not be read. The main report is still created if this file fails.' -Muted -Wrap -MaxWidth 600
    $errorHelp.Margin = New-DupliViewPadding 0 7 0 4
    [void] $advancedPanel.Controls.Add($errorHelp, 1, 5)

    $resetAdvancedButton = New-DupliViewButton -Text 'Reset to defaults' -Width 132
    $resetAdvancedButton.Margin = New-DupliViewPadding 0 8 0 0
    [void] $advancedPanel.Controls.Add($resetAdvancedButton, 0, 6)

    $advancedFootnote = New-DupliViewTextLabel -Text 'The defaults keep Windows System files, hidden files, and Office lock files out of the comparison. Use the options above to include them.' -Muted -Wrap -MaxWidth 600
    $advancedFootnote.Margin = New-DupliViewPadding 0 8 0 2
    [void] $advancedPanel.Controls.Add($advancedFootnote, 1, 6)

    foreach ($card in @($locationsCard, $destinationCard, $advancedCard)) {
        Set-DupliViewSurfaceBackground -Control $card.ContentPanel
    }

    $context = [pscustomobject] @{
        Panel = $panel
        Content = $content
        LocationsListView = $locationsListView
        LocationCountLabel = $locationCountLabel
        EmptyHintLabel = $emptyHintLabel
        OverlapLabel = $overlapLabel
        ValidationLabel = $validationLabel
        AddDrivesButton = $addDrivesButton
        AddFoldersButton = $addFoldersButton
        EnterPathButton = $enterPathButton
        RemoveSelectedButton = $removeSelectedButton
        ClearAllButton = $clearAllButton
        ExportFolderTextBox = $exportFolderTextBox
        BrowseExportButton = $browseExportButton
        CopyExportButton = $copyExportButton
        AdvancedCard = $advancedCard
        AdvancedToggleButton = $advancedToggleButton
        AdvancedSummaryLabel = $advancedSummaryLabel
        AdvancedPanel = $advancedPanel
        MinimumSizeControl = $minimumSizeControl
        SkipEmptyFilesCheckBox = $skipEmptyFilesCheckBox
        CreateErrorCsvCheckBox = $createErrorCsvCheckBox
        IncludeHiddenFilesCheckBox = $includeHiddenFilesCheckBox
        IncludeSystemFilesCheckBox = $includeSystemFilesCheckBox
        IncludeOfficeLockFilesCheckBox = $includeOfficeLockFilesCheckBox
        ResetAdvancedButton = $resetAdvancedButton
        Defaults = $Defaults
        DefaultExportFolder = $DefaultExportFolder
        Drives = @($Drives)
    }

    Update-DupliViewSetupView -Context $context
    return $context
}

function Get-DupliViewSetupSelectedPaths {
    param(
        [Parameter(Mandatory = $true)]
        $Context
    )

    return @($Context.LocationsListView.Items | ForEach-Object { [string] $_.Tag.Path })
}

function Add-DupliViewSetupLocation {
    param(
        [Parameter(Mandatory = $true)]
        $Context,

        [Parameter(Mandatory = $true)]
        [string] $Path
    )

    $cleanPath = Normalize-DupliViewContainerPath -Path $Path

    foreach ($item in $Context.LocationsListView.Items) {
        if ([string]::Equals([string] $item.Tag.Path, $cleanPath, [System.StringComparison]::OrdinalIgnoreCase)) {
            return [pscustomobject] @{ Added = $false; Path = $cleanPath; Reason = 'already selected' }
        }
    }

    $typeLabel = Get-DupliViewLocationDisplayType -Path $cleanPath -Drives $Context.Drives
    $availability = Get-DupliViewPathAvailability -Path $cleanPath

    $listItem = New-Object System.Windows.Forms.ListViewItem -ArgumentList $cleanPath
    [void] $listItem.SubItems.Add($typeLabel)
    [void] $listItem.SubItems.Add($availability.Status)
    $listItem.ToolTipText = $cleanPath
    $listItem.Tag = [pscustomobject] @{ Path = $cleanPath; Kind = $typeLabel }
    [void] $Context.LocationsListView.Items.Add($listItem)

    Update-DupliViewSetupView -Context $Context
    return [pscustomobject] @{ Added = $true; Path = $cleanPath; Reason = '' }
}

function Remove-DupliViewSetupSelectedLocations {
    param(
        [Parameter(Mandatory = $true)]
        $Context
    )

    for ($index = $Context.LocationsListView.SelectedIndices.Count - 1; $index -ge 0; $index--) {
        $Context.LocationsListView.Items.RemoveAt($Context.LocationsListView.SelectedIndices[$index])
    }

    Update-DupliViewSetupView -Context $Context
}

function Clear-DupliViewSetupLocations {
    param(
        [Parameter(Mandatory = $true)]
        $Context
    )

    $Context.LocationsListView.Items.Clear()
    Update-DupliViewSetupView -Context $Context
}

function Update-DupliViewSetupView {
    param(
        [Parameter(Mandatory = $true)]
        $Context,

        [switch] $RefreshLocationStatus
    )

    $paths = @(Get-DupliViewSetupSelectedPaths -Context $Context)
    $count = $paths.Count

    $Context.LocationCountLabel.Text = if ($count -eq 0) { 'No locations selected' } elseif ($count -eq 1) { '1 location selected' } else { '{0:N0} locations selected' -f $count }
    $Context.EmptyHintLabel.Visible = ($count -eq 0)

    if ($RefreshLocationStatus) {
        foreach ($listItem in $Context.LocationsListView.Items) {
            $availability = Get-DupliViewPathAvailability -Path $listItem.Tag.Path
            $listItem.SubItems[2].Text = $availability.Status
        }
    }

    $overlapWarnings = @(Get-DupliViewOverlapWarnings -Locations $paths)
    if ($overlapWarnings.Count -gt 0) {
        $Context.OverlapLabel.Text = ($overlapWarnings | ForEach-Object { $_.Message }) -join '   '
        $Context.OverlapLabel.Visible = $true
    }
    else {
        $Context.OverlapLabel.Text = ''
        $Context.OverlapLabel.Visible = $false
    }

    $settings = Get-DupliViewSetupSettings -Context $Context
    $Context.AdvancedSummaryLabel.Text = Get-DupliViewAdvancedSummary -Settings $settings
    $Context.LocationsListView.PerformLayout()
    $Context.Content.PerformLayout()
}

function Get-DupliViewSetupSettings {
    param(
        [Parameter(Mandatory = $true)]
        $Context
    )

    return [pscustomobject] @{
        ExportFolder = $Context.ExportFolderTextBox.Text
        MinimumSizeMB = [double] $Context.MinimumSizeControl.Value
        SkipEmptyFiles = [bool] $Context.SkipEmptyFilesCheckBox.Checked
        CreateErrorLog = [bool] $Context.CreateErrorCsvCheckBox.Checked
        IncludeHiddenFiles = [bool] $Context.IncludeHiddenFilesCheckBox.Checked
        IncludeSystemFiles = [bool] $Context.IncludeSystemFilesCheckBox.Checked
        IncludeOfficeLockFiles = [bool] $Context.IncludeOfficeLockFilesCheckBox.Checked
        HashAlgorithm = [string] $Context.Defaults.HashAlgorithm
        CsvColumns = @($Context.Defaults.CsvColumns)
    }
}

function Get-DupliViewSetupSnapshot {
    param(
        [Parameter(Mandatory = $true)]
        $Context
    )

    $locations = @(Get-DupliViewSetupSelectedPaths -Context $Context)
    $settings = Get-DupliViewSetupSettings -Context $Context
    $missingLocations = @(
        $locations | Where-Object {
            -not (Get-DupliViewPathAvailability -Path $_).Exists
        }
    )

    $exportState = Test-DupliViewExportFolderState -Path $settings.ExportFolder
    $isDefaultExportFolder = [string]::Equals(
        (ConvertTo-DupliViewComparablePath -Path $settings.ExportFolder),
        (ConvertTo-DupliViewComparablePath -Path $Context.DefaultExportFolder),
        [System.StringComparison]::OrdinalIgnoreCase
    )

    $exportExists = $exportState.Exists
    $exportWritable = $exportState.Writable
    if ($isDefaultExportFolder -and -not $exportState.Exists) {
        # The default Reports folder is created lazily when the scan starts.
        $exportExists = $true
        $exportWritable = $true
    }

    $validation = Test-DupliViewSetup `
        -Locations $locations `
        -ExportFolder $settings.ExportFolder `
        -MissingLocations $missingLocations `
        -ExportFolderExists $exportExists `
        -ExportFolderWritable $exportWritable

    return [pscustomobject] @{
        Locations = $locations
        MissingLocations = $missingLocations
        Settings = $settings
        Validation = $validation
        ExportState = $exportState
        IsDefaultExportFolder = $isDefaultExportFolder
    }
}

function Set-DupliViewSetupValidation {
    param(
        [Parameter(Mandatory = $true)]
        $Context,

        [string] $Message
    )

    if ([string]::IsNullOrWhiteSpace($Message)) {
        $Context.ValidationLabel.Text = ''
        $Context.ValidationLabel.Visible = $false
    }
    else {
        $Context.ValidationLabel.Text = ('Cannot start: {0}' -f $Message)
        $Context.ValidationLabel.Visible = $true
    }

    $Context.Content.PerformLayout()
}

function Set-DupliViewAdvancedExpanded {
    param(
        [Parameter(Mandatory = $true)]
        $Context,

        [bool] $Expanded
    )

    $Context.AdvancedPanel.Visible = $Expanded
    $Context.AdvancedToggleButton.Text = if ($Expanded) { 'Hide ad&vanced scan options' } else { 'Show ad&vanced scan options' }
    $Context.AdvancedCard.PerformLayout()
    $Context.Content.PerformLayout()

    if ($Expanded) {
        $Context.Panel.ScrollControlIntoView($Context.AdvancedCard)
    }
    else {
        $Context.Panel.AutoScrollPosition = New-Object System.Drawing.Point 0, 0
    }
}

function Reset-DupliViewAdvancedOptions {
    param(
        [Parameter(Mandatory = $true)]
        $Context
    )

    $Context.MinimumSizeControl.Value = [decimal] $Context.Defaults.MinimumSizeMB
    $Context.SkipEmptyFilesCheckBox.Checked = [bool] $Context.Defaults.SkipEmptyFiles
    $Context.CreateErrorCsvCheckBox.Checked = [bool] $Context.Defaults.CreateErrorLog
    $Context.IncludeHiddenFilesCheckBox.Checked = [bool] $Context.Defaults.IncludeHiddenFiles
    $Context.IncludeSystemFilesCheckBox.Checked = [bool] $Context.Defaults.IncludeSystemFiles
    $Context.IncludeOfficeLockFilesCheckBox.Checked = [bool] $Context.Defaults.IncludeOfficeLockFiles
    Update-DupliViewSetupView -Context $Context
}

function Show-DupliViewManualPathDialog {
    param(
        [System.Windows.Forms.IWin32Window] $Owner
    )

    $dialog = New-Object System.Windows.Forms.Form
    $dialog.Text = 'Enter a folder or drive path'
    $dialog.StartPosition = 'CenterParent'
    $dialog.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::FixedDialog
    $dialog.MaximizeBox = $false
    $dialog.MinimizeBox = $false
    $dialog.ClientSize = New-DupliViewSize 580 190
    $dialog.Font = $script:DupliViewBaseFont
    $dialog.BackColor = [System.Drawing.SystemColors]::Control

    $layout = New-Object System.Windows.Forms.TableLayoutPanel
    $layout.Dock = 'Fill'
    $layout.Padding = New-DupliViewPadding 16 14 16 14
    $layout.RowCount = 4
    $layout.ColumnCount = 1
    Add-DupliViewRowStyle -Layout $layout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $layout -SizeType ([System.Windows.Forms.SizeType]::Absolute) -Height 30
    Add-DupliViewRowStyle -Layout $layout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $layout -SizeType ([System.Windows.Forms.SizeType]::Percent) -Height 100
    [void] $dialog.Controls.Add($layout)

    $label = New-DupliViewTextLabel -Text 'Folder, drive, or network path'
    $label.Font = New-DupliViewFont -Size $script:DupliViewBaseFont.Size -Style ([System.Drawing.FontStyle]::Bold)
    [void] $layout.Controls.Add($label, 0, 0)

    $pathTextBox = New-Object System.Windows.Forms.TextBox
    $pathTextBox.Dock = 'Fill'
    $pathTextBox.Font = $script:DupliViewBaseFont
    $pathTextBox.AccessibleName = 'Folder, drive, or network path'
    $pathTextBox.Margin = New-DupliViewPadding 0 2 0 4
    [void] $layout.Controls.Add($pathTextBox, 0, 1)

    $help = New-DupliViewTextLabel -Text 'Examples: D:\  or  \\server\shared records  or  C:\Users\Public\Archive' -Muted -Wrap
    [void] $layout.Controls.Add($help, 0, 2)

    $buttonPanel = New-Object System.Windows.Forms.FlowLayoutPanel
    $buttonPanel.Dock = 'Fill'
    $buttonPanel.FlowDirection = 'RightToLeft'
    $buttonPanel.WrapContents = $false
    $buttonPanel.Padding = New-DupliViewPadding 0 10 0 0
    [void] $layout.Controls.Add($buttonPanel, 0, 3)

    $cancelButton = New-DupliViewButton -Text 'Cancel' -Width 88
    $cancelButton.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
    [void] $buttonPanel.Controls.Add($cancelButton)

    $okButton = New-DupliViewButton -Text 'Add location' -Width 120 -Primary
    $okButton.DialogResult = [System.Windows.Forms.DialogResult]::OK
    [void] $buttonPanel.Controls.Add($okButton)

    $dialog.AcceptButton = $okButton
    $dialog.CancelButton = $cancelButton

    $result = $dialog.ShowDialog($Owner)
    $manualPath = $pathTextBox.Text.Trim()
    $dialog.Dispose()

    if ($result -eq [System.Windows.Forms.DialogResult]::OK -and -not [string]::IsNullOrWhiteSpace($manualPath)) {
        return $manualPath
    }

    return $null
}

function Show-DupliViewDrivePickerDialog {
    param(
        [System.Windows.Forms.IWin32Window] $Owner
    )

    $dialog = New-Object System.Windows.Forms.Form
    $dialog.Text = 'Add drives'
    $dialog.StartPosition = 'CenterParent'
    $dialog.FormBorderStyle = [System.Windows.Forms.FormBorderStyle]::Sizable
    $dialog.MinimizeBox = $false
    $dialog.MaximizeBox = $false
    $dialog.ClientSize = New-DupliViewSize 700 430
    $dialog.MinimumSize = New-DupliViewSize 620 360
    $dialog.Font = $script:DupliViewBaseFont
    $dialog.BackColor = [System.Drawing.SystemColors]::Control

    $layout = New-Object System.Windows.Forms.TableLayoutPanel
    $layout.Dock = 'Fill'
    $layout.Padding = New-DupliViewPadding 16 14 16 14
    $layout.ColumnCount = 1
    $layout.RowCount = 5
    Add-DupliViewColumnStyle -Layout $layout -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
    Add-DupliViewRowStyle -Layout $layout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $layout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $layout -SizeType ([System.Windows.Forms.SizeType]::Percent) -Height 100
    Add-DupliViewRowStyle -Layout $layout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $layout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    [void] $dialog.Controls.Add($layout)

    $heading = New-DupliViewHeadingLabel -Text 'Add drives' -Size 14
    [void] $layout.Controls.Add($heading, 0, 0)

    $help = New-DupliViewTextLabel -Text 'Check the drives you want to scan, or highlight one drive, then choose Add selected. DupliView does not start scanning from this window. Network drives show Not checked until they are added.' -Wrap
    $help.Margin = New-DupliViewPadding 0 0 0 8
    [void] $layout.Controls.Add($help, 0, 1)

    $driveList = New-Object System.Windows.Forms.ListView
    $driveList.Dock = 'Fill'
    $driveList.View = [System.Windows.Forms.View]::Details
    $driveList.CheckBoxes = $true
    $driveList.FullRowSelect = $true
    $driveList.HideSelection = $false
    $driveList.ShowItemToolTips = $true
    $driveList.Margin = New-DupliViewPadding 0 0 0 8
    $driveList.AccessibleName = 'Available drives'
    $driveList.AccessibleDescription = 'Check the drives to include, or highlight one drive, then choose Add selected. Network drives show Not checked until they are added.'
    [void] $driveList.Columns.Add('Drive', 70)
    [void] $driveList.Columns.Add('Label', 230)
    [void] $driveList.Columns.Add('Type', 150)
    [void] $driveList.Columns.Add('Status', 140)
    [void] $layout.Controls.Add($driveList, 0, 2)

    $messageLabel = New-DupliViewTextLabel -Text '' -Muted
    $messageLabel.Visible = $false
    $messageLabel.AccessibleName = 'Drive selection message'
    $messageLabel.AccessibleRole = [System.Windows.Forms.AccessibleRole]::Alert
    [void] $layout.Controls.Add($messageLabel, 0, 3)

    $buttonPanel = New-Object System.Windows.Forms.FlowLayoutPanel
    $buttonPanel.Dock = 'Fill'
    $buttonPanel.FlowDirection = 'RightToLeft'
    $buttonPanel.WrapContents = $false
    [void] $layout.Controls.Add($buttonPanel, 0, 4)

    $cancelButton = New-DupliViewButton -Text '&Cancel' -Width 88
    $cancelButton.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
    $cancelButton.TabIndex = 2
    [void] $buttonPanel.Controls.Add($cancelButton)

    $addSelectedButton = New-DupliViewButton -Text '&Add selected' -Width 120 -Primary
    $addSelectedButton.TabIndex = 1
    [void] $buttonPanel.Controls.Add($addSelectedButton)

    $refreshButton = New-DupliViewButton -Text '&Refresh list' -Width 104
    $refreshButton.TabIndex = 0
    [void] $buttonPanel.Controls.Add($refreshButton)

    $dialog.AcceptButton = $addSelectedButton
    $dialog.CancelButton = $cancelButton

    $script:DupliViewDrivePickerState = [pscustomobject] @{
        Dialog = $dialog
        DriveList = $driveList
        MessageLabel = $messageLabel
        Drives = @()
    }

    $refreshAction = {
        $state = $script:DupliViewDrivePickerState
        $checkedPaths = @(
            $state.DriveList.Items |
                Where-Object { $_.Checked } |
                ForEach-Object { [string] $_.Tag.Path }
        )

        $state.Drives = @(Get-DupliViewDriveRecords)
        $state.DriveList.Items.Clear()

        foreach ($drive in $state.Drives) {
            $listItem = New-Object System.Windows.Forms.ListViewItem -ArgumentList $drive.Path
            [void] $listItem.SubItems.Add($drive.Label)
            [void] $listItem.SubItems.Add($drive.TypeLabel)
            [void] $listItem.SubItems.Add($drive.Status)
            $listItem.Tag = $drive
            $listItem.ToolTipText = ('{0} {1}' -f $drive.Path, $drive.Label).Trim()
            $listItem.Checked = ($checkedPaths -contains $drive.Path)
            [void] $state.DriveList.Items.Add($listItem)
        }

        $state.DriveList.PerformLayout()
        $state.DriveList.Focus()
    }

    $refreshButton.Add_Click($refreshAction)
    & $refreshAction

    $addSelectedButton.Add_Click({
        $state = $script:DupliViewDrivePickerState
        $selectedPaths = @(
            $state.DriveList.Items |
                Where-Object { $_.Checked } |
                ForEach-Object { [string] $_.Tag.Path }
        )

        if ($selectedPaths.Count -eq 0 -and $state.DriveList.SelectedItems.Count -gt 0) {
            $selectedPaths = @(
                $state.DriveList.SelectedItems |
                    ForEach-Object { [string] $_.Tag.Path }
            )
        }

        if ($selectedPaths.Count -eq 0) {
            $state.MessageLabel.Text = 'Check or highlight at least one drive.'
            $state.MessageLabel.Visible = $true
            return
        }

        $state.Dialog.Tag = $selectedPaths
        $state.Dialog.DialogResult = [System.Windows.Forms.DialogResult]::OK
    })

    $result = $dialog.ShowDialog($Owner)
    $selected = @()
    if ($result -eq [System.Windows.Forms.DialogResult]::OK) {
        $selected = @($dialog.Tag)
    }

    $dialog.Dispose()
    $script:DupliViewDrivePickerState = $null
    return $selected
}
