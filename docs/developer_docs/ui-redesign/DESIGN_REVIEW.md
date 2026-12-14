# UI redesign review

Date: 2026-12-14

Branch: `ui-ux-redesign`

This is an expert walkthrough of screenshots and source, not user testing with office staff.

## Direction

Three states replace the single crowded screen: setup, progress, and results. Setup keeps locations, report folder, and scan settings together. Progress shows what is actually happening. Results use a master-detail layout with By location and Coverage tabs. Native WinForms controls and system colors keep keyboard access and Windows display settings available, but Narrator, high-contrast, and scaled-DPI behavior still require target-hardware verification as noted under Remaining risks.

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
- Added compact detail mode below 300 pixels of split height: hide the group metadata and path hint, keep the title, selected-path preview, and path actions.
- Verified the minimum-size path list now has room for five rows and shows all three fixture paths fully, instead of no rows.
- Kept the remaining minimum-height limitation documented in README, Troubleshooting, and the release checklist.
- Recorded the network and accessibility gaps as review blockers for release.

## Cycle 3: independent reviews and trust pass

Reviewed: all five independent reports, the source, and a rebuilt package.

Findings:

- The wordmark, tagline, and report-only badge repeated the window title and the page copy, and cost more than 100 pixels on setup.
- Report and group actions were ambiguously named, and several access keys collided.
- Escape could close the main window while the user was only dismissing a dropdown.
- The results screen never stated that no copy is the original.
- Coverage reported counts but could not name the location that failed.
- Setup validation could be cleared before the user read it, and the PowerShell launcher left a console open.

Fixes:

- Removed the separate header from every view. Each view now starts with one page title; the read-only guarantee lives in the setup description, running status, results subtitle, and footer.
- Renamed the footer actions to `Show report folder` and `Copy report path`, and the detail action to `Copy group paths`. Assigned unique access keys and a visual left-to-right Tab order.
- Removed `CancelButton` from the main window so Escape never closes it. Escape still asks before stopping a running scan.
- Added the no-original statement to the results metadata and the path list's accessible description.
- Added per-location coverage rows, an all-locations or partial read verdict, and the names of unread roots.
- Made the drive picker accept Enter, honor Escape, and fall back to the highlighted drive when no row is checked.
- Added a quiet launcher, `Run DupliView.cmd`, backed by `tools\Start-DupliView.ps1`. Kept `Run DupliView.bat` as the visible diagnostic path.
- Raised the compact-detail threshold so the minimum results path list keeps about five rows.
- Fixed a stale native scroll range that left a horizontal scrollbar under the setup location list after the window was resized.

Result: the setup page shows every section without scrolling at 980x720 at 96 DPI, and the minimum results path list has room for five rows and shows all three fixture paths fully. The UI is clearer and more trustworthy, but it still uses classic WinForms chrome and is not a Fluent or WinUI surface.

## Cycle 4: second modernization increment

Reviewed: 10pt type and surface cards, command consolidation, sectioned Help, running balance, 900x560 fit, and the plain-language pass.

Findings:

- The 10pt type scale exposed cramped controls: the advanced toggle clipped, the read-only report path looked disabled, and the running view pushed the technical log into the footer.
- The 10pt cards no longer fit the 980x720 setup viewport, and the 900x560 results view left a stale blank gap because TableLayoutPanel kept old row heights after the metrics panel was removed.
- The footer still exposed several peer commands, and Help was still one wall of text.
- The results labels still used scanner vocabulary: `logical extra-copy size`, `eligible candidates`, `contents compared`, and `hash failures`.

Fixes:

- Widened the advanced toggle, set the report path field to window colors, and rebalanced the running view around three surface cards with a 40px technical log preview.
- Replaced the setup and running GroupBoxes with flat window-colored cards. Kept the section names as visible headings.
- Added a `More actions` menu for `Show report folder`, `Copy report path`, `Help`, and `Close`. Each state now has at most three visible footer buttons.
- Rewrote Help as six bold sections plus Privacy in a read-only RichTextBox at 720x540.
- Added a compact one-line results summary at short heights, minimum column widths, and a one-shot relayout timer that forces TableLayoutPanel to collapse removed rows.
- Clamped the opening window to `Screen.WorkingArea` and lowered the minimum to 900x560.
- Renamed the metrics and coverage rows to plain language and made the default advanced summary name the skipped file types.

Result: at 1120x760 the setup and results fit without scrolling. At 980x720, setup needs a small scroll for the advanced toggle and results shows all three fixture paths. At 900x560, setup scrolls and results shows a compact summary with one path row at a time. The interface reads as a clean current WinForms desktop app, not a Fluent or WinUI surface.

## Cycle 5: final review and hardening pass

Reviewed: the current source, 114-test Pester suite, rebuilt package, and refreshed screenshots with synthetic fixtures.

Findings and fixes:

- `Files compared` counted readable candidates in some views and hashed files in others. All views now use `HashedFileCount`; the legacy `Readable files:` progress message no longer overwrites the metric.
- Coverage called roots with traversal errors `Read` and could show a misleading all-locations verdict. Partial roots now show `Read with errors`, the verdict says how many locations were read completely, and the warning names the partial roots.
- Cancelling a scan after the worker had already written a report could show `No report was created`. Cancellation now reads and preserves the worker's scan result, report path, and error-report path, and shows the saved-report banner and report row.
- Coverage showed factual zero counts when no scan result existed and warned that cancelled runs could not read requested locations. Those rows now show `Not available` and the false warnings are gone.
- Folder drill-down in `By location` matched folder prefixes, so `C:\Data\A` also matched `C:\Data\AB`. It now applies an exact folder filter.
- The production safety scan covered only part of the UI modules and omitted launcher scripts. It now scans `DupliView.ps1`, every `src\DupliView*.ps1` module, `tools\Start-DupliView.ps1`, and the launchers.
- README launcher documentation conflated the quiet `.cmd` wrapper and the visible `.bat` launcher; troubleshooting wording was updated to match.
- The drive picker help implied only checked rows are added, but its fallback also adds a highlighted row. The help and accessible description now match the behavior and `Not checked` network-drive status.

Result: all confirmed review defects are fixed with regression tests, the suite passes 114/114, `DupliView-ui-test.42.zip` passes the full desktop flow at all three window sizes, and the cycle-3 evidence and documented screenshots were refreshed from that package. The branch was merged into `main` through PR #6 and released as `0.3.0`. Remaining gaps are tracked in GitHub issues #7 through #12.

## Remaining risks

- Whole-drive behavior with junctions, mount points, hard links, and cloud placeholders is not certified.
- Large-share performance is not measured beyond the 2,417-file fixture.
- The estimated extra copy size is not a promise of recoverable disk space.
- The user interface has not been tested with the first intended operator.
- The work-area clamp was exercised only on a 1080p host. A 125 percent or 150 percent target-hardware check is still missing.
- Setup scrolls at 980x720 and 900x560. At 900x560 the results path list shows one row at a time. These are documented compact-layout trade-offs, not verified as comfortable for office staff.
- Narrator, high contrast, and scaled-DPI behavior remain unverified.

## Evidence

Screenshots: `screenshots/cycle-3/01-setup-empty.png` through `11b-setup-980x720.png`.

Test results: `TEST_REPORT.md`.
