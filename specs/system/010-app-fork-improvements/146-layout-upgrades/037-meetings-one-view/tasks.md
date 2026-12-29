---
title: "Tasks: Meetings has one view"
description: "The inventory, the new parts, the one page, the removal and the pictures."
trigger_phrases:
  - "meetings one view tasks"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/037-meetings-one-view"
    last_updated_at: "2026-12-27T00:00:00Z"
    last_updated_by: "mtg-builder"
    recent_action: "Built round 2 on the shared line part"
    next_safe_action: "Joined test run, drawing review, operator tries in the running app"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-mtg"
      parent_session_id: null
    completion_pct: 90
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Meetings has one view

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Inventory and shared parts

- [x] T001 Write the function inventory (`live/mtg/functions.md`). Verify: the file stands before any deletion.
- [x] T002 Move the preview width metrics to a neutral file (`meetings-pane-metrics.swift`).
- [x] T003 Add the shared transparent close button with its design system entry (`design-system/molecules/close-button.swift`).
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: The one page

- [x] T004 Add the week rules and the week timeline with join, live, capture mode, models and fold (`meetings-week.swift`).
- [x] T005 Add first use, scope and the panel state to the tree (`folders-tree.swift`).
- [x] T006 Rebuild the page with tools row, panel and folder facts (`folders-page.swift`, `folders-panel.swift`).
- [x] T007 Route every way in to the one page (`controller.swift`).
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Removal and pictures

- [x] T008 Remove Desk, Cards, Timeline and the by-date list with switch, shortcuts, tests and design entries.
- [x] T009 Draw the five states at 100 percent, states 1 and 3 at 150 percent, the smallest window and 1920 points. Repair what differs.
- [x] T010 Update the catalog and the playbook. Run `bash check.sh . 6`.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:phase-4 -->
## Phase 4: Second round, the shared line

- [x] T011 Merge `join-1225` and take its shared meeting line, close button and pane head forms. Remove the own week block and its styles.
- [x] T012 Stand the panel under the week timeline and remove the standing next line. Keep the live line only while a recording runs. Stand join, capture mode and models in the coming panel and the line menu.
- [x] T013 Raise the month picker over the page, neutral ring, boxed search, columns apart, Unfiled open first use, scoped back form in the bar, bordered panel actions.
- [x] T014 Remove the old day band pictures and the unread today rows setting. Remove the Cards fit helpers with no reader.
- [x] T015 Draw the eleven meetings states with the size and panel variants. Repair what differs.
<!-- /ANCHOR:phase-4 -->

---

<!-- ANCHOR:phase-5 -->
## Phase 5: Third round, the review repairs

- [x] T016 Merge `join-1225` first.
- [x] T017 Cover the search and list area with the panel on a narrow page, the week in sight over it.
- [x] T018 Cut the row title at the last letter that fits and give it the room before Join. Read past from the end time. Run every day divider to the foot of the strip.
- [x] T019 Align the search row, remove its second hairline, stand the folder title large with close groups, widen the People and Date columns, read Open folder in the bar while the folder panel stands open and strengthen the picker week band.
- [x] T020 Stand people, folder, last time and open tasks in the coming panel from the Calendar panel parts. Draw the hovered close cross and the unfolded no access week.
<!-- /ANCHOR:phase-5 -->

---

<!-- ANCHOR:phase-6 -->
## Phase 6: Fifth round, the two returning functions

- [x] T021 Merge `join-1225` first.
- [x] T022 Stand the first use welcome under the week in place of the search row, the column heads and the tree while the library holds no meeting. Keep the empty folder and the search states.
- [x] T023 Stand the calendar access line under the week in the words and action of the Calendar page, never while the access is unknown or given, folded away with the week.
- [x] T024 Draw meetings-12 and meetings-13 at 1440 by 900, at 150 percent and at the smallest window. Look at each picture and repair what differs. Run the joined suites.
<!-- /ANCHOR:phase-6 -->

