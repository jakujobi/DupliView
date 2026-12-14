# UI redesign test report

Date: 2026-12-13

Branch: `ui-ux-redesign`

Base: `1881314` (`advanced-scan-options` verification tip)

Status: review candidate. Not merged and not released.

## Summary

- Automated suite: 84 passed, 0 failed, 0 skipped.
- Baseline suite before the redesign: 74 passed.
- Desktop flow exercised with a portable package and synthetic fixtures only.
- Final portable package contains 39 files and passed a launch and close smoke test.
- No real office data, private shares, or production reports were used.

## Environment

| Item | Value |
|---|---|
| Windows | Windows 11 Education 26H2, build 10.0.26300 x64 |
| PowerShell | Windows PowerShell 5.1.26100.10248 |
| Pester | 4.10.1 |
| Runtime | WinForms on STA, .NET Framework desktop components |
| Data | Synthetic fixtures under `C:\tmp\DupliViewUiData\fixtures` |
| Package | Portable ZIP built with `tools\New-ReleasePackage.ps1` |

## Automated Tests

Command used from the repository root:

```powershell
Import-Module Pester -RequiredVersion 4.10.1 -Force
Invoke-Pester -Script .\tests\DupliView.Tests.ps1 -PassThru
```

Final result:

```text
Tests completed in 48.01s
Tests Passed: 84, Failed: 0, Skipped: 0, Pending: 0, Inconclusive: 0
```

The suite grew from 74 baseline tests to 79 after the first redesign, then to 84 after the trust, accessibility, and minimum-size pass. The added tests cover Tab leaving the read-only grids, unique access keys, Escape not closing the main window, the no-original statement, and per-location coverage summaries.

A prior run reported 76 passed and 1 failed. The failure was a stale documentation assertion that still expected the old phrase `single-screen Windows Forms utility` in `docs/SCREENSHOTS.md`. The assertion was updated to check the new three-state screenshot document and the setup and completed-scan images. The suite then passed 77/77 before the later layout tests were added.

### Covered areas

- Core duplicate detection, size grouping, SHA-256 grouping, and zero-byte behavior.
- Hidden, System, and Office lock filtering, including precedence and exclusion before hashing.
- Report filenames, size conversion, path normalization, and export-folder handling.
- Async scan start, progress, cancellation, and result validation.
- CSV schema, encoding, and no-overwrite behavior.
- UI state, metrics, filtering, location summaries, coverage, and phase labels.
- Keyboard behavior: Tab leaves the read-only grids, access keys are unique, and Escape does not close the main window.
- Result language: matching paths may have different names and dates, and no copy is marked as the original.
- Coverage names each unread root and reports an all-locations or partial read verdict.
- Setup validation, advanced defaults, scan arguments, snapshot-before-reset, and report-folder lazy creation.
- Progress counts, live status parsing, selected-path preview, help and privacy copy.
- Drive records, including the rule that network drives are not queried while the picker is built.
- Packaging manifest, documentation set, CI configuration, and production safety scan.

## Desktop Verification

The desktop flow was exercised through a portable package with the synthetic fixtures. Evidence screenshots are in `docs/developer_docs/ui-redesign/screenshots/cycle-2/` and the user-facing selection is in `docs/images/`.

| Step | Evidence | Result |
|---|---|---|
| Empty setup | `01-setup-empty.png` | Start disabled, privacy reminder visible, no eager `Reports` folder |
| Two locations selected | `02-setup-selected.png` | Folder and drive paths show `Ready`; report folder visible |
| Advanced options expanded | `03-advanced-expanded.png` | All three attribute options unchecked; summaries and reset visible |
| Early progress | `04-running-early.png` | Discovery phase and live counts shown |
| Hashing progress | `05-running-progress.png` | 2,417 found, 2,409 candidates, 100 of 2,407 compared, 8 skipped, elapsed 00:01 |
| Completed results | `06-results.png` | 1,203 groups, 1,204 extra paths, 14.4 MiB logical extra-copy size, 2,409 files compared |
| By location | `07-results-by-location.png` | Drive and folder summaries render |
| Coverage | `08-results-coverage.png` | Scope, per-location read results, exclusions, problems, and unknown subtree size render |
| Help | `09-help-dialog.png` | Workflow and privacy text wrap correctly; Close is focused |
| Minimum results | `10-results-minimum-size.png` | Main actions reachable; group columns fit; detail pane compact; path list has room for five rows and shows all three fixture paths fully |
| Minimum setup | `11-setup-minimum-size.png` | Locations, report folder, scan settings, and advanced toggle visible without scrolling |

Fixture totals: 2,417 files, 29,930,381 bytes. The scan compared 2,409 files and found 1,203 duplicate groups with 1,204 extra paths. The logical extra-copy estimate was 14.4 MiB.

### Package checks

- `DupliView-ui-test.5.zip` was the package used for the first full desktop flow. It contained 34 files.
- `DupliView-ui-test.6.zip` was rebuilt after the documentation and image changes. It contained 38 files.
- `DupliView-ui-test.13.zip` was the compact-layout package. It contained 38 files, all seven UI modules, and six screenshots.
- `DupliView-ui-test.23.zip` is the final trust, accessibility, and minimum-size package. It contains 39 files, all seven UI modules, the quiet launcher, and six screenshots.
- The extracted package launched with a `DupliView` main window and exited cleanly after `CloseMainWindow`.
- The full desktop flow was recaptured from `ui-test.23`. At the minimum window size, the results path list measured 153 pixels tall, had room for five rows, and showed all three fixture paths fully. The setup page showed every section without scrolling.

## Screenshot Review

Two screenshot review cycles and one independent multi-agent review round were completed. The defects found and fixed are recorded in `DESIGN_REVIEW.md`. The main fixes were:

- Removed the default gray DataGridView background and used system window colors.
- Added a selected-path preview and removed a redundant Drive column to make room for it.
- Fixed the help dialog line wrapping and initial focus.
- Fixed access-key conflicts between Clear all, Close, and the advanced toggle.
- Prevented the drive picker from querying disconnected network drives.
- Kept the report destination path visible and copyable.
- Made the group grid columns fill the available width and collapse detail metadata and the path hint at short heights.
- Removed the separate wordmark and tagline header so setup and results start with one page title.
- Gave report and group actions distinct labels and unique access keys, and made Escape stop only the running-scan confirmation, never close the main window.
- Added the no-original statement, per-location coverage verdicts, and unread root names.
- Added a quiet launcher that starts the window without a visible PowerShell console.

## Known Gaps

These items are not verified by this report:

- Narrator, high contrast, and high DPI behavior on target office hardware.
- A real unavailable mapped drive during add and scan.
- Reparse points, hard links, mount points, and cloud placeholders.
- Whole-drive scanning and shares with very large file counts.
- Actual recovery of disk space. The extra-copy size is a logical estimate only.
- User testing with office staff. The review is an expert walkthrough, not formative user research.
- Window fit at 125 percent or 150 percent display scaling. The minimum window is still larger than a 1366x768 work area at 125 percent.

The setup and results layouts now work at 980x720 at 96 DPI. The remaining network wait, high-DPI fit, and accessibility-hardware gaps are documented limitations, not hidden behavior.
