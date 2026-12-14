# Adversarial design review

## Verdict

**Not a release candidate for the stated office audience.** This is a safer, more coherent shell around the scanner, but the evidence shows an orderly native WinForms utility, not a convincingly modern or self-explanatory office workflow. The strongest release objections are not its square buttons: they are that the results surface can mislead people about which differently named files match and which location failed, several basic report actions are ambiguously named and duplicated, and the screens rely on terms like “eligible candidates” and “logical extra-copy size” to explain outcomes to nontechnical users. Accessibility is a stated requirement, not a demonstrated property: there are known minimum-size compromises and no direct Narrator, high-contrast, keyboard-only, or scaled-DPI verification. The candidate is meaningfully improved and has good safety instincts, but 79 passing tests and synthetic screenshots do not establish that its highest-stakes claims are understandable or accessible to the people expected to use it.

## Strongest objections

- **The evidence of a clean visual redesign is being overstated.** State separation and a blue primary button are real improvements. GroupBox outlines, standard WinForms tabs and raised buttons, gridded tables, and a boxed report-only badge still dominate. “Modern” is a subjective comparison, not a result established by screenshots, a reference study, or user evidence.
- **The most consequential results are not immediately interpretable.** The grid calls a group by one file name, while the paths can have other names; the UI does not explain that at the point of review. “Files compared” is described as same-size files hashed successfully, not all files under the selected locations. Coverage offers many counts but no readable per-location result that answers which share was incomplete.
- **It asks novices to configure and interpret scanner internals.** The defaults are sensibly safe, but the collapsed summary says “Standard exclusions” without naming them. The expansion exposes hidden/System/Office-lock options and a numeric MB threshold; Help is a long scrollable text block. Advanced controls are available, but not necessarily understandable.
- **The completion screen over-invests in analysis apparatus.** Four equal headline metrics, a search/drive/sort toolbar, a two-pane grid, and three result tabs appear before the user can confidently answer: what matched, what was missed, and where is my report? The location summary is useful, but it is not a first-pass novice explanation.
- **Accessibility and constrained-screen claims exceed the evidence.** Native controls and system colors are a sound starting point, not proof of accessibility. Results minimum-height has a path row clipped; setup at minimum height puts scan settings below the fold. No supported DPI, high-contrast, Narrator, or keyboard-only run is evidenced.

## Numbered findings with severity, evidence, why it matters, recommendation

### 1. High: The results UI can imply a single file name represents every matching copy

**Evidence:** The results grid uses a singular `File name` column. The group model sorts matching paths, then takes the first record's `FileName` as the group `FileName` (`src/DupliView.UI.State.ps1`, `Get-DupliViewGroupModels`); the detail heading repeats that name (`src/DupliView.UI.Results.ps1`, `Select-DupliViewGroupAtRow`). Contents can match even if filenames differ. The visible detail description says “matching paths,” but does not tell the user names and dates may vary or that the app does not designate an original. The no-original point is present in Help/accessibility metadata rather than as a visible instruction at the decision point.

**Why it matters:** A manager reviewing a group can mistake the first path's name for the identity of all copies or infer that the first listed path is the preferred/original version. The report-only boundary is not enough if results quietly invite a human to make that assumption in Explorer.

**Recommendation:** Put a concise, visible explanation beside the paths: identical contents do not establish a preferred copy; filenames and dates may differ; review with the file owner. Label the grid field `Example file name` or `One matching file name`, and show distinct names when the group contains more than one. Keep this neutral: do not identify an original or recommend deletion.

### 2. High: Coverage does not tell the operator which location was actually read

**Evidence:** `Get-DupliViewCoverageModel` provides aggregate requested/visited/unavailable counts, an all-paths `Requested locations` row, errors grouped by stage, and a generic unknown inaccessible subtree size. It does not build per-requested-root status/coverage rows. The screenshots show the Coverage grid full of technical counts, while warnings are counts, not a named failed location. The design says a coverage warning should link to Coverage, but a count alone cannot resolve which location needs attention.

