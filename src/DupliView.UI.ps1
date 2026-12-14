# DupliView window shell: state switching, worker lifecycle, actions,
# and the only place where WinForms event handlers are connected.

function Get-DupliViewClampedWindowSize {
    param(
        [int] $Width,
        [int] $Height,
        [int] $WorkAreaWidth,
        [int] $WorkAreaHeight
    )

    return [pscustomobject] @{
        Width = [Math]::Min($Width, $WorkAreaWidth)
        Height = [Math]::Min($Height, $WorkAreaHeight)
    }
}

function Get-DupliViewCloseAction {
    param(
        [bool] $IsRunning,
        [bool] $CloseWhenStopped = $false,
        [bool] $CancelRequested = $false,
        [ValidateSet('None', 'Yes', 'No')]
        [string] $Choice = 'None'
    )

    if (-not $IsRunning) {
        if ($Choice -eq 'No') {
            return 'CancelClose'
        }

        return 'Allow'
    }

    if ($CloseWhenStopped) {
        return 'Defer'
    }

    if ($CancelRequested) {
        return 'WaitForStop'
    }

    if ($Choice -eq 'Yes') {
        return 'StopAndClose'
    }

    if ($Choice -eq 'No') {
        return 'CancelClose'
    }

    return 'Ask'
}

