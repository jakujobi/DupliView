# DupliView UX usability review

Date: 2026-12-13

Branch: `ui-ux-redesign`

Reviewer lens: usability and workflow for a non-programmer office user (secretary or program assistant).

Evidence inspected: the six user-facing screenshots in `docs/images/`, the eleven cycle-2 screenshots including both minimum-size states, `README.md`, `START HERE.txt`, all six guides in `docs/guides/`, `docs/README.md`, `docs/SCREENSHOTS.md`, and the UI source (`src/DupliView.UI.ps1`, `DupliView.UI.Setup.ps1`, `DupliView.UI.Running.ps1`, `DupliView.UI.Results.ps1`, `DupliView.UI.State.ps1`, `DupliView.UI.Platform.ps1`, `DupliView.UI.Common.ps1`).

This is an expert walkthrough of screenshots, documentation, and source. No office user was observed, interviewed, or tested. Statements about what a secretary is likely to understand are professional judgment, not user research. The screenshots use synthetic fixtures, so they prove layout and wording, not real-share behavior.

Severity means likely user impact if shipped. Effort is S (hours), M (one to two days), or L (three or more days). Risk means implementation and regression risk, not user risk. No critical findings were identified: the report-only guarantee and the no-cleanup boundary both hold.

## Verdict

DupliView is safe, coherent, and visibly designed around its report-only promise. On inspection, a secretary can complete the core path: add a folder, keep the default report folder, start a scan, watch honest progress, and open the CSV. The three-state flow is a material improvement over a single crowded screen, and the results master-detail view is a reasonable work surface. However, the app is not yet self-explanatory or modern for the stated user. The results screen presents two different "Show folder" actions and two different "Copy path" actions, visually never states that no copy is the original, and shows a duplicate group under a single file name even though content matches can have different names. The Coverage tab reports that something was missed without naming which location failed, and many labels still speak in scanner language ("Standard exclusions", "Eligible candidates", "Logical extra-copy size", "hash failures"). The first-run launcher also leaves a PowerShell console open behind the GUI. The highest risks are trust, comprehension, and avoidable errors, not data loss. A focused pass on action naming, group identity, coverage clarity, plain language, validation feedback, and the launcher would make this credible for an office assistant without changing the architecture.

## What works

- **The three-state model is clear.** Setup, running, and results each have one job and one primary action. The state headings, footer actions, and disabled Start button make orientation better than a wizard or a single dense screen. Evidence: `01-setup-empty.png`, `04-running-early.png`, `06-results.png`, and the shell source.
- **The report-only promise is prominent and consistent.** The header badge, setup privacy line, results footer, and Help all repeat that files are only read. There is no delete, move, cleanup, "original", or "safe to delete" action anywhere. This is the strongest trust feature in the product.
- **Defaults are safe and the first decision is reduced.** The report folder is pre-filled, advanced options are collapsed, and the default exclusions are conservative. Start is disabled with a reason until a location exists and the folder is usable. Evidence: `01-setup-empty.png`, `02-setup-selected.png`, and `Get-DupliViewSetupSnapshot`.
- **Progress is honest.** The running screen shows four real phases, observed counts, elapsed time, a "Not calculated yet" duplicate count, and no invented percentage or ETA. Cancel is in-window, the button enters a "Cancelling..." state, and closing during a scan asks before stopping. Evidence: `04-running-early.png`, `05-running-progress.png`, and the running/state source.
- **The results master-detail pattern works.** The first group is selected automatically, its paths are shown immediately, the selected path has a full-path preview, and "Copy paths" and Explorer reveal are explicit. Search, drive filter, sort, filtered counts, and Clear filters are in one place. Evidence: `06-results.png`.
- **Coverage separates categories rather than hiding failures.** It distinguishes intentional exclusions, problems, unavailable roots, and unknown inaccessible sizes, and it explicitly says unknown is not zero. The By location note warns that sizes overlap and are not additive. This is the right conceptual model for a report-only tool. Evidence: `08-results-coverage.png`, `07-results-by-location.png`, and `Get-DupliViewCoverageModel`.
- **Native controls and system colors are preserved.** The app uses WinForms controls and system colors, keeps visible access keys on many actions, exposes accessible names on key controls, and has a compact detail mode at short heights. This is the right foundation for keyboard, high contrast, and DPI work. Evidence: source and `10-results-minimum-size.png`.
- **Starting a new scan is low-friction.** "New scan" returns to setup with the selected locations and scan settings still in place, refreshes their availability, and clears the old results view. That is the right repeat-scan behavior for an office that scans the same shares more than once. Evidence: `Reset-DupliViewShellForNewScan` and the footer in `06-results.png`.
- **Documentation is unusually thorough for a portable utility.** `START HERE.txt`, the first-scan guide, network guide, CSV guide, skipped-files guide, and troubleshooting guide cover the questions a non-programmer will actually ask, with privacy and no-admin guidance. The no-overwrite report behavior and optional error CSV are documented.
- **The CSV is treated as a report, not an instruction file.** The copy avoids "wasted space" and "recoverable space", the report is never overwritten, and the results screen does not offer automated disposition. These are important safety choices to keep.

