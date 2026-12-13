# DupliView accessibility and technical UI review

**Date:** 2026-12-13

**Branch:** `ui-ux-redesign`

**Scope:** Accessibility and WinForms technical review of the redesigned setup, running, and results UI.

**Evidence basis:** Review brief, 11 cycle-2 screenshots, 6 user-facing images, UI source, state/platform/core source, design and test documentation, and headless WinForms control-property checks.

**Runtime assistive-technology testing:** Not performed. No Narrator, high-contrast theme, DPI scaling, touch, or real network-share session was run. See Confidence.

## Verdict

The redesign has the right accessibility foundation: native WinForms controls, system colors, meaningful accessible names on the results grids and path list, honest progress text, and explicit focus moves. It is not yet accessible enough to release as keyboard and screen-reader ready. The highest-impact gaps are mechanical and fixable without a rewrite: the DPI-scaled minimum window does not fit common laptops, all three results grids trap Tab, Escape closes the main window outside a running scan, network checks can freeze the UI, the results state has colliding access keys and duplicate action names, and setup feedback is erased or clipped and is not announced. A focused pass over keyboard behavior, feedback, DPI and layout, and live announcements should come before visual polish. Runtime verification with Narrator, high contrast, and target hardware remains a release gate.

## Scope and method

- Read the review brief and inspected all 11 `docs/developer_docs/ui-redesign/screenshots/cycle-2` images plus the six `docs/images` images.
- Read `src/DupliView.UI.Common.ps1`, `src/DupliView.UI.Setup.ps1`, `src/DupliView.UI.Running.ps1`, `src/DupliView.UI.Results.ps1`, `src/DupliView.UI.ps1`, `src/DupliView.UI.State.ps1`, `src/DupliView.UI.Platform.ps1`, `src/DupliView.Core.ps1`, and `DupliView.ps1`.
- Read `PRODUCT.md`, `DESIGN.md`, `DESIGN_REVIEW.md`, `TEST_REPORT.md`, `BACKLOG_STATUS.md`, and the existing `UX_USABILITY_REVIEW.md` and `VISUAL_DESIGN_REVIEW.md`.
- Ran headless WinForms checks for: default `Form.AutoScaleMode` and `AutoScaleDimensions`; `Form.Scale` effect on `MinimumSize` and `ClientSize`; `FlowLayoutPanel` tab order under `RightToLeft`; `DataGridView.StandardTab` default; `ListView` and `DataGridView` scaling; `AccessibleObject.Name` for Buttons and ListViews; `ProcessDialogKey(Escape)` with and without `Form.CancelButton`; availability of `Control.LiveSetting`; and the duplicate-location feedback path with a mock shell.
- These control-level checks are not a substitute for running the packaged app with assistive technology. Where a claim depends on runtime behavior, it is marked as an open question.

## What works

- **Native controls and system colors.** No hard-coded RGB colors were found in the UI source. Colors come from `SystemColors`: `Window`, `WindowText`, `Control`, `ControlText`, `GrayText`, `Highlight`, `HighlightText`, `Info`, `InfoText`, and `ControlDark`. This is the correct base for high contrast and Windows themes.
- **Accessible names on the core results workspace.** The groups grid, location grid, coverage grid, paths list, tab control, search box, drive filter, sort box, location grouping box, report path, selected path, report folder, minimum size, progress bar, and technical log all have `AccessibleName` values. The existing test asserts several of these (`tests/DupliView.Tests.ps1:1475-1492`).
- **Useful semantics.** Native `GroupBox` cards, a `TabControl` with three named pages, `DataGridView` column headers, and `ListView` details give screen readers real structure instead of a flat canvas.
- **Keyboard entry points and focus intent.** Add drives receives initial focus. Focus returns to the locations list after adding. Start moves focus to Cancel scan. Results move focus to the tabs. New scan returns to the locations list. Clear filters returns to search. These are good patterns even where the target or announcement needs work.
- **Visible focus on native buttons.** In `01-setup-empty.png`, the focused Add drives button has a clear dark focus outline. In `05-running-progress.png`, the focused Cancel scan button also has a visible outline. The native path is sound.
- **No color-only status.** Location status is text (`Ready`, `Not available`, `Not checked`). Phases are text (`Waiting`, `Done`, `In progress`). Warnings and coverage categories are text. Result outcomes have headings and banner text. A user who cannot distinguish color still gets the meaning.
- **Honest progress.** The running view uses real phases, observed counts, elapsed time, and `Not calculated yet`. It does not invent a percentage or ETA. The progress bar has `AccessibleName` and `AccessibleDescription` updates.
- **Report-only safety and privacy.** The badge, setup privacy line, results footer, and Help repeat the report-only guarantee and the path-sharing caution. There are no delete, move, rename, or overwrite actions. Explorer reveal is the correct boundary.
- **Virtualized, read-only results.** `VirtualMode=true` with `ReadOnly=true` and full-row selection avoids one control per row and keeps the data model read-only. The first group is selected so the detail pane is not empty.
- **Full-path handling.** Paths are kept in full in the data, list items carry tooltips, the selected-path preview is a read-only text box, and the report path is visible and copyable. The design does not shorten paths in the model.
- **Search, filter, and clear.** The results filters have labels and accessible names, a filtered-versus-global count, a no-matches message, and a clear action that returns focus to the search box.
- **Candid documentation.** `TEST_REPORT.md` and `BACKLOG_STATUS.md` explicitly list Narrator, high contrast, high DPI, and target hardware as unverified. That makes the remaining verification work clear.

## Findings

### 1. High: The DPI-scaled minimum window does not fit common laptops, and the results view cannot scroll

**Severity:** High

**Evidence:**
- `src/DupliView.UI.ps1:13-18` sets `ClientSize` to 1120x760, `MinimumSize` to 980x720, `AutoScaleMode=Dpi`, and `AutoScaleDimensions=96,96`.
- A headless check showed `Form.Scale(1.25)` scales `MinimumSize` from 980x720 to 1221x890 and `ClientSize` from 1120x760 to 1400x950. At `Scale(1.5)`, the minimum is about 1470x1080. These are device-pixel sizes, so 150% on a 1920x1080 display needs a 1470x1080 window before the taskbar. 125% on 1366x768 needs about 1225x900. Both exceed the usable screen height.
- `src/DupliView.UI.Results.ps1:5-8` sets the results panel `AutoScroll=false`. The results rows are AutoSize, AutoSize, AutoSize, AutoSize, Percent 100, AutoSize, with a `TabControl.MinimumSize` of 0x280 (`Results.ps1:111`). At the 980x720 minimum, `10-results-minimum-size.png` already shows only three path rows and a clipped third row. At 125-200% there is no scroll fallback if the content exceeds the window.
- `11-setup-minimum-size.png` shows the Scan settings card below the fold at 980x720. Setup does scroll (`Setup.ps1:15-17`), but the advanced settings are not visible without scrolling and the scrollbar is thin. `DESIGN.md:218` targets 960x680 with no essential action clipped. The implementation sets a larger 980x720 minimum, so it cannot even reach the design target size, and the minimum grows with DPI.
- The footer is a separate absolute-height row (`UI.ps1:30`, 54 px) with a two-column `TableLayoutPanel` and a non-wrapping `FlowLayoutPanel` of actions (`UI.ps1:68-106`). At higher DPI the action strip grows. The status cell is the only percent-width cell, so the actions can crowd or clip the status.
- The shell has no clamp to `Screen.WorkingArea`; `StartPosition=CenterScreen` can place an oversized window partly off-screen.

