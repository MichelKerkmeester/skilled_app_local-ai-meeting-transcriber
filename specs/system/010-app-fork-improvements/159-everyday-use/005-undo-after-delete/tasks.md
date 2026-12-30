---
title: "Tasks: Undo after a delete"
description: "Ordered tasks so that a person takes a delete back within about eight seconds."
trigger_phrases:
  - "undo after a delete tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Undo after a delete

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

- [ ] T001 Read the present behaviour and draw it (`app/native/sources/native-app/pending-delete.swift`). Verify: a test or a picture shows it.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T002 REQ-001: Nothing is deleted that the person did not delete or took back (`app/native/sources/native-app/pending-delete.swift`). Verify: Two independent reviews and the suite of waiting deletes
- [ ] T003 REQ-002: After a crash the item is back, a normal quit deletes it, a meeting that records or processes is never touched (`app/native/sources/native-app/controller+pending-delete.swift`). Verify: One test each
- [ ] T004 REQ-003: Reads that decide something see a waiting item, only reads that show something leave it out (`app/native/tests/transcriber-tests/pending-delete-tests.swift`). Verify: A calendar meeting made again during the wait gives no second meeting
- [ ] T005 REQ-004: An open search preview of a deleted item empties (`app/native/tests/transcriber-tests/pending-delete-tests.swift`). Verify: A test fails on the code before
- [ ] T006 REQ-005: The mark Do not share stays after a delete and Undo (`app/native/tests/transcriber-tests/pending-delete-tests.swift`). Verify: A test crosses both
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T007 Run the named suites and look at the pictures (`app/native/tests/transcriber-tests/pending-delete-tests.swift`). Verify: `RESULT PASSED` in the run's `out.txt`.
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