**Why it matters:** In an office with multiple drives and shares, “1 selected location unavailable” does not tell the user whether to retry `L:\`, call IT about a UNC path, or trust a particular part of the report. The report's most important qualifier is not actionable.

**Recommendation:** Give a plain-language summary at the top of Coverage: `2 of 3 selected locations were read` and name every unavailable or incomplete root. Add per-location status and relevant errors beneath it. Distinguish unavailable root from a root that was entered but had inaccessible subfolders. Preserve detailed stage counts for support users, but make them secondary.

### 3. High: Duplicate report actions are ambiguous by both label and placement

**Evidence:** The results screenshot has `Copy paths` and `Show folder` in the group-detail pane, and `Copy path` and `Show folder` in the footer for the report. Source wires the footer actions to the report (`Show-DupliViewPathInExplorer` on report path; copy report path) and detail actions to selected duplicate files. Access keys collide: `Open CSV` and `Close` both use O; `Copy path(s)` both use P; `Show folder` appears twice. This violates the unique-key requirement in `DESIGN.md`.

**Why it matters:** The same words on the same screen invoke different targets. A user can copy all matching file paths instead of the report path, or reveal the report folder instead of a selected file folder. Keyboard users face the same ambiguity.

**Recommendation:** Rename report actions `Show report folder` and `Copy report path`, and group them next to the report-file path. Keep file/group actions explicitly scoped in the detail pane. Assign unique access keys and test those keys over the whole results view, not just within individual controls.

### 4. High: Accessibility is a design intention, not release evidence, and the screenshots expose a real constrained-size compromise

**Evidence:** `DESIGN.md` explicitly calls for 100%, 125%, 150%, and 200% checks, no essential controls clipped, and Narrator verification. `BACKLOG_STATUS.md` lists accessibility as partial. `DESIGN_REVIEW.md`/`TEST_REPORT.md` say Narrator, high contrast, and DPI were not tested. At minimum results size, the path list shows three rows with the third clipped; at minimum setup, advanced settings are below the fold. The app uses system colors, `AccessibleName` on many important controls, and `AutoScaleMode = Dpi`, but source presence does not prove the actual accessible tree, focus order, state announcements, or scaled layout.

**Why it matters:** An office user who needs larger text or keyboard/screen-reader access may encounter clipped work content or controls that appear accessible in code but fail in practice. The client profile specifically elevates these as requirements, so untested behavior is a release gate, not polish.

**Recommendation:** Do not claim accessibility preserved until run on target Windows/PowerShell with Narrator, keyboard-only navigation, Windows high-contrast themes, and 100/125/150/200% DPI or documented target scales. Verify focus transitions and screen-reader names/value/state for progress, result warnings, grids, and buttons. Fix any clipping at the actual supported minimum; explicitly document unavoidable content scrolling and ensure it is perceivable and keyboard reachable.

### 5. Medium: The visual system remains classic WinForms, so the “modern” claim is weak

**Evidence:** Across the screenshots, the sections are GroupBoxes with etched borders, standard square raised buttons, classic tab strips, inset text boxes, and ruled grids. The report-only banner is a thinly bordered, filled rectangle that resembles a field. System colors, a base-font-derived heading, and a blue primary button improve hierarchy, but do not substantially alter the conventional WinForms visual language. `New-DupliViewCard` creates a `GroupBox`; `New-DupliViewInfoBanner` applies a fixed single border.

**Why it matters:** A tidy layout can be easier to use without looking current. If the owner is using “modern” as evidence of successful redesign, the screenshots do not support that conclusion. Conversely, chasing WinUI styling with custom drawing would be a poor trade for a portable PowerShell 5.1 utility.

**Recommendation:** Describe the result accurately as a clearer native utility, not a modern Windows 11 visual experience. If visual modernization remains a release goal, make a restrained pass: remove redundant framing, distinguish status copy from inputs, improve spacing/heading hierarchy, and reduce grid chrome using native properties. Do not fake Fluent surfaces or replace system controls. Reassess with a stated visual benchmark and target Windows theme.

### 6. Medium: The core setup workflow still uses opaque or overly technical language

**Evidence:** The empty-state/start guidance says the report folder must be “writable.” The advanced summary says “Standard exclusions | Skip empty files | Minimum 0 MB”; it does not state which files are excluded. The details use “Windows System files,” “Office lock files,” “eligible candidates,” “same-size candidates,” “hash failures,” and `MB` without explaining precisely what a setting changes at the point of choice. The long Help text uses a single read-only multiline TextBox with scrolling.

**Why it matters:** The user is not choosing implementation parameters; they are deciding what data their office scan includes. The current language front-loads internals, makes it easy to overlook that hidden/System/Office lock files are excluded, and puts critical interpretation in a dense Help panel.

**Recommendation:** Rewrite in terms of consequences while retaining exact technical detail in Help/Coverage. The collapsed summary should name exclusions. State plainly what changes when hidden/system/Office temporary files are included. Make errors describe what to do rather than say “writable.” Restructure Help into scannable short task sections, with the report-only, inclusion/exclusion and privacy points near the top. Validate comprehension with a novice walkthrough rather than asserting plain-language success.

### 7. Medium: The results surface favors data exploration over a clear novice answer

**Evidence:** `06-results.png` presents four large metrics with equal typographic weight, a long subtitle, an extensive filter/sort row, a six-column virtual group grid, a detail pane, and three tabs. The metrics `Duplicate groups`, `Extra paths`, `Logical extra-copy size`, and `Files compared` all render at 19 pt bold. Search/filter/sort and virtualized master-detail are capable, but impose vocabulary and orientation costs before the user can answer basic questions.

**Why it matters:** The design risks optimizing for a builder who values feature coverage: each planned requirement has a visible control or metric. A secretary may not know which number matters, what “extra paths” counts, or whether “files compared” means the whole folder. A multi-tab analytical workspace is not inherently novice-first because it has one primary action per state.

**Recommendation:** Prioritize the user’s immediate questions: what groups matched, what was not read, and where the report is. Make duplicate groups the lead result; demote processing counts; explain `extra paths` with an example; keep the estimate caveat adjacent. Provide a plain-language status summary before analysis controls. Test task completion and interpretation with representative office users before adding further result controls.

### 8. Medium: Setup content and results navigation have proven small-window compromises

**Evidence:** Cycle-2 `11-setup-minimum-size.png` shows the report destination and most of Scan settings below the viewport at the stated minimum. `10-results-minimum-size.png` shows a small path area with the third row clipped; `TEST_REPORT.md` documents 82px path-list height. The setup uses a scroll panel, but the scrollbar is visually thin and not all content is visible. The shell minimum is 980x720, above `DESIGN.md`'s 960x680 target.

**Why it matters:** Scrolling can be a valid compromise, but the user must notice it and be able to operate it with keyboard/accessibility tools. The result detail pane has too little context for path comparison at a minimum that is supposed to remain supported. At scaled DPI, the current logical minimum may occupy more physical screen space and make this worse, but that is not measured.

**Recommendation:** Decide and document the actual supported minimum and target hardware before calling the layout responsive. Make the compact state intentional: preserve the location list, report destination, and Start affordance; ensure scroll affordance is obvious; make path names/date actionable without relying on a clipped row. Verify at target scale and display height. Do not merely lower minimum size.

### 9. Medium: Network-drive status checks can make a visible “ready” workflow look frozen

**Evidence:** `Get-DupliViewPathAvailability` calls `Test-Path` synchronously. It is called from location add and status refresh, including before Start / New scan, from UI event handlers. The drive enumeration deliberately avoids touching network drive readiness because querying disconnected network shares can block. The design/test docs acknowledge that a real unavailable mapped drive was not exercised and network add/scan can wait.

**Why it matters:** Shared and mapped drives are central to the stated office scenario. A UI that stops responding during a normal “Add” or “New scan” action does not meet the promised non-programmer workflow. The user may force-close a scan or believe the tool has failed; no busy status indicates whether to wait.

**Recommendation:** Treat network access as an expected slow operation. Add clear in-progress status and make validation responsive; ideally validate off the UI thread with cancellation/state handling. If that is outside this release, narrow the claim and provide an explicit “Windows may take time to check this path” warning at the point of action, then test a disconnected mapped drive and slow share on target Windows.

### 10. Medium: The visible completion evidence does not establish real-office scope or large-share suitability

**Evidence:** The synthetic scan used 2,417 files and 1,203 duplicate groups. The redesign claims multiple drives, network folders, and office-wide duplicate review, while the test report says whole-drive and very large-share performance are not measured; real unavailable drives, reparse points, hard links, cloud placeholders, and changing files remain open. The current run screenshot is synthetic and has no user test.

**Why it matters:** The UI is designed around potentially long scans on shared storage. A fast local fixture cannot establish the app stays usable, reports coverage correctly, or communicates expected delays and file-provider behavior on the actual use case. Also, users can interpret path-based duplicate estimates as storage reclaim even with caveats.

**Recommendation:** Before release, run controlled fixtures for the unresolved path/storage cases called out in `PRODUCT.md`, plus a representative large share and disconnected network root. Record limits and behavior. Keep “path-based estimate” and non-recoverability language adjacent to all size totals; do not claim office suitability based on the 2,417-file synthetic run.

### 11. Medium: The progress screen has information density without enough user-facing task meaning

**Evidence:** `05-running-progress.png` includes four phase rows, a progress bar, a dynamic status line, eight counters, a current location, elapsed time, and an expandable technical log. Labels include “Eligible candidates,” “Contents compared,” “Problems,” and “Duplicate groups”; during discovery, skipped is calculated as discovered minus candidates. This is honest in intent, but no evidence shows users understand the categories. The progress bar's accessible description is mostly the status text and may not expose a consistent processed/total value outside hashing.

**Why it matters:** Showing many counts can read as reassuring to engineers while burdening a novice with numbers that do not answer “is it working?” The screen’s truthfulness about progress is a strength, but status visibility is not automatically status comprehension.

**Recommendation:** Keep the truthful phases, elapsed time, cancel and no-fake-ETA behavior. Reduce headline counters to those useful while waiting; give an outcome-oriented status (“Looking through selected folders”, “Checking matching files”) with the technical counts demoted. Verify what the progress control exposes to Narrator in each phase and include the processed/total description when it exists.

### 12. Low: Native controls are a risk-reducing choice, not proof that the redesign is accessible or current

**Evidence:** The code uses WinForms controls, system colors and message-box font, and sets DPI autoscaling. It also assigns names to many controls. No direct accessibility-mode results are in the evidence. Several explanatory `Label`s are muted; visible access keys across results are not unique; focus is directed to the Tabs control rather than a tested results heading, despite the design's focus specification.

**Why it matters:** The argument “native controls preserve accessibility” is an assumption. The implementation may inherit keyboard behavior, but custom table layouts, visibility transitions, focus changes, virtualized rows and muted text still need end-to-end checks. Screen-reader output can differ from what source attributes suggest.

**Recommendation:** Separate the verified claim (“uses native WinForms controls and system-aware colors”) from the unverified claim (“accessible”). Verify focus on results, focus order, access-key uniqueness, selection visibility, high contrast, contrast of muted text, and screen-reader announcements. Avoid adding custom visuals until those checks pass.

## What would change my mind

- A moderated formative walkthrough with 3–5 non-programmer office users, explicitly labeled formative rather than representative research, showing they can choose a mapped drive and UNC folder, explain the defaults, distinguish file paths from the report path, interpret matching files with different names, identify incomplete locations, and open the intended CSV without coaching.
- Recorded interaction evidence for all outcome states: clean complete, warnings, no duplicates, cancelled, scan failure, report-write failure. Confirm no contradictory messages and that unsaved in-memory results are not silently lost.
- Accessibility evidence on supported Windows versions: keyboard-only completion, Narrator focus/name/state announcements, high contrast, and actual target DPI/text scaling at the supported minimum screen height. No essential row or action should be clipped or undiscoverable.
- A practical network/scale run on a representative share and unavailable mapped drive, with responsiveness, duration, cancellation, and per-root coverage observations. Test reparse points, cloud placeholders, file changes, and other documented safety uncertainties or explicitly scope them out.
- A clearly stated visual target and criteria. I would accept “modern enough for a native WinForms office utility” if a restrained chrome pass reduces boxiness without custom controls and the owner stops treating a clean layout alone as evidence of modernity.

## What to keep

- **Three states:** setup, running and results separate a crowded workflow into learnable steps. Do not replace this with a wizard or permanent workspace sidebar without evidence.
- **Report-only boundary:** the repeated assurance, no delete/move/rename behavior, and explicit human review are essential. Keep the privacy warning about paths.
- **Honest progress:** retain real phases, elapsed time, observed counters, a cancel state, and no invented ETA or global percentage.
- **Safe defaults and explicit scope:** no automatic all-drive scan, collapsed advanced settings, selected roots visible, overlap warning, and no-overwrite report output are valuable safety properties.
- **Results master-detail plus location and coverage views:** the capability is useful; simplify its framing and improve its explanation rather than discard it.
- **Native WinForms/system-aware foundation:** it fits the no-install PowerShell product constraint. Do not introduce a new framework or custom-drawn theme as a shortcut to visual polish.
- **Precise metric caveat and unknown-is-not-zero rule:** path-derived totals are not physical/recoverable disk savings; keep that distinction visible, not hidden in Help.
- **No unsupported “original” selection or automated cleanup:** those would create a substantially more dangerous product.

## Open questions

- What display sizes and Windows scaling settings are actually in the supported office environment? Is 980x720 a true minimum or an accidental replacement for the documented 960x680 target?
- What does “complete” mean to the owner for a requested root with subfolder access errors, cloud placeholders, or files changing during a run? How should those states be separated and named?
- Which office users will open only the CSV, and do they need scan settings and coverage context to travel with it? The summary export is deferred; the current screen context disappears when the UI closes.
- Are files with different names common enough to require listing all names or a strong warning, and what action follows a result review? No user workflow evidence is provided.
- Is a slow/frozen network check acceptable if explicit, or is responsiveness a release requirement for mapped shares? The current documentation discloses waits, but the product brief centers shared folders.
- Which disabilities/assistive technologies and theme configurations are in scope for “preserve native keyboard, accessibility, high-contrast, and DPI behavior as much as possible”?
- Does “modern” mean a visual resemblance to Windows 11 Fluent, or a current, low-friction native Windows utility? Those are different release goals and should not be conflated.

## Confidence

**Verified from inspected evidence:** I read the review brief, the 11 cycle-2 screenshots including both minimum-size states, the six user-facing screenshots referenced there, `PRODUCT.md`, `DESIGN.md`, `DESIGN_REVIEW.md`, `TEST_REPORT.md`, `BACKLOG_STATUS.md`, `REFERENCE_STUDY.md`, the related existing reviews, and the UI source modules. The evidenced UI includes classic native WinForms chrome; a fixed file-name identity in group rows; duplicated/similarly named report and file actions; aggregate coverage presentation; a scrollable setup at minimum size; a short results detail pane; a multi-count progress display; and native controls/system-aware colors. The test report documents 79 passing tests and desktop verification on synthetic fixtures, while also recording known accessibility, network, scale and path-handling gaps. The launcher source includes a visible PowerShell console and a `pause` after the GUI exits.

**Professional judgment, not user research:** Severity, claims that these issues are likely to confuse office users, and the judgment that the visual treatment looks dated are skeptical design assessments. No secretary or program assistant was observed, interviewed, or tested. I have not claimed user behavior that the evidence does not establish.

**Not verified:** I did not run the UI, test its keyboard or accessibility tree, use Narrator, switch high contrast, measure at target DPI, test network shares or large drives, or exercise the warning/failure/cancel states interactively. Confidence is high about the inspected source and supplied screenshots, medium about likely user-impact ranking, and low about actual user comprehension and accessibility until those checks are performed.