**Why it matters:** Office laptops are routinely 1366x768 or 1920x1080 at 125-150%. A window whose minimum is taller than the working area cannot be fully reached with the mouse or keyboard; the taskbar or title bar can be off-screen. The results view is the payoff of the app, and it has no scroll fallback. A user at 150% may see a clipped path list, clipped footer, or a window that cannot be resized to fit. This is a WCAG 1.4.10 Reflow-style failure in a desktop context and a practical blocker on target hardware.

**Recommendation:**
- Clamp the initial size to the working area of the current screen, for example at most 90% of width and height, and center within it. Do not let `MinimumSize` scale into an unreachable size. Set a smaller logical minimum, roughly 900x620, or let the window shrink.
- Make the results view scrollable or responsive. At minimum, set `AutoScroll=true` on the results panel and make the content `Dock=Top` and AutoSize with a sensible fixed height for the grid, or stack the metrics and filters when the width is short. Keep the footer actions reachable at all sizes.
- Reduce fixed vertical costs: repeated title and tagline, four metric definitions, the report row, and the tabs minimum. Use a compact header at short heights, as the design already does for the detail pane.
- Test 100%, 125%, 150%, and 200% on 1366x768 and 1920x1080, including 150% on 1920x1080 with the taskbar. Add a screenshot at each combination. Verify the window can be moved, resized, and closed entirely on-screen.

**Effort:** M. **Risk:** Medium. The layout is central and easy to regress; change one dimension at a time and recapture the minimum-size evidence.

### 2. High: All three results grids trap Tab; `StandardTab` is never set

**Severity:** High

**Evidence:**
- `groupsGrid` (`Results.ps1:218-236`), `locationGrid` (`Results.ps1:376-392`), and `coverageGrid` (`Results.ps1:437-452`) do not set `StandardTab`.
- A headless `DataGridView` check returned `StandardTab=False`, the WinForms default. With `StandardTab=false`, Tab moves to the next cell and Ctrl+Tab moves to the next control. The grids are read-only (`ReadOnly=true`) and use full-row selection, so cell-to-cell Tab has no editing purpose.
- The group grid sits after the search and filter controls. The location grid sits after the summarize and drill controls. The coverage grid is the first focusable control in its tab. A keyboard user who Tabs into any of them stays inside until they discover Ctrl+Tab or Shift+Tab repeatedly.

**Why it matters:** This is a practical keyboard trap in the primary results workflow. It violates the spirit of WCAG 2.1.2 No Keyboard Trap and makes the tab order unpredictable. Screen reader users may also hear every cell in a row as they Tab, which is noisy and slow. The existing accessibility test checks names and `VirtualMode`, not `StandardTab`.

**Recommendation:** Set `StandardTab=$true` on all three grids. Keep arrow keys for row and cell movement, Home/End/PageUp/PageDown for navigation, and verify that Tab leaves the grid for the next control. Add a Pester test that asserts `StandardTab` on each grid. Test the full setup-to-results route with keyboard only.

**Effort:** S. **Risk:** Low.

### 3. High: Escape closes the main window outside a running scan, with no confirmation

**Severity:** High

**Evidence:**
- `src/DupliView.UI.ps1:110` sets `$form.CancelButton = $closeButton`. The close button's click handler calls `$script:DupliViewShell.Form.Close()` (`UI.ps1:321-323`).
- `FormClosing` returns immediately when `-not $shell.IsRunning` (`UI.ps1:631-637`). The confirmation prompt only runs while a scan is active (`UI.ps1:651-668`).
- The comment at `UI.ps1:108-109` says Escape uses the close confirmation path. That is true only while running. In setup or results, Escape closes the window immediately. In results it discards the results view even though the CSV may still be on disk. In setup it discards the selected locations and settings.
- `DESIGN.md:213` says Escape does not cancel a running scan and that dialogs may use Escape to close. It does not authorize Escape as a main-window close shortcut.
- `Form.KeyPreview` is false (`UI.ps1:20`), so the form's `CancelButton` handles Escape after the focused control. A search box, combo box, or list can be the focus owner when Escape is pressed. A user may press Escape to dismiss a dropdown or clear an edit and instead close the app.

**Why it matters:** Standard Windows behavior is that Escape closes a modal dialog or cancels an in-place edit, not the main window. Users with screen readers or keyboard-only workflows press Escape often to exit browse and focus modes, dismiss a combo dropdown, or cancel an edit. Closing the whole app is a surprising, high-cost action, especially after a long scan or after selecting many locations. It can also strand a user who does not know the CSV path.

**Recommendation:** Remove `Form.CancelButton` from the main form, or point it at a non-closing action. Handle Escape explicitly and contextually: let an open dropdown or dialog consume it; while running, prompt as today; in setup and results, do nothing or move focus to the state heading. Keep Alt+F4, the title-bar Close, and the Close button as the close paths. Add a confirmation when results exist without a saved report if the owner wants that behavior. Do not use Escape as the main-window close shortcut.

**Effort:** S. **Risk:** Low. This changes a documented behavior (`TEST_REPORT.md:97`), so record the decision.

### 4. High: Synchronous `Test-Path` checks on network paths can freeze the UI

**Severity:** High

**Evidence:**
- `src/DupliView.UI.Platform.ps1:102-120` implements `Get-DupliViewPathAvailability` with a synchronous `Test-Path -LiteralPath`. `Test-DupliViewExportFolderState` (`Platform.ps1:122-147`) also calls `Test-Path` and then `Test-DupliViewFolderWritable`.
- `Get-DupliViewSetupSnapshot` calls `Get-DupliViewPathAvailability` for every selected location and `Test-DupliViewExportFolderState` for the report folder (`Setup.ps1:483-527`). `Update-DupliViewShellStartState` calls that snapshot (`UI.ps1:773`), and it runs on the UI thread from Shown, add, remove, clear, browse, reset, and new scan (`UI.ps1:230, 238, 257, 288, 627, 710, 811, 818`).
- Adding a network drive or path calls the same path. `Add-DupliViewSetupLocation` calls `Get-DupliViewSetupSnapshot`, and then `Add-DupliViewShellSetupLocation` calls `Update-DupliViewShellStartState` again (`UI.ps1:801-818`). A single add can perform the network check twice, plus the export-folder check.
- The drive picker deliberately avoids touching `IsReady` or `VolumeLabel` for network drives because that can block (`Platform.ps1:32-37`, `src/DupliView.UI.Setup.ps1:690-702`), and marks them `Not checked`. The availability check ignores that safety rule and contacts the network anyway.
- There is no wait cursor, timeout, cancellation, `Task.Run`, runspace, or background validation. The UI thread blocks, so painting, keyboard input, screen-reader queries, and the Cancel button all stop responding.

**Why it matters:** Shared folders are the stated office environment. A disconnected mapped drive, an offline UNC server, or a slow SMB share can block for seconds or minutes. A non-programmer will conclude the app is frozen and may force-close it during setup or a scan. A screen reader user gets no checking announcement and may think the app has crashed. This is both a reliability and an accessibility failure.

**Recommendation:** Never run a network availability or writability check on the UI thread. Add the location immediately with a `Checking` status, run the check in a background runspace with a short timeout, for example 3-5 seconds, and update the row and status via the existing timer or `Control.BeginInvoke`. Show a wait cursor and a status text such as `Checking L:...`. Allow the user to remove or cancel a stuck check. Do not block Start on an inconclusive network result; show an explicit `Could not check` warning and let the user decide. Keep the drive picker's no-network-enumeration rule, and apply the same rule to validation. Test with a real disconnected mapped drive and a UNC path.

