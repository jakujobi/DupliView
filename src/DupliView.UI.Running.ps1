# Running view: honest phases, observed counts, elapsed time, cancellation,
# and an expandable technical log.

function New-DupliViewRunningView {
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
    Add-DupliViewColumnStyle -Layout $content -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
    for ($rowIndex = 0; $rowIndex -lt 5; $rowIndex++) {
        Add-DupliViewRowStyle -Layout $content -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    }
    [void] $panel.Controls.Add($content)

    $headingLabel = New-DupliViewHeadingLabel -Text 'Finding duplicate files'
    [void] $content.Controls.Add($headingLabel, 0, 0)

    $scopeLabel = New-DupliViewTextLabel -Text 'Scanning 0 locations | Report-only' -Muted
    $scopeLabel.Margin = New-DupliViewPadding 0 0 0 10
    [void] $content.Controls.Add($scopeLabel, 0, 1)

    $phaseCard = New-DupliViewCard -Text 'Progress'
    [void] $content.Controls.Add($phaseCard, 0, 2)

    $phaseLayout = New-Object System.Windows.Forms.TableLayoutPanel
    $phaseLayout.Dock = 'Top'
    $phaseLayout.AutoSize = $true
    $phaseLayout.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
    $phaseLayout.ColumnCount = 2
    $phaseLayout.RowCount = 6
    Add-DupliViewColumnStyle -Layout $phaseLayout -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
    Add-DupliViewColumnStyle -Layout $phaseLayout -SizeType ([System.Windows.Forms.SizeType]::Absolute) -Width 130
    for ($rowIndex = 0; $rowIndex -lt 6; $rowIndex++) {
        Add-DupliViewRowStyle -Layout $phaseLayout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    }
    [void] $phaseCard.ContentPanel.Controls.Add($phaseLayout)

    $phaseStatusLabels = @{}
    $phaseRows = @('Discovering files', 'Grouping by size', 'Comparing contents', 'Writing report')
    $rowIndex = 0
    foreach ($phaseName in $phaseRows) {
        $nameLabel = New-DupliViewTextLabel -Text $phaseName
        $nameLabel.Margin = New-DupliViewPadding 0 3 12 3
        [void] $phaseLayout.Controls.Add($nameLabel, 0, $rowIndex)

        $statusLabel = New-DupliViewTextLabel -Text 'Waiting' -Muted
        $statusLabel.Margin = New-DupliViewPadding 0 3 0 3
        [void] $phaseLayout.Controls.Add($statusLabel, 1, $rowIndex)
        $phaseStatusLabels[$phaseName] = $statusLabel
        $rowIndex++
    }

    $progressBar = New-Object System.Windows.Forms.ProgressBar
    $progressBar.Dock = 'Fill'
    $progressBar.Height = 18
    $progressBar.Minimum = 0
    $progressBar.Maximum = 100
    $progressBar.Style = [System.Windows.Forms.ProgressBarStyle]::Marquee
    $progressBar.MarqueeAnimationSpeed = 30
    $progressBar.Margin = New-DupliViewPadding 0 8 0 4
    $progressBar.AccessibleName = 'Scan progress'
    [void] $phaseLayout.Controls.Add($progressBar, 0, 4)
    $phaseLayout.SetColumnSpan($progressBar, 2)

    $progressLabel = New-DupliViewTextLabel -Text 'Preparing scan...' -Muted
    $progressLabel.Margin = New-DupliViewPadding 0 2 0 2
    [void] $phaseLayout.Controls.Add($progressLabel, 0, 5)
    $phaseLayout.SetColumnSpan($progressLabel, 2)

    $countsCard = New-DupliViewCard -Text 'What is happening now'
    [void] $content.Controls.Add($countsCard, 0, 3)

    $countsLayout = New-Object System.Windows.Forms.TableLayoutPanel
    $countsLayout.Dock = 'Top'
    $countsLayout.AutoSize = $true
    $countsLayout.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
    $countsLayout.ColumnCount = 4
    $countsLayout.RowCount = 3
    for ($columnIndex = 0; $columnIndex -lt 4; $columnIndex++) {
        Add-DupliViewColumnStyle -Layout $countsLayout -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 25
    }
    for ($rowIndex = 0; $rowIndex -lt 3; $rowIndex++) {
        Add-DupliViewRowStyle -Layout $countsLayout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    }
    [void] $countsCard.ContentPanel.Controls.Add($countsLayout)

    $filesFoundValueLabel = New-DupliViewTextLabel -Text '0'
    $filesFoundValueLabel.Font = New-DupliViewFont -Size 14 -Style ([System.Drawing.FontStyle]::Bold)
    $candidatesValueLabel = New-DupliViewTextLabel -Text '0'
    $candidatesValueLabel.Font = New-DupliViewFont -Size 14 -Style ([System.Drawing.FontStyle]::Bold)
    $phaseValueLabel = New-DupliViewTextLabel -Text 'Preparing scan' -Muted
    $phaseValueLabel.Font = New-DupliViewFont -Size $script:DupliViewBaseFont.Size -Style ([System.Drawing.FontStyle]::Bold)
    $readableValueLabel = New-DupliViewTextLabel -Text '0'
    $readableValueLabel.Font = New-DupliViewFont -Size 14 -Style ([System.Drawing.FontStyle]::Bold)
    $skippedValueLabel = New-DupliViewTextLabel -Text '0'
    $skippedValueLabel.Font = New-DupliViewFont -Size 14 -Style ([System.Drawing.FontStyle]::Bold)
    $errorsValueLabel = New-DupliViewTextLabel -Text '0'
    $errorsValueLabel.Font = New-DupliViewFont -Size 14 -Style ([System.Drawing.FontStyle]::Bold)
    $duplicatesValueLabel = New-DupliViewTextLabel -Text 'Not calculated yet' -Muted
    $duplicatesValueLabel.Font = New-DupliViewFont -Size 12 -Style ([System.Drawing.FontStyle]::Bold)
    $elapsedValueLabel = New-DupliViewTextLabel -Text '00:00'
    $elapsedValueLabel.Font = New-DupliViewFont -Size 14 -Style ([System.Drawing.FontStyle]::Bold)

    $metricDefinitions = @(
        @{ Label = 'Files found'; Value = $filesFoundValueLabel; Row = 0; Column = 0 },
        @{ Label = 'Files after filters'; Value = $candidatesValueLabel; Row = 0; Column = 1 },
        @{ Label = 'Files compared'; Value = $readableValueLabel; Row = 0; Column = 2 },
        @{ Label = 'Skipped'; Value = $skippedValueLabel; Row = 0; Column = 3 },
        @{ Label = 'Problems'; Value = $errorsValueLabel; Row = 1; Column = 0 },
        @{ Label = 'Duplicate groups'; Value = $duplicatesValueLabel; Row = 1; Column = 1 },
        @{ Label = 'Current phase'; Value = $phaseValueLabel; Row = 1; Column = 2 },
        @{ Label = 'Elapsed'; Value = $elapsedValueLabel; Row = 1; Column = 3 }
    )

    foreach ($metric in $metricDefinitions) {
        $metricPanel = New-Object System.Windows.Forms.TableLayoutPanel
        $metricPanel.Dock = 'Fill'
        $metricPanel.AutoSize = $true
        $metricPanel.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
        $metricPanel.ColumnCount = 1
        $metricPanel.RowCount = 2
        $metricPanel.Margin = New-DupliViewPadding 0 0 14 8
        Add-DupliViewColumnStyle -Layout $metricPanel -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
        Add-DupliViewRowStyle -Layout $metricPanel -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
        Add-DupliViewRowStyle -Layout $metricPanel -SizeType ([System.Windows.Forms.SizeType]::AutoSize)

        $metricLabel = New-DupliViewTextLabel -Text $metric.Label -Muted
        $metricLabel.Margin = New-DupliViewPadding 0 0 0 0
        [void] $metricPanel.Controls.Add($metricLabel, 0, 0)
        [void] $metricPanel.Controls.Add($metric.Value, 0, 1)
        [void] $countsLayout.Controls.Add($metricPanel, $metric.Column, $metric.Row)
    }

    $locationLabel = New-DupliViewTextLabel -Text 'Current location: not reported yet' -Muted
    $locationLabel.Margin = New-DupliViewPadding 0 2 0 2
    [void] $countsLayout.Controls.Add($locationLabel, 0, 2)
    $countsLayout.SetColumnSpan($locationLabel, 4)

    $detailsCard = New-DupliViewCard -Text 'Technical details'
    $detailsCard.Margin = New-DupliViewPadding 0 0 0 0
    [void] $content.Controls.Add($detailsCard, 0, 4)

    $detailsLayout = New-Object System.Windows.Forms.TableLayoutPanel
    $detailsLayout.Dock = 'Top'
    $detailsLayout.AutoSize = $true
    $detailsLayout.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
    $detailsLayout.ColumnCount = 1
    $detailsLayout.RowCount = 2
    Add-DupliViewColumnStyle -Layout $detailsLayout -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
    Add-DupliViewRowStyle -Layout $detailsLayout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $detailsLayout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    [void] $detailsCard.ContentPanel.Controls.Add($detailsLayout)

    $detailsToggleButton = New-DupliViewButton -Text 'Show more details' -Width 164
    $detailsToggleButton.Margin = New-DupliViewPadding 0 0 0 4
    [void] $detailsLayout.Controls.Add($detailsToggleButton, 0, 0)

    $logTextBox = New-Object System.Windows.Forms.TextBox
    $logTextBox.Dock = 'Fill'
    $logTextBox.Multiline = $true
    $logTextBox.ScrollBars = [System.Windows.Forms.ScrollBars]::Vertical
    $logTextBox.ReadOnly = $true
    $logTextBox.WordWrap = $false
    $logTextBox.BackColor = [System.Drawing.SystemColors]::Window
    $logTextBox.ForeColor = [System.Drawing.SystemColors]::WindowText
    $logTextBox.Font = New-Object System.Drawing.Font -ArgumentList @('Consolas', 8.5, [System.Drawing.FontStyle]::Regular)
    $logTextBox.AccessibleName = 'Technical scan log'
    $logTextBox.Height = 40
    $logTextBox.MinimumSize = New-DupliViewSize 0 40
    $logTextBox.Visible = $true
    [void] $detailsLayout.Controls.Add($logTextBox, 0, 1)

    foreach ($card in @($phaseCard, $countsCard, $detailsCard)) {
        Set-DupliViewSurfaceBackground -Control $card.ContentPanel
    }

    $context = [pscustomobject] @{
        Panel = $panel
        Content = $content
        HeadingLabel = $headingLabel
        ScopeLabel = $scopeLabel
        PhaseStatusLabels = $phaseStatusLabels
        ProgressBar = $progressBar
        ProgressLabel = $progressLabel
        PhaseValueLabel = $phaseValueLabel
        FilesFoundValueLabel = $filesFoundValueLabel
        CandidatesValueLabel = $candidatesValueLabel
        ReadableValueLabel = $readableValueLabel
        SkippedValueLabel = $skippedValueLabel
        ErrorsValueLabel = $errorsValueLabel
        DuplicatesValueLabel = $duplicatesValueLabel
        ElapsedValueLabel = $elapsedValueLabel
        CurrentLocationLabel = $locationLabel
        DetailsToggleButton = $detailsToggleButton
        DetailsExpanded = $false
        LogTextBox = $logTextBox
    }

    return $context
}

