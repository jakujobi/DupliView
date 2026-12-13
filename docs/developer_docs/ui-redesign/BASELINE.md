# Baseline: DupliView UI redesign

## Repository and branch

| Item | Value |
|---|---|
| Repository | `jakujobi/DupliView` |
| Working tree | `P:\repos\DupliView-ui` |
| Branch | `ui-ux-redesign` |
| Head | `188131490e4a13e5d05cd8b99dc4e5c66618829f` |
| Stacked base | `advanced-scan-options` at `1881314` |
| Filter code commit | `99e55a7d61f0266e92bd6fbfeae7fb978bbede18` |
| `main` at inspection | `434bfd35d60b3759a4d42df5830212c9f90f5998` |
| Filter PR | [#5](https://github.com/jakujobi/DupliView/pull/5), open, not merged |
| Working tree status | Clean |

The UI branch is stacked on the verified filter branch because the filter changes have not been merged to `main`. The evidence commit `1881314` adds only documentation and synthetic desktop evidence; production code is unchanged from `99e55a7`. When PR #5 is merged, this branch should be rebased or merged onto the updated `main` with tests, not force-pushed.

## Baseline environment

| Item | Value |
|---|---|
| Date | 2026-12-12 |
| OS | Windows 11 Education, build 26300 |
| Windows PowerShell | 5.1.26100.10248 |
| Pester | 4.10.1 |
| Display | Single interactive desktop session |
| Test data | Synthetic files under `C:\tmp\DupliViewBaseline` |

## Baseline test result

Command:

```powershell
Import-Module Pester -MinimumVersion 4.10.1
Invoke-Pester -Script .\tests\DupliView.Tests.ps1 -EnableExit
```

Result at `1881314`:

```text
Tests Passed: 74, Failed: 0, Skipped: 0, Pending: 0, Inconclusive: 0
```

Windows CI run [49028704695](https://github.com/jakujobi/DupliView/actions/runs/49028704695) reported 74 passed on the filter code at `99e55a7`.

## Source inventory

| File | Lines | Responsibility |
|---|---:|---|
| `DupliView.ps1` | 962 | Configuration, WinForms construction, event handlers, scan lifecycle |
| `src/DupliView.Core.ps1` | 1011 | Path normalization, enumeration, filters, hashing, grouping, async runner, CSV export |
| `tests/DupliView.Tests.ps1` | 1658 | 74 Pester tests: core, filters, paths, async, CSV, GUI source checks, docs, packaging, CI, safety |
| `tools/New-ReleasePackage.ps1` | 130 | Fixed release manifest and ZIP build |
| `Run DupliView.cmd` / `.bat` | 7 each | Portable launcher |
| `docs/` | 12 files | README, guides, screenshots, release docs |

The UI is monolithic. It builds one 960 x 720 form with a fixed vertical stack: header, location list, three option columns, status row, live log, and action bar. The scanner core is reusable, but progress is emitted as display strings and parsed back by the UI.

## Contracts to preserve

- Report-only operation. No scanned file is deleted, moved, renamed, modified, uploaded, or executed.
- CSV columns and order:
  `DuplicateGroup, GroupFileCount, RootScanned, DriveOrSource, FileName, FileExtension, FolderPath, FullPath, SizeBytes, SizeMiB, Hash, LastModified, ExportedAt`
- UTF-8 BOM, CSV quoting, report naming, numeric suffix on collision, no overwrite.
- Optional error CSV columns and no-overwrite behavior.
- SHA-256 default hash, size-before-hash grouping, path-based duplicate definition.
- Advanced filter defaults all off and exact precedence: System always requires System; Office lock requires Office even when hidden; ordinary Hidden requires Hidden; ordinary Hidden + System requires both.
- Minimum size and empty-file filters applied before hashing.
- Existing launcher, no-install distribution, no administrator rights, no network dependency.

## Baseline measurements

Synthetic fixtures created by `Measure-BaselinePerf.ps1` under `C:\tmp`.

| Scenario | Files | Duplicate pairs | Hashed files | Elapsed | Working set |
|---|---:|---:|---:|---:|---:|
| Startup to main window | 0 | 0 | 0 | 1.78 s | Not captured |
| Small scan | 1,000 | 100 | 202 | 1.20 s | 97.0 MB |
| Medium scan | 10,000 | 1,000 | 2,003 | 10.31 s | 153.6 MB |

The medium fixture uses unique file sizes for non-duplicate files, so only the duplicate pairs are hashed. These numbers are a local baseline, not a performance guarantee. A 100,000-file scan was not run at baseline; the results viewer will be measured separately with synthetic rows.

## Baseline screenshots

| Screenshot | State |
|---|---|
| [baseline-setup.png](screenshots/baseline/baseline-setup.png) | One synthetic location selected, default report destination |
| [baseline-completed.png](screenshots/baseline/baseline-completed.png) | Completed scan with counts, report path, and live log |

Synthetic data only. The screenshots contain no real office paths.

## Observed weaknesses

1. **No task-based flow.** Setup, progress, and results share one dense screen. The only meaningful result is a CSV path.
2. **No drive picker.** Users must know that `Add Folder` can select a drive root, or type a path manually. Whole-drive selection is not obvious.
3. **No validation before Start.** Start is enabled with no locations. Errors appear as modal message boxes after the click.
4. **Clipped controls.** The `Choose Folder` button overflows its group box, and the final report path is clipped in the status row.
5. **Large empty location list.** It occupies the largest area even when empty, pushing options and status down.
6. **Technical log competes with setup.** The live log is always visible and dominates the lower half.
7. **No results viewer.** Counts and a CSV path do not help a non-programmer find the largest groups or see both paths.
8. **No coverage model.** Errors, intentional exclusions, and unknown inaccessible subtrees are collapsed into one "skipped" number.
9. **String-based progress.** The UI parses display strings for phases and counts. Counts are not typed or testable as state.
10. **No DPI scaling declared.** The form lacks `AutoScaleMode`, so high-DPI behavior depends on default Windows scaling and may clip.
11. **Source-regex GUI tests.** The GUI tests inspect `DupliView.ps1` text. They must be updated when the UI is split into modules, and replaced or supplemented with behavioral tests.
12. **No privacy reminder.** Reports contain paths that may include staff names, but the UI does not warn before sharing.

## Risks carried into the redesign

- Whole-drive scanning follows the current `Get-ChildItem -Recurse -Force` behavior. Junctions, symlinks, mount points, cloud placeholders, hard links, and disconnected drives need controlled investigation. No semantic change is authorized without owner approval.
- The existing scanner deduplicates exact full paths across roots. Nested roots do not double-count files, but `RootScanned` attribution depends on root order. The new UI must warn about overlap and must not silently rewrite scope.
- Opening a CSV or output folder launches another program. This is intentional output access, not a scan action, and must use literal paths with no file execution.
- The current README says the app avoids open-folder shortcuts. The redesign adds explicit Open CSV and Show folder actions, so the README and safety guidance must be updated.