**Effort:** M. **Risk:** Medium. Async validation adds state, race conditions, and runspace lifecycle work; implement it behind the existing shell and timer pattern and test cancellation, window close, and repeated adds.

### 5. High: Results access keys collide, and two different actions share the same visible names

**Severity:** High

**Evidence:**
- In the results state, the footer contains `&Open CSV` (O), `&New scan` (N), `Show &folder` (F), `Copy &path` (P), `Cl&ose` (O), and `&Help` (H) (`UI.ps1:97-106`).
- The detail pane simultaneously contains `Copy &paths` (P) and `Show &folder` (F) (`Results.ps1:322-326`). The filters contain `Clear &filters` (F) (`Results.ps1:159`). The coverage banner contains `View &coverage` (C) (`Results.ps1:50`).
- Therefore results has collisions on O (`Open CSV` versus `Close`), F (`Show folder` footer, `Show folder` detail, `Clear filters`), and P (`Copy path` report versus `Copy paths` group). The two `Show folder` buttons open different folders. The two `Copy path` buttons copy different text. A screen reader hears the same names, and Alt+F, Alt+P, or Alt+O can activate the wrong control or the first match.
- `DESIGN.md:211` requires unique access keys per state. The test suite checks button text (`Tests.ps1:1488-1489`) but does not assert mnemonic uniqueness across visible controls.

**Why it matters:** This is a safety and trust issue, not only a convenience issue. `Show folder` on the wrong scope opens the report folder instead of the selected file's folder. `Copy path` copies the CSV path instead of the group's paths. Keyboard users and screen reader users have the least ability to recover from a wrong action. The UX review already flags the ambiguity (`UX_USABILITY_REVIEW.md` Finding 2); this finding records the accessibility mechanism and the missing test.

**Recommendation:**
- Rename the report actions to `Show report folder` and `Copy report path`. Rename the detail actions to `Show path folder` and `Copy group paths`. The visible names then differ before the mnemonic is considered.
- Assign a single mnemonic table for each state and assert it in a test. A workable example for results: Open CSV O, New scan N, Show report folder R, Copy report path P, Show path folder F, Copy group paths T, Clear filters L, View coverage V, Close C, Help H. For running, rename Cancel scan to Stop scan with S; Start is hidden while running, so S is free, and Close stays C. For setup, Start scan S and Close C are unique. The exact letters are less important than a documented, tested table.
- Add a Pester test that enumerates all visible controls for each state, strips `&` and the following character, and fails on duplicates, including dynamic banner and detail controls. Update Help, screenshots, and docs with the new labels.

**Effort:** S-M. **Risk:** Low. The labels are user-facing; update docs and screenshots in the same change.

### 6. High: Setup feedback is erased, clipped, misplaced, and not announced

**Severity:** High

**Evidence:**
- Duplicate add: `Add-DupliViewShellSetupLocation` sets `That location is already selected.` (`UI.ps1:805-809`) and then calls `Update-DupliViewShellStartState` (`UI.ps1:811`). When the existing list is valid, that function calls `Set-DupliViewSetupValidation -Message ''` (`UI.ps1:786`), which clears the text and hides the label (`Setup.ps1:537-540`). A mock-shell check reproduced this: after a duplicate add, the validation message is gone.
- Add exception: the same sequence sets `That location could not be added: ...` and then calls `Update...` (`UI.ps1:813-818`). If the existing list is valid, the message is cleared. If it is invalid, it is replaced by the first validation error.
- The validation label is a fixed 36 px, `AutoSize=false`, non-wrapping label (`Setup.ps1:134-145`). The overlap banner is a fixed 38 px, `AutoSize=false`, non-wrapping label (`Common.ps1:187-217`). Long UNC paths, two overlap warnings, or an exception message will clip.
- Export-folder errors are written to the locations-card validation label (`UI.ps1:830, 850`) while focus moves to `BrowseExportButton` in the Save report card. The footer says `Start is disabled. Fix the highlighted problem, then try again.` (`UI.ps1:783`), but no row or control is highlighted.
- The validation label has no `AccessibleName`, `AccessibleRole`, `LiveSetting`, or focus move. It is a static label, so a screen reader in focus mode does not encounter it unless the user browses the window.

**Why it matters:** A user can click Add and see nothing happen, or Start can be disabled with the reason cut off. A screen reader user may never hear why Start is disabled. The `highlighted problem` instruction sends the user to look for a highlight that does not exist. The export error being in the locations card makes it easy to miss while the focused Browse button is in another card.

**Recommendation:**
- Use one persistent, auto-sizing, wrapping message area per card, or a single status region above the content. Keep user-triggered messages until the next successful action. Do not clear them from a generic state refresh. Do not replace a duplicate or add error with a validation error.
- Mark and select the offending location row. Move focus to it when Start is invalid. Move export errors next to the report folder field. Reword the footer to `Fix the problem shown above` or actually highlight the offending control.
- Set `AccessibleName` and `AccessibleRole=Alert` on the message label. Set `Control.LiveSetting=Assertive` for errors and `Polite` for routine validation, and verify the announcement with Narrator. Keep the label visible on screen, not hidden.
- Add tests for duplicate add, exception add, two overlap warnings, a long UNC path, and an unwritable export folder. Assert that the message survives `Update-DupliViewShellStartState`.

**Effort:** S-M. **Risk:** Low.

### 7. Medium: Dynamic status changes are not announced

**Severity:** Medium

**Evidence:**
- No source uses `Control.LiveSetting`, `AccessibleRole=Alert`, `AccessibilityNotifyClients`, `NotifyWinEvent`, or UIA live-region notifications. A grep across `src` finds only `AccessibleName` and `AccessibleDescription`.
- Results completion and failure set a heading, subtitle, banner, metrics, and grids (`UI.ps1:995-1018, 1038-1055`), then move focus to `Tabs` (`UI.ps1:1018, 1055`). The tabs' `AccessibleName` is the generic `Scan results` (`Results.ps1:112`); it does not include the outcome (`Scan complete`, `Scan complete with coverage warnings`, `Scan stopped`, `Scan failed`) or the key counts. The heading and banner are static labels before the tabs. A screen reader in focus mode may only hear `Scan results` and then the first tab.
- `DESIGN.md:214` requires focus to move to the results heading when results appear. The implementation focuses `Tabs`, and the heading is a non-focusable Label, so the spec's intended announcement target is not used. `DESIGN.md:219` expects Narrator to read state headings, metrics, and warnings.
- Running focus lands on `CancelScanButton` (`UI.ps1:870`). The progress bar updates its `AccessibleName` and `AccessibleDescription` (`Running.ps1:68-75, 237, 321, 374`), but a `ProgressBar` cannot receive focus. A headless check returned `CanFocus=False` with `TabStop=True`. The phase labels and counts are static labels. No live region announces phase changes, completion, or cancellation. When Cancel is pressed, the focused button is disabled and its text becomes `Cancelling...` (`UI.ps1:893-894`); a screen reader may not announce either change.
- Copy success is written to the footer status label (`UI.ps1:272`, and the report and path equivalents), which is a non-focusable Label. The user may not know the copy worked.
- Filter changes update `filterCountLabel` and the grid while focus stays in the search box or combo (`Results.ps1:147-199`). The count and the grid refresh are not announced.
- Setup changes update the location count, Start enabled state, validation, overlap warning, and advanced summary. None are announced.

**Why it matters:** WCAG 4.1.3 Status Messages (AA) expects status messages to be programmatically determinable without moving focus. The app's core value is a long-running scan and a results summary. A screen reader user needs to know when the scan finishes, whether it completed with warnings, how many groups were found, and whether a copy succeeded. Without announcements, the user must explore the window after every action and may miss the outcome entirely.

