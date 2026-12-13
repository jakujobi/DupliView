# UI redesign review

Date: 2026-12-13

Branch: `ui-ux-redesign`

This is an expert walkthrough of screenshots and source, not user testing with office staff.

## Direction

Three states replace the single crowded screen: setup, progress, and results. Setup keeps locations, report folder, and scan settings together. Progress shows what is actually happening. Results use a master-detail layout with By location and Coverage tabs. Native WinForms controls and system colors preserve keyboard, DPI, and high-contrast behavior.

Concept A was selected, with Concept B's master-detail results and location drill-down. The rationale is recorded in `DECISIONS.md`.

## Cycle 1

Reviewed: setup, expanded settings, progress, results, By location, and Coverage.

Findings:

- The path detail pane was too cramped after adding the selected-path preview.
- The result grids showed a large gray `AppWorkspace` background.
- Help text ran together and opened with all text selected.
- Access keys conflicted between `Clear all`, `Close`, and the advanced toggle.
- The report destination and path actions were easy to miss.

Fixes:

- Reduced the preview to one line, removed the redundant Drive column, shortened group metadata, and kept the first group selected.
- Set all grids to `SystemColors.Window` with `ControlDark` grid lines.
- Normalized help line endings, focused Close, and increased the dialog size.
- Changed Close to `Cl&ose` and the advanced toggle to `ad&vanced`; wired Escape to the close confirmation path.
- Kept the report folder in one column with `Browse...` and `Copy path` below it.

## Cycle 2

Reviewed: rebuilt package, full synthetic scan, By location, Coverage, Help, minimum results, and minimum setup.

Findings:

- At minimum height, the results split was only 180 pixels tall, and the detail pane's fixed rows left the path list with only its header.
- The results grid showed a horizontal scrollbar at the minimum width because six fixed-width columns did not fit.
- The drive picker intentionally reports network drives as `Not checked`, but this was not exercised with a real unavailable mapped drive.
- High DPI, high contrast, and Narrator were not available for direct testing.

Fixes and decisions:

- Set the group grid to fill the available width with weighted columns, removing the horizontal scrollbar.
- Added compact detail mode below 240 pixels of split height: hide the group metadata and path hint, keep the title, selected-path preview, and path actions.
- Verified the minimum-size path list now shows three rows, with the third clipped, instead of no rows.
- Kept the remaining minimum-height limitation documented in README, Troubleshooting, and the release checklist.
- Recorded the network and accessibility gaps as review blockers for release.

## Remaining risks

- Whole-drive behavior with junctions, mount points, hard links, and cloud placeholders is not certified.
- Large-share performance is not measured beyond the 2,417-file fixture.
- The logical extra-copy size is not a promise of recoverable disk space.
- The user interface has not been tested with the first intended operator.

## Evidence

Screenshots: `screenshots/cycle-2/01-setup-empty.png` through `11-setup-minimum-size.png`.

Test results: `TEST_REPORT.md`.