## Findings

### 1. The launcher leaves a PowerShell console open behind the GUI (High)

**Evidence:** `Run DupliView.cmd` and `Run DupliView.bat` run `powershell.exe` synchronously and then `pause`. The GUI is shown with `ShowDialog`, so the console stays open for the entire session. After the user closes the GUI, the console remains until a key is pressed. The source-level behavior is verified; the screenshot set does not show the launcher.

**Why it matters:** The first thing a secretary sees when double-clicking the app is a black console window with PowerShell text. That reads as "technical", "unfinished", or "possibly unsafe" before the clean GUI appears. If the user closes the console, the app can be terminated; if the user leaves it, it is a persistent second window that looks like an error. After closing the GUI, "Press any key to continue" makes the app look like it has not closed.

**Recommendation:** Ship a quiet launcher that runs the GUI without a persistent console, and surface startup failures in a MessageBox or a readable log. A small VBScript or shortcut launcher can hide the console on success and show the captured PowerShell error on failure. If a console must remain for diagnostics, minimize it and state clearly what it is, and close it automatically on successful exit.

**Effort:** S to M. **Risk:** Medium, because hiding the console can hide startup errors if no replacement error surface is added.

### 2. Results presents two "Show folder" actions and two "Copy path" actions with different scopes (High)

**Evidence:** `06-results.png` shows "Copy paths" and "Show folder" in the group detail pane, and "Copy path" and "Show folder" again in the footer. The footer versions act on the report file or report folder; the detail versions act on the selected file. The access keys also collide: `&Open CSV` and `Cl&ose` both use O, `Copy &path` and `Copy &paths` both use P, and `Show &folder` appears twice with F. The user guides use "Show folder" for both the report folder (`read-the-csv.md`) and the selected file (`first-scan.md`).

**Why it matters:** The two actions look the same and sit on the same screen. A user who wants the selected file's folder can click the footer button and get the report folder instead. A user who wants the report path can click "Copy paths" and paste every duplicate path into an email. The near-identical labels make this a likely error, not a theoretical one. The duplicate access keys make keyboard access ambiguous, which conflicts with the design's own unique-key requirement.

**Recommendation:** Rename the report actions to unambiguous labels, for example "Show report folder" and "Copy report path", and move them next to the Report file row. Keep "Copy paths" and "Show folder" in the group detail, scoped to the selected group or path. Assign unique access keys across the whole results screen and add tooltips that state the scope. Add a source test that checks for duplicate access keys.

**Effort:** S. **Risk:** Low.

### 3. Group identity and the "no original" rule are under-explained on the results screen (High)

**Evidence:** The group table has one "File name" column, and the detail title uses the first path's file name (`Get-DupliViewGroupModels` takes `$firstRecord.FileName` and sorts paths by full path). Identical content can have different file names, but the screen never says so. Visually, the path pane only offers the "Double-click a path to open its folder" hint; the statement that the first path is not the original exists only in the Help dialog and an accessible description. The design's own copy rule, "These files have identical contents. Review them with the file owner", is not on the results screen.

**Why it matters:** A secretary can reasonably infer that all copies have the displayed name and that the first path is the "original". The first path is actually just the lexicographically first path, not the oldest, newest, or best copy. If the user opens Explorer and acts on that assumption, DupliView has not deleted anything, but the human may. The product's safety story depends on not implying an original.

**Recommendation:** Put one visible, neutral sentence in the path detail or group header: "These files have identical contents. Names and dates may differ. DupliView does not say which copy to keep; review them with the file owner." Label the group column "First file name" or "Example file name" if it must show one name, and consider listing distinct names in the detail when they differ. Keep the no-original wording out of the Help-only layer.

**Effort:** S. **Risk:** Low.