**Recommendation:**
- Add one persistent status label per view, visible rather than hidden, and set `Control.LiveSetting` to `Polite` for routine updates and `Assertive` for errors. WinForms 4.8 exposes `Control.LiveSetting` (verified in the control-level check). Verify with Narrator that text changes actually raise a UIA live-region event in the packaged app, and fall back to an explicit UIA notification if they do not.
- On results, put a concise summary in `Tabs.AccessibleDescription`, for example: `Scan complete. 1,203 duplicate groups, 1,204 extra paths, 14.4 MiB logical extra-copy size, 2,409 files compared. Coverage warnings: 0. Report: C:\...`. Update it in `Set-DupliViewResultsData`. Alternatively, move focus to the heading and make the heading's `AccessibleName` carry the summary.
- Announce phase changes, not every 150 ms progress tick. Announce completion, cancellation, and failure once. Keep the technical log silent.
- Announce copy success and filter result counts through the same polite status region. Keep focus on the button or search box.
- Test with Narrator in focus mode and browse mode, with speech on, through setup, scan, results, filter, copy, and close.

**Effort:** M. **Risk:** Medium. Over-announcing is as harmful as under-announcing; throttle and test verbosity.

### 8. Medium: Right-to-left action panels invert tab order, and some dialogs lack default and cancel buttons

**Severity:** Medium

**Evidence:**
- `footerActions.FlowDirection=RightToLeft` (`UI.ps1:89`). Buttons are added in the order Open CSV, New scan, Show folder, Copy path, Cancel, Start, Close, Help (`UI.ps1:103-106`). A headless check confirmed `FlowLayoutPanel` assigns tab order in add order even under `RightToLeft`. Tab therefore starts at the far-right Open CSV and moves left, opposite the visual left-to-right order Help, Close, Start, Cancel, Copy path, Show folder, New scan, Open CSV.
- The manual path dialog adds Cancel before Add location in a `RightToLeft` flow (`Setup.ps1:625-638`), so Tab reaches Cancel before the primary Add location. The drive picker adds Cancel, Add selected, Refresh list (`Setup.ps1:708-722`), so Tab reaches Cancel first and Refresh list last, again opposite the visual order.
- The drive picker sets no `AcceptButton` and no `CancelButton` (`Setup.ps1:654-722`). A headless `ProcessDialogKey(Escape)` check returned `handled=False` when a form has a Cancel-result button but no `Form.CancelButton`. The drive picker therefore likely does not close on Escape, even though its Cancel button has `DialogResult=Cancel`. The manual path dialog and Help dialog do set `CancelButton` (`Setup.ps1:641`, `Common.ps1:324`).
- The drive picker's `Add selected` is a normal button with a click handler, not a form default (`Setup.ps1:718-719, 760-776`). Enter from the list does not add. The user must Tab to the button. The drive picker buttons have no mnemonics (`Cancel`, `Add selected`, `Refresh list`). The manual path dialog buttons also lack mnemonics (`Cancel`, `Add location`).
- The main form also sets no `AcceptButton`; `DESIGN.md:212` expects Start to be the setup accept action. Enter in the locations list or another setup control does not start the scan.

**Why it matters:** Keyboard and screen reader users hear controls in a different order than sighted users see them, and the first stop in a modal dialog is Cancel instead of the primary action. Missing `AcceptButton` and `CancelButton` makes the drive picker slower and less predictable; Escape may not work at all. This is not a hard trap, but it is a repeated friction point in the most common add-location flow.

**Recommendation:**
- Set explicit `TabIndex` values on the action buttons so tab order follows the visual left-to-right order, regardless of `FlowDirection`. For modal dialogs, set `AcceptButton` and `CancelButton`, and make the primary action the first or second tab stop, not after Cancel.
- Set `$dialog.AcceptButton = $addSelectedButton` and `$dialog.CancelButton = $cancelButton` in the drive picker. Add mnemonics (`&Add selected`, `&Refresh list`, `&Cancel`, `&Add location`) and verify Alt+key, Enter, Space, and Escape.
- Add a keyboard test for the footer, manual path dialog, and drive picker: tab order matches visual order, Enter triggers the primary action, Escape cancels the dialog, and no control is skipped.

**Effort:** S. **Risk:** Low.

### 9. High: The flat primary button does not show a visible focus indicator in the available evidence

**Severity:** High

**Evidence:**
- `New-DupliViewButton` gives primary buttons `FlatStyle=Flat`, `FlatAppearance.BorderSize=0`, `BackColor=Highlight`, and `ForeColor=HighlightText` (`Common.ps1:111-130`). There is no custom focus paint, no focus border, and no `FlatAppearance.BorderColor` change.
- `DESIGN.md:185` explicitly calls for a fallback to a standard button in high contrast. The implementation has no `SystemInformation.HighContrast` branch. `DESIGN.md:187` says the native focus rectangle must not be removed; the flat, zero-border style may effectively remove it.
- `09-help-dialog.png` documents that Close is the initial focus (`TEST_REPORT.md:75`; `Common.ps1:323-325` sets `ActiveControl=Close`). At native resolution, the Close button is a flat blue rectangle with no visible dotted or contrasting focus outline. The crop shows no focus indicator.
- By contrast, the native Add drives button in `01-setup-empty.png` and the native Cancel scan button in `05-running-progress.png` show a clear dark focus outline. The inconsistency is visible in the screenshots.
- The same primary style is used for Start scan, Open CSV, Add location, and Close. No screenshot shows any of them with a clearly visible focus cue, so the problem may affect every primary action.
- Caveat: a screenshot can lose focus or capture a hover state. This is strong evidence but not proof that WinForms never draws a focus rectangle around the flat button. It must be confirmed interactively.

**Why it matters:** WCAG 2.4.7 Focus Visible requires a visible keyboard focus indicator. If the main action buttons do not show one, keyboard users cannot tell where they are, especially on a screen with several similar blue buttons. Screen reader users with low vision and keyboard-only users are the most affected. High contrast may or may not restore the cue; that is unverified.

**Recommendation:**
- Confirm interactively: launch the packaged app, focus each primary button with Tab, and capture at 100% and 150% in the default and a high-contrast theme. If no cue is visible, fix it.
- Prefer a standard `Button` with `FlatStyle=System` and `UseVisualStyleBackColor=true` for primary actions. Use bold text or a larger size, not color alone, to convey primacy. If the flat look must stay, add an explicit high-contrast focus rectangle in a small custom `Button` subclass, or set a visible `FlatAppearance.BorderSize=1` and `BorderColor=ControlText` when focused and keep a dark inner outline. Do not rely on the default focus rectangle with a zero border.
- Keep the disabled state clearly disabled. The current gray-on-gray is fine, but check contrast. Ensure the focus cue is distinct from hover and pressed.
- Add a visual regression check or at least a screenshot for each primary button focused, in default and high contrast.

**Effort:** S-M. **Risk:** Medium. A custom focus paint is small but must respect high contrast and DPI. A standard button is safer but changes the visual design.

### 10. Medium: No `EnableVisualStyles`, so the app uses classic chrome and themed-control behavior is inactive

**Severity:** Medium

