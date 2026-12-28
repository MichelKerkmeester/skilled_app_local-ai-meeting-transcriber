---
title: "Tasks: Move the seven rules into the design system and the code skill"
description: "Ordered tasks for rules-and-docs."
trigger_phrases:
  - "rules-and-docs tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Move the seven rules into the design system and the code skill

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

- [ ] T001 List every shared part added or changed by version 3 and every document that names it (lane notes). Verify: the list covers DESIGN.md, skill, component pages, catalog, playbook, README and pictures.
- [ ] T002 Check each of the seven rules against its guarding check or test (`lane notes`), including rule 7 gray inks and stored Markdown marks. Verify: each rule names a check that fails when broken.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T003 Write the seven rules in `app/design-system/DESIGN.md` with their names, meanings, rule 7 inks per kind and guarding checks. Verify: `grep` finds each rule including "Gray is for what you may skip".
- [ ] T004 Write the seven rules in `sk-code--skilled-transcriber` with pointers to the parts and checks, including rule 7 inks and stored Markdown marks, and its v0.1.7.0 changelog entry. Verify: all seven rule names stand in the skill and `verify_item.py rules-and-docs` prints PASS once the commit stands.
- [ ] T005 Add or update component pages and design system pages with pictures for every new or changed shared part. Verify: component page and design system folder checks print `issues 0`.
- [ ] T006 Update feature catalog, manual playbook, README and pictures for version 3; write short lines in `app/changelog/v0.1.1.0.md`. Verify: catalog and playbook checkers print `violations=0`.
- [ ] T007 Check `THIRD-PARTY-NOTICES` names Untitled UI MIT at `1d8cefc`. Verify: `grep "Untitled UI" THIRD-PARTY-NOTICES` prints the line.
- [ ] T008 Turn the lane notes into pointers to DESIGN.md, with no second copy of the rules. Verify: the lane notes name DESIGN.md.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T009 Run all document, picture and design system checkers and strict recursive validation of packet 149 (`spec.md`). Verify: each prints `violations=0` or `issues 0`, and `validate.sh --recursive --strict` prints `RESULT: PASSED`.
- [ ] T010 Commit the packet with its Spec trailer `system/010-app-fork-improvements/149-ui-quality-loop/008-rules-and-docs` and record the run (`receipt.py write rules-and-docs <run folder>` if a run applies). Verify: `verify_item.py rules-and-docs` prints PASS.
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
