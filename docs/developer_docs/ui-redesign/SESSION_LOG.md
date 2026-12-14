# UI redesign session log

## 2026-12-13: independent review round

**Context**

Draft PR #6 was open and 79 tests passed. The user asked for additional UI/UX reports from subagents, including design research, so the next modernization pass is based on independent review rather than self-assessment.

**Setup**

- Added `docs/developer_docs/ui-redesign/reviews/REVIEW_BRIEF.md` with product context, screenshot inventory, source paths, review questions, and the required report format.
- Dispatched five read-only review agents: visual modernity, UX usability for a non-programmer office user, accessibility and WinForms technical review, Windows 11 design research, and adversarial critique.
- Reviewers were told not to modify application code, tests, or screenshots, and to write only their assigned report file.

**Reports received**

- `VISUAL_DESIGN_REVIEW.md`: the redesign is materially clearer than the old single screen but still reads as classic WinForms, not Fluent/WinUI. Top findings: box-and-line chrome dominates, the four results metrics compete equally, Help is a uniform text block, and minimum-size states look compressed. Recommends hierarchy and chrome changes within native WinForms, not a replatform.
- `UX_USABILITY_REVIEW.md`: core workflow is safe and coherent, but there are high-severity trust and comprehension gaps: two pairs of same-named results actions with colliding access keys, no on-screen "no original" statement, Coverage that names counts but not the failed location, setup validation messages that can be cleared or clipped, and a launcher that leaves a PowerShell console open.
- `ADVERSARIAL_REVIEW.md`: does not consider the branch a release candidate for the office audience. Cites misleading single-file-name group identity, Coverage that cannot name the failed location, ambiguous duplicated actions, unproven accessibility, classic chrome, and setup/results compromises at minimum size. Recommends trust and comprehension fixes before visual polish.
- `DESIGN_RESEARCH_REVIEW.md`: researched Microsoft and W3C guidance with links. Adds a P0 window-fit blocker: 1120x760 client and 980x720 minimum cannot fit a 1366x768 laptop at 125% or a 1920x1080 display at 150%. Recommends one page title, 14px body, surface-based cards, fewer commands, human table labels, and a single honest progress line.
- `ACCESSIBILITY_TECHNICAL_REVIEW.md`: 17 findings. High severity: DPI-scaled minimum is larger than common work areas and results cannot scroll; all three results grids trap Tab because `StandardTab` is false; Escape closes the main window; synchronous network checks freeze the UI; results access keys collide; setup feedback is erased, clipped, and unannounced; flat primary buttons may have no visible focus; no `EnableVisualStyles` call. Medium: dialogs and inner control metrics do not scale, ListViews are unlabeled, metrics lack screen-reader associations, disabled Start reason is unreachable, and raw exceptions can surface.

**Synthesis**

- Created `MODERNIZATION_PLAN.md` with 12 P0 work packages, P1/P2 items, a recommended implementation order, a verification gate, owner decisions, and a traceability table across all five reviews.
- Directly verified the highest-severity claims in source: duplicate `Show &folder` labels, colliding access keys, `CancelButton` on the main form, unclamped and DPI-scaled `ClientSize`/`MinimumSize`, results `AutoScroll=false`, `GroupBox` cards, 9pt base font, and the launcher's synchronous PowerShell plus `pause`.

**Status**

All five reviews are complete and integrated into the plan. No application code was changed in this round. The modernization plan is a proposal; implementation has not started.

## 2026-12-13: minimum-size results layout

**Context**

Branch `ui-ux-redesign`, worktree at the branch tip after the initial documentation commit. The redesign was already pushed as a review candidate. The user returned and asked to continue, with documentation updated as work proceeds.

**Goal**

Fix the known minimum-size results problem where the path list showed only its header, and remove the horizontal scrollbar from the duplicate-group grid at the minimum window size.

**Investigation**

- Rebuilt the portable package and reran the desktop harness.
- `LVM_GETITEMCOUNT` showed the path list had 3 items, but its window height was 36 pixels.
- Control bounds showed the results split container was only 180 pixels tall at the minimum window size.
- The detail panel's fixed rows consumed nearly all of that height: group title, metadata, selected-path preview, action buttons, and hint.
- The group grid had a horizontal scrollbar because six fixed-width columns did not fit the narrow panel.

