# Skipped Files And Errors

Expected result: You understand why `Skipped` may be greater than zero and when an error CSV may help.

DupliView is report-only. When it cannot read something, it records what happened and keeps scanning the files it can read.

## What Skipped Means

`Skipped` is a combined count. It can include:

- Files Windows would not let DupliView read.
- Files locked by another program.
- Empty files when `Skip empty files` is checked.
- Files smaller than the `Minimum file size (MB)` setting.
- Files left out by `Include hidden files`, `Include Windows System files`, or `Include Office lock files`.

Skipped files are not included in duplicate matching for that scan.

The `Coverage` tab separates these reasons. It lists intentional exclusions, such as hidden files or small files, separately from problems, such as files that could not be hashed.

## Use The Error CSV

1. Expand `Show advanced scan options`.
2. Check `Create error CSV`.
3. Run the scan with `Start scan`.
4. When the scan finishes, read the `Report file` path at the bottom of the results window.
5. Look in the same folder for the separate error CSV.

The error CSV is useful when you need to explain why a location had unreadable files. It can also help IT understand whether your Windows account needs read access to a folder such as `L:\` or `\\server\share`.

The error CSV columns are:

`Time`: date and time DupliView recorded the error.

`Stage`: scan step where the error happened.

`Path`: file or folder path involved.

`Error`: error message returned by Windows or DupliView.

## Check The Status During A Scan

The progress screen shows:

- `Files after filters`: files that passed the scan settings.
- `Files compared`: same-size files whose contents were checked.
- `Skipped`: the combined count described above.
- `Problems`: files DupliView could not read.
- `Duplicate groups`: exact-match groups found among readable files.

Click `Show more details` for the expanded step-by-step log.

## After The Scan

Open the `Coverage` tab. Check:

- `Locations unavailable` to see whether a selected drive or folder was missing.
- `Intentional exclusions` to see which scan settings left files out.
- `Problems` to see files that could not be read.
- `Files below inaccessible folders` to see why an inaccessible folder has no size estimate.

An inaccessible folder is unknown, not zero. The results cover only what was readable.

## What This Does Not Do

This guide does not bypass Windows access rules, change locked files, or change file ownership. It only explains why DupliView may skip files in a report-only scan.