**Evidence:**
- Neither `DupliView.ps1` nor any UI module calls `[System.Windows.Forms.Application]::EnableVisualStyles()` or `SetCompatibleTextRenderingDefault`. See `DupliView.ps1:1-99` and a grep across `src`.
- The screenshots show classic 3D tabs, group boxes, scrollbars, and buttons: `01`, `02`, `03`, `06`, `07`, `08`, `10`, and `11`. `UseVisualStyleBackColor=$true` on buttons and tab pages (`Common.ps1:108`, `Results.ps1:118, 334, 415`) has no effect without visual styles.
- A control-level check in Windows PowerShell 5.1 reported `Application.RenderWithVisualStyles` false before app initialization. Whether calling `EnableVisualStyles` in the PowerShell host reliably themes the controls needs a runtime test. The absence of the call and the screenshots are the direct evidence.
- The classic look is primarily a visual-design issue (see `VISUAL_DESIGN_REVIEW.md` Finding 1). The accessibility relevance is that themed controls have different focus, hover, disabled, and high-contrast rendering than classic 3D controls. The custom flat primary buttons do not participate in either theme consistently.

**Why it matters:** The dated chrome weakens trust for a non-programmer audience, but the accessibility risk is the inconsistency. Some controls use native themed or classic cues, the primary actions use a custom flat style, and high contrast may expose different borders and focus states. Users who rely on system theme cues get a mixed experience.

**Recommendation:** Add `EnableVisualStyles()` and `SetCompatibleTextRenderingDefault($false)` at the very start of `DupliView.ps1`, before any form or control is created, if the PowerShell 5.1 host supports it. Recapture all screenshots and test 100/125/150/200% DPI, high contrast, Narrator, and the flat primary focus cue. If the host does not honor it reliably, keep native controls and do not attempt a custom skin. Focus on the explicit focus cue and high-contrast fixes in Finding 9. Treat this as a small, tested spike, not a rewrite.

**Effort:** S. **Risk:** Medium. Enabling visual styles can change every control's metrics and colors; it needs a full layout and screenshot regression pass.

### 11. Medium: Setup and drive-picker ListViews are unlabeled, and the drive picker's selection and dialog keys are weak

**Severity:** Medium

**Evidence:**
- The setup locations `ListView` (`Setup.ps1:85-107`) has no `AccessibleName` or `AccessibleDescription`. A headless check showed `ListView.AccessibilityObject.Name` is blank when no name is set. The drive-picker `ListView` (`Setup.ps1:690-702`) is also unlabeled. By contrast, the results paths list has both a name and a description (`Results.ps1:300-301`).
- `DESIGN.md:209` requires every interactive control to have a visible text label and an accessible name. Both ListViews are interactive and neither has a name.
- The drive picker uses native checkboxes in a details list. The checkbox glyph is roughly 13-16 px at 96 DPI. Clicking the row text selects the row but does not toggle the checkbox. Keyboard users can focus the list and press Space to toggle the focused item, but the row-click behavior and the small target increase motor and touch difficulty.
- `Add selected` is not the form's `AcceptButton`, and the drive picker has no `CancelButton` (Finding 8). The empty-selection message `Select at least one drive.` is a muted label below the list (`Setup.ps1:704-706, 768-771`). It is not announced and is not associated with the list or button.
- The `Not checked` status for network drives is not explained in the dialog. The help text says only checked drives are added and that scanning does not start from the dialog (`Setup.ps1:686`). A user may not know that `Not checked` means the drive was deliberately not contacted, or that adding it will check it.
- The results path list is properly labeled and has a description. Keep that pattern.

**Why it matters:** A screen reader entering the setup list hears an unlabeled list. The user must infer the purpose from the heading and columns. In the drive picker, the primary selection control is small, the row does not toggle, and Enter or Escape may not work, so keyboard and motor-impaired users do extra work. The unannounced empty-selection message repeats the feedback problem from Finding 6 in a modal dialog.

**Recommendation:**
- Set `AccessibleName` and `AccessibleDescription` on both ListViews. For example: `Selected scan locations` and `Select a location to remove; use Add drives, Add folders, or Enter path to add.`; `Available drives` and `Check the drives to include, then choose Add selected. Network drives show Not checked until you add them.`
- Set `AcceptButton` and `CancelButton`, add mnemonics, and make the primary button reachable before Cancel (Finding 8).
- Make the full row toggle the checkbox, or provide a larger checkbox target. If you owner-draw the checkbox, verify high contrast and DPI. At minimum, handle Space and double-click and keep the native check behavior.
- Make the empty-selection message a persistent alert with `AccessibleRole=Alert` and `LiveSetting=Assertive`, and associate it with the list. Explain `Not checked` in the help text or a status tooltip.
- Add keyboard and touch tests: Space toggles, Enter adds, Escape cancels, tab order is visual, and the target is usable at 150% and 200%.

**Effort:** M. **Risk:** Medium. Row-click checkbox toggling can double-fire; test carefully.

### 12. Medium: Dialog sizes and inner control metrics do not scale at high DPI

**Severity:** Medium

**Evidence:**
- The Help dialog is a fixed 700x520 `FixedDialog` with no `AutoScaleMode` or `AutoScaleDimensions` (`Common.ps1:247-257`). The manual path dialog is a fixed 580x190 `FixedDialog` with no autoscale (`Setup.ps1:590-598`). The drive picker is 700x430 with a 620x360 minimum, no autoscale (`Setup.ps1:659-668`). A headless check showed the default `Form.AutoScaleMode=Inherit` and `AutoScaleDimensions=0,0`; no design-time scaling is configured.
- The manual path dialog uses an absolute 30 px path row (`Setup.ps1:600-608`). The Help dialog uses a fixed client size and an AutoSize header and button row. The drive picker uses fixed client and minimum sizes. At 150-200%, the font grows but these fixed dimensions do not, so labels, text boxes, and buttons can clip or crowd.
- `ListView` column widths are explicit pixels and do not scale when the ListView is scaled. A headless `ListView.Scale(1.5)` check left the columns unchanged. Setup: 560/135/120 (`Setup.ps1:94-96`). Paths: 300/90 (`Results.ps1:302-303`). Drive picker: 70/230/150/140 (`Setup.ps1:698-701`). The resize handlers only adjust column 0 (`Setup.ps1:97-106`, `Results.ps1:304-311`), so Type, Status, and Modified stay fixed and clip more as text grows.
- `DataGridView` header and row heights are fixed: `ColumnHeadersHeight=30`, `RowTemplate.Height=28` for groups, 28 for locations, and 26 for coverage, with `ColumnHeadersHeightSizeMode=DisableResizing` (`Results.ps1:229-231, 385-387, 445-447`). A headless `DataGridView.Scale(1.5)` check left the header and row heights unchanged. At 150-200%, text grows but the row and header heights do not, and the user cannot drag the header taller.

**Why it matters:** DPI scaling is not just the main window. The dialogs and grids are where dense text and long paths live. A user at 150% may see clipped Type, Status, or Modified columns, clipped headers, or overlapping dialog content. Because the header height is locked, the user cannot fix it. The manual path dialog is small and the most likely to clip at 200%.

**Recommendation:**
- Set `AutoScaleMode=Dpi` and `AutoScaleDimensions=96,96` on every Form, or use `AutoScaleMode=Font` if the target's text-size setting matters more than DPI. Test both. Replace absolute dialog row heights with AutoSize and Percent rows, and let the dialog size grow with content where possible.
- Scale all ListView columns in a `Scale` or DPI-change handler, or compute them as percentages of the client width, not just column 0. Use `AutoResizeColumn` with a maximum for Path and Location, and keep a minimum for Modified and Status.
- For DataGridView, allow header resizing or set `ColumnHeadersHeightSizeMode=AutoSize`. Let row heights auto-size to the font with `AutoSizeRowsMode=AllCells` or a DPI-scaled `RowTemplate.Height`. Test at 125/150/200% and verify no vertical clipping.
- Capture Help, manual path, drive picker, and results at each DPI. The current screenshots are 96 DPI only (`TEST_REPORT.md:106`).

