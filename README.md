# DupliView

A safe, no-install Windows duplicate-file report tool.

DupliView helps people find exact duplicate files in selected folders, drives, or shared locations. It scans by file size first, hashes only possible matches with SHA-256, then writes duplicate groups to a CSV report.

DupliView is report-only. It never deletes, moves, renames, overwrites, uploads, or modifies scanned files.

## Screenshot

The redesigned window separates choosing locations, watching a scan, and reviewing results. The setup screen keeps locations, report destination, and scan options together.

![DupliView setup](docs/images/dupliview-main-window.png)

More screenshots are in [DupliView screenshots](docs/SCREENSHOTS.md).

## Safety Guarantee

DupliView is intentionally limited to reporting. During a scan, it reads file metadata and file contents needed to compute hashes, then writes CSV reports to the selected export folder.

DupliView never:

- Deletes scanned files.
- Moves scanned files.
- Renames scanned files.
- Overwrites scanned files.
- Uploads files.
- Modifies scanned files.
- Requires administrator rights.
- Installs services, scheduled tasks, registry entries, or executables.

The results screen can open Explorer at a selected file or report folder. Those buttons only reveal existing paths; they do not change files.

Reports contain full file paths, which may include staff names or sensitive file names. Share reports only with authorized people. DupliView does not upload anything or contact the internet.

## Features

