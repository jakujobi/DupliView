# Design direction

## Selected direction

**Concept A: a compact native utility with a stateful setup, running, and results flow.** The results screen adopts the master-detail table and location drill-down from Concept B, but not its permanent sidebar, history, or duplicate actions.

Concept A is the better fit for the first operator: a secretary or program assistant who needs to choose locations, start a scan, and find matching paths without learning a workspace. It has one primary action per state, fewer visible controls, and less chrome. Concept B is more powerful for repeated analysis, but its sidebar and extra actions add orientation cost and imply persistence that the product does not have.

## Concepts compared

| Dimension | Concept A: compact utility | Concept B: analysis workspace |
|---|---|---|
| Primary layout | Single column of cards; step indicator; bottom action bar | Persistent left sidebar; main workspace; top and bottom actions |
| Setup ease | High. Scope, output, and Start are visible together. | Medium. More labels and navigation before the first scan. |
| Information density | Medium. | High. |
| Results | Master-detail group table plus paths. | Dense table plus paths and location sidebar. |
| Implementation risk | Lower. Native cards, buttons, list, grid. | Medium. More layout and state to maintain. |
| DPI and small screens | Good. One column reflows predictably. | Good, but the fixed sidebar reduces table width. |
| Extensibility | Good. Tabs can add coverage and location views. | High, but more surface to keep consistent. |
| Risk of implying unsupported features | Low. | Higher. "Previous reports" and "Save settings" imply history and presets. |

## What the concepts showed

### Concept A setup

Good:
- Clear purpose and report-only notice.
- Selected scope is visible with full paths and location types.
- One primary action, with the selected location count next to it.
- Advanced options collapsed with a summary.

To fix in implementation:
- The default summary names the skipped file types: "Skips hidden, System, and Office lock files • Skip empty files • Minimum 0 MB". Let it wrap at narrow widths instead of truncating it.
- The lower area is intentionally quiet. Do not fill it with promotional content. A short privacy reminder is enough.
- The step indicator is optional. If it adds clutter at small sizes, remove it; the state heading already tells the user where they are.

### Concept A results

Good:
- Three metrics with definitions and a qualified extra-copy estimate.
- Coverage warning is visible without blocking the results.
- Master-detail group table and path pane are the core work surface.
- Search, drive filter, and sort are together above the table.

To fix in implementation:
- Use a scrolling table container so the status line never overlaps rows.
- When coverage is incomplete, title the screen "Scan complete with coverage warnings", not plain "Scan complete".
- Rename "Filtered size" to "Filtered extra size" to avoid implying total file size.
- Keep the privacy reminder visible but secondary.

### Concept B setup

Good:
- Location list with drive, network, and folder types is clear.
- Settings cards with label plus description are readable.
- Start is available in the header.

Not to implement:
- Two Start buttons. One primary action per state.
- "Save settings" and "Previous reports". These imply persistence and history that are not in scope.
- A toggle for minimum size. Minimum size is a numeric value, not a switch.

### Concept B results

Good:
- Location sidebar with counts supports drill-down.
- Dense table is efficient for repeated analysis.
- Bottom status line shows scope, filtered size, and report name.

To adapt:
- Put the location summary in a "By location" tab, not a permanent sidebar, to preserve Concept A's simplicity.
- Keep the table readable at 960 px by allowing the detail pane to stack or use a tab when narrow.

## Layout specification

### Window

- Default client size: 1120 x 760 logical pixels.
- Minimum size: 960 x 680. On smaller working areas, allow the window to shrink and use scrolling in the content area; do not clip essential controls.
- Start position: center screen.
- Resizable, maximizable, minimizable.
- `AutoScaleMode = Dpi`, `AutoScaleDimensions = 96, 96`.
- Use the system message font as the base font. Derive heading fonts from the same family so system text settings are respected.

### Shell

- Header: title, subtitle, report-only badge, and state-specific actions.
- Content: one visible view at a time: setup, running, or results.
- Footer: state-specific action bar, with the primary action at the right.
- The live log moves into an expandable "Technical details" section. It is not the main content.

### Setup view

