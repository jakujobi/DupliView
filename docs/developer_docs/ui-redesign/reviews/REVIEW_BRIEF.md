# DupliView UI review brief

## Purpose

Review the redesigned DupliView desktop UI and produce reports that help make it materially more modern and easier for a non-programmer office user. This is a review, not an implementation pass. Do not modify application code, tests, or screenshots. Only write your assigned report file.

## Product context

- DupliView finds exact duplicate files and writes a CSV report.
- It is report-only. It never deletes, moves, renames, overwrites, uploads, or modifies scanned files.
- It is a portable Windows PowerShell 5.1 WinForms app with no installer, no WebView, no external runtime, and no telemetry.
- The first user is a secretary or program assistant, not a programmer.
- The office has multiple drives, shared folders, and duplicates left by staff turnover.
- The UI must preserve native keyboard, accessibility, high-contrast, and DPI behavior as much as possible.
- The current branch is `ui-ux-redesign`, draft PR #6, based on `advanced-scan-options`.

## Current UI

Screenshots:

- `docs/images/dupliview-main-window.png`
- `docs/images/dupliview-advanced-options.png`
- `docs/images/dupliview-running.png`
- `docs/images/dupliview-completed-scan.png`
- `docs/images/dupliview-coverage.png`
- `docs/images/dupliview-help.png`

Full review evidence, including minimum size:

- `docs/developer_docs/ui-redesign/screenshots/cycle-2/01-setup-empty.png`
- `docs/developer_docs/ui-redesign/screenshots/cycle-2/02-setup-selected.png`
- `docs/developer_docs/ui-redesign/screenshots/cycle-2/03-advanced-expanded.png`
- `docs/developer_docs/ui-redesign/screenshots/cycle-2/04-running-early.png`
- `docs/developer_docs/ui-redesign/screenshots/cycle-2/05-running-progress.png`
- `docs/developer_docs/ui-redesign/screenshots/cycle-2/06-results.png`
- `docs/developer_docs/ui-redesign/screenshots/cycle-2/07-results-by-location.png`
- `docs/developer_docs/ui-redesign/screenshots/cycle-2/08-results-coverage.png`
- `docs/developer_docs/ui-redesign/screenshots/cycle-2/09-help-dialog.png`
- `docs/developer_docs/ui-redesign/screenshots/cycle-2/10-results-minimum-size.png`
- `docs/developer_docs/ui-redesign/screenshots/cycle-2/11-setup-minimum-size.png`

Source to inspect as needed:

- `src/DupliView.UI.Common.ps1`
- `src/DupliView.UI.Setup.ps1`
- `src/DupliView.UI.Running.ps1`
- `src/DupliView.UI.Results.ps1`
- `src/DupliView.UI.ps1`

Existing design context:

- `docs/developer_docs/ui-redesign/PRODUCT.md`
- `docs/developer_docs/ui-redesign/DESIGN.md`
- `docs/developer_docs/ui-redesign/REFERENCE_STUDY.md`
- `docs/developer_docs/ui-redesign/DESIGN_REVIEW.md`
- `docs/developer_docs/ui-redesign/BACKLOG_STATUS.md`
- `docs/developer_docs/ui-redesign/TEST_REPORT.md`

## Review questions

Answer these from direct inspection, not assumption:

1. Does the UI look modern to a non-programmer office user? What specific visual cues make it look current or dated?
2. Where does the workflow still create confusion, hesitation, or unnecessary work?
3. Which screens or controls look unfinished, crowded, or visually inconsistent?
4. What should be kept because it is clear, safe, or accessible?
5. What changes would materially improve the experience without rewriting the app in WinUI, WPF, or a web stack?
6. What changes would be high risk or low value, and should be avoided?
7. What evidence is missing before calling the UI accessible or modern?

## Report format

Write Markdown with these sections:

- **Verdict**: one paragraph.
- **What works**: specific, evidence-based.
- **Findings**: numbered, each with severity (critical, high, medium, low), evidence, why it matters, recommendation, effort, and risk.
- **Prioritized plan**: top changes ordered by impact and risk.
- **What not to change**: important strengths to preserve.
- **Open questions**: what cannot be judged without user testing or target hardware.
- **Confidence**: separate verified observations from professional judgment.

Be candid. Do not soften findings to be polite. Do not invent user research. Do not claim a screenshot or state was tested unless you inspected it.
