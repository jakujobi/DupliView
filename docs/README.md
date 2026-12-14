# DupliView documentation

This folder has the practical docs for using and sharing DupliView. Release ZIPs also include `START HERE.txt` in the top-level folder.

DupliView is report-only. It reads selected folders and writes CSV reports. It does not change scanned files.

## Start here

- [First Scan](guides/first-scan.md): run a small scan and find the CSV report.
- [Network Drive Scan](guides/network-drive-scan.md): scan `L:\` or a shared path such as `\\server\share`.
- [Read The CSV](guides/read-the-csv.md): understand duplicate groups in Excel.
- [Skipped Files And Errors](guides/skipped-files-and-errors.md): understand skipped files and optional error CSVs.
- [Share With Coworkers](guides/share-with-coworkers.md): send DupliView to someone else and explain the basics.
- [Troubleshooting](guides/troubleshooting.md): handle startup problems, read-only report destinations, antivirus blocks, and long scans.

## Project docs

- [Release Checklist](developer_docs/RELEASE_CHECKLIST.md): checks before publishing a ZIP.
- [Release Process](developer_docs/RELEASE_PROCESS.md): exact maintainer steps for test, package, verify, and publish.
- [Checksum Verification](developer_docs/CHECKSUM_VERIFICATION.md): how to verify a release ZIP hash.
- [Screenshots](SCREENSHOTS.md): a short description of the current Windows interface.
- [Contributing](../CONTRIBUTING.md): safety rules and development notes.
- [Release Packaging Script](../tools/New-ReleasePackage.ps1): creates the release ZIP and SHA-256 checksum.
- UI redesign design notes, independent reviews, screenshots, and verification evidence are kept in the repository under `docs/developer_docs/ui-redesign/` and are not included in the release ZIP.

## Safety reminder

DupliView does not delete, move, rename, overwrite, upload, or modify scanned files. The docs should stay inside that same boundary.