function Reset-DupliViewRunningView {
    param(
        [Parameter(Mandatory = $true)]
        $Context,

        [int] $LocationCount = 0,

        [switch] $KeepLog
    )

    $Context.ScopeLabel.Text = if ($LocationCount -eq 1) {
        'Scanning 1 location | Report-only'
    }
    else {
        ('Scanning {0:N0} locations | Report-only' -f $LocationCount)
    }

    $Context.HeadingLabel.Text = 'Finding duplicate files'
    $Context.ProgressBar.Style = [System.Windows.Forms.ProgressBarStyle]::Marquee
    $Context.ProgressBar.MarqueeAnimationSpeed = 30
    $Context.ProgressBar.Value = 0
    $Context.ProgressLabel.Text = 'Preparing scan...'
    $Context.PhaseValueLabel.Text = 'Preparing scan'
    $Context.FilesFoundValueLabel.Text = '0'
    $Context.CandidatesValueLabel.Text = '0'
    $Context.ReadableValueLabel.Text = '0'
    $Context.SkippedValueLabel.Text = '0'
    $Context.ErrorsValueLabel.Text = '0'
    $Context.DuplicatesValueLabel.Text = 'Not calculated yet'
    $Context.DuplicatesValueLabel.ForeColor = [System.Drawing.SystemColors]::GrayText
    $Context.ElapsedValueLabel.Text = '00:00'
    $Context.CurrentLocationLabel.Text = 'Current location: not reported yet'
    $Context.ProgressBar.AccessibleDescription = 'Preparing the scan.'

    foreach ($phaseName in @($Context.PhaseStatusLabels.Keys)) {
        $Context.PhaseStatusLabels[$phaseName].Text = 'Waiting'
        $Context.PhaseStatusLabels[$phaseName].ForeColor = [System.Drawing.SystemColors]::GrayText
    }

    if (-not $KeepLog) {
        $Context.LogTextBox.Clear()
    }

    Update-DupliViewRunningPhaseStates -Context $Context -Phase 'Preparing'
}

