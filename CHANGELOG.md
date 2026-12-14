# Changelog

## Unreleased

- Added Advanced Scan Options for hidden files, Windows System files, and Office lock files.
- Filtered hidden, System, and Office lock files before size grouping and hashing.
- Detected Office lock files by the literal `~$` prefix plus an Office extension allowlist, with `.xlsx` included.
- Added Pester coverage for advanced scan filters, hashing exclusion, fixture integrity, async threading, and CSV schema preservation.
- Kept the report destination path readable by placing the Choose Folder button below it.
- Refreshed README and guide screenshots for the new Advanced Scan Options layout.
- Redesigned the GUI around setup, progress, and results views, with native WinForms controls and system colors.
- Added a drive picker for local, removable, and network drives; network drives are not contacted while the list is built.
- Added structured scan progress events for phases, observed counts, elapsed time, cancellation, and report completion.
- Added a virtualized results viewer with duplicate groups, path detail, search, drive filter, sort, and copy and reveal actions.
- Added By location summaries and a Coverage view that separates intentional exclusions, unreadable items, and unknown files below inaccessible folders.
- Added collapsed advanced settings with summaries and reset, a report-folder picker, a built-in Help dialog, and a path-privacy reminder.
- Split the UI into `src/DupliView.UI.*.ps1` modules while keeping the scanner and CSV contract in `src/DupliView.Core.ps1`.
- Added eight documented screenshots and updated the user guides, release checklist, and packaging manifest.
- Made the duplicate-group columns fill the available width and added compact results detail at short heights.
- Removed the separate wordmark and tagline header, leaving one page title per view.
- Gave report and group actions distinct labels and unique access keys, fixed the visual Tab order, and prevented Escape from closing the main window.
- Added the no-original statement, per-location coverage verdicts, and unread root names.
- Added a quiet launcher, `Run DupliView.cmd`, and kept `Run DupliView.bat` as the visible diagnostic launcher.
- Raised the base type to 10pt and replaced etched GroupBoxes with flat window-colored cards.
- Added a `More actions` menu for report, Help, and Close commands, leaving at most three visible footer buttons.
- Rewrote Help as six bold sections plus Privacy in a read-only RichTextBox.
- Added a 40px technical log preview that expands to 220px.
- Added a compact one-line results summary and a one-shot relayout pass for short windows.
- Clamped the opening window to the monitor work area and lowered the minimum size to 900x560.
- Replaced `logical extra-copy size`, `eligible candidates`, `contents compared`, and `hash failures` with plain-language labels, and made the default advanced summary name the skipped file types.
- Fixed duplicate overlap warnings when equivalent paths differing only by case or a trailing slash were selected.
- Made `Files compared` use the hashed-file count consistently in progress, completion, the results summary, and the results subtitle; the legacy readable-files message no longer overwrites it.
- Marked locations with traversal errors as `Read with errors` in coverage and reported how many locations were read completely.
- Preserved a duplicate report path when a scan cancellation arrives after the worker has already written the report, instead of claiming no report was created.
- Showed `Not available` instead of factual zero counts in coverage when no scan result exists, and stopped cancelled runs from warning that requested locations could not be read.
- Made folder drill-down in `By location` match the exact folder path instead of matching prefix-sharing folders such as `C:\Data\A` and `C:\Data\AB`.
- Aligned the drive picker help with its checked-or-highlighted selection fallback and its `Not checked` network-drive status.
- Documented the quiet `.cmd` wrapper and visible `.bat` launcher separately and expanded the production safety scan to all UI modules and the launcher wrapper.
- Added regression coverage for closing during a scan, window work-area clamping, cancellation with and without a saved report, report-write failure with retained in-memory results, CSV comma/quote/Unicode round-trips, error-report no-overwrite behavior, coverage errors and unavailable counts, package manifest contents, and user-documentation label consistency.
- Expanded the Pester suite from 74 to 114 tests, including UI state, progress, results, setup validation, drive records, help, keyboard access, coverage detail, compact layout, cancellation, close handling, CSV fidelity, packaging, and documentation checks.
- Reconciled the guides and release docs with the current `Show more details` and `More actions` labels, added path-privacy guidance to sharing docs, and replaced published-version packaging examples with the next-version example.

The UI redesign is a review candidate on the `ui-ux-redesign` branch, stacked on PR #5. It is not merged and not released.

## 0.2.0 - 2026-06-22

- Fixed CI test failure reporting by running Pester with `-EnableExit`.
- Fixed scan path normalization for bare drive letters and non-file-system provider paths.
- Added export-folder writability validation before scans begin.
- Added scan cancellation from the GUI.
- Added current GUI screenshots to the README and documentation set.
- Added a repeatable release packaging script that creates a ZIP and SHA-256 checksum.
- Added maintainer docs for checksum verification and the release process.
- Hardened async scan progress queue handling for Windows PowerShell 5.1.
- Hardened default report-folder creation for paths with wildcard characters.
- Throttled hash progress logging and stopped counting failed hashes as successfully hashed.
- Hardened release packaging tests around cleanup path boundaries.
- Fixed stale status/log behavior after failed scan-start validation.
- Fixed invalid hash algorithm handling so configuration errors fail the scan.
- Fixed duplicate grouping to keep file sizes separate even if hashes collide.
- Fixed report filename validation to prevent path traversal outside the export folder.
- Fixed CSV export encoding consistency and exclusive report file creation.
- Renamed the binary size report column from `SizeMB` to `SizeMiB`.
- Improved live status and hashing progress messages.
- Expanded regression tests for core, GUI, CI, docs, CSV export, and safety-scan behavior.

## 0.1.0 - Initial development

- Initial DupliView project structure.
- Added PowerShell GUI.
- Refreshed the GUI with grouped sections, scan options, live status, and background scanning.
- Added duplicate detection by size + SHA-256 hash.
- Added CSV report export.
- Added report-only safety policy.
- Added launchers.
- Added tests.
- Added GitHub Actions test workflow.
- Updated documentation for the refreshed GUI.
- Added tutorials, troubleshooting, release, and contributor guides.
- Added coworker start-here guide.
