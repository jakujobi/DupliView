# Results view: truthful summary metrics, grouped duplicate paths,
# location summaries, coverage details, and read-only output actions.

function New-DupliViewResultsView {
    $panel = New-Object System.Windows.Forms.Panel
    $panel.Dock = 'Fill'
    $panel.AutoScroll = $false
    $panel.Padding = New-DupliViewPadding 0 0 0 4

    $content = New-Object System.Windows.Forms.TableLayoutPanel
    $content.Dock = 'Fill'
    $content.ColumnCount = 1
    $content.RowCount = 7
    Add-DupliViewColumnStyle -Layout $content -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
    Add-DupliViewRowStyle -Layout $content -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $content -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $content -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $content -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $content -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $content -SizeType ([System.Windows.Forms.SizeType]::Percent) -Height 100
    Add-DupliViewRowStyle -Layout $content -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    [void] $panel.Controls.Add($content)

    $headingLabel = New-DupliViewHeadingLabel -Text 'Scan complete'
    [void] $content.Controls.Add($headingLabel, 0, 0)

    $subtitleLabel = New-DupliViewTextLabel -Text '' -Muted -Wrap -MaxWidth 1000
    $subtitleLabel.Margin = New-DupliViewPadding 0 0 0 8
    [void] $content.Controls.Add($subtitleLabel, 0, 1)

    $bannerPanel = New-Object System.Windows.Forms.TableLayoutPanel
    $bannerPanel.Dock = 'Fill'
    $bannerPanel.AutoSize = $true
    $bannerPanel.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
    $bannerPanel.ColumnCount = 2
    $bannerPanel.RowCount = 1
    Add-DupliViewColumnStyle -Layout $bannerPanel -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
    Add-DupliViewColumnStyle -Layout $bannerPanel -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $bannerPanel -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    $bannerPanel.Visible = $false
    $bannerPanel.Margin = New-DupliViewPadding 0 0 0 8
    [void] $content.Controls.Add($bannerPanel, 0, 2)

    $bannerLabel = New-DupliViewInfoBanner -Text '' -Warning
    $bannerLabel.AutoSize = $true
    $bannerLabel.MaximumSize = New-DupliViewSize 760 0
    $bannerLabel.Height = 42
    $bannerLabel.Margin = New-DupliViewPadding 0 0 8 0
    [void] $bannerPanel.Controls.Add($bannerLabel, 0, 0)

    $bannerActionButton = New-DupliViewButton -Text 'View &coverage' -Width 128
    $bannerActionButton.Anchor = 'Right'
    $bannerActionButton.Margin = New-DupliViewPadding 0 4 0 4
    [void] $bannerPanel.Controls.Add($bannerActionButton, 1, 0)

    $metricsPanel = New-Object System.Windows.Forms.TableLayoutPanel
    $metricsPanel.Dock = 'Fill'
    $metricsPanel.AutoSize = $true
    $metricsPanel.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
    $metricsPanel.ColumnCount = 4
    $metricsPanel.RowCount = 1
    for ($columnIndex = 0; $columnIndex -lt 4; $columnIndex++) {
        Add-DupliViewColumnStyle -Layout $metricsPanel -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 25
    }
    Add-DupliViewRowStyle -Layout $metricsPanel -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    $metricsPanel.Margin = New-DupliViewPadding 0 0 0 10
    [void] $content.Controls.Add($metricsPanel, 0, 3)

    $groupCountValueLabel = New-DupliViewTextLabel -Text '0'
    $extraPathsValueLabel = New-DupliViewTextLabel -Text '0'
    $extraSizeValueLabel = New-DupliViewTextLabel -Text '0 B'
    $comparedValueLabel = New-DupliViewTextLabel -Text '0'

    foreach ($valueLabel in @($groupCountValueLabel, $extraPathsValueLabel, $extraSizeValueLabel, $comparedValueLabel)) {
        $valueLabel.Font = New-DupliViewFont -Size 19 -Style ([System.Drawing.FontStyle]::Bold)
        $valueLabel.Margin = New-DupliViewPadding 0 0 0 0
    }

    # Duplicate groups are the lead result. Make the supporting measures
    # quieter so the eye lands on what the scan found.
    $groupCountValueLabel.Font = New-DupliViewFont -Size 22 -Style ([System.Drawing.FontStyle]::Bold)
    $comparedValueLabel.Font = New-DupliViewFont -Size 17 -Style ([System.Drawing.FontStyle]::Bold)

    $metricDefinitions = @(
        @{ Name = 'Duplicate groups'; Value = $groupCountValueLabel; Definition = 'Groups with two or more files that have identical contents.'; Column = 0 },
        @{ Name = 'Extra paths'; Value = $extraPathsValueLabel; Definition = 'Copies beyond the first path in each group.'; Column = 1 },
        @{ Name = 'Extra copy size'; Value = $extraSizeValueLabel; Definition = 'Estimated space used by copies beyond the first path. Not guaranteed recoverable.'; Column = 2 },
        @{ Name = 'Files compared'; Value = $comparedValueLabel; Definition = 'Same-size files whose contents were read and compared.'; Column = 3 }
    )

    foreach ($metric in $metricDefinitions) {
        $metricPanel = New-Object System.Windows.Forms.TableLayoutPanel
        $metricPanel.Dock = 'Fill'
        $metricPanel.AutoSize = $true
        $metricPanel.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
        $metricPanel.ColumnCount = 1
        $metricPanel.RowCount = 3
        $metricPanel.Margin = New-DupliViewPadding 0 0 16 0
        Add-DupliViewColumnStyle -Layout $metricPanel -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
        Add-DupliViewRowStyle -Layout $metricPanel -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
        Add-DupliViewRowStyle -Layout $metricPanel -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
        Add-DupliViewRowStyle -Layout $metricPanel -SizeType ([System.Windows.Forms.SizeType]::AutoSize)

        [void] $metricPanel.Controls.Add($metric.Value, 0, 0)
        $nameLabel = New-DupliViewTextLabel -Text $metric.Name
        $nameLabel.Font = New-DupliViewFont -Size $script:DupliViewBaseFont.Size -Style ([System.Drawing.FontStyle]::Bold)
        [void] $metricPanel.Controls.Add($nameLabel, 0, 1)
        $definitionLabel = New-DupliViewTextLabel -Text $metric.Definition -Muted -Wrap -MaxWidth 260
        $definitionLabel.Font = New-DupliViewFont -Size ($script:DupliViewBaseFont.Size - 0.5)
        [void] $metricPanel.Controls.Add($definitionLabel, 0, 2)
        [void] $metricsPanel.Controls.Add($metricPanel, $metric.Column, 0)
    }

    # At short window heights the four-column summary leaves no room for the
    # results body. A single quiet line keeps the same facts in one row.
    $compactMetricsLabel = New-DupliViewTextLabel -Text '' -Muted -Wrap -MaxWidth 900
    $compactMetricsLabel.Margin = New-DupliViewPadding 0 0 0 10

    $tabs = New-Object System.Windows.Forms.TabControl
    $tabs.Dock = 'Fill'
    $tabs.Font = $script:DupliViewBaseFont
    $tabs.MinimumSize = New-DupliViewSize 0 280
    $tabs.AccessibleName = 'Scan results'
    [void] $content.Controls.Add($tabs, 0, 5)

    $groupsTab = New-Object System.Windows.Forms.TabPage
    $groupsTab.Text = 'Duplicate groups'
    $groupsTab.Padding = New-DupliViewPadding 8 8 8 8
    $groupsTab.UseVisualStyleBackColor = $true
    [void] $tabs.TabPages.Add($groupsTab)

    $groupsLayout = New-Object System.Windows.Forms.TableLayoutPanel
    $groupsLayout.Dock = 'Fill'
    $groupsLayout.ColumnCount = 1
    $groupsLayout.RowCount = 3
    Add-DupliViewColumnStyle -Layout $groupsLayout -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
    Add-DupliViewRowStyle -Layout $groupsLayout -SizeType ([System.Windows.Forms.SizeType]::Absolute) -Height 66
    Add-DupliViewRowStyle -Layout $groupsLayout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $groupsLayout -SizeType ([System.Windows.Forms.SizeType]::Percent) -Height 100
    [void] $groupsTab.Controls.Add($groupsLayout)

    $filtersPanel = New-Object System.Windows.Forms.TableLayoutPanel
    $filtersPanel.Dock = 'Fill'
    $filtersPanel.ColumnCount = 8
    $filtersPanel.RowCount = 2
    Add-DupliViewColumnStyle -Layout $filtersPanel -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewColumnStyle -Layout $filtersPanel -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
    Add-DupliViewColumnStyle -Layout $filtersPanel -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewColumnStyle -Layout $filtersPanel -SizeType ([System.Windows.Forms.SizeType]::Absolute) -Width 160
    Add-DupliViewColumnStyle -Layout $filtersPanel -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewColumnStyle -Layout $filtersPanel -SizeType ([System.Windows.Forms.SizeType]::Absolute) -Width 180
    Add-DupliViewColumnStyle -Layout $filtersPanel -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
    Add-DupliViewColumnStyle -Layout $filtersPanel -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $filtersPanel -SizeType ([System.Windows.Forms.SizeType]::Absolute) -Height 32
    Add-DupliViewRowStyle -Layout $filtersPanel -SizeType ([System.Windows.Forms.SizeType]::Absolute) -Height 32
    [void] $groupsLayout.Controls.Add($filtersPanel, 0, 0)

    $searchLabel = New-DupliViewTextLabel -Text 'Search'
    $searchLabel.Margin = New-DupliViewPadding 0 8 8 0
    [void] $filtersPanel.Controls.Add($searchLabel, 0, 0)

    $searchTextBox = New-Object System.Windows.Forms.TextBox
    $searchTextBox.Dock = 'Fill'
    $searchTextBox.Font = $script:DupliViewBaseFont
    $searchTextBox.Margin = New-DupliViewPadding 0 0 8 4
    $searchTextBox.AccessibleName = 'Search files, paths, extensions, or drives'
    [void] $filtersPanel.Controls.Add($searchTextBox, 1, 0)
    $filtersPanel.SetColumnSpan($searchTextBox, 5)

    $clearFiltersButton = New-DupliViewButton -Text 'C&lear filters' -Width 116
    $clearFiltersButton.Anchor = 'Right'
    $clearFiltersButton.Margin = New-DupliViewPadding 0 0 0 4
    [void] $filtersPanel.Controls.Add($clearFiltersButton, 6, 0)

    $filterCountLabel = New-DupliViewTextLabel -Text '' -Muted
    $filterCountLabel.Anchor = 'Right'
    $filterCountLabel.Margin = New-DupliViewPadding 8 8 0 0
    [void] $filtersPanel.Controls.Add($filterCountLabel, 7, 0)

    $driveLabel = New-DupliViewTextLabel -Text 'Drive'
    $driveLabel.Margin = New-DupliViewPadding 0 8 8 0
    [void] $filtersPanel.Controls.Add($driveLabel, 0, 1)

    $driveFilterComboBox = New-Object System.Windows.Forms.ComboBox
    $driveFilterComboBox.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
    $driveFilterComboBox.Dock = 'Fill'
    $driveFilterComboBox.Font = $script:DupliViewBaseFont
    $driveFilterComboBox.Margin = New-DupliViewPadding 0 0 8 0
    $driveFilterComboBox.AccessibleName = 'Filter by drive'
    [void] $filtersPanel.Controls.Add($driveFilterComboBox, 1, 1)

    $sortLabel = New-DupliViewTextLabel -Text 'Sort by'
    $sortLabel.Margin = New-DupliViewPadding 8 8 8 0
    [void] $filtersPanel.Controls.Add($sortLabel, 2, 1)

    $sortComboBox = New-Object System.Windows.Forms.ComboBox
    $sortComboBox.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
    $sortComboBox.Dock = 'Fill'
    $sortComboBox.Font = $script:DupliViewBaseFont
    $sortComboBox.Margin = New-DupliViewPadding 0 0 8 0
    $sortComboBox.AccessibleName = 'Sort duplicate groups'
    [void] $sortComboBox.Items.AddRange(@('Largest extra size', 'Largest file', 'Most copies', 'File name', 'Path'))
    $sortComboBox.SelectedIndex = 0
    [void] $filtersPanel.Controls.Add($sortComboBox, 3, 1)

    $noMatchesLabel = New-DupliViewTextLabel -Text 'No groups match this search.' -Muted
    $noMatchesLabel.Margin = New-DupliViewPadding 8 8 0 0
    $noMatchesLabel.Visible = $false
    [void] $filtersPanel.Controls.Add($noMatchesLabel, 4, 1)
    $filtersPanel.SetColumnSpan($noMatchesLabel, 3)

    $splitContainer = New-Object System.Windows.Forms.SplitContainer
    $splitContainer.Dock = 'Fill'
    $splitContainer.Orientation = [System.Windows.Forms.Orientation]::Vertical
    $splitContainer.Margin = New-DupliViewPadding 0 4 0 0
    [void] $groupsLayout.Controls.Add($splitContainer, 0, 2)

    # Keep the detail pane compact when the results area is short. The split
    # container resizes with the window, so this also covers live resizing.
    $splitContainer.Add_SizeChanged({
        param($sender, $eventArgs)

        $state = $script:DupliViewResultsState
        if ($state) {
            Update-DupliViewResultsLayout -Context $state.Context
        }
    })

    $groupsGrid = New-Object System.Windows.Forms.DataGridView
    $groupsGrid.Dock = 'Fill'
    $groupsGrid.VirtualMode = $true
    $groupsGrid.AllowUserToAddRows = $false
    $groupsGrid.AllowUserToDeleteRows = $false
    $groupsGrid.AllowUserToResizeRows = $false
    $groupsGrid.ReadOnly = $true
    $groupsGrid.StandardTab = $true
    $groupsGrid.MultiSelect = $false
    $groupsGrid.SelectionMode = [System.Windows.Forms.DataGridViewSelectionMode]::FullRowSelect
    $groupsGrid.RowHeadersVisible = $false
    $groupsGrid.AutoSizeColumnsMode = [System.Windows.Forms.DataGridViewAutoSizeColumnsMode]::Fill
    $groupsGrid.ColumnHeadersHeightSizeMode = [System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode]::DisableResizing
    $groupsGrid.ColumnHeadersHeight = 30
    $groupsGrid.RowTemplate.Height = 28
    $groupsGrid.BackgroundColor = [System.Drawing.SystemColors]::Window
    $groupsGrid.GridColor = [System.Drawing.SystemColors]::ControlDark
    $groupsGrid.CellBorderStyle = [System.Windows.Forms.DataGridViewCellBorderStyle]::SingleHorizontal
    $groupsGrid.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
    $groupsGrid.AccessibleName = 'Duplicate groups'
    $groupsGrid.AccessibleDescription = 'Each row is a group of files with identical contents. Select a row to see every path.'
    [void] $splitContainer.Panel1.Controls.Add($groupsGrid)

    $groupColumns = @(
        @{ Name = 'Group'; Header = '#'; Weight = 8; MinimumWidth = 40; Align = 'MiddleRight' },
        @{ Name = 'FileName'; Header = 'File name'; Weight = 42; MinimumWidth = 100; Align = 'MiddleLeft' },
        @{ Name = 'Size'; Header = 'Size each'; Weight = 13; MinimumWidth = 70; Align = 'MiddleRight' },
        @{ Name = 'Copies'; Header = 'Copies'; Weight = 11; MinimumWidth = 62; Align = 'MiddleRight' },
        @{ Name = 'ExtraSize'; Header = 'Extra size'; Weight = 16; MinimumWidth = 76; Align = 'MiddleRight' },
        @{ Name = 'Drives'; Header = 'Locations'; Weight = 14; MinimumWidth = 72; Align = 'MiddleLeft' }
    )

    foreach ($columnDefinition in $groupColumns) {
        $column = New-Object System.Windows.Forms.DataGridViewTextBoxColumn
        $column.Name = $columnDefinition.Name
        $column.HeaderText = $columnDefinition.Header
        $column.FillWeight = $columnDefinition.Weight
        $column.MinimumWidth = $columnDefinition.MinimumWidth
        $column.SortMode = [System.Windows.Forms.DataGridViewColumnSortMode]::NotSortable
        $column.DefaultCellStyle.Alignment = $columnDefinition.Align
        [void] $groupsGrid.Columns.Add($column)
    }

    $detailPanel = New-Object System.Windows.Forms.TableLayoutPanel
    $detailPanel.Dock = 'Fill'
    $detailPanel.ColumnCount = 1
    $detailPanel.RowCount = 6
    $detailPanel.Padding = New-DupliViewPadding 10 0 0 0
    Add-DupliViewColumnStyle -Layout $detailPanel -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
    Add-DupliViewRowStyle -Layout $detailPanel -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $detailPanel -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $detailPanel -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $detailPanel -SizeType ([System.Windows.Forms.SizeType]::Percent) -Height 100
    Add-DupliViewRowStyle -Layout $detailPanel -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $detailPanel -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    [void] $splitContainer.Panel2.Controls.Add($detailPanel)

    $groupDetailTitleLabel = New-DupliViewTextLabel -Text 'Select a group to see every matching path.'
    $groupDetailTitleLabel.Font = New-DupliViewFont -Size 11 -Style ([System.Drawing.FontStyle]::Bold)
    $groupDetailTitleLabel.Margin = New-DupliViewPadding 0 2 0 2
    [void] $detailPanel.Controls.Add($groupDetailTitleLabel, 0, 0)

    $groupDetailMetaLabel = New-DupliViewTextLabel -Text '' -Muted -Wrap -MaxWidth 360
    [void] $detailPanel.Controls.Add($groupDetailMetaLabel, 0, 1)

    $selectedPathTextBox = New-Object System.Windows.Forms.TextBox
    $selectedPathTextBox.Dock = 'Fill'
    $selectedPathTextBox.ReadOnly = $true
    $selectedPathTextBox.Height = 24
    $selectedPathTextBox.Font = $script:DupliViewBaseFont
    $selectedPathTextBox.BackColor = [System.Drawing.SystemColors]::Window
    $selectedPathTextBox.ForeColor = [System.Drawing.SystemColors]::WindowText
    $selectedPathTextBox.Text = 'Select a path. No copy is the original.'
    $selectedPathTextBox.AccessibleName = 'Selected path'
    $selectedPathTextBox.Margin = New-DupliViewPadding 0 1 0 3
    [void] $detailPanel.Controls.Add($selectedPathTextBox, 0, 2)

    $pathsListView = New-Object System.Windows.Forms.ListView
    $pathsListView.Dock = 'Fill'
    $pathsListView.View = [System.Windows.Forms.View]::Details
    $pathsListView.FullRowSelect = $true
    $pathsListView.MultiSelect = $false
    $pathsListView.HideSelection = $false
    $pathsListView.ShowItemToolTips = $true
    $pathsListView.AccessibleName = 'Matching paths in the selected group'
    $pathsListView.AccessibleDescription = 'These paths have identical contents, but names and dates may differ. DupliView does not choose which copy to keep. Double-click a path to open its folder.'
    [void] $pathsListView.Columns.Add('Path', 300)
    [void] $pathsListView.Columns.Add('Modified', 120)
    $pathsListView.Add_SizeChanged({
        param($sender, $eventArgs)

        $availableWidth = $sender.ClientSize.Width - $sender.Columns[1].Width - 8
        if ($availableWidth -gt 200) {
            $sender.Columns[0].Width = $availableWidth
        }
    })
    [void] $detailPanel.Controls.Add($pathsListView, 0, 3)

    $pathActionsPanel = New-Object System.Windows.Forms.FlowLayoutPanel
    $pathActionsPanel.Dock = 'Fill'
    $pathActionsPanel.FlowDirection = 'LeftToRight'
    $pathActionsPanel.WrapContents = $true
    $pathActionsPanel.AutoSize = $true
    $pathActionsPanel.Margin = New-DupliViewPadding 0 4 0 0
    [void] $detailPanel.Controls.Add($pathActionsPanel, 0, 4)

    $copyPathsButton = New-DupliViewButton -Text 'Copy &group paths' -Width 132
    $showFolderButton = New-DupliViewButton -Text 'Show &folder' -Width 108
    $showFolderButton.Enabled = $false
    [void] $pathActionsPanel.Controls.Add($copyPathsButton)
    [void] $pathActionsPanel.Controls.Add($showFolderButton)

    $pathHintLabel = New-DupliViewTextLabel -Text 'Select a group to see its matching paths.' -Muted -Wrap -MaxWidth 360
    [void] $detailPanel.Controls.Add($pathHintLabel, 0, 5)

    $locationsTab = New-Object System.Windows.Forms.TabPage
    $locationsTab.Text = 'By location'
    $locationsTab.Padding = New-DupliViewPadding 8 8 8 8
    $locationsTab.UseVisualStyleBackColor = $true
    [void] $tabs.TabPages.Add($locationsTab)

    $locationsTabLayout = New-Object System.Windows.Forms.TableLayoutPanel
    $locationsTabLayout.Dock = 'Fill'
    $locationsTabLayout.ColumnCount = 1
    $locationsTabLayout.RowCount = 3
    Add-DupliViewColumnStyle -Layout $locationsTabLayout -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
    Add-DupliViewRowStyle -Layout $locationsTabLayout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $locationsTabLayout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $locationsTabLayout -SizeType ([System.Windows.Forms.SizeType]::Percent) -Height 100
    [void] $locationsTab.Controls.Add($locationsTabLayout)

    $locationHeader = New-Object System.Windows.Forms.FlowLayoutPanel
    $locationHeader.Dock = 'Fill'
    $locationHeader.AutoSize = $true
    $locationHeader.FlowDirection = 'LeftToRight'
    $locationHeader.WrapContents = $true
    $locationHeader.Margin = New-DupliViewPadding 0 0 0 4
    [void] $locationsTabLayout.Controls.Add($locationHeader, 0, 0)

    $locationGroupByLabel = New-DupliViewTextLabel -Text 'Summarize by'
    $locationGroupByLabel.Margin = New-DupliViewPadding 0 8 8 0
    [void] $locationHeader.Controls.Add($locationGroupByLabel)

    $locationGroupByComboBox = New-Object System.Windows.Forms.ComboBox
    $locationGroupByComboBox.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList
    $locationGroupByComboBox.Width = 150
    $locationGroupByComboBox.Font = $script:DupliViewBaseFont
    $locationGroupByComboBox.Margin = New-DupliViewPadding 0 4 12 0
    $locationGroupByComboBox.AccessibleName = 'Summarize locations by drive or folder'
    [void] $locationGroupByComboBox.Items.AddRange(@('Drive or share', 'Folder'))
    $locationGroupByComboBox.SelectedIndex = 0
    [void] $locationHeader.Controls.Add($locationGroupByComboBox)

    $locationDrillButton = New-DupliViewButton -Text 'Show matching groups' -Width 164
    [void] $locationHeader.Controls.Add($locationDrillButton)

    $locationNoteLabel = New-DupliViewTextLabel -Text 'Matching-path sizes overlap between locations. They are not additive, and they are not guaranteed recoverable storage.' -Muted -Wrap -MaxWidth 900
    $locationNoteLabel.Margin = New-DupliViewPadding 0 0 0 6
    [void] $locationsTabLayout.Controls.Add($locationNoteLabel, 0, 1)

    $locationGrid = New-Object System.Windows.Forms.DataGridView
    $locationGrid.Dock = 'Fill'
    $locationGrid.VirtualMode = $true
    $locationGrid.AllowUserToAddRows = $false
    $locationGrid.ReadOnly = $true
    $locationGrid.StandardTab = $true
    $locationGrid.MultiSelect = $false
    $locationGrid.SelectionMode = [System.Windows.Forms.DataGridViewSelectionMode]::FullRowSelect
    $locationGrid.RowHeadersVisible = $false
    $locationGrid.AutoSizeColumnsMode = [System.Windows.Forms.DataGridViewAutoSizeColumnsMode]::Fill
    $locationGrid.ColumnHeadersHeightSizeMode = [System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode]::DisableResizing
    $locationGrid.ColumnHeadersHeight = 30
    $locationGrid.RowTemplate.Height = 28
    $locationGrid.BackgroundColor = [System.Drawing.SystemColors]::Window
    $locationGrid.GridColor = [System.Drawing.SystemColors]::ControlDark
    $locationGrid.CellBorderStyle = [System.Windows.Forms.DataGridViewCellBorderStyle]::SingleHorizontal
    $locationGrid.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
    $locationGrid.AccessibleName = 'Locations with matching paths'
    [void] $locationsTabLayout.Controls.Add($locationGrid, 0, 2)

    $locationColumns = @(
        @{ Name = 'Location'; Header = 'Location'; Weight = 45; Align = 'MiddleLeft' },
        @{ Name = 'Kind'; Header = 'Type'; Weight = 14; Align = 'MiddleLeft' },
        @{ Name = 'Paths'; Header = 'Matching paths'; Weight = 14; Align = 'MiddleRight' },
        @{ Name = 'Bytes'; Header = 'Matching-path size'; Weight = 17; Align = 'MiddleRight' },
        @{ Name = 'Groups'; Header = 'Duplicate groups'; Weight = 14; Align = 'MiddleRight' }
    )

    foreach ($columnDefinition in $locationColumns) {
        $column = New-Object System.Windows.Forms.DataGridViewTextBoxColumn
        $column.Name = $columnDefinition.Name
        $column.HeaderText = $columnDefinition.Header
        $column.FillWeight = $columnDefinition.Weight
        $column.SortMode = [System.Windows.Forms.DataGridViewColumnSortMode]::NotSortable
        $column.DefaultCellStyle.Alignment = $columnDefinition.Align
        [void] $locationGrid.Columns.Add($column)
    }

    $coverageTab = New-Object System.Windows.Forms.TabPage
    $coverageTab.Text = 'Coverage'
    $coverageTab.Padding = New-DupliViewPadding 8 8 8 8
    $coverageTab.UseVisualStyleBackColor = $true
    [void] $tabs.TabPages.Add($coverageTab)

    $coverageLayout = New-Object System.Windows.Forms.TableLayoutPanel
    $coverageLayout.Dock = 'Fill'
    $coverageLayout.ColumnCount = 1
    $coverageLayout.RowCount = 3
    Add-DupliViewColumnStyle -Layout $coverageLayout -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
    Add-DupliViewRowStyle -Layout $coverageLayout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $coverageLayout -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewRowStyle -Layout $coverageLayout -SizeType ([System.Windows.Forms.SizeType]::Percent) -Height 100
    [void] $coverageTab.Controls.Add($coverageLayout)

    $coverageWarningLabel = New-DupliViewInfoBanner -Text '' -Warning
    $coverageWarningLabel.Visible = $false
    $coverageWarningLabel.Margin = New-DupliViewPadding 0 0 0 6
    [void] $coverageLayout.Controls.Add($coverageWarningLabel, 0, 0)

    $coverageNoteLabel = New-DupliViewTextLabel -Text 'Coverage separates intentional exclusions from access errors and files that could not be read. Windows does not report how many files are below an inaccessible folder, so those totals are unknown, not zero.' -Muted -Wrap -MaxWidth 950
    $coverageNoteLabel.Margin = New-DupliViewPadding 0 0 0 6
    [void] $coverageLayout.Controls.Add($coverageNoteLabel, 0, 1)

    $coverageGrid = New-Object System.Windows.Forms.DataGridView
    $coverageGrid.Dock = 'Fill'
    $coverageGrid.AllowUserToAddRows = $false
    $coverageGrid.AllowUserToDeleteRows = $false
    $coverageGrid.ReadOnly = $true
    $coverageGrid.StandardTab = $true
    $coverageGrid.RowHeadersVisible = $false
    $coverageGrid.SelectionMode = [System.Windows.Forms.DataGridViewSelectionMode]::FullRowSelect
    $coverageGrid.AutoSizeColumnsMode = [System.Windows.Forms.DataGridViewAutoSizeColumnsMode]::Fill
    $coverageGrid.ColumnHeadersHeightSizeMode = [System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode]::DisableResizing
    $coverageGrid.ColumnHeadersHeight = 30
    $coverageGrid.RowTemplate.Height = 26
    $coverageGrid.BackgroundColor = [System.Drawing.SystemColors]::Window
    $coverageGrid.GridColor = [System.Drawing.SystemColors]::ControlDark
    $coverageGrid.CellBorderStyle = [System.Windows.Forms.DataGridViewCellBorderStyle]::SingleHorizontal
    $coverageGrid.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
    $coverageGrid.AccessibleName = 'Scan coverage details'
    [void] $coverageLayout.Controls.Add($coverageGrid, 0, 2)

    $coverageColumns = @(
        @{ Name = 'Category'; Header = 'Category'; Weight = 16 },
        @{ Name = 'Item'; Header = 'Item'; Weight = 24 },
        @{ Name = 'Value'; Header = 'Value'; Weight = 12 },
        @{ Name = 'Detail'; Header = 'What it means'; Weight = 48 }
    )

    foreach ($columnDefinition in $coverageColumns) {
        $column = New-Object System.Windows.Forms.DataGridViewTextBoxColumn
        $column.Name = $columnDefinition.Name
        $column.HeaderText = $columnDefinition.Header
        $column.FillWeight = $columnDefinition.Weight
        $column.SortMode = [System.Windows.Forms.DataGridViewColumnSortMode]::NotSortable
        [void] $coverageGrid.Columns.Add($column)
    }

    $reportRow = New-Object System.Windows.Forms.TableLayoutPanel
    $reportRow.Dock = 'Fill'
    $reportRow.AutoSize = $true
    $reportRow.AutoSizeMode = [System.Windows.Forms.AutoSizeMode]::GrowAndShrink
    $reportRow.ColumnCount = 2
    $reportRow.RowCount = 1
    Add-DupliViewColumnStyle -Layout $reportRow -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    Add-DupliViewColumnStyle -Layout $reportRow -SizeType ([System.Windows.Forms.SizeType]::Percent) -Width 100
    Add-DupliViewRowStyle -Layout $reportRow -SizeType ([System.Windows.Forms.SizeType]::AutoSize)
    $reportRow.Margin = New-DupliViewPadding 0 8 0 0
    [void] $content.Controls.Add($reportRow, 0, 6)

    $reportPathLabel = New-DupliViewTextLabel -Text 'Report file'
    $reportPathLabel.Font = New-DupliViewFont -Size $script:DupliViewBaseFont.Size -Style ([System.Drawing.FontStyle]::Bold)
    $reportPathLabel.Margin = New-DupliViewPadding 0 8 8 0
    [void] $reportRow.Controls.Add($reportPathLabel, 0, 0)

    $reportPathTextBox = New-Object System.Windows.Forms.TextBox
    $reportPathTextBox.Dock = 'Fill'
    $reportPathTextBox.ReadOnly = $true
    $reportPathTextBox.Font = $script:DupliViewBaseFont
    $reportPathTextBox.BackColor = [System.Drawing.SystemColors]::Window
    $reportPathTextBox.ForeColor = [System.Drawing.SystemColors]::WindowText
    $reportPathTextBox.AccessibleName = 'Report file path'
    $reportPathTextBox.Margin = New-DupliViewPadding 0 2 0 0
    [void] $reportRow.Controls.Add($reportPathTextBox, 1, 0)

    $layoutTimer = New-Object System.Windows.Forms.Timer
    $layoutTimer.Interval = 60
    $layoutTimer.Add_Tick({
        param($sender, $eventArgs)

        $sender.Stop()
        $state = $script:DupliViewResultsState
        if ($state) {
            Invoke-DupliViewResultsRelayout -Context $state.Context
        }
    })

    $context = [pscustomobject] @{
        Panel = $panel
        Content = $content
        LayoutTimer = $layoutTimer
        HeadingLabel = $headingLabel
        SubtitleLabel = $subtitleLabel
        BannerPanel = $bannerPanel
        BannerLabel = $bannerLabel
        BannerActionButton = $bannerActionButton
        MetricsPanel = $metricsPanel
        CompactMetricsLabel = $compactMetricsLabel
        GroupCountValueLabel = $groupCountValueLabel
        ExtraPathsValueLabel = $extraPathsValueLabel
        ExtraSizeValueLabel = $extraSizeValueLabel
        ComparedValueLabel = $comparedValueLabel
        Tabs = $tabs
        GroupsTab = $groupsTab
        LocationsTab = $locationsTab
        CoverageTab = $coverageTab
        SearchTextBox = $searchTextBox
        DriveFilterComboBox = $driveFilterComboBox
        SortComboBox = $sortComboBox
        ClearFiltersButton = $clearFiltersButton
        FilterCountLabel = $filterCountLabel
        NoMatchesLabel = $noMatchesLabel
        GroupsGrid = $groupsGrid
        SplitContainer = $splitContainer
        GroupDetailTitleLabel = $groupDetailTitleLabel
        GroupDetailMetaLabel = $groupDetailMetaLabel
        PathHintLabel = $pathHintLabel
        SelectedPathTextBox = $selectedPathTextBox
        PathsListView = $pathsListView
        CopyPathsButton = $copyPathsButton
        ShowFolderButton = $showFolderButton
        LocationGroupByComboBox = $locationGroupByComboBox
        LocationDrillButton = $locationDrillButton
        LocationGrid = $locationGrid
        CoverageWarningLabel = $coverageWarningLabel
        CoverageGrid = $coverageGrid
        ReportPathTextBox = $reportPathTextBox
        ReportRow = $reportRow
    }

    return $context
}

