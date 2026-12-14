# UI modernization plan

Date: 2026-12-13

Status: synthesized from all five independent reviews. The plan is a proposal; the first implementation increment has landed on `ui-ux-redesign`. No merge or release is authorized.

## Sources

- `reviews/VISUAL_DESIGN_REVIEW.md`
- `reviews/UX_USABILITY_REVIEW.md`
- `reviews/ADVERSARIAL_REVIEW.md`
- `reviews/DESIGN_RESEARCH_REVIEW.md`
- `reviews/ACCESSIBILITY_TECHNICAL_REVIEW.md`

All reviews inspected the six product screenshots, the eleven cycle-2 screenshots, and the UI source. None used real office data, and none performed user testing, Narrator, high-contrast, or scaled-DPI verification.

## Consensus verdict

The three-state workflow, report-only boundary, honest progress, safe defaults, and master-detail results view are strengths worth preserving. The redesign is materially clearer than the old single-screen utility.

The UI is not yet modern in the Windows 11 sense, and it is not yet trustworthy enough at the point of review for a non-programmer office user. The gap is not the framework. It is the visual and command layer plus several missing explanations:

1. The window does not fit common office laptops at 125% or 150% scaling.
2. Report actions and file actions share labels and access keys.
3. The results screen never states that no path is the original and that matching files may have different names.
4. Coverage reports counts but does not name the location that failed.
5. Repeated chrome, etched GroupBoxes, dense grids, and a wall-of-text Help make it read as an older utility.
6. Accessibility remains an intention, not evidence.
7. Keyboard behavior has concrete defects: all three results grids trap Tab, Escape closes the main window, the flat primary buttons may not show focus, and setup/dialog feedback is neither persistent nor announced.

## Priority definitions

- **P0**: release blocker or highest-impact trust/visual change. Do before calling the redesign finished.
- **P1**: important for comprehension, task completion, or supportability. Do in the same pass if feasible.
- **P2**: polish or new scope. Defer until P0 and P1 are verified.

## Implementation status after the first increment

| Package | Status | Result |
|---|---|---|
| P0-1 Window fit | Partial | Removed the separate header and raised the compact-detail threshold. At 980x720 and 96 DPI, setup shows every section and results has room for five path rows. No `Screen.WorkingArea` clamp, and the scaled minimum still exceeds a 1366x768 work area at 125 percent. |
| P0-2 Action names and keys | Done, with one deviation | Report actions are `Show report folder` and `Copy report path`; the detail action is `Copy group paths`. Access keys are unique, footer Tab order is visual, grids use `StandardTab`, dialogs have mnemonics and Accept/Cancel buttons, and Escape no longer closes the main window. Footer `Close` was kept because it is a predictable exit for non-programmers. Setup does not yet map Enter to Start. |
| P0-3 No-original rule | Done | The statement is in the results metadata, the selected-path placeholder, and the path list's accessible description. The placeholder keeps it visible in compact mode at the minimum size. |
| P0-4 Header and type hierarchy | Partial | The wordmark, tagline, and boxed badge are gone; each view starts with one page title. Body text is still 9pt, headings are bold rather than semibold, and the reading measure is unchanged. |
| P0-5 Surface cards | Not started | GroupBox and tab chrome still read as classic WinForms. |
| P0-6 Command consolidation | Not started | The footer still exposes several peer commands. |
| P0-7 Results table and empty states | Partial | Human column labels, a rank column, fill-width columns, and horizontal-only gridlines are in. The no-duplicates and one-location empty states are not. |
| P0-8 Running dashboard | Not started | The progress view still has a large empty lower area. |
| P0-9 Help structure | Not started | Help is still one multiline text block. |
| P0-10 Setup feedback | Done | Validation persists, wraps, and has an accessible name and alert role. Drive-picker feedback also persists and announces. |
| P0-11 Launcher and stop copy | Done | `Run DupliView.cmd` is quiet, `.bat` remains diagnostic, the action is `Stop scan`, and the stopping, stopped, and close-confirmation copy agree. |
| P0-12 Accessibility evidence | Partial | Keyboard behavior, access keys, accessible names, and alert roles are implemented. Narrator, high contrast, and scaled-DPI checks still need target hardware. |

P1 and P2 work has not started. The increment is a review candidate, not a merge or release recommendation.

## P0 work packages

### P0-1 Fit the window to the real work area and decide the supported minimum