### 4. Coverage does not answer "which location failed, and is this report complete?" (High)

**Evidence:** `08-results-coverage.png` is a long table of counts. The warning model only says "1 selected location(s) were unavailable" and "N item(s) could not be fully read"; it does not name the location. `Get-DupliViewCoverageModel` adds a single "Requested locations" row with all paths joined into one cell, but no per-location status, and the cell is clipped in the screenshot. There is no positive statement when all locations were readable. The same screen mixes "Recorded", "Unknown", and "Saved" in the Value column.

**Why it matters:** The user's actual question after a multi-drive scan is "did it read my locations, and which one is missing?" The current screen answers with a count. The user cannot tell whether L:\ or the shared folder failed, cannot decide whether to ask IT, and cannot tell whether "Scan complete" means complete coverage. This is the most important trust gap in the product because the app is explicitly a coverage-sensitive report tool.

**Recommendation:** Add a plain summary above the table: "All 2 selected locations were read" or "1 of 2 locations could not be read: L:\". Add a per-location table with location, status, files read, exclusions, and errors. Keep the detailed counts below or behind an expander. Use "not read" or "unavailable" rather than "subtree". Show a positive all-clear when there are no warnings, so the user does not have to infer it from a zero.

**Effort:** M. **Risk:** Low, because the underlying root results and error records already exist.

### 5. Setup feedback can be silent or clipped (High)

**Evidence:** When a duplicate location is added, `Add-DupliViewShellSetupLocation` sets "That location is already selected." and then immediately calls `Update-DupliViewShellStartState`, which clears the validation label when the existing list is valid. The same pattern can clear an add-exception message. The validation label is a fixed 36-pixel, non-wrapping label, and the overlap warning is a fixed 38-pixel, non-wrapping banner. Long paths or two overlap warnings can be clipped. This is source-verified; the screenshots do not show an error or overlap state.

**Why it matters:** Start can be disabled with the reason cut off, or an add action can appear to do nothing. The user's next move is to click again, clear the list, or give up. The overlap warning is supposed to prevent double-counting confusion, but it may not be readable when it is most needed.

**Recommendation:** Use a persistent, auto-sizing, wrapping message area in the locations card. Do not clear a user-triggered message in the same event that adds a location; keep it until the next successful action. Mark the offending location row and select it when Start validation fails. Add a footer confirmation for duplicate adds. Test with long UNC paths and two overlapping roots.

**Effort:** S to M. **Risk:** Low.

### 6. The advanced summary and headline results still speak in scanner language (Medium)

**Evidence:** The collapsed summary says "Standard exclusions | Skip empty files | Minimum 0 MB". The advanced options say "Include Windows System files", "Office lock files", and "A hidden lock file is included by this option." The results headline says "Logical extra-copy size", "Files compared" is defined as "Same-size files whose contents were hashed successfully", and Coverage uses "hash failures", "unreadable subtree size", and "Eligible candidates". `README.md` calls the summary "plain-language", but "Standard exclusions" does not say what is excluded, and "logical extra-copy size" is not everyday office language.

**Why it matters:** The app asks the user to trust a report whose scope and headline number they cannot restate. A secretary may not know whether hidden files, system files, or Office lock files were included, or whether "14.4 MiB" is wasted space, extra copies, or free disk space. The careful avoidance of "waste" is correct, but the replacement phrase is too abstract.

**Recommendation:** Do a plain-language pass with outcome-first wording, while keeping precise terms in tooltips and Help. Examples: "Leaves out hidden files, Windows system files, and Office lock files by default"; "Estimated size of the extra copies, not free disk space"; "Files whose contents were checked"; "Files that could not be read"; "Scan completeness". Rename "Coverage" to "What was scanned" or keep "Coverage" with a plain subtitle. Do not introduce "waste", "recoverable", "original", or "safe to delete".

**Effort:** M. **Risk:** Low, provided the CSV schema and metric meanings stay unchanged.

### 7. Network path checks can freeze the window with no busy state (Medium)

**Evidence:** `Get-DupliViewPathAvailability` calls `Test-Path -LiteralPath` synchronously on the UI thread, and adding a location calls it immediately. The drive picker deliberately avoids querying network drives because that can block, but the add path does not. `README.md` acknowledges that adding or scanning a network path can wait for Windows. There is no wait cursor, "Checking..." status, or timeout.

**Why it matters:** Shared drives are the stated office environment. Adding a disconnected or slow share can make the whole window stop responding for many seconds. A non-programmer will conclude the app is frozen and may force-close it, possibly during setup or a scan.

