---
title: "Tasks: Sweep the whole app area by area until one round is clean"
description: "Ordered tasks for sweep."
trigger_phrases:
  - "sweep tasks"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Sweep the whole app area by area until one round is clean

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

- [ ] T001 Pin the child loop and check its contract (`goal.md`, `loop.md`). Verify: `loop.cjs check` prints `ok: true`.
- [ ] T002 Prepare the nine area evidence folders and confirm the finder suite filter and receipts helper (`evidence/`, `scripts/`). Verify: `sweep-proof.py find` exits 1 without an open start as designed.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T003 For each area: run find with the finder and the look of Sonnet, including rule 7 gray ink on values, names, tasks, running text and working labels with the inks per kind, and stored Markdown marks shown to a person; write `evidence/<area>/find.json`. Verify: `sweep-proof.py find` passes.
- [ ] T004 For each area: refute false finds, join one-cause findings, open every P1 picture and write `evidence/<area>/refute.json`; rule 7 findings keep the ink kind per line. Verify: `sweep-proof.py refute` passes.
- [ ] T005 For each open finding: write the failing test, repair in the shared part, commit with `Fixes: <id>`, and record the repair receipt; rule 7 repairs move the line to the token its kind names, with a test. Verify: `sweep-proof.py repair` passes.
- [ ] T006 For each area: re-run the finder, run this area and neighbour tests and speed tests, and record `refind.json` and check receipt. Verify: `sweep-proof.py check` passes.
- [ ] T007 Where measurements ask for page state, trial Chat first and keep only at 15 percent gain or more; keep the Calendar to P0 only. Verify: the trial record names the gain and the decision.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T008 Repeat rotations until one full rotation has no P0 or P1; if a rotation repairs nothing, stop for the owner and show what is left (`loop.cjs status`). Verify: `"stop":"done"` after a clean rotation.
- [ ] T009 Run the full test with the finder inside it and the speed tests alone, record them, and validate this packet (`spec.md`). Verify: all suites print `issues 0`, speed inside limits, `validate.sh --strict --quiet` prints `RESULT: PASSED`.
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
