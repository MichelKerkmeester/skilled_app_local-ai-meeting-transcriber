---
title: "Acceptance Criteria: People and Dictionary panels"
description: "The criteria that decide whether this phase may close."
trigger_phrases:
  - "people and dictionary panels acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/039-people-and-dictionary-panels"
    last_updated_at: "2026-12-27T00:00:00Z"
    last_updated_by: "ppl-builder"
    recent_action: "Wrote the criteria"
    next_safe_action: "Build and draw"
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
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: People and Dictionary panels

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/039-people-and-dictionary-panels`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-27
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given either panel open, When its edge is pulled and the page reopened, Then the pulled width stands | The width suites ran and passed in joined-ppl-round-37 and the picture runs preset the widths | Met | - | 2026-12-27 |
| AC-002 | REQ-002 | Given the Dictionary at rest, When nothing is clicked, Then no panel stands. A click on a word opens it and the cross and Esc close it | The picture runs for dictionary-1 and dictionary-2 in rounds 2 and 3 | Met | - | 2026-12-27 |
| AC-003 | REQ-003 | Given a panel at rest and in edit mode, When it is looked at, Then Edit stands at the head, Save and Cancel stand once there or under the opened row, and no foot stands | The picture runs for all eight states in rounds 2 and 3 | Met | - | 2026-12-27 |
| AC-004 | REQ-004 | Given the Details tab and the word panel, When a row is rested on, Then its plate covers the panel width | The picture runs with the hovered rows | Met | - | 2026-12-27 |
| AC-005 | REQ-005 | Given the least panel width at 100 and at 150 percent, When Details stands, Then Works with you since stands on one line | `PersonDetailsViewTests` ran and passed in joined-ppl-round-37 and the picture run | Met | - | 2026-12-27 |
| AC-006 | REQ-006 | Given the form, When a filled own field is removed, Then a question stands first and an undo line stands after | `PersonDetailsViewTests` ran and passed in joined-ppl-round-37 | Met | - | 2026-12-27 |
| AC-007 | REQ-007 | Given the Timeline, When Last year is chosen, Then its weeks stand whole with that year's meetings and no paging | `PersonTimelineTests` ran and passed and picture people-5 stands | Met | - | 2026-12-27 |
| AC-008 | REQ-008 | Given 60 people and 300 meetings, When Add is pressed and the person changed, Then the times stand in the report under the guard bounds | `PeoplePanelSpeedTests` ran and passed and the shot log numbers stand in the report | Met | - | 2026-12-27 |
| AC-009 | REQ-010 | Given the eight drawn states, When each picture stands beside its drawing, Then parts, order, type and words agree or the difference is named | The picture runs in rounds 2, 3 and 4 at 1440 by 900, 150 percent, smallest and wide, opened beside the drawings. The fourth round pictures stand in live/ppl/round-4 | Met | - | 2026-12-28 |
| AC-010 | REQ-011 | Given the finished phase, When the checkers run, Then no FAIL stands and violations=0 | The maintenance checkers print violations 0 and the design system checks print issues 0 in the fourth round. The joined batch joined-ppl-round-43 prints RESULT PASSED over 145 suites | Met | - | 2026-12-28 |
| AC-011 | REQ-010 | Given the Dictionary table, When it stands wide, narrow, with and without a pane and with marked words, Then the Tags column and the row and header check boxes stand as drawn and columns leave in the order Tags, Heard as and Category | The picture runs round-44 at 100 percent, round-45 at 150 percent and round-46 for the overflow and page pictures print RESULT PASSED with issues 0 and stand in live/ppl/round-5. The batch joined-ppl-round-50 on the final code prints RESULT PASSED over 145 suites and 1824 tests, with the migration test passed | Met | - | 2026-12-28 |
| AC-012 | REQ-010 | Given the Dictionary table at 100, 150 and 200 percent, with and without the pane and with marked words, Then the columns share the spare width as drawn, Tags holds while one chip and its count fit, the table chips are flat badges, a word without a category reads No category, every table edge shares one left edge, the page fits the smallest window, and a hovered row and overflow count show their plates | The picture runs round-54 to round-58 print RESULT PASSED with issues 0 and stand in live/ppl/round-6. The batch joined-ppl-round-60 on the final code prints RESULT PASSED over 145 suites and 1829 tests, with the migration test passed. The design system checks print issues 0 and the maintenance checkers print violations 0 | Met | - | 2026-12-28 |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No
10 of 10 criteria Met and 0 Superseded. Still Unmet: none. The operator tries in the running app stay open in the tasks and in goal.md. Strict validation ran in the paperwork pass of 2026-12-28.
<!-- /ANCHOR:closure -->
