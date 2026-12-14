# UI redesign handoff

Date: 2026-12-14

## State

- Worktree branch: `ui-ux-redesign`
- Base: `1881314`, the verified `advanced-scan-options` tip
- Filter branch: `advanced-scan-options`, PR #5 remains open
- This branch was not merged into `main` and no release was produced
- Remote: `https://github.com/jakujobi/DupliView.git`

## What changed

- Added `src/DupliView.UI.Common.ps1`, `Platform`, `State`, `Setup`, `Running`, `Results`, and `UI` modules.
- Reworked `DupliView.ps1` into a shell that loads the scanner and UI modules.
- Added structured phase, count, root, completion, and failure events to `src/DupliView.Core.ps1` while keeping the legacy string callback.
- Replaced the old GUI tests with behavioral tests and expanded the suite from 74 to 114 tests.
- Added user-facing screenshots, cycle-3 review screenshots, updated guides, README, START HERE, changelog, backlog, release checklist, and package manifest.
- Preserved CSV columns, encoding, no-overwrite behavior, filter precedence, and report-only behavior.
- Added fill-width result columns, minimum column widths, and compact detail mode at short heights.
- Added the trust and accessibility pass from the five independent reviews: one page title per view, distinct report and group action names, unique access keys, visual Tab order, no Escape-to-close, the no-original statement, per-location coverage verdicts, and the quiet launcher.
- Raised the base type to 10pt and replaced etched GroupBoxes with flat window-colored cards.
- Added a `More actions` menu for `Show report folder`, `Copy report path`, `Help`, and `Close`; each state has at most three visible footer buttons.
- Rewrote Help as six bold sections plus Privacy in a read-only RichTextBox.
- Added a 40px technical log preview that expands to 220px.
- Added a compact one-line results summary and a one-shot relayout timer for short windows.
- Clamped the opening window to `Screen.WorkingArea` and lowered the minimum to 900x560.
- Renamed the results and coverage labels to plain language and made the default advanced summary name the skipped file types.
- Final review pass fixed seven defects: `Files compared` now consistently uses the hashed-file count; partial roots show `Read with errors` and the coverage verdict counts locations read completely; cancellation after worker completion preserves the saved report path; coverage rows show `Not available` when no scan result exists; folder drill-down uses an exact folder filter; the static safety scan covers every UI module and launcher script; launcher documentation matches the quiet `.cmd` and visible `.bat` behavior.
- Aligned the drive picker help and accessible description with the checked-or-highlighted selection fallback and network-drive `Not checked` status.
- Expanded Pester coverage to 114 tests, including regression tests for all review fixes, CSV round-trips and no-overwrite naming, cancellation with and without a report, report-write failure, coverage edge cases, package contents, and documentation consistency.

## Verification

- Pester 4.10.1: 114 passed, 0 failed, 0 skipped.
- Portable package `DupliView-ui-test.42.zip`: 41 files, SHA-256 `2b386126f3a05cf08c9b59757b43f22261aec6c03d4e80646db30cfa5688b9e9`, launch and clean close verified.
- Full desktop flow recaptured from `ui-test.42` with synthetic fixtures at 1120x760, 980x720, and 900x560; see `TEST_REPORT.md`. Screenshots in `screenshots/cycle-3/` and `docs/images/` were refreshed from this run.
- Evidence: `screenshots/cycle-3/`.
- Review notes: `DESIGN_REVIEW.md`.
- Session notes: `SESSION_LOG.md`.

## Known limitations

- At 1120x760 the setup and results fit without scrolling. At 980x720, setup needs a small scroll for the advanced toggle. At 900x560, setup scrolls and the results path list shows one row at a time.
- The work-area clamp was exercised only on the 1080p host. A 125 percent or 150 percent target-hardware check is still missing.
- Disconnected network drives are not contacted while the drive picker is built, but adding or scanning one can still wait for Windows.
- Narrator, high contrast, and scaled DPI were not tested on target hardware.
- Reparse points, hard links, mount points, and cloud placeholders were not certified.
- Whole-drive and very large share performance was not measured.
- The UI was not tested with the intended office operator.
- Results empty states for no duplicates and a single location remain open.
- The interface is still native WinForms. It now reads as a clean current desktop app rather than a classic GroupBox utility, but it is not a Fluent or WinUI surface.

## Next steps

1. Review the branch and refreshed cycle-3 screenshots with the owner.
2. Verify CI and review the stacked PRs: #5 `advanced-scan-options` into `main`, then #6 `ui-ux-redesign` retargeted to `main` after #5 merges.
3. Test on target office hardware at the real DPI, high-contrast, and Narrator settings (issue #9).
4. Resolve or explicitly accept the open review issues: #7 discard confirmation after report-write failure, #8 no-duplicates and single-location empty states, #9 target-hardware accessibility, #10 unavailable network-path responsiveness, #11 junction/hard-link/cloud-placeholder policy, #12 office-staff usability walkthrough.
5. Keep PR #6 as a draft and merge only with explicit owner approval. Do not release until the release checklist and fresh-version packaging are complete.
