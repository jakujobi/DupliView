# DupliView screenshots

DupliView uses three main states: choose locations, watch progress, and review results. The window title carries the product name; each state starts with one page title. Body text is 10pt, sections are flat window-colored cards, and the footer keeps at most three visible commands plus `More actions`. Screenshots use synthetic test files and a temporary folder.

## Setup

The setup screen keeps scan locations, the report destination, and scan options together. The default summary says `Skips hidden, System, and Office lock files | Skip empty files | Minimum 0 MB`. The three advanced attribute options are unchecked by default.

![DupliView setup](images/dupliview-main-window.png)

## Advanced scan options

Advanced options stay collapsed until they are needed. Descriptions are written for people who do not work with Windows file attributes. The footnote explains that the defaults keep Windows System files, hidden files, and Office lock files out of the comparison.

![DupliView advanced options](images/dupliview-advanced-options.png)

## Scan progress

The progress screen shows discovery, grouping, content comparison, and report writing as separate phases. Duplicate group counts are shown only when they are calculated. A 40px technical log preview is always visible and expands to 220px with `Show more details`.

![DupliView scan progress](images/dupliview-running.png)

## Completed scan

A completed scan shows duplicate groups, extra paths, an estimated extra copy size, and files compared. The first group is selected so its paths are visible immediately. Matching paths have identical contents, but names and dates may differ, and no copy is marked as the original. At 1120x760 the report row, detail actions, and footer are all visible.

![DupliView completed scan](images/dupliview-completed-scan.png)

## Compact results

At 900x560, the four-metric block becomes a one-line summary, the filter count shortens, and the detail metadata and path hint collapse. The group grid and report row stay visible, and the path list scrolls.

![DupliView compact results](images/dupliview-compact-results.png)

## Minimum setup

At 900x560, setup scrolls through the three cards while `Start scan` and `More actions` stay visible in the fixed footer. At 980x720, the advanced toggle needs a small scroll.

![DupliView minimum setup](images/dupliview-minimum-setup.png)

## Coverage

Coverage separates intentional exclusions from files that could not be read. It reports each scanned location as `Read`, `Read with errors`, or not read, names any unread root, and states how many locations were read completely. Files below an inaccessible folder are unknown, not zero.

![DupliView coverage](images/dupliview-coverage.png)

## Help

The built-in help is six short sections plus Privacy: choose what to scan, choose the report folder, start the scan, review results, check coverage, and share the report safely.

![DupliView help](images/dupliview-help.png)

## What this does not do

The interface shown here does not include cleanup actions. DupliView does not delete, move, rename, overwrite, upload, or modify scanned files.
