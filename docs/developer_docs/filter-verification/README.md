# Advanced scan options: Windows desktop verification

## Verdict

**PASS on the exact reviewed tip.** The eight advanced-option combinations, minimum-size and empty-file behavior, control locking, cancellation, and close confirmation were exercised on a real Windows 11 desktop through `Run DupliView.cmd`. Every scan produced the expected CSV groups and paths.

This is verification evidence, not merge approval. The filter branch still requires owner review and authorization before merge.

## Environment

| Item | Value |
|---|---|
| Date | 2026-12-12 |
| Operating system | Windows 11 Education, build 26300 |
| Windows PowerShell | 5.1.26100.10248 |
| Pester | 4.10.1 |
| Repository commit | `99e55a7d61f0266e92bd6fbfeae7fb978bbede18` |
| Launch method | `Run DupliView.cmd` (normal portable launcher) |
| Test data | Synthetic files only, under `C:\tmp\DupliViewFilterSmokeLauncher` |
| Test account | Local interactive desktop session, no administrator elevation |

The launcher run is the primary evidence. A second run using the same `powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File DupliView.ps1` command as the launcher produced the same matrix results; its log is included as `filter-smoke-direct.log`.

## Method

`Invoke-FilterSmoke.ps1` builds a disposable fixture, starts DupliView through the selected launch path, finds controls with UI Automation and Win32, clicks the real checkboxes, starts each scan, dismisses the completion message box, and reads the resulting CSV.

For each matrix case the harness asserts:

- The three checkbox states match the requested combination.
- The report file exists.
- The CSV header is unchanged.
- The set of file names matches the expected result.
- The group count and row count match the expected result.
- Every reported path is inside the fixture root.
- Every group contains exactly two paths.

The fixture uses known non-empty content, explicit Windows attributes, and separate fixture and report roots. No real office data was used.

## Fixture

| File | Attributes | Purpose |
|---|---|---|
| `visible.txt` | Normal | Ordinary visible duplicate; present in every case |
| `~$notes.txt` | Normal | Visible non-Office tilde file; present in every case |
| `hidden.txt` | Hidden | Ordinary hidden duplicate; only when Hidden is on |
| `system.txt` | System | Ordinary System duplicate; only when System is on |
| `both.txt` | Hidden + System | Only when both options are on |
| `~$Report.xlsx` | Hidden | Hidden Office lock; Office option overrides Hidden |
| `~$Locked.xlsx` | Hidden + System | Hidden System Office lock; requires both System and Office |
| `~$Visible.docx` | Normal | Visible Office lock; included when Office is on |
| `~$Upper.XLSX` | Hidden | Hidden Office lock with uppercase extension; extension matching is case-insensitive |
| `~$notes2.txt` | Hidden | Hidden non-Office tilde file; only when Hidden is on |
| `inside.txt` | Normal, inside a hidden directory | Visible file in a hidden directory; present in every case |
| `large.txt` | Normal, 1.2 MB | Minimum-size test |
| `small.txt` | Normal | Ordinary duplicate; present in every case |
| `empty.txt` | Zero bytes | Included only when Skip empty files is off |

The hidden directories `HiddenDirA` and `HiddenDirB` carry the Hidden attribute. Their visible `inside.txt` file appears in all eight combinations, which documents that a hidden directory does not by itself exclude a visible file.

## Matrix results

| Hidden | System | Office | Groups | Rows | Included file names | Result |
|---:|---:|---:|---:|---:|---|---|
| 0 | 0 | 0 | 5 | 10 | `~$notes.txt`, `inside.txt`, `large.txt`, `small.txt`, `visible.txt` | PASS |
| 1 | 0 | 0 | 7 | 14 | `~$notes.txt`, `~$notes2.txt`, `hidden.txt`, `inside.txt`, `large.txt`, `small.txt`, `visible.txt` | PASS |
| 0 | 1 | 0 | 6 | 12 | `~$notes.txt`, `inside.txt`, `large.txt`, `small.txt`, `system.txt`, `visible.txt` | PASS |
| 0 | 0 | 1 | 8 | 16 | `~$notes.txt`, `~$Report.xlsx`, `~$Upper.XLSX`, `~$Visible.docx`, `inside.txt`, `large.txt`, `small.txt`, `visible.txt` | PASS |
| 1 | 1 | 0 | 9 | 18 | `~$notes.txt`, `~$notes2.txt`, `both.txt`, `hidden.txt`, `inside.txt`, `large.txt`, `small.txt`, `system.txt`, `visible.txt` | PASS |
| 1 | 0 | 1 | 10 | 20 | `~$notes.txt`, `~$notes2.txt`, `~$Report.xlsx`, `~$Upper.XLSX`, `~$Visible.docx`, `hidden.txt`, `inside.txt`, `large.txt`, `small.txt`, `visible.txt` | PASS |
| 0 | 1 | 1 | 10 | 20 | `~$Locked.xlsx`, `~$notes.txt`, `~$Report.xlsx`, `~$Upper.XLSX`, `~$Visible.docx`, `inside.txt`, `large.txt`, `small.txt`, `system.txt`, `visible.txt` | PASS |
| 1 | 1 | 1 | 13 | 26 | `~$Locked.xlsx`, `~$notes.txt`, `~$notes2.txt`, `~$Report.xlsx`, `~$Upper.XLSX`, `~$Visible.docx`, `both.txt`, `hidden.txt`, `inside.txt`, `large.txt`, `small.txt`, `system.txt`, `visible.txt` | PASS |

