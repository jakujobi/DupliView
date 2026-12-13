# Design research review: making DupliView feel current on Windows 11

Date: 2026-12-13

Scope: read-only review of the DupliView UI screenshots and source, plus current Microsoft and W3C design guidance. No application code, tests, or screenshots were changed.

Method: inspected the six product screenshots, the cycle-2 screenshots, `REVIEW_BRIEF.md`, `PRODUCT.md`, `DESIGN.md`, `DESIGN_REVIEW.md`, `BACKLOG_STATUS.md`, and the WinForms construction code in `src/DupliView.UI*.ps1`; read the primary sources linked under References. No office user was observed. Findings below separate measured facts from professional judgment.

## Executive summary

DupliView's redesign has the right structure. Setup, progress, and results are separated; results use a master-detail layout; coverage and the report-only promise are present; native controls and system colors preserve Windows behavior. The remaining problem is not the information architecture. It is the visual and command layer, which still reads as an older Windows utility in six specific ways:

1. Cards are etched `GroupBox` outlines on the same gray as the page, so sections do not read as surfaces.
2. The product name and the report-only promise are repeated in the title bar, a 20pt wordmark, a tagline, a 300x28 boxed badge, the intro, the help text, and the footer.
3. Five location buttons and six footer buttons compete with the one action that matters on each screen.
4. Body text is 9pt (12px) almost everywhere, with bold headings rather than the Windows semibold hierarchy.
5. The results table exposes an internal identifier (`Group001`) and an internal metric (`Group weight`), draws both vertical and horizontal gridlines, and truncates the Modified column.
6. The running screen is a dashboard with eight metrics and repeated "Not calculated yet" values, which looks broken before the first numbers arrive.

There is also a functional release risk that outranks the visual work. The main form fixes `ClientSize` at 1120x760 and `MinimumSize` at 980x720, with no working-area clamp. The main screenshot is 1136x799 including chrome. A 1366x768 laptop at 100% has roughly 720 to 728px of work-area height; at 125% it has roughly 582 effective pixels of work-area height; a 1920x1080 display at 150% has roughly 688. At 125%, the form and its minimum may also scale further, which makes the mismatch worse. The window can open partly offscreen or cannot be made small enough for the display. That must be fixed before calling the UI finished.

The highest-value direction is not Mica, rounded cards, or a dark theme. It is: one page title, one primary action, surfaces instead of outlines, 14px body text, fewer commands, human table labels, one honest progress line, and explicit empty states. Those changes are achievable in WinForms without a rewrite and would move the product further than any decorative effect.

Top six moves, in order:

| Order | Move | Why |
| --- | --- | --- |
| 1 | Fit the window to the real work area and scaling | Functional blocker on common office laptops |
| 2 | Cut repeated header chrome and establish a 14px/20px type hierarchy | Recovers vertical space and makes the page calm |
| 3 | Replace GroupBox outlines with one coherent surface treatment | Removes the strongest "old utility" cue |
| 4 | Reduce each screen to one primary action plus overflow | Makes the next step obvious to a non-programmer |
| 5 | Clean the results table and add empty states | Makes the core output trustworthy and scannable |
| 6 | Replace the running dashboard with one status line and a Details expander | Truthful, calm progress instead of a wall of zeros |

## What "modern" means for a Windows 11 utility

Microsoft's Windows 11 principles are Effortless, Calm, Personal, Familiar, and Complete + Coherent. The same page describes the signature experiences as color, elevation and layering, iconography, materials, shapes and geometry, typography, and motion. For a portable WinForms utility used occasionally by a non-programmer, those principles translate as follows.

**Effortless.** The next action is obvious and there is only one of it. Setup should not ask the user to decode five peer buttons. Results should not make the user hunt for the report. Progress should answer "is it working, what is it doing, can I stop it" in one glance.

**Calm.** Less chrome, fewer competing accents, quieter status, and no repeated warnings. A report-only promise is important, but it does not need to appear as a badge, an intro sentence, a help paragraph, and a footer line. One calm statement near the primary action is stronger.

**Personal.** The app follows Windows settings: system font, accent color, high-contrast theme, DPI scale, keyboard conventions. It does not impose a branded visual system that fights the operating system.

**Familiar.** Native title bar, native dialogs, native tabs, native grid behavior, access keys, Tab order, Enter and Escape conventions. Familiarity is a feature, not a compromise.

**Complete + Coherent.** Every screen uses the same type scale, spacing, button hierarchy, and surface treatment. A user should not have to relearn the visual language between setup, progress, and results.

The signature experiences map to WinForms only partly:

- Color: use the system accent only for the primary action and selection. Do not use color as the only status signal.
- Elevation and layering: create hierarchy with surface color and 1px borders, not shadows. WinForms cannot draw Fluent elevation convincingly.
- Geometry: use 4px multiples for spacing, 32px control height, and native window rounding. Do not custom-round inner controls.
- Typography: use Segoe UI at 14px body, 12px metadata, and 20px page titles, with semibold headings. Do not use bold everywhere.
- Materials: Mica and Acrylic are not available to this app. Do not fake them with gradients or translucent panels.
- Motion: none is better than a bad imitation. Native focus and selection feedback are enough.

For DupliView, "modern" means a calm, legible, keyboard-friendly utility that fits the screen and tells the truth. It does not mean "looks like a WinUI gallery app." The latter is out of reach without a rewrite, and the attempt would break the native behavior the product depends on.

## Sourced principles with links

The table separates what the source says from what it implies for DupliView. Sources are linked; full references are at the end.

