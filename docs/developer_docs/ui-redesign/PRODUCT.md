# Product scope

## Audience and job

The first operator is a secretary or program assistant, not a programmer. The office has several drives, shared folders, and staff turnover. The job is to choose locations, scan for identical files, find concentrations of duplicated storage, see matching paths, and produce a trustworthy CSV report for authorized human review.

The operator must not need a command line, administrator rights, an account, an internet connection, or spreadsheet expertise for the primary flow. Excel remains supported through the existing CSV.

## Invariants

- Portable, no-install Windows 10/11 utility. Existing launchers and Windows PowerShell 5.1.
- Local and offline. No telemetry, uploads, external content requests, AI calls, account, or upload.
- Report-only. No delete, move, rename, overwrite, hard-link, deduplicate-in-place, attribute changes, permission changes, or cleanup of scanned files.
- Preserve duplicate definition, SHA-256 default, path normalization, overlap semantics, CSV columns, order, meanings, encoding, quoting, error CSV, and no-overwrite behavior.
- Advanced filter defaults off and exact precedence preserved.
- Whole drives, multiple roots, nested folders, mapped shares, and UNC paths remain possible. No automatic selection of all drives.
- No "delete this copy", "original", "waste", or guaranteed reclaimable space language.

## P0: release safety

- Preserve all baseline tests or map them explicitly.
- Read-only and CSV regression evidence.
- Path and filter edge cases.
- Truthful result metrics.
- Keyboard and accessibility.
- Actual desktop screenshots and tests.
- Investigate hard links, reparse points, cloud files, and network disconnects with controlled fixtures. Do not change scanner semantics without owner approval.

## P1: full core redesign

| ID | Requirement | Planned implementation |
|---|---|---|
| R1 | Setup | Separate setup view; Add drives, Add folders, Enter path; selected scope list with full paths and types; native drive picker; overlap warning; Start validation and inline errors. |
| R2 | Options | Readable report destination with Browse and Copy path; advanced expander with summary, descriptions, and Reset; preserve default folder and lazy creation. |
| R3 | Running | Separate running view; immutable settings snapshot; real phases; elapsed time; observed counts; nonblocking cancel; cancellation and close clarity; expandable technical details; no fake percent or ETA. |
| R4 | Results | Complete, complete with warnings, no duplicates, cancelled, failed, and report-write-failed states; scope, settings, elapsed, counts with definitions; open CSV, show folder, copy path, new scan; preserve valid primary report if optional error report fails. |
| R5 | Results viewer | Native read-only group list and path detail; sort by largest extra-copy bytes, name, count; search filename, path, extension, drive; filtered and global counts; copy paths; reveal in Explorer after existence check; no file execution or deletion. |
| R6 | Office prioritization | By drive and folder summaries using verified group/path rows; counts and matching-path bytes; drill into groups; explicit non-additive and path-based caveats; no ownership attribution. |
| R7 | Usability and support | Small built-in help and privacy reminder; no startup tour or mandatory history; update README, START HERE, guides, screenshots, packaging, tests. |

## P2: valuable office expansion, after P0/P1 are green

- Folder overlap analysis with explicit numerator and denominator.
- Open previous CSV offline, marked imported and potentially stale.
- Optional separate human-readable summary export.
- Optional subfolder or file-type filters only with new scan semantics approval.
- Optional local recent locations or presets, opt-in only.

## P3: deferred unless separately approved

Persistent checkpoints, pause/resume, cache/index, background scheduling, low-impact mode, full backup verification, cloud hydration controls changing defaults, algorithm/framework rewrite, duplicate cleanup, or automated disposition.

## Metric contracts

- Group with `n` matching paths of size `s`: logical extra-path bytes = `(n - 1) * s`. Sum once per group.
- Extra paths = sum of `(n - 1)`.
- Per-location matching-path bytes = sum of sizes of paths in that location for a group. These overlap across locations and are not additive reclaimable space.
- Hard-link identity is unknown unless verified. All extra-byte figures are path-based estimates, not physical or recoverable space.
- No percentages without a known denominator.
- Intentional exclusions, access errors, hash failures, and report-writing errors are separate categories.

## Success measures

On synthetic data, a novice can select two drives or folders, explain the default exclusions, start, cancel or finish, find the largest groups, explain matching versus recoverable storage, and open the report without instructions. A formative test with 3 to 5 nontechnical participants is desirable but not available in this session; reviewer walkthroughs must be labeled as non-user evidence.