function Show-DupliViewMainWindow {
    param(
        [Parameter(Mandatory = $true)]
        $Configuration
    )

    $form = New-Object System.Windows.Forms.Form
    $form.Text = 'DupliView'
    $form.StartPosition = [System.Windows.Forms.FormStartPosition]::CenterScreen
    $form.ClientSize = New-DupliViewSize 1120 760
    $form.MinimumSize = New-DupliViewSize 900 560
    $form.Font = $script:DupliViewBaseFont
    $form.BackColor = [System.Drawing.SystemColors]::Control
    $form.AutoScaleMode = [System.Windows.Forms.AutoScaleMode]::Dpi
    $form.AutoScaleDimensions = New-DupliViewSize 96 96
    $form.AccessibleName = 'DupliView duplicate file finder'

    # Keep the opening window inside the usable desktop. Small laptops and
    # scaled displays can have a work area shorter than the preferred size.
    $form.Add_Load({
        param($sender, $loadEvent)

        $workingArea = [System.Windows.Forms.Screen]::FromControl($sender).WorkingArea
        $target = Get-DupliViewClampedWindowSize `
            -Width $sender.Width `
            -Height $sender.Height `
            -WorkAreaWidth $workingArea.Width `
            -WorkAreaHeight $workingArea.Height
        if ($target.Width -ne $sender.Width -or $target.Height -ne $sender.Height) {
            $sender.Size = New-Object System.Drawing.Size -ArgumentList $target.Width, $target.Height
        }
    })

    $mainLayout = New-Object System.Windows.Forms.TableLayoutPanel
    $mainLayout.Dock = 'Fill'
    $mainLayout.ColumnCount = 1
    $mainLayout.RowCount = 2
    $mainLayout.Padding = New-DupliViewPadding 18 12 18 12
    Add-DupliViewColumnStyle -Layout $mainLayout -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
    Add-DupliViewRowStyle -Layout $mainLayout -SizeType ([System.Windows.Forms.SizeType]::Percent) -Height 100
    Add-DupliViewRowStyle -Layout $mainLayout -SizeType ([System.Windows.Forms.SizeType]::Absolute) -Height 54
    [void] $form.Controls.Add($mainLayout)

    $contentHost = New-Object System.Windows.Forms.Panel
    $contentHost.Dock = 'Fill'
    [void] $mainLayout.Controls.Add($contentHost, 0, 0)

    $footer = New-Object System.Windows.Forms.TableLayoutPanel
    $footer.Dock = 'Fill'
    $footer.ColumnCount = 2
    $footer.RowCount = 1
    Add-DupliViewColumnStyle -Layout $footer -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
    Add-DupliViewColumnStyle -Layout $footer -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $footer -SizeType ([System.Windows.Forms.SizeType]::Percent) -Height 100
    $footer.Margin = New-DupliViewPadding 0 8 0 0
    [void] $mainLayout.Controls.Add($footer, 0, 1)

    $footerStatusLabel = New-Object System.Windows.Forms.Label
    $footerStatusLabel.Text = 'Start stays disabled until a location is selected and the report folder is writable.'
    $footerStatusLabel.Dock = 'Fill'
    $footerStatusLabel.AutoEllipsis = $true
    $footerStatusLabel.TextAlign = [System.Drawing.ContentAlignment]::MiddleLeft
    $footerStatusLabel.ForeColor = [System.Drawing.SystemColors]::GrayText
    $footerStatusLabel.Margin = New-DupliViewPadding 0 0 12 0
    [void] $footer.Controls.Add($footerStatusLabel, 0, 0)

    $footerActions = New-Object System.Windows.Forms.FlowLayoutPanel
    $footerActions.Dock = 'Fill'
    $footerActions.FlowDirection = [System.Windows.Forms.FlowDirection]::RightToLeft
    $footerActions.WrapContents = $false
    $footerActions.AutoSize = $true
    [void] $footer.Controls.Add($footerActions, 1, 0)

    $startScanButton = New-DupliViewButton -Text '&Start scan' -Width 124 -Primary
    $cancelScanButton = New-DupliViewButton -Text '&Stop scan' -Width 120
    $openCsvButton = New-DupliViewButton -Text '&Open CSV' -Width 104 -Primary
    $newScanButton = New-DupliViewButton -Text '&New scan' -Width 100
    $moreActionsButton = New-DupliViewButton -Text '&More actions' -Width 124

    $moreActionsMenu = New-Object System.Windows.Forms.ContextMenuStrip
    $moreActionsMenu.Font = $script:DupliViewBaseFont
    $moreActionsMenu.ShowImageMargin = $false

    $showReportFolderMenuItem = New-Object System.Windows.Forms.ToolStripMenuItem
    $showReportFolderMenuItem.Text = 'Show &report folder'
    [void] $moreActionsMenu.Items.Add($showReportFolderMenuItem)

    $copyReportPathMenuItem = New-Object System.Windows.Forms.ToolStripMenuItem
    $copyReportPathMenuItem.Text = 'Copy report &path'
    [void] $moreActionsMenu.Items.Add($copyReportPathMenuItem)

    [void] $moreActionsMenu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator))

    $helpMenuItem = New-Object System.Windows.Forms.ToolStripMenuItem
    $helpMenuItem.Text = '&Help'
    [void] $moreActionsMenu.Items.Add($helpMenuItem)

    [void] $moreActionsMenu.Items.Add((New-Object System.Windows.Forms.ToolStripSeparator))

    $closeMenuItem = New-Object System.Windows.Forms.ToolStripMenuItem
    $closeMenuItem.Text = '&Close'
    [void] $moreActionsMenu.Items.Add($closeMenuItem)

    # The footer flows right-to-left. Assign tab indexes in visual
    # left-to-right order so keyboard order matches what the user sees.
    $moreActionsButton.TabIndex = 0
    $startScanButton.TabIndex = 1
    $cancelScanButton.TabIndex = 1
    $newScanButton.TabIndex = 1
    $openCsvButton.TabIndex = 2

    foreach ($button in @($openCsvButton, $newScanButton, $cancelScanButton, $startScanButton, $moreActionsButton)) {
        $button.Margin = New-DupliViewPadding 8 8 0 8
        [void] $footerActions.Controls.Add($button)
    }

    $moreActionsButton.AccessibleName = 'More actions'
    $moreActionsButton.AccessibleDescription = 'Shows report actions, help, and close.'

    # Escape is handled by dialogs and by the running-scan confirmation.
    # The main window must not close on Escape: users press it to dismiss
    # dropdowns and edits, and losing setup or results would be surprising.
    $form.KeyPreview = $false

    $defaults = $Configuration.Defaults
    if (-not $defaults) {
        $defaults = New-DupliViewDefaultSettings `
            -DefaultExportFolder $Configuration.DefaultExportFolder `
            -HashAlgorithm $Configuration.HashAlgorithm `
            -CsvColumns $Configuration.CsvColumns
    }

    $setupView = New-DupliViewSetupView `
        -Defaults $defaults `
        -DefaultExportFolder $Configuration.DefaultExportFolder

    $runningView = New-DupliViewRunningView
    $resultsView = New-DupliViewResultsView

    foreach ($viewPanel in @($setupView.Panel, $runningView.Panel, $resultsView.Panel)) {
        $viewPanel.Visible = $false
        [void] $contentHost.Controls.Add($viewPanel)
    }

    $scanProgressTimer = New-Object System.Windows.Forms.Timer
    $scanProgressTimer.Interval = 150

    $script:DupliViewShell = [pscustomobject] @{
        Form = $form
        Configuration = $Configuration
        Setup = $setupView
        Running = $runningView
        Results = $resultsView
        ContentHost = $contentHost
        FooterStatusLabel = $footerStatusLabel
        StartScanButton = $startScanButton
        CancelScanButton = $cancelScanButton
        OpenCsvButton = $openCsvButton
        NewScanButton = $newScanButton
        MoreActionsButton = $moreActionsButton
        MoreActionsMenu = $moreActionsMenu
        ShowReportFolderMenuItem = $showReportFolderMenuItem
        CopyReportPathMenuItem = $copyReportPathMenuItem
        HelpMenuItem = $helpMenuItem
        CloseMenuItem = $closeMenuItem
        Timer = $scanProgressTimer
        View = 'Setup'
        IsRunning = $false
        CancelRequested = $false
        CloseWhenStopped = $false
        Operation = $null
        Stopwatch = $null
        StartedAt = $null
        RequestedLocations = @()
        Settings = $null
        LastElapsedSecond = -1
        FinalReportPath = $null
        FinalErrorReportPath = $null
        StartEnabled = $false
    }
    $script:DupliViewResultsState = $null

    Set-DupliViewShellView -View 'Setup'

    $setupView.AddDrivesButton.Add_Click({
        try {
            $shell = $script:DupliViewShell
            $shell.Setup.Drives = @(Get-DupliViewDriveRecords)
            $selectedPaths = @(Show-DupliViewDrivePickerDialog -Owner $shell.Form)

            foreach ($path in $selectedPaths) {
                Add-DupliViewShellSetupLocation -Path $path
            }

            $shell.Setup.LocationsListView.Focus()
        }
        catch {
            Show-DupliViewShellActionError -Message ('The drive list could not be read: {0}' -f $_.Exception.Message)
        }
    })

    $setupView.AddFoldersButton.Add_Click({
        try {
            $shell = $script:DupliViewShell
            $folderDialog = New-Object System.Windows.Forms.FolderBrowserDialog
            $folderDialog.Description = 'Choose a folder or drive to compare'
            $folderDialog.ShowNewFolderButton = $false

            $existingPath = @(Get-DupliViewSetupSelectedPaths -Context $shell.Setup) | Select-Object -First 1
            if ($existingPath -and (Test-Path -LiteralPath $existingPath -PathType Container)) {
                $folderDialog.SelectedPath = [string] $existingPath
            }

            if ($folderDialog.ShowDialog($shell.Form) -eq [System.Windows.Forms.DialogResult]::OK) {
                Add-DupliViewShellSetupLocation -Path $folderDialog.SelectedPath
            }

            $folderDialog.Dispose()
            $shell.Setup.LocationsListView.Focus()
        }
        catch {
            Show-DupliViewShellActionError -Message ('The folder could not be added: {0}' -f $_.Exception.Message)
        }
    })

    $setupView.EnterPathButton.Add_Click({
        try {
            $shell = $script:DupliViewShell
            $manualPath = Show-DupliViewManualPathDialog -Owner $shell.Form

            if (-not [string]::IsNullOrWhiteSpace($manualPath)) {
                Add-DupliViewShellSetupLocation -Path $manualPath
            }

            $shell.Setup.LocationsListView.Focus()
        }
        catch {
            Show-DupliViewShellActionError -Message ('The path could not be added: {0}' -f $_.Exception.Message)
        }
    })

    $setupView.RemoveSelectedButton.Add_Click({
        $shell = $script:DupliViewShell
        Remove-DupliViewSetupSelectedLocations -Context $shell.Setup
        Set-DupliViewSetupValidation -Context $shell.Setup -Message ''
        Update-DupliViewShellStartState
        $shell.Setup.LocationsListView.Focus()
    })

    $setupView.ClearAllButton.Add_Click({
        $shell = $script:DupliViewShell
        Clear-DupliViewSetupLocations -Context $shell.Setup
        Set-DupliViewSetupValidation -Context $shell.Setup -Message ''
        Update-DupliViewShellStartState
        $shell.Setup.AddDrivesButton.Focus()
    })

    $setupView.BrowseExportButton.Add_Click({
        try {
            $shell = $script:DupliViewShell
            $folderDialog = New-Object System.Windows.Forms.FolderBrowserDialog
            $folderDialog.Description = 'Choose where DupliView saves CSV reports'
            $folderDialog.ShowNewFolderButton = $true
            $currentFolder = $shell.Setup.ExportFolderTextBox.Text

            if (Test-Path -LiteralPath $currentFolder -PathType Container) {
                $folderDialog.SelectedPath = $currentFolder
            }

            if ($folderDialog.ShowDialog($shell.Form) -eq [System.Windows.Forms.DialogResult]::OK) {
                $shell.Setup.ExportFolderTextBox.Text = $folderDialog.SelectedPath
                Set-DupliViewSetupValidation -Context $shell.Setup -Message ''
                Update-DupliViewShellStartState
            }

            $folderDialog.Dispose()
            $shell.Setup.BrowseExportButton.Focus()
        }
        catch {
            Show-DupliViewShellActionError -Message ('The report folder could not be chosen: {0}' -f $_.Exception.Message)
        }
    })

    $setupView.CopyExportButton.Add_Click({
        $shell = $script:DupliViewShell
        try {
            Copy-DupliViewTextToClipboard -Text $shell.Setup.ExportFolderTextBox.Text
            Set-DupliViewShellStatus -Text 'Report folder path copied.'
        }
        catch {
            Show-DupliViewShellActionError -Message ('The path could not be copied: {0}' -f $_.Exception.Message)
        }
    })

    $setupView.AdvancedToggleButton.Add_Click({
        $shell = $script:DupliViewShell
        Set-DupliViewAdvancedExpanded -Context $shell.Setup -Expanded (-not $shell.Setup.AdvancedPanel.Visible)
    })

    $setupView.ResetAdvancedButton.Add_Click({
        $shell = $script:DupliViewShell
        Reset-DupliViewAdvancedOptions -Context $shell.Setup
        Set-DupliViewSetupValidation -Context $shell.Setup -Message ''
        Update-DupliViewShellStartState
    })

    foreach ($optionControl in @(
        $setupView.SkipEmptyFilesCheckBox,
        $setupView.CreateErrorCsvCheckBox,
        $setupView.IncludeHiddenFilesCheckBox,
        $setupView.IncludeSystemFilesCheckBox,
        $setupView.IncludeOfficeLockFilesCheckBox,
        $setupView.MinimumSizeControl
    )) {
        if ($optionControl -is [System.Windows.Forms.NumericUpDown]) {
            $optionControl.Add_ValueChanged({
                $shell = $script:DupliViewShell
                Update-DupliViewSetupView -Context $shell.Setup
            })
        }
        else {
            $optionControl.Add_CheckedChanged({
                $shell = $script:DupliViewShell
                Update-DupliViewSetupView -Context $shell.Setup
            })
        }
    }

    $startScanButton.Add_Click({
        Start-DupliViewShellScan
    })

    $cancelScanButton.Add_Click({
        Request-DupliViewShellCancel
    })

    $openCsvButton.Add_Click({
        Invoke-DupliViewOpenCsvReport
    })

    $newScanButton.Add_Click({
        Reset-DupliViewShellForNewScan
    })

    $runningView.DetailsToggleButton.Add_Click({
        $running = $script:DupliViewShell.Running
        Set-DupliViewRunningDetailsExpanded -Context $running -Expanded (-not $running.DetailsExpanded)
    })

    $moreActionsButton.Add_Click({
        $shell = $script:DupliViewShell
        $shell.MoreActionsMenu.Show(
            $shell.MoreActionsButton,
            (New-Object System.Drawing.Point(0, $shell.MoreActionsButton.Height))
        )
    })

    $showReportFolderMenuItem.Add_Click({
        Invoke-DupliViewShowReportFolder
    })

    $copyReportPathMenuItem.Add_Click({
        Invoke-DupliViewCopyReportPath
    })

    $helpMenuItem.Add_Click({
        Invoke-DupliViewShellHelp
    })

    $closeMenuItem.Add_Click({
        Invoke-DupliViewShellClose
    })

    $resultsView.BannerActionButton.Add_Click({
        $view = $script:DupliViewShell.Results
        $view.Tabs.SelectedIndex = 2
        $view.Tabs.Focus()
    })

    $resultsView.SearchTextBox.Add_TextChanged({
        if ($script:DupliViewResultsState) {
            Update-DupliViewResultsFilter -State $script:DupliViewResultsState
        }
    })

    $resultsView.DriveFilterComboBox.Add_SelectedIndexChanged({
        if ($script:DupliViewResultsState) {
            Update-DupliViewResultsFilter -State $script:DupliViewResultsState
        }
    })

    $resultsView.SortComboBox.Add_SelectedIndexChanged({
        if ($script:DupliViewResultsState) {
            Update-DupliViewResultsFilter -State $script:DupliViewResultsState
        }
    })

    $resultsView.ClearFiltersButton.Add_Click({
        $view = $script:DupliViewShell.Results
        if ($script:DupliViewResultsState) {
            $view.SearchTextBox.Text = ''
            $view.DriveFilterComboBox.SelectedIndex = 0
            $view.SortComboBox.SelectedIndex = 0
            Update-DupliViewResultsFilter -State $script:DupliViewResultsState
            $view.SearchTextBox.Focus()
        }
    })

    $resultsView.GroupsGrid.Add_CellValueNeeded({
        param($sender, $cellEvent)

        $state = $script:DupliViewResultsState
        if (-not $state) {
            $cellEvent.Value = ''
            return
        }

        $cellEvent.Value = Get-DupliViewGroupCellText -State $state -RowIndex $cellEvent.RowIndex -ColumnIndex $cellEvent.ColumnIndex
    })

    $resultsView.GroupsGrid.Add_SelectionChanged({
        $state = $script:DupliViewResultsState
        if (-not $state) {
            return
        }

        $view = $script:DupliViewShell.Results
        $rowIndex = -1
        if ($view.GroupsGrid.CurrentCell) {
            $rowIndex = $view.GroupsGrid.CurrentCell.RowIndex
        }

        Select-DupliViewGroupAtRow -State $state -RowIndex $rowIndex
    })

    $resultsView.PathsListView.Add_SelectedIndexChanged({
        $state = $script:DupliViewResultsState
        if (-not $state) {
            return
        }

        $view = $script:DupliViewShell.Results
        if ($view.PathsListView.SelectedItems.Count -gt 0) {
            $state.SelectedPath = $view.PathsListView.SelectedItems[0].Tag
            $view.ShowFolderButton.Enabled = $true
            Set-DupliViewSelectedPathPreview -Context $view -PathRecord $state.SelectedPath
        }
        else {
            $state.SelectedPath = $null
            $view.ShowFolderButton.Enabled = $false
            Set-DupliViewSelectedPathPreview -Context $view -PathRecord $null
        }
    })

    $resultsView.PathsListView.Add_DoubleClick({
        $state = $script:DupliViewResultsState
        if (-not $state -or -not $state.SelectedPath) {
            return
        }

        try {
            Show-DupliViewPathInExplorer -Path ([string] $state.SelectedPath.FullPath) -Select
        }
        catch {
            Show-DupliViewShellActionError -Message $_.Exception.Message
        }
    })

    $resultsView.CopyPathsButton.Add_Click({
        $state = $script:DupliViewResultsState
        if (-not $state -or -not $state.SelectedGroup) {
            return
        }

        try {
            Copy-DupliViewTextToClipboard -Text (($state.SelectedGroup.Paths) -join [Environment]::NewLine)
            Set-DupliViewShellStatus -Text ('Copied {0:N0} matching paths.' -f $state.SelectedGroup.CopyCount)
        }
        catch {
            Show-DupliViewShellActionError -Message ('The paths could not be copied: {0}' -f $_.Exception.Message)
        }
    })

    $resultsView.ShowFolderButton.Add_Click({
        $state = $script:DupliViewResultsState
        if (-not $state -or -not $state.SelectedPath) {
            return
        }

        try {
            Show-DupliViewPathInExplorer -Path ([string] $state.SelectedPath.FullPath) -Select
        }
        catch {
            Show-DupliViewShellActionError -Message $_.Exception.Message
        }
    })

    $resultsView.LocationGroupByComboBox.Add_SelectedIndexChanged({
        if ($script:DupliViewResultsState) {
            Update-DupliViewLocationSummaries -State $script:DupliViewResultsState
            $script:DupliViewShell.Results.LocationDrillButton.Enabled = $false
        }
    })

    $resultsView.LocationGrid.Add_CellValueNeeded({
        param($sender, $cellEvent)

        $state = $script:DupliViewResultsState
        if (-not $state) {
            $cellEvent.Value = ''
            return
        }

        $cellEvent.Value = Get-DupliViewLocationCellText -State $state -RowIndex $cellEvent.RowIndex -ColumnIndex $cellEvent.ColumnIndex
    })

    $resultsView.LocationGrid.Add_SelectionChanged({
        $view = $script:DupliViewShell.Results
        $view.LocationDrillButton.Enabled = ($view.LocationGrid.CurrentCell -ne $null)
    })

    $resultsView.LocationDrillButton.Add_Click({
        $state = $script:DupliViewResultsState
        $view = $script:DupliViewShell.Results
        if (-not $state -or -not $view.LocationGrid.CurrentCell) {
            return
        }

        $rowIndex = $view.LocationGrid.CurrentCell.RowIndex
        if ($rowIndex -lt 0 -or $rowIndex -ge $state.LocationSummaries.Count) {
            return
        }

        $summary = $state.LocationSummaries[$rowIndex]
        $view.Tabs.SelectedIndex = 0

        if ($view.LocationGroupByComboBox.SelectedIndex -eq 0) {
            $state.FolderFilter = ''
            $view.SearchTextBox.Text = ''
            $index = $view.DriveFilterComboBox.Items.IndexOf($summary.Location)
            if ($index -ge 0) {
                $view.DriveFilterComboBox.SelectedIndex = $index
            }
        }
        else {
            $view.DriveFilterComboBox.SelectedIndex = 0
            $state.FolderFilter = [string] $summary.Location
            $view.SearchTextBox.Text = [string] $summary.Location
        }

        Update-DupliViewResultsFilter -State $state
        $view.GroupsGrid.Focus()
    })

    $scanProgressTimer.Add_Tick({
        $shell = $script:DupliViewShell

        if ($shell.View -ne 'Running') {
            $shell.Timer.Stop()
            return
        }

        if ($shell.Stopwatch) {
            $elapsedSecond = [int64] [math]::Floor($shell.Stopwatch.Elapsed.TotalSeconds)
            if ($elapsedSecond -ne $shell.LastElapsedSecond) {
                $shell.LastElapsedSecond = $elapsedSecond
                Update-DupliViewRunningElapsed -Context $shell.Running -Elapsed $shell.Stopwatch.Elapsed
            }
        }

        if ($shell.CancelRequested) {
            if ($shell.Operation -and $shell.Operation.AsyncResult.IsCompleted) {
                $cancelData = Get-DupliViewCancelledRunData -ScanOperation $shell.Operation
                $shell.Operation = $null
                $shell.IsRunning = $false
                $shell.Timer.Stop()
                if ($shell.Stopwatch) {
                    $shell.Stopwatch.Stop()
                }

                if ($shell.CloseWhenStopped) {
                    $shell.Form.Close()
                    return
                }

                Show-DupliViewShellCancelledResults `
                    -ScanResult $cancelData.ScanResult `
                    -ReportPath $cancelData.ReportPath `
                    -ErrorReportPath $cancelData.ErrorReportPath
            }

            return
        }

        try {
            $scanUpdate = Read-DupliViewAsyncScanUpdate -ScanOperation $shell.Operation
        }
        catch {
            $shell.Timer.Stop()
            $shell.IsRunning = $false
            $shell.Operation = $null
            if ($shell.Stopwatch) {
                $shell.Stopwatch.Stop()
            }

            Show-DupliViewShellFailedResults -Message $_.Exception.Message -ScanResult $null -ReportPath $null
            return
        }

        foreach ($message in @($scanUpdate.Messages)) {
            Set-DupliViewLogMessage -LogTextBox $shell.Running.LogTextBox -Message $message
            Update-DupliViewLiveStatusFromMessage -Context $shell.Running -Message $message
        }

        foreach ($progressEvent in @($scanUpdate.Events)) {
            Update-DupliViewRunningEvent -Context $shell.Running -Event $progressEvent
        }

        if ($scanUpdate.IsCompleted) {
            Complete-DupliViewShellRun -Update $scanUpdate
        }
    })

    $form.Add_Shown({
        Update-DupliViewShellStartState
        $script:DupliViewShell.Setup.AddDrivesButton.Focus()
    })

    $form.Add_FormClosing({
        param($sender, $formEvent)

        $shell = $script:DupliViewShell
        $action = Get-DupliViewCloseAction `
            -IsRunning ([bool] $shell.IsRunning) `
            -CloseWhenStopped ([bool] $shell.CloseWhenStopped) `
            -CancelRequested ([bool] $shell.CancelRequested)

        if ($action -eq 'Ask') {
            $choice = [System.Windows.Forms.MessageBox]::Show(
                $shell.Form,
                'A scan is running. Stop it and close DupliView?',
                'DupliView',
                [System.Windows.Forms.MessageBoxButtons]::YesNo,
                [System.Windows.Forms.MessageBoxIcon]::Question,
                [System.Windows.Forms.MessageBoxDefaultButton]::Button2
            )

            $choiceText = if ($choice -eq [System.Windows.Forms.DialogResult]::Yes) { 'Yes' } else { 'No' }
            $action = Get-DupliViewCloseAction `
                -IsRunning ([bool] $shell.IsRunning) `
                -CloseWhenStopped ([bool] $shell.CloseWhenStopped) `
                -CancelRequested ([bool] $shell.CancelRequested) `
                -Choice $choiceText
        }

        switch ($action) {
            'Allow' {
                return
            }
            'Defer' {
                $formEvent.Cancel = $true
                return
            }
            'WaitForStop' {
                $shell.CloseWhenStopped = $true
                $formEvent.Cancel = $true
                Set-DupliViewShellStatus -Text 'Stopping the scan before closing...'
                return
            }
            'StopAndClose' {
                $shell.CloseWhenStopped = $true
                $formEvent.Cancel = $true
                Request-DupliViewShellCancel
                return
            }
            default {
                $formEvent.Cancel = $true
            }
        }
    })

    $form.Add_FormClosed({
        $shell = $script:DupliViewShell
        $shell.Timer.Stop()
        $shell.Timer.Dispose()

        if ($shell.Operation) {
            Stop-DupliViewAsyncScan -ScanOperation $shell.Operation
            $shell.Operation = $null
        }
    })

    [void] $form.ShowDialog()
    $form.Dispose()
    $script:DupliViewShell = $null
    $script:DupliViewResultsState = $null
}

function Set-DupliViewShellView {
    param(
        [Parameter(Mandatory = $true)]
        [ValidateSet('Setup', 'Running', 'Results')]
        [string] $View
    )

    $shell = $script:DupliViewShell
    $shell.View = $View
    $shell.Setup.Panel.Visible = ($View -eq 'Setup')
    $shell.Running.Panel.Visible = ($View -eq 'Running')
    $shell.Results.Panel.Visible = ($View -eq 'Results')

    # The window title already names the product. Each view carries its own
    # page heading, so the shell has no separate wordmark or tagline.

    $shell.StartScanButton.Visible = ($View -eq 'Setup')
    $shell.CancelScanButton.Visible = ($View -eq 'Running')
    $shell.OpenCsvButton.Visible = ($View -eq 'Results')
    $shell.NewScanButton.Visible = ($View -eq 'Results')
    $shell.MoreActionsButton.Visible = $true

    $reportCommandsEnabled = $false
    if ($View -eq 'Results') {
        $state = $script:DupliViewResultsState
        $reportCommandsEnabled = [bool] ($state -and -not [string]::IsNullOrWhiteSpace($state.ReportPath))
    }

    $shell.ShowReportFolderMenuItem.Enabled = $reportCommandsEnabled
    $shell.CopyReportPathMenuItem.Enabled = $reportCommandsEnabled
    $shell.HelpMenuItem.Enabled = $true
    $shell.CloseMenuItem.Enabled = $true

    switch ($View) {
        'Setup' {
            Update-DupliViewShellStartState
        }
        'Running' {
            $shell.CancelScanButton.Enabled = $true
            Set-DupliViewShellStatus -Text 'A scan is running. Files are only read. Closing the window asks before stopping it.'
        }
        'Results' {
            $state = $script:DupliViewResultsState
            $hasReport = ($state -and -not [string]::IsNullOrWhiteSpace($state.ReportPath))
            $shell.OpenCsvButton.Enabled = $hasReport

            if ($hasReport) {
                Set-DupliViewShellStatus -Text 'Report ready. Share report paths only with authorized people.'
            }
            else {
                Set-DupliViewShellStatus -Text 'No report was created. Files were not changed.'
            }
        }
    }

    $shell.ContentHost.PerformLayout()
    if ($View -eq 'Results') {
        $shell.Results.Panel.PerformLayout()
        Update-DupliViewResultsLayout -Context $shell.Results
    }
}

function Set-DupliViewShellStatus {
    param(
        [string] $Text
    )

    if ($script:DupliViewShell) {
        $script:DupliViewShell.FooterStatusLabel.Text = $Text
    }
}

function Invoke-DupliViewShellClose {
    if ($script:DupliViewShell) {
        $script:DupliViewShell.Form.Close()
    }
}

function Invoke-DupliViewShellHelp {
    try {
        Show-DupliViewHelpDialog -Owner $script:DupliViewShell.Form
    }
    catch {
        Show-DupliViewShellActionError -Message ('Help could not be opened: {0}' -f $_.Exception.Message)
    }
}

function Invoke-DupliViewOpenCsvReport {
    $state = $script:DupliViewResultsState
    if (-not $state -or [string]::IsNullOrWhiteSpace($state.ReportPath)) {
        return
    }

    try {
        Open-DupliViewReportFile -Path $state.ReportPath
    }
    catch {
        Show-DupliViewShellActionError -Message $_.Exception.Message
    }
}

function Invoke-DupliViewShowReportFolder {
    $state = $script:DupliViewResultsState
    if (-not $state -or [string]::IsNullOrWhiteSpace($state.ReportPath)) {
        return
    }

    try {
        Show-DupliViewPathInExplorer -Path $state.ReportPath -Select
    }
    catch {
        Show-DupliViewShellActionError -Message $_.Exception.Message
    }
}

function Invoke-DupliViewCopyReportPath {
    $state = $script:DupliViewResultsState
    if (-not $state -or [string]::IsNullOrWhiteSpace($state.ReportPath)) {
        return
    }

    try {
        Copy-DupliViewTextToClipboard -Text $state.ReportPath
        Set-DupliViewShellStatus -Text 'Report path copied.'
    }
    catch {
        Show-DupliViewShellActionError -Message ('The path could not be copied: {0}' -f $_.Exception.Message)
    }
}

function Show-DupliViewShellActionError {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Message
    )

    $shell = $script:DupliViewShell
    if ($shell) {
        [void] [System.Windows.Forms.MessageBox]::Show(
            $shell.Form,
            $Message,
            'DupliView',
            [System.Windows.Forms.MessageBoxButtons]::OK,
            [System.Windows.Forms.MessageBoxIcon]::Warning
        )
    }
}

function Update-DupliViewShellStartState {
    $shell = $script:DupliViewShell
    if (-not $shell) {
        return
    }

    $snapshot = Get-DupliViewSetupSnapshot -Context $shell.Setup
    $shell.StartEnabled = [bool] $snapshot.Validation.CanStart
    $shell.StartScanButton.Enabled = $shell.StartEnabled
    $startReason = ''

    if ($snapshot.Locations.Count -eq 0) {
        Set-DupliViewSetupValidation -Context $shell.Setup -Message ''
        Set-DupliViewShellStatus -Text 'Start stays disabled until a location is selected and the report folder is writable.'
        $startReason = 'Select at least one location and choose a writable report folder.'
    }
    elseif (-not $snapshot.Validation.CanStart) {
        Set-DupliViewSetupValidation -Context $shell.Setup -Message $snapshot.Validation.Errors[0]
        Set-DupliViewShellStatus -Text 'Start is disabled. Fix the problem shown above, then try again.'
        $startReason = [string] $snapshot.Validation.Errors[0]
    }
    else {
        Set-DupliViewSetupValidation -Context $shell.Setup -Message ''
        $locationWord = if ($snapshot.Locations.Count -eq 1) { 'location' } else { 'locations' }
        Set-DupliViewShellStatus -Text ('Ready to scan {0:N0} {1}. Existing files are never changed.' -f $snapshot.Locations.Count, $locationWord)
    }

    $shell.StartScanButton.AccessibleDescription = $startReason
}

function Add-DupliViewShellSetupLocation {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Path
    )

    $shell = $script:DupliViewShell

    try {
        $addResult = Add-DupliViewSetupLocation -Context $shell.Setup -Path $Path

        # Refresh generic validation first so a user-triggered message set
        # below is not cleared by the state refresh.
        Update-DupliViewShellStartState

        if ($addResult.Added) {
            Set-DupliViewSetupValidation -Context $shell.Setup -Message ''
        }
        elseif ($addResult.Reason -eq 'already selected') {
            $shell.Setup.ValidationLabel.Text = 'That location is already selected.'
            $shell.Setup.ValidationLabel.Visible = $true
            $shell.Setup.Content.PerformLayout()
        }
    }
    catch {
        Update-DupliViewShellStartState
        $shell.Setup.ValidationLabel.Text = ('That location could not be added: {0} Check that the drive or folder is available, then try again.' -f $_.Exception.Message)
        $shell.Setup.ValidationLabel.Visible = $true
        $shell.Setup.Content.PerformLayout()
    }
}

function Start-DupliViewShellScan {
    $shell = $script:DupliViewShell
    if (-not $shell -or $shell.IsRunning) {
        return
    }

    $snapshot = Get-DupliViewSetupSnapshot -Context $shell.Setup
    if (-not $snapshot.Validation.CanStart) {
        Set-DupliViewSetupValidation -Context $shell.Setup -Message $snapshot.Validation.Errors[0]

        if ($snapshot.Locations.Count -eq 0) {
            $shell.Setup.AddDrivesButton.Focus()
        }
        elseif ($snapshot.MissingLocations.Count -gt 0) {
            $shell.Setup.LocationsListView.Focus()
        }
        else {
            $shell.Setup.BrowseExportButton.Focus()
        }

        return
    }

    $exportFolder = $snapshot.Settings.ExportFolder
    try {
        $exportFolder = Ensure-DupliViewExportFolder -ExportFolder $exportFolder -DefaultExportFolder $shell.Configuration.DefaultExportFolder
    }
    catch {
        Set-DupliViewSetupValidation -Context $shell.Setup -Message $_.Exception.Message
        $shell.Setup.BrowseExportButton.Focus()
        return
    }

    $snapshot.Settings.ExportFolder = $exportFolder
    $scanArguments = New-DupliViewScanArguments -ScanLocations $snapshot.Locations -Settings $snapshot.Settings

    $shell.RequestedLocations = @($snapshot.Locations)
    $shell.Settings = $snapshot.Settings
    $shell.Operation = $null
    $shell.CancelRequested = $false
    $shell.CloseWhenStopped = $false
    $shell.IsRunning = $true
    $shell.LastElapsedSecond = -1
    $shell.StartedAt = Get-Date
    $shell.Stopwatch = [System.Diagnostics.Stopwatch]::StartNew()

    Reset-DupliViewRunningView -Context $shell.Running -LocationCount $shell.RequestedLocations.Count
    Set-DupliViewShellView -View 'Running'
    $shell.CancelScanButton.Focus()

    try {
        $shell.Operation = Start-DupliViewAsyncScan `
            -CoreScriptPath $shell.Configuration.CoreScriptPath `
            -Arguments $scanArguments
        $shell.Timer.Start()
    }
    catch {
        $shell.IsRunning = $false
        $shell.Stopwatch.Stop()
        $shell.Operation = $null
        Show-DupliViewShellFailedResults -Message $_.Exception.Message -ScanResult $null -ReportPath $null
    }
}

function Request-DupliViewShellCancel {
    $shell = $script:DupliViewShell
    if (-not $shell -or -not $shell.IsRunning -or $shell.CancelRequested) {
        return
    }

    $shell.CancelRequested = $true
    $shell.CancelScanButton.Enabled = $false
    $shell.CancelScanButton.Text = 'Stopping...'
    Set-DupliViewRunningCancelling -Context $shell.Running
    Set-DupliViewShellStatus -Text 'Stopping the scan. Waiting for the current file operation to stop...'

    if ($shell.Operation -and $shell.Operation.PowerShell -and -not $shell.Operation.AsyncResult.IsCompleted) {
        try {
            [void] $shell.Operation.PowerShell.BeginStop([System.AsyncCallback] $null, [object] $null)
        }
        catch {
            try {
                Stop-DupliViewAsyncScan -ScanOperation $shell.Operation
            }
            catch {
            }
        }
    }
}

function Complete-DupliViewShellRun {
    param(
        [Parameter(Mandatory = $true)]
        $Update
    )

    $shell = $script:DupliViewShell
    $shell.Timer.Stop()
    $shell.IsRunning = $false
    $shell.CancelRequested = $false
    $shell.Operation = $null

    if ($shell.Stopwatch) {
        $shell.Stopwatch.Stop()
    }

    if ($shell.CloseWhenStopped) {
        $shell.Form.Close()
        return
    }

    $result = $Update.Result
    if (-not $result) {
        Show-DupliViewShellFailedResults -Message 'The scan finished without returning a result.' -ScanResult $null -ReportPath $null
        return
    }

    if ($result.Success) {
        Show-DupliViewShellSuccessResults -WorkerResult $result
    }
    else {
        Show-DupliViewShellFailedResults -Message ([string] $result.Error) -ScanResult $result.ScanResult -ReportPath $result.ReportPath
    }
}

function Get-DupliViewShellElapsed {
    $shell = $script:DupliViewShell
    if ($shell.Stopwatch) {
        return $shell.Stopwatch.Elapsed
    }

    return [TimeSpan]::Zero
}

function Show-DupliViewShellSuccessResults {
    param(
        [Parameter(Mandatory = $true)]
        $WorkerResult
    )

    $shell = $script:DupliViewShell
    $elapsed = Get-DupliViewShellElapsed
    $scanResult = $WorkerResult.ScanResult
    $coverage = Get-DupliViewCoverageModel `
        -ScanResult $scanResult `
        -ReportPath $WorkerResult.ReportPath `
        -ErrorReportPath $WorkerResult.ErrorReportPath `
        -RequestedLocations $shell.RequestedLocations `
        -Settings $shell.Settings

    $outcome = Get-DupliViewResultOutcome `
        -Succeeded $true `
        -GroupCount ([int] $scanResult.DuplicateGroupCount) `
        -WarningCount ([int] $coverage.WarningCount)

    $bannerText = ''
    if ($outcome.State -eq 'CompleteWithWarnings' -or $outcome.State -eq 'NoDuplicatesWithWarnings') {
        $bannerText = 'Some locations or files could not be fully read. The results cover only what was readable. Open Coverage for details.'
    }
    elseif ($outcome.State -eq 'NoDuplicates') {
        $bannerText = 'No two eligible files had identical contents. Open Coverage to see whether exclusions or unreadable locations affected the result.'
    }

    if ($WorkerResult.ErrorReportWarning) {
        if ([string]::IsNullOrWhiteSpace($bannerText)) {
            $bannerText = $WorkerResult.ErrorReportWarning
        }
        else {
            $bannerText = ('{0} {1}' -f $bannerText, $WorkerResult.ErrorReportWarning)
        }
    }

    $locationWord = if ($shell.RequestedLocations.Count -eq 1) { 'location' } else { 'locations' }
    $subtitle = ('{0:N0} {1} | {2:N0} files compared | Finished in {3} | {4:g} | Files unchanged' -f `
        $shell.RequestedLocations.Count, `
        $locationWord, `
        [int64] $scanResult.HashedFileCount, `
        (Format-DupliViewElapsed -Elapsed $elapsed), `
        (Get-Date))

    $script:DupliViewResultsState = Set-DupliViewResultsData `
        -Context $shell.Results `
        -ScanResult $scanResult `
        -ReportPath $WorkerResult.ReportPath `
        -ErrorReportPath $WorkerResult.ErrorReportPath `
        -RequestedLocations $shell.RequestedLocations `
        -Settings $shell.Settings `
        -OutcomeState $outcome.State `
        -Heading $outcome.Heading `
        -Subtitle $subtitle `
        -BannerText $bannerText `
        -ElapsedSeconds ([int64] [math]::Floor($elapsed.TotalSeconds)) `
        -FinishedAt (Get-Date)

    Set-DupliViewShellView -View 'Results'
    $shell.Results.Tabs.SelectedIndex = 0
    $shell.Results.Tabs.Focus()
}

