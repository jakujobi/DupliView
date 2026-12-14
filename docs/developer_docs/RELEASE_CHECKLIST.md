# Release Checklist

Use this checklist before publishing a DupliView ZIP.

## 0.3.0 Release Status

Status: release package built and locally verified on 2026-12-14 after PR #5 and PR #6 were merged into `main`.

Artifacts:

- `dist/DupliView-0.3.0.zip`
- `dist/DupliView-0.3.0.zip.sha256`

Completed checks:

- [x] Version is documented as `0.3.0`.
- [x] `CHANGELOG.md` has a dated `0.3.0 - 2026-12-14` release section.
- [x] PR #5 (`advanced-scan-options`) and PR #6 (`ui-ux-redesign`) were reviewed and merged into `main`.
- [x] `README.md` matches the current GUI, dependencies, and first-run workflow.
- [x] `START HERE.txt` tells users to extract the ZIP first and keep files together.
- [x] Screenshots use sample paths only and match the current GUI.
- [x] Pester suite passes: 114 passed, 0 failed, 0 skipped.
- [x] Windows CI passed for the merged changes.
- [x] Release ZIP was generated with `tools/New-ReleasePackage.ps1`.
- [x] Release ZIP contents were inspected.
- [x] Checksum verification instructions are documented.
- [x] Release process instructions are documented.
- [x] `Reports/` contains only `.gitkeep`.
- [x] `dist/` contains the current `0.3.0` ZIP and checksum.
- [x] Whitespace and line-ending checks are clean.
- [x] Fresh-folder desktop flow passed with synthetic fixtures at 1120x760, 980x720, and 900x560.

Known gaps carried into `0.3.0` (tracked as GitHub issues):

- #7 confirm before discarding in-memory results after report-write failure
- #8 explicit empty states for no-duplicates and single-location results
- #9 target-hardware Narrator, high-contrast, and scaled-DPI verification
- #10 avoid blocking the UI while validating or scanning unavailable network paths
- #11 define and test filesystem edge policy for junctions, hard links, and cloud placeholders
- #12 run a formative usability walkthrough with office staff

Published as GitHub release `0.3.0` with the ZIP and checksum attached.

## 0.2.0 Release Status

Status: release package built and locally verified on 2026-06-22.

Artifacts:

- `dist/DupliView-0.2.0.zip`
- `dist/DupliView-0.2.0.zip.sha256`

Completed checks:

- [x] Version is documented as `0.2.0`.
- [x] `CHANGELOG.md` has a dated `0.2.0 - 2026-06-22` entry.
- [x] `README.md` matches the current GUI, dependencies, and first-run workflow.
- [x] `START HERE.txt` tells users to extract the ZIP first and keep files together.
- [x] Screenshots use sample paths only.
- [x] Pester suite passes.
- [x] Release ZIP was generated with `tools/New-ReleasePackage.ps1`.
- [x] Release ZIP contents were inspected.
- [x] Checksum verification instructions are documented.
- [x] Release process instructions are documented.
- [x] `Reports/` contains only `.gitkeep`.
- [x] `dist/` contains only the current `0.2.0` ZIP and checksum.
- [x] Whitespace and line-ending checks are clean.

Not completed by this local checklist:

- [ ] Commit the release-ready changes.
- [ ] Create a release tag, if this repository uses tags.
- [ ] Upload or distribute the ZIP through the chosen release channel.

## Version Check

- Confirm the version or release name. New packages must not reuse the published `0.2.0` or `0.3.0` packages.
- Update `CHANGELOG.md`.
- Confirm `LICENSE` uses the correct copyright name.
- Confirm `README.md` matches the current GUI.
- Confirm `README.md` still lists normal-user, optional, and developer-only dependencies accurately.
- Confirm `docs/SCREENSHOTS.md` screenshots match the current GUI.
- Confirm screenshots use sample paths only and do not show private folders, client names, or personal data.

## Test Check

Use Windows PowerShell 5.1 with Pester 4.10.1.

Run from the repository root:

```powershell
Import-Module Pester -RequiredVersion 4.10.1 -Force
Invoke-Pester -Script .\tests\DupliView.Tests.ps1 -EnableExit
```

