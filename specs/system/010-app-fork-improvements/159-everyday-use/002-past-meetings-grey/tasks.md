---
title: "Tasks: Past recorded meetings grey in the timeline"
description: "Ordered tasks so that one look at the week tells what is done and what is still to come."
trigger_phrases:
  - "past recorded meetings grey in the timeline tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Past recorded meetings grey in the timeline

<!-- SPECKIT_LEVEL: 1 -->
---

<!-- ANCHOR:notation -->
## Task Notation

| Prefix | Meaning |
|--------|---------|
| `[ ]` | Pending |
| `[x]` | Completed |

**Task Format**: `T### Description (file path). Verify: <check>`.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Read the present behaviour and draw it (`app/native/sources/native-app/meetings-week-view.swift`). Verify: a test or a picture shows it. Result: the read stands in `L/live/list/question-1-answered.md`; the before pictures stand in `L/live/list/shots/before--*.png` from run `list/before`.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 REQ-001: A meeting whose end has passed and that has a recording or transcript is drawn grey with existing tokens (`app/native/sources/native-app/meetings-week-view.swift`). Verify: Unit cases: over and recorded, over and not recorded, running, recording, processing, coming. Result: `CalendarBlockQuietLogic.isQuiet` covers each case in `MeetingsAreaDesignTests`; the operator answered the look: words and time take `textTertiary`, the bar keeps the folder colour at the past strength, and a block never recorded keeps white words. The Calendar hour grid reads the same function (`quietBySharedRule` in `CalendarScreenGridTests`). Picture: `L/live/list/shots/week-past.png` (shot `meetings-week-past-kinds`, run `list/hidepast3`).
- [x] T003 REQ-002: The grey words keep a contrast of at least 4.5 to 1 (`app/native/tests/transcriber-tests/meetings-area-design-tests.swift`). Verify: The contrast check of the tokens used. Result: `quietWordsKeepContrast` expects `textTertiary` at least 4.5 to 1 on the rest, hover and selected plates; measured 5.83, 5.08 and 4.74 to 1.
- [x] T004 REQ-003: A meeting turns grey by itself when it ends (`app/native/tests/transcriber-tests/meetings-area-design-tests.swift`). Verify: A test moves the clock over the end. Result: `clockOverEndTurnsBlockGrey` moves `now` over the end; the page clock already invalidates at each card's start and end (`FoldersClockLogic.nextChange`), so no new timer was added.
- [x] T005 REQ-004: Hover, focus, selection and click work as before (`app/native/tests/transcriber-tests/meetings-area-design-tests.swift`). Verify: The existing strip suites pass. Result: only inks change; `joined-list-4` (20 named suites, 486 tests) PASSED with 0 issues, including the strip and calendar suites.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T006 Run the named suites and look at the pictures (`app/native/tests/transcriber-tests/meetings-area-design-tests.swift`). Verify: `RESULT PASSED` in the run's `out.txt`. Result: `joined-list-4` RESULT PASSED, 0 issues; `week-past.png` was looked at: grey words beside the folder-coloured bar, white words never recorded, coral live, white coming.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [x] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining
- [x] The joined round passes (`joined-list-4`, RESULT PASSED)
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:cross-refs -->
## Cross-References

- **Specification**: See `spec.md`
- **Plan**: See `plan.md`
<!-- /ANCHOR:cross-refs -->