function Show-DupliViewShellFailedResults {
    param(
        [string] $Message,
        $ScanResult,

        [string] $ReportPath
    )

    $shell = $script:DupliViewShell
    $elapsed = Get-DupliViewShellElapsed
    $reportFailed = ($ScanResult -and [string]::IsNullOrWhiteSpace($ReportPath))
    $outcome = Get-DupliViewResultOutcome -Succeeded $false -ReportFailed $reportFailed
    $bannerText = if ([string]::IsNullOrWhiteSpace($Message)) { 'DupliView could not finish the scan.' } else { $Message }

    $locationWord = if ($shell.RequestedLocations.Count -eq 1) { 'location' } else { 'locations' }
    $subtitle = ('{0:N0} selected {1} | Stopped after {2}' -f $shell.RequestedLocations.Count, $locationWord, (Format-DupliViewElapsed -Elapsed $elapsed))

    $script:DupliViewResultsState = Set-DupliViewResultsData `
        -Context $shell.Results `
        -ScanResult $ScanResult `
        -ReportPath $ReportPath `
        -ErrorReportPath $null `
        -RequestedLocations $shell.RequestedLocations `
        -Settings $shell.Settings `
        -OutcomeState $outcome.State `
        -Heading $outcome.Heading `
        -Subtitle $subtitle `
        -BannerText $bannerText `
        -ErrorMessage $bannerText `
        -ElapsedSeconds ([int64] [math]::Floor($elapsed.TotalSeconds)) `
        -FinishedAt (Get-Date)

    Set-DupliViewShellView -View 'Results'
    $shell.Results.Tabs.SelectedIndex = 0
    $shell.Results.Tabs.Focus()
}

function Show-DupliViewShellCancelledResults {
    param(
        $ScanResult,

        [string] $ReportPath,

        [string] $ErrorReportPath
    )

    $shell = $script:DupliViewShell
    $elapsed = Get-DupliViewShellElapsed
    $outcome = Get-DupliViewResultOutcome -Succeeded $false -Cancelled $true
    $locationWord = if ($shell.RequestedLocations.Count -eq 1) { 'location' } else { 'locations' }
    $subtitle = ('{0:N0} selected {1} | Stopped after {2}' -f $shell.RequestedLocations.Count, $locationWord, (Format-DupliViewElapsed -Elapsed $elapsed))
    $bannerText = if (-not [string]::IsNullOrWhiteSpace($ReportPath)) {
        'The scan was stopped on request. The duplicate report was saved before the scan stopped.'
    }
    else {
        'The scan was stopped on request. No report was created for this run.'
    }

    $script:DupliViewResultsState = Set-DupliViewResultsData `
        -Context $shell.Results `
        -ScanResult $ScanResult `
        -ReportPath $ReportPath `
        -ErrorReportPath $ErrorReportPath `
        -RequestedLocations $shell.RequestedLocations `
        -Settings $shell.Settings `
        -OutcomeState $outcome.State `
        -Heading $outcome.Heading `
        -Subtitle $subtitle `
        -BannerText $bannerText `
        -ElapsedSeconds ([int64] [math]::Floor($elapsed.TotalSeconds)) `
        -FinishedAt (Get-Date)

    Set-DupliViewShellView -View 'Results'
    $shell.Results.Tabs.SelectedIndex = 0
    $shell.Results.Tabs.Focus()
}

function Reset-DupliViewShellForNewScan {
    $shell = $script:DupliViewShell
    if ($shell.IsRunning) {
        return
    }

    if ($script:DupliViewResultsState) {
        Clear-DupliViewGroupSelection -State $script:DupliViewResultsState
    }

    $script:DupliViewResultsState = $null
    $shell.Results.SearchTextBox.Text = ''
    $shell.Results.ReportPathTextBox.Text = ''
    $shell.Results.BannerPanel.Visible = $false
    $shell.Results.ReportRow.Visible = $false

    Update-DupliViewSetupView -Context $shell.Setup -RefreshLocationStatus
    Set-DupliViewShellView -View 'Setup'
    Update-DupliViewShellStartState
    $shell.Setup.LocationsListView.Focus()
}