All 64 matrix assertions passed. The CSV header stayed identical to the pre-change contract in every case.

## Additional desktop checks

| Check | Result |
|---|---|
| Minimum size 1 MB | PASS; only `large.txt` was reported |
| Skip empty files off | PASS; `empty.txt` was reported with the other expected files |
| Start Scan disabled during scan | PASS |
| Cancel Scan enabled during scan | PASS |
| Add Folder disabled during scan | PASS |
| Advanced checkbox disabled during scan | PASS |
| Cancel changes phase to Stopped | PASS |
| Start Scan re-enabled after cancel | PASS |
| Close while scanning shows confirmation | PASS |
| Application exits after confirming close during a scan | PASS |

## Screenshots

Synthetic data only. The report paths contain no user profile or repository path.

| File | State |
|---|---|
| [01-defaults.png](screenshots/01-defaults.png) | Default setup with the fixture root selected |
| [02-completion-all-on.png](screenshots/02-completion-all-on.png) | Completed scan with all three advanced options on |
| [03-controls-disabled.png](screenshots/03-controls-disabled.png) | Controls locked during the cancellation scan |
| [04-cancelled.png](screenshots/04-cancelled.png) | Cancelled state with Start Scan available again |
| [05-close-confirmation.png](screenshots/05-close-confirmation.png) | Close confirmation during an active scan |

## Evidence files

| File | Contents |
|---|---|
| [filter-smoke-launcher.log](filter-smoke-launcher.log) | Full output of the launcher-based run |
| [filter-smoke-direct.log](filter-smoke-direct.log) | Full output of the direct PowerShell command run |
| [Invoke-FilterSmoke.ps1](Invoke-FilterSmoke.ps1) | Reproducible desktop smoke harness |
| [GuiHelpers.ps1](GuiHelpers.ps1) | UI Automation and Win32 helpers used by the harness |

## Reproduce

Run from a normal interactive desktop session. The harness creates about 20,000 cancellation fixture files and removes nothing outside the evidence root.

```powershell
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File .\docs\developer_docs\filter-verification\Invoke-FilterSmoke.ps1 -RepoPath (Get-Location).Path -EvidenceRoot C:\tmp\DupliViewFilterSmokeLauncher -UseLauncher
```

Omit `-UseLauncher` to run the same command line as the launcher directly. The harness exits with code 0 only when every check passes.

## Automated suite and CI

```powershell
Invoke-Pester -Script .\tests\DupliView.Tests.ps1 -EnableExit
```

At `99e55a7` the local suite reported 74 passed, 0 failed. Windows CI run [49028704695](https://github.com/jakujobi/DupliView/actions/runs/49028704695) reported the same result on Windows Server 2025 with Windows PowerShell 5.1 and Pester 4.10.1.

## Limitations

- One physical machine and one Windows 11 build were tested. Other Windows 10/11 hardware, display scales, high contrast, and Narrator were not part of this filter gate.
- All data was synthetic and local. Real staff shares, mapped network drives, USB storage, cloud placeholders, reparse points, and hard links were not exercised.
- The harness uses UI Automation and Win32 automation. It is evidence for this build, not a substitute for manual review or the broader UI acceptance matrix.
- UI Automation reports a stale range for the `NumericUpDown` control, so the harness changes it with keyboard input and verifies the resulting scan behavior rather than trusting the pattern value.
- This evidence does not authorize merge or release.