**Effort:** M. **Risk:** Medium. ListView column auto-sizing can jitter; test with long and short values.

### 13. Medium: Truncation and long-path handling hide information

**Severity:** Medium

**Evidence:**
- The paths list `Modified` column is fixed at 90 px (`Results.ps1:302-303`). `06-results.png` and `10-results-minimum-size.png` show the timestamp clipped, for example `12/12/2026 9...`. The resize handler only grows Path (`Results.ps1:304-311`), so Modified stays clipped unless the user drags the header separator. At 150% it is worse (Finding 12).
- The advanced summary is a single-line `Label` (`Setup.ps1:216`) whose text can become long for a custom configuration (`Get-DupliViewAdvancedSummary`, `UI.State.ps1:125-161`, joins includes and excludes, skip-empty, minimum size, and error-CSV text). It is in a wrapping `FlowLayoutPanel`, but the label itself does not wrap. A long summary can overflow the card or force an awkward wrap.
- The running `Current location` label is a single-line, non-wrapping label (`Running.ps1:141-143`). A long UNC path or deep folder can widen the counts layout or clip. There is no ellipsis, tooltip, or wrap.
- Coverage cell values and `What it means` details are clipped in `08-results-coverage.png`. For example, the request-location list ends with `Former S...`. `DataGridView` cells do not wrap by default, and the grid has no detail pane. A visual keyboard user cannot see the full value. A screen reader can read the cell value, but a low-vision user cannot.
- The technical log is `WordWrap=false`, `ScrollBars=Vertical` only, and Consolas 8.5 (`Running.ps1:167-174`). Long log lines have no horizontal scrollbar. The caret can scroll, but a visual keyboard user may not discover it.
- The footer status label is `AutoEllipsis=true` (`UI.ps1:81`), so it truncates at narrow widths. A Label tooltip may show the full text on hover, but keyboard-only users cannot hover. The screen reader reads the full Text, so this is mainly a low-vision issue.

**Why it matters:** Full paths and timestamps are the evidence users need to decide which duplicate to review. Truncation is not cosmetic here. It can hide the folder name, server share, or modification date that distinguishes two copies. At high DPI and minimum size, the problem compounds. A screen reader user can often read the full cell, but a keyboard-only low-vision user cannot.

**Recommendation:**
- Make Modified auto-size or drop it if user research shows it is unused. The UX review already questions its value. At minimum, add a tooltip and a full-value detail pane.
- Wrap the advanced summary and current location with `-Wrap` and a maximum width, or use `AutoEllipsis` plus a keyboard-accessible tooltip or description.
- For coverage, show the selected row's full values in a read-only text box below the grid, or enable cell wrapping with auto-sized rows. Add an `AccessibleDescription` that states the grid is read-only and values can be read in full with a screen reader.
- Add a horizontal scrollbar to the technical log, or wrap long lines. Increase the font from 8.5 pt if space allows.
- Test with a long UNC path, a deep folder, a long file name, and a 150% DPI setting. Verify the full value is reachable by keyboard and screen reader.

**Effort:** M. **Risk:** Low.

### 14. Medium: Results metrics and master-detail labels are not associated for screen readers

**Severity:** Medium

**Evidence:**
- Each metric panel adds the value label first in row 0, the name label second in row 1, and the definition third in row 2 (`Results.ps1:85-105`). The value labels have no `AccessibleName`; their text is only the number (`1,203`, `1,204`, `14.4 MiB`, `2,409`). In browse order, a screen reader encounters the number before the name. The `metricsPanel` is a plain `TableLayoutPanel` with four nested panels, not a table with row and column headers. The name, value, and definition association is visual only.
- The results heading and subtitle are static labels. The tab control's `AccessibleName` is only `Scan results` (`Results.ps1:112`). A focus-mode user who lands on the tabs gets no summary. The metrics are not focusable, so a keyboard user cannot Tab to them. They are only reachable in browse mode.
- `DESIGN.md:219` expects Narrator to read state headings, metrics, and warnings. The current structure gives focus to a generic `Scan results` tab and leaves the metrics as non-focusable static labels.
- The detail title `Group001: Budget 2025.xlsx` is a static label (`Results.ps1:273-276`). The paths list's `AccessibleName` is the generic `Matching paths in the selected group` (`Results.ps1:300`). When the selected group changes, the list name does not include the new group. A screen reader user may not know which group the paths belong to. The `selectedPathTextBox` has `AccessibleName='Selected path'`, which is good, but the path list lacks group context.
- The grids have useful names and descriptions. The gap is the summary and the master-detail relationship.

**Why it matters:** A screen reader user can read the individual labels in browse mode, but the value-before-name order makes the headline numbers ambiguous, and focus-mode users can miss the summary entirely. The master-detail pane is the core results interaction. If the list name does not change with the group, the user cannot be sure the paths match the selected row. This is a WCAG 1.3.1 Info and Relationships issue.

**Recommendation:**
- Set `AccessibleName` on each metric value label to a complete phrase, for example: `Duplicate groups: 1,203. Groups with two or more files that have identical contents.` Update it in `Set-DupliViewResultsData`. This preserves the visual value-first layout and gives screen readers context.
- Put a concise outcome summary in `Tabs.AccessibleDescription` and update it per result (Finding 7). Consider an `AccessibleRole=Grouping` with `AccessibleName='Scan summary'` around the metrics.
- Update the paths list `AccessibleName` or `AccessibleDescription` to include the current group title when the selection changes, for example: `Matching paths in Group001, Budget 2025.xlsx`. Keep the "does not choose which copy to keep" description.
- Add a test that after `Set-DupliViewResultsData`, each metric value has a non-empty `AccessibleName` containing its name, and the paths list name contains the current group title.

**Effort:** S. **Risk:** Low.

### 15. Medium: The disabled Start reason is not reachable or associated

**Severity:** Medium

**Evidence:**
- `Update-DupliViewShellStartState` disables Start (`UI.ps1:774-775`) and writes the first validation error to a static label (`UI.ps1:781-783`) and the footer status. Disabled controls are skipped by Tab, and the validation label is not focusable. A keyboard or screen reader user tabbing through setup will not encounter the reason.
- The footer says `Start is disabled. Fix the highlighted problem, then try again.` (`UI.ps1:783`), but no row or control is highlighted. The validation label is in the locations card even when the problem is the report folder. The Start button has no `AccessibleDescription` explaining the disabled state.
- `Start-DupliViewShellScan` does move focus to Add drives, the locations list, or Browse when Start is invoked while invalid (`UI.ps1:829-843`), which is a good fallback. But if the user never invokes Start because it is disabled, they never get that focus move or message.

**Why it matters:** A screen reader user can be stuck on setup with a disabled Start button and no spoken reason. A keyboard-only user may not see the small validation label in the locations card. The `highlighted` instruction is inaccurate, which adds confusion.

**Recommendation:** Set `StartScanButton.AccessibleDescription` to the current validation error and update it whenever the state changes. Put the reason next to the Start button or in a single status region that is always visible. Set the message label's `AccessibleRole=Alert` and `LiveSetting`, and move focus to the invalid control when Start is invoked. Reword `highlighted` to match reality, or actually highlight and select the offending row. Add a test that reads `StartScanButton.AccessibleDescription` for each invalid state.

**Effort:** S. **Risk:** Low.

### 16. Low: The By location drill action is before the grid, and minor dialog focus details remain

**Severity:** Low