function Update-DupliViewRunningPhaseStates {
    param(
        [Parameter(Mandatory = $true)]
        $Context,

        [string] $Phase,

        [bool] $IsComplete = $false
    )

    foreach ($phaseState in @(Get-DupliViewPhaseStates -CurrentPhase $Phase -IsComplete:$IsComplete)) {
        if ($Context.PhaseStatusLabels.ContainsKey($phaseState.Name)) {
            $label = $Context.PhaseStatusLabels[$phaseState.Name]
            $label.Text = $phaseState.Status
            if ($phaseState.Status -eq 'In progress') {
                $label.Font = New-DupliViewFont -Size $script:DupliViewBaseFont.Size -Style ([System.Drawing.FontStyle]::Bold)
                $label.ForeColor = [System.Drawing.SystemColors]::WindowText
            }
            elseif ($phaseState.Status -eq 'Done') {
                $label.Font = $script:DupliViewBaseFont
                $label.ForeColor = [System.Drawing.SystemColors]::WindowText
            }
            else {
                $label.Font = $script:DupliViewBaseFont
                $label.ForeColor = [System.Drawing.SystemColors]::GrayText
            }
        }
    }
}

function Set-DupliViewRunningPhase {
    param(
        [Parameter(Mandatory = $true)]
        $Context,

        [string] $Phase,

        [bool] $IsComplete = $false
    )

    $Context.PhaseValueLabel.Text = Get-DupliViewPhaseLabel -Phase $Phase
    Update-DupliViewRunningPhaseStates -Context $Context -Phase $Phase -IsComplete:$IsComplete

    switch ($Phase) {
        'Preparing' {
            $Context.ProgressBar.Style = [System.Windows.Forms.ProgressBarStyle]::Marquee
            $Context.ProgressLabel.Text = 'Preparing scan...'
        }
        'Discovering' {
            $Context.ProgressBar.Style = [System.Windows.Forms.ProgressBarStyle]::Marquee
            $Context.ProgressLabel.Text = 'Looking through the selected locations...'
        }
        'GroupingBySize' {
            $Context.ProgressBar.Style = [System.Windows.Forms.ProgressBarStyle]::Marquee
            $Context.ProgressLabel.Text = 'Grouping files by size...'
        }
        'Hashing' {
            $Context.ProgressBar.Style = [System.Windows.Forms.ProgressBarStyle]::Continuous
            $Context.ProgressLabel.Text = 'Comparing contents...'
        }
        'GroupingByHash' {
            $Context.ProgressBar.Style = [System.Windows.Forms.ProgressBarStyle]::Marquee
            $Context.ProgressLabel.Text = 'Building duplicate groups...'
        }
        'WritingReport' {
            $Context.ProgressBar.Style = [System.Windows.Forms.ProgressBarStyle]::Marquee
            $Context.ProgressLabel.Text = 'Writing the CSV report...'
        }
    }

    $Context.ProgressBar.AccessibleDescription = $Context.ProgressLabel.Text
}

