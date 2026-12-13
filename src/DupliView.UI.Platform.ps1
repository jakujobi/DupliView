# Windows platform adapter used by the DupliView UI.
# Keep drive enumeration, Explorer, and clipboard side effects here so the
# setup and results views can be tested without touching real devices.

function Get-DupliViewDriveRecords {
    param(
        # Tests can inject lightweight records; production uses real drives.
        [object[]] $Drives
    )

    $records = New-Object System.Collections.ArrayList
    if (-not $Drives) {
        $Drives = @([System.IO.DriveInfo]::GetDrives())
    }

    foreach ($drive in $Drives) {
        $path = [string] $drive.Name
        $label = ''
        $status = 'Ready'
        $isReady = $false
        $typeLabel = 'Drive'

        switch ($drive.DriveType) {
            ([System.IO.DriveType]::Fixed) { $typeLabel = 'Local disk' }
            ([System.IO.DriveType]::Removable) { $typeLabel = 'Removable disk' }
            ([System.IO.DriveType]::Network) { $typeLabel = 'Network drive' }
            ([System.IO.DriveType]::CDRom) { $typeLabel = 'Optical drive' }
            ([System.IO.DriveType]::Ram) { $typeLabel = 'RAM disk' }
            default { $typeLabel = 'Drive' }
        }

        # Touching IsReady or VolumeLabel on a disconnected network drive can
        # block the UI thread for many seconds. Leave those checks for the
        # user's explicit add/scan action.
        if ($drive.DriveType -eq [System.IO.DriveType]::Network) {
            $status = 'Not checked'
        }
        else {
            try {
                $isReady = [bool] $drive.IsReady
            }
            catch {
                $isReady = $false
            }

            if (-not $isReady) {
                $status = 'Not ready'
            }
            else {
                try {
                    $label = [string] $drive.VolumeLabel
                }
                catch {
                    $label = ''
                }
            }
        }

        [void] $records.Add([pscustomobject] [ordered] @{
            Path = $path
            Label = $label
            TypeLabel = $typeLabel
            Status = $status
            IsReady = $isReady
        })
    }

    return @($records | Sort-Object -Property Path)
}

function Get-DupliViewLocationDisplayType {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Path,

        $Drives
    )

    $kind = Get-DupliViewLocationKind -Path $Path

    if ($kind -eq 'Drive') {
        foreach ($drive in @($Drives)) {
            if ([string]::Equals([string] $drive.Path, $Path, [System.StringComparison]::OrdinalIgnoreCase)) {
                if ($drive.TypeLabel -eq 'Network drive') {
                    return 'Network drive'
                }

                return 'Drive'
            }
        }

        return 'Drive'
    }

    if ($kind -eq 'Network') {
        return 'Network path'
    }

    return 'Folder'
}

function Get-DupliViewPathAvailability {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Path
    )

    try {
        $exists = Test-Path -LiteralPath $Path -PathType Container
    }
    catch {
        $exists = $false
    }

    return [pscustomobject] @{
        Path = $Path
        Exists = [bool] $exists
        Status = $(if ($exists) { 'Ready' } else { 'Not available' })
    }
}

function Test-DupliViewExportFolderState {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Path
    )

    $exists = $false
    $writable = $false

    try {
        $exists = Test-Path -LiteralPath $Path -PathType Container
        if ($exists) {
            $writable = Test-DupliViewFolderWritable -Folder $Path
        }
    }
    catch {
        $exists = $false
        $writable = $false
    }

    return [pscustomobject] @{
        Path = $Path
        Exists = [bool] $exists
        Writable = [bool] $writable
    }
}

function Copy-DupliViewTextToClipboard {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Text
    )

    [System.Windows.Forms.Clipboard]::SetText($Text)
}

function Open-DupliViewReportFile {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Path
    )

    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        throw 'The report file no longer exists.'
    }

    $startInfo = New-Object System.Diagnostics.ProcessStartInfo
    $startInfo.FileName = $Path
    $startInfo.UseShellExecute = $true
    [void] [System.Diagnostics.Process]::Start($startInfo)
}

function Show-DupliViewPathInExplorer {
    param(
        [Parameter(Mandatory = $true)]
        [string] $Path,

        [switch] $Select
    )

    if (-not (Test-Path -LiteralPath $Path)) {
        throw 'That file or folder no longer exists.'
    }

    if ($Select -and (Test-Path -LiteralPath $Path -PathType Leaf)) {
        $arguments = '/select,"{0}"' -f $Path
    }
    else {
        $arguments = '"{0}"' -f $Path
    }

    [void] [System.Diagnostics.Process]::Start('explorer.exe', $arguments)
}