| Principle | Source | What the source says | Implication for DupliView |
| --- | --- | --- | --- |
| Windows 11 principles | [Windows 11 design principles](https://learn.microsoft.com/en-us/windows/apps/design/design-principles) | Effortless, Calm, Personal, Familiar, Complete + Coherent. Signature experiences include color, elevation, geometry, typography, materials, and motion. | Reduce chrome and competing commands; keep native Windows behavior; make hierarchy consistent across screens. |
| Type ramp | [Typography in Windows](https://learn.microsoft.com/en-us/windows/apps/design/style/typography) | Small 12/16, Text 14/20, Text semibold 14/20, Text 18/24, Display semibold 20/28. Minimum 14px semibold or 12px regular. Sentence case. Keep 50 to 60 characters per line. Bold and italic are not part of the ramp; use semibold. | Body should be 14px (10.5pt), metadata 12px (9pt), page title 20px (15pt) semibold. Cap reading text at about 560px. Stop using bold for headings. |
| Spacing | [Content layout and spacing](https://learn.microsoft.com/en-us/windows/apps/design/style/spacing) | 8px between buttons, 8px between control and header, 12px between control and label, 12px between content areas, 16px between surface and edge text. | Normalize the current 6, 10, 14, 18 values to 4, 8, 12, 16, 24. Use 8px between buttons, 12px inside groups, 16px card padding, 24px between major sections. |
| Multiples of four | [Screen sizes and breakpoints](https://learn.microsoft.com/en-us/windows/apps/design/layout/screen-sizes-and-breakpoints-for-responsive-design) | Sizes, margins, and positions should be multiples of 4 effective pixels so they land on whole pixels at 125%, 150%, 175%, and 200% scaling. | Spacing and control sizes should use the 4px grid. This also makes DPI scaling cleaner. |
| Geometry | [Geometry in Windows](https://learn.microsoft.com/en-us/windows/apps/design/signature-experiences/geometry) | 8px for top-level windows, flyouts, and dialogs; 4px for in-page controls; 0px where straight edges meet. Windows 11 rounds top-level app windows. | Keep the native window frame so Windows can round and shadow it. Do not custom-round DataGridView, buttons, or panels; accept native square inner controls. |
| Materials | [Materials in Windows](https://learn.microsoft.com/en-us/windows/apps/design/signature-experiences/materials) | Mica is an opaque material used as a base layer beneath interactive UI controls; Acrylic is only for transient, light-dismiss surfaces such as flyouts and context menus. | Do not fake Mica or Acrylic in WinForms. Use flat `SystemColors` surfaces and 1px borders. |
| Window rounding | [Apply rounded corners in desktop apps](https://learn.microsoft.com/en-us/windows/apps/desktop/modernize/ui/apply-rounded-corners) | Windows rounds most top-level windows automatically. Custom frames, empty non-client areas, per-pixel alpha, and window regions can prevent rounding. | Keep the standard frame. Do not set a custom `Region` or transparency key; doing so can break native rounding, shadows, and snapping. |
| Commanding | [Commanding basics](https://learn.microsoft.com/en-us/windows/apps/design/basics/commanding-basics) | Commands should be placed on the right surface; too many commands on the canvas overwhelm users; less frequent commands belong in menus or overflow. | Keep the one or two frequent actions on the page; move report folder, copy path, and help into contextual actions or a `More` menu. |
| Button quantity and text | [Buttons](https://learn.microsoft.com/en-us/windows/apps/design/controls/buttons) | Expose only one or two buttons at a time; use overflow for more. Use concise, specific, verb-first text. Minimum button width 120px; maximum 26 characters. | Replace the five location buttons and six results footer buttons with one primary, one secondary, and an overflow. Widen short buttons to 120px. |
| Progress | [Progress controls](https://learn.microsoft.com/en-us/windows/apps/design/controls/progress-controls) | Use a determinate bar when duration is known; indeterminate when it is not. A text label is often needed. Do not put a progress indicator on every item in a virtualized list. | One bar, one status line, one counter. Marquee while unknown. Move the eight metrics and phase log into a collapsed Details section. |
| Status messages | [InfoBar](https://learn.microsoft.com/en-us/windows/apps/develop/ui/controls/infobar) | InfoBar is for app-wide status messages that are visible but non-intrusive, with severity levels. It is not for static branding or non-essential messages. | The report-only promise is not an InfoBar. Use a quiet line near the primary action. Reserve a banner for real warnings such as an unreadable location. |
| Accessibility checklist | [Accessibility checklist](https://learn.microsoft.com/en-us/windows/apps/design/accessibility/accessibility-checklist) | Set accessible names and descriptions; implement keyboard access; readable text size; text contrast at least 4.5:1; verify high-contrast themes; do not use color alone; test with Narrator and accessibility tools. | Name the grids, path list, progress bar, and status. Test high contrast, keyboard-only, and Narrator before release. |
| High contrast | [Contrast themes](https://learn.microsoft.com/en-us/windows/apps/design/accessibility/high-contrast-themes) | Contrast themes use constrained palettes, typically 7:1 or better. `GrayText` is for inactive or disabled UI. Pair system window, window text, highlight, and highlight text correctly. | Detect `SystemInformation.HighContrast`; stop using `GrayText` for essential secondary text; use system colors and native button rendering in contrast themes. |
| WCAG text contrast | [WCAG 1.4.3 Contrast (Minimum)](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html) | Normal text needs 4.5:1; large text needs 3:1. Large text is 18pt or 14pt bold. | The default GrayText on Control measures 4.54:1, which barely passes at 12px. White on the default blue accent measures 4.53:1. Neither has margin for lighter accents or anti-aliasing. |
| WCAG non-text contrast | [WCAG 1.4.11 Non-text Contrast](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html) | Visual information required to identify controls and states needs 3:1 against adjacent colors. | `ControlDark` gridlines measure about 2.29:1 on Control and 2.61:1 on Window. They are decorative, but they add visual noise without meeting the control-boundary threshold. Remove most of them. |
| Lists and grids | [List view and grid view](https://learn.microsoft.com/en-us/windows/apps/design/controls/listview-and-gridview) | ListView is better for text-first collections read top to bottom; a table-like collection should use a data grid. | The DataGridView is the right control for duplicate groups and coverage. The path list should stay a ListView, but its columns need work. |
| Writing style | [Writing style](https://learn.microsoft.com/en-us/windows/apps/design/style/writing-style) | Be warm, helpful, and concise. Lead with what is important. Use active voice, short sentences, sentence case, and familiar words. Do not end button or label text with a period. | Replace jargon and ambiguous labels: `Group weight`, `Open CSV`, `Extra size`, `Cancel scan`. Keep the plain-language safety and privacy copy. |
| WinForms high DPI | [High DPI support in Windows Forms](https://learn.microsoft.com/en-us/dotnet/desktop/winforms/high-dpi-support-in-windows-forms) | .NET Framework 4.7 and later has opt-in per-monitor DPI support. It requires Windows 10 compatibility in the manifest, `DpiAwareness = PerMonitorV2` in app.config, and `Application.EnableVisualStyles()`. Dynamic DPI events are available. | `AutoScaleMode = Dpi` alone is not per-monitor support. Because the app runs under PowerShell 5.1, the host manifest or an explicit process DPI call controls awareness. This needs direct testing. |
| WinForms dark mode | [What's new in WinForms for .NET 9](https://learn.microsoft.com/en-us/dotnet/desktop/winforms/whats-new/net90), [.NET 10](https://learn.microsoft.com/en-us/dotnet/desktop/winforms/whats-new/net100) | Dark mode via `Application.SetColorMode` is experimental in .NET 9 and no longer experimental in .NET 10. | This .NET Framework and PowerShell 5.1 app cannot use it. Do not fake dark mode; native controls, scrollbars, and dialogs will not follow. |

## Concrete recommendations for DupliView, prioritized

Priority meaning: P0 is a release blocker or the highest-impact perceived change; P1 is important for trust, accessibility, or task completion; P2 is polish that should wait until P0 and P1 are resolved. Effort and risk are estimates from source inspection, not measured implementation time.

### P0: Release blockers and highest-impact changes

#### P0-1 Fit the window to the actual work area before anything else

Evidence (verified):

- `src/DupliView.UI.ps1` sets `$form.ClientSize = New-DupliViewSize 1120 760` and `$form.MinimumSize = New-DupliViewSize 980 720`.
- `docs/images/dupliview-main-window.png` is 1136x799 including window chrome, which matches a 1120x760 client area.
- `DESIGN.md` specifies a default of 1120x760 and a minimum of 960x680. The implementation minimum is 980x720, so the design and code already disagree.
- No source uses `Screen.WorkingArea`, `Screen.FromControl`, `Screen.FromPoint`, or any size clamp.
- At 125% scaling, a 1366x768 display has about 1093x614 effective pixels before the taskbar, or roughly 582 after it. At 150%, a 1920x1080 display has about 1280x688 after the taskbar. The default outer height of 799 and the minimum outer height of 720 do not fit the 125% or 150% work areas. At 100% on 1366x768, the default height still exceeds the roughly 720 to 728px work area.
- `MinimumSize` is in logical units. Depending on how WinForms scales the form, 980x720 at 125% may become roughly 1225x900 device pixels, which would make the minimum larger than the display. Test this directly; the exact behavior is a WinForms detail, but the outcome is worse either way.

Change:

- At startup, after DPI scaling, compute the target monitor's `WorkingArea` (for example `[System.Windows.Forms.Screen]::FromPoint([System.Windows.Forms.Cursor]::Position).WorkingArea` or the primary screen for first launch).
- Clamp the initial outer window to the work area minus a small margin (roughly 48px width and 80px height to leave room for chrome and taskbar), then center it. Do not let the default size exceed the work area.
- Set a minimum size that fits the smallest supported effective display, for example an outer size near 900x600, but only after verifying the setup and results layouts are usable there. A minimum that cannot fit a 1366x768 laptop at 125% is not a practical minimum.
- Keep maximize available. Do not set a maximum size that prevents it.
- Recover vertical space with P0-2 and P0-3 so the smaller default does not feel cramped.

Why: an office laptop at 125% or 150% is the likely target. A window that opens with its footer offscreen prevents the primary action. This is a functional failure, not a cosmetic preference. Windows guidance also treats 1008 effective pixels as the large breakpoint; a 1366x768 display at 125% is below that in effective width, and its effective height is far below the current minimum.

Effort: medium. Risk: medium, because every page must be re-tested at the new minimum and the results split needs a usable short-height state. Judgment: this should block release independently of visual polish.

#### P0-2 Cut repeated header chrome and establish a real type hierarchy

Evidence (verified):

- The native title bar already says "DupliView". Inside the client area, the setup screen repeats a 20pt "DupliView" wordmark and a tagline.
- A 300x28 `FixedSingle` badge carries the report-only message. The same promise appears again in the intro paragraph and the help dialog; the safety and privacy message is repeated again in the footer privacy line.
- Headings use `FontStyle.Bold`: 18pt page headings, 20pt wordmark, 16pt help heading, 11pt detail title.
- Body text uses `SystemFonts.MessageBoxFont`, which is 9pt (12px at 96 DPI) on a standard Windows system.
- The intro label wraps at up to 900px, far wider than the 50 to 60 character line length recommended by the type guidance.

Change:

- Let the title bar carry the product name. On setup and results, use one page title at 20px (15pt) semibold: "Choose what to scan" or "Results".
- Remove the in-content wordmark and tagline from the working screens. If a first-run brand moment is wanted, keep the wordmark on the first screen only, at 20px semibold, with one 14px muted purpose line.
- Replace the boxed safety badge with one quiet line at 12px, placed near the primary action: "Read-only: DupliView never changes your files." Remove the duplicate promise from the intro and footer. Keep the detailed privacy explanation in Help.
- Set body text to 10.5pt (14px), metadata and table headers to 9pt (12px), section headings to 10.5pt (14px) semibold, and page titles to 15pt (20px) semibold.
- Use the `Segoe UI Semibold` family with a bold fallback, rather than `FontStyle.Bold` on the regular family. Microsoft's type guidance explicitly says bold and italic are not part of the Windows ramp.
- Cap wrapped reading text at roughly 50 to 60 characters per line (about 480px at 14px). Shorten the intro to two lines.

Why: this is the "Calm" and "Effortless" work. It removes duplicate content, recovers 50 to 70px of vertical space, and makes the page hierarchy legible at a glance. It also fixes the mismatch between a 12px body and a 24px bold heading.

Effort: small to medium. Risk: low. Re-test the minimum size after the text grows; 14px body needs taller rows and slightly wider labels.

#### P0-3 Make sections read as surfaces, not etched GroupBoxes

Evidence (verified):

- `New-DupliViewCard` creates a `System.Windows.Forms.GroupBox` with `Dock = Fill`, `AutoSize`, 12/14/12/12 padding, and the base font. It never sets `BackColor`.
- The main form uses `BackColor = SystemColors.Control`. The screenshots show the cards in the same `#F0F0F0` gray as the page, with the classic etched GroupBox border.
- `DESIGN.md` says the card surface should be `SystemColors.Window` with a `ControlDark` border. The implementation does not match the design.
- The setup screen stacks three of these outlines, so the page reads as a series of boxes rather than one coherent surface.

Change:

- Preferred option: use one content surface. Set the content area to `SystemColors.Window` and remove card borders entirely. Separate sections with 14px semibold headings and 24px vertical gaps. This is the closest WinForms equivalent to a calm Windows 11 settings page and requires less custom painting.
- Alternative option: keep the page `SystemColors.Control`, set each card to `SystemColors.Window`, draw a 1px `ControlDark` border, use 16px padding, 24px between cards, and place the section title outside the card. Do not use `GroupBox`; use a `Panel` plus a separate label.
- In high contrast, skip custom fills and use `SystemColors.Window`, `WindowText`, and native borders. Do not hard-code colors.
- Keep the advanced options as an expander or a clearly subordinate section, not a third peer card.

Why: Windows 11 uses elevation and layering to create hierarchy. The current same-gray etched boxes create visual noise without hierarchy, and they are one of the strongest "dated utility" cues in the screenshots. White cards on a gray page, or headings on a white page, would read as current without any Fluent effect.

Effort: medium. Risk: low to medium, because the cards contain `TableLayoutPanel` and `AutoSize` layouts; verify scrolling, tab order, and high contrast after the change. Judgment: the preferred option is simpler and more coherent. Use cards only where a real grouping boundary exists, such as the advanced options or a warning.

#### P0-4 Consolidate commands to one primary action and an overflow

Evidence (verified):

- Setup shows five location buttons in the card and three footer buttons. Results shows six footer buttons, plus `Copy paths` and `Show folder` in the detail pane.
- Button widths range from 72px to 124px. Microsoft guidance recommends a 120px minimum for short labels and a 26-character maximum.
- The same actions appear in more than one place. `Show folder` and `Copy path` exist in the detail pane and again in the results footer. `Close` duplicates the title bar X.
- Microsoft guidance says to expose only one or two buttons at a time and put additional actions in overflow.

Change:

- Setup location actions: one row with `Add folder`, `Add drive`, `Enter path`, and `Remove`. Put `Remove all` as a text link next to the location count or in an overflow. Do not give five equal-weight buttons to actions that are used once at the start.
- Setup footer: `Start scan` primary, `Help` secondary. Keep `Advanced options` as an expander or link, not a peer button.
- Results footer: `Open report` primary, `Scan again` secondary, and a `More` menu containing `Show report folder`, `Copy report path`, and `Help`. Remove `Close`; the title bar already closes the window.
- Keep contextual `Copy paths` and `Show folder` in the detail pane. Do not duplicate them in the footer.
- Use a `ContextMenuStrip` for the overflow so keyboard access and high contrast come from the native control. Give the `More` button an access key.
- Make every command have one home. If an action is contextual to the selected group, keep it in the detail pane; if it is global to the report, keep it in the footer or overflow.

Why: the current screens make the user compare five or six peer buttons before finding the next step. The primary action on results is opening the report, not copying a path or closing the window. Reducing the command surface is the clearest "Effortless" improvement available.

Effort: medium. Risk: low to medium. The main risks are discoverability of the overflow and access-key conflicts. Test Alt sequences and keyboard-only use.

#### P0-5 Clean the results table and make group identity human

Evidence (verified):

- The group grid columns are Group weight 16%, File name 40%, Size 13%, Copies 11%, Extra size 16%, Drives 14%.
- The first column displays values such as `Group001`, which is an internal grouping name. The user has no reason to know or remember it.
- The grid uses the default cell border style, so it draws both vertical and horizontal gridlines. `GridColor` is `SystemColors.ControlDark`, which measures about 2.29:1 on `Control` and 2.61:1 on `Window`.
- Header height is 30px and row height is 28px. The body text is 9pt.
- The path list gives Modified only 90px, so dates are truncated in the screenshots.
- The Coverage grid gives 48% of its width to a "What it means" prose column, and long paths in the Value column are truncated.

Change:

- Remove `Group weight` from the visible table. Keep `GroupId` in the CSV and, if needed, in a tooltip. Replace the first column with a narrow rank (`#`, 1 through n) or make File name the first column. Rank is meaningful because the table is already sorted by extra size.
- Rename columns in plain language: `File name`, `Size each`, `Copies`, `Extra copies`, `Locations`. Drop `Drives` when the scanned items can be folders or network paths.
- Right-align numeric columns (`Size each`, `Copies`, `Extra copies`), keep text left-aligned, and format sizes with the existing human-readable formatter. Match header alignment to the data.
- Set `CellBorderStyle` to `SingleHorizontal` or `None`; remove vertical gridlines. Use whitespace and a light horizontal rule. Do not add custom alternating-row colors unless high contrast is handled.
- Raise the row height to 30 or 32px and the header to 36px when the body moves to 14px. Set the header font to 9pt semibold.
- Add explicit empty states. If there are no duplicate groups, replace the blank grid with a centered "No duplicate files found" message, a one-line coverage summary, and `Open report` / `Scan again`. If there is only one location, hide the By location tab or replace its one-row grid with a compact summary.
- Detail pane: split the path list into `File` and `Folder` columns, or keep `Path` but widen Modified to 110 or 120px. Enable full-path tooltips. Replace the read-only selected-path `TextBox` with a `Label` plus the existing `Copy path` action; the TextBox is announced as an edit field and uses GrayText.
- Coverage: do not solve the prose column by wrapping it inside a grid. Use two sections: "What was covered" with Location, Files read, Skipped, and Status; and "What could not be read" with Path, Reason, and What to do. Move explanations to a detail line or tooltip.

Why: the results table is the core output. A secretary should be able to scan file name, size, copy count, and locations without decoding internal terms or fighting gridlines. The current table looks like a diagnostic export, not a finished report.

Effort: medium. Risk: medium. Keep the CSV schema unchanged; only visible labels and layout change. Re-test virtual mode, column resizing, and the minimum width. Judgment: removing `Group weight` and `Group001` is high value and low risk. Restructuring Coverage is a larger change and can follow the table cleanup.

#### P0-6 Replace the running dashboard with one honest status

Evidence (verified):

- The running screen shows a four-phase list, a progress bar, an eight-metric "What is happening now" dashboard, "Not calculated yet" placeholders, and "Current location: not reported yet".
- The early-progress screenshot shows eight zero-valued metrics before any work has produced data.
- Microsoft guidance says determinate progress is for known duration, indeterminate is for unknown duration, and a text label is often needed. Per-item progress in a virtualized list is discouraged.

Change:

- Show one primary status line in plain language: "Checking file contents" or "Comparing files". Add one progress bar: determinate when a real fraction is available, marquee when it is not. Do not invent a percentage or an ETA.
- Show one counter: files checked and duplicate groups found. If the count is not yet meaningful, hide it rather than showing zero.
- Show one secondary `Stop scan` button. Keep the close-confirmation path for the window X, but do not present `Cancel scan` as a peer action that implies undo.
- Move the four-phase list, the eight metrics, the current location, and technical details into a collapsed `Details` expander. Use 14px body and 12px metadata inside.
- Hide unavailable values. "Not calculated yet" repeated eight times reads as a broken dashboard. A single line such as "Measurements will appear as the scan progresses" is enough.
- If the scan can be stopped, make the partial-result consequence explicit in the confirmation, not in the running screen.

Why: the user needs three answers: is it working, what is it doing, can I stop it. The current screen answers many more questions than the user asked and makes the first thirty seconds look unsuccessful.

Effort: medium. Risk: low. Keep the existing scan engine and progress reporting; this is a presentation change.

### P1: Important for trust, accessibility, and task completion

#### P1-1 Fix keyboard defaults and Escape behavior

Evidence (verified):

- The main form sets `$form.CancelButton = $closeButton`. Escape can therefore close the main window during setup and results, not just dismiss a dialog.
- The main form does not set an `AcceptButton`. `DESIGN.md` says Start should be the accept action in setup and results, which is also a mismatch.
- The Help dialog correctly sets both Accept and Cancel to Close, which is appropriate for a read-only dialog.

Change:

- Remove `$form.CancelButton = $closeButton` from the main form. Escape should cancel the current operation or clear the current search, not close the application. Users can close with the title bar X or Alt+F4.
- Set `AcceptButton = Start scan` on setup only. Clear it when the scan starts. Do not set a global AcceptButton on results; Enter should follow the focused control, and a global accept would make Enter open the report from anywhere.
- Keep `CancelButton` on dialogs, including Help and the drive picker.
- While a scan is running, Escape should ask before stopping, consistent with the window close confirmation. Do not silently discard work.
- Verify that every access key is unique and that Alt sequences do not collide. The current code already had to resolve a conflict between `Clear all`, `Close`, and the advanced toggle; adding an overflow menu can create new ones.

Why: Escape closing the whole utility is surprising and can interrupt a long scan. The native convention is that Escape dismisses the current transient surface, not the main window. Enter should activate the obvious next action on setup, but should not be global on results.

Effort: small. Risk: low. Test with keyboard only and with a screen reader.

#### P1-2 Raise body text and stop using GrayText for essential content

Evidence (verified):

- The base font is `SystemFonts.MessageBoxFont`, which is 9pt (12px) on a default Windows system. It is used for body text, buttons, tables, the path list, and Help.
- Muted labels and the footer status use `SystemColors.GrayText`. On the default palette, GrayText `#6D6D6D` on Control `#F0F0F0` measures about 4.54:1, which barely passes 4.5:1 at 12px. On Window white it is about 5.2:1, but the muted text is often on the gray page.
- The primary button uses white on `SystemColors.Highlight` (`#0078D4`), which measures about 4.53:1. The accent is user-selectable; a lighter accent such as gold would not support white text at 4.5:1, and the code does not compute contrast.
- The selected-path preview is a read-only TextBox with `ForeColor = GrayText`.

Change:

- Move body text to 10.5pt (14px) and metadata to 9pt (12px). Keep 12px as the minimum for regular text and 14px as the minimum for semibold text, matching the Windows minimums.
- Use `WindowText` or `ControlText` for essential secondary text. Reserve `GrayText` for disabled or genuinely inactive content. In contrast themes, `GrayText` is the inactive color and may be difficult to read.
- Compute the primary button foreground from the actual background luminance. If white on the accent is below 4.5:1, use a dark foreground or fall back to a standard `FlatStyle.System` button with a visible border.
- In high contrast, use `SystemInformation.HighContrast` to clear custom fills, set `FlatStyle.System`, and rely on native borders and focus cues. A borderless flat primary button can disappear in a contrast theme.
- Do not use color alone for status. Pair a status word ("Complete", "Partly read", "Not checked") with an icon or text, not just green, amber, or red.

Why: the first user is a secretary or program assistant, often on a laptop at 125% or 150%. 12px body text is the Windows minimum, not a comfortable reading size. Contrast that only just passes has no margin for anti-aliasing, display quality, or a lighter accent.

Effort: small to medium. Risk: low for text size, medium for accent contrast. Re-test the minimum layout after the type grows.

#### P1-3 Replace the Help TextBox with structured, screen-reader-friendly content

Evidence (verified):

- The Help dialog is a fixed 700x520 dialog containing one read-only multiline `TextBox` with all help content, a vertical scrollbar, and a Close button.
- A TextBox containing static text is announced as an edit field, and the entire document is one control. There are no headings or sections for navigation.
- The help body is long, uses 9pt text, and includes the same safety and privacy copy that appears elsewhere.

Change:

- Build the dialog from a scrollable panel with a `TableLayoutPanel` or `FlowLayoutPanel`, using `Label` controls for headings and body text. Use 14px semibold headings and 14px body text, with 12px between blocks and 16px from the edge.
- Split the content into five short sections: What DupliView does, Choose what to scan, Choose where the report is saved, Start and stop a scan, Review results and coverage, plus a short Privacy section.
- Set `AutoScroll = true` and keep the reading text to roughly 50 to 60 characters per line, about 480px at 14px. Clamp the dialog to the work area so it fits at 125% and 150%.
- Keep Close as the only action, right-aligned, with `DialogResult = OK`. Set focus to Close when the dialog opens.
- Give the dialog and each section an `AccessibleName`. Do not put static prose in a TextBox.

Why: Help is where a non-programmer goes when confused. A single editable-looking text box is harder to scan visually and worse with Narrator. The content is good; the container is the problem.

Effort: medium. Risk: low. The main work is restructuring text and checking keyboard scrolling and reading order.

#### P1-4 Resolve DPI awareness, high contrast, and text scaling as release gates

Evidence (verified):

- The form uses `AutoScaleMode = Dpi` and `AutoScaleDimensions = 96,96`.
- There is no `app.config`, no application manifest, and no process DPI call in the source. The app runs under Windows PowerShell 5.1, so the host process controls DPI awareness unless the script changes it before any window is created.
- There is no `SystemInformation.HighContrast` check.
- The design review and backlog already record that high DPI, high contrast, and Narrator have not been tested. The backlog marks accessibility as partial.

Change:

- Decide how the app declares DPI awareness. If the app is launched by `powershell.exe`, the host manifest likely makes the process system-DPI aware, which means bitmap scaling at 125% and 150%, not per-monitor layout. Options: call `SetProcessDpiAwarenessContext(-4)` (PER_MONITOR_AWARE_V2) through a small P/Invoke class before any WinForms window is created, with a fallback to `SetProcessDpiAwareness(2)` on Windows 10 1703 and later; or ship a small launcher with a PerMonitorV2 manifest. Test whether the host has already set awareness and handle the failure path.
- Keep `AutoScaleMode = Dpi`, call `Application.EnableVisualStyles()` before creating controls, and test at 100%, 125%, 150%, 200%, and on a second monitor with a different scale.
- Use `DeviceDpi` and `LogicalToDeviceUnits` for any custom drawing or fixed pixel values. Prefer layout panels and 4px multiples over hard-coded positions.
- Detect high contrast and switch to native rendering: `FlatStyle.System` for buttons, system colors, no custom card fills, no custom grid header colors, and visible focus rectangles. Test the four Windows contrast themes, not just one.
- Test Windows "Make text bigger" separately from display scaling. WinForms .NET Framework has limited support for text-only scaling; if the layout breaks, document the limitation and choose a larger base font rather than claiming support.
- Test with Narrator: grid names and row counts, path list names, progress updates, status changes, dialog reading order, and the Close confirmation.

Why: the product brief says the UI must preserve native keyboard, accessibility, high-contrast, and DPI behavior. The current code has the right intent but not the configuration or the tests. A window that is blurry or clipped at 125% is not modern, regardless of its spacing.

Effort: large. Risk: high, because the PowerShell host constrains process-level DPI and the results depend on target hardware. This should be a release gate, not a post-release cleanup.

#### P1-5 Restructure Coverage around trust, not a four-column grid

Evidence (verified):

- The Coverage grid uses columns Category 16%, Item 24%, Value 12%, and "What it means" 48%. The prose column is the widest element in the table.
- Long paths in the Value column are truncated in the screenshot.
- The grid uses 26px rows, `ControlDark` gridlines, and the same dense table treatment as the duplicate groups.

Change:

- Start with a one-line verdict: "Covered 3 of 3 locations. 12,430 files read. 14 files could not be read."
- Show a compact "What was covered" table with Location, Files read, Skipped, and Status. Use status words, not color alone.
- Show a separate "What could not be read" list with Path, Reason, and What to do. If there are no skipped files, say so explicitly; do not show an empty grid.
- Move the long explanations out of the table. Put a short explanation under each section heading, or use a detail line for the selected row.
- Keep "Windows does not report the size of an inaccessible folder, so that total is unknown, not zero" as a plain-language note. That sentence is one of the best trust statements in the product.

Why: Coverage exists to tell the user whether the report is complete. A dense four-column grid with a prose column makes that judgment harder, not easier. The user needs a verdict first, then details.

Effort: medium. Risk: low to medium. Keep the underlying coverage data and CSV unchanged. Judgment: a two-section layout is clearer than trying to make one grid carry both summary and explanation.

### P2: Polish after the blockers are resolved

- Keep the native `TabControl`, but reduce it to `Results` and `Coverage`. Hide `By location` when only one location was scanned, or move location filtering into the Results toolbar. A one-row table with a large empty area is not a useful tab.
- Standardize secondary buttons on `FlatStyle.System` and the primary on the accent treatment. Keep 32px height, 120px minimum width, and 8px between buttons. Do not owner-draw buttons to imitate WinUI.
- Replace remaining jargon: `Open CSV` becomes `Open report`; `Cancel scan` becomes `Stop scan`; `New scan` becomes `Scan again`; `Drives` becomes `Locations`; `Extra size` becomes `Extra copies`. Define `coverage` where it first appears.
- Add a one-line results summary above the grid: groups found, extra copies size, locations scanned. Keep it to one line at 14px; do not rebuild the four-metric dashboard.
- Give the setup list a real empty state inside the list area: a short instruction and `Add folder` / `Add drive` actions, instead of a header-only blank table.
- Give the results grid a real no-duplicates state and the By location tab a one-location state. Empty states should say what happened and what to do next, not just leave whitespace.
- Add full-path tooltips to truncated path cells, and keep `Copy path` next to the selected path. Do not rely on the user widening a column to read a path.
- Keep text-only buttons unless an icon measurably improves recognition. If icons are added, use 16px or 20px glyphs with text, never icon-only, and provide an accessible name. Segoe Fluent Icons is Windows 11 only; Segoe MDL2 Assets is the safer Windows 10 choice.
- Set a proper application icon if one is missing. A native title-bar and taskbar icon is a small but visible completeness cue. Do not use an emoji as an icon.
- Shorten the footer privacy line and keep the full explanation in Help. One privacy reminder is enough.

## What to avoid or keep native

### Keep native

- The standard title bar and window frame. Windows 11 rounds and shadows most standard top-level windows automatically. Keeping the frame also preserves snap, maximize, Alt+Space, and the system menu.
- `SystemFonts.MessageBoxFont`, `SystemColors`, and native control rendering. They are the shortest path to theme, high-contrast, and DPI compatibility.
- The native `TabControl`, `DataGridView` in virtual mode, `ListView`, `FolderBrowserDialog`, and `MessageBox` close confirmation. They are familiar and accessible; custom replacements would cost more than they return.
- Access keys, Tab order, focus rectangles, Enter for the default action, and Escape for the current transient surface.
- The three-state flow: setup, progress, results. It is the right information architecture.
- The master-detail results layout, search, filter, sort, coverage, and report path. These are the product's differentiators.
- The report-only promise, the privacy reminder, truthful progress, no fake percentages, no fake ETA, and the explicit coverage limits.
- The existing minimum-size work, including the compact detail mode. It is directionally right; it needs a smaller overall floor and a real DPI test.

### Avoid

- Mica, Acrylic, DWM backdrop, custom shadows, gradients, and translucent panels. WinForms cannot render them consistently, and they will fail high contrast.
- Custom rounded corners on inner controls, custom title bars, window regions, and per-pixel alpha. They break native rounding, shadows, and snapping, and they add accessibility risk for little gain.
- A fake dark mode. The app cannot use the .NET 9 or .NET 10 color mode API, and native controls, scrollbars, and dialogs will not follow a hand-rolled dark palette.
- Owner-drawn `DataGridView`, `TabControl`, or buttons that imitate WinUI. They lose native focus, high-contrast, and accessibility behavior.
- WebView, a web UI, a new runtime, an installer, or new dependencies. They contradict the portable, no-install, no-telemetry product constraints.
- A wizard, sidebar, navigation rail, scan history, or presets. The current three-state flow is simpler; adding navigation would increase scope and cognitive load.
- Icon-only buttons, color-only status, and glyphs without accessible names.
- Destructive or judgmental language: "original", "waste", "safe to delete", "best copy". The product is report-only; the UI should not imply a deletion recommendation.
- All-caps labels, bold everywhere, periods on buttons and labels, and unexplained abbreviations such as CSV or GB in primary actions.
- GrayText for essential text, static prose in a TextBox, a global AcceptButton on results, and Escape closing the main window.
- Hiding coverage or limitations to make the UI look simpler. Trust is the product's main feature.

## WinForms constraints and tradeoffs

| Desired pattern | WinForms reality | Practical choice |
| --- | --- | --- |
| Fluent rounded controls at 4px | WinForms controls are native and square; custom rounding requires owner drawing or regions, which harms high contrast and focus. | Keep native square controls. Let Windows round the top-level window. Use spacing and surface color for softness. |
| Mica or Acrylic surfaces | Not available without DWM composition APIs and custom painting; they do not compose with native controls. | Use flat `SystemColors` surfaces and 1px borders. Do not fake materials. |
| Dark mode | Only .NET 9 experimental and .NET 10 stable; this app is .NET Framework and PowerShell 5.1. | Stay with system light colors. Document the limitation. Test high contrast instead. |
| Segoe UI Variable type ramp | Segoe UI Variable is not available on Windows 10; WinForms uses installed fonts and point sizes, not effective pixels. | Use Segoe UI from `MessageBoxFont`; add `Segoe UI Semibold` with fallback. Map 12px to 9pt, 14px to 10.5pt, 20px to 15pt. |
| 4px spacing system | No layout engine enforcement; `TableLayoutPanel`, `FlowLayoutPanel`, `Margin`, and `Padding` are manual. | Standardize on 4, 8, 12, 16, 24, 32. Avoid 6, 10, 14, 18. Check nested `AutoSize` and `AutoScroll` behavior. |
| Command bar with primary and overflow | No native CommandBar. | Use a `FlowLayoutPanel` with one accent primary, one secondary, and a `More` button that opens a `ContextMenuStrip`. |
| Modern table styling | `DataGridView` supports borders, header styles, row height, padding, and selection colors, but not XAML templates. | Remove vertical gridlines, set a 36px header, 30 to 32px rows, semibold 9pt headers, right-aligned numeric columns, and virtual mode for scale. |
| Modern tabs | `TabControl` styling is limited; owner drawing is fragile. | Keep the native tabs. Reduce the number of tabs instead of restyling them. |
| Rounded dialogs and flyouts | Native dialogs are square except for DWM window rounding; custom flyouts require custom controls. | Use native dialogs and `ContextMenuStrip`; accept the native shape. |
| Accessible names and descriptions | WinForms exposes UI Automation, but labels and custom layouts need explicit `AccessibleName`, `AccessibleDescription`, and Tab order. Static text in a TextBox is announced as an edit field. | Name grids, lists, progress, and status. Use Labels for static prose. Test with Narrator and Inspect. |
| Per-monitor DPI | .NET Framework 4.7 supports it only with manifest and app.config opt-in; the PowerShell host controls the process. `AutoScaleMode.Dpi` is not sufficient. | Set process awareness before creating windows, or use a launcher manifest. Test 100% to 200% and multi-monitor. |
| Text-only scaling | Limited in .NET Framework WinForms; the "Make text bigger" setting may not flow through all controls. | Test it. If unsupported, state the limitation and raise the base font size instead of claiming support. |
| High contrast | System colors and native controls work; custom fills, flat borderless buttons, and hard-coded colors do not. | Branch on `SystemInformation.HighContrast`; use `FlatStyle.System`, system colors, and visible focus/borders. |
| Large result sets | `DataGridView` virtual mode is the right tool; per-row controls and owner drawing will not scale. | Keep virtual mode, avoid per-row controls, and keep the detail pane to one selected group. |

## Confidence and evidence gaps

Verified observations:

- Window sizes, control counts, font sizes, colors, grid settings, padding, button widths, `CancelButton`, and the absence of `WorkingArea`, `HighContrast`, and DPI configuration come from direct source inspection.
- Screenshot dimensions and visual states come from the supplied images.
- Contrast ratios were computed from the measured default system colors: Control `#F0F0F0`, Window `#FFFFFF`, GrayText `#6D6D6D`, Highlight `#0078D4`, HighlightText `#FFFFFF`, ControlDark `#A0A0A0`.
- Microsoft and W3C statements are sourced from the linked pages, read on 2026-12-13.

Professional judgment:

- The ranking of changes, the choice between one surface and white cards, the exact type sizes, and the effort and risk estimates are judgment calls. They are based on the sources, the screenshots, and the source code, not on measured user performance.
- The claim that the current UI reads as dated is an expert visual assessment. The specific cues are observable; the strength of the impression is a judgment.

Not verified:

- Actual behavior at 125%, 150%, 200%, and mixed-DPI multi-monitor setups.
- The four Windows contrast themes, Windows text scaling, and Narrator.
- Real office hardware, taskbar configuration, and display work-area sizes.
- Network drives, unavailable mapped drives, junctions, mount points, hard links, cloud placeholders, and very large shares. The backlog records testing only up to 1,203 groups and a 2,417-file fixture.
- Whether the first intended operator finds `Group weight`, `Coverage`, or the By location tab confusing. No user testing was performed.
- Dark-mode expectations. The app cannot support it without retargeting, but the user may still expect it.

Evidence needed before calling the UI modern or accessible:

1. A 30 to 45 minute task test with a secretary or program assistant using a realistic share: add two locations, start a scan, stop a scan, find the largest group, open the report, and explain what Coverage means.
2. A keyboard-only pass through setup, progress, results, Help, and the close confirmation.
3. A Narrator pass through the same flows, including dynamic progress and status changes.
4. Screenshots at 100%, 125%, 150%, and 200%, plus a second monitor with a different scale.
5. The four contrast themes, with the primary button, grid selection, disabled states, and focus rectangles visible.
6. A large-share run beyond the current fixture, with virtual-mode scrolling and memory measured.
7. A network-drive run with an unavailable mapped drive, to confirm the "Not checked" state is understandable.

## References

All sources were read on 2026-12-13.

Microsoft design guidance:

1. [Windows 11 design principles](https://learn.microsoft.com/en-us/windows/apps/design/design-principles)
2. [Typography in Windows](https://learn.microsoft.com/en-us/windows/apps/design/style/typography)
3. [Content layout and spacing](https://learn.microsoft.com/en-us/windows/apps/design/style/spacing)
4. [Screen sizes and breakpoints for responsive design](https://learn.microsoft.com/en-us/windows/apps/design/layout/screen-sizes-and-breakpoints-for-responsive-design)
5. [Geometry in Windows](https://learn.microsoft.com/en-us/windows/apps/design/signature-experiences/geometry)
6. [Materials in Windows](https://learn.microsoft.com/en-us/windows/apps/design/signature-experiences/materials)
7. [Apply rounded corners in desktop apps for Windows 11](https://learn.microsoft.com/en-us/windows/apps/desktop/modernize/ui/apply-rounded-corners)
8. [Commanding basics](https://learn.microsoft.com/en-us/windows/apps/design/basics/commanding-basics)
9. [Buttons](https://learn.microsoft.com/en-us/windows/apps/design/controls/buttons)
10. [Progress controls](https://learn.microsoft.com/en-us/windows/apps/design/controls/progress-controls)
11. [InfoBar](https://learn.microsoft.com/en-us/windows/apps/develop/ui/controls/infobar)
12. [List view and grid view](https://learn.microsoft.com/en-us/windows/apps/design/controls/listview-and-gridview)
13. [Writing style](https://learn.microsoft.com/en-us/windows/apps/design/style/writing-style)

Accessibility:

14. [Accessibility](https://learn.microsoft.com/en-us/windows/apps/design/accessibility/accessibility)
15. [Accessibility checklist](https://learn.microsoft.com/en-us/windows/apps/design/accessibility/accessibility-checklist)
16. [Contrast themes](https://learn.microsoft.com/en-us/windows/apps/design/accessibility/high-contrast-themes)
17. [WCAG 2.2 SC 1.4.3 Contrast (Minimum)](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html)
18. [WCAG 2.2 SC 1.4.11 Non-text Contrast](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html)

WinForms platform constraints:

19. [High DPI support in Windows Forms](https://learn.microsoft.com/en-us/dotnet/desktop/winforms/high-dpi-support-in-windows-forms)
20. [What's new in WinForms for .NET 9](https://learn.microsoft.com/en-us/dotnet/desktop/winforms/whats-new/net90)
21. [What's new in WinForms for .NET 10](https://learn.microsoft.com/en-us/dotnet/desktop/winforms/whats-new/net100)