---

<!-- ANCHOR:phase-7 -->
## Phase 7: Sixth round, the second design review

- [x] T025 Merge `join-1225` first.
- [x] T026 Read the folder panel next meeting from the coming calendar events of the folder, by the folder of the last meeting of each event series. Stand the fixture training event in Brennix Labs by its series.
- [x] T027 Decide the row title and Join in one rule: both at rest where they fit, the title room kept where they do not, the action over the row end where even the first letter needs the whole room.
- [x] T028 Keep Move in the bar for a chosen folder that can move. Draw the week bars as the shared chart bar. Give both panel heads one spacing. Draw the named states again, look at each beside its drawing and run the joined suites.
<!-- /ANCHOR:phase-7 -->

---

<!-- ANCHOR:phase-8 -->
## Phase 8: Seventh round, the review repairs and the owner additions

- [x] T029 Give light rows their calendar identity, status, source and pauses. Week, coming panel and folder facts match every meeting once.
- [x] T030 Tick the live clock on its own one second timeline. Hold one selection over row, week block and panel through the page state.
- [x] T031 Reconcile gone folders and meetings. Key the folder panel cache by every input and keep one entry.
- [x] T032 Read match counts and date choices from the full folders list. Make new folders in the place on screen. Clear the person filter at All meetings.
- [x] T033 Restore Command-T. Keep a stored older sort. Stand Date range and the fold in Actions, the fold also in Filter. Open older meetings by VoiceOver.
- [x] T034 Build the page content once per real change behind an input key. Folder names and colours come from dictionaries.
- [x] T035 Let the week row title take the whole row at rest. Join overlays its end under the pointer.
- [x] T036 Pin the week head right with Timeline and its eye. Hide empty days with one column button. Hang transparent button content over the page edge.
- [x] T037 Stand the Privacy note and the no-meetings line inside the list. Speak the saved recording and name it in the panel facts.
- [x] T038 Draw every named state at 100 and 150 percent, look at each beside the filed picture, run the suites and file the pictures.
<!-- /ANCHOR:phase-8 -->

---

<!-- ANCHOR:summary -->
## Verification Summary

T001 to T038 are checked. The suite results and the joined runs stand in `implementation-summary.md`. The drawing review and the operator answer stay open.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:notation -->
## Task Notation

| Prefix | Meaning |
|---|---|
| `[ ]` | Pending |
| `[x]` | Completed |

**Task Format**: `T### Description (file path). Verify: the named check.`
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [x] All tasks marked `[x]`
- [x] No blocked tasks remain
- [ ] Drawing review and operator answer
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:cross-refs -->
## Cross-References

[Specification](spec.md) · [Plan](plan.md) · [Acceptance](acceptance-criteria.md) · [Implementation summary](implementation-summary.md)
<!-- /ANCHOR:cross-refs -->

---

<!-- ANCHOR:protocol -->
## Verification Protocol

| Priority | Handling | Completion Impact |
|---|---|---|
| **[P0]** | HARD BLOCKER | Cannot claim done until complete |
| **[P1]** | Required | Must complete or get user approval |
<!-- /ANCHOR:protocol -->

---

<!-- ANCHOR:pre-impl -->
## Pre-Implementation

- [x] CHK-001 [P0] Function inventory stands before any deletion. Evidence: `live/mtg/functions.md`
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] Shared parts moved to neutral files before the old views were removed. Evidence: `meetings-pane-metrics.swift`
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [x] CHK-020 [P0] Joined suites ran on the final round. Evidence: `implementation-summary.md`
- [ ] CHK-021 [P1] Budget tests on the joined version
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No new network or credential path. Evidence: the page reads the local library only
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P0] Design system, catalog and playbook follow the page. Evidence: `bash check.sh . 6`
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

The phase keeps its records in the packet. Its pictures stand in the Meetings page folder of the design system.
<!-- /ANCHOR:file-org -->
