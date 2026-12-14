# UI redesign test report

Date: 2026-12-14

Branch: `ui-ux-redesign`

Base: `1881314` (`advanced-scan-options` verification tip)

Status: review candidate. Not merged and not released.

## Summary

- Automated suite: 85 passed, 0 failed, 0 skipped.
- Baseline suite before the redesign: 74 passed.
- Desktop flow exercised with a portable package and synthetic fixtures only.
- Final portable package contains 41 files and passed a launch and close smoke test.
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
Tests Passed: 85, Failed: 0, Skipped: 0, Pending: 0, Inconclusive: 0
```

The suite grew from 74 baseline tests to 79 after the first redesign, to 84 after the trust, accessibility, and minimum-size pass, and to 85 after the compact results summary and shorter filter count were added.

A prior run reported 76 passed and 1 failed. The failure was a stale documentation assertion that still expected the old phrase `single-screen Windows Forms utility` in `docs/SCREENSHOTS.md`. The assertion was updated to check the new three-state screenshot document and the setup and completed-scan images. The suite then passed 77/77 before the later layout tests were added.

### Covered areas

- Core duplicate detection, size grouping, SHA-256 grouping, and zero-byte behavior.
- Hidden, System, and Office lock filtering, including precedence and exclusion before hashing.
- Report filenames, size conversion, path normalization, and export-folder handling.
- Async scan start, progress, cancellation, and result validation.
- CSV schema, encoding, and no-overwrite behavior.
- UI state, metrics, filtering, location summaries, coverage, and phase labels.
- Compact results summary and shorter filter count at short window heights.
- Keyboard behavior: Tab leaves the read-only grids, access keys are unique, and Escape does not close the main window.
- Result language: matching paths may have different names and dates, and no copy is marked as the original.
- Coverage names each unread root and reports an all-locations or partial read verdict.
- Setup validation, advanced defaults, scan arguments, snapshot-before-reset, and report-folder lazy creation.
- Progress counts, live status parsing, selected-path preview, help and privacy copy.
- Drive records, including the rule that network drives are not queried while the picker is built.
- Packaging manifest, documentation set, CI configuration, and production safety scan.

## Desktop Verification

The desktop flow was exercised through a portable package with the synthetic fixtures. Evidence screenshots are in `docs/developer_docs/ui-redesign/screenshots/cycle-3/` and the user-facing selection is in `docs/images/`.

| Step | Evidence | Result |
|---|---|---|
| Empty setup | `01-setup-empty.png` | Start disabled, privacy reminder visible, no eager `Reports` folder, default summary names the skipped file types |
| Two locations selected | `02-setup-selected.png` | Folder and drive paths show `Ready`; report folder visible |
| Advanced options expanded | `03-advanced-expanded.png` | All three attribute options unchecked; summaries and reset visible; footnote explains the defaults |
| Early progress | `04-running-early.png` | Discovery phase and live counts shown |
| Comparison progress | `05-running-progress.png` | Comparison phase shown with 1,209 files found and 1,209 files after filters |
| Completed results | `06-results.png` | 1,203 groups, 1,204 extra paths, 14.4 MiB estimated extra copy size, 2,409 files compared |
| By location | `07-results-by-location.png` | Drive and folder summaries render |
| Coverage | `08-results-coverage.png` | Scope, per-location read results, exclusions, problems, and unknown inaccessible-folder size render with plain-language labels |
| Help | `09-help-dialog.png` | Six sections plus Privacy render with bold headings; Close is focused |
| Minimum results at 980x720 | `10-results-minimum-size.png` | Main actions reachable; group columns fit; detail pane compact; path list measured 128px and shows all three fixture paths fully |
| Results at 900x560 | `10b-results-900x560.png` | Compact one-line summary, five group rows, one path row visible at a time, report row and detail actions visible, footer reachable |
| Minimum setup at 900x560 | `11-setup-minimum-size.png` | Setup scrolls through the cards; Start scan and More actions stay visible in the footer |
| Setup at 980x720 | `11b-setup-980x720.png` | Locations and destination visible; settings card starts at the bottom and the advanced toggle needs a small scroll |

Fixture totals: 2,417 files, 29,930,381 bytes. The scan compared 2,409 files and found 1,203 duplicate groups with 1,204 extra paths. The estimated extra copy size was 14.4 MiB.

### Package checks

- `DupliView-ui-test.23.zip` was the first trust, accessibility, and minimum-size package. It contained 39 files.
- `DupliView-ui-test.34.zip` and `ui-test.35.zip` were intermediate compact-layout packages; `ui-test.35` still contained temporary layout logging and is not release evidence.
- `DupliView-ui-test.38.zip` was the first clean package after the plain-language and layout work. It contained 39 files.
- `DupliView-ui-test.39.zip` was the first package with the eight documented screenshots. It contained 41 files.
- `DupliView-ui-test.40.zip` is the final clean package. It contains 41 files, all seven UI modules, the quiet launcher, eight screenshots (including compact results and minimum setup), and the updated user guides. It removes orphaned footer buttons left behind by the command consolidation; the menu items now call the same shared action functions directly.
- The extracted package launched with a `DupliView` main window and exited cleanly after `CloseMainWindow`.
- The full desktop flow was recaptured from `ui-test.40` with no debug logging. At 980x720 the results path list measured 128px and showed all three fixture paths fully. At 900x560 it measured 68px and showed one path row at a time with scrolling.
- The `ui-test.40` run also produced a distinct By location capture; the earlier `ui-test.39` file had duplicated the Duplicate groups image.
- Setup at 900x560 scrolls through the three cards. Setup at 980x720 reaches the top of the settings card and needs a small scroll for the advanced toggle.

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
- Raised the base type to 10pt and replaced etched GroupBoxes with flat window-colored cards.
- Moved `Show report folder`, `Copy report path`, `Help`, and `Close` into a `More actions` menu, leaving at most three visible footer buttons.
- Rewrote Help as six bold sections plus Privacy in a read-only RichTextBox.
- Added a 40px technical log preview that expands to 220px.
- Added a compact results summary and a one-shot relayout pass for short windows.
- Added a `Screen.WorkingArea` clamp and lowered the minimum window size to 900x560.
- Replaced `logical extra-copy size`, `eligible candidates`, `contents compared`, and `hash failures` with plain-language labels.

## Known Gaps

These items are not verified by this report:

- Narrator, high contrast, and high DPI behavior on target office hardware.
- A 125 percent or 150 percent work-area check. The clamp is implemented but was only exercised on the 1080p host.
- A real unavailable mapped drive during add and scan.
- Reparse points, hard links, mount points, and cloud placeholders.
- Whole-drive scanning and shares with very large file counts.
- Actual recovery of disk space. The extra copy size is an estimate only.
- User testing with office staff. The review is an expert walkthrough, not formative user research.
- Results empty states for no duplicates and a single location.
- A four-path-row results layout at 900x560. The compact summary and fixed footer leave one visible path row at that size.
