if (-not $script:DupliViewCoreScriptPath) {
    $script:DupliViewCoreScriptPath = $PSCommandPath
}

$script:DupliViewSupportedHashAlgorithms = @('SHA1', 'SHA256', 'SHA384', 'SHA512', 'MD5')

# Office owner/lock files use a literal ~$ prefix. Only these document
# extensions are treated as lock files; other ~$ names stay ordinary files.
$script:DupliViewOfficeLockFileExtensions = @(
    '.doc', '.docx', '.docm', '.dot', '.dotx', '.dotm',
    '.xls', '.xlsx', '.xlsm', '.xlsb', '.xlt', '.xltx', '.xltm',
    '.ppt', '.pptx', '.pptm', '.pot', '.potx', '.potm', '.pps', '.ppsx', '.ppsm'
)

if (-not ('DupliView.ProgressEvent' -as [type])) {
    Add-Type -TypeDefinition @'
namespace DupliView
{
    public sealed class ProgressEvent
    {
        public string Kind { get; set; }
        public string Phase { get; set; }
        public string Message { get; set; }
        public long Processed { get; set; }
        public long Total { get; set; }
        public long Count { get; set; }
        public string Detail { get; set; }
        public string EventPath { get; set; }
    }
}
'@
}

function Write-DupliViewProgressEvent {
    param(
        [scriptblock] $ProgressEventCallback,

        [Parameter(Mandatory = $true)]
        [string] $Kind,

        [string] $Phase,

        [string] $Message,

        [int64] $Processed = 0,

        [int64] $Total = 0,

        [int64] $Count = 0,

        [string] $Detail,

        [string] $EventPath
    )

    if (-not $ProgressEventCallback) {
        return
    }

    $event = New-Object DupliView.ProgressEvent
    $event.Kind = $Kind
    $event.Phase = $Phase
    $event.Message = $Message
    $event.Processed = $Processed
    $event.Total = $Total
    $event.Count = $Count
    $event.Detail = $Detail
    $event.EventPath = $EventPath
    & $ProgressEventCallback $event
}

function Invoke-DupliViewProgress {
    param(
        [scriptblock] $ProgressCallback,
        [string] $Message
    )

    if ($ProgressCallback) {
        & $ProgressCallback $Message
    }
}

function Test-DupliViewShouldReportHashProgress {
    param(
        [int] $ProcessedCount,
        [int] $TotalCount,
        [switch] $HashFailed
    )

    if ($TotalCount -le 0 -or $ProcessedCount -le 0) {
        return $false
    }

    return $HashFailed -or
        $ProcessedCount -eq 1 -or
        $ProcessedCount -eq $TotalCount -or
        ($ProcessedCount % 100) -eq 0
}

function Get-DupliViewSafeFileNamePart {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Name
    )

    $safe = $Name
    foreach ($invalidCharacter in [System.IO.Path]::GetInvalidFileNameChars()) {
        $safe = $safe.Replace([string] $invalidCharacter, '_')
    }

    $safe = $safe -replace '\s+', '_'
    $safe = $safe -replace '_+', '_'
    $safe = $safe.Trim([char[]] @('_', '.', ' '))

    if ([string]::IsNullOrWhiteSpace($safe)) {
        $safe = 'SelectedLocation'
    }

    if ($safe.Length -gt 80) {
        $safe = $safe.Substring(0, 80).Trim([char[]] @('_', '.', ' '))
    }

    return $safe
}