1. Heading: "Find duplicate files".
2. Subtitle: "Compare folders and drives for files with identical contents."
3. Report-only notice with shield icon.
4. "Where should we look?" card:
   - Selected locations list with full path, type (drive, folder, network), and Remove.
   - Actions: "Add drives…", "Add folders…", "Enter path…", "Remove selected", "Clear all".
   - Empty state: "Add a drive, folder, or network path to begin."
   - Overlap warning: "D:\ and D:\Photos overlap. Files under the folder are counted once. Keep both if you want the report to show both roots."
5. "Save report to" card:
   - Read-only full path, "Browse…", "Copy path".
   - Helper: "A CSV report is created when the scan finishes. Existing reports are not overwritten."
6. "Advanced scan options" expander:
   - Collapsed by default with summary: "Skips hidden, System, and Office lock files • Skip empty files • Minimum 0 MB".
   - Expanded: three independent checkboxes with one-line descriptions, minimum size numeric control, skip empty files, error CSV, and "Reset to defaults".
   - When collapsed after changes, summary shows the changes, for example "Includes hidden files; skips System files".
7. Validation:
   - Start disabled until at least one valid location exists and the report destination is writable.
   - Inline error text near the offending control, not a modal box for routine validation.
   - Revalidate at Start. If a path disappeared, show which one and keep the rest of the form intact.
8. Privacy line: "Reports contain file paths, which may include staff names. Share only with authorized people."

### Drive picker dialog

- Title: "Add drives".
- ListView columns: Drive, Label, Type, Status.
- Rows show ready local fixed, removable, and mapped/network drives. Unavailable rows show "Not ready" and remain visible.
- "Refresh" button.
- "Add selected" button; explicit selection only. Never select all drives automatically.
- Capacity is optional. If shown, label it "Capacity, not scan size". Do not query capacity on the UI thread if it can block.
- Manual path remains available from the main setup view.

### Running view

- Heading: "Finding duplicate files".
- Subtitle: "Scanning 3 locations • Report-only".
- Phase list with actual states:
  - Discovering files
  - Grouping by size
  - Comparing contents
  - Writing report
- Progress:
  - Discovery and writing: indeterminate bar, label "Working…".
  - Hashing: determinate bar only when processed and total candidate counts are known; label "8,321 of 12,000 compared".
  - Never invent a percentage or ETA.
- Counts: files found, candidates, compared, skipped, errors, groups found only when actually available.
- Elapsed time.
- Current location only when known.
- Stop button. After click: "Stopping…", disable Stop, keep the window responsive, and show "Stopped" only after the worker is stopped.
- Close while running: confirmation "A scan is running. Stop it and close DupliView?" If Yes, stop the worker and close. Never silently stop on Escape.
- "Technical details" expander contains the log, capped to a bounded number of lines.

### Results view

- State heading:
  - Complete: "Scan complete".
  - Complete with errors or unreadable scope: "Scan complete with coverage warnings".
  - No duplicates: "No duplicate files found".
  - Cancelled: "Scan stopped".
  - Failed: "Scan could not finish".
  - Report write failed: "The report could not be saved".
- Subtitle: scope, files compared, elapsed time, scan time.
- Metrics:
  - "Duplicate groups": count.
  - "Extra paths": sum of (copies - 1).
  - "Extra copy size": sum of (copies - 1) × file size, formatted with a clear unit.
  - Footnote: "Estimated space used by copies beyond the first path. Not guaranteed recoverable."
- Coverage warning banner when errors or unreadable roots exist. It links to the Coverage tab.
- Actions: `Open CSV` primary, `New scan` secondary, and `More actions` for `Show report folder`, `Copy report path`, `Help`, and `Close`.
  - Opening the CSV or folder is an explicit user action. Use literal paths. Never execute a scanned file.
  - If the report is missing, disable Open CSV and show why.
- Tabs:
  - "Duplicate groups": search, drive filter, sort, group table, path detail.
  - "By location": drive and folder summaries with matching paths and matching-path bytes. Clicking a row filters the group view.
  - "Coverage": requested roots, roots visited, discovered files, eligible candidates, same-size candidates, hashed, hash failures, intentional exclusions by reason, errors by stage, report output status, and unknown inaccessible subtree size.