Evidence: `src/DupliView.UI.ps1` sets `ClientSize` 1120x760 and `MinimumSize` 980x720 with no `Screen.WorkingArea` clamp. `DESIGN.md` targets 960x680, so design and code already disagree. A headless `Form.Scale` check shows `MinimumSize` grows to about 1221x890 at 125% and 1470x1080 at 150%, so the minimum itself does not fit a 1366x768 or 1920x1080 laptop. The results panel has `AutoScroll=false`, so it has no fallback when content exceeds the window. The footer is a fixed 54px row whose action strip grows with DPI. After the first increment, setup fits at 980x720 at 96 DPI and results has room for five path rows, but the scaled minimum and the missing work-area clamp are still open.

Changes:

- Compute the target monitor work area at startup, clamp the outer window to it, and center it.
- Choose and document a real supported minimum that fits the smallest target display at its scaling. Do not simply lower the number without checking both states.
- Make the results view scrollable or responsive at short heights, and keep footer actions reachable at every supported size.
- Recover vertical space with P0-4 and P0-5 before shrinking the layout.
- Keep maximize available and the native frame intact.

Verification: launch on a 1366x768 display at 100% and 125%, and a 1920x1080 display at 150%; confirm footer actions are visible, setup can reach every setting, and results shows usable rows. Capture screenshots at 100%, 125%, 150%, and 200%.

### P0-2 Disambiguate report actions, file actions, and access keys

Evidence: results has `Copy paths` and `Show folder` in the detail pane and `Copy path` and `Show folder` in the footer with different targets. Access keys collide: `&Open CSV` and `Cl&ose` both use O, `Copy &path` and `Copy &paths` both use P, and `Show &folder` appears twice plus `Clear &filters` uses F. `Form.CancelButton` is wired to `Close`, so Escape closes the main window outside a running scan. All three results grids leave `StandardTab=false`, so Tab walks cells and never leaves the read-only grid. The drive picker sets no `AcceptButton` or `CancelButton`, and its buttons have no mnemonics. The footer uses `RightToLeft` flow but add-order tab indexes, so Tab runs opposite the visual order.

Changes:

- Rename report actions to `Show report folder` and `Copy report path`, and place them next to the report path.
- Rename detail actions to `Show path folder` and `Copy group paths`; keep them scoped to the selected group or path.
- Remove the footer `Close`; the title bar already closes the window.
- Remove `Form.CancelButton` from the main form and handle Escape contextually: dialogs dismiss, running prompts as today, setup and results do nothing or return focus to the state heading.
- Set `StandardTab=true` on all three results grids.
- Assign unique access keys from one documented table per state, and add a Pester test that fails on duplicates across visible controls.
- Set explicit `TabIndex` on footer and dialog action buttons so keyboard order matches visual order. Add `AcceptButton`/`CancelButton` and mnemonics to the drive picker and manual path dialog.
- Set `AcceptButton=Start scan` on setup only, and clear it when the scan starts.

Verification: keyboard-only pass over setup, scan, results, tabs, filters, copy, and close; confirm no trap, no unintended close, unique Alt keys, and Enter/Escape behavior in every dialog. Source tests for `StandardTab`, mnemonic uniqueness, and button labels.

### P0-3 Explain group identity and the no-original rule at the decision point

Evidence: the group grid shows one `File name` taken from the first sorted path, even though matching contents can have different names. The no-original statement exists only in Help. A user can infer that the first path is the original or that every copy has the displayed name.

Changes:

- Add a visible neutral sentence in the detail pane: identical contents, names and dates may differ, DupliView does not identify an original, review with the file owner.
- Label the grid column `Example file name` or `First file name`, or list distinct names in the detail when they differ.
- Keep the wording out of Help-only.

Verification: inspect every results state; confirm the sentence is visible without scrolling at the supported minimum.

### P0-4 Establish a calm header and type hierarchy

Evidence: the title bar says DupliView, then a 20pt in-content wordmark, tagline, 300x28 boxed safety badge, intro paragraph, footer privacy line, and Help all repeat the product and report-only promise. Body text is 9pt (12px). Headings use bold rather than semibold. Reading text wraps at up to 900px.

Changes:

- Let the title bar carry the product name. Use one 20px semibold page title per state.
- Remove the repeated wordmark and tagline from running and results; keep at most one short purpose line on first run.
- Replace the boxed safety badge with one quiet line near the primary action. Remove duplicate safety copy from the footer.
- Move body text to 10.5pt (14px), metadata to 9pt (12px), section headings to 10.5pt semibold, page titles to 15pt semibold.
- Use `Segoe UI Semibold` with a bold fallback instead of bold on the regular family.
- Cap readable text at about 560px.

