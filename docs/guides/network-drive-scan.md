# Network Drive Scan

Expected result: You add a mapped drive or shared path and understand why the scan may take longer than a local scan.

Use generic shared-drive examples such as `L:\` or `\\server\share`. Do not use private client names or personal paths when sharing screenshots or reports.

## Before You Start

DupliView is report-only. It reads files it can access and writes a CSV report. It does not change files or shared-drive settings.

For setup and basic requirements, see the README.

## Add A Mapped Drive

1. Open DupliView.
2. Click `Add drives...`.
3. Select the mapped drive, such as `L:`, and click `Add selected`.
   In the `Add drives...` picker, network drives show `Not checked` in the `Status` column because DupliView does not contact them while the list is being built.
4. Check that the drive appears in the location list. If it is available, the status changes to `Ready`; otherwise it shows `Not available`.
5. Check `Save report to`.
   You can keep the default `Reports` folder or click `Browse...` to choose another writable location.
6. Leave `Show advanced scan options` collapsed unless you need to change empty-file, minimum-size, error-CSV, or file-attribute behavior.
7. Click `Start scan`.

## Add A Shared Path

1. Click `Enter path...`.
2. Enter a shared path such as `\\server\share`.
3. Click `Add location`.
   If the same path is already listed with or without a trailing slash, DupliView keeps one entry.
4. Check the location status. A path that Windows cannot reach now shows `Not available` instead of `Ready`.
5. Click `Start scan` when your locations and options are ready.

## Why It Can Take Time

Shared drives can contain many folders and large files. DupliView may also wait while Windows responds to read requests.

Watch the progress screen to see whether DupliView is discovering files, grouping by size, comparing contents, or writing the report.

`Files after filters`, `Files compared`, `Skipped`, and `Problems` can help explain the final count. Some files may be locked by another program or hidden from your account. If many expected files are skipped, ask IT whether your Windows account has read access to that location.

If you need to stop a long scan, click `Stop scan`. DupliView stops the active scan and leaves scanned files unchanged. A stopped scan is not a complete report. Start a new scan later if you need complete results.

After the scan, open the `Coverage` tab. It separates intentional exclusions from files or folders that could not be read. If a folder could not be read, the report covers only what was readable.

## What This Does Not Do

This guide does not change shared-drive contents, permissions, or Windows drive setup. It only explains how to include a mapped drive or shared path in a report-only scan.