function Update-DupliViewRunningEvent {
    param(
        [Parameter(Mandatory = $true)]
        $Context,

        [Parameter(Mandatory = $true)]
        $Event
    )

    switch ($Event.Kind) {
        'Phase' {
            Set-DupliViewRunningPhase -Context $Context -Phase $Event.Phase
        }
        'Root' {
            $Context.CurrentLocationLabel.Text = ('Current location: {0}' -f $Event.EventPath)
        }
        'RootError' {
            $Context.CurrentLocationLabel.Text = ('Could not read: {0}' -f $Event.EventPath)
        }
        'Progress' {
            switch ($Event.Phase) {
                'Discovering' {
                    if ($Event.Processed -gt 0) {
                        $Context.FilesFoundValueLabel.Text = ('{0:N0}' -f $Event.Processed)
                    }
                    if ($Event.Count -ge 0) {
                        $Context.CandidatesValueLabel.Text = ('{0:N0}' -f $Event.Count)
                    }
                    if ($Event.Processed -gt 0) {
                        $skippedCount = [math]::Max(0, ([int64] $Event.Processed - [int64] $Event.Count))
                        $Context.SkippedValueLabel.Text = ('{0:N0}' -f $skippedCount)
                    }
                    if ($Event.Message) {
                        $Context.ProgressLabel.Text = $Event.Message
                    }
                }
                'GroupingBySize' {
                    if ($Event.Count -gt 0) {
                        $Context.ProgressLabel.Text = ('{0:N0} files share a size with another file.' -f $Event.Count)
                    }
                }
                'Hashing' {
                    $Context.ReadableValueLabel.Text = ('{0:N0}' -f $Event.Count)
                    if ($Event.Total -gt 0) {
                        $percent = [int] [math]::Floor(($Event.Processed / $Event.Total) * 100)
                        if ($percent -lt 0) { $percent = 0 }
                        if ($percent -gt 100) { $percent = 100 }
                        $Context.ProgressBar.Style = [System.Windows.Forms.ProgressBarStyle]::Continuous
                        $Context.ProgressBar.Value = $percent
                        $Context.ProgressLabel.Text = ('{0:N0} of {1:N0} compared' -f $Event.Processed, $Event.Total)
                        $Context.ProgressBar.AccessibleDescription = ('Comparing contents: {0:N0} of {1:N0} files.' -f $Event.Processed, $Event.Total)
                    }
                }
                'GroupingByHash' {
                    if ($Event.Count -ge 0) {
                        $Context.DuplicatesValueLabel.Text = ('{0:N0}' -f $Event.Count)
                        $Context.DuplicatesValueLabel.ForeColor = [System.Drawing.SystemColors]::WindowText
                    }
                }
            }
        }
        'ReportWritten' {
            $Context.ProgressLabel.Text = 'Report saved. Finishing up...'
        }
        'Failed' {
            $Context.ProgressBar.Style = [System.Windows.Forms.ProgressBarStyle]::Marquee
            $Context.ProgressLabel.Text = ('Scan stopped: {0}' -f $Event.Message)
        }
    }
}

