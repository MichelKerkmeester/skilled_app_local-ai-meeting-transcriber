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

- [ ] T001 Read the present behaviour and draw it (`app/native/sources/native-app/folders-page.swift`). Verify: a test or a picture shows it.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T002 REQ-001: With Privacy on, the list shows no notice, filled or empty, and starts at the same height as without Privacy (`app/native/sources/native-app/folders-page.swift`). Verify: A test finds no notice, and the pictures with and without Privacy start alike
- [ ] T003 REQ-002: The older meetings row shows the hand pointer (`app/native/sources/native-app/design-system/molecules/list-row.swift`). Verify: A pointer test fails on the old code and passes
- [ ] T004 REQ-003: Every kind of row and every button of the list shows the hand where a click acts (`app/native/tests/transcriber-tests/meetings-area-design-tests.swift`). Verify: A test walks the kinds: library, folder, unfiled, recent, meeting, older
- [ ] T005 REQ-004: No tooltip repeats words that stand there uncut (`app/native/tests/transcriber-tests/meetings-area-design-tests.swift`). Verify: The tooltip test of the older row
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T006 Run the named suites and look at the pictures (`app/native/tests/transcriber-tests/meetings-area-design-tests.swift`). Verify: `RESULT PASSED` in the run's `out.txt`.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`
- [ ] No `[B]` blocked tasks remaining
- [ ] The joined round passes
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:cross-refs -->
## Cross-References

- **Specification**: See `spec.md`
- **Plan**: See `plan.md`
<!-- /ANCHOR:cross-refs -->