**Recommendation:** Show a wait cursor and a "Checking L:..." or "Checking \\server\share..." status while validating. Better, add the location immediately with a "Checking" status and validate asynchronously with a timeout, then update to Ready or unavailable. Keep the UI responsive and provide a cancel or remove path.

**Effort:** M. **Risk:** Medium, because async validation adds state and error handling.

### 8. The minimum window and common laptop scaling leave settings below the fold (Medium)

**Evidence:** `11-setup-minimum-size.png` at 980x720 shows only the top edge of the Scan settings card and a thin scrollbar; the advanced options are not visible until the user scrolls. The shell sets a 1120x760 client size and a 980x720 minimum, while the design target was 960x680. At 150% scaling on a 1920x1080 display, the usable logical height is roughly 690 pixels, less than the 720-pixel minimum; at 1366x768 with 125% scaling it is worse. The repeated title, tagline, state heading, intro paragraph, and report-only text consume substantial vertical space on every state.

**Why it matters:** Office laptops are often small or scaled. The window can extend below the taskbar, and the advanced options, which are the settings that determine what is excluded, are hidden. Scrolling works, but a first-time user may not notice the thin scrollbar or may not know there is more.

**Recommendation:** Compress the shell: one title, one short tagline, remove the repeated title block from running and results, and reduce the intro paragraph. Target the documented 960x680 minimum or lower. Verify at 100%, 125%, 150%, and 200% scaling on 1366x768 and 1920x1080, and keep the footer actions always visible. If the window cannot fit, allow a compact header instead of clipping content.

**Effort:** M. **Risk:** Medium, because WinForms layout and DPI behavior need careful regression testing.

### 9. By location drill-down lacks an exact, visible filter state; folder drill can show other folders (Medium)

**Evidence:** `07-results-by-location.png` shows the table with no visible selected row while the "Show matching groups" button is present. For a folder drill, `DupliView.UI.ps1` sets the search box to the summary folder path; `Select-DupliViewGroups` uses a substring `IndexOf`, so `C:\Docs` also matches `C:\Docs2`. For a drive drill, the code uses the exact drive filter. The note says matching-path sizes overlap, but it does not mention that group counts also overlap, and "Matching-path size" does not explain that every copy is counted.

**Why it matters:** A user who clicks a location can see groups from a different, similarly named folder and not know why. After the drill, the only evidence of the active filter is a long path in the search box or a drive value in the combo. The By location numbers are easy to add together, even though the note says not to.

**Recommendation:** Add a dedicated exact location filter for drill-down, or match on the folder path boundary instead of arbitrary substring. Show an active filter chip or breadcrumb ("From: C:\Docs") with a clear reset. Make the selected row visible. Change the note to "Sizes and group counts overlap between locations. Each copy is counted. Do not add the rows." Add a tooltip to "Matching-path size".

**Effort:** S to M. **Risk:** Low for the filter and copy; medium if a new filter state is added to the results model.

### 10. Whole-drive scans have no in-app caution, and the first-run screen does not suggest a small test (Medium)

**Evidence:** The drive picker lets the user check a whole drive and add it with no warning about scan time or scope. The setup empty state says "Add a drive, folder, or network path to begin" and does not suggest starting with a small folder. The README and first-scan guide recommend a small test folder, but that advice is not in the app. The running screen has no ETA by design.

**Why it matters:** A secretary trying the tool for the first time may select C:\ or a whole shared drive because it is the most obvious choice. A multi-hour scan then looks stuck, and the user may cancel or force-close. The app already avoids fake ETAs; a static caution is compatible with that.

**Recommendation:** Add a one-line hint in the empty state or drive picker: "First time? Start with a small folder you know." When a whole drive is added, show a static note: "Whole drives can take a long time and may include system or application folders." Do not add an ETA or a fake progress percentage.

**Effort:** S. **Risk:** Low.

### 11. Add-location flows allow avoidable errors (Medium)

**Evidence:** The "Enter a folder or drive path" dialog accepts any text, closes, and only then shows "Not available" in the location list; there is no inline validation. The drive picker uses only checked rows: the help says "Check the drives you want to scan", but a user who highlights a row and clicks "Add selected" gets "Select at least one drive." The network drive status "Not checked" is not explained in the dialog.

**Why it matters:** The user has to recover from errors the app could catch before closing the dialog. The drive picker's checkbox convention conflicts with the common Windows pattern of selecting a row and pressing Add. "Not checked" can sound like a failure rather than "will check when added".

