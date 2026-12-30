---
title: "Tasks: Privacy notice and hand pointer in the meetings list"
description: "Ordered tasks so that the list starts with the meetings, and every row that can be clicked shows the hand."
trigger_phrases:
  - "privacy notice and hand pointer in the meetings list tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Privacy notice and hand pointer in the meetings list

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

- [x] T001 Read the present behaviour and draw it (`app/native/sources/native-app/folders-page.swift`). Verify: a test or a picture shows it. Result: the before pictures stand in `L/live/list/shots/before--*.png` from run `list/before`; the read is recorded in `L/live/list/ready.md`.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 REQ-001: With Privacy on, the list shows no notice, filled or empty, and starts at the same height as without Privacy (`app/native/sources/native-app/folders-page.swift`). Verify: A test finds no notice, and the pictures with and without Privacy start alike. Result: a hosted test expects no note at three widths; the before run `joined-list-1` FAILED on the old code as required; the pictures measure the same start with and without Privacy (search row y=212..239, first row y=326..331 in both).
- [x] T003 REQ-002: The older meetings row shows the hand pointer (`app/native/sources/native-app/design-system/molecules/list-row.swift`). Verify: A pointer test fails on the old code and passes. Result: the kind-walk test fails on the old code (`joined-list-1` FAILED) and passes after (`joined-list-3` PASSED); the row now takes the shared list row's chain, `transcriberPointer` and no row help.
- [x] T004 REQ-003: Every kind of row and every button of the list shows the hand where a click acts (`app/native/tests/transcriber-tests/meetings-area-design-tests.swift`). Verify: A test walks the kinds: library, folder, unfiled, recent, meeting, older. Result: the walk covers all six kinds; all go through the one shared row and every button uses the shared pointer.
- [x] T005 REQ-004: No tooltip repeats words that stand there uncut (`app/native/tests/transcriber-tests/meetings-area-design-tests.swift`). Verify: The tooltip test of the older row. Result: a cut name keeps its own tooltip and a whole name gets none; the row-level help that repeated the visible name is gone.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T006 Run the named suites and look at the pictures (`app/native/tests/transcriber-tests/meetings-area-design-tests.swift`). Verify: `RESULT PASSED` in the run's `out.txt`. Result: `joined-list-3` (pool run `list/3-tests`): 59 named suites, 928 tests, RESULT PASSED, 0 issues; the before and after pictures were looked at.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [x] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining
- [x] The joined round passes (`joined-list-3`, RESULT PASSED)
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:cross-refs -->
## Cross-References

- **Specification**: See `spec.md`
- **Plan**: See `plan.md`
<!-- /ANCHOR:cross-refs -->