function Update-DupliViewLiveStatusFromMessage {
    param(
        [Parameter(Mandatory = $true)]
        $Context,

        [Parameter(Mandatory = $true)]
        [string] $Message
    )

    # The legacy "Readable files:" message counts filtered candidates, not
    # files hashed, so it must not overwrite the "Files compared" value.
    if ($Message -match '^Skipped files:\s*([0-9,]+)\.') {
        $Context.SkippedValueLabel.Text = $Matches[1]
        return
    }

    if ($Message -match '^Duplicate groups:\s*([0-9,]+)\.') {
        $Context.DuplicatesValueLabel.Text = $Matches[1]
        $Context.DuplicatesValueLabel.ForeColor = [System.Drawing.SystemColors]::WindowText
    }
}

function Update-DupliViewRunningCountsFromResult {
    param(
        [Parameter(Mandatory = $true)]
        $Context,

        $ScanResult
    )

    if (-not $ScanResult) {
        return
    }

    $skippedCount = [int64] $ScanResult.SkippedErrorItemCount + [int64] $ScanResult.SkippedEmptyFileCount + [int64] $ScanResult.SkippedMinimumSizeFileCount + [int64] $ScanResult.SkippedAdvancedFilterCount
    $Context.FilesFoundValueLabel.Text = ('{0:N0}' -f [int64] $ScanResult.DiscoveredFileCount)
    $Context.CandidatesValueLabel.Text = ('{0:N0}' -f [int64] $ScanResult.CandidateFileCount)
    $Context.ReadableValueLabel.Text = ('{0:N0}' -f [int64] $ScanResult.HashedFileCount)
    $Context.SkippedValueLabel.Text = ('{0:N0}' -f $skippedCount)
    $Context.ErrorsValueLabel.Text = ('{0:N0}' -f [int64] $ScanResult.SkippedErrorItemCount)
    $Context.DuplicatesValueLabel.Text = ('{0:N0}' -f [int64] $ScanResult.DuplicateGroupCount)
    $Context.DuplicatesValueLabel.ForeColor = [System.Drawing.SystemColors]::WindowText
}

function Update-DupliViewRunningElapsed {
    param(
        [Parameter(Mandatory = $true)]
        $Context,

        [TimeSpan] $Elapsed
    )

    $Context.ElapsedValueLabel.Text = Format-DupliViewElapsed -Elapsed $Elapsed
}

function Set-DupliViewRunningCancelling {
    param(
        [Parameter(Mandatory = $true)]
        $Context
    )

    $Context.ProgressLabel.Text = 'Stopping. Waiting for the current file operation to finish...'
    $Context.ProgressBar.Style = [System.Windows.Forms.ProgressBarStyle]::Marquee
    $Context.CurrentLocationLabel.Text = 'Stopping the scan. No report will be written for this scan.'
}

function Set-DupliViewRunningDetailsExpanded {
    param(
        [Parameter(Mandatory = $true)]
        $Context,

        [bool] $Expanded
    )

    $Context.DetailsExpanded = $Expanded
    $height = if ($Expanded) { 220 } else { 40 }
    $Context.LogTextBox.Height = $height
    $Context.LogTextBox.MinimumSize = New-DupliViewSize 0 $height
    $Context.DetailsToggleButton.Text = if ($Expanded) { 'Show fewer details' } else { 'Show more details' }
    $Context.Content.PerformLayout()
}
