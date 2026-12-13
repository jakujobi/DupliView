# Decisions and open questions

## Decisions

| ID | Decision | Rationale | Status |
|---|---|---|---|
| D-001 | Build `ui-ux-redesign` as a stacked branch from `advanced-scan-options` at `1881314`. | The filter changes are not merged to `main`. The UI must include the verified filter behavior without mixing UI edits into the filter branch. | Decided |
| D-002 | Keep WinForms on Windows PowerShell 5.1. No WinUI, WPF, web, or runtime migration. | Preserves portable no-install distribution, existing launcher, and accessibility support of native controls. A framework migration is out of scope and high risk. | Decided |
| D-003 | Select Concept A, with Concept B's master-detail results and location drill-down. | Best novice flow, lowest implementation risk, one primary action per state. B's density is useful only for results. | Decided |
| D-004 | Use separate setup, running, and results views instead of a wizard. | Avoids mandatory extra clicks. The state heading and view switch provide orientation. | Decided |
| D-005 | Use native WinForms controls and system colors. Do not custom-draw essential controls. | Native controls provide keyboard, UI Automation, high contrast, and DPI behavior. Hard-coded colors break accessibility. | Decided |
| D-006 | Add typed progress events to the core while retaining the existing string messages. | The new UI needs phase and count state without parsing display strings. Existing tests and callers keep working. | Decided |
| D-007 | Keep the scanner and CSV export in `src/DupliView.Core.ps1`; split UI state, platform, results, and views into modules. | Isolates business rules from WinForms, makes state and metrics testable, and keeps the release manifest explicit. | Decided |
| D-008 | Keep results in memory for the native viewer; do not change the CSV schema or add a database. | The CSV remains the interoperable artifact. A new format would require versioning and approval. | Decided |
| D-009 | Drive selection is explicit. Never auto-select all drives. Capacity is optional and never a scan estimate. | Prevents accidental whole-machine scans and misleading workload claims. | Decided |
| D-010 | Preserve current scanner behavior for reparse points and cloud placeholders unless a controlled test proves a blocking hazard. Warn and disclose rather than silently changing semantics. | Semantic changes require owner approval. Whole-drive scanning increases exposure, so the UI must not claim complete coverage. | Decided, with investigation |
| D-011 | Allow explicit "Open CSV" and "Show report folder" actions with literal paths and existence checks. Never execute a scanned file. | The package requires output actions. The README's current no-open-folder stance must be updated and the actions kept clearly separate from scan behavior. | Decided |
| D-012 | Do not implement history, presets, CSV import, or a summary export in P1. | They are P2, add persistence and privacy concerns, and are not required for the first operator's core workflow. | Decided |
| D-013 | Preserve the 74 baseline tests. Add pure state/metrics tests and a desktop UI smoke harness. Update GUI source tests to read the combined UI modules and document the mapping. | Existing coverage is a floor, not a ceiling. Behavioral tests are stronger than source regex, but the baseline assertions must not be lost. | Decided |
| D-014 | Do not merge or release the UI branch. Open a draft PR only if the owner authorizes pushing. | The owner explicitly withheld merge and release authority. | Decided |

## Open questions

| ID | Question | Impact | Current plan |
|---|---|---|---|
| Q-001 | Does the office want whole-drive scans to follow junctions and symbolic links? | Could change scope, loop risk, and coverage. | Preserve current behavior, test a controlled junction, warn in coverage, and ask the owner before any semantic change. |
| Q-002 | Are cloud-only placeholders present on office drives? | Hashing can trigger downloads and change local storage. | Add a plain-language warning in coverage/advanced help. Do not claim prevention without a verified policy. |
| Q-003 | Is "Open CSV" acceptable in the office security context? | Launches the default CSV application. | Implement as an explicit button, not automatic. Keep "Copy report path" available. |
| Q-004 | Can real users participate in a formative usability test? | Validates the novice workflow. | Not available in this session. Use reviewer walkthroughs and label them non-user evidence. |
| Q-005 | Which DPI scales and Narrator/high-contrast modes can be tested without disrupting Raven? | Accessibility acceptance evidence. | Test available scales and settings; report unverified combinations explicitly. |
| Q-006 | Should nested roots be kept, removed, or flagged at Start? | Affects `RootScanned` attribution and user expectations. | Keep both roots and warn; core already deduplicates exact full paths. Do not silently rewrite scope. |

## Verified facts, assumptions, and uncertainties

**Verified facts**

- The baseline suite passes 74/74 at `1881314`.
- The baseline UI is a single 960 x 720 WinForms form with no results viewer or drive picker.
- The core emits progress as strings through a concurrent queue.
- CSV columns, encoding, naming, and no-overwrite behavior are covered by tests.
- The current UI clips the destination button and final report path at the tested size.

**Assumptions**

- The office operator can use a mouse and keyboard and has normal Windows file permissions.
- A native WinForms UI is acceptable and preferable to a web or WinUI rewrite for this release.
- Opening a CSV in Excel or another spreadsheet is an intentional output action, not a scan action.
- The default report folder remains `Reports` next to the app, with lazy creation.

**Uncertainties**

- Behavior of junctions, symlinks, mount points, hard links, and cloud placeholders on real office storage.
- High-DPI and Narrator behavior on the office hardware.
- Whether the office security policy allows launching Explorer or the default CSV application.
- Real-world performance on staff shares with millions of files.