**Recommendation:** Validate the manual path inside the dialog, keep the dialog open on failure, and explain the expected form (folder, drive root, or UNC share). Accept the selected row as well as checked rows, or make a row click toggle the checkbox. Rename "Not checked" to "Will check when added" or add an inline explanation. Add a short "mapped drive or shared folder" hint near Enter path.

**Effort:** M. **Risk:** Low.

### 12. The optional error CSV is created but cannot be opened from the results screen (Medium)

**Evidence:** `ErrorReportPath` is stored in the results state and appears only as a Coverage row ("Error report: Saved") with the path in the detail cell. The results footer has no "Open error CSV" action, and the Coverage detail cell can be clipped. The README and skipped-files guide tell the user to look in the same folder.

**Why it matters:** The error CSV is the artifact that explains which files could not be read, which is exactly what a user needs to take to IT. Opting into it and then not being able to find it undermines the feature. A secretary may not be able to navigate to the report folder from a clipped path.

**Recommendation:** Add "Open error CSV" and "Copy error CSV path" actions next to the report actions when the file exists. Show the error CSV path in the Report file area, not only in Coverage. Keep the main Open CSV action primary.

**Effort:** S. **Risk:** Low.

### 13. Cancelled and failed states contain contradictions and can silently lose results (Medium)

**Evidence:** The cancelled results banner says "The scan was stopped on request. No complete report was confirmed by this run. Check the report folder if you are unsure." The footer simultaneously says "No report was created for this run." The cancelling text says "No report will be written unless the scan had already finished." In the report-write-failed state, the on-screen results exist but there is no "save to another folder" action, and New scan or Close discards the in-memory results without confirmation.

**Why it matters:** The user cannot tell whether a partial report exists, and the app gives contradictory instructions. If a long scan finishes but the CSV cannot be written, the only copy of the results is on screen; New scan or Close silently destroys it. That is a serious workflow loss even though no scanned files are touched.

**Recommendation:** Use one consistent statement: "No report was created for this run." Remove "unless the scan had already finished." Add a "Start new scan" action in the cancelled banner. If the report write fails, offer "Try saving to another folder" if feasible, and confirm New scan or Close when results exist but no report path does. Do not imply a partial report unless one actually exists.

**Effort:** S to M. **Risk:** Medium if a new save path is added; low for the copy and confirmation changes.

### 14. Help is a dense wall of text and omits the questions users will ask (Medium)

**Evidence:** `09-help-dialog.png` shows a single read-only text block with a scrollbar. The privacy and coverage sections are below the fold. The Help covers the happy path but not "a location does not show Ready", "the scan seems stuck", "the CSV is empty", or "where did my report go". Those answers exist in `docs/guides/troubleshooting.md`, but the app has no link to the guides.

**Why it matters:** In-app Help is the only help most users will open. If it is a long narrative that starts with the workflow and hides the safety and troubleshooting content at the bottom, it will not be read. The user then guesses or gives up.

**Recommendation:** Restructure Help into short task sections and a short FAQ, with safety and privacy near the top. Cover the top five failure states in plain language. Add "Open the user guide" links to the relevant `.md` files in the app folder. Keep the Close action and the readable text box, but reduce the line length and use headings. Consider making Help searchable only if the content grows.

**Effort:** M. **Risk:** Low.

### 15. The visual language reads as a tidy Windows 7-era utility, not a modern app (Medium)

**Evidence:** Across the screenshots, cards are etched `GroupBox` frames, buttons and tabs use classic WinForms chrome, the report-only badge is a bordered rectangle that looks like a read-only text box, summaries use ASCII pipe separators, the title bar uses a generic window icon, and the results screen has large flat gray areas. The large headings, whitespace, single primary button, and clear state separation are the modern parts.

**Why it matters:** A non-programmer may read the interface as old, internal, or unfinished. That affects trust in a tool that asks to read shared drives. "Modern" is not the same as "usable", but the brief asks whether it looks modern; on inspection, it does not.

**Recommendation:** Do targeted WinForms polish rather than a rewrite: replace etched GroupBox borders with flat 1-pixel separators or card borders using system colors, make the safety badge a text/icon strip rather than an input-looking box, use dot separators or separate labels instead of pipes, add a simple application icon, and align spacing and button hierarchy. Keep native controls, system colors, and high-contrast behavior. Do not custom-draw essential controls or migrate frameworks.

