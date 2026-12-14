# Share With Coworkers

Expected result: You can give coworkers the DupliView folder and explain how to run a report-only scan.

DupliView is meant to be simple to run from its folder. It does not require coworkers to know PowerShell commands for normal use.

## Safety Message To Share

DupliView is report-only. It reads selected folders and writes CSV reports. It does not change files.

Reports contain full file paths, which may include staff names or sensitive file names. Share reports only with authorized people.

Use this message when sending it to a coworker:

DupliView makes CSV reports of exact duplicate files in folders you choose. It does not change your files. Start with a small folder such as `C:\Users\Example\Documents\TestDuplicates`, then review the CSV in Excel. Reports contain full file paths, so share them only with authorized people.

## What To Include

Give coworkers the full DupliView release ZIP or the complete DupliView folder. They should keep the files together in one folder.

They can start DupliView with:

- `Run DupliView.cmd`
- `Run DupliView.bat`

They should not need admin rights for a normal report-only scan of folders their Windows account can read.

## Basic Instructions For Coworkers

1. Open DupliView.
2. Click `Add folders...` for a normal folder, `Add drives...` for a whole drive, or `Enter path...` for a path such as `L:\` or `\\server\share`.
   If they add the same location again with a trailing-slash difference, DupliView keeps one entry.
3. Check that each location shows `Ready`.
4. Check `Save report to`.
   They can keep the default `Reports` folder or click `Browse...` to choose another writable folder.
5. Leave `Show advanced scan options` collapsed unless they need hidden files, Windows System files, Office lock files, empty files, a minimum size, or a separate error CSV.
6. Click `Start scan`.
7. Watch the progress screen. Use `Stop scan` if a scan needs to stop.
8. When finished, select a duplicate group to see every matching path.
9. Use `Copy group paths`, `Show folder`, and `Open CSV` directly. Open `More actions` for `Copy report path`, `Show report folder`, `Help`, and `Close`.
10. Open `Coverage` if they need to check whether every location could be read.

## What This Does Not Do

This guide does not change coworker files, change permissions, or set up shared-drive access. It only explains how to share the DupliView folder and describe the report-only scan.