**Changes**

- Set the group grid to `AutoSizeColumnsMode.Fill` and used the existing column weights, so the columns fit without a horizontal scrollbar.
- Added compact-mode logic to `Update-DupliViewResultsLayout`: below 240 pixels of split height, hide the group metadata and path hint rows so the path list gets the space.
- Attached the compact layout update to the split container's `SizeChanged` event so it follows live resizing.

**Verification**

- Pester 4.10.1: 79 passed, 0 failed, 0 skipped.
- Rebuilt portable package `ui-test.13`: 38 files.
- Full desktop flow recaptured from the final package. At minimum size the path list measured 82 pixels and showed three rows, with the third clipped.
- Normal-size results still show the metadata and hint, and the group grid no longer shows a horizontal scrollbar.
- Updated README, Troubleshooting, release checklist, test report, design review, changelog, and screenshots.

**Pitfall corrected**

The first harness runs appeared to ignore the new code. The harness launches a hardcoded wrapper at `C:\tmp\DupliViewPortable`, so rebuilding packages into other folders did not change the app under test. Copying the final package over that path fixed the verification. Keep this in mind for future harness runs.

**Known limits**

The minimum-size path list shows three rows with the third clipped, and setup still requires scrolling to reach scan settings. The compact threshold is in pixels, so high-DPI behavior still needs a target-hardware check.

**Commits and push**

- `bd9a50c fix(ui): compact results detail at short heights`
- `6db258d docs: record compact results layout verification`
- `a96543b docs: update backlog test count`
- Pushed to `origin/ui-ux-redesign`. Not merged and not released.

## 2026-12-13: trust, accessibility, and minimum-layout pass

**Context**

Five independent reviews were complete and synthesized into `MODERNIZATION_PLAN.md`. The user asked for more modern UI and more review, so this pass implemented the highest-severity trust and accessibility findings before returning to visual polish.

**Changes**

- Removed the separate wordmark, tagline, and boxed report-only badge from every view. Each view now starts with one page title; the read-only guarantee lives in the page copy, running status, results subtitle, and footer.
- Renamed the footer actions to `Show report folder` and `Copy report path`, and the detail action to `Copy group paths`. Assigned unique access keys and a visual left-to-right footer Tab order.
- Removed `Form.CancelButton` from the main window so Escape never closes it. Escape still asks before stopping a running scan.
- Set `StandardTab` on all three results grids so Tab leaves read-only cells.
- Added the no-original statement to the results metadata, the selected-path placeholder, and the path list's accessible description.
- Added per-location coverage rows, an all-locations or partial read verdict, and unread root names.
- Gave the drive picker mnemonics, Accept and Cancel buttons, and a highlighted-row fallback. Setup validation now persists, wraps, and exposes an accessible alert name and role.
- Added `Run DupliView.cmd` as a quiet launcher backed by `tools\Start-DupliView.ps1`; kept `Run DupliView.bat` as the visible diagnostic path.
- Changed the action to `Stop scan` and aligned the stopping, stopped-results, and close-confirmation copy.
- Raised the compact-detail threshold to 300 pixels and fixed a stale native scrollbar under the setup location list.

**Verification**

- Pester 4.10.1: 84 passed, 0 failed, 0 skipped.
- Portable package `ui-test.23`: 39 files. The package was built, staged at the harness path, and exercised through the full synthetic desktop flow.
- At 980x720 and 96 DPI, the setup page shows locations, report folder, scan settings, and the advanced toggle without scrolling. The results path list measures 153 pixels, has room for five rows, and shows all three fixture paths fully. The no-original statement remains visible through the selected-path placeholder.
- The quiet launcher was checked separately: `Run DupliView.cmd` starts a PowerShell process whose main window title is `DupliView`, with no persistent console, and closes cleanly.
- Updated README, START HERE, guides, release checklist, test report, design review, modernization plan, handoff, backlog, changelog, screenshots, and this journal.

**Known limits**

- The chrome is still classic WinForms: GroupBox cards, tab borders, and dense grids remain. It is clearer and more trustworthy, not a Fluent or WinUI surface.
- Body text is still 9pt, and the full type hierarchy and page-title redesign from the plan are not done.
- The window has no `Screen.WorkingArea` clamp. At 125 percent scaling, the minimum window is taller than a 1366x768 work area. Narrator, high contrast, and scaled-DPI behavior are unverified.
- Help is still one multiline text block, and the running view still has a large empty lower area.
- Report-write failure still leaves in-memory results that New scan or Close can discard without confirmation.
- No user testing with office staff was performed.

