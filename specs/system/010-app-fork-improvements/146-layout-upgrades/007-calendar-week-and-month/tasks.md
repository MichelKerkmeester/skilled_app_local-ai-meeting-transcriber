---
title: "Tasks: Calendar week and month with a detail pane"
description: "Ordered tasks for calendar week and month."
trigger_phrases:
  - "calendar week and month tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Calendar week and month with a detail pane

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:notation -->
## Task Notation

| Prefix | Meaning |
|--------|---------|
| `[ ]` | Pending |
| `[x]` | Completed |
| `[P]` | Parallelizable |
| `[B]` | Blocked |

**Task Format**: `T### [P?] Description (file path). Verify: <command> prints <expected output>`. When `spec.md` declares a Watch Set, a `[x]` task appends `[VERIFIED_AT:<sha>]` naming the commit its Verify ran at, plus `:<digest12>` copied from the `expected_digest` detail EVIDENCE_STATE_FINGERPRINT prints with `--digests`.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [ ] T001 Measure a month of 120 entries on the model (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the number stands in `implementation-summary.md`.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T002 Add week columns and month cells to the model (`app/native/sources/native-app/calendar-page-model.swift`). Verify: its tests print `issues 0`.
- [ ] T003 Draw the week view (`app/native/sources/native-app/calendar-page-view.swift`). Verify: the picture matches the drawing.
- [ ] T004 Draw the meeting pane with open, play and join (`app/native/sources/native-app/calendar-page-view.swift`). Verify: the actions work in their tests.
- [ ] T005 Draw the month view and day pane (`app/native/sources/native-app/calendar-page-view.swift`). Verify: the picture matches the drawing.
- [ ] T006 Add the key moves (`app/native/sources/native-app/calendar-page-model.swift`). Verify: move tests print `issues 0`.
- [ ] T007 Add VoiceOver labels and narrow forms (`app/native/sources/native-app/calendar-page-view.swift`). Verify: the layout sweep prints `issues 0`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T008 Sweep widths and zoom steps (`app/native/tests/transcriber-tests/window-resize-page-widths-tests.swift`). Verify: `issues 0`.
- [ ] T009 Measure the month again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no step costs more.
- [ ] T010 Run the picture run (`app/native/tests/transcriber-tests/calendar-page-state-shots.swift`). Verify: one picture per state.
- [ ] T011 Update catalog, playbook, design system and changelog (`app/changelog`). Verify: all checkers print `violations=0`.
- [ ] T012 Validate this packet (`spec.md`). Verify: `RESULT: PASSED`.
- [ ] T013 Run the drawing loop of the parent spec for `today-2`, `today-3` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 007` prints `RESULT: PASSED`.
- [ ] T014 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`
- [ ] No `[B]` blocked tasks remaining
- [ ] Manual verification passed
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:cross-refs -->
## Cross-References

- **Specification**: See `spec.md`
- **Plan**: See `plan.md`
<!-- /ANCHOR:cross-refs -->

---

## Verification Checklist

<!-- ANCHOR:protocol -->
## Verification Protocol

| Priority | Handling | Completion Impact |
|----------|----------|-------------------|
| **[P0]** | HARD BLOCKER | Cannot claim done until complete |
| **[P1]** | Required | Must complete OR get user approval |
| **[P2]** | Optional | Can defer with documented reason |
<!-- /ANCHOR:protocol -->

---

<!-- ANCHOR:pre-impl -->
## Pre-Implementation

- [ ] CHK-001 [P0] Requirements documented in spec.md
- [ ] CHK-002 [P0] Technical approach defined in plan.md
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] `python3 -I scripts/checks/convention_check.py app` prints `violations=0`
- [ ] CHK-011 [P0] The compile log holds no error
- [ ] CHK-012 [P1] Comments explain the durable why and name no packet or task
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The calendar page, date field and performance suites print `issues 0`
- [ ] CHK-021 [P0] Tests use a store of their own, never the library or the settings of the app
- [ ] CHK-022 [P1] Empty week, six week month, many entries and long names are tested
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] No meeting title, transcript text or person is written to a log
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [ ] CHK-050 [P1] Logs and trial pictures live outside the tracked tree
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|----------|-------|----------|
| P0 Items | 7 | 0/7 |
| P1 Items | 4 | 0/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: none, nothing is built
<!-- /ANCHOR:summary -->

---

