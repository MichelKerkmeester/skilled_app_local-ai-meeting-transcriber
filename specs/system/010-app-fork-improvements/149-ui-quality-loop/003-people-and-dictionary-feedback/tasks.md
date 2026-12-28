---
title: "Tasks: One click on Add and you type, the ring only on the input, and the search row uses the whole width"
description: "Ordered tasks for people-and-dictionary-feedback."
trigger_phrases:
  - "people-and-dictionary-feedback tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: One click on Add and you type, the ring only on the input, and the search row uses the whole width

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

**Task Format**: `T### [P?] Description (file path). Verify: <command> prints <expected output>`.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [ ] T001 Find the focus cause in a hosted window and write the failing one-click tests for every kind (`person-details-view.swift`, tests). Verify: the tests fail on the present code.
- [ ] T002 Audit other rows with a ring around label and input and other page rows' edges at four widths (lane notes). Verify: each place is listed with file and line in the report.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T003 Repair the focus cause so one click opens the field active with ring and typing (`person-details-view.swift`, `PersonDetailsDraft`). Verify: hosted one-click tests pass for each kind.
- [ ] T004 Drop Add on the open field, show the hint, open filled values at cursor end, cover Add field and every kind, and the row switch with no text lost (`person-details-view.swift`, `dictionary-view.swift`). Verify: kind and switch tests pass.
- [ ] T005 Keyboard: Return and Space on a row, Escape back to row, Return saves one-line, Tab saves nothing silently (`person-details-view.swift`). Verify: keyboard tests pass.
- [ ] T006 Move ring and fill to the input only through the shared field part, with red edge and reason on refusal and Tab ring on closed row (`field-style.swift`, settings/calendar/template rows). Verify: ring tests pass and no label carries a ring.
- [ ] T007 Make the search row, filter, table and page bar share edges in People and Dictionary, and test the four widths with panel open and closed (`people-view.swift`, `dictionary-view.swift`). Verify: edge tests pass.
- [ ] T008 Test the same class in other named places and list failures outside People and Dictionary (`tests`). Verify: the report lists each place with file and line.
- [ ] T009 Draw the open empty field at 100 and 150 percent and People at 1440, 1920 and 2560; update component page, catalog and changelog. Verify: pictures looked at and checkers print `violations=0`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T010 Run the order suites and record them (`receipt.py write people <run folder>`). Verify: `People|Person|Dictionary|Contact|Speaker|DetailPane|PaneHeader|PanelWidth|DesignSystem|ComponentPages|Migration|Store` suites print `issues 0` and `verify_item.py people` prints PASS.
- [ ] T011 Validate this packet (`spec.md`). Verify: `validate.sh specs/system/010-app-fork-improvements/149-ui-quality-loop/003-people-and-dictionary-feedback --strict --quiet` prints `RESULT: PASSED`.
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

- [ ] CHK-001 [P0] Requirements documented in `spec.md`. Evidence: `spec.md` section 4
- [ ] CHK-002 [P0] Technical approach defined in `plan.md`. Evidence: `plan.md` section 3
- [ ] CHK-003 [P1] Failing-first tests written before the repair. Evidence: the order suites fail on the present code
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] `scripts/checks/convention_check.py app` prints `violations=0`. Evidence: its output
- [ ] CHK-011 [P0] The build and touched suites print `issues 0`. Evidence: the recorded run
- [ ] CHK-012 [P1] Comments give the durable why and name no packet or task. Evidence: convention checker
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The order suites print `issues 0`. Evidence: the recorded receipt run
- [ ] CHK-021 [P0] Every named fault has a test that fails on the present code. Evidence: the failed-first run
- [ ] CHK-022 [P1] Pictures at 100 and 150 percent are drawn and looked at. Evidence: pictures and the report
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security
- [ ] CHK-030 [P0] Tests use an invented library only and never the operator's data. Evidence: test fixture setup
- [ ] CHK-031 [P0] No meeting, recording, template or setting is deleted or changed. Evidence: no data write in the change
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P0] Documents named by the order follow in the same change. Evidence: checkers print `violations=0`
- [ ] CHK-041 [P1] The lane report names findings, pictures, tests and choices. Evidence: the lane report
- [ ] CHK-042 [P1] No private picture or real name stands in a tracked file. Evidence: scan of the change
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization
- [ ] CHK-050 [P1] Logs and trial pictures stay outside the tracked tree. Evidence: `git status --short`
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|---|---|---|
| P0 Items | 9 | 0/9 |
| P1 Items | 6 | 0/6 |
| P2 Items | 0 | 0/0 |

**Verification Date**: Pending
<!-- /ANCHOR:summary -->

---
