---
title: "Tasks: People and Dictionary panels"
description: "The shared parts, both panels, the rows, the own fields, the Timeline, the speed repair and the pictures."
trigger_phrases:
  - "people and dictionary panels tasks"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/039-people-and-dictionary-panels"
    last_updated_at: "2026-12-27T00:00:00Z"
    last_updated_by: "ppl-builder"
    recent_action: "Listed the tasks"
    next_safe_action: "Build in the order of the plan"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-ppl"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: People and Dictionary panels

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Shared parts and widths

- [x] T001 Write the packet with the function inventory
- [x] T002 Add the shared transparent close button with its design system entry
- [x] T003 Add the people and dictionary panel width ids
- [x] T004 Add both panel widths, dividers and remembered widths
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Heads, rows and own fields

- [x] T005 Move Edit, Save and Cancel to both panel heads and remove the foots
- [x] T006 Make the Details rows and the word rows full-width buttons, labels on one line
- [x] T007 Add own fields per group with the question before removal and the undo line
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Timeline, speed and pictures

- [x] T008 Build the week Timeline with jumps, search and the month picker over one range read
- [x] T009 Measure the Add press and the change of person on 60 people and 300 meetings, repair the cause and guard it
- [x] T010 Draw the eight states at 100 percent, states people-2 and dictionary-2 at 150 percent and the smallest window. Repair what differs
- [x] T011 Update the design system, the catalog and the playbook. Run `bash check.sh . 6`
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:phase-4 -->
## Phase 4: Second round repairs

- [x] T012 Open a Details row in place, with the whole form plain and unboxed
- [x] T013 Store the group of an own field in one additive column, migrated on a copy
- [x] T014 Stand Save and Cancel once, at the panel head or under the opened row
- [x] T015 Draw the Dictionary edit as the drawing, with no chosen row without a panel
- [x] T016 Give the Timeline its period filter, year headings, row room and chip-sized month button
- [x] T017 Put the shared pane on the page background with one hairline
- [x] T018 Merge join-1225, draw every state at 1440 by 900, at 150 percent, smallest and wide
<!-- /ANCHOR:phase-4 -->

---

<!-- ANCHOR:phase-5 -->
## Phase 5: Third round repairs and tests

- [x] T019 Give the new own field pair the drawing spacing, one focus ring and the rows edge
- [x] T020 Wrap pane head controls under a title that does not fit, for the word field and a long name
- [x] T021 Hold the People search row over the table width in every panel state
- [x] T022 Run the People, Dictionary, pane, width, migration and store suites and judge each failure
<!-- /ANCHOR:phase-5 -->

---

<!-- ANCHOR:phase-6 -->
## Phase 6: Fourth round repairs and tests

- [x] T023 Stand the pane head accessory and trailing controls in containers that always exist, test the four combinations and a long name, and draw the other pages that use the shared head
- [x] T024 Span the People search row over the whole page in every panel state
- [x] T025 End the new own field pair on the reading rows edge, give the custom read rows the Dictionary plate padding, and quiet the Undo link
- [x] T026 Stand Timeline dates on the panel edge at the drawn row step, and give the month trigger the chip shape and padding
- [x] T027 Add the group hairlines and tag chips to the Dictionary pane and take the short count wording
- [x] T028 Stand the People name in the Dictionary title step with the meeting count, and keep Voice beside the open panel
- [x] T029 Draw every People and Dictionary state at 100 and 150 percent, in the smallest window and wide, into live/ppl/round-4 and look at each beside its drawing
- [x] T030 Run the suites of order-3 on the final code, including the migration test on a copy of an old library
<!-- /ANCHOR:phase-6 -->

---

<!-- ANCHOR:phase-7 -->
## Phase 7: Fifth round, the Dictionary table

- [x] T031 Add the Tags column between Heard as and Corrections with whole chips and an overflow count, and sort by Tags
- [x] T032 Give every row its check box at all times, with a box press that marks that word alone and opens no pane
- [x] T033 Give the header one check box in its three states over the shown words only, with the dash in the shared check box
- [x] T034 Drop the columns in the order Tags, Heard as and Category as the table narrows or the pane stands beside it
- [x] T035 Guard the column plan, the header box, the box press and a tag added in the pane, run the suites, and draw every Dictionary state at 100 and 150 percent into live/ppl/round-5
<!-- /ANCHOR:phase-7 -->

---

<!-- ANCHOR:phase-8 -->
## Phase 8: Sixth round, the table fits the drawing

- [x] T036 Share the spare width 1.2 to 1 to 1.2 to 1 with Corrections fixed and least widths first, and let Tags leave only when one chip and its count no longer fit
- [x] T037 Draw the table tag chips as the flat neutral badge, read No category in the cell, and stand Word 32 points from the box edge
- [x] T038 Hold one left edge for the boxes, the header and the search row in every state and zoom, fold a marked bar that does not fit into Actions, and give the overflow count its hover face
- [x] T039 Guard the shares, the Tags floor, the shared edge and the smallest window by frames, draw every Dictionary state into live/ppl/round-6, and run the suites
<!-- /ANCHOR:phase-8 -->

---

<!-- ANCHOR:file-org -->
## File Organization

The phase keeps its records in the packet. Its pictures stand in the People and Dictionary page folders of the design system.
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

T001 to T039 are checked. The joined batch results and the picture rounds stand in `implementation-summary.md`. The operator tries stay open.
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
- [ ] Operator tries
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

- [x] CHK-001 [P0] Function inventory stands in `spec.md` before any change
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] Shared pane head and divider parts are reused. Evidence: `pane-header.swift`, `pane-divider.swift`
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [x] CHK-020 [P0] Joined suites ran on the final round. Evidence: `implementation-summary.md`
- [x] CHK-021 [P1] Migration test ran on a copy of an old library
- [ ] CHK-022 [P1] Speed numbers on the joined version
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No new network or credential path. Evidence: the pages read the local library only
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P0] Design system, catalog and playbook follow the pages. Evidence: `bash check.sh . 6`
<!-- /ANCHOR:docs -->
