---
title: "Tasks: A test tool that finds interface faults like a person would"
description: "Ordered tasks for finder."
trigger_phrases:
  - "finder tasks"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: A test tool that finds interface faults like a person would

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

- [ ] T001 Read the three probes, `state-shot-catalog.swift` and `SidebarNameTip.isCut`; write down every surface to reach and every check of the twelve, with rule 7 gray inks per kind and stored Markdown marks (lane notes). Verify: the reach list names pages, menus, sheets, Settings pages, notch, notices, recording pill, menu bar and onboarding.
- [ ] T002 Write the first failing tests for the fact modifier and each of the twelve checks (`ui-finder-tests.swift`). Verify: they fail before the code stands.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T003 Add the one Debug-only fact modifier to shared parts and prove a Release build holds none (`design-system/`). Verify: Release check test passes.
- [ ] T004 Put the fact modifier on shared text, buttons, fields, rows, tabs, menu rows and icons and extend the three probes for facts, ink role and reach (`rendered-view-probe.swift`, `meeting-page-probe.swift`, `state-shot-catalog.swift`). Verify: facts tests pass.
- [ ] T005 Implement the twelve checks including rule 7 gray ink on a value, a name, a task, running text and the label of something that works, stored Markdown marks (`**`, `__`, backticks, leading `#` outside a code block or a source editor), and the hierarchical window focus test (press, then ask the window who gets the keys) (`ui-finder-tests.swift`). Verify: each check fails on a planted fault of its kind.
- [ ] T006 Build the invented library data matrix and choose the pairs so each pair meets at least once (`ui-finder-tests.swift`). Verify: the report states the choice and the data tests pass.
- [ ] T007 Write `findings.json` and `findings.md` with page, element, rule (1 to 7), measured values, state, picture, weight, one cause joined, and the reasoned exceptions file with stale failure (`ui-finder-tests.swift`). Verify: schema and exception tests pass.
- [ ] T008 Label the suite `InterfaceFinderTests` in `ui-finder-tests.swift` with its own filter outside the normal run. Verify: the filter runs only the finder and the normal run skips it until pages are clean.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T009 Prove the finder on commit `29f7f2350` with the ten known faults and six planted faults; the main session holds the hidden eight fault list and runs it itself, and records the count found (`live/finder/report.md`). The builder never reads or searches for the hidden list; `scripts/finder-heldout.json` carries only its count 8 and sha256. Verify: every fault is found; the report names the count.
- [ ] T010 Open every P1 finding picture, mark each true or false, and record the false rate under one in ten. Verify: the report's accuracy table passes.
- [ ] T011 Time a full run under ten minutes on one build line and a page run under one (`receipt.py write finder <run folder>`). Verify: with `FINDER_HIDDEN` pointing at the main session's list, `verify_item.py finder` reads that list, checks its sha256 against `scripts/finder-heldout.json`, and prints PASS; missing `FINDER_HIDDEN` exits 1 with a clear line.
- [ ] T012 Write the code skill and design system guide for how to run and read the finder, including rule 7 gray inks and stored Markdown marks; write the report (`sk-code--skilled-transcriber/`, `app/design-system/`). Verify: checkers print `violations=0` and `validate.sh` prints `RESULT: PASSED`.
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