**Commits and push**

- `2644277 feat(ui): add trust and accessibility pass`
- Pushed to `origin/ui-ux-redesign`. PR #6 remains a draft. Not merged and not released.

## 2026-12-14: second modernization increment

**Context**

The user asked to continue with an implementation plan and autonomous work. The second increment targeted the remaining visual and comprehension gaps from `MODERNIZATION_PLAN.md`: 10pt type, surface cards, command consolidation, sectioned Help, running-view balance, window fit, compact results, and plain-language labels.

**Changes**

- Raised the base font to 10pt using the system message font family. Card headings are 11.5pt, page titles are 18pt, and metric values keep their hierarchy.
- Replaced the etched GroupBoxes with flat window-colored cards using a `TableLayoutPanel`, a 1px `ControlDark` border, 14px side padding, and a separate heading. Applied to the three setup cards and three running cards.
- Widened the advanced toggle to 210px so `Show advanced scan options` is not clipped at 10pt. Set the read-only report path fields to window colors so they no longer look disabled.
- Consolidated the footer. Results shows `More actions`, `New scan`, and `Open CSV`; setup shows `More actions` and `Start scan`; running shows `More actions` and `Stop scan`. The menu holds `Show report folder`, `Copy report path`, `Help`, and `Close`.
- Rewrote Help as a read-only `RichTextBox` with six bold 11.5pt section headings plus Privacy, 720x540, vertical scrolling, no horizontal scrolling, and `DetectUrls = $false`.
- Rebalanced the running view: removed the redundant safety note, reduced the technical log preview to 40px, and expanded it to 220px through `Show more details`.
- Lowered the minimum window to 900x560 and added a `Screen.WorkingArea` clamp in the form `Load` handler.
- Added a compact results summary below 540px of results-panel height. It removes the four-metric panel, shows one line, shortens the filter count, and keeps the report row and footer visible.
- Fixed the stale TableLayoutPanel row heights at 900x560 by removing the unused metrics panel and adding a one-shot 60ms `System.Windows.Forms.Timer` that forces a relayout after the resize notification. Without it, a large blank gap remained above the tabs and the report row was clipped.
- Added minimum widths to the six group-grid columns so headers do not collapse at the narrow width.
- Made the default advanced summary name the skipped file types: `Skips hidden, System, and Office lock files | Skip empty files | Minimum 0 MB`. Custom summaries say `Includes ...; skips ...`.
- Renamed the technical labels: `Extra copy size`, `Files compared`, `Files after filters`, `Files with a size match`, and `Files that could not be read`. The CSV schema is unchanged.
- Added eight documented screenshots, including compact results and minimum setup, and added both to the portable package manifest.

**Verification**

- Pester 4.10.1: 85 passed, 0 failed, 0 skipped.
- Final clean package `ui-test.40`: 41 files. It removes orphaned footer buttons left behind by the command consolidation and updates the stale action-label test; no UI behavior changed. `ui-test.39` was the same visible build with the buttons still present. No debug logging is present in either.
- Full desktop flow from `ui-test.40` at 1120x760, 980x720, and 900x560 with synthetic fixtures. At 980x720 the results path list measured 128px and showed all three fixture paths. At 900x560 it measured 68px and showed one path row at a time.
- The `ui-test.40` recapture produced a distinct By location image; the `ui-test.39` run had saved the Duplicate groups image under both names.
- The 900x560 compact results screenshot confirms the one-line summary, no blank gap, five group rows, report row, detail actions, and footer are visible.
- Setup at 1120x760 fits without scrolling. At 980x720 the advanced toggle needs a small scroll. At 900x560 setup scrolls through the cards.
- Evidence: `screenshots/cycle-3/`.

**Harness pitfall corrected**

The Help menu item's MSAA `accLocation` was reported in a different DPI context than the harness, sometimes outside the visible screen, so a coordinate click could dismiss the menu without opening Help. The harness now calls the menu item's `accDoDefaultAction` first and falls back to coordinates. This is a test-automation fix; the product menu works normally with the mouse.

**Known limits**

