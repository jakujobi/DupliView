# Backlog status

Stable IDs from `06_Original_Design_Backlog.md`. Status is updated as implementation proceeds. "Baseline" means existing behavior is verified by the 74-test baseline. "Done" means implemented on `ui-ux-redesign` and covered by the 114-test suite, source inspection, or desktop evidence. "Partial" means the main behavior exists but a named evidence gap remains. "Deferred" means intentionally out of scope for this review candidate.

Branch status: `ui-ux-redesign` is stacked on the verified filter tip `1881314`. PR #5 is open and PR #6 is a draft. It is not merged and not released. Open review gaps are tracked in GitHub issues #7 through #12.

| ID | Priority | Status | Notes |
|---|---|---|---|
| DV-001 | P0 | Baseline | Report-only, portable, local, CSV contracts covered by tests. |
| DV-002 | P0 | Tested | Filter chain verified by the baseline tests and desktop smoke; filter PR #5 remains open. |
| DV-003 | P1 | Done | Setup, running, and results are separate views. |
| DV-004 | P1 | Done | 10pt system type, flat window-colored cards with separate headings, clear page titles, resizable layout, fill-width result columns, and compact detail mode at short heights. |
| DV-005 | P1 | Done | Empty location list, privacy reminder, disabled Start with footer guidance. Drag and drop is not implemented. |
| DV-006 | P1 | Done | Drive picker with path, label, type, status, and refresh. Network drives are not contacted while the list is built. |
| DV-007 | P1 | Done | Drives, folders, and manual paths can be mixed in one location list. |
| DV-008 | P0 | Done | Exact paths are deduplicated. Overlapping roots are kept and warned about. |
| DV-009 | P1 | Done | Status refreshes on setup entry and before start. Missing or unavailable locations block Start. |
| DV-010 | P1 | Done | Advanced settings are collapsed, summarized, and resettable. |
| DV-011 | P1 | Done | Attribute options have independent plain-language descriptions. |
| DV-012 | P1 | Done | Report folder is validated, the default is created lazily, the path is visible and copyable, and existing reports are not overwritten. |
| DV-013 | P1 | Done | Four real phases, observed counts, elapsed time, and honest "not calculated yet" states. |
| DV-014 | P1 | Done | Stop scan, stopping state, close confirmation, and stopped-results outcome; cancellation preserves a report already written by the worker. |
| DV-015 | P1 | Done | Technical log is behind `Show more details` on the progress screen, with a 40px preview always visible. |
| DV-016 | P1 | Done | Duplicate groups, extra paths, estimated extra copy size, and files compared, consistently using the hashed-file count. |
| DV-017 | P1 | Done | `Open CSV` is visible; `Show report folder` and `Copy report path` are under `More actions`, all explicit output actions. |
| DV-018 | P1 | Done | No duplicates, partial coverage, failure, stop, and report-write failure have separate messages. |
| DV-019 | P2 promoted | Done | Native grouped results grid with a master path list and selected-path preview. |
| DV-020 | P2 promoted | Done | Search, drive filter, sort, filtered versus global group count, and clear filters. |
| DV-021 | P2 promoted | Done | Copy group paths and reveal in Explorer with literal paths and existence checks. |
| DV-022 | P2 | Deferred | Subfolder or file-type filters require new scan semantics approval. |
| DV-023 | P2 | Deferred | Recent locations or presets are out of scope. |
| DV-024 | P0 | Investigating | Junction, symlink, mount point, hard-link, and alias policy needs controlled tests. No semantic change without owner approval. |
| DV-025 | P0 | Investigating | Cloud placeholder hydration risk is disclosed but not prevented or measured. |
| DV-026 | P1 | Done | Coverage separates scope, intentional exclusions, files that could not be read, and unknown files below inaccessible folders; partial roots show `Read with errors` and the verdict counts locations read completely. Output error-report state is also shown. |
| DV-027 | P2 | Partial | The view is virtualized and was exercised with 1,203 groups. Large-share scale and memory use are not measured. |
| DV-028 | P2 | Deferred | Presets are out of scope. |
| DV-029 | P2 promoted | Done | `By location` summarizes matching paths by drive or folder and can show the matching groups; folder drill-down uses an exact folder filter. |
| DV-030 | P2 | Deferred | Inventory comparison needs a separate engine and denominator design. |
| DV-031 | P3 | Deferred | Pause and resume are not implemented. |
| DV-032 | P2 | Deferred | Opening a previous CSV offline is not implemented. |
| DV-033 | P2 | Deferred | A separate human-readable summary export is not implemented. |
| DV-034 | P0 | Partial | Access keys, visual Tab order, accessible names and descriptions, no Escape-to-close, and minimum-size reachability are implemented. The work-area clamp is in and the close-action race is covered by tests. At 980x720 the five-row path list is verified; at 900x560 the results path list shows one row and setup scrolls. Narrator, high contrast, and scaled DPI are not tested on target hardware (issue #9). |
| DV-035 | P1 | Done | Two competing concepts, two screenshot-based review cycles, and five independent review reports are recorded in `DESIGN_REVIEW.md`. |
| DV-036 | P2 | Done | Setup has a path-privacy reminder and Help repeats the sharing caution. No redacted export in this candidate. |
| DV-037 | P2 | Deferred | The native viewer displays data safely; CSV formula handling is unchanged. |
| DV-038 | P2 promoted | Partial | Results are virtualized and location summaries exist. Scale is not proven beyond the synthetic 1,203-group run. |
| DV-039 | P3 | Deferred | Optional diagnostics are not implemented. |
| DV-040 | P1 | Done | Built-in Help covers setup, progress, results, coverage, report-only behavior, and privacy. |
| DV-041 | P2 | Investigating | Files changing mid-scan are still a known uncertainty. The UI does not claim a consistent snapshot. |
| DV-042 | P2 | Done | The results label says `Extra copy size` and explains that it is an estimate, not guaranteed recoverable storage. |
| DV-043 | P3 | Deferred | Low-impact or background mode is not implemented. |
