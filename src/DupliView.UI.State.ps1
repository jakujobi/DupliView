# Pure UI state, validation, formatting, and result metrics.
# This file must not load or create WinForms controls. It is safe to test
# without a desktop session and keeps policy out of event handlers.

$script:DupliViewUiPhaseOrder = @(
    'Preparing',
    'Discovering',
    'GroupingBySize',
    'Hashing',
    'GroupingByHash',
    'WritingReport'
)

$script:DupliViewUiDisplayPhases = @(
    [pscustomobject] @{ Name = 'Discovering files'; Phases = @('Preparing', 'Discovering') },
    [pscustomobject] @{ Name = 'Grouping by size'; Phases = @('GroupingBySize') },
    [pscustomobject] @{ Name = 'Comparing contents'; Phases = @('Hashing', 'GroupingByHash') },
    [pscustomobject] @{ Name = 'Writing report'; Phases = @('WritingReport') }
)

function New-DupliViewDefaultSettings {
    param(
        [Parameter(Mandatory = $true)]
        [string] $DefaultExportFolder,

        [string] $HashAlgorithm = 'SHA256',

        [string[]] $CsvColumns
    )

    return [pscustomobject] [ordered] @{
        ExportFolder = $DefaultExportFolder
        MinimumSizeMB = [double] 0
        SkipEmptyFiles = $true
        CreateErrorLog = $false
        IncludeHiddenFiles = $false
        IncludeSystemFiles = $false
        IncludeOfficeLockFiles = $false
        HashAlgorithm = $HashAlgorithm
        CsvColumns = @($CsvColumns)
    }
}

function Get-DupliViewLocationKind {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Path
    )

    $trimmedPath = $Path.Trim()

    if ($trimmedPath -match '^[\\/]{2}') {
        return 'Network'
    }

    if ($trimmedPath -match '^[A-Za-z]:[\\/]?$') {
        return 'Drive'
    }

    return 'Folder'
}

