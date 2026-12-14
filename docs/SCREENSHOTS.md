# DupliView screenshots

DupliView uses three main states: choose locations, watch progress, and review results. The window title carries the product name; each state starts with one page title. Screenshots use synthetic test files and a temporary folder.

## Setup

The setup screen keeps scan locations, the report destination, and scan options together. The three advanced attribute options are unchecked by default.

![DupliView setup](images/dupliview-main-window.png)

## Advanced scan options

Advanced options stay collapsed until they are needed. Descriptions are written for people who do not work with Windows file attributes.

![DupliView advanced options](images/dupliview-advanced-options.png)

## Scan progress

The progress screen shows discovery, grouping, content comparison, and report writing as separate phases. Duplicate group counts are shown only when they are calculated.

![DupliView scan progress](images/dupliview-running.png)

## Completed scan

A completed scan shows duplicate groups, extra paths, logical extra-copy size, and files compared. The first group is selected so its paths are visible immediately. Matching paths have identical contents, but names and dates may differ, and no copy is marked as the original.

![DupliView completed scan](images/dupliview-completed-scan.png)

## Coverage

Coverage separates intentional exclusions from files that could not be read. It reports each scanned location as read or not read and names any unread root. An inaccessible subtree is unknown, not zero.

![DupliView coverage](images/dupliview-coverage.png)

## Help

The built-in help explains the workflow, results, coverage, and report privacy.

![DupliView help](images/dupliview-help.png)

## What this does not do

The interface shown here does not include cleanup actions. DupliView does not delete, move, rename, overwrite, upload, or modify scanned files.
