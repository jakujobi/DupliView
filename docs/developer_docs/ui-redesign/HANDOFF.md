# UI redesign handoff

Date: 2026-12-13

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
- Replaced the old GUI tests with behavioral tests and expanded the suite from 74 to 79 tests.
- Added six user-facing screenshots, eleven review screenshots, updated guides, README, START HERE, changelog, backlog, release checklist, and package manifest.
- Preserved CSV columns, encoding, no-overwrite behavior, filter precedence, and report-only behavior.
- Added fill-width result columns and compact detail mode at short heights.

## Verification

- Pester 4.10.1: 79 passed, 0 failed.
- Portable package `ui-test.13`: 38 files, launch and clean close verified.
- Full desktop flow recaptured with synthetic fixtures; see `TEST_REPORT.md`.
- Evidence: `screenshots/cycle-2/`.
- Review notes: `DESIGN_REVIEW.md`.
- Session notes: `SESSION_LOG.md`.

## Known limitations

- At minimum window height, the results detail pane is compact and the path list shows three rows with the third clipped. Setup still requires scrolling to scan settings.
- Disconnected network drives are not contacted while the drive picker is built, but adding or scanning one can still wait for Windows.
- Narrator, high contrast, and high DPI were not tested on target hardware.
- Reparse points, hard links, mount points, and cloud placeholders were not certified.
- Whole-drive and very large share performance was not measured.
- The UI was not tested with the intended office operator.

## Next steps

1. Review the branch and screenshots with the owner.
2. Test on target office hardware at the real DPI and accessibility settings.
3. Run the release checklist on the merged branch before any release.
4. Decide whether the remaining minimum-size path-list height is acceptable.
5. Merge only with explicit owner approval.
