# Visual design review

## Verdict

The redesign is materially clearer than a single crowded utility screen: setup, progress, and results have distinct headings, a visible primary action, and useful separation of scope, output, and findings. At the supplied 1120 × 760 screenshots it is orderly and legible. It does **not yet look especially current for Windows 11**, however. The visual language is still dominated by classic WinForms group-box outlines, square raised buttons, inset text fields, tab strips, and dense ruled grids. That is a respectable native utility, not a Fluent/WinUI appearance. The highest-value improvement is not to imitate WinUI with custom drawing; it is to reduce the amount of box-and-line chrome, improve hierarchy in the results and Help, and make the documented minimum-size layouts feel deliberate.

## What works

- **The workflow is easy to orient to.** `Choose what to scan`, `Finding duplicate files`, and `Scan complete` are prominent, state-specific headings. The empty setup screenshot (`screenshots/cycle-2/01-setup-empty.png`) pairs a clear empty-state hint with a disabled Start button and footer guidance; the selected setup (`02-setup-selected.png`) makes the chosen paths, type, and readiness visible.
- **The primary action reads clearly.** The blue `Start scan` and `Open CSV` buttons stand out from the standard controls in `docs/images/dupliview-main-window.png` and `docs/images/dupliview-completed-scan.png`. The action is in a consistent footer rather than competing with the body content.
- **Progress has a useful visual structure.** The phase list, current progress, observed counts, and elapsed time are separated into clear regions in `05-running-progress.png`. The source uses a determinate bar only when the hashing phase has processed and total counts, and otherwise uses marquee progress; the screenshots do not imply a global ETA.
- **The results work surface is substantially more useful than a report-path-only result.** The summary values, tabs, search/filter/sort, group table, and selected-group path list have distinct roles (`06-results.png`). `07-results-by-location.png` and `08-results-coverage.png` show the alternate views without adding a permanent navigation sidebar.
- **The safety and privacy language is present where it matters.** The report-only statement is persistently visible in the header; setup and results also warn that report paths may contain staff names. The help dialog repeats the sharing caution. These are important pieces of content, even where their visual treatment could be improved.
- **The implementation makes sensible native-control choices.** `DupliView.UI.Common.ps1` derives its base type from `SystemFonts.MessageBoxFont` and uses system colors; the main form sets DPI autoscaling. Those choices are preferable to a hard-coded theme or custom-drawn controls for this portable WinForms app. They are design intent, not proof of high-contrast, DPI, or accessibility behavior.

## Findings

### 1. Medium: Classic WinForms chrome still dominates the visual impression

- **Evidence:** Across `docs/images/dupliview-main-window.png`, `dupliview-advanced-options.png`, `dupliview-completed-scan.png`, and cycle-2 setup/results screenshots, sections are framed by thin GroupBox rules, ordinary actions have square raised borders, path fields have inset borders, and result tables use visible cell grids. `New-DupliViewCard` in `src/DupliView.UI.Common.ps1` creates a `GroupBox`; standard buttons and system-colored controls are used throughout. The blue primary action is the strongest modern accent, but the surrounding controls remain visually old-fashioned.
- **Why it matters:** The app is much better organized than a crowded legacy dialog, yet it can still read as a conventional older Windows utility rather than a considered Windows 11 desktop experience. Repeated outlines do most of the grouping work and compete with the content.
- **Recommendation:** Keep the WinForms control set and its native rendering. Reduce the number of nested/continuous outlines where grouping is already clear; rely more on consistent spacing, heading weight, and a restrained distinction between the form chrome and the white list/table work areas. If adjusting grid lines, use standard `DataGridView` properties and system-derived colors. Do not add hand-drawn rounded buttons, gradients, or a fake Mica/Fluent layer.
- **Effort:** Medium.
- **Risk:** Medium. Changes to system surfaces and grid styling need a high-contrast and DPI check; leaving controls native keeps the scope manageable.

### 2. Medium: The results summary gives every metric equal visual weight