function Set-DupliViewResultsData {
    param(
        [Parameter(Mandatory = $true)]
        $Context,

        $ScanResult,

        [string] $ReportPath,

        [string] $ErrorReportPath,

        [string[]] $RequestedLocations,

        $Settings,

        [string] $OutcomeState,

        [string] $Heading,

        [string] $Subtitle,

        [string] $BannerText,

        [string] $ErrorMessage,

        [int64] $ElapsedSeconds = 0,

        [DateTime] $FinishedAt = (Get-Date)
    )

    $records = @()
    if ($ScanResult) {
        $records = @($ScanResult.DuplicateRecords)
    }

    $groups = @(Get-DupliViewGroupModels -Records $records)
    $metrics = Get-DupliViewScanMetrics -Groups $groups
    $coverage = Get-DupliViewCoverageModel -ScanResult $ScanResult -ReportPath $ReportPath -ErrorReportPath $ErrorReportPath -RequestedLocations $RequestedLocations -Settings $Settings

    $state = [pscustomobject] @{
        Context = $Context
        ScanResult = $ScanResult
        Groups = $groups
        Metrics = $metrics
        OutcomeState = $OutcomeState
        FolderFilter = ''
        ReportPath = $ReportPath
        ErrorReportPath = $ErrorReportPath
        Coverage = $coverage
        RequestedLocations = @($RequestedLocations)
        Settings = $Settings
        LocationSummaries = @()
        SelectedGroup = $null
        SelectedPath = $null
        FilteredGroups = @()
        ElapsedSeconds = $ElapsedSeconds
        FinishedAt = $FinishedAt
    }

    $Context.HeadingLabel.Text = $Heading
    $Context.SubtitleLabel.Text = $Subtitle
    $Context.GroupCountValueLabel.Text = ('{0:N0}' -f $metrics.GroupCount)
    $Context.ExtraPathsValueLabel.Text = ('{0:N0}' -f $metrics.ExtraPathCount)
    $Context.ExtraSizeValueLabel.Text = $metrics.ExtraBytesText
    $Context.ComparedValueLabel.Text = ('{0:N0}' -f $(if ($ScanResult) { [int64] $ScanResult.HashedFileCount } else { 0 }))
    $Context.CompactMetricsLabel.Text = ('{0} duplicate groups  |  {1} extra paths  |  {2} estimated extra copy size  |  {3} files compared' -f $Context.GroupCountValueLabel.Text, $Context.ExtraPathsValueLabel.Text, $Context.ExtraSizeValueLabel.Text, $Context.ComparedValueLabel.Text)

    if (-not [string]::IsNullOrWhiteSpace($BannerText)) {
        $Context.BannerPanel.Visible = $true
        $Context.BannerLabel.Text = $BannerText

        if ($OutcomeState -eq 'CompleteWithWarnings' -or $OutcomeState -eq 'NoDuplicatesWithWarnings' -or $coverage.HasWarnings) {
            $Context.BannerPanel.BackColor = [System.Drawing.SystemColors]::Info
            $Context.BannerLabel.BackColor = [System.Drawing.SystemColors]::Info
            $Context.BannerLabel.ForeColor = [System.Drawing.SystemColors]::InfoText
            $Context.BannerActionButton.Visible = $true
        }
        elseif ($OutcomeState -eq 'Failed' -or $OutcomeState -eq 'ReportFailed') {
            $Context.BannerPanel.BackColor = [System.Drawing.SystemColors]::Control
            $Context.BannerLabel.BackColor = [System.Drawing.SystemColors]::Control
            $Context.BannerLabel.ForeColor = [System.Drawing.SystemColors]::WindowText
            $Context.BannerActionButton.Visible = $false
        }
        else {
            $Context.BannerPanel.BackColor = [System.Drawing.SystemColors]::Control
            $Context.BannerLabel.BackColor = [System.Drawing.SystemColors]::Control
            $Context.BannerLabel.ForeColor = [System.Drawing.SystemColors]::WindowText
            $Context.BannerActionButton.Visible = $false
        }

        if (-not [string]::IsNullOrWhiteSpace($ErrorMessage)) {
            $Context.BannerLabel.Text = $ErrorMessage
        }
    }
    else {
        $Context.BannerPanel.Visible = $false
        $Context.BannerLabel.Text = ''
    }

    $Context.ReportRow.Visible = -not [string]::IsNullOrWhiteSpace($ReportPath)
    $Context.ReportPathTextBox.Text = [string] $ReportPath

    $Context.SortComboBox.SelectedIndex = 0
    $Context.SearchTextBox.Text = ''
    $driveOptions = @(Get-DupliViewDriveFilterOptions -Groups $groups)
    $Context.DriveFilterComboBox.Items.Clear()
    [void] $Context.DriveFilterComboBox.Items.AddRange([object[]] $driveOptions)
    if ($Context.DriveFilterComboBox.Items.Count -gt 0) {
        $Context.DriveFilterComboBox.SelectedIndex = 0
    }

    $Context.LocationGroupByComboBox.SelectedIndex = 0
    Update-DupliViewLocationSummaries -State $state

    $Context.CoverageGrid.Rows.Clear()
    foreach ($row in $coverage.Rows) {
        [void] $Context.CoverageGrid.Rows.Add($row.Category, $row.Item, $row.Value, $row.Detail)
    }

    if ($coverage.HasWarnings) {
        $Context.CoverageWarningLabel.Text = ('Coverage warnings: {0}' -f ($coverage.Warnings -join ' '))
        $Context.CoverageWarningLabel.Visible = $true
    }
    else {
        $Context.CoverageWarningLabel.Text = 'No coverage warnings were recorded.'
        $Context.CoverageWarningLabel.Visible = $false
    }

    Clear-DupliViewGroupSelection -State $state
    Update-DupliViewResultsFilter -State $state
    if ($state.FilteredGroups.Count -gt 0) {
        $Context.GroupsGrid.CurrentCell = $Context.GroupsGrid.Rows[0].Cells[0]
        Select-DupliViewGroupAtRow -State $state -RowIndex 0
    }
    $Context.Tabs.SelectedIndex = 0
    return $state
}

