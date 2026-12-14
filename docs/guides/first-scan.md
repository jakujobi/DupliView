# First Scan

Expected result: You run a small local scan and get a CSV report you can open in Excel.

Use a small test folder first, such as `C:\Users\Example\Documents\TestDuplicates`. This helps you see how DupliView reports results before you scan a larger place.

## Before You Start

DupliView is report-only. It reads file details and writes a CSV report. It does not change your files.

For setup and basic requirements, see the README.

## Steps

1. Open DupliView with `Run DupliView.cmd`.
2. Click `Add folders...`.
3. Choose `C:\Users\Example\Documents\TestDuplicates`.
4. Check the location list. The folder should show `Ready` in the `Status` column.
5. Check `Save report to`.
   You can keep the default `Reports` folder or click `Browse...` to choose another folder.
   DupliView creates the default `Reports` folder when the scan starts.
   If the DupliView folder is read-only, click `Browse...` and pick a writable folder you can find later.
6. Leave `Show advanced scan options` collapsed for a normal first scan. The defaults skip empty files and hidden, System, and Office lock files, and do not write a separate error CSV.
7. Click `Start scan`.

## While The Scan Runs

The progress screen shows four phases:

- `Discovering files`
- `Grouping by size`
- `Comparing contents`
- `Writing report`

The counts are:

- `Files found`: files DupliView has seen.
- `Files after filters`: files that passed the current filters.
- `Files compared`: same-size files whose contents have been checked.
- `Skipped`: files left out because they were empty, too small, filtered, or unreadable.
- `Problems`: files DupliView could not read.
- `Duplicate groups`: shown when the groups have been calculated.
- `Elapsed`: time since the scan started.

Click `Show more details` only if you need the expanded technical log. Use `Stop scan` if you need to stop.

## When The Scan Finishes

The results screen opens on the `Duplicate groups` tab.

1. Read the summary numbers: duplicate groups, extra paths, estimated extra copy size, and files compared.
2. Select a group in the list. Every matching path for that group appears below. The paths have identical contents, but names and dates may differ. No copy is marked as the original.
3. Click a path to see its full location in the read-only path preview box below the group details.
4. Use `Copy group paths` if you want to paste the matching paths into an email or note. Copied paths may include staff names or sensitive file names; share them only with authorized people.
5. Use `Show folder` to open the folder for the selected path in File Explorer.
6. Open the `By location` tab to see matching paths summarized by drive or folder.
7. Open the `Coverage` tab to see whether every location could be read completely.
8. Read the `Report file` path at the bottom of the window.
9. Click `Open CSV` to open the report in Excel. For `Copy report path` or `Show report folder`, open `More actions` next to the report row.

## What This Does Not Do

This guide does not change files, choose which copy is best, or tell you to alter anything DupliView reports. It only helps you create and find the report.