- **Evidence:** In `docs/images/dupliview-completed-scan.png` and `screenshots/cycle-2/06-results.png`, `Duplicate groups`, `Extra paths`, `Logical extra-copy size`, and `Files compared` all receive the same large bold value treatment. In `src/DupliView.UI.Results.ps1`, each value is set to 19 points bold. At a glance, the scan denominator (`Files compared`) competes equally with the duplicate outcome and its estimates.
- **Why it matters:** This flattens the result hierarchy. A user looking for duplicate findings has no clear visual lead, despite `Duplicate groups` being the most direct answer to what the scan found.
- **Recommendation:** Keep all four facts and their explanatory text, but make `Duplicate groups` the lead result and visually subordinate the supporting measures. Consider presenting `Files compared` as smaller scope context near the subtitle, while retaining `Extra paths` and `Logical extra-copy size` as secondary measures. Use the existing system font family and avoid color-only distinctions.
- **Effort:** Low.
- **Risk:** Low to medium. The values are all meaningful; hierarchy should not imply that the extra-copy estimate is guaranteed recoverable space.

### 3. Medium: Help is a single long text field rather than scannable guidance

- **Evidence:** `docs/images/dupliview-help.png` and `screenshots/cycle-2/09-help-dialog.png` show the whole guide in one large bordered, scrollable text area. Its five numbered steps and privacy section use essentially the same type size and weight; the numbers and blank lines provide the only structure. `Show-DupliViewHelpDialog` in `src/DupliView.UI.Common.ps1` builds this as one multiline `TextBox`.
- **Why it matters:** The dialog reads more like a log or pasted note than purpose-built help. A user scanning for one task or the privacy explanation has to read through a uniform block, and the main ideas do not stand out.
- **Recommendation:** Keep the same content and native text behavior, but render each step with a short bold heading and a compact description in a vertically scrollable layout. Give Privacy its own clearly labeled final section. Preserve keyboard navigation, readable text selection if desired, and a visible scroll affordance; avoid replacing this with a WebView or decorative icons.
- **Effort:** Medium.
- **Risk:** Low to medium. A new scroll layout can behave differently at larger text settings, so verify it at the target DPI and with keyboard navigation.

### 4. Medium: The minimum-size states look compressed rather than intentionally compact

- **Evidence:** `screenshots/cycle-2/11-setup-minimum-size.png` shows the fixed footer while the content scrolls; only the top of `Scan settings` is visible at the bottom of the viewport. In `10-results-minimum-size.png`, the result table and detail pane are much shorter, the report path and wrapped privacy reminder consume more of the remaining space, and the footer actions sit close beside that two-line note. `src/DupliView.UI.Setup.ps1` uses an auto-scrolling content panel, while `src/DupliView.UI.ps1` reserves a fixed-height footer. The cycle-2 test report records that the minimum-size path list's third row is clipped.
- **Why it matters:** Scrolling is a reasonable WinForms compromise, and the primary actions remain visible, but the smallest documented state does not feel composed: optional settings are partly cut at the fold, and result browsing gets very little vertical room. This is a visual finish issue, not evidence that the controls are unreachable.
- **Recommendation:** Treat the minimum-height layout as a compact mode, not simply a smaller version of the default. Preserve the visible setup essentials and pinned Start action, but reduce nonessential vertical consumption or collapse secondary setup content when space is short. In results, protect the table/detail area and keep the privacy note from visually colliding with footer actions; let secondary metadata yield first. Do not simply lower the minimum size or remove scrollability without checking reachability.
- **Effort:** Medium.
- **Risk:** Medium. Height-aware layout changes must be checked at 96 DPI and at larger DPI/text scales; the current minimum-size screenshots are only one rendering condition.

### 5. Low: The report-only badge looks like a small input field

- **Evidence:** The header statement in the six `docs/images/` screenshots and cycle-2 setup screenshots is enclosed in a thin rectangular border with a gray control-like background. `New-DupliViewInfoBanner` in `src/DupliView.UI.Common.ps1` sets a fixed single border and is reused for the safety badge.
- **Why it matters:** This is a key reassurance, but its shape resembles a disabled field or button more than a non-interactive status label. Its visual treatment is stronger than the content needs and does not clearly match the header hierarchy.
- **Recommendation:** Retain the exact report-only statement, but style it as plain, non-interactive header text or a lightweight text callout. Keep it distinct from inputs without custom drawing or relying on color alone.
- **Effort:** Low.
- **Risk:** Low. Check wrapping at narrow widths so the statement remains visible and understandable.

### 6. Low: Some high-value helper copy is consistently demoted to muted text