**Evidence:**
- In the By location tab, `Show matching groups` is created before the location grid (`Results.ps1:347-392`), so it is earlier in the tab order and above the data. A keyboard user must select a row in the grid, then Shift+Tab back to the button after the `StandardTab` fix to drill. The grid has no double-click or Enter handler for the drill. This is the keyboard counterpart of the UX review's drill-down finding.
- The manual path dialog buttons lack mnemonics (`Cancel`, `Add location`, `Setup.ps1:632-638`). The drive picker has the larger issues in Finding 11.
- The help dialog's initial focus on Close and the help text's `TabIndex` work as intended. Close is the only action.
- The path actions panel is `LeftToRight` (`Results.ps1:316`), so Copy paths and Show folder tab order matches visual order. Keep that pattern.
- The `SplitContainer` has `TabStop=True` but `CanFocus=False` in a headless check, so it does not add a dead tab stop. No action is needed.

**Why it matters:** These are friction points rather than blockers. The drill action placement makes the main By location action harder for keyboard users, and the missing mnemonics in the manual path dialog slow repeated use. The rest of the dialog keyboard behavior is acceptable.

**Recommendation:** Move `Show matching groups` after the grid or add an Enter and double-click handler on the location grid. Add mnemonics to the manual path dialog buttons. Keep the help dialog and the LeftToRight path actions as they are.

**Effort:** S. **Risk:** Low.

### 17. Medium: Error messages can be raw exception text and do not say what to do next

**Severity:** Medium

**Evidence:**
- `Add-DupliViewShellSetupLocation` formats the raw exception into the validation label: `That location could not be added: {0}` with `$_.Exception.Message` (`UI.ps1:813-818`).
- `Show-DupliViewShellFailedResults` uses the worker message as the banner text without mapping it: `$bannerText = if ([string]::IsNullOrWhiteSpace($Message)) { 'DupliView could not finish the scan.' } else { $Message }` (`UI.ps1:1033`). A PowerShell or .NET exception can become the only explanation.
- `Show-DupliViewShellActionError` adds context for some actions, such as `The report folder could not be chosen: ...`, but still appends the raw exception (`UI.ps1:242-265, 268-277, 325-332, 334-346, 348-360, 362-375`). Other action errors pass `$_.Exception.Message` directly (`UI.ps1:344, 358`).
- The results banner is a static label before the tabs. It is not a live alert (Finding 7), and it has no "what to do next" line. The technical log is hidden behind Show technical details and is only on the running view, not the results view.
- Some core user-facing strings are plain, but a failure path can still surface a raw exception. The UI does not consistently distinguish "the path is unavailable" from "the scan crashed."

**Why it matters:** The target user is not a programmer. A message such as `Exception calling ...` does not tell them whether to reconnect a drive, choose another report folder, or ask for help. A screen reader user hears the same technical text without the visual context of the banner, and a long message also clips. Error clarity is part of accessibility: WCAG 3.3.1 Error Identification and 3.3.3 Error Suggestion.

**Recommendation:** Map known failures to plain language with a next step. For example: `The folder could not be added because Windows could not reach it. Check that the drive is connected, then try again.` and `The report could not be saved. Choose another report folder or check that you can write to this one.` Keep the raw exception in a copyable Technical details area or log, not as the primary banner. Add an Open help or Copy error details action. Make the banner an assertive live region. Test access denied, a disconnected drive, a read-only export folder, a report-write failure, and a worker crash.

**Effort:** S-M. **Risk:** Low.

## Prioritized plan

Ordered by impact per unit of risk. The first two groups remove blockers and should be done before broader layout work. The DPI and network work can run in parallel once the keyboard and feedback changes are in.

### 1. Remove keyboard blockers (Findings 2, 3, 5, 8, 11, 16)

- Set `StandardTab=true` on the three results grids.
- Remove `Form.CancelButton` from the main window and handle Escape contextually.
- Rename the report and detail actions, then assign and test a unique mnemonic table per state.
- Set explicit `TabIndex` on footer and dialog action buttons; set `AcceptButton` and `CancelButton` in the drive picker; add dialog mnemonics.
- Add `AccessibleName` and `AccessibleDescription` to the setup and drive-picker ListViews.
- Move the By location drill action after the grid or add an Enter handler.

**Exit criteria:** A keyboard-only user can complete setup, start a scan, wait, review results, switch tabs, filter, copy a path, and close without a mouse, without a trap, without an unintended close, and without an ambiguous Alt key. Enter and Escape behave consistently in the drive picker. A new Pester test asserts `StandardTab` and mnemonic uniqueness.

### 2. Make feedback persistent and announced (Findings 6, 7, 14, 15, 17)

- Replace the fixed validation and overlap labels with persistent, wrapping, auto-sizing message areas.
- Stop clearing user-triggered messages in `Update-DupliViewShellStartState`; keep them until the next successful action.
- Mark and select the offending location; move export errors next to the report folder; fix the `highlighted` copy.
- Set `AccessibleRole=Alert`, `LiveSetting`, and `AccessibleName` on the message labels; set `StartScanButton.AccessibleDescription` to the current reason.
- Set metric value `AccessibleName` values; update the paths list name with the group title; put the outcome summary in `Tabs.AccessibleDescription`.
- Map raw exceptions to plain-language errors with a next step, and keep the technical detail in a copyable secondary area.

**Exit criteria:** Narrator announces a duplicate add, an invalid Start reason, scan completion with and without warnings, cancellation, copy success, and filter counts. No message clips at 980x720 or with a 150-character UNC path. The metric values are read with their names.

### 3. Fix DPI, minimum size, and results reflow (Findings 1, 12, 13)

- Clamp the initial window to the current working area; reduce or remove the scaled `MinimumSize`; allow a smaller window.
- Make the results view scrollable or responsive; keep the footer actions reachable.
- Add `AutoScaleMode` to Help, manual path, and drive picker dialogs; replace absolute rows with AutoSize and Percent rows.
- Scale all ListView columns; allow DataGridView header resizing or auto-size row and header heights.
- Wrap the advanced summary and current location; expose full coverage and log values; fix or drop the Modified column.

**Exit criteria:** At 100%, 125%, 150%, and 200% on 1366x768 and 1920x1080, the window is fully reachable, the footer actions are visible, the results path list and grids are usable, and no header or timestamp is clipped beyond a deliberate tooltip or detail view. Screenshots exist for each combination.

### 4. Make network validation non-blocking (Finding 4)

- Run availability and export-folder checks in a background runspace with a short timeout.
- Add a `Checking` status, wait cursor, cancel/remove path, and a clear `Could not check` state.
- Do not let an inconclusive network check freeze setup or block Start without explanation.

**Exit criteria:** Adding, checking, and starting with a disconnected mapped drive and an offline UNC path leaves the window responsive, with visible and announced status. The drive picker still does not enumerate network drives. Tests cover timeout, cancellation, repeated add, and window close during a check.

### 5. Fix focus visibility and test visual styles (Findings 9, 10)

- Confirm the primary button focus cue interactively in default and high contrast.
- Use a standard button or an explicit high-contrast focus border on the flat primary style.
- Try `EnableVisualStyles` and `SetCompatibleTextRenderingDefault` as a small spike; recapture screenshots and re-test layout, focus, high contrast, and Narrator.
- Do not build a custom skin.

**Exit criteria:** Every primary button has a visible focus cue at 100% and 150% in default and at least two high-contrast themes. The visual styles spike either passes the full regression or is reverted with the classic chrome documented as a known visual limitation.

### 6. Verify with assistive technology and target hardware (all findings)

