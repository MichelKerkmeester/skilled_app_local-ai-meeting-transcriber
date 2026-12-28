---
title: "Tasks: Repair the Meetings findings, hide empty days and keep ready rows and week"
description: "Ordered tasks for meetings-week-and-ready-rows."
trigger_phrases:
  - "meetings-week-and-ready-rows tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Repair the Meetings findings, hide empty days and keep ready rows and week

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

- [ ] T001 Read `live/papa/report-review.md` and check each of the fifteen findings in the code (lane notes). Verify: each finding has a failing-first test or a written refutation.
- [ ] T002 Write the failing tests for findings, week head, empty days, notice, speaker icon and the two speed counters (`.swift` tests). Verify: each fails on the present code.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T003 Repair findings 1 to 3: full list, one clock, only recording meeting live (`folders-page.swift`, `meetings-week.swift`). Verify: their tests pass.
- [ ] T004 Repair findings 4 to 9: one selection, no stale fact, bounded cache keys (`folders-page.swift`, `meetings-week.swift`, state). Verify: their tests pass.
- [ ] T005 Repair findings 12 to 15: Command-T, Date range, fold action, kept old sort, VoiceOver order (`meetings-view.swift`, `folders-page.swift`). Verify: their tests pass.
- [ ] T006 Add the hide-empty-days button to the week head and Actions with remembered choice (`meetings-week.swift`, `folders-page.swift`). Verify: empty-day tests pass and pictures show the states.
- [ ] T007 Repair the Join room rule and adapt named tests (`design-system/molecules/event-card.swift`). Verify: at-rest title takes the row and the adapted tests pass.
- [ ] T008 Build the week head with right-pinned group, Timeline eye button and the transparent button edge property (`meetings-week-view.swift`, shared button). Verify: the eye right edge equals New folder in four states and the head tests pass.
- [ ] T009 Move the notice into the scrolling list and review every other fixed notice (`folders-page.swift`, `design-system/molecules/notice.swift`). Verify: notice tests pass and the report names each notice verdict.
- [ ] T010 Remove the speaker icon from rows and panel, keep the fact in player and panel line, list other bare icons (`folders-page.swift`, `context-rail.swift`, `meeting-detail-view.swift`). Verify: rail and meeting tests pass and the report lists icons.
- [ ] T011 Split content and layout, dedupe `events()`, build the folder dictionary (`folders-page.swift`, `meetings-week.swift`). Verify: content-build and match-call tests pass and freshness tests pass.
- [ ] T012 Add plain `ReadyWeek` and `ReadyRow` in `ready-week-rows.swift` with `ReadyWeekRowsTests` (`ready-week-rows-tests.swift`). Verify: `ReadyWeekRowsTests` prints `issues 0`.
- [ ] T013 Update catalog, playbook, changelog and event card component page; draw the ordered pictures. Verify: convention and catalog checkers print `violations=0`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T014 Measure the five speed steps three runs each before and after and write the numbers in the report (`live/mtg/report-fix.md`). Verify: every measured step shows gain or is taken out.
- [ ] T015 Run `Folder|Meetings|Calendar|Week|Drag|Shortcut|DesignSystem|Convention` suites and record them (`receipt.py write meetings-week <run folder>`). Verify: `issues 0` and `verify_item.py meetings-week` prints PASS.
- [ ] T016 File the ready-rows receipt after speed-marks and verify it (`receipt.py write ready-rows <run folder>`). Verify: `verify_item.py ready-rows` prints PASS.
- [ ] T017 Validate this packet (`spec.md`). Verify: `validate.sh specs/system/010-app-fork-improvements/149-ui-quality-loop/002-meetings-week-and-ready-rows --strict --quiet` prints `RESULT: PASSED`.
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