- **Evidence:** Supporting labels such as the setup privacy reminder, report-folder explanation, progress location, and results definitions are gray and relatively small in the screenshots. `New-DupliViewTextLabel` in `src/DupliView.UI.Common.ps1` uses `SystemColors.GrayText` for muted labels, and the setup/result views use this for a number of explanatory lines.
- **Why it matters:** The hierarchy is generally clear, but some muted lines carry important operational or privacy guidance rather than optional detail. At the default screenshot size they are readable; the supplied images do not establish readability at larger DPI or with user-selected text settings.
- **Recommendation:** Keep muted text for secondary definitions, but promote essential status and privacy cues through placement, normal system text color, or weight rather than making all helper text equally faint. Continue deriving colors and type from Windows settings; do not hard-code a contrast palette.
- **Effort:** Low.
- **Risk:** Low to medium. System text colors are important to preserve for high-contrast and user theme behavior.

## Prioritized plan

1. **Quiet the repeated box-and-line chrome.** First pass should use spacing and clear section headings to reduce reliance on GroupBox borders, retaining native controls and system colors. This has the broadest visual impact with less risk than a custom theme.
2. **Give the result summary a clear lead.** Emphasize duplicate groups, retain the extra-path and qualified size measures as supporting results, and move files-compared context out of the four equally loud value blocks.
3. **Make Help scannable.** Separate existing copy into labeled steps and a privacy section, without changing the underlying guidance or introducing a new UI framework.
4. **Polish the minimum-height composition.** Revisit setup and results at the documented minimum size, prioritizing uninterrupted access to primary controls and usable result rows. Preserve scrolling for secondary content and verify with DPI/text scaling.
5. **Refine the safety badge and muted text hierarchy.** These are lower-cost finishing touches; keep both system-color-aware and non-color-only.

## What not to change

- Do not replatform to WinUI, WPF, or a web stack to chase visual fashion. This is a portable PowerShell 5.1 WinForms utility, and the screenshots show that native controls already support the intended workflow.
- Do not owner-draw essential controls, force rounded corners, hard-code an accent palette, or fake Fluent materials. That would add accessibility, theme, and DPI risk without solving the main hierarchy issues.
- Keep the setup / running / results separation, the one primary action per state, and the advanced-options summary. They are clear and help prevent the setup screen from becoming an all-options form.
- Keep the results table plus detail pane, the `By location` and `Coverage` tabs, and the explicit definitions of extra paths and logical extra-copy size. Dense tabular information is appropriate here; reduce visual noise without hiding useful data.
- Preserve report-only and privacy statements, truthful progress states, and the distinction between duplicate findings and a promise of recoverable storage. Do not make the UI feel more polished by weakening these explanations.
- Keep `SystemFonts` and `SystemColors` as the foundation. The screenshots support a review of the visible style, not a claim that accessibility and scaling have been fully validated.

## Open questions

- Do intended office users naturally prioritize duplicate groups, extra paths, or the logical size estimate? There is no user research in the supplied evidence to settle the results hierarchy.
- What minimum available desktop height and DPI/text scaling must be supported on target office hardware? The minimum-size screenshots show one compact rendering; the source does not prove behavior at 125%, 150%, or 200% scaling.
- How do the UI's muted labels, focus states, selected rows, and disabled controls look in high contrast and with Narrator? The review evidence does not test these modes.
- What do warning, no-duplicates, cancellation, and failure result banners look like in the actual rendered UI? The listed screenshots show a successful populated scan and coverage details, not each outcome state; source inspection alone is not a visual inspection of those states.
- Is a deliberately restrained native utility the preferred visual target, or is a more branded WinForms treatment desired? The current design direction prioritizes native behavior, but does not define how far to go in reducing classic control chrome.

## Confidence

- **Verified observations:** I inspected all six screenshots in `docs/images/` and all 11 screenshots in `docs/developer_docs/ui-redesign/screenshots/cycle-2/`, plus `src/DupliView.UI.Common.ps1`, `src/DupliView.UI.Setup.ps1`, `src/DupliView.UI.Running.ps1`, `src/DupliView.UI.Results.ps1`, and `src/DupliView.UI.ps1`. The cited headings, controls, data density, minimum-size compositions, and source-level layout choices are visible in those materials. The other design notes and test report were used to confirm the intended constraints and known minimum-size limitation.
- **Professional judgment:** Calling the control chrome dated relative to current Windows 11 Fluent/WinUI conventions, and recommending a more differentiated results hierarchy, are design judgments. They are not usability-test findings. The recommendations are scoped to conventional WinForms controls and do not assume WinForms can become WinUI trivially.
- **Limits:** This review inspected screenshots and source; it did not launch the app or test interactive, DPI, high-contrast, Narrator, or user-preference behavior. Confidence is high for the specific screenshot observations, medium for the visual-priority judgments, and low for claims about real-world readability, accessibility, or user preference beyond the evidence shown.