function ConvertTo-DupliViewComparablePath {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Path
    )

    $trimmedPath = $Path.Trim()

    if ($trimmedPath -match '^[A-Za-z]:$') {
        return ('{0}:\' -f $Matches[0].Substring(0, 1).ToUpperInvariant())
    }

    if ($trimmedPath -match '^[A-Za-z]:\\$') {
        return $trimmedPath.ToUpperInvariant()
    }

    if ($trimmedPath -match '^[\\/]{2}$') {
        return $trimmedPath
    }

    return $trimmedPath.TrimEnd([char[]] @('\', '/'))
}

function Get-DupliViewOverlapWarnings {
    param(
        [string[]] $Locations
    )

    $warnings = New-Object System.Collections.ArrayList
    $entries = New-Object System.Collections.ArrayList

    foreach ($location in @($Locations)) {
        if ([string]::IsNullOrWhiteSpace($location)) {
            continue
        }

        $comparablePath = ConvertTo-DupliViewComparablePath -Path $location
        $isDuplicate = $false
        foreach ($entry in $entries) {
            if ([string]::Equals($entry.Comparable, $comparablePath, [System.StringComparison]::OrdinalIgnoreCase)) {
                $isDuplicate = $true
                break
            }
        }

        if (-not $isDuplicate) {
            [void] $entries.Add([pscustomobject] @{
                Original = [string] $location
                Comparable = [string] $comparablePath
            })
        }
    }

    for ($parentIndex = 0; $parentIndex -lt $entries.Count; $parentIndex++) {
        for ($childIndex = 0; $childIndex -lt $entries.Count; $childIndex++) {
            if ($parentIndex -eq $childIndex) {
                continue
            }

            $parentPath = [string] $entries[$parentIndex].Comparable
            $childPath = [string] $entries[$childIndex].Comparable

            $parentPrefix = $parentPath
            if (-not $parentPrefix.EndsWith('\')) {
                $parentPrefix += '\'
            }

            if ($childPath.StartsWith($parentPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
                $parentOriginal = [string] $entries[$parentIndex].Original
                $childOriginal = [string] $entries[$childIndex].Original
                [void] $warnings.Add([pscustomobject] @{
                    Parent = $parentOriginal
                    Child = $childOriginal
                    Message = ('{0} is inside {1}. Files below the folder are counted once, but both roots appear in the report and coverage.' -f $childOriginal, $parentOriginal)
                })
            }
        }
    }

    return @($warnings)
}

function Get-DupliViewAdvancedSummary {
    param(
        [Parameter(Mandatory = $true)]
        $Settings
    )

    $included = New-Object System.Collections.ArrayList
    $excluded = New-Object System.Collections.ArrayList

    if ($Settings.IncludeHiddenFiles) { [void] $included.Add('hidden files') } else { [void] $excluded.Add('hidden files') }
    if ($Settings.IncludeSystemFiles) { [void] $included.Add('System files') } else { [void] $excluded.Add('System files') }
    if ($Settings.IncludeOfficeLockFiles) { [void] $included.Add('Office lock files') } else { [void] $excluded.Add('Office lock files') }

    if ($included.Count -eq 0) {
        $parts = @('Skips hidden, System, and Office lock files')
    }
    elseif ($excluded.Count -eq 0) {
        $parts = @('Compares hidden, System, and Office lock files')
    }
    else {
        $parts = @(('Includes {0}; skips {1}' -f ($included -join ', '), ($excluded -join ', ')))
    }

    if ($Settings.SkipEmptyFiles) {
        $parts += 'Skip empty files'
    }
    else {
        $parts += 'Includes empty files'
    }

    $parts += ('Minimum {0:0.##} MB' -f [double] $Settings.MinimumSizeMB)

    if ($Settings.CreateErrorLog) {
        $parts += 'Creates error CSV'
    }

    return ($parts -join ' | ')
}

function Test-DupliViewSetup {
    param(
        [string[]] $Locations,

        [string] $ExportFolder,

        [string[]] $MissingLocations,

        [bool] $ExportFolderExists = $true,

        [bool] $ExportFolderWritable = $true
    )

    $errors = New-Object System.Collections.ArrayList
    $locationList = @($Locations | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })

    if ($locationList.Count -eq 0) {
        [void] $errors.Add('Add at least one drive, folder, or network path.')
    }

    if ($MissingLocations -and $MissingLocations.Count -gt 0) {
        [void] $errors.Add(('This location is no longer available: {0}' -f ($MissingLocations -join '; ')))
    }

    if ([string]::IsNullOrWhiteSpace($ExportFolder)) {
        [void] $errors.Add('Choose where the report should be saved.')
    }
    elseif (-not $ExportFolderExists) {
        [void] $errors.Add('The report folder no longer exists. Choose another folder.')
    }
    elseif (-not $ExportFolderWritable) {
        [void] $errors.Add('The report folder is not writable. Choose another folder.')
    }

    return [pscustomobject] @{
        CanStart = ($errors.Count -eq 0)
        Errors = @($errors)
    }
}

function New-DupliViewScanArguments {
    param(
        [Parameter(Mandatory = $true)]
        [string[]] $ScanLocations,

        [Parameter(Mandatory = $true)]
        $Settings
    )

    return [pscustomobject] @{
        ScanLocations = @($ScanLocations)
        ExportFolder = [string] $Settings.ExportFolder
        MinimumSizeMB = [double] $Settings.MinimumSizeMB
        SkipEmptyFiles = [bool] $Settings.SkipEmptyFiles
        CreateErrorLog = [bool] $Settings.CreateErrorLog
        IncludeHiddenFiles = [bool] $Settings.IncludeHiddenFiles
        IncludeSystemFiles = [bool] $Settings.IncludeSystemFiles
        IncludeOfficeLockFiles = [bool] $Settings.IncludeOfficeLockFiles
        HashAlgorithm = [string] $Settings.HashAlgorithm
        CsvColumns = @($Settings.CsvColumns)
    }
}

function Format-DupliViewBytes {
    param(
        [int64] $Bytes
    )

    $units = @('B', 'KiB', 'MiB', 'GiB', 'TiB', 'PiB')
    $value = [double] $Bytes
    $unitIndex = 0

    while ([math]::Abs($value) -ge 1024 -and $unitIndex -lt ($units.Count - 1)) {
        $value = $value / 1024
        $unitIndex++
    }

    if ($unitIndex -eq 0) {
        return ('{0:N0} B' -f $value)
    }

    $numberFormat = if ([math]::Abs($value) -lt 10) { 'N2' } else { 'N1' }
    return ('{0} {1}' -f $value.ToString($numberFormat), $units[$unitIndex])
}

function Format-DupliViewElapsed {
    param(
        [TimeSpan] $Elapsed
    )

    if ($Elapsed.TotalHours -ge 1) {
        return ('{0:00}:{1:00}:{2:00}' -f [int] [math]::Floor($Elapsed.TotalHours), $Elapsed.Minutes, $Elapsed.Seconds)
    }

    return ('{0:00}:{1:00}' -f $Elapsed.Minutes, $Elapsed.Seconds)
}

function Get-DupliViewGroupModels {
    param(
        $Records
    )

    $recordList = @($Records)
    if ($recordList.Count -eq 0) {
        return @()
    }

    $groups = New-Object System.Collections.ArrayList

    foreach ($grouping in ($recordList | Group-Object -Property DuplicateGroup)) {
        $groupRecords = @($grouping.Group | Sort-Object -Property FullPath)
        $firstRecord = $groupRecords[0]
        $sizeBytes = [int64] $firstRecord.SizeBytes
        $copyCount = $groupRecords.Count
        $paths = @($groupRecords | ForEach-Object { [string] $_.FullPath })
        $drives = @($groupRecords | ForEach-Object { [string] $_.DriveOrSource } | Sort-Object -Unique)
        $extensions = @($groupRecords | ForEach-Object { [string] $_.FileExtension } | Sort-Object -Unique)
        $searchParts = @($grouping.Name, $firstRecord.FileName) + $paths + $drives + $extensions

        [void] $groups.Add([pscustomobject] [ordered] @{
            GroupId = [string] $grouping.Name
            FileName = [string] $firstRecord.FileName
            Extension = [string] $firstRecord.FileExtension
            SizeBytes = $sizeBytes
            SizeText = Format-DupliViewBytes -Bytes $sizeBytes
            CopyCount = $copyCount
            ExtraPathCount = [int64] ($copyCount - 1)
            ExtraBytes = [int64] (($copyCount - 1) * $sizeBytes)
            ExtraBytesText = Format-DupliViewBytes -Bytes ([int64] (($copyCount - 1) * $sizeBytes))
            MatchingBytes = [int64] ($copyCount * $sizeBytes)
            Paths = $paths
            PathRecords = $groupRecords
            Drives = $drives
            FolderPath = [string] $firstRecord.FolderPath
            LastModified = $firstRecord.LastModified
            SearchText = ($searchParts -join ' ')
        })
    }

    return @($groups | Sort-Object -Property @{ Expression = { $_.ExtraBytes }; Descending = $true }, GroupId)
}

function Get-DupliViewScanMetrics {
    param(
        $Groups
    )

    $groupList = @($Groups)
    $extraPathCount = [int64] 0
    $extraBytes = [int64] 0
    $matchingBytes = [int64] 0
    $matchingPathCount = [int64] 0

    foreach ($group in $groupList) {
        $extraPathCount += [int64] $group.ExtraPathCount
        $extraBytes += [int64] $group.ExtraBytes
        $matchingBytes += [int64] $group.MatchingBytes
        $matchingPathCount += [int64] $group.CopyCount
    }

    return [pscustomobject] @{
        GroupCount = $groupList.Count
        MatchingPathCount = $matchingPathCount
        ExtraPathCount = $extraPathCount
        ExtraBytes = $extraBytes
        ExtraBytesText = Format-DupliViewBytes -Bytes $extraBytes
        MatchingBytes = $matchingBytes
        MatchingBytesText = Format-DupliViewBytes -Bytes $matchingBytes
    }
}

function Get-DupliViewDriveFilterOptions {
    param(
        $Groups
    )

    $drives = @(
        @($Groups) |
            ForEach-Object { $_.Drives } |
            Where-Object { -not [string]::IsNullOrWhiteSpace($_) } |
            Sort-Object -Unique
    )

    return @('All drives') + $drives
}

function Select-DupliViewGroups {
    param(
        $Groups,

        [string] $Search = '',

        [string] $Drive = 'All drives',

        [string] $Folder = '',

        [ValidateSet('Largest extra size', 'Largest file', 'Most copies', 'File name', 'Path')]
        [string] $Sort = 'Largest extra size'
    )

    $groupList = @($Groups)
    $searchText = $Search.Trim()
    $folderText = $Folder.Trim().TrimEnd([char[]] @('\', '/'))

    $filtered = New-Object System.Collections.ArrayList

    foreach ($group in $groupList) {
        if (-not [string]::IsNullOrWhiteSpace($Drive) -and $Drive -ne 'All drives' -and $group.Drives -notcontains $Drive) {
            continue
        }

        if (-not [string]::IsNullOrWhiteSpace($folderText)) {
            $matchesFolder = $false
            foreach ($pathRecord in @($group.PathRecords)) {
                $recordFolder = ([string] $pathRecord.FolderPath).Trim().TrimEnd([char[]] @('\', '/'))
                if ([string]::Equals($recordFolder, $folderText, [System.StringComparison]::OrdinalIgnoreCase)) {
                    $matchesFolder = $true
                    break
                }
            }

            if (-not $matchesFolder) {
                continue
            }
        }

        if (-not [string]::IsNullOrWhiteSpace($searchText)) {
            if ($group.SearchText.IndexOf($searchText, [System.StringComparison]::OrdinalIgnoreCase) -lt 0) {
                continue
            }
        }

        [void] $filtered.Add($group)
    }

    switch ($Sort) {
        'Largest file' {
            return @($filtered | Sort-Object -Property @{ Expression = { $_.SizeBytes }; Descending = $true }, GroupId)
        }
        'Most copies' {
            return @($filtered | Sort-Object -Property @{ Expression = { $_.CopyCount }; Descending = $true }, GroupId)
        }
        'File name' {
            return @($filtered | Sort-Object -Property @{ Expression = { $_.FileName }; Descending = $false }, GroupId)
        }
        'Path' {
            return @($filtered | Sort-Object -Property @{ Expression = { $_.Paths[0] }; Descending = $false }, GroupId)
        }
        default {
            return @($filtered | Sort-Object -Property @{ Expression = { $_.ExtraBytes }; Descending = $true }, GroupId)
        }
    }
}

function Get-DupliViewLocationSummaries {
    param(
        $Records,

        [ValidateSet('Drive', 'Folder')]
        [string] $GroupBy = 'Drive'
    )

    $recordList = @($Records)
    if ($recordList.Count -eq 0) {
        return @()
    }

    $locationProperty = if ($GroupBy -eq 'Folder') { 'FolderPath' } else { 'DriveOrSource' }
    $summaries = New-Object System.Collections.ArrayList

    foreach ($grouping in ($recordList | Group-Object -Property $locationProperty)) {
        $locationRecords = @($grouping.Group)
        $matchingBytes = [int64] 0

        foreach ($record in $locationRecords) {
            $matchingBytes += [int64] $record.SizeBytes
        }

        $location = [string] $grouping.Name
        $kind = if ($GroupBy -eq 'Folder') {
            'Folder'
        }
        elseif ($location -match '^[\\/]{2}') {
            'Network share'
        }
        else {
            'Drive'
        }

        [void] $summaries.Add([pscustomobject] [ordered] @{
            Location = $location
            Kind = $kind
            MatchingPathCount = $locationRecords.Count
            MatchingBytes = $matchingBytes
            MatchingBytesText = Format-DupliViewBytes -Bytes $matchingBytes
            GroupCount = @($locationRecords | Select-Object -ExpandProperty DuplicateGroup -Unique).Count
            RootCount = @($locationRecords | Select-Object -ExpandProperty RootScanned -Unique).Count
        })
    }

    return @($summaries | Sort-Object -Property @{ Expression = { $_.MatchingBytes }; Descending = $true }, Location)
}

function Get-DupliViewPhaseStates {
    param(
        [string] $CurrentPhase,

        [bool] $IsComplete = $false
    )

    $currentIndex = -1
    if (-not [string]::IsNullOrWhiteSpace($CurrentPhase)) {
        $currentIndex = [array]::IndexOf($script:DupliViewUiPhaseOrder, $CurrentPhase)
    }

    $states = New-Object System.Collections.ArrayList

    foreach ($displayPhase in $script:DupliViewUiDisplayPhases) {
        $phaseIndexes = @($displayPhase.Phases | ForEach-Object { [array]::IndexOf($script:DupliViewUiPhaseOrder, $_) })
        $firstPhaseIndex = ($phaseIndexes | Measure-Object -Minimum).Minimum
        $lastPhaseIndex = ($phaseIndexes | Measure-Object -Maximum).Maximum

        $status = 'Waiting'
        if ($IsComplete) {
            $status = 'Done'
        }
        elseif ($currentIndex -gt $lastPhaseIndex) {
            $status = 'Done'
        }
        elseif ($currentIndex -ge $firstPhaseIndex -and $currentIndex -le $lastPhaseIndex) {
            $status = 'In progress'
        }

        [void] $states.Add([pscustomobject] @{
            Name = $displayPhase.Name
            Status = $status
        })
    }

    return @($states)
}

function Get-DupliViewPhaseLabel {
    param(
        [string] $Phase
    )

    switch ($Phase) {
        'Preparing' { return 'Preparing scan' }
        'Discovering' { return 'Discovering files' }
        'GroupingBySize' { return 'Grouping by size' }
        'Hashing' { return 'Comparing contents' }
        'GroupingByHash' { return 'Building duplicate groups' }
        'WritingReport' { return 'Writing report' }
        default { return 'Working' }
    }
}

function Get-DupliViewResultOutcome {
    param(
        [bool] $Succeeded,

        [bool] $Cancelled = $false,

        [int] $GroupCount = 0,

        [int] $WarningCount = 0,

        [bool] $ReportFailed = $false
    )

    if ($Cancelled) {
        return [pscustomobject] @{ State = 'Cancelled'; Heading = 'Scan stopped' }
    }

    if (-not $Succeeded) {
        if ($ReportFailed) {
            return [pscustomobject] @{ State = 'ReportFailed'; Heading = 'The report could not be saved' }
        }

        return [pscustomobject] @{ State = 'Failed'; Heading = 'Scan could not finish' }
    }

    if ($GroupCount -eq 0) {
        if ($WarningCount -gt 0) {
            return [pscustomobject] @{ State = 'NoDuplicatesWithWarnings'; Heading = 'No duplicate files found, with coverage warnings' }
        }

        return [pscustomobject] @{ State = 'NoDuplicates'; Heading = 'No duplicate files found' }
    }

    if ($WarningCount -gt 0) {
        return [pscustomobject] @{ State = 'CompleteWithWarnings'; Heading = 'Scan complete with coverage warnings' }
    }

    return [pscustomobject] @{ State = 'Complete'; Heading = 'Scan complete' }
}

function Get-DupliViewCancelledRunData {
    param(
        $ScanOperation
    )

    $workerResult = $null
    if ($ScanOperation) {
        try {
            $update = Read-DupliViewAsyncScanUpdate -ScanOperation $ScanOperation
            if ($update -and $update.Result) {
                $workerResult = $update.Result
            }
        }
        catch {
            Stop-DupliViewAsyncScan -ScanOperation $ScanOperation
        }
    }

    return [pscustomobject] @{
        ScanResult = $(if ($workerResult) { $workerResult.ScanResult } else { $null })
        ReportPath = $(if ($workerResult) { [string] $workerResult.ReportPath } else { '' })
        ErrorReportPath = $(if ($workerResult) { [string] $workerResult.ErrorReportPath } else { '' })
    }
}

function Get-DupliViewCoverageModel {
    param(
        $ScanResult,

        [string] $ReportPath,

        [string] $ErrorReportPath,

        [string[]] $RequestedLocations,

        $Settings
    )

    $rows = New-Object System.Collections.ArrayList
    $warnings = New-Object System.Collections.ArrayList
    $requestedRoots = @($RequestedLocations)

    $rootResults = @()
    $discoveredFileCount = 0
    $candidateFileCount = 0
    $matchingSizeFileCount = 0
    $hashedFileCount = 0
    $failedHashFileCount = 0
    $duplicateGroupCount = 0
    $errorRecords = @()
    $skippedEmpty = 0
    $skippedMinimum = 0
    $skippedHidden = 0
    $skippedSystem = 0
    $skippedOffice = 0
    $skippedAdvanced = 0

    if ($ScanResult) {
        $rootResults = @($ScanResult.RootResults)
        $discoveredFileCount = [int64] $ScanResult.DiscoveredFileCount
        $candidateFileCount = [int64] $ScanResult.CandidateFileCount
        $matchingSizeFileCount = [int64] $ScanResult.MatchingSizeFileCount
        $hashedFileCount = [int64] $ScanResult.HashedFileCount
        $failedHashFileCount = [int64] $ScanResult.FailedHashFileCount
        $duplicateGroupCount = [int64] $ScanResult.DuplicateGroupCount
        $errorRecords = @($ScanResult.ErrorRecords)
        $skippedEmpty = [int64] $ScanResult.SkippedEmptyFileCount
        $skippedMinimum = [int64] $ScanResult.SkippedMinimumSizeFileCount
        $skippedHidden = [int64] $ScanResult.SkippedHiddenAttributeCount
        $skippedSystem = [int64] $ScanResult.SkippedSystemAttributeCount
        $skippedOffice = [int64] $ScanResult.SkippedOfficeLockCount
        $skippedAdvanced = [int64] $ScanResult.SkippedAdvancedFilterCount
    }

    if ($requestedRoots.Count -eq 0 -and $rootResults.Count -gt 0) {
        $requestedRoots = @($rootResults | ForEach-Object { [string] $_.Root })
    }

    $unavailableRoots = New-Object System.Collections.ArrayList
    $errorRoots = New-Object System.Collections.ArrayList
    $visitedRootCount = 0
    $unavailableRootCount = 0
    $fullyReadRootCount = 0

    if ($ScanResult) {
        foreach ($requestedRoot in $requestedRoots) {
            $matchingRoot = @(
                $rootResults |
                    Where-Object { [string]::Equals([string] $_.Root, [string] $requestedRoot, [System.StringComparison]::OrdinalIgnoreCase) }
            )

            if ($matchingRoot.Count -eq 0 -or -not $matchingRoot[0].Exists) {
                [void] $unavailableRoots.Add([string] $requestedRoot)
            }
            elseif ([int] $matchingRoot[0].ErrorCount -gt 0) {
                [void] $errorRoots.Add([string] $requestedRoot)
            }
        }

        $unavailableRootCount = $unavailableRoots.Count
        $visitedRootCount = $requestedRoots.Count - $unavailableRootCount
        if ($visitedRootCount -lt 0) {
            $visitedRootCount = 0
        }
        $fullyReadRootCount = $visitedRootCount - $errorRoots.Count
        if ($fullyReadRootCount -lt 0) {
            $fullyReadRootCount = 0
        }
    }

    $coverageVerdict = if (-not $ScanResult) {
        'Not available'
    }
    elseif ($unavailableRoots.Count -eq 0 -and $errorRoots.Count -eq 0) {
        'All locations read'
    }
    else {
        ('{0:N0} of {1:N0} locations read completely' -f $fullyReadRootCount, $requestedRoots.Count)
    }

    $coverageDetailParts = New-Object System.Collections.ArrayList
    if ($unavailableRoots.Count -gt 0) {
        [void] $coverageDetailParts.Add(('Not read: {0}' -f ($unavailableRoots -join '; ')))
    }
    if ($errorRoots.Count -gt 0) {
        [void] $coverageDetailParts.Add(('Read with errors: {0}' -f ($errorRoots -join '; ')))
    }

    $coverageDetail = if (-not $ScanResult) {
        'Coverage is recorded after a scan finishes.'
    }
    elseif ($coverageDetailParts.Count -eq 0) {
        'Every requested location was available when the scan started.'
    }
    else {
        ($coverageDetailParts -join '. ')
    }
    [void] $rows.Add([pscustomobject] @{ Category = 'Summary'; Item = 'Coverage result'; Value = $coverageVerdict; Detail = $coverageDetail })

    foreach ($requestedRoot in $requestedRoots) {
        $matchingRoot = @(
            $rootResults |
                Where-Object { [string]::Equals([string] $_.Root, [string] $requestedRoot, [System.StringComparison]::OrdinalIgnoreCase) }
        )
        $wasRead = ($matchingRoot.Count -gt 0 -and $matchingRoot[0].Exists)
        $rootErrorCount = if ($matchingRoot.Count -gt 0) { [int] $matchingRoot[0].ErrorCount } else { 0 }
        $rootValue = if (-not $ScanResult) { 'Not available' } elseif (-not $wasRead) { 'Not read' } elseif ($rootErrorCount -gt 0) { 'Read with errors' } else { 'Read' }
        $rootDetail = if (-not $ScanResult) {
            'This location will be checked when a scan runs.'
        }
        elseif (-not $wasRead) {
            'Windows could not reach this location when the scan started.'
        }
        elseif ($rootErrorCount -gt 0) {
            ('{0:N0} file(s) discovered in this location. {1:N0} item(s) could not be fully read.' -f [int64] $matchingRoot[0].DiscoveredFileCount, $rootErrorCount)
        }
        else {
            ('{0:N0} file(s) discovered in this location.' -f [int64] $matchingRoot[0].DiscoveredFileCount)
        }

        [void] $rows.Add([pscustomobject] @{ Category = 'Location'; Item = [string] $requestedRoot; Value = $rootValue; Detail = $rootDetail })
    }

    [void] $rows.Add([pscustomobject] @{ Category = 'Scope'; Item = 'Requested locations'; Value = ('{0:N0}' -f $requestedRoots.Count); Detail = ($requestedRoots -join '; ') })
    $settingsSummary = if ($Settings) { Get-DupliViewAdvancedSummary -Settings $Settings } else { 'Not available for this run.' }
    [void] $rows.Add([pscustomobject] @{ Category = 'Scope'; Item = 'Scan settings'; Value = $(if ($Settings) { 'Recorded' } else { 'Not available' }); Detail = $settingsSummary })
    $countUnavailableText = 'Not available'
    [void] $rows.Add([pscustomobject] @{ Category = 'Scope'; Item = 'Locations visited'; Value = $(if ($ScanResult) { '{0:N0}' -f $visitedRootCount } else { $countUnavailableText }); Detail = 'Folders or drives that were available when the scan started.' })
    [void] $rows.Add([pscustomobject] @{ Category = 'Scope'; Item = 'Locations unavailable'; Value = $(if ($ScanResult) { '{0:N0}' -f $unavailableRootCount } else { $countUnavailableText }); Detail = 'Unavailable roots are reported as scan errors; no files below them were counted.' })
    [void] $rows.Add([pscustomobject] @{ Category = 'Scope'; Item = 'Files below inaccessible folders'; Value = 'Unknown'; Detail = 'Windows does not report how many files are below an inaccessible folder.' })

    [void] $rows.Add([pscustomobject] @{ Category = 'Files'; Item = 'Files discovered'; Value = $(if ($ScanResult) { '{0:N0}' -f $discoveredFileCount } else { $countUnavailableText }); Detail = 'Files found before visibility, size, and attribute filters.' })
    [void] $rows.Add([pscustomobject] @{ Category = 'Files'; Item = 'Files after filters'; Value = $(if ($ScanResult) { '{0:N0}' -f $candidateFileCount } else { $countUnavailableText }); Detail = 'Files that passed all scan filters.' })
    [void] $rows.Add([pscustomobject] @{ Category = 'Files'; Item = 'Files with a size match'; Value = $(if ($ScanResult) { '{0:N0}' -f $matchingSizeFileCount } else { $countUnavailableText }); Detail = 'Files that shared a size with at least one other file after filters.' })
    [void] $rows.Add([pscustomobject] @{ Category = 'Files'; Item = 'Files compared'; Value = $(if ($ScanResult) { '{0:N0}' -f $hashedFileCount } else { $countUnavailableText }); Detail = 'Same-size files whose contents were read and compared.' })
    [void] $rows.Add([pscustomobject] @{ Category = 'Files'; Item = 'Duplicate groups'; Value = $(if ($ScanResult) { '{0:N0}' -f $duplicateGroupCount } else { $countUnavailableText }); Detail = 'Groups with two or more paths containing identical contents.' })

    [void] $rows.Add([pscustomobject] @{ Category = 'Intentional exclusions'; Item = 'Hidden files excluded'; Value = $(if ($ScanResult) { '{0:N0}' -f $skippedHidden } else { $countUnavailableText }); Detail = 'Attribute-based exclusion. Enable Include hidden files to compare them.' })
    [void] $rows.Add([pscustomobject] @{ Category = 'Intentional exclusions'; Item = 'System files excluded'; Value = $(if ($ScanResult) { '{0:N0}' -f $skippedSystem } else { $countUnavailableText }); Detail = 'The Windows System option always applies when it is off.' })
    [void] $rows.Add([pscustomobject] @{ Category = 'Intentional exclusions'; Item = 'Office lock files excluded'; Value = $(if ($ScanResult) { '{0:N0}' -f $skippedOffice } else { $countUnavailableText }); Detail = 'Temporary ~$ files. Enable Include Office lock files to compare them.' })
    [void] $rows.Add([pscustomobject] @{ Category = 'Intentional exclusions'; Item = 'Empty files skipped'; Value = $(if ($ScanResult) { '{0:N0}' -f $skippedEmpty } else { $countUnavailableText }); Detail = 'Controlled by Skip empty files.' })
    [void] $rows.Add([pscustomobject] @{ Category = 'Intentional exclusions'; Item = 'Below minimum size'; Value = $(if ($ScanResult) { '{0:N0}' -f $skippedMinimum } else { $countUnavailableText }); Detail = 'Controlled by Minimum file size.' })
    [void] $rows.Add([pscustomobject] @{ Category = 'Intentional exclusions'; Item = 'All attribute exclusions'; Value = $(if ($ScanResult) { '{0:N0}' -f $skippedAdvanced } else { $countUnavailableText }); Detail = 'Hidden, System, and Office lock exclusions combined.' })

    [void] $rows.Add([pscustomobject] @{ Category = 'Problems'; Item = 'Files that could not be read'; Value = $(if ($ScanResult) { '{0:N0}' -f $failedHashFileCount } else { $countUnavailableText }); Detail = 'Same-size files that could not be read or compared.' })

    $stageCounts = @{}
    foreach ($errorRecord in $errorRecords) {
        $stage = [string] $errorRecord.Stage
        if ([string]::IsNullOrWhiteSpace($stage)) {
            $stage = 'Unknown'
        }

        if ($stageCounts.ContainsKey($stage)) {
            $stageCounts[$stage]++
        }
        else {
            $stageCounts[$stage] = 1
        }
    }

    if ($stageCounts.Count -eq 0) {
        if ($ScanResult) {
            [void] $rows.Add([pscustomobject] @{ Category = 'Problems'; Item = 'Files that could not be read'; Value = '0'; Detail = 'No scan, filter, or hash errors were recorded.' })
        }
    }
    else {
        foreach ($stage in ($stageCounts.Keys | Sort-Object)) {
            [void] $rows.Add([pscustomobject] @{ Category = 'Problems'; Item = ('{0} errors' -f $stage); Value = ('{0:N0}' -f $stageCounts[$stage]); Detail = 'Problems are listed in the optional error CSV; paths are not changed.' })
        }
    }

    [void] $rows.Add([pscustomobject] @{ Category = 'Report'; Item = 'Duplicate report'; Value = $(if ($ReportPath) { 'Saved' } else { 'Not created' }); Detail = [string] $ReportPath })
    [void] $rows.Add([pscustomobject] @{ Category = 'Report'; Item = 'Error report'; Value = $(if ($ErrorReportPath) { 'Saved' } else { 'Not created' }); Detail = [string] $ErrorReportPath })

    if ($unavailableRootCount -gt 0) {
        $namedRoots = if ($unavailableRoots.Count -gt 0) { $unavailableRoots -join '; ' } else { 'the requested location(s)' }
        [void] $warnings.Add(('Could not read: {0}' -f $namedRoots))
    }

    if ($errorRoots.Count -gt 0) {
        [void] $warnings.Add(('Could not fully read: {0}' -f ($errorRoots -join '; ')))
    }

    if ($errorRecords.Count -gt 0) {
        [void] $warnings.Add(('{0:N0} item(s) could not be fully read.' -f $errorRecords.Count))
    }

    if ($failedHashFileCount -gt 0) {
        [void] $warnings.Add(('{0:N0} same-size file(s) could not be compared.' -f $failedHashFileCount))
    }

    return [pscustomobject] @{
        Rows = @($rows)
        Warnings = @($warnings)
        WarningCount = $warnings.Count
        HasWarnings = ($warnings.Count -gt 0)
        RequestedLocationCount = $requestedRoots.Count
        VisitedLocationCount = $visitedRootCount
        UnavailableLocationCount = $unavailableRootCount
        PartialLocationCount = $errorRoots.Count
    }
}
