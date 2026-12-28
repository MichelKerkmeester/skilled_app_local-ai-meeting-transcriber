---
title: "Acceptance Criteria: Phase 8: Folders in one list"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived or superseded by a decision record."
trigger_phrases:
  - "folders in one list acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/008-folders-in-one-list"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Open rows stay Unmet for the reasons in the closure"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-008-folders-in-one-list"
      parent_session_id: null
    completion_pct: 85
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Phase 8: Folders in one list

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/008-folders-in-one-list`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given each way in, When used and then Back, Then the page opens and closes as described | `MeetingsNavigationTests` prints `issues 0` | Superseded | ADR-001 | 2026-12-27 |
| AC-002 | REQ-002 | Given a library with two nested folders, When both are opened, Then the rows stand in this order with their depths | `FolderBrowserTests` prints `issues 0` for the rows of an invented tree | Met | - | FolderBrowserTests passed in joined-36 tests-72.log, meetings-folder-browser-tests.swift:239 |
| AC-003 | REQ-003 | Given the page, When the list is built, Then Unfiled is first and a search for a meeting opens its folders | `FolderBrowserTests` prints `issues 0` | Met | - | FolderBrowserTests passed in joined-36 tests-72.log |
| AC-004 | REQ-004 | Given rows at three depths, When drawn, Then each column starts at one x | Picture run and `FolderBrowserTests` print `issues 0` | Met | - | FolderBrowserTests passed in joined-36 tests-72.log, pictures meetings-1.png and meetings-1-150.png stand in app/design-system/pages/meetings/screenshots/ |
| AC-005 | REQ-005 | Given a folder with six direct meetings, When opened, Then two meetings and one row for four stand under it | `FolderBrowserTests` prints `issues 0` | Met | - | FolderBrowserTests passed in joined-36 tests-72.log |
| AC-006 | REQ-006 | Given notes with two unchecked and one checked task, When shown here and in Desk, Then both say 2 open | `FolderBrowserTests` prints `issues 0` and `PerformanceBudgetTests` prints `issues 0` | Superseded | ADR-001 | 2026-12-27 |
| AC-007 | REQ-007 | Given the removal commit, When reverted alone, Then the old views are back and the Folders page still works | `FolderBrowserTests` prints `issues 0` and `grep -rnw TranscriberBrowserColumns app/native/sources` finds nothing | Superseded | ADR-001 | 2026-12-27 |
| AC-008 | REQ-008 | Given each row of the table, When tried, Then the action runs | `FolderBrowserTests` and `FolderMenuTests` print `issues 0` | Met | - | FolderBrowserTests passed in joined-36 tests-72.log and FolderMenuTests in tests-76.log |
| AC-009 | REQ-009 | Given notes changed since the preview was drawn, When a box is pressed, Then nothing is overwritten and the page says so | Tests with a store of their own print `issues 0` | Met | - | FolderBrowserTests passed in joined-36 tests-72.log, store tests in meetings-folder-browser-tests.swift use temporaryDirectory at :649 |
| AC-010 | REQ-018 | Given that stored text, When read, Then each place opens in Desk with its sort | `FolderBrowserTests` prints `issues 0` with a stored text that holds all three old values | Superseded | ADR-001 | 2026-12-27 |
| AC-011 | REQ-019 | Given the Meetings page, When Control Command 3 is pressed, Then nothing changes | `FolderBrowserTests` and `TranscriberActionPanelTests` print `issues 0` | Met | - | FolderBrowserTests passed in joined-36 tests-72.log and TranscriberActionPanelTests in tests-65.log |
| AC-012 | REQ-020 | Given the Folders page, When a meeting is dropped on a folder, Then it is filed | `FolderBrowserTests` and `FolderMenuTests` print `issues 0` | Met | - | FolderBrowserTests passed in joined-36 tests-72.log and FolderMenuTests in tests-76.log |
| AC-013 | REQ-021 | Given the removal commit, When the removed names are searched in sources, tests and design system, Then nothing is found | The build passes and the checkers print `violations=0` | Met | - | grep -rnw TranscriberBrowserColumns in app/native/sources, tests and app/design-system finds nothing (run 2026-12-28), tile-grid.swift and the columns-browser, folder-tile and tile-grid design folders are gone, joined-36 compiled every shard, checkers print violations=0 (run 2026-12-28) |
| AC-014 | REQ-010 | Given a chosen meeting and then a chosen folder, When drawn, Then each preview is the right one | Picture run and `FolderBrowserTests` print `issues 0` | Met | - | FolderBrowserTests passed in joined-36 tests-72.log, panel pictures meetings-8.png and meetings-9.png stand in app/design-system/pages/meetings/screenshots/ |
| AC-015 | REQ-011 | Given two open folders, When the person leaves and returns, Then both are open | `FolderBrowserTests` prints `issues 0` | Met | - | FolderBrowserTests passed in joined-36 tests-72.log |
| AC-016 | REQ-012 | Given a chosen meeting in an open folder, When Left is pressed twice, Then the folder is chosen and closed | `FolderBrowserTests` prints `issues 0` | Met | - | FolderBrowserTests passed in joined-36 tests-72.log |
| AC-017 | REQ-013 | Given a row of each kind, When read, Then the label holds those parts | `FolderBrowserTests` prints `issues 0` for the labels, tried by the operator with VoiceOver | Unmet | - | - |
| AC-018 | REQ-014 | Given each width and zoom step, When the layout is made, Then no name column is under its least width and no column is cut | `FolderBrowserTests` sweeps the widths and prints `issues 0`, pictures at three zoom steps | Met | - | FolderBrowserTests passed in joined-36 tests-72.log, width pictures meetings-1.png, meetings-1-150.png and meetings-1-1920.png stand |
| AC-019 | REQ-015 | Given the budget run, When the new step runs, Then no measure is higher than before | `PerformanceBudgetTests` prints `issues 0` with the numbers before and after | Unmet | - | - |
| AC-020 | REQ-016 | Given those states, When drawn, Then each is as described | Picture run prints `issues 0` | Met | - | ScreenshotPictureHostTests passed in joined-36 tests-59.log, state pictures stand in app/design-system/pages/meetings/screenshots/ and pages/folders/screenshots/ |
| AC-021 | REQ-017 | Given the documents, When the checkers run, Then they print zero violations | The picture run writes the new names and the checkers print `violations=0` | Met | - | convention, catalog anchor and playbook checkers print violations=0 (run 2026-12-28), picture run writes the names in app/design-system/pages/meetings/screenshots/ |
| AC-022 | REQ-022 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 008` | Superseded | ADR-001 | 2026-12-27 |
| AC-023 | REQ-023 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Met | - | DesignSystemManifestTests passed in joined-36 tests-4.log, DesignSystemCatalogTests passed in joined-36 tests-1.log |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Paperwork pass, 2026-12-28: FolderBrowserTests, FolderMenuTests, MeetingsNavigationTests, MergedMeetingsBrowserTests and FoldersTreeTests passed in joined-36, so the test criteria are Met. AC-001, AC-006, AC-007, AC-010 and AC-022 are Superseded by 037-meetings-one-view (ADR-001 in decision-record.md): the separate Folders page with Back and All folders, the Desk counts and the folders-1 drawing are gone with the one Meetings page. AC-017 stays Unmet (VoiceOver try by the operator). AC-019 stays Unmet (PerformanceBudgetTests failed in joined-36-speed). `drawing-check.py check 008` printed no check yet, RESULT: FAILED, for the superseded AC-022.
<!-- /ANCHOR:closure -->

---