**Effort:** M. **Risk:** Low, provided the changes stay within native rendering.

### 16. The shareable CSV does not carry the settings and coverage context the UI shows (Medium)

**Evidence:** The CSV columns are `DuplicateGroup`, `GroupFileCount`, `RootScanned`, `DriveOrSource`, `FileName`, `FileExtension`, `FolderPath`, `FullPath`, `SizeBytes`, `SizeMiB`, `Hash`, `LastModified`, and `ExportedAt`. There is no scan-settings summary, no exclusion counts, and no coverage warning. Those exist only in the in-memory Coverage tab. The README calls the CSV the main output, and `PRODUCT.md` lists a human-readable summary export as deferred P2.

**Why it matters:** When the secretary emails the CSV to a manager or IT, the recipient cannot tell that hidden files, system files, Office lock files, empty files, or small files were excluded, or that a location was unreadable. The CSV looks complete even when the scan was not. This is a trust and handoff problem, not just a reporting nicety.

**Recommendation:** Generate a companion summary file at scan end (plain text or a second CSV) with requested locations and status, scan settings, counts, intentional exclusions, problems, warnings, and the report path. Mention it next to "Open CSV". Do not change the main CSV schema or column meanings without owner approval, because those are product invariants.

**Effort:** M. **Risk:** Medium, because it adds a new output artifact and must not break the no-overwrite or error-CSV behavior.

### 17. Comparing copies is harder than it needs to be (Medium)

**Evidence:** The path pane offers "Copy paths" for all paths in the group, but no "Copy selected path". The "Modified" column is a fixed 90 pixels and values are clipped in `06-results.png`; the ListView has no sort handler. The selected-path preview shows the full path, but not the full modified time.

**Why it matters:** Reviewing a group means comparing names, folders, and dates. A user who wants to send one path must select the text from the read-only preview or copy all paths. A user who wants the newest copy cannot sort by date and may miss it. This is the central review task after the scan.

**Recommendation:** Add "Copy selected path" and allow sorting by Modified (or show the full timestamp in the preview). Keep the neutral "no original" stance. Widen the Modified column or add a tooltip with the full date. Do not add an "open file" action; keep Explorer reveal as the only file action.

**Effort:** S to M. **Risk:** Low.

### 18. The user docs contradict the UI and each other in several places (Medium)

**Evidence:** `README.md` and `START HERE.txt` say to use "Enter path..." for a mapped drive, while `docs/guides/network-drive-scan.md` says to use "Add drives..." and select the mapped drive. `troubleshooting.md` lists "Not found" and "Not ready" statuses, but the location list actually shows "Not available" after a failed check. `first-scan.md` refers to a "Selected path box", but the UI has no visible label with that name. `read-the-csv.md` says "Show folder" opens the report folder, while `first-scan.md` says "Show folder" opens the selected file's folder.

