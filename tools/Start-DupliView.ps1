# Hidden launcher wrapper. Run DupliView.cmd starts this script without a
# console window; if startup fails, show a readable message box instead of
# leaving the user with a silently closed app.
$ErrorActionPreference = 'Stop'

try {
    $appPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'DupliView.ps1'
    & $appPath
}
catch {
    Add-Type -AssemblyName System.Windows.Forms
    $message = @(
        'DupliView could not start.'
        ''
        $_.Exception.Message
        ''
        'Run DupliView.bat to see the full error in a console window.'
    ) -join [Environment]::NewLine

    [void] [System.Windows.Forms.MessageBox]::Show(
        $message,
        'DupliView',
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Error
    )
}