Verification: screenshots at normal and minimum size; confirm the larger body text does not create new clipping.

### P0-5 Make sections read as surfaces, not etched outlines

Evidence: `New-DupliViewCard` creates a `GroupBox` with no `BackColor`; cards are the same gray as the page and use the classic etched border. `DESIGN.md` says the card surface should be `SystemColors.Window`, but the implementation does not match.

Changes:

- Preferred: one content surface. Set the content area to `SystemColors.Window` and separate sections with semibold headings and 24px gaps, removing card borders.
- Alternative: white cards on the gray page with a 1px `ControlDark` border, 16px padding, and section titles outside the card. Use `Panel` plus `Label`, not `GroupBox`.
- In high contrast, skip custom fills and rely on system colors and native borders.
- Keep advanced options subordinate, not a third peer card.

Verification: high-contrast check; tab order and scrolling unchanged; screenshots of all three states.

### P0-6 Consolidate commands to one primary action plus overflow

Evidence: setup shows five location buttons and three footer buttons; results shows six footer buttons plus two detail actions. Button widths range from 72 to 124px. Frequent and rare actions have equal weight.

Changes:

- Setup: one row with `Add folder`, `Add drive`, `Enter path`, and `Remove`; move `Remove all` to a link or overflow. Footer: `Start scan` primary and `Help`.
- Results: `Open report` primary, `Scan again` secondary, and a `More` menu for `Show report folder`, `Copy report path`, and `Help`. Keep contextual group actions in the detail pane.
- Use a native `ContextMenuStrip` for overflow and give the `More` button an access key.

Verification: keyboard-only pass; access-key uniqueness; overflow discoverability at minimum size.

### P0-7 Clean the results table and add empty states

Evidence: the grid exposes `Group001` and `Group weight`, uses vertical and horizontal gridlines at about 2.3:1 contrast, truncates Modified at 90px, and shows a blank grid when there are no results.

Changes:

- Remove `Group weight` from the visible table. Replace `Group001` with a rank or make file name the first column.
- Use human labels: `File name`, `Size each`, `Copies`, `Extra copies`, `Locations`.
- Right-align numeric columns and match header alignment.
- Remove vertical gridlines; use horizontal rules or whitespace.
- Raise row height to 30 to 32px and header height to 36px when body text becomes 14px.
- Add a real no-duplicates state and a one-location state for the By location tab.
- Widen Modified to 110 to 120px or show the full timestamp in the detail; add path tooltips.

Verification: virtual-mode scrolling, column resize at minimum width, empty and single-location states, CSV schema unchanged.

### P0-8 Replace the running dashboard with one honest status

Evidence: the running screen shows four phases, a progress bar, eight counters, repeated `Not calculated yet`, and a current location. The first thirty seconds look like a broken dashboard.

Changes:

- One plain status line, one bar (determinate only with a real fraction, otherwise marquee), one counter for files checked and groups found, and one `Stop scan` action.
- Move phases, counters, current location, and technical log into a collapsed `Details` expander.
- Hide unavailable values instead of repeating `Not calculated yet`.
- Keep no ETA and no invented percentage.

Verification: early, mid-hash, cancelling, completed, and failed states; Narrator announcement of status changes when the accessibility pass runs.

### P0-9 Restructure Help into scannable sections

Evidence: Help is one 700x520 read-only multiline `TextBox` with all content at one type size. Static prose in a TextBox is announced as an edit field and cannot be navigated by heading.

Changes:

- Build a scrollable panel of `Label` headings and body text with 14px semibold headings and 14px body.
- Sections: what DupliView does, choose what to scan, choose the report folder, start and stop, review results and coverage, privacy.
- Cover the top failure questions: location not ready, scan seems stuck, CSV empty, where the report went.
- Clamp the dialog to the work area; keep `Close` as the only action and set focus to it.
- Add accessible names to the dialog and sections.

Verification: keyboard scrolling, reading order, high contrast, 125% and 150% scaling.

### P0-10 Fix setup feedback and validation persistence

Evidence: adding a duplicate location sets a message and immediately clears it in `Update-DupliViewShellStartState`. Validation and overlap labels are fixed-height and non-wrapping, so long paths and two warnings clip.

Changes:

