---
title: "Tasks: Menus as wide as their content, the pointer everywhere, and full text on hover"
description: "Ordered tasks for menus-pointer-tooltip."
trigger_phrases:
  - "menus-pointer-tooltip tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Menus as wide as their content, the pointer everywhere, and full text on hover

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

- [ ] T001 Audit every caller with a fixed menu width, every `lineLimit`/`truncationMode`, pointer copies and the search empty states (lane notes). Verify: each caller and reason is named and the list stands in the report.
- [ ] T002 Write the failing tests of the order first (`.swift` tests). Verify: they fail on the present code for each named fault.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T003 Measure menu width from real text with one 16 point side padding and key cap room (`menu-panel.swift`). Verify: the Filter menu width test passes and no letter count remains.
- [ ] T004 Give a submenu its own width and clamp the panel while keeping its anchored edge (`menu-panel.swift`). Verify: the submenu width test passes.
- [ ] T005 Add the shared pointer modifier with `pointerStyle` and the 14.2 hover route (`design-system/atoms/`). Verify: pointer kind tests pass for each shared control, enabled and disabled.
- [ ] T006 Apply the pointer modifier to every shared part and style, replace the two copies, and keep `DragHandCursorOwner` on drag grips (`design-system/`, `path-bar.swift`, `person-card.swift`). Verify: the pointer convention check passes with its exception list.
- [ ] T007 Add the shared cut-text tooltip modifier and apply it to shared parts and every remaining lineLimit/truncationMode (`design-system/atoms/`, `native-app/`). Verify: the cut-text tests pass for Start meeting, a list row, a chip, a table cell and a dropdown row; the convention check passes.
- [ ] T008 Give every week and Calendar block its full title and time on hover through the parent part, including beside Join (`design-system/`, pages). Verify: a block test for the week and each Calendar view passes.
- [ ] T009 Move the global search empty, no-results, loading and error states to the top edge (`global-search-panel.swift`). Verify: the search tests pass and the pictures show the top edge.
- [ ] T010 Update component pages, pictures, DESIGN.md, feature catalog, code skill rule and changelog (`app/`, `sk-code--skilled-transcriber/`). Verify: convention and catalog checkers print `violations=0`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T011 Draw every dropdown kind at 100 and 150 percent, before beside after, and look at each (`live/menu/round-1/`). Verify: the report names each picture and each difference.
- [ ] T012 Run `Menu|PopUp|Sidebar|Tooltip|Dropdown|ContextMenu|Cursor|Button|Settings|Dictionary|Meetings|DesignSystem|Convention|SizeLadder|ComponentPages` suites and record them (`receipt.py write menus <run folder>`). Verify: the suites print `issues 0` and `python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/verify_item.py menus` prints PASS.
- [ ] T013 Validate this packet (`spec.md`). Verify: `validate.sh specs/system/010-app-fork-improvements/149-ui-quality-loop/001-menus-pointer-tooltip --strict --quiet` prints `RESULT: PASSED`.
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