function Update-DupliViewResultsFilter {
    param(
        [Parameter(Mandatory = $true)]
        $State
    )

    $context = $State.Context
    $driveSelection = if ($context.DriveFilterComboBox.SelectedItem) { [string] $context.DriveFilterComboBox.SelectedItem } else { 'All drives' }
    $sortSelection = if ($context.SortComboBox.SelectedItem) { [string] $context.SortComboBox.SelectedItem } else { 'Largest extra size' }
    $searchText = [string] $context.SearchTextBox.Text
    $folderFilter = ''
    if ($State.PSObject.Properties['FolderFilter'] -and -not [string]::IsNullOrWhiteSpace([string] $State.FolderFilter)) {
        if ([string]::Equals($searchText.Trim(), ([string] $State.FolderFilter).Trim(), [System.StringComparison]::OrdinalIgnoreCase)) {
            $folderFilter = [string] $State.FolderFilter
        }
        else {
            $State.FolderFilter = ''
        }
    }

    $State.FilteredGroups = @(
        Select-DupliViewGroups `
            -Groups $State.Groups `
            -Search $searchText `
            -Drive $driveSelection `
            -Folder $folderFilter `
            -Sort $sortSelection
    )

    $context.GroupsGrid.RowCount = $State.FilteredGroups.Count
    $context.GroupsGrid.Invalidate()
    $context.NoMatchesLabel.Visible = ($State.FilteredGroups.Count -eq 0 -and $State.Groups.Count -gt 0)
    Update-DupliViewResultsFilterCount -Context $context

    if ($State.FilteredGroups.Count -eq 0) {
        Clear-DupliViewGroupSelection -State $State
        return
    }

    $selectedRow = -1
    if ($State.SelectedGroup) {
        for ($rowIndex = 0; $rowIndex -lt $State.FilteredGroups.Count; $rowIndex++) {
            if ([object]::ReferenceEquals($State.FilteredGroups[$rowIndex], $State.SelectedGroup)) {
                $selectedRow = $rowIndex
                break
            }
        }
    }

    if ($selectedRow -lt 0) {
        $selectedRow = 0
    }

    $State.Context.GroupsGrid.CurrentCell = $State.Context.GroupsGrid.Rows[$selectedRow].Cells[0]
    Select-DupliViewGroupAtRow -State $State -RowIndex $selectedRow
}

function Update-DupliViewResultsFilterCount {
    param(
        [Parameter(Mandatory = $true)]
        $Context
    )

    $state = $script:DupliViewResultsState
    if (-not $state) {
        return
    }

    $compact = $Context.Panel.ClientSize.Height -lt 540
    $isFiltered = $state.FilteredGroups.Count -ne $state.Groups.Count
    if ($compact) {
        $Context.FilterCountLabel.Text = if ($isFiltered) {
            ('{0:N0} of {1:N0}' -f $state.FilteredGroups.Count, $state.Groups.Count)
        }
        else {
            ('{0:N0} groups' -f $state.Groups.Count)
        }
    }
    else {
        $Context.FilterCountLabel.Text = ('Showing {0:N0} of {1:N0} groups' -f $state.FilteredGroups.Count, $state.Groups.Count)
    }
}

function Invoke-DupliViewResultsRelayout {
    param(
        [Parameter(Mandatory = $true)]
        $Context
    )

    if ($Context.Content) {
        $Context.Content.SuspendLayout()
        $Context.Content.ResumeLayout($true)
        $Context.Content.PerformLayout()
    }
    if ($Context.Panel) {
        $Context.Panel.PerformLayout()
    }
}

function Update-DupliViewResultsLayout {
    param(
        [Parameter(Mandatory = $true)]
        $Context
    )

    $split = $Context.SplitContainer
    $compactSummary = $Context.Panel.ClientSize.Height -lt 540
    $metricsInLayout = $Context.Content.Controls.Contains($Context.MetricsPanel)
    $compactInLayout = $Context.Content.Controls.Contains($Context.CompactMetricsLabel)
    $layoutChanged = $false

    # Removing the unused summary from the layout is more reliable than
    # hiding it: TableLayoutPanel can keep an AutoSize row at the old height
    # after its only child becomes invisible.
    if ($compactSummary -and $metricsInLayout) {
        $Context.Content.Controls.Remove($Context.MetricsPanel)
        $layoutChanged = $true
    }
    elseif (-not $compactSummary -and -not $metricsInLayout) {
        $Context.Content.Controls.Add($Context.MetricsPanel, 0, 3)
        $layoutChanged = $true
    }

    if ($compactSummary -and -not $compactInLayout) {
        $Context.CompactMetricsLabel.Visible = $true
        $Context.Content.Controls.Add($Context.CompactMetricsLabel, 0, 4)
        $layoutChanged = $true
    }
    elseif (-not $compactSummary -and $compactInLayout) {
        $Context.Content.Controls.Remove($Context.CompactMetricsLabel)
        $Context.CompactMetricsLabel.Visible = $false
        $layoutChanged = $true
    }

    Update-DupliViewResultsFilterCount -Context $Context

    $width = $split.Width
    if ($width -lt 800) {
        $Context.Content.PerformLayout()
        return
    }

    $distance = [int] [math]::Round($width * 0.60)
    $maximum = $width - 320
    if ($distance -gt $maximum) { $distance = $maximum }
    if ($distance -lt 460) { $distance = 460 }
    if ($distance -ne $split.SplitterDistance) {
        $split.SplitterDistance = $distance
    }

    # The results area is only about 250 pixels tall at the minimum window
    # size. The metadata and hint rows would leave the path list with barely
    # two rows, so collapse them when space is short.
    $compact = $split.Height -lt 300
    $Context.GroupDetailMetaLabel.Visible = -not $compact
    $Context.PathHintLabel.Visible = -not $compact
    $Context.Content.PerformLayout()

    # Resize notifications can arrive while the layout engine is suspended.
    # Run one more pass after the current message so a removed summary row
    # actually collapses before the next paint.
    if ($layoutChanged -and $Context.LayoutTimer) {
        $Context.LayoutTimer.Stop()
        $Context.LayoutTimer.Start()
    }
}

function Set-DupliViewSelectedPathPreview {
    param(
        [Parameter(Mandatory = $true)]
        $Context,

        $PathRecord
    )

    if ($null -eq $PathRecord) {
        $Context.SelectedPathTextBox.Text = 'Select a path. No copy is the original.'
        $Context.SelectedPathTextBox.ForeColor = [System.Drawing.SystemColors]::GrayText
        return
    }

    $Context.SelectedPathTextBox.Text = [string] $PathRecord.FullPath
    $Context.SelectedPathTextBox.ForeColor = [System.Drawing.SystemColors]::WindowText
    $Context.SelectedPathTextBox.SelectionStart = 0
    $Context.SelectedPathTextBox.SelectionLength = 0
}

function Clear-DupliViewGroupSelection {
    param(
        [Parameter(Mandatory = $true)]
        $State
    )

    $State.SelectedGroup = $null
    $State.SelectedPath = $null
    $context = $State.Context
    $context.GroupsGrid.ClearSelection()

    try {
        $context.GroupsGrid.CurrentCell = $null
    }
    catch {
    }

    $context.GroupDetailTitleLabel.Text = 'Select a group to see every matching path.'
    $context.GroupDetailMetaLabel.Text = ''
    $context.PathHintLabel.Text = 'Select a group to see its matching paths.'
    Set-DupliViewSelectedPathPreview -Context $context -PathRecord $null
    $context.PathsListView.Items.Clear()
    $context.ShowFolderButton.Enabled = $false
    $context.CopyPathsButton.Enabled = $false
}

function Select-DupliViewGroupAtRow {
    param(
        [Parameter(Mandatory = $true)]
        $State,

        [int] $RowIndex
    )

    if ($RowIndex -lt 0 -or $RowIndex -ge $State.FilteredGroups.Count) {
        Clear-DupliViewGroupSelection -State $State
        return
    }

    $group = $State.FilteredGroups[$RowIndex]
    $State.SelectedGroup = $group
    $State.SelectedPath = $null
    $context = $State.Context

    $context.GroupDetailTitleLabel.Text = ('{0}  |  {1}' -f $group.FileName, $group.SizeText)
    $context.GroupDetailMetaLabel.Text = ('{0} matching paths. {1:N0} extra. Extra-copy estimate: {2}. Identical contents; names and dates may differ. No copy is the original.' -f $group.CopyCount, $group.ExtraPathCount, $group.ExtraBytesText)
    $context.PathHintLabel.Text = 'Double-click a path to open its folder.'
    Set-DupliViewSelectedPathPreview -Context $context -PathRecord $null
    $context.PathsListView.Items.Clear()

    foreach ($pathRecord in @($group.PathRecords)) {
        $listItem = New-Object System.Windows.Forms.ListViewItem -ArgumentList ([string] $pathRecord.FullPath)
        [void] $listItem.SubItems.Add([string]::Format('{0:g}', $pathRecord.LastModified))
        $listItem.ToolTipText = [string] $pathRecord.FullPath
        $listItem.Tag = $pathRecord
        [void] $context.PathsListView.Items.Add($listItem)
    }

    $context.CopyPathsButton.Enabled = $group.CopyCount -gt 0
    $context.ShowFolderButton.Enabled = $false
}

function Get-DupliViewGroupCellText {
    param(
        [Parameter(Mandatory = $true)]
        $State,

        [int] $RowIndex,

        [int] $ColumnIndex
    )

    if ($RowIndex -lt 0 -or $RowIndex -ge $State.FilteredGroups.Count) {
        return ''
    }

    $group = $State.FilteredGroups[$RowIndex]

    switch ($ColumnIndex) {
        0 { return ('{0:N0}' -f ($RowIndex + 1)) }
        1 { return $group.FileName }
        2 { return $group.SizeText }
        3 { return ('{0:N0}' -f $group.CopyCount) }
        4 { return $group.ExtraBytesText }
        5 { return ($group.Drives -join ', ') }
        default { return '' }
    }
}

function Update-DupliViewLocationSummaries {
    param(
        [Parameter(Mandatory = $true)]
        $State
    )

    $context = $State.Context
    $groupBy = if ($context.LocationGroupByComboBox.SelectedIndex -eq 1) { 'Folder' } else { 'Drive' }
    $records = @()
    if ($State.ScanResult) {
        $records = @($State.ScanResult.DuplicateRecords)
    }

    $State.LocationSummaries = @(Get-DupliViewLocationSummaries -Records $records -GroupBy $groupBy)
    $context.LocationGrid.RowCount = $State.LocationSummaries.Count
    $context.LocationGrid.Invalidate()
}

function Get-DupliViewLocationCellText {
    param(
        [Parameter(Mandatory = $true)]
        $State,

        [int] $RowIndex,

        [int] $ColumnIndex
    )

    if ($RowIndex -lt 0 -or $RowIndex -ge $State.LocationSummaries.Count) {
        return ''
    }

    $summary = $State.LocationSummaries[$RowIndex]

    switch ($ColumnIndex) {
        0 { return [string] $summary.Location }
        1 { return [string] $summary.Kind }
        2 { return ('{0:N0}' -f $summary.MatchingPathCount) }
        3 { return [string] $summary.MatchingBytesText }
        4 { return ('{0:N0}' -f $summary.GroupCount) }
        default { return '' }
    }
}
