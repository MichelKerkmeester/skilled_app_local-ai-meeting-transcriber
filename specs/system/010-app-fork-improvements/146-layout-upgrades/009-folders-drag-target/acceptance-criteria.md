---
title: "Acceptance Criteria: Phase 9: Folders drag target"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived or superseded by a decision record."
trigger_phrases:
  - "folders drag target acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/009-folders-drag-target"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Open rows stay Unmet for the reasons in the closure"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-009-folders-drag-target"
      parent_session_id: null
    completion_pct: 80
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Phase 9: Folders drag target

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/009-folders-drag-target`
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a drag of a meeting, When it runs, Then the source is faint and the plate shows its name | Picture run and `FolderBrowserTests` print `issues 0` Evidence: Picture 31e at 1120x660 shows the faint row and the plate. Tests written, not run. | Met | - | FolderBrowserTests passed in joined-36 tests-72.log, picture app/design-system/pages/folders/screenshots/31e-folders-drag.png stands |
| AC-002 | REQ-002 | Given each kind of source and target, When hovered, Then the outline, the line or the reason matches | `FolderBrowserTests` and `FolderMenuTests` print `issues 0` Evidence: Pictures 31e, 31f, 31g show outline, line and reason. `FolderDragRulesTests` written, not run. | Met | - | FolderBrowserTests passed in joined-36 tests-72.log and FolderMenuTests in tests-76.log, pictures 31e, 31f and 31g stand in app/design-system/pages/folders/screenshots/ |
| AC-003 | REQ-003 | Given each way a drag ends, When it ends, Then no hand stays | `DragHandCursorTests` prints `issues 0`, and the operator sees the hand in the installed app Evidence: `FolderDragSessionTests` written, not run. Operator try open. | Unmet | - | - |
| AC-004 | REQ-004 | Given each drop, When done, Then the store and the undo history match the present rules | `FolderBrowserTests` prints `issues 0` with a store of its own Evidence: `FolderDragSessionTests` written with a fixture store, not run. | Met | - | FolderBrowserTests passed in joined-36 tests-72.log, FolderDragSessionTests passed in tests-74.log with its fixture store |
| AC-005 | REQ-005 | Given a running drag, When Escape is pressed, Then nothing moved and the page stays | `FolderBrowserTests` prints `issues 0`, tried by the operator Evidence: Test written, not run. Operator try open. | Unmet | - | - |
| AC-006 | REQ-006 | Given a sprung folder, When the drop goes elsewhere, Then it closes | `FolderBrowserTests` prints `issues 0` Evidence: Test written, not run. | Met | - | FolderBrowserTests passed in joined-36 tests-72.log, FolderDragSessionTests passed in tests-74.log |
| AC-007 | REQ-007 | Given a drag, When it runs and ends, Then the bar words change and come back | Picture run prints `issues 0` Evidence: Pictures show Drop to move and Cancel esc. Test not run. | Met | - | ScreenshotPictureHostTests passed in joined-36 tests-59.log, pictures 31e to 31g stand in app/design-system/pages/folders/screenshots/ |
| AC-008 | REQ-008 | Given a chosen meeting, When moved by the menu, Then the result is spoken | `FolderBrowserTests` prints `issues 0`, tried with VoiceOver Evidence: Announcements built. VoiceOver try open. | Unmet | - | - |
| AC-009 | REQ-009 | Given Reduce Motion, When a folder springs open, Then nothing animates | `FolderBrowserTests` prints `issues 0` Evidence: Uses the reveal token under `TranscriberMotion.animation`. `FolderDragRulesTests.reduceMotionReveal` checks Reduce Motion gives no animation and motion uses the reveal token. | Met | - | FolderDragRulesTests passed in runs/joined/joined-mtg-proof2, folders-page-drag.swift FolderDropReveal |
| AC-010 | REQ-010 | Given each width and zoom step, When a drag hovers a folder, Then the words are not cut | `FolderBrowserTests` sweeps the widths and prints `issues 0`, pictures at three zoom steps Evidence: Pictures at 520, 1000, 1120, 1920 and zoom 150 and 200. | Met | - | FolderBrowserTests.dragWordsStayWholeAcrossWidths passed in runs/joined/joined-mtg-proof2, pictures 31e-folders-drag.png, 31e-folders-drag-150.png and 31e-folders-drag-200.png stand in app/design-system/pages/folders/screenshots/ |
| AC-011 | REQ-011 | Given a drag over 100 rows, When the target changes, Then only two rows redraw | `PerformanceBudgetTests` prints `issues 0` and a counter test shows the rows redrawn Evidence: `FolderDragSessionTests` counts the changed marks, not run. Budget not measured after. | Unmet | - | - |
| AC-012 | REQ-012 | Given the trial, When the hand is replaced by macOS, Then the own drag is built | The result of the trial stands in `implementation-summary.md` Evidence: No trial. The own drag was built, see the implementation summary. | Unmet | - | - |
| AC-013 | REQ-013 | Given a drag from the sidebar, When it runs, Then the plate is the one of the page | Picture run prints `issues 0` Evidence: Picture 31h and 23i to 23k. | Met | - | ScreenshotPictureHostTests passed in joined-36 tests-59.log, pictures 23i-sidebar-drop.png, 23j-sidebar-reorder.png and 23k-sidebar-blocked.png stand in app/design-system/pages/sidebar/screenshots/ |
| AC-014 | REQ-014 | Given the documents, When the checkers run, Then they print zero violations | The picture run writes the new names and the checkers print `violations=0` Evidence: Convention, catalog anchor and playbook checkers print violations=0. Changelog text is in the handover. | Met | - | convention, catalog anchor and playbook checkers print violations=0 (run 2026-12-28), drag pictures stand in app/design-system/pages/folders/screenshots/ |
| AC-015 | REQ-015 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 009` Evidence: Pictures taken. No reviewer and no operator answer yet. | Unmet | - | - |
| AC-016 | REQ-016 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record Evidence: Entries written. Manifest and catalog tests not run. | Met | - | DesignSystemManifestTests passed in joined-36 tests-4.log, DesignSystemCatalogTests passed in joined-36 tests-1.log |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Paperwork pass, 2026-12-28: FolderBrowserTests, FolderMenuTests, DragHandCursorTests, FolderDragRulesTests and FolderDragSessionTests passed in joined-36, so the test and picture criteria are Met. Proof pass, 2026-12-28: AC-009 is Met by FolderDragRulesTests.reduceMotionReveal and AC-010 is Met by FolderBrowserTests.dragWordsStayWholeAcrossWidths and the drag pictures at 150 and 200 percent. AC-003, AC-005 and AC-008 stay Unmet: each asks for a try by the operator (the hand in the installed app, Escape under a real pointer and VoiceOver). AC-011 stays Unmet: PerformanceBudgetTests failed in joined-36-speed. AC-012 stays Unmet: the system drag trial under a real pointer was never run, implementation-summary.md:52 records only that nobody could run it. AC-015 stays Unmet (`drawing-check.py check 009` printed no check yet, RESULT: FAILED, and the operator has not answered).
<!-- /ANCHOR:closure -->

---
