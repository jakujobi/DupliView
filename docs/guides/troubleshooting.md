# Troubleshooting

Expected result: You can tell whether DupliView is blocked by Windows, blocked by security software, or waiting on a slow scan.

DupliView is report-only. It reads selected folders and writes CSV reports. It does not change scanned files.

## The window opens and then closes

If DupliView opens for a moment and disappears, run `Run DupliView.bat`. That launcher keeps the console visible and pauses after PowerShell exits so you can read the message. `Run DupliView.cmd` hides the console, so it does not show startup errors.

Common causes:

- Windows blocked the PowerShell script because the folder came from a downloaded ZIP.
- Antivirus or endpoint security blocked the PowerShell command line.
- The DupliView folder was copied without all project files, including the `src` folder.
- The user account cannot read the DupliView folder or one of its required files.

Do not disable antivirus to run DupliView. If a work computer blocks PowerShell scripts, ask IT to review the DupliView folder and the source files.

## The scan will not start because the report folder is not writable

If the DupliView folder is read-only, the window can still open. DupliView tries to create the default `Reports` folder only when the scan starts.

If the footer or `Cannot start:` message says the report folder is not writable:

1. Click `Browse...` beside `Save report to`.
2. Pick another writable folder for the report.
3. Click `Start scan` again.
4. If a custom report folder also fails, check that your Windows account can write there.

## A location does not show Ready

Check the `Status` column in the location list.

- `Not available` means Windows could not find or reach the folder, drive, or path. In the `Add drives...` picker, a local or removable drive that exists but is not ready, such as an unplugged USB drive, shows `Not ready`.
- `Not checked` on a network drive in the `Add drives...` picker means DupliView did not contact it while building the drive list. The location list checks availability when the drive is added and when the scan starts.

Remove the location with `Remove selected`, reconnect the drive, or check the path with `Enter path...`.

## Antivirus reports suspicious PowerShell activity

Some security tools treat PowerShell launchers cautiously, especially when a command starts a script from a `.cmd` or `.bat` file. DupliView uses PowerShell because it is a no-install Windows script, not because it needs admin access.

The production app does not make internet calls, upload files, create services, edit the registry, or change scanned files. If you choose a UNC or mapped-drive location, Windows file sharing is used only to read the selected files for the report-only scan. The launchers only start the local DupliView scripts.

If security software blocks the app:

1. Keep the warning visible.
2. Check that the folder came from the project repository or a trusted internal share.
3. Ask IT or the repository owner to review `DupliView.ps1`, `src/`, `tools/Start-DupliView.ps1`, and the launchers.
4. Share the warning text with the maintainer if it looks like a false positive.

## A scan seems stuck

Large folders and shared drives can take time. A scan may spend a long time discovering files or comparing large same-size groups.

Check:

- The current phase under `Progress`.
- `Files after filters` to see how many files passed the scan settings.
- `Files compared` to see whether content comparison is moving.
- `Current location` to see which drive or folder is being read.
- `Show more details` for the active technical log message, or click it to expand the full log.

For a first test, scan a small folder before scanning a full shared drive.

If you need to stop waiting, click `Stop scan`. DupliView stops the active scan and opens a stopped-results screen. A stopped scan is not a complete report. Start a new scan later if you still need the results.

## The CSV is empty

An empty report means DupliView did not find duplicate groups with matching file content.

Possible reasons:

- The files have the same name but different content.
- The files have the same size but different content.
- `Minimum file size (MB)` excluded the files.
- `Skip empty files` excluded zero-byte files.
- Hidden files, Windows System files, or Office lock files were excluded because their advanced options were unchecked.
- An Office lock file marked System was excluded because `Include Windows System files` was unchecked.
- The selected folder did not contain readable duplicate files.

Open `Coverage` to see which exclusions applied and whether any location could not be read.

## The results are hard to read in a small window

At 980x720, setup needs a small scroll for the advanced toggle. At the 900x560 minimum, setup scrolls through its cards. In results, the detail pane hides the group metadata and the double-click hint; the path list shows several rows at 980x720 and one row at a time at 900x560. If the window is still too small for your screen, enlarge it, or use `Copy group paths` and review the CSV in Excel.

## What this does not do

This guide does not change Windows security settings, disable antivirus, alter files, or clean up duplicate results. It only helps explain report-only startup and scan issues.
