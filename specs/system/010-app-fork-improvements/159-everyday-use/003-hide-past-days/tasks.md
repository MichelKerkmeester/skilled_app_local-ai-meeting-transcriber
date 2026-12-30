---
title: "Tasks: Hide past days in the timeline"
description: "Ordered tasks so that a person can give the whole strip to today and the days ahead."
trigger_phrases:
  - "hide past days in the timeline tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Hide past days in the timeline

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

- [ ] T002 REQ-001: With the option on, the current week starts at today (`app/native/sources/native-app/meetings-week-view.swift`). Verify: Unit cases: this week, week that starts on Sunday, midnight
- [ ] T003 REQ-002: A week wholly past or ahead shows its days as before, and the strip is never empty (`app/native/sources/native-app/meetings-copy.swift`). Verify: Unit cases: last week, next week, both options together
- [ ] T004 REQ-003: The days that stay share the width, and arrows, Today, dragging and keys work (`app/native/tests/transcriber-tests/meetings-area-design-tests.swift`). Verify: The strip suites pass and the pictures wide and narrow are looked at
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T005 Run the named suites and look at the pictures (`app/native/tests/transcriber-tests/meetings-area-design-tests.swift`). Verify: `RESULT PASSED` in the run's `out.txt`.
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