The release is not ready if any test fails.

## Manual Smoke Check

Use a small fake folder, not real user data:

```text
C:\Users\Example\Documents\TestDuplicates
```

Check:

- `Run DupliView.cmd` opens the GUI at the setup screen without leaving a PowerShell console open.
- `Run DupliView.bat` opens the GUI with a visible console and pauses after a startup error.
- `Add folders...` adds a folder and the location shows `Ready`.
- `Enter path...` accepts a valid existing folder, mapped drive, or UNC path.
- Entering the same location again with a trailing-slash difference keeps one list entry.
- `Add drives...` lists local, removable, and network drives. A network drive shows `Not checked` until it is added.
- `Remove selected` and `Clear all` work.
- `Browse...` changes the report folder. The path is visible and can be copied.
- Leaving the default `Reports` folder selected creates it when `Start scan` begins, not when the GUI opens.
- `Show advanced scan options` expands the settings. `Minimum file size (MB)`, `Skip empty files`, `Create error CSV`, and the three attribute checkboxes can be changed.
- The three attribute checkboxes default to unchecked. `Reset to defaults` restores them.
- `Start scan` writes a CSV report.
- The progress screen shows the four phases and the counts update. `Show more details` expands the technical log.
- `Stop scan` stops an active scan and opens a stopped-results screen.
- The results screen shows metrics, the `Duplicate groups`, `By location`, and `Coverage` tabs, search, drive filter, and sort.
- Selecting a group shows every matching path. Selecting a path fills the `Selected path` box.
- `Copy group paths`, `Show folder`, and `Open CSV` work directly.
- `More actions` opens `Show report folder`, `Copy report path`, `Help`, and `Close`; each state has at most three visible footer buttons.
- `New scan` returns to setup with the previous locations still available.
- If the app folder is read-only, choosing another report folder still lets the scan start.
- The window stays responsive during a scan.
- The final CSV opens in Excel or a text editor.
- At 1120x760, the setup and results screens fit without scrolling. At 980x720, setup needs a small scroll for the advanced toggle and results shows several path rows. At 900x560, setup scrolls and the results path list shows one row at a time. In every case, the main actions remain reachable and the group columns fit without a horizontal scrollbar.

## Safety Check

Confirm DupliView still does not:

- Delete scanned files.
- Move scanned files.
- Rename scanned files.
- Overwrite scanned files.
- Modify scanned files.
- Upload files.
- Make internet calls or network connections outside user-selected file shares.
- Send telemetry.
- Require administrator rights.
- Install anything.
- Create services or scheduled tasks.
- Modify the registry.
- Build or include an executable.

## ZIP Contents

Create the ZIP from the repository root. Replace `0.4.0` with the new release version; do not reuse the published `0.2.0` or `0.3.0` version:

```powershell
.\tools\New-ReleasePackage.ps1 -Version 0.4.0
```

The script writes `dist\DupliView-0.4.0.zip` and `dist\DupliView-0.4.0.zip.sha256`.

The release ZIP is source-inclusive. Normal users start with `START HERE.txt`; maintainers can inspect the source, tests, and packaging script.

The ZIP should include:

- `DupliView.ps1`
- `Run DupliView.cmd`
- `Run DupliView.bat`
- `tools/Start-DupliView.ps1`
- `START HERE.txt`
- `README.md`
- `LICENSE`
- `CHANGELOG.md`
- `SECURITY.md`
- `CONTRIBUTING.md`
- `tools/New-ReleasePackage.ps1`
- `src/`
- `tests/`
- `docs/`
- `docs/developer_docs/CHECKSUM_VERIFICATION.md`
- `docs/developer_docs/RELEASE_PROCESS.md`
- `Reports/.gitkeep`

For a coworker ZIP, keep `START HERE.txt`, the launchers, `DupliView.ps1`, `src/`, `Reports/`, and the main safety docs easy to see at the top level.

Do not include:

- `Reports/*.csv`
- `Reports/*.log`
- `Reports/*.tmp`
- `dist/`
- Temporary test folders.
- Private screenshots.
- Local editor settings.
- `.git/`

## Final Read

Open the ZIP in a separate folder and check that a normal user can see the launchers and README immediately.