- Setup scrolls at 980x720 and 900x560 because the 10pt cards are taller than the old 9pt layout. This is documented, not hidden.
- At 900x560 the results path list shows one row at a time. The compact summary and fixed footer take priority at that size.
- The work-area clamp was exercised only on the 1080p host. 125 percent and 150 percent target-hardware checks remain open.
- Narrator, high contrast, and scaled-DPI behavior remain unverified.
- Results empty states for no duplicates and a single location remain open.
- The interface is still native WinForms. It now reads as a clean current desktop app, not a Fluent or WinUI surface.
- No user testing with office staff was performed.

**Commits and push**

- This increment is committed and pushed to `origin/ui-ux-redesign`. PR #6 remains a draft. Not merged and not released.


## 2026-12-14: final review, hardening, and merge preparation

**Context**

The user asked for a thorough review of everything built so far, to record findings as issues, organize and update docs, strengthen the test suite, and prepare both PRs for merge without merging or releasing.

**Changes**

- Reviewed code and documentation with independent subagents, verified findings against current source, and recorded six open follow-up findings as GitHub issues #7 through #12.
- Fixed seven confirmed code and documentation defects with regression tests:
  - `Files compared` uses the hashed-file count consistently in progress, completion, results metrics, and subtitle; legacy `Readable files:` messages are ignored.
  - Coverage marks roots with traversal errors as `Read with errors`, reports `X of Y locations read completely`, and warns on partial roots.
  - Cancellation after worker completion preserves `ScanResult`, `ReportPath`, and `ErrorReportPath`, showing the saved-report banner.
  - Coverage rows show `Not available` when no scan result exists and cancelled runs no longer emit false unavailable-location warnings.
  - Folder drill-down in `By location` applies an exact `FolderFilter` so prefix siblings do not match.
  - Static production safety scan covers `DupliView.ps1`, all `src\DupliView*.ps1` modules, `tools\Start-DupliView.ps1`, and both launchers.
  - README launcher commands and troubleshooting security-review wording match the actual quiet `.cmd` wrapper and visible `.bat` launcher.
- Aligned the drive picker help and accessible description with the checked-or-highlighted selection fallback and network-drive `Not checked` status.
- Expanded Pester coverage to 114 tests, including regression tests for the review fixes, CSV round-trips and no-overwrite naming, cancellation states, coverage edge cases, package contents, and documentation consistency.

**Verification**

- Pester 4.10.1: 114 passed, 0 failed, 0 skipped.
- Built `DupliView-ui-test.42.zip` with 41 files and SHA-256 `2b386126f3a05cf08c9b59757b43f22261aec6c03d4e80646db30cfa5688b9e9`.
- Extracted the package to a clean temporary folder and ran the full synthetic desktop flow at 1120x760, 980x720, and 900x560. Launch, scan, report creation, Help, tabs, close, and exit succeeded with no debug logs or launch errors.
- Refreshed all 13 cycle-3 screenshots and the eight documented screenshots from `ui-test.42`; coverage clearly shows `Read`, and results show 2,407 files compared consistently.
- Updated TEST_REPORT, HANDOFF, DESIGN_REVIEW, MODERNIZATION_PLAN, BACKLOG_STATUS, SCREENSHOTS, CHANGELOG, README, guides, release docs, and this log.

**Merge preparation**

- PR #5 (`advanced-scan-options` into `main`) remains open and mergeable.
- PR #6 (`ui-ux-redesign` into `advanced-scan-options`) remains a draft and mergeable; retarget it to `main` after #5 merges.
- No merge, release, or prompt involving real office data was performed. Final merge requires explicit owner approval.


## 2026-12-14: merge and 0.3.0 release

**Result**

- Merged PR #5 (`advanced-scan-options`) into `main` as `6562ac0`.
- Retargeted PR #6 (`ui-ux-redesign`) to `main`, marked it ready, confirmed passing checks, and merged it as `da44c5c`.
- Prepared `CHANGELOG.md`, README, release checklist, release process, package examples, and internal redesign docs for the `0.3.0` release.
- Built and verified `DupliView-0.3.0.zip` and `DupliView-0.3.0.zip.sha256` from the merged `main` branch, then published them with the GitHub `0.3.0` release.
- Open follow-up issues #7 through #12 remain tracked for future work.
