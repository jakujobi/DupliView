# Backlog status

Stable IDs from `06_Original_Design_Backlog.md`. Status is updated as implementation proceeds. "Baseline" means existing behavior is verified by the 74-test suite. "Planned" means in scope for P1 but not implemented yet. "Promoted" means the original P2 item is required for the first office operator.

| ID | Priority | Status | Notes |
|---|---|---|---|
| DV-001 | P0 | Baseline | Report-only, portable, local, CSV contracts covered by tests. |
| DV-002 | P0 | Tested | Filter chain verified by 74 tests and desktop smoke; PR #5 open. |
| DV-003 | P1 | Planned | Separate setup, running, and results views. |
| DV-004 | P1 | Planned | Clear hierarchy, readable typography, native controls, resizing. |
| DV-005 | P1 | Planned | Guided empty state; drag/drop only if reliable. |
| DV-006 | P1 | Planned | Native drive picker with labels, types, readiness, refresh. |
| DV-007 | P1 | Baseline partial | Folders and manual paths work; redesign will add drives and clearer mixing. |
| DV-008 | P0 | Baseline partial | Exact paths deduplicated; nested roots need warning and attribution documentation. |
| DV-009 | P1 | Planned | Refresh and validate unavailable roots. |
| DV-010 | P1 | Planned | Collapsed advanced settings with summary and reset. |
| DV-011 | P1 | Planned | Plain-language independent filter descriptions. |
| DV-012 | P1 | Baseline partial | Output folder validation, lazy default, no overwrite work; redesign adds readable path and copy. |
| DV-013 | P1 | Planned | Real phases, elapsed time, truthful progress. |
| DV-014 | P1 | Baseline partial | Cancel and close confirmation work; redesign adds cancelling state and terminal clarity. |
| DV-015 | P1 | Planned | Technical log behind an expander. |
| DV-016 | P1 | Planned | Groups, extra paths, logical extra-copy bytes, coverage. |
| DV-017 | P1 | Planned | Open CSV, show report folder, copy path. |
| DV-018 | P1 | Planned | No duplicates, partial coverage, failure, output failure states. |
| DV-019 | P2 promoted | Planned | Native grouped result viewer. |
| DV-020 | P2 promoted | Planned | Search, sort, filter with filtered versus global counts. |
| DV-021 | P2 promoted | Planned | Copy paths and reveal in Explorer with existence checks. |
| DV-022 | P2 | Deferred | Optional subfolder or file-type filters require new scan semantics approval. |
| DV-023 | P2 | Deferred | Recent locations or presets are opt-in and out of P1. |
| DV-024 | P0 | Investigating | Junction, symlink, mount point, hard-link, and alias policy needs controlled tests. No semantic change without approval. |
| DV-025 | P0 | Investigating | Cloud placeholder hydration risk. No claim of prevention without a verified policy. |
| DV-026 | P1 | Planned | Coverage breakdown: exclusions, inaccessible roots, hash failures, output errors. |
| DV-027 | P2 | Planned | Measure scale; targeted fixes only if essential. |
| DV-028 | P2 | Deferred | Presets are out of P1. |
| DV-029 | P2 promoted | Planned | By drive and folder matching-content summaries. |
| DV-030 | P2 | Deferred | Inventory comparison needs a separate engine and denominator design. |
| DV-031 | P3 | Deferred | Pause/resume and checkpoints. |
| DV-032 | P2 | Deferred | Open previous CSV offline, marked stale. |
| DV-033 | P2 | Deferred | Separate human-readable summary export. |
| DV-034 | P0 | Planned | Keyboard, focus, Narrator, high contrast, DPI, long labels and paths. |
| DV-035 | P1 | In progress | Two concepts produced; two actual screenshot critique cycles pending. |
| DV-036 | P2 | Partial | Privacy reminder planned in setup and results; no redacted export in P1. |
| DV-037 | P2 | Deferred | Native viewer displays data safely; CSV formula handling unchanged. |
| DV-038 | P2 promoted | Planned | Scalable results and drive-by-drive summaries. |
| DV-039 | P3 | Deferred | Optional diagnostics. |
| DV-040 | P1 | Planned | Small built-in help and privacy guidance. |
| DV-041 | P2 | Investigating | Files changing mid-scan; report uncertainty rather than false duplicates. |
| DV-042 | P2 | Planned | Label logical path-based bytes, not physical reclaimable space. |
| DV-043 | P3 | Deferred | Low-impact or background mode. |
