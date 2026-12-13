# Reference study

Inspected 2026-12-12. Public documentation and public screenshots were read locally. No third-party screenshot or asset is committed to the repository, and no confidential office content was used.

## Skills used

- `design:design`: loaded for redesign and app-flow framing. Its web-oriented output rules were adapted to a native WinForms desktop utility; no web framework was introduced.
- `ui-ux-pro-max`: queried for WinUI/native guidance and for forms/progressive-disclosure guidance. The useful results were inline validation, stable layout, and native control reuse. Web-specific palette and animation output was not applied.
- Manual visual inspection of TreeSize, WizTree, Czkawka, and PowerToys screenshots.

## References

| Source | What was inspected | Useful pattern | What not to copy | Adaptation to DupliView |
|---|---|---|---|---|
| [Microsoft progress controls](https://learn.microsoft.com/en-us/windows/apps/design/controls/progress-controls) | Determinate versus indeterminate guidance | Use determinate progress only when the operation has a known duration; use indeterminate when completion time is unknown; label the operation in text | A global percentage that pretends to cover discovery, hashing, and writing | Discovery and writing use indeterminate progress. Hashing uses a determinate bar only when processed and total candidate counts are known. No ETA. |
| [Microsoft inclusive design](https://learn.microsoft.com/en-us/windows/apps/design/accessibility/designing-inclusive-software) | Principles and practical steps | Prefer standard controls, support high contrast, honor system fonts and DPI, avoid color-only meaning, design a logical control hierarchy | Hard-coded colors and custom-drawn controls | Keep native WinForms controls, use system colors and fonts, set accessible names and descriptions, test high contrast and DPI. |
| [Microsoft Win32 accessibility best practices](https://learn.microsoft.com/en-us/windows/win32/winauto/accessibility-best-practices) | Programmatic access, keyboard, visual design | Every interactive element exposes name, role, state, and events; visible focus; logical tab order; no mouse dependence | Icon-only buttons, focus traps, silent state changes | Text labels on all actions, unique access keys, TabIndex order, focus moved to the first invalid field or new results heading. |
| [Microsoft high-DPI desktop guidance](https://learn.microsoft.com/en-us/windows/win32/hidpi/high-dpi-desktop-application-development-on-windows) | DPI awareness, scaling, testing | Declare DPI behavior and test at multiple scales; avoid fixed pixel assumptions | Assuming one scale factor | Set `AutoScaleMode = Dpi`, use layout containers and system fonts, test 100/125/150/200% where available. |
| [Nielsen Norman Group heuristics](https://www.nngroup.com/articles/ten-usability-heuristics/) | Ten heuristics | Visibility of system status, error prevention, recognition rather than recall, plain error recovery | Modal error after the fact, hidden scope, technical jargon | Inline validation before Start, visible selected scope, plain-language errors, clear state headings. |
| [NN/g progressive disclosure](https://www.nngroup.com/articles/progressive-disclosure/) | Two-level disclosure guidance | Show the few important options first; make the advanced control obvious; stay at two levels | A wizard with extra mandatory clicks, or a hidden second level | Advanced scan options collapse into one clearly labeled expander with a current summary. No wizard. |
| [TreeSize duplicate search](https://manuals.jam-software.com/treesize/EN/duplicate_file_search.html) | Search settings, empty state, status bar; screenshot `TreeSize-FileSearch_DuplicateFiles.png` | Clear search-path scope, an empty state that tells the user what to do, and status-bar counts | Ribbon density, tiny labels, deduplication actions | Selected scope list with full paths, a guided empty state, and a compact status line. No destructive operations. |
| [WizTree](https://diskanalyzer.com/) | Public screenshots of duplicate-file results | Dense result table, visible totals, fast filtering, clear scan status | Delete actions, "lost" language, extremely small text | Group table with size/copies/extra size, filter toolbar, and a qualified logical-bytes metric. |
| [Czkawka](https://github.com/qarmin/czkawka) | Public screenshots of duplicate results | Group header with count and size, indented paths for drill-down, visible selected group | Destructive buttons, "lost" wording, dark theme as a requirement | Master-detail group view: group row plus all paths, no original/waste/delete implications. System theme retained. |
| [PowerToys settings](https://github.com/microsoft/PowerToys) | Public settings screenshot | Settings cards with a label, description, and control; generous spacing; clear section hierarchy | Web-style custom toggles where native controls are more accessible | Use group boxes with heading, one-line description, and native checkboxes/numeric controls. |

## Design conclusions

1. **Novice-first, not wizard-first.** A single setup surface with clear scope, output, and one primary action is faster than a multi-step wizard. Advanced options are one level down, not a separate mandatory step.
2. **State separation is the main fix.** Setup, running, and results should be visually distinct. The current screen mixes all three and makes the live log the dominant element.
3. **Results are the product.** A report path is not enough. The results view must show groups, paths, sizes, and a qualified extra-copy estimate, with search and location drill-down.
4. **Native controls win.** WinForms standard controls provide accessibility, keyboard behavior, and high-contrast support. Custom drawing is reserved for no essential control.
5. **Truthful progress and metrics.** No fake percentage or ETA. Show actual phases and counts. Label logical extra-copy bytes as path-based and not guaranteed recoverable space.
6. **Safety language.** No "original", "waste", "delete", or "safe to remove". Identical contents do not prove which copy to keep. The report is for authorized human review.
7. **Privacy is part of the flow.** A short reminder that reports contain file paths belongs in setup and results, without blocking the task.

## Reference limitations

- The Microsoft documentation is authoritative for platform conventions, but WinForms does not expose every WinUI feature. The implementation uses WinForms-native equivalents.
- Third-party screenshots show different products with different duplicate algorithms and destructive features. They were used for layout and interaction patterns only, not as evidence of correctness.
- No external utility was downloaded or executed. No paid service, account, upload, or AI call was used.
