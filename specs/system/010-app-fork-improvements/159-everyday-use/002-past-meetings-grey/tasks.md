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

- [ ] T001 Read the present behaviour and draw it (`app/native/sources/native-app/meetings-week-view.swift`). Verify: a test or a picture shows it.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T002 REQ-001: A meeting whose end has passed and that has a recording or transcript is drawn grey with existing tokens (`app/native/sources/native-app/meetings-week-view.swift`). Verify: Unit cases: over and recorded, over and not recorded, running, recording, processing, coming
- [ ] T003 REQ-002: The grey words keep a contrast of at least 4.5 to 1 (`app/native/tests/transcriber-tests/meetings-area-design-tests.swift`). Verify: The contrast check of the tokens used
- [ ] T004 REQ-003: A meeting turns grey by itself when it ends (`app/native/tests/transcriber-tests/meetings-area-design-tests.swift`). Verify: A test moves the clock over the end
- [ ] T005 REQ-004: Hover, focus, selection and click work as before (`app/native/tests/transcriber-tests/meetings-area-design-tests.swift`). Verify: The existing strip suites pass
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