**Why it matters:** The docs are the fallback when the UI is ambiguous. If the docs disagree with the UI, the user loses confidence in both. The mapped-drive contradiction is especially likely to cause a typo or a failed add, because the user may type `L:\` manually instead of selecting it from the drive list.

**Recommendation:** Reconcile the docs in one pass: use "Add drives..." for mapped drives, "Enter path..." for UNC paths that are not mapped, and the actual status strings. Give the path preview a visible label. Use distinct names for the two folder actions in both docs and UI. Add a documentation check to the release checklist that compares key labels and statuses against the source.

**Effort:** S. **Risk:** Low.

### 19. Minor polish and unit clarity (Low)

**Evidence:** Sizes use KiB and MiB, while office users and Windows Explorer use KB and MB. "Remove selected", "Clear all", and "Clear filters" stay enabled when there is nothing to act on. The setup screen repeats "DupliView", the state heading, a tagline, an intro, and a report-only badge, using vertical space that is scarce at the minimum size. "Path" is offered as a sort option, which is not a meaningful choice for most office users. "File name" and "Path" sort orders are useful, but "Largest extra size" and "Largest file" overlap conceptually.

**Why it matters:** These are small frictions individually, but they add to the impression of a technical tool. Unit mismatch can make a report look wrong when Excel shows MB and DupliView shows MiB. Enabled no-op buttons make the UI feel unresponsive.

**Recommendation:** Show "MB" and "KB" in user-facing text with a one-line note that these are binary units if precision matters, or show both. Disable actions that have no target. Remove the duplicated title block on running and results. Simplify the sort list to the choices a secretary will use, or add plain descriptions. Replace pipe separators with dot separators or separate labels.

**Effort:** S. **Risk:** Low.

## Prioritized UX plan

Ordered by trust impact per unit of risk. The first group is small, visible, and should be done before any broader polish.

1. **Fix results action scoping and access keys (Finding 2).** Rename the report actions, group them next to the report path, keep group actions in the detail pane, and assign unique access keys. This is the cheapest fix with the highest chance of preventing a wrong action.
2. **Explain group identity and no-original on the results screen (Finding 3).** Add one neutral sentence, and label the group file name as an example when names can differ. This directly protects the product's safety story.
3. **Make Coverage answer the user's question (Finding 4).** Add an all-clear or failed-location sentence, per-location status, and plain labels. Keep the detailed counts as secondary evidence.
4. **Fix setup feedback persistence and clipping (Finding 5).** Make the message row wrap and auto-size, stop clearing user-triggered messages, and mark the offending location. This removes a dead end when Start is disabled.
5. **Quiet the launcher (Finding 1).** Hide the console on success and show errors in a GUI or log. This is the first impression and the easiest trust win after the results fixes.
6. **Do the plain-language pass (Finding 6) with the Help restructure (Finding 14).** Rewrite the advanced summary, headline metrics, and Coverage labels, then use the same language in Help and the guides. This is the largest comprehension improvement.
7. **Add the missing output and failure actions (Findings 12 and 13).** Add Open error CSV, align cancelled copy, add a start-new-scan action, and confirm New scan or Close when results exist without a report.
8. **Fix By location drill exactness and visibility (Finding 9).** Use an exact location filter, show the active filter, and correct the overlap note.
9. **Add the whole-drive caution and first-run small-test hint (Finding 10).** Static text only; no ETA.
10. **Improve add-location validation and drive-picker selection (Finding 11).** Validate the manual path in the dialog, accept row selection, and explain "Not checked".
11. **Compress the layout and test scaling (Finding 8).** Reduce repeated header content, target 960x680, and test at 100%, 125%, 150%, and 200% on the office hardware.
12. **Polish the visual layer without changing the framework (Finding 15).** Flat cards, a badge that does not look like a text box, dot separators, an app icon, and consistent spacing.
13. **Add a companion scan summary for CSV handoff (Finding 16).** This needs owner approval because it creates a new output artifact. It is high value for sharing and auditability.
14. **Improve path comparison (Finding 17).** Copy selected path and sort by Modified.
15. **Reconcile docs and minor polish (Findings 18 and 19).** Do this with the copy pass so labels and screenshots stay consistent.

## What not to change

- **The report-only guarantee and its repetition.** The badge, footer, privacy line, and Help are doing real work for a cautious user. Keep them, even if they feel repetitive to the team.
- **The three-state flow and one primary action per state.** Setup, running, and results are the right model. Do not add a wizard, a permanent sidebar, or a second Start button.
- **The safe defaults and collapsed advanced options.** The default scan is the right scan for most users. Keep the advanced options available but out of the way.
- **Honest progress.** Keep the real phases, observed counts, elapsed time, "Not calculated yet", and the absence of a fake ETA or percentage. Do not add a progress bar that claims more than the scanner knows.
- **Neutral result language.** Keep "Extra paths", "Logical extra-copy size", and the non-recoverable caveat in substance, even if the wording becomes plainer. Never use "waste", "recoverable space", "original", "safe to delete", or "cleanup".
- **No cleanup or file actions.** Keep the app report-only. Do not add delete, move, rename, overwrite, or "keep this one" actions. Explorer reveal is the correct boundary.
- **Native WinForms controls and system colors.** Do not replace essential controls with custom-drawn cards, progress bars, or icons. Preserve keyboard, high contrast, and DPI behavior.
- **Cancel and close confirmation.** Keep the in-window Cancel scan, the "Cancelling..." state, and the close confirmation. Do not make Escape cancel a running scan.
- **The results master-detail and first-group selection.** Auto-selecting the first group and showing its paths immediately is good. Keep it.
- **The coverage categories and the "unknown, not zero" rule.** Preserve the separation of intentional exclusions, access errors, and unknown inaccessible sizes.
- **The privacy reminder and the no-telemetry, no-internet, no-admin posture.** These are differentiators for this audience.
- **The CSV schema and no-overwrite behavior.** Add a companion summary if needed, but do not silently change the main report columns or meanings.
- **The thorough documentation.** Keep START HERE and the guides. Improve them rather than replacing them with a single readme.

**Avoid as high risk or low value in this pass:**

- A WinUI, WPF, or web rewrite. It would not fix the copy and interaction problems and would risk the portable, no-install model.
- Custom-drawn controls or a themed skin. It would threaten high contrast, keyboard behavior, and DPI.
- Cleanup, automated "best copy" selection, or deletion. It contradicts the product promise.
- History, presets, or recent-location persistence in this pass. It adds privacy and scope questions and is already deferred.
- A fake ETA or percentage. It would reduce trust in the honest progress screen.
- Hiding warnings behind a single "OK" or a dismissible banner. The coverage state should remain visible.

## Open questions

1. **Do office users understand the three add-location choices?** I cannot tell without observation whether "Add drives", "Add folders", and "Enter path" map to their mental model, or whether one "Add location" entry point would be clearer. The mapped-drive documentation conflict suggests this is worth testing.
2. **Do users read Help or START HERE?** The help content is thorough, but I have no evidence about whether the target user opens it, reads the guides, or relies on the screen alone. This affects how much can safely live in documentation.
3. **Can users find the report after the app closes?** The default Reports folder is next to the app, which may be in Downloads or a network share. No user was observed trying to reopen a report later.
4. **What do "coverage", "extra path", "logical extra-copy size", and "MiB" mean to a secretary?** The plain-language recommendations are based on professional judgment, not user wording tests.
5. **How often do real office scans hit warnings?** A single locked file produces a coverage warning. If warnings are routine on shared drives, the "Scan complete with coverage warnings" state may become noise. This needs observation, not inference.
6. **Does the CSV get shared without the Coverage context?** If the CSV is the artifact that leaves the office, the missing settings and warning summary is a larger problem than it appears in the app. The answer depends on the office workflow.
7. **What are the target displays, scaling settings, and accessibility configurations?** Narrator, high contrast, 125%/150% scaling, and 1366x768 were not tested. The minimum-size and scaling findings need target hardware evidence.
8. **How long do real network checks and whole-drive scans take?** The UI freeze and scan-duration concerns are based on source behavior and documented limitations, not measured office shares.
9. **Does the duplicate-action ambiguity cause real errors?** The labels are objectively ambiguous. Whether users click the wrong one, and how often, needs observation.
10. **Would a visible "no original" statement change user behavior in Explorer?** The app cannot prevent a human from deleting a copy. Formative testing could show whether the current wording is enough.

## Confidence

**Verified by direct inspection:**

- All named screenshots, including the advanced, running, results, By location, Coverage, Help, and both minimum-size states, were inspected.
- `README.md`, `START HERE.txt`, all six guides, `docs/README.md`, and `docs/SCREENSHOTS.md` were read.
- The UI shell, setup, running, results, state, platform, and shared control source were inspected.
- The following source-level behaviors were verified: the persistent launcher console; the duplicate-add message being cleared; the fixed-height validation and overlap labels; the two "Show folder" and two "Copy path" actions; the colliding access keys; the Coverage model's count-only root warnings; the synchronous path availability check; the lack of an error-CSV action; the lack of a save-elsewhere path after report failure; the substring folder drill; and the minimum window size.
- The screenshots show the rendered UI at 1136x799 and 980x720. The docs images match the cycle-2 images.

**Professional judgment, not verified user behavior:**

- The severity ranking, the prediction that the duplicate action labels will cause wrong actions, the judgment that the console window looks untrustworthy, the judgment that the visual language is dated, and the estimate that the wording is too technical for a secretary.
- The scaling arithmetic for 150% on 1920x1080 and 125% on 1366x768. The arithmetic is sound, but the actual office hardware is unknown.
- The claim that a visible "no original" sentence would reduce inappropriate human action. That is a reasonable design expectation, not a tested outcome.

**Not verified:**

- Any behavior with a real office user. There was no formative usability test.
- Narrator, high contrast, keyboard-only navigation, or 125%/150%/200% DPI on target hardware.
- Real disconnected mapped drives, large shares, whole-drive scans, junctions, cloud placeholders, or long-running network latency.
- Whether Excel or another spreadsheet app is installed and associated with CSV files in the office.
- Whether the target office allows Explorer reveal, clipboard use, or opening CSV files under its security policy.

Overall confidence is high that the described UI and source behaviors exist, medium that the severity ranking matches real office impact, and low about accessibility and long-scan behavior without target hardware and user observation.