- No install required.
- Runs through a `.cmd` or `.bat` launcher.
- Three clear states: choose locations, watch progress, review results.
- Supports whole drives, folders, mapped drives such as `L:\`, and UNC paths such as `\\server\share`.
- Drive picker shows local, removable, optical, and network drives without blocking on disconnected network drives.
- Keeps one scan-location entry when the same folder is added again with different trailing slashes.
- Warns when one selected folder is inside another.
- Collapsed advanced scan options with a plain-language summary.
- Real scan phases, observed counts, elapsed time, and an in-window Stop scan action.
- A short technical log preview stays visible during a scan and expands on demand.
- Results show duplicate groups, extra paths, an estimated extra copy size, and files compared.
- Search, drive filter, and sort across the duplicate groups.
- Selected group shows every matching path and a full-path preview.
- Copy group paths for the selected group, or reveal a selected file in Explorer.
- By-location summaries and a Coverage tab that separates intentional exclusions, unreadable items, and unknown inaccessible folder sizes.
- Built-in help with the report-only and privacy reminders.
- Finds exact duplicates by size plus SHA-256 hash.
- Exports duplicate groups to CSV for Excel review.
- Optional error CSV for unreadable or failed-hash files.
- Keeps existing reports by adding a numeric suffix when a report filename already exists.

## Requirements

- Windows 10 or Windows 11.
- Windows PowerShell 5.1 or newer.
- Built-in .NET Framework desktop components used by Windows Forms and System.Drawing.
- Read access to the folders being scanned.
- Write access to the selected export folder.
- No administrator rights required.
- No internet connection required for normal use.

## Dependencies

Normal users do not need to install app dependencies. DupliView uses Windows components that are already present on normal Windows 10/11 desktop systems:

- `powershell.exe` for running the script.
- Windows Forms and System.Drawing for the desktop window.
- PowerShell file and CSV commands such as `Get-FileHash` and `Export-Csv`.

Optional:

- Excel, LibreOffice, or another spreadsheet app to open CSV reports. A text editor also works.

Developer-only:

- Pester 4.10.1 for tests.
- `Compress-Archive` and `Get-FileHash` for building release ZIPs with `tools\New-ReleasePackage.ps1`.

Places to watch:

- Windows Server Core or locked-down kiosk images may not have the desktop UI components needed for Windows Forms.
- Some managed work computers block PowerShell launchers, even safe local scripts.
- If a ZIP is downloaded from the internet, Windows or security software may mark it as untrusted until IT reviews it.
- Network-share scans depend on the user's normal Windows read permissions for that share.

## How To Run

1. Download or clone the repository.
2. Open the DupliView folder.
3. For release ZIPs, read `START HERE.txt`.
4. Double-click `Run DupliView.cmd`. It starts the window without leaving a PowerShell console open.
5. If the window does not open, run `Run DupliView.bat` instead. That launcher keeps the console visible and pauses after any error.

`Run DupliView.cmd` starts a hidden PowerShell host that runs `tools\Start-DupliView.ps1`. That wrapper starts `DupliView.ps1` and shows a message box if startup fails.

`Run DupliView.bat` is the visible diagnostic launcher. It runs:

```cmd
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0DupliView.ps1"
```

`-ExecutionPolicy Bypass` applies only to that one run.

## How To Scan

1. Click `Add drives...` to choose whole drives, `Add folders...` for a normal folder, or `Enter path...` for a mapped drive or UNC path.
2. Add one or more locations. The list shows each location, its type, and whether it is available.
3. Keep the default `Reports` folder or use `Browse...` to choose another existing folder.
4. Optionally open `Show advanced scan options` to change hidden, System, Office lock, empty-file, minimum-size, or error-CSV behavior.
5. Click `Start scan`.
6. Watch the progress screen. Discovery, size grouping, content comparison, and report writing are shown separately.
7. Use `Stop scan` if you need to stop. Closing the window during a scan also asks before stopping.
8. Review the duplicate groups. Select a group to see every matching path and a full-path preview.
9. Use the search box, drive filter, and sort list to find large groups.
10. Open `By location` or `Coverage` for scope and error details.
11. Use `Copy group paths`, `Show folder`, and `Open CSV` directly. Open `More actions` for `Copy report path`, `Show report folder`, `Help`, and `Close`.

## Scan Options

- `Minimum file size (MB)`: skips files smaller than the selected size.
- `Skip empty files`: skips zero-byte files when checked.
- `Create error CSV`: writes a separate CSV for unreadable files or failed hash attempts when errors occur.

The defaults are meant for normal use. You can scan without changing them.

### Advanced Scan Options

These options are unchecked by default. DupliView uses Windows file attributes, not file names, to decide what is hidden or System.

- `Include hidden files`: includes ordinary files marked Hidden. Office lock files still need `Include Office lock files`.
- `Include Windows System files`: includes files marked with the Windows System attribute. Anything marked System needs this option, even when another option is also checked.
- `Include Office lock files`: includes Office owner/lock files, such as `~$Report.xlsx`. Hidden lock files need only this option unless they are also marked System.

An ordinary file marked both Hidden and System needs both `Include hidden files` and `Include Windows System files`. A visible non-Office file whose name starts with `~$` is treated as an ordinary file.

## Progress, Results, And Coverage

The progress screen shows:

- `Files found`: files seen during discovery.
- `Files after filters`: files that passed visibility, size, and attribute filters.
- `Files compared`: same-size files whose contents have been read and compared.
- `Skipped`: errors plus empty-file, minimum-size, and advanced-filter exclusions.
- `Duplicate groups`: shown only when the scan can calculate them.
- `Elapsed` and the current phase.

The results screen shows duplicate groups, extra paths, an estimated extra copy size, and files compared. Extra copy size is a path-based estimate. It is not a guarantee of recoverable disk space.

`By location` summarizes matching paths by drive, share, or folder. Matching-path sizes overlap between locations, so they are not additive.

`Coverage` separates intentional exclusions from access errors and unknown inaccessible-folder sizes. If a location could not be read completely, the result covers only what was readable. Windows does not report the size of an inaccessible subtree, so that total is unknown, not zero.

## How To Read The CSV

Each row is one file that belongs to a duplicate group. Rows with the same `DuplicateGroup` value have identical file content according to the configured hash algorithm.

Review duplicate groups manually. DupliView does not decide which file to keep and does not perform cleanup.

## CSV Columns

- `DuplicateGroup`: Stable group label within one report, such as `Group001`.
- `GroupFileCount`: Number of files in that duplicate group.
- `RootScanned`: Selected root folder that produced the file.
- `DriveOrSource`: Drive letter such as `L:` or a readable network share root.
- `FileName`: File name only.
- `FileExtension`: File extension such as `.pdf`, `.docx`, or `.xlsx`.
- `FolderPath`: Folder containing the file.
- `FullPath`: Full path to the file.
- `SizeBytes`: File size in bytes.
- `SizeMiB`: File size in mebibytes, rounded to 2 decimal places.
- `Hash`: SHA-256 content hash by default.
- `LastModified`: Last write time reported by Windows.
- `ExportedAt`: Date and time the report rows were created.

## Configuration

The launcher keeps defaults near the top of `DupliView.ps1`:

```powershell
$MinimumSizeMB = 0
$SkipEmptyFiles = $true
$CreateErrorLog = $false
$IncludeHiddenFiles = $false
$IncludeSystemFiles = $false
$IncludeOfficeLockFiles = $false
$DefaultReportFolderName = 'Reports'
$HashAlgorithm = 'SHA256'
$ReportOnlyMode = $true
$CsvColumns = @(...)
```

Normal users do not need to edit these settings.

The GUI exposes the common options directly. The script configuration remains useful for maintainers who want to change defaults before sharing the tool with a team.

## Known Limitations

- The redesigned UI is a review candidate on the `ui-ux-redesign` branch. It is not merged into `main` and not released.
- At the 900x560 minimum, setup scrolls through its cards and the results detail pane is compact: group metadata and the double-click hint are hidden, and the path list shows one row at a time. At 980x720 the results path list is taller and setup needs only a small scroll for the advanced toggle. Enlarging the window is recommended for comparing long path lists.
- Whole-drive scanning can take a long time and may include junctions, mount points, or cloud placeholders depending on Windows and policy. Those behaviors are not certified by this branch.
- Disconnected network drives are not queried while the drive picker is being built. Adding or scanning a network path can still wait for Windows to answer.
- Locked or unreadable files may be skipped.
- Files that change while a scan is running may produce stale results.
- This finds exact duplicates, not similar photos or fuzzy matches.
- There are no deletion or cleanup features.

## Tutorials And Guides

The full documentation starts at [DupliView Documentation](docs/README.md).

User guides:

- [First Scan](docs/guides/first-scan.md)
- [Network Drive Scan](docs/guides/network-drive-scan.md)
- [Read The CSV](docs/guides/read-the-csv.md)
- [Skipped Files And Errors](docs/guides/skipped-files-and-errors.md)
- [Share With Coworkers](docs/guides/share-with-coworkers.md)
- [Troubleshooting](docs/guides/troubleshooting.md)

## Development And Testing

Production use does not require Pester. Tests use Pester for development.

The current test suite is written for Windows PowerShell 5.1 and Pester 4.10.1. GitHub Actions pins that version so CI matches the local Windows target.

Run tests from the repository root:

```powershell
Import-Module Pester -RequiredVersion 4.10.1 -Force
Invoke-Pester -Script .\tests\DupliView.Tests.ps1 -EnableExit
```

If Pester is not installed, install it for development only:

```powershell
Install-Module Pester -RequiredVersion 4.10.1 -Scope CurrentUser
```

The test suite creates temporary folders and files under the system temp directory and removes only those temporary test folders.

Before changing the GUI or docs, run the tests and check that the safety scan still passes.

GitHub Actions also runs the Pester suite on Windows for pushes and pull requests.

## Create A Release ZIP

Maintainers can build the release ZIP from a clean checkout. Replace `0.3.0` with the new release version; do not reuse the published `0.2.0` version:

```powershell
.\tools\New-ReleasePackage.ps1 -Version 0.3.0
```

The script writes `dist\DupliView-0.3.0.zip` and `dist\DupliView-0.3.0.zip.sha256`. The ZIP is source-inclusive: it includes the user-facing files, source modules, tests, maintainer docs, screenshots, packaging script, and `Reports\.gitkeep`; it does not include generated CSV reports, old ZIPs, `.git`, or local temp files. Normal users can ignore the developer files and start with `START HERE.txt`.

## License

DupliView is licensed under the MIT License. See `LICENSE`.