- Use a persistent, wrapping, auto-sizing message area per card, or one status region above the content.
- Do not clear a user-triggered message in the same event that adds a location; keep it until the next successful action. Do not replace a duplicate or add error with a generic validation error.
- Mark and select the offending location when Start validation fails; move export-folder errors next to the report folder field.
- Set `AccessibleName`, `AccessibleRole=Alert`, and `LiveSetting` (`Assertive` for errors, `Polite` for routine validation) on message labels. Set `StartScanButton.AccessibleDescription` to the current disabled reason.
- Add accessible names and descriptions to the setup locations list and drive-picker list.
- Map raw exception text to plain language with a next step, and keep technical detail in a copyable secondary area.

Verification: duplicate add, long UNC path, two overlapping roots, invalid manual path, unwritable report folder, and keyboard-only dialogs. Confirm messages survive state refresh, wrap instead of clipping, and are announced by Narrator.

### P0-11 Quiet the launcher and align cancellation copy

Evidence: `Run DupliView.cmd` and `.bat` run PowerShell synchronously and then `pause`, leaving a console open behind the GUI and after it closes. The cancelled banner says a report may exist while the footer says no report was created. Report-write failure leaves in-memory results that New scan or Close discards without confirmation.

Status: the first increment added the quiet `.cmd` launcher and aligned the stop copy. The report-write-failure confirmation gap is still open.

Changes:

- Ship a launcher that hides the console on success and surfaces startup errors in a MessageBox or readable log.
- Use one consistent cancelled statement: no report was created for this run.
- Add `Start new scan` to the cancelled state.
- Confirm New scan or Close when results exist but no report path does. Offer another save location if feasible.

Verification: double-click launch and close; cancelled scan; report-write failure; confirm no silent loss.

### P0-12 Verify accessibility before claiming it

Evidence: the app uses native controls, system colors, `AutoScaleMode.Dpi`, and accessible names, but has no high-contrast branch, no per-monitor DPI configuration, no `EnableVisualStyles` call, and no Narrator, keyboard-only, high-contrast, or scaled-DPI evidence. `AutoScaleMode.Dpi` alone is not per-monitor awareness under the PowerShell host. The flat primary buttons use `BorderSize=0` with no focus paint, and the focused Close button shows no visible focus cue in the Help screenshot. Dialogs have no `AutoScaleMode`, and ListView columns and DataGridView row/header heights do not scale.

Changes:

- Decide and implement DPI awareness for the PowerShell host, or document the limitation honestly.
- Add `Application.EnableVisualStyles()` and `SetCompatibleTextRenderingDefault($false)` before any control is created, as a tested spike; revert if the host does not honor it or the layout regresses.
- Branch on `SystemInformation.HighContrast` and use native rendering for buttons, grids, and cards.
- Confirm and fix visible focus on every primary button, at 100% and 150%, in default and at least two contrast themes. Use a standard button or an explicit focus border rather than relying on a zero-border flat style.
- Add `AutoScaleMode` and `AutoScaleDimensions` to Help, manual path, and drive picker dialogs; replace absolute rows with AutoSize/Percent rows.
- Scale ListView columns and DataGridView header/row heights with DPI, or allow auto-size.
- Add live announcements for results outcome, progress phase changes, cancellation, copy success, and filter counts, with `LiveSetting` and a UIA notification fallback. Put the outcome summary in the tabs' `AccessibleDescription`.
- Replace `GrayText` for essential text; compute primary-button contrast against the actual accent.
- Verify focus order, focus visibility, access-key uniqueness, and screen-reader names, values, and states.

Verification: recorded checklist and screenshots at 100%, 125%, 150%, and 200%, the four contrast themes, Narrator, keyboard-only, and text-only scaling on target hardware.

## P1 work packages

1. Plain-language pass across setup summary, results metrics, coverage labels, and Help. Name the default exclusions. Replace `logical extra-copy size` with an outcome phrase plus the existing non-recoverability caveat. Keep precise terms in tooltips and Help.
2. Coverage verdict and per-location status: `2 of 3 locations read` plus named failures, a positive all-clear, and separate `What was covered` / `What could not be read` sections.
3. Network path validation: busy state and asynchronous check with timeout, or an explicit warning at the point of add.
4. By location drill-down: exact location filter or path-boundary match, visible active filter, corrected overlap note.
5. Output actions: open error CSV and copy its path when it exists.
6. Path comparison: copy selected path, sort by Modified, full timestamp.
7. First-run guidance: suggest a small test folder, add a static whole-drive caution, no ETA.
8. Docs reconciliation: mapped-drive instructions, status names, folder action names, visible path-preview label.
9. Unit clarity: show KB/MB or explain binary units; disable no-op actions.
10. Companion scan summary for CSV handoff. Requires owner approval because it adds an output artifact.