- Empty states:
  - No duplicates: "No duplicate files found" plus what was scanned and how exclusions affected the result.
  - Filter no match: "No groups match this search" with a "Clear filters" action.
  - Cancelled: "Scan stopped before a complete report was created." If a report file exists, say "A partial report may exist" and link to it only if it does.
  - Failed: plain-language error and the affected location or output path.
- Privacy reminder in the footer.

## Visual tokens

Use system colors and native control rendering wherever possible. Hard-coded colors break high contrast and user themes.

| Token | Value |
|---|---|
| Background | `SystemColors.Window` for content; `SystemColors.Control` for the form chrome |
| Card | `SystemColors.Window` with a `SystemColors.ControlDark` border |
| Text | `SystemColors.WindowText` |
| Muted text | `SystemColors.GrayText` |
| Primary button | `SystemColors.Highlight` background, `SystemColors.HighlightText` foreground; fall back to a standard button in high contrast |
| Warning | `SystemColors.Info` background with `SystemColors.InfoText`; add text, never color alone |
| Focus | Native focus rectangle; do not remove |
| Base font | `SystemFonts.MessageBoxFont` |
| Heading | Base font family, 18-20 pt, bold |
| Body | Base font size |
| Spacing | 4, 8, 12, 16, 24, 32 logical pixels |
| Control height | 32 px for buttons and text boxes |
| Table row height | 28 px |
| Corners | Native; no custom-drawn rounded corners for essential controls |

## Copy rules

- Use "Find duplicate files", not "deduplicate".
- Use "Report-only. Existing files are not changed."
- Use "Extra paths" and "Extra copy size", not "wasted space" or "recoverable space".
- Use "Scan complete with coverage warnings" when any location could not be fully read.
- Use "Location", not "owner", for drive and folder summaries.
- Never use "original", "waste", "safe to delete", or "cleanup".
- Explain identical contents without implying which copy to keep: "These files have identical contents. Review them with the file owner."
- Privacy: "Reports contain file paths, which may include staff names. Share only with authorized people."

## Accessibility specification

- Every interactive control has a visible text label and an accessible name.
- Tab order follows reading order: scope actions, location list, report destination, advanced options, Start.
- Unique access keys per state. Setup: `&Add drives`, `Add &folders`, `&Enter path`, `&Browse`, `Copy &path`, `&Start scan`, `Cl&ose`, `&Help`. Running: `&Stop scan`, `Cl&ose`, `&Help`. Results: `&Open CSV`, `&New scan`, `Show &report folder`, `Copy report &path`, `Copy &group paths`, `Show &folder`, `C&lear filters`, `Cl&ose`, `&Help`.
- `AcceptButton` is Start in setup. Enter never starts a scan while results or running is active.
- Escape does not close the main window or stop a running scan. Dialogs may use Escape to close; the running close confirmation handles Escape like Cancel.
- Focus moves to the first invalid field when Start validation fails, and to the results heading when results appear.
- Progress bar exposes an accessible name and a description with processed and total counts.
- No color-only status. Coverage warnings include text.
- High contrast uses system colors; no custom-drawn progress or icon replaces text.
- Test at 100%, 125%, 150%, and 200% scale where available. At 980 x 720 and 96 DPI, no essential action is clipped.
- Narrator reads state headings, metrics, and warnings; avoid per-file announcements.

## Implementation constraints

- WinForms on Windows PowerShell 5.1. No new runtime, framework, or dependency.
- Native controls: `TableLayoutPanel`, `FlowLayoutPanel`, `GroupBox`, `ListView`, `DataGridView`, `TabControl`, `ProgressBar`, `TextBox`, `Button`, `CheckBox`, `NumericUpDown`.
- Use `DataGridView` virtual mode for large result sets. Do not create one control per row.
- Keep UI construction separate from state and business logic. Pure state, validation, and metrics functions live in a module without WinForms dependencies.
- Worker code never touches controls. The UI timer drains progress and applies updates on the UI thread.
- Preserve CSV schema, encoding, report naming, and no-overwrite behavior.
