---
title: "Tasks: A row with an arrow is one button, and no text is cut without need"
description: "Ordered tasks for whole-rows."
trigger_phrases:
  - "whole-rows tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: A row with an arrow is one button, and no text is cut without need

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

- [ ] T001 Audit every arrow row and its reactive area; write failing tests for Show more and one more place of each class (lane notes, tests). Verify: each test fails on the present code.
- [ ] T002 Find the real cause of the cut Show more label (lane notes). Verify: the cause is named with file and line.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T003 Extend `TranscriberDisclosureStyle` for a whole-row button with hover plate, focus ring, hand, Return, Space, VoiceOver state and turning arrow (`design-system/molecules/`). Verify: disclosure tests pass.
- [ ] T004 Repair In <folder> Show more in `context-rail.swift` as one whole-row button at least 28 points high and fix its label width cause. Verify: rail tests and pictures pass.
- [ ] T005 Apply the shared whole-row part to the class: section heads, folders, side nav, settings groups, transcript and chat, people, dictionary, templates, onboarding. Verify: each class test passes.
- [ ] T006 Add the 24 by 24 exception arrows with hover plate and tooltip for folder rows, split buttons and previous/next arrows and list reasons. Verify: exception tests pass and the report lists reasons.
- [ ] T007 Add the no-cut-with-free-room measure to the shared button label and check every drawn-page button at 100, 110, 125, 150 and 200 percent; same for section heads, tabs and chips. Verify: the label sweep test passes.
- [ ] T008 Name findings in `folders-*`, `meetings-week*` and `menu-panel` without editing them until merged. Verify: the report lists them.
- [ ] T009 Draw before beside after at 100 and 150 percent; update component pages, code skill rule, catalog and changelog. Verify: pictures looked at and checkers print `violations=0`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T010 Run the order suites and record them (`receipt.py write rows <run folder>`). Verify: `Rail|Disclosure|Sidebar|Settings|People|Templates|Chat|Button|DesignSystem|Convention|SizeLadder` suites print `issues 0` and `verify_item.py rows` prints PASS.
- [ ] T011 Validate this packet (`spec.md`). Verify: `validate.sh specs/system/010-app-fork-improvements/149-ui-quality-loop/004-whole-rows --strict --quiet` prints `RESULT: PASSED`.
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