function Get-DupliViewSafeSourceName {
    param(
        [Parameter(Mandatory = $true)]
        [string[]] $ScanLocations
    )

    if ($ScanLocations.Count -gt 1) {
        return 'MultipleLocations'
    }

    $location = ([string] $ScanLocations[0]).Trim()
    $withoutTrailingSlash = $location.TrimEnd([char[]] @('\', '/'))

    if ($withoutTrailingSlash -match '^([A-Za-z]):$') {
        return $Matches[1].ToUpperInvariant()
    }

    if ($location -match '^([A-Za-z]):[\\/]*(.*)$') {
        $drive = $Matches[1].ToUpperInvariant()
        $rest = $Matches[2].Trim([char[]] @('\', '/'))

        if ([string]::IsNullOrWhiteSpace($rest)) {
            return $drive
        }

        return Get-DupliViewSafeFileNamePart -Name ("{0}_{1}" -f $drive, $rest)
    }

    if ($location -match '^[\\/]{2}([^\\/]+)[\\/]([^\\/]+)(.*)$') {
        $server = $Matches[1]
        $share = $Matches[2]
        $rest = $Matches[3].Trim([char[]] @('\', '/'))
        if ([string]::IsNullOrWhiteSpace($rest)) {
            return Get-DupliViewSafeFileNamePart -Name ("{0}_{1}" -f $server, $share)
        }

        return Get-DupliViewSafeFileNamePart -Name ("{0}_{1}_{2}" -f $server, $share, $rest)
    }

    return Get-DupliViewSafeFileNamePart -Name $withoutTrailingSlash
}

function Normalize-DupliViewContainerPath {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Path
    )

    $trimmedPath = $Path.Trim()

    if ($trimmedPath -match '^([A-Za-z]):$') {
        $driveRoot = ('{0}:\' -f $Matches[1].ToUpperInvariant())
        if (-not (Test-Path -LiteralPath $driveRoot -PathType Container)) {
            throw 'Path does not exist or is not a folder.'
        }

        return $driveRoot
    }

    try {
        $resolvedPath = [string] (Convert-Path -LiteralPath $trimmedPath -ErrorAction Stop)
    }
    catch {
        throw 'Path does not exist or is not a folder.'
    }

    if ($resolvedPath -notmatch '^[A-Za-z]:\\' -and $resolvedPath -notmatch '^[\\/]{2}') {
        throw 'Choose a file-system folder, drive, or network path.'
    }

    if ($resolvedPath -match '^[A-Za-z]:\\$') {
        return $resolvedPath
    }

    if ($resolvedPath -match '^[\\/]{2}[^\\/]+[\\/]([^\\/]+)[\\/]?$') {
        return $resolvedPath.TrimEnd([char[]] @('\', '/'))
    }

    return $resolvedPath.TrimEnd([char[]] @('\', '/'))
}

function Test-DupliViewFolderWritable {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Folder
    )

    $probePath = Join-Path $Folder ('.dupliview_write_test_{0}.tmp' -f ([guid]::NewGuid().ToString('N')))
    $stream = $null

    try {
        $stream = New-Object System.IO.FileStream -ArgumentList @($probePath, [System.IO.FileMode]::CreateNew, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None, 4096, [System.IO.FileOptions]::DeleteOnClose)
        return $true
    }
    catch {
        return $false
    }
    finally {
        if ($stream) {
            $stream.Dispose()
        }

    }
}

function Ensure-DupliViewExportFolder {
    param(
        [Parameter(Mandatory = $true)]
        [string] $ExportFolder,

        [Parameter(Mandatory = $true)]
        [string] $DefaultExportFolder
    )

    if (Test-Path -LiteralPath $ExportFolder -PathType Container) {
        $resolvedExportFolder = [string] (Convert-Path -LiteralPath $ExportFolder)
        if (-not (Test-DupliViewFolderWritable -Folder $resolvedExportFolder)) {
            throw 'Export folder is not writable. Choose another export folder and try again.'
        }

        return $resolvedExportFolder
    }

    $comparisonExportFolder = $ExportFolder.Trim()
    $comparisonDefaultFolder = $DefaultExportFolder.Trim()

    if ($comparisonExportFolder -notmatch '^[A-Za-z]:\\$') {
        $comparisonExportFolder = $comparisonExportFolder.TrimEnd([char[]] @('\', '/'))
    }

    if ($comparisonDefaultFolder -notmatch '^[A-Za-z]:\\$') {
        $comparisonDefaultFolder = $comparisonDefaultFolder.TrimEnd([char[]] @('\', '/'))
    }

    $isDefaultExportFolder = [string]::Equals(
        $comparisonExportFolder,
        $comparisonDefaultFolder,
        [System.StringComparison]::OrdinalIgnoreCase
    )

    if (-not $isDefaultExportFolder) {
        throw 'Export folder no longer exists. Choose an existing export folder and try again.'
    }

    try {
        [void] [System.IO.Directory]::CreateDirectory($ExportFolder)
        $createdExportFolder = [string] (Convert-Path -LiteralPath $ExportFolder)
        if (-not (Test-DupliViewFolderWritable -Folder $createdExportFolder)) {
            throw 'not writable'
        }

        return $createdExportFolder
    }
    catch {
        throw 'The default Reports folder could not be created here. Choose another export folder and try again.'
    }
}

function New-DupliViewReportFileName {
    param(
        [Parameter(Mandatory = $true)]
        [string[]] $ScanLocations,

        [datetime] $Timestamp = (Get-Date),

        [switch] $ErrorReport
    )

    $sourceName = Get-DupliViewSafeSourceName -ScanLocations $ScanLocations
    $datePart = $Timestamp.ToString('yyyy-MM-dd_HH-mm-ss')
    $errorSuffix = ''

    if ($ErrorReport) {
        $errorSuffix = '_errors'
    }

    return 'Duplicate_Report_{0}_{1}{2}.csv' -f $sourceName, $datePart, $errorSuffix
}

function Convert-DupliViewMinimumSizeToBytes {
    param(
        [double] $MinimumSizeMB
    )

    if ($MinimumSizeMB -lt 0) {
        throw 'Minimum size cannot be negative.'
    }

    return [int64] [math]::Round($MinimumSizeMB * 1MB, 0, [System.MidpointRounding]::AwayFromZero)
}

function New-DupliViewErrorRecord {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Stage,

        [string] $Path,

        [Parameter(Mandatory = $true)]
        [string] $Error
    )

    return [pscustomobject] [ordered] @{
        Time = Get-Date
        Stage = $Stage
        Path = $Path
        Error = $Error
    }
}

function Get-DupliViewDriveOrSource {
    param(
        [Parameter(Mandatory = $true)]
        [string] $FullPath
    )

    $root = [System.IO.Path]::GetPathRoot($FullPath)

    if ($root -match '^([A-Za-z]):') {
        return ('{0}:' -f $Matches[1].ToUpperInvariant())
    }

    if ($root -match '^[\\/]{2}([^\\/]+)[\\/]([^\\/]+)') {
        return ('\\{0}\{1}' -f $Matches[1], $Matches[2])
    }

    if ([string]::IsNullOrWhiteSpace($root)) {
        return 'Unknown'
    }

    return $root.TrimEnd([char[]] @('\', '/'))
}

function Test-DupliViewOfficeLockFile {
    param(
        [Parameter(Mandatory = $true)]
        [string] $FileName,

        [string] $Extension
    )

    if (-not $FileName.StartsWith('~$', [System.StringComparison]::Ordinal)) {
        return $false
    }

    $normalizedExtension = ([string] $Extension).ToLowerInvariant()
    return $script:DupliViewOfficeLockFileExtensions -contains $normalizedExtension
}

function Test-DupliViewFileIncludedByAdvancedOptions {
    param(
        [Parameter(Mandatory = $true)]
        [System.IO.FileAttributes] $Attributes,

        [Parameter(Mandatory = $true)]
        [string] $FileName,

        [string] $Extension,

        [bool] $IncludeHiddenFiles = $false,

        [bool] $IncludeSystemFiles = $false,

        [bool] $IncludeOfficeLockFiles = $false
    )

    $isHidden = ($Attributes -band [System.IO.FileAttributes]::Hidden) -ne 0
    $isSystem = ($Attributes -band [System.IO.FileAttributes]::System) -ne 0
    $isOfficeLockFile = Test-DupliViewOfficeLockFile -FileName $FileName -Extension $Extension

    # The System option is always required for anything marked System,
    # including Office lock files.
    if ($isSystem -and -not $IncludeSystemFiles) {
        return $false
    }

    # Office lock files always require the Office option, even when they are
    # also hidden. The Hidden option alone never includes them.
    if ($isOfficeLockFile) {
        return $IncludeOfficeLockFiles
    }

    if ($isHidden -and -not $IncludeHiddenFiles) {
        return $false
    }

    return $true
}

function Get-DupliViewAdvancedExclusionReason {
    param(
        [Parameter(Mandatory = $true)]
        [System.IO.FileAttributes] $Attributes,

        [Parameter(Mandatory = $true)]
        [string] $FileName,

        [string] $Extension,

        [bool] $IncludeHiddenFiles = $false,

        [bool] $IncludeSystemFiles = $false,

        [bool] $IncludeOfficeLockFiles = $false
    )

    $isHidden = ($Attributes -band [System.IO.FileAttributes]::Hidden) -ne 0
    $isSystem = ($Attributes -band [System.IO.FileAttributes]::System) -ne 0
    $isOfficeLockFile = Test-DupliViewOfficeLockFile -FileName $FileName -Extension $Extension

    if ($isSystem -and -not $IncludeSystemFiles) {
        return 'System'
    }

    if ($isOfficeLockFile) {
        if (-not $IncludeOfficeLockFiles) {
            return 'OfficeLock'
        }

        return $null
    }

    if ($isHidden -and -not $IncludeHiddenFiles) {
        return 'Hidden'
    }

    return $null
}

function Get-DupliViewCandidateFiles {
    param(
        [Parameter(Mandatory = $true)]
        [string[]] $ScanLocations,

        [int64] $MinimumSizeBytes = 0,

        [bool] $SkipEmptyFiles = $true,

        [bool] $IncludeHiddenFiles = $false,

        [bool] $IncludeSystemFiles = $false,

        [bool] $IncludeOfficeLockFiles = $false,

        [scriptblock] $ProgressEventCallback
    )

    $files = New-Object System.Collections.ArrayList
    $errorRecords = New-Object System.Collections.ArrayList
    $rootResults = New-Object System.Collections.ArrayList
    $seenFullPaths = @{}
    $skippedEmptyFileCount = 0
    $skippedMinimumSizeFileCount = 0
    $skippedAdvancedFilterCount = 0
    $skippedSystemAttributeCount = 0
    $skippedOfficeLockCount = 0
    $skippedHiddenAttributeCount = 0
    $discoveredFileCount = 0

    foreach ($root in $ScanLocations) {
        $rootResult = [pscustomobject] [ordered] @{
            Root = $root
            Exists = $false
            ErrorCount = 0
            DiscoveredFileCount = 0
            CandidateFileCount = 0
        }
        [void] $rootResults.Add($rootResult)

        if (-not (Test-Path -LiteralPath $root -PathType Container)) {
            $rootResult.ErrorCount = 1
            [void] $errorRecords.Add((New-DupliViewErrorRecord -Stage 'Scanning' -Path $root -Error 'Path does not exist or is not a folder.'))
            Write-DupliViewProgressEvent -ProgressEventCallback $ProgressEventCallback -Kind 'RootError' -Phase 'Discovering' -Message ('Could not read {0}' -f $root) -EventPath $root
            continue
        }

        $rootResult.Exists = $true
        Write-DupliViewProgressEvent -ProgressEventCallback $ProgressEventCallback -Kind 'Root' -Phase 'Discovering' -Message ('Scanning {0}' -f $root) -EventPath $root

        $scanErrors = @()
        $items = @(Get-ChildItem -LiteralPath $root -File -Recurse -Force -ErrorAction SilentlyContinue -ErrorVariable scanErrors)

        foreach ($scanError in $scanErrors) {
            $rootResult.ErrorCount++
            $errorPath = [string] $scanError.TargetObject
            [void] $errorRecords.Add((New-DupliViewErrorRecord -Stage 'Scanning' -Path $errorPath -Error $scanError.Exception.Message))
        }

        foreach ($item in $items) {
            try {
                $rootResult.DiscoveredFileCount++
                $discoveredFileCount++

                if ($seenFullPaths.ContainsKey($item.FullName)) {
                    continue
                }

                $seenFullPaths[$item.FullName] = $true

                $exclusionReason = Get-DupliViewAdvancedExclusionReason `
                    -Attributes $item.Attributes `
                    -FileName $item.Name `
                    -Extension $item.Extension `
                    -IncludeHiddenFiles $IncludeHiddenFiles `
                    -IncludeSystemFiles $IncludeSystemFiles `
                    -IncludeOfficeLockFiles $IncludeOfficeLockFiles

                if ($exclusionReason) {
                    $skippedAdvancedFilterCount++
                    switch ($exclusionReason) {
                        'System' { $skippedSystemAttributeCount++ }
                        'OfficeLock' { $skippedOfficeLockCount++ }
                        'Hidden' { $skippedHiddenAttributeCount++ }
                    }
                    continue
                }

                $sizeBytes = [int64] $item.Length

                if ($SkipEmptyFiles -and $sizeBytes -eq 0) {
                    $skippedEmptyFileCount++
                    continue
                }

                if ($sizeBytes -lt $MinimumSizeBytes) {
                    $skippedMinimumSizeFileCount++
                    continue
                }

                $rootResult.CandidateFileCount++
                [void] $files.Add([pscustomobject] [ordered] @{
                    RootScanned = $root
                    FullPath = $item.FullName
                    FileName = $item.Name
                    FileExtension = $item.Extension
                    FolderPath = $item.DirectoryName
                    SizeBytes = $sizeBytes
                    LastModified = $item.LastWriteTime
                })
            }
            catch {
                $rootResult.ErrorCount++
                [void] $errorRecords.Add((New-DupliViewErrorRecord -Stage 'Filtering' -Path $item.FullName -Error $_.Exception.Message))
            }
        }

        Write-DupliViewProgressEvent -ProgressEventCallback $ProgressEventCallback -Kind 'RootComplete' -Phase 'Discovering' -Message ('Finished {0}' -f $root) -EventPath $root -Count $rootResult.CandidateFileCount
        Write-DupliViewProgressEvent `
            -ProgressEventCallback $ProgressEventCallback `
            -Kind 'Progress' `
            -Phase 'Discovering' `
            -Message ('Found {0:N0} files so far.' -f $discoveredFileCount) `
            -Processed $discoveredFileCount `
            -Count $files.Count `
            -Detail ('{0:N0} eligible candidates after scan filters.' -f $files.Count)
    }

    return [pscustomobject] @{
        Files = $files
        ErrorRecords = $errorRecords
        CandidateFileCount = $files.Count
        DiscoveredFileCount = $discoveredFileCount
        SkippedEmptyFileCount = $skippedEmptyFileCount
        SkippedMinimumSizeFileCount = $skippedMinimumSizeFileCount
        SkippedAdvancedFilterCount = $skippedAdvancedFilterCount
        SkippedSystemAttributeCount = $skippedSystemAttributeCount
        SkippedOfficeLockCount = $skippedOfficeLockCount
        SkippedHiddenAttributeCount = $skippedHiddenAttributeCount
        RootResults = $rootResults
    }
}

function Get-DupliViewHashText {
    param(
        [Parameter(Mandatory = $true)]
        $HashResult
    )

    if ($HashResult -is [string]) {
        return $HashResult
    }

    if ($HashResult.PSObject.Properties.Name -contains 'Hash') {
        return [string] $HashResult.Hash
    }

    throw 'Hash command did not return a Hash value.'
}

function Assert-DupliViewHashAlgorithm {
    param(
        [Parameter(Mandatory = $true)]
        [string] $HashAlgorithm
    )

    if ($script:DupliViewSupportedHashAlgorithms -notcontains $HashAlgorithm.ToUpperInvariant()) {
        throw ('Unsupported hash algorithm: {0}.' -f $HashAlgorithm)
    }
}

function Get-DupliViewDuplicateRecords {
    param(
        [Parameter(Mandatory = $true)]
        [string[]] $ScanLocations,

        [int64] $MinimumSizeBytes = 0,

        [bool] $SkipEmptyFiles = $true,

        [bool] $IncludeHiddenFiles = $false,

        [bool] $IncludeSystemFiles = $false,

        [bool] $IncludeOfficeLockFiles = $false,

        [string] $HashAlgorithm = 'SHA256',

        [scriptblock] $HashFileScriptBlock = {
            param($Path, $Algorithm)
            Get-FileHash -LiteralPath $Path -Algorithm $Algorithm -ErrorAction Stop
        },

        [scriptblock] $ProgressCallback,

        [scriptblock] $ProgressEventCallback
    )

    Assert-DupliViewHashAlgorithm -HashAlgorithm $HashAlgorithm

    Write-DupliViewProgressEvent -ProgressEventCallback $ProgressEventCallback -Kind 'Phase' -Phase 'Discovering' -Message 'Collecting files from selected locations...'
    Invoke-DupliViewProgress -ProgressCallback $ProgressCallback -Message 'Step 2: Collecting files from selected locations...'
    $candidateResult = Get-DupliViewCandidateFiles `
        -ScanLocations $ScanLocations `
        -MinimumSizeBytes $MinimumSizeBytes `
        -SkipEmptyFiles $SkipEmptyFiles `
        -IncludeHiddenFiles $IncludeHiddenFiles `
        -IncludeSystemFiles $IncludeSystemFiles `
        -IncludeOfficeLockFiles $IncludeOfficeLockFiles `
        -ProgressEventCallback $ProgressEventCallback
    Invoke-DupliViewProgress -ProgressCallback $ProgressCallback -Message ('Found {0:N0} files after scan filters.' -f $candidateResult.CandidateFileCount)
    Invoke-DupliViewProgress -ProgressCallback $ProgressCallback -Message ('Scan errors before hashing: {0:N0}.' -f $candidateResult.ErrorRecords.Count)
    Write-DupliViewProgressEvent `
        -ProgressEventCallback $ProgressEventCallback `
        -Kind 'Progress' `
        -Phase 'Discovering' `
        -Message ('Found {0:N0} files after scan filters.' -f $candidateResult.CandidateFileCount) `
        -Processed $candidateResult.DiscoveredFileCount `
        -Count $candidateResult.CandidateFileCount `
        -Detail ('Discovered {0:N0} files; skipped {1:N0} by advanced filters.' -f $candidateResult.DiscoveredFileCount, $candidateResult.SkippedAdvancedFilterCount)

    Write-DupliViewProgressEvent -ProgressEventCallback $ProgressEventCallback -Kind 'Phase' -Phase 'GroupingBySize' -Message 'Grouping files by size...'
    Invoke-DupliViewProgress -ProgressCallback $ProgressCallback -Message 'Step 3: Grouping files by size...'
    $sizeGroups = @($candidateResult.Files | Group-Object -Property SizeBytes | Where-Object { $_.Count -gt 1 })
    $matchingSizeFiles = @($sizeGroups | ForEach-Object { $_.Group })
    Invoke-DupliViewProgress -ProgressCallback $ProgressCallback -Message ('Found {0:N0} files with matching sizes.' -f $matchingSizeFiles.Count)
    Write-DupliViewProgressEvent `
        -ProgressEventCallback $ProgressEventCallback `
        -Kind 'Progress' `
        -Phase 'GroupingBySize' `
        -Message ('Found {0:N0} files with matching sizes.' -f $matchingSizeFiles.Count) `
        -Count $matchingSizeFiles.Count

    Write-DupliViewProgressEvent -ProgressEventCallback $ProgressEventCallback -Kind 'Phase' -Phase 'Hashing' -Message 'Comparing file contents...' -Total $matchingSizeFiles.Count
    Invoke-DupliViewProgress -ProgressCallback $ProgressCallback -Message 'Step 4: Hashing candidate files...'
    $hashRecords = New-Object System.Collections.ArrayList
    $errorRecords = New-Object System.Collections.ArrayList
    $failedHashFileCount = 0

    foreach ($errorRecord in $candidateResult.ErrorRecords) {
        [void] $errorRecords.Add($errorRecord)
    }

    $hashCandidateCount = $matchingSizeFiles.Count
    $processedHashCandidateCount = 0
    $successfulHashCandidateCount = 0

    foreach ($file in $matchingSizeFiles) {
        $processedHashCandidateCount++
        $hashFailed = $false

        try {
            $hashResult = & $HashFileScriptBlock $file.FullPath $HashAlgorithm
            $hash = Get-DupliViewHashText -HashResult $hashResult

            if ([string]::IsNullOrWhiteSpace($hash)) {
                throw 'Hash command returned an empty hash.'
            }

            [void] $hashRecords.Add([pscustomobject] [ordered] @{
                RootScanned = $file.RootScanned
                FullPath = $file.FullPath
                FileName = $file.FileName
                FileExtension = $file.FileExtension
                FolderPath = $file.FolderPath
                SizeBytes = $file.SizeBytes
                LastModified = $file.LastModified
                Hash = $hash
            })

            $successfulHashCandidateCount++
        }
        catch {
            $hashFailed = $true
            $failedHashFileCount++
            [void] $errorRecords.Add((New-DupliViewErrorRecord -Stage 'Hashing' -Path $file.FullPath -Error $_.Exception.Message))
        }

        if (Test-DupliViewShouldReportHashProgress -ProcessedCount $processedHashCandidateCount -TotalCount $hashCandidateCount -HashFailed:$hashFailed) {
            if ($hashFailed) {
                Invoke-DupliViewProgress -ProgressCallback $ProgressCallback -Message ('Hashing progress: processed {0:N0} of {1:N0} files; hashed {2:N0}; skipped failed hash.' -f $processedHashCandidateCount, $hashCandidateCount, $successfulHashCandidateCount)
            }
            else {
                Invoke-DupliViewProgress -ProgressCallback $ProgressCallback -Message ('Hashing progress: processed {0:N0} of {1:N0} files; hashed {2:N0}.' -f $processedHashCandidateCount, $hashCandidateCount, $successfulHashCandidateCount)
            }

            Write-DupliViewProgressEvent `
                -ProgressEventCallback $ProgressEventCallback `
                -Kind 'Progress' `
                -Phase 'Hashing' `
                -Message ('Comparing file contents: {0:N0} of {1:N0}.' -f $processedHashCandidateCount, $hashCandidateCount) `
                -Processed $processedHashCandidateCount `
                -Total $hashCandidateCount `
                -Count $successfulHashCandidateCount `
                -EventPath $file.FullPath
        }
    }

    $readableFileCount = $candidateResult.CandidateFileCount - $failedHashFileCount
    $skippedFileCount = $errorRecords.Count + $candidateResult.SkippedEmptyFileCount + $candidateResult.SkippedMinimumSizeFileCount
    Invoke-DupliViewProgress -ProgressCallback $ProgressCallback -Message ('Readable files: {0:N0}.' -f $readableFileCount)
    Invoke-DupliViewProgress -ProgressCallback $ProgressCallback -Message ('Skipped files: {0:N0}.' -f $skippedFileCount)

    Write-DupliViewProgressEvent -ProgressEventCallback $ProgressEventCallback -Kind 'Phase' -Phase 'GroupingByHash' -Message 'Grouping files with matching contents...'
    Invoke-DupliViewProgress -ProgressCallback $ProgressCallback -Message 'Step 5: Grouping files by hash...'
    $duplicateHashGroups = @(
        $hashRecords |
            Group-Object -Property SizeBytes, Hash |
            Where-Object { $_.Count -gt 1 } |
            Sort-Object @{ Expression = { [int64] $_.Group[0].SizeBytes }; Descending = $true }, Name
    )

    $duplicateRecords = New-Object System.Collections.ArrayList
    $exportedAt = Get-Date
    $groupNumber = 1

    foreach ($hashGroup in $duplicateHashGroups) {
        $groupLabel = 'Group{0:000}' -f $groupNumber
        $groupFiles = @($hashGroup.Group | Sort-Object -Property FullPath)
        $groupFileCount = $groupFiles.Count

        foreach ($file in $groupFiles) {
            [void] $duplicateRecords.Add([pscustomobject] [ordered] @{
                DuplicateGroup = $groupLabel
                GroupFileCount = $groupFileCount
                RootScanned = $file.RootScanned
                DriveOrSource = Get-DupliViewDriveOrSource -FullPath $file.FullPath
                FileName = $file.FileName
                FileExtension = $file.FileExtension
                FolderPath = $file.FolderPath
                FullPath = $file.FullPath
                SizeBytes = $file.SizeBytes
                SizeMiB = [math]::Round(($file.SizeBytes / 1MB), 2)
                Hash = $file.Hash
                LastModified = $file.LastModified
                ExportedAt = $exportedAt
            })
        }

        $groupNumber++
    }

    Invoke-DupliViewProgress -ProgressCallback $ProgressCallback -Message ('Found {0:N0} duplicate groups.' -f $duplicateHashGroups.Count)
    Invoke-DupliViewProgress -ProgressCallback $ProgressCallback -Message ('Duplicate groups: {0:N0}.' -f $duplicateHashGroups.Count)
    Write-DupliViewProgressEvent `
        -ProgressEventCallback $ProgressEventCallback `
        -Kind 'Progress' `
        -Phase 'GroupingByHash' `
        -Message ('Found {0:N0} duplicate groups.' -f $duplicateHashGroups.Count) `
        -Count $duplicateHashGroups.Count

    return [pscustomobject] @{
        DuplicateRecords = $duplicateRecords
        ErrorRecords = $errorRecords
        CandidateFileCount = $candidateResult.CandidateFileCount
        DiscoveredFileCount = $candidateResult.DiscoveredFileCount
        ReadableFileCount = $readableFileCount
        FailedHashFileCount = $failedHashFileCount
        SkippedEmptyFileCount = $candidateResult.SkippedEmptyFileCount
        SkippedMinimumSizeFileCount = $candidateResult.SkippedMinimumSizeFileCount
        SkippedAdvancedFilterCount = $candidateResult.SkippedAdvancedFilterCount
        SkippedSystemAttributeCount = $candidateResult.SkippedSystemAttributeCount
        SkippedOfficeLockCount = $candidateResult.SkippedOfficeLockCount
        SkippedHiddenAttributeCount = $candidateResult.SkippedHiddenAttributeCount
        RootResults = $candidateResult.RootResults
        MatchingSizeFileCount = $matchingSizeFiles.Count
        HashedFileCount = $hashRecords.Count
        DuplicateGroupCount = $duplicateHashGroups.Count
        SkippedErrorItemCount = $errorRecords.Count
        SkippedUnreadableItemCount = $errorRecords.Count
    }
}

function Invoke-DupliViewScanOperation {
    param(
        [Parameter(Mandatory = $true)]
        $Arguments,

        [scriptblock] $ProgressCallback,

        [scriptblock] $ProgressEventCallback
    )

    $scanResult = $null
    $reportPath = $null
    $errorReportPath = $null
    $errorReportWarning = $null
    $currentPhase = 'Preparing'

    try {
        Write-DupliViewProgressEvent -ProgressEventCallback $ProgressEventCallback -Kind 'Phase' -Phase 'Preparing' -Message 'Preparing scan...'
        Invoke-DupliViewProgress -ProgressCallback $ProgressCallback -Message 'Step 1: Preparing scan...'

        $minimumSizeBytes = Convert-DupliViewMinimumSizeToBytes -MinimumSizeMB $Arguments.MinimumSizeMB
        $currentPhase = 'Discovering'
        $scanResult = Get-DupliViewDuplicateRecords `
            -ScanLocations $Arguments.ScanLocations `
            -MinimumSizeBytes $minimumSizeBytes `
            -SkipEmptyFiles $Arguments.SkipEmptyFiles `
            -IncludeHiddenFiles ([bool] $Arguments.IncludeHiddenFiles) `
            -IncludeSystemFiles ([bool] $Arguments.IncludeSystemFiles) `
            -IncludeOfficeLockFiles ([bool] $Arguments.IncludeOfficeLockFiles) `
            -HashAlgorithm $Arguments.HashAlgorithm `
            -ProgressCallback $ProgressCallback `
            -ProgressEventCallback $ProgressEventCallback

        $currentPhase = 'WritingReport'
        Write-DupliViewProgressEvent -ProgressEventCallback $ProgressEventCallback -Kind 'Phase' -Phase 'WritingReport' -Message 'Writing CSV report...'
        Invoke-DupliViewProgress -ProgressCallback $ProgressCallback -Message 'Step 6: Writing CSV report...'

        $timestamp = Get-Date
        $reportFileName = New-DupliViewReportFileName -ScanLocations $Arguments.ScanLocations -Timestamp $timestamp
        $reportPath = Export-DupliViewDuplicateReport -Records $scanResult.DuplicateRecords -ExportFolder $Arguments.ExportFolder -FileName $reportFileName -CsvColumns $Arguments.CsvColumns

        if ($Arguments.CreateErrorLog -and $scanResult.ErrorRecords.Count -gt 0) {
            try {
                $errorFileName = New-DupliViewReportFileName -ScanLocations $Arguments.ScanLocations -Timestamp $timestamp -ErrorReport
                $errorReportPath = Export-DupliViewErrorReport -ErrorRecords $scanResult.ErrorRecords -ExportFolder $Arguments.ExportFolder -FileName $errorFileName
            }
            catch {
                # The duplicate report is the primary output. A failure in the
                # optional error report must not hide a valid saved report.
                $errorReportWarning = ('The main report was saved, but the optional error CSV could not be written: {0}' -f $_.Exception.Message)
                Write-DupliViewProgressEvent -ProgressEventCallback $ProgressEventCallback -Kind 'Warning' -Phase 'WritingReport' -Message $errorReportWarning
            }
        }

        Write-DupliViewProgressEvent -ProgressEventCallback $ProgressEventCallback -Kind 'ReportWritten' -Phase 'WritingReport' -Message 'Report saved.' -EventPath $reportPath -Count $scanResult.DuplicateGroupCount

        return [pscustomobject] @{
            Success = $true
            ScanResult = $scanResult
            ReportPath = $reportPath
            ErrorReportPath = $errorReportPath
            ErrorReportWarning = $errorReportWarning
        }
    }
    catch {
        $failure = [ordered] @{
            Success = $false
            Error = $_.Exception.Message
        }

        if ($scanResult) {
            $failure.ScanResult = $scanResult
        }

        if (-not [string]::IsNullOrWhiteSpace($reportPath)) {
            $failure.ReportPath = $reportPath
        }

        if (-not [string]::IsNullOrWhiteSpace($errorReportPath)) {
            $failure.ErrorReportPath = $errorReportPath
        }

        Write-DupliViewProgressEvent -ProgressEventCallback $ProgressEventCallback -Kind 'Failed' -Phase $currentPhase -Message $_.Exception.Message

        return [pscustomobject] $failure
    }
}

function Start-DupliViewAsyncScan {
    param(
        [Parameter(Mandatory = $true)]
        $Arguments,

        [string] $CoreScriptPath = $script:DupliViewCoreScriptPath
    )

    if ([string]::IsNullOrWhiteSpace($CoreScriptPath) -or -not (Test-Path -LiteralPath $CoreScriptPath -PathType Leaf)) {
        throw 'Core script path does not exist.'
    }

    $progressQueue = [System.Collections.Concurrent.ConcurrentQueue[string]]::new()
    $eventQueue = [System.Collections.Concurrent.ConcurrentQueue[object]]::new()
    $runspace = [System.Management.Automation.Runspaces.RunspaceFactory]::CreateRunspace()
    $runspace.ApartmentState = [System.Threading.ApartmentState]::MTA
    $runspace.ThreadOptions = [System.Management.Automation.Runspaces.PSThreadOptions]::ReuseThread
    $runspace.Open()

    $powershell = [System.Management.Automation.PowerShell]::Create()
    $powershell.Runspace = $runspace

    $scriptText = @'
param($CoreScriptPath, $ScanArguments, $ProgressQueue, $EventQueue)

try {
    . $CoreScriptPath

    $progressCallback = {
        param($Message)
        $ProgressQueue.Enqueue([string] $Message)
    }

    $progressEventCallback = {
        param($ProgressEvent)
        $EventQueue.Enqueue([pscustomobject] @{
            Kind = [string] $ProgressEvent.Kind
            Phase = [string] $ProgressEvent.Phase
            Message = [string] $ProgressEvent.Message
            Processed = [int64] $ProgressEvent.Processed
            Total = [int64] $ProgressEvent.Total
            Count = [int64] $ProgressEvent.Count
            Detail = [string] $ProgressEvent.Detail
            EventPath = [string] $ProgressEvent.EventPath
        })
    }

    Invoke-DupliViewScanOperation -Arguments $ScanArguments -ProgressCallback $progressCallback -ProgressEventCallback $progressEventCallback
}
catch {
    [pscustomobject] @{
        Success = $false
        Error = $_.Exception.Message
    }
}
'@

    [void] $powershell.AddScript($scriptText)
    [void] $powershell.AddArgument($CoreScriptPath)
    [void] $powershell.AddArgument($Arguments)
    [void] $powershell.AddArgument($progressQueue)
    [void] $powershell.AddArgument($eventQueue)

    try {
        $asyncResult = $powershell.BeginInvoke()
    }
    catch {
        $powershell.Dispose()
        $runspace.Close()
        $runspace.Dispose()
        throw
    }

    return [pscustomobject] @{
        PowerShell = $powershell
        Runspace = $runspace
        AsyncResult = $asyncResult
        ProgressQueue = $progressQueue
        EventQueue = $eventQueue
    }
}

function Receive-DupliViewAsyncScanProgress {
    param(
        [Parameter(Mandatory = $true)]
        $ScanOperation
    )

    $messages = New-Object System.Collections.ArrayList
    [string] $message = $null

    while ($ScanOperation.ProgressQueue.TryDequeue([ref] $message)) {
        [void] $messages.Add($message)
        $message = $null
    }

    return $messages
}

function Receive-DupliViewAsyncScanEvents {
    param(
        [Parameter(Mandatory = $true)]
        $ScanOperation
    )

    $events = New-Object System.Collections.ArrayList
    $eventQueue = $ScanOperation.EventQueue

    if (-not $eventQueue) {
        return $events
    }

    $eventItem = $null
    while ($eventQueue.TryDequeue([ref] $eventItem)) {
        if ($eventItem) {
            [void] $events.Add($eventItem)
        }
        $eventItem = $null
    }

    return $events
}

function Read-DupliViewAsyncScanUpdate {
    param(
        [Parameter(Mandatory = $true)]
        $ScanOperation
    )

    $messages = @(
        Receive-DupliViewAsyncScanProgress -ScanOperation $ScanOperation
    )
    $events = @(
        Receive-DupliViewAsyncScanEvents -ScanOperation $ScanOperation
    )
    $isCompleted = $false
    $result = $null

    if ($ScanOperation.AsyncResult.IsCompleted) {
        $isCompleted = $true
        $result = Complete-DupliViewAsyncScan -ScanOperation $ScanOperation
        $events = @($events) + @(
            Receive-DupliViewAsyncScanEvents -ScanOperation $ScanOperation
        )
    }

    return [pscustomobject] @{
        Messages = $messages
        Events = $events
        IsCompleted = $isCompleted
        Result = $result
    }
}

function Stop-DupliViewAsyncScan {
    param(
        $ScanOperation
    )

    if (-not $ScanOperation) {
        return
    }

    if ($ScanOperation.PowerShell) {
        if ($ScanOperation.AsyncResult -and -not $ScanOperation.AsyncResult.IsCompleted) {
            try {
                $ScanOperation.PowerShell.Stop()
            }
            catch {
            }
        }

        try {
            $ScanOperation.PowerShell.Dispose()
        }
        catch {
        }
    }

    if ($ScanOperation.Runspace) {
        try {
            $ScanOperation.Runspace.Close()
        }
        catch {
        }

        try {
            $ScanOperation.Runspace.Dispose()
        }
        catch {
        }
    }
}

function Complete-DupliViewAsyncScan {
    param(
        [Parameter(Mandatory = $true)]
        $ScanOperation
    )

    try {
        $results = $ScanOperation.PowerShell.EndInvoke($ScanOperation.AsyncResult)
        if ($results.Count -eq 0) {
            throw 'The async scan did not return a result.'
        }

        return $results[0]
    }
    finally {
        Stop-DupliViewAsyncScan -ScanOperation $ScanOperation
    }
}

function Get-DupliViewCsvHeaderLine {
    param(
        [Parameter(Mandatory = $true)]
        [string[]] $Columns
    )

    $escapedColumns = @($Columns | ForEach-Object { $_ -replace '"', '""' })
    return '"{0}"' -f ($escapedColumns -join '","')
}

function Get-DupliViewAvailableReportPath {
    param(
        [Parameter(Mandatory = $true)]
        [string] $ExportFolder,

        [Parameter(Mandatory = $true)]
        [string] $FileName
    )

    if ([string]::IsNullOrWhiteSpace($FileName) -or $FileName -ne [System.IO.Path]::GetFileName($FileName)) {
        throw 'Report filename must be a file name, not a path.'
    }

    $initialPath = Join-Path $ExportFolder $FileName

    if (-not (Test-Path -LiteralPath $initialPath)) {
        return $initialPath
    }

    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($FileName)
    $extension = [System.IO.Path]::GetExtension($FileName)

    for ($attempt = 1; $attempt -le 999; $attempt++) {
        $candidateName = '{0}_{1:000}{2}' -f $baseName, $attempt, $extension
        $candidatePath = Join-Path $ExportFolder $candidateName

        if (-not (Test-Path -LiteralPath $candidatePath)) {
            return $candidatePath
        }
    }

    throw 'Could not create a non-colliding report filename.'
}

function Write-DupliViewCsvLines {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Path,

        [Parameter(Mandatory = $true)]
        [string[]] $Lines
    )

    $encoding = New-Object System.Text.UTF8Encoding -ArgumentList $true
    $stream = $null
    $writer = $null

    try {
        $stream = New-Object System.IO.FileStream -ArgumentList @($Path, [System.IO.FileMode]::CreateNew, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None)
        $writer = New-Object System.IO.StreamWriter -ArgumentList @($stream, $encoding)
        $stream = $null

        foreach ($line in $Lines) {
            $writer.WriteLine($line)
        }
    }
    finally {
        if ($writer) {
            $writer.Dispose()
        }
        elseif ($stream) {
            $stream.Dispose()
        }
    }
}

function Export-DupliViewDuplicateReport {
    param(
        [Parameter(Mandatory = $true)]
        $Records,

        [Parameter(Mandatory = $true)]
        [string] $ExportFolder,

        [Parameter(Mandatory = $true)]
        [string] $FileName,

        [Parameter(Mandatory = $true)]
        [string[]] $CsvColumns
    )

    if (-not (Test-Path -LiteralPath $ExportFolder -PathType Container)) {
        throw 'Export folder does not exist.'
    }

    $reportPath = Get-DupliViewAvailableReportPath -ExportFolder $ExportFolder -FileName $FileName
    $recordList = @($Records)

    $lines = @()
    if ($recordList.Count -eq 0) {
        $lines = [string[]] @(Get-DupliViewCsvHeaderLine -Columns $CsvColumns)
    }
    else {
        $lines = [string[]] @($recordList | Select-Object -Property $CsvColumns | ConvertTo-Csv -NoTypeInformation)
    }

    Write-DupliViewCsvLines -Path $reportPath -Lines $lines

    return $reportPath
}

function Export-DupliViewErrorReport {
    param(
        [Parameter(Mandatory = $true)]
        $ErrorRecords,

        [Parameter(Mandatory = $true)]
        [string] $ExportFolder,

        [Parameter(Mandatory = $true)]
        [string] $FileName
    )

    if (-not (Test-Path -LiteralPath $ExportFolder -PathType Container)) {
        throw 'Export folder does not exist.'
    }

    $reportPath = Get-DupliViewAvailableReportPath -ExportFolder $ExportFolder -FileName $FileName
    $columns = @('Time', 'Stage', 'Path', 'Error')
    $recordList = @($ErrorRecords)

    $lines = @()
    if ($recordList.Count -eq 0) {
        $lines = [string[]] @(Get-DupliViewCsvHeaderLine -Columns $columns)
    }
    else {
        $lines = [string[]] @($recordList | Select-Object -Property $columns | ConvertTo-Csv -NoTypeInformation)
    }

    Write-DupliViewCsvLines -Path $reportPath -Lines $lines

    return $reportPath
}
