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
- Replaced the old GUI tests with behavioral tests and expanded the suite from 74 to 84 tests.
- Added six user-facing screenshots, eleven review screenshots, updated guides, README, START HERE, changelog, backlog, release checklist, and package manifest.
- Preserved CSV columns, encoding, no-overwrite behavior, filter precedence, and report-only behavior.
- Added fill-width result columns and compact detail mode at short heights.
- Added the trust and accessibility pass from the five independent reviews: one page title per view, distinct report and group action names, unique access keys, visual Tab order, no Escape-to-close, the no-original statement, per-location coverage verdicts, and the quiet launcher.
- Made the setup page fit without scrolling at 980x720 at 96 DPI, and gave the minimum results path list room for five rows.

## Verification

- Pester 4.10.1: 84 passed, 0 failed.
- Portable package `ui-test.23`: 39 files, launch and clean close verified.
- Full desktop flow recaptured with synthetic fixtures; see `TEST_REPORT.md`.
- Evidence: `screenshots/cycle-2/`.
- Review notes: `DESIGN_REVIEW.md`.
- Session notes: `SESSION_LOG.md`.

## Known limitations

- At 980x720 at 96 DPI, the setup page shows every section and the results path list has room for five rows. At 125 percent scaling, the minimum window is taller than a 1366x768 work area, so high-DPI fit is still open.
- Disconnected network drives are not contacted while the drive picker is built, but adding or scanning one can still wait for Windows.
- Narrator, high contrast, and high DPI were not tested on target hardware.
- Reparse points, hard links, mount points, and cloud placeholders were not certified.
- Whole-drive and very large share performance was not measured.
- The UI was not tested with the intended office operator.
- The interface is still native WinForms with classic GroupBox and tab chrome. It is clearer and more trustworthy, but it is not a Fluent or WinUI surface.

## Next steps

1. Review the branch and screenshots with the owner.
2. Test on target office hardware at the real DPI, high-contrast, and Narrator settings.
3. Decide whether the remaining window-fit work at 125 percent and 150 percent scaling belongs in this branch or the next one.
4. Run the release checklist on the merged branch before any release.
5. Merge only with explicit owner approval.