## P2 polish

- Reduce tabs to `Results` and `Coverage`; hide `By location` for a single location.
- Standardize button heights, widths, and spacing; keep `FlatStyle.System` for secondary actions.
- Add a proper application icon; keep text labels with any icons.
- Replace pipe separators with separate labels or dots.
- Shorten the footer privacy line; keep the full explanation in Help.
- Add empty states inside the setup list.

## What not to do

- Do not replatform to WinUI, WPF, WebView, or a web stack.
- Do not owner-draw buttons, grids, tabs, or cards to imitate Fluent.
- Do not fake Mica, Acrylic, shadows, dark mode, or rounded inner controls.
- Do not add delete, move, rename, cleanup, "best copy", or "original" actions.
- Do not add a fake ETA or percentage.
- Do not add history, presets, or recent locations in this pass.
- Do not change the CSV schema, encoding, filename, or no-overwrite behavior.
- Do not hide coverage or limitations to make the UI look simpler.

## Recommended implementation order

1. Trust fixes that do not disturb layout: P0-2, P0-3, P0-10, P0-11 copy changes.
2. Structural fit: P0-1 with P0-4 and P0-5, then re-check both minimum states.
3. Command and table cleanup: P0-6, P0-7, P0-8.
4. Help and remaining copy: P0-9, P1-1, P1-2.
5. Verification gate: P0-12 plus desktop screenshots and tests.

This order fixes user-facing ambiguity before changing the visual system, keeps each step testable, and avoids growing the body text before the window and header have room for it.

## Verification gate before calling the redesign finished

- Pester suite passes, including new tests for access-key uniqueness, action scoping, `StandardTab`, compact layout, and no-original copy.
- Portable package rebuilt and launched from the real launcher, with no console window on success.
- Full desktop flow recaptured at normal and minimum size.
- 100%, 125%, 150%, and 200% scaling checked on 1366x768 and 1920x1080.
- Keyboard-only pass through setup, progress, results, Help, and close confirmation; no Tab trap and no unintended Escape close.
- Narrator pass over the same flows, including dynamic status changes and result outcomes.
- Every primary button shows a visible focus cue at 100% and 150%, in default and at least two contrast themes.
- Four Windows contrast themes checked.
- Cancelled, no-duplicates, partial-coverage, report-write-failure, and scan-failure states inspected.
- Network share and disconnected mapped drive behavior observed, or explicitly documented as untested.
- CSV schema, encoding, and no-overwrite behavior unchanged and verified.

## Decisions needed from the owner

1. Is the visual target a restrained native Windows utility, or a closer Fluent imitation? The reviews recommend native, with surfaces and typography doing the work.
2. What are the real minimum display, scaling, and accessibility settings in the office?
3. Are network-share responsiveness and a disconnected-drive test release gates?
4. Is a companion scan-summary file in scope, given it adds a new output artifact?
5. Is a formative walkthrough with 3 to 5 office users available before release?

## Traceability

| Theme | Visual | UX | Adversarial | Research | Accessibility |
|---|---|---|---|---|---|
| Window fit / minimum size | Finding 4 | Finding 8 | Finding 8 | P0-1 | Findings 1, 12 |
| Ambiguous report actions | - | Finding 2 | Finding 3 | P0-4 | Finding 5 |
| No-original / group identity | - | Finding 3 | Finding 1 | P0-5 | Finding 14 |
| Coverage not actionable | - | Finding 4 | Finding 2 | P1-5 | Findings 13, 14 |
| Classic chrome / hierarchy | Findings 1, 2, 5 | Finding 15 | Finding 5 | P0-2, P0-3 | Finding 10 |
| Results table noise | Finding 2 | Finding 17 | Finding 7 | P0-5 | Finding 13 |
| Progress density | - | - | Finding 11 | P0-6 | Finding 7 |
| Help wall of text | Finding 3 | Finding 14 | Finding 6 | P1-3 | Findings 10, 12 |
| Setup feedback | - | Finding 5 | - | - | Findings 6, 15, 17 |
| Launcher console | - | Finding 1 | - | - | Open question 10 |
| Accessibility evidence | - | - | Finding 4 | P1-4 | All findings |
| Keyboard traps / Escape | - | - | - | P1-1 | Findings 2, 3, 8 |
| Focus visibility | - | - | - | P1-2 | Finding 9 |
| Network freeze | - | Finding 7 | Finding 9 | - | Finding 4 |