- Run a scripted Narrator walkthrough in focus and browse modes: setup, add a duplicate, invalid Start, scan, cancel, results, tabs, filter, copy, open report, close.
- Run Windows high contrast (at least two themes), 100/125/150/200% DPI, and a 1366x768 or 1920x1080 target.
- Test a real disconnected mapped drive, a slow UNC path, and a keyboard-only session.
- Test touch if the office uses it, especially the 13-16 px drive checkboxes and 32 px buttons.
- Record the results in `TEST_REPORT.md` and update the known-gaps list. Do not call the UI accessible until this pass is complete.

**Exit criteria:** A signed checklist with evidence for each item, plus a short list of remaining known limitations. User testing with the target secretary or program assistant is still recommended for the workflow, not just the mechanics.

### 7. Low-cost polish (Findings 13, 16)

- Wrap long text, add full-value detail views, add manual path mnemonics, and move the By location drill action after the grid.
- Revisit the Modified column with user evidence: fix it or remove it.

## What not to change

- **Native controls and system colors.** Keep the native Button, TextBox, ComboBox, ListView, DataGridView, TabControl, ProgressBar, and `SystemColors` palette. Do not replace essential controls with custom-drawn cards, progress bars, or icons.
- **The report-only guarantee and its repetition.** Keep the badge, footer, privacy line, and Help. They are doing real work for a cautious user.
- **The three-state flow and one primary action per state.** Setup, running, and results are the right model. Do not add a wizard, a permanent sidebar, or a second Start button.
- **Honest progress.** Keep the real phases, observed counts, elapsed time, `Not calculated yet`, and the absence of a fake ETA or percentage.
- **Cancel and close confirmation while running.** Keep the in-window Cancel scan, the `Cancelling...` state, and the close confirmation. Do not make Escape cancel a running scan.
- **The results master-detail and first-group selection.** Auto-selecting the first group and showing its paths immediately is good. Keep it.
- **The accessible names and descriptions already present.** Keep the names on the grids, tabs, path list, search, filters, progress bar, and inputs. Extend them rather than removing them.
- **The full-path preview and tooltips.** Keep the read-only selected-path text box, the full report path, and the list tooltips. They are the safety net for truncation.
- **The virtualized, read-only grids.** Keep `VirtualMode`, `ReadOnly`, and full-row selection. Do not replace them with a custom canvas.
- **The coverage categories and the unknown-not-zero rule.** Preserve the separation of intentional exclusions, access errors, and unknown inaccessible sizes.
- **The explicit output actions and the Explorer boundary.** Keep Open CSV, the report-folder reveal, the report-path copy, the group-path copy, and the selected-path folder reveal. Do not add delete, move, rename, or overwrite actions.
- **The compact results mode.** Keep the short-height behavior that hides detail metadata and keeps the path actions.
- **The privacy reminder and the no-telemetry, no-internet, no-admin posture.**
- **The candid documentation.** Keep the known-gaps list and update it with runtime evidence.

## Open questions

1. **How does Narrator actually navigate this app?** Does it read the `AccessibleDescription` on the grids, tabs, and path list? Does it announce a changed `AccessibleName` or `LiveSetting` label? Does it enter table mode for the DataGridView and list mode for the ListView? This needs a recorded Narrator session.
2. **Is the primary button focus cue visible at runtime?** The Help screenshot suggests not, but a screenshot can lose focus or capture hover. Test each primary button with Tab in default and high contrast, at 100% and 150%.
3. **How does Windows high contrast treat the flat primary buttons, the InfoBanner, GrayText, and the custom focus rectangle?** The system-color choice is promising, but the flat style and fixed `Highlight`/`HighlightText` pair need direct checks in at least two HC themes.
4. **What happens at 125%, 150%, and 200% on the target laptops?** The arithmetic says the minimum window cannot fit at 150% on 1920x1080 or at 125% on 1366x768. Does Windows clamp or position the form differently? Does `EnableVisualStyles` work in the PowerShell 5.1 host? Does mixed-DPI monitor movement break the layout? These need target hardware.
5. **Does the app respond to the Windows text-size setting?** `AutoScaleMode=Dpi` may not follow text-only scaling. Test the Windows accessibility text-size slider at 125% and 150%.
6. **How long does a real disconnected share block?** The source proves it is synchronous; it does not prove the duration. Measure a disconnected mapped drive and an offline UNC path. Decide whether a background check with a timeout is sufficient or whether Start should also warn.
7. **Can a Narrator user complete the workflow today?** The mechanisms suggest partial access, but no user has tried setup, scan, results, and copy with a screen reader. This is the most important unknown.
8. **Do office users use touch, and are 13-16 px checkboxes and 32 px buttons acceptable?** WCAG 2.5.8 Target Size is a web criterion, but the principle applies. Observe or ask about touch and motor needs.
9. **Is the Modified timestamp needed?** If users never use it, drop the column instead of fixing it. If they do, provide a full-value view.
10. **Does the launcher console interfere with screen readers or focus?** The UX review covers the visual console. Test whether the console steals focus, is announced, or can be hidden without losing error output.
11. **Does `Control.LiveSetting` raise a UIA event in this host?** The property exists in .NET Framework 4.8, but the actual announcement depends on the control, the host, and Narrator. Verify before relying on it; have a UIA notification fallback.
12. **Is the old `FolderBrowserDialog` acceptable?** Its accessibility and tree behavior were not tested. If the office uses keyboard-only navigation, compare it with the modern IFileDialog folder picker.

## Confidence

**Verified by direct source inspection:** the form and dialog sizes, `AutoScaleMode`, `MinimumSize`, `AutoScroll` settings, footer `FlowDirection`, access-key strings, button labels, `Form.CancelButton`, `FormClosing` logic, fixed validation and banner heights, synchronous `Test-Path` calls, `VirtualMode` and `ReadOnly` settings, missing `StandardTab`, missing ListView accessible names, missing `EnableVisualStyles`, missing live-region calls, fixed ListView columns, and fixed DataGridView header and row heights. The duplicate-location message clearing was reproduced with a mock shell.

**Verified by headless WinForms control checks, not by running the app:** the default `Form.AutoScaleMode` and `AutoScaleDimensions`; `Form.Scale` scaling `MinimumSize` and `ClientSize`; `FlowLayoutPanel` tab order under `RightToLeft`; `DataGridView.StandardTab` defaulting to false; Button `AccessibleObject.Name` stripping the ampersand; ListView `AccessibilityObject.Name` being blank without a name; ListView columns and DataGridView heights not scaling; `ProcessDialogKey(Escape)` not handled without `Form.CancelButton`; ProgressBar `CanFocus=False`; and the existence of `Control.LiveSetting`.

**Verified by screenshot inspection:** classic WinForms chrome, the visible focus outline on Add drives and Cancel scan, the absence of a visible focus indicator on the Help Close button that the test report says was focused, the clipped Modified timestamp, the three-row path list at minimum size, the advanced settings below the fold, and the clipped coverage cells.

**Professional judgment, not runtime evidence:** the severity ratings, the user-impact claims, the high-contrast risk, the expected Narrator experience, the recommended mnemonic table, and the effort and risk estimates. The findings are based on the mechanisms above, but the lived experience of the target secretary or program assistant was not observed.

**Not verified:** Narrator, high contrast, DPI, touch, real network shares, target hardware, user testing, the packaged app after any fix, the modern folder picker, and whether `EnableVisualStyles` or `Control.LiveSetting` produces the expected behavior in this host. No claim of WCAG conformance or runtime accessibility is made.

**Overall confidence:** high that the described mechanisms and gaps exist in the source and screenshots; medium on the real-world severity and priority; low on the exact Narrator verbosity and high-contrast outcome until the runtime pass is done.
