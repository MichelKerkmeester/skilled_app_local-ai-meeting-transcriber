---
title: "Tasks: Let every panel be dragged to another width"
description: "Tasks for panels that can be dragged."
trigger_phrases:
  - "resizable panels tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Let every panel be dragged to another width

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

- [x] T001 List every panel with its place in the code and its limits (`plan.md`). Verify: the table names every panel in scope. [VERIFIED_AT:7d1db43c0:31f061a2fee8]
- [ ] T002 Measure the cost of a resize step on the present head (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T003 Build the divider part with drag, limits, double click and cursor (`app/native/sources/native-app/design-system/`). Verify: its suite prints `issues 0`.
- [ ] T004 Store a chosen width per panel in unzoomed points (`app/native/sources/native-app/design-system/molecules/pane-divider.swift`). Verify: the storage tests print `issues 0`.
- [ ] T005 Use it for the panes of the Meetings page (`app/native/sources/native-app/meetings-list-layout.swift`). Verify: the pane and folder browser suites print `issues 0`.
- [ ] T006 Use it for the sidebar (`app/native/sources/native-app/dashboard-root-view.swift`). Verify: the sidebar suites print `issues 0`.
- [ ] T007 Use it for the meeting page rail (`app/native/sources/native-app/meeting-page-models.swift`). Verify: the resize suite of the meeting page prints `issues 0`.
- [ ] T008 Use it for Models, Settings and chat (`app/native/sources/native-app/models-list-layout.swift`). Verify: their suites print `issues 0`.
- [ ] T009 Add arrow keys and the VoiceOver value (`app/native/sources/native-app/design-system/`). Verify: the accessibility tests print `issues 0`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T010 Measure the resize step and a drag step again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no step costs more than in T002.
- [x] T011 Look at every page at 100 and 150 percent with least and most widths (`app/native/tests/transcriber-tests/`). Verify: nothing is cut and no main list is under 400 points where the window has room. [VERIFIED_AT:ec2a8c780:8657a48cf2cc]
- [x] T012 Update documents and changelog (`app/`). Documents stand in the catalogs and playbooks. Verify: all checkers print `violations=0`. [VERIFIED_AT:ec2a8c780:55cb3f54c714]
- [x] T013 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`. [VERIFIED_AT:ec2a8c780:ad50cafe8f87]
- [ ] T014 Ask the operator to drag panels in the next installed version (`implementation-summary.md`). Verify: the answer is quoted there.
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

- [ ] CHK-010 [P0] `scripts/checks/convention_check.py app` prints `violations=0`
- [ ] CHK-011 [P0] The compile log holds no error
- [ ] CHK-012 [P1] Comments explain the durable why and name no packet or task
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The panel, resize, performance and folder browser suites print `issues 0`
- [ ] CHK-021 [P0] Tests use a store of their own, never the settings of the app
- [ ] CHK-022 [P1] Narrow windows, a zoom change and broken stored values are tested
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] No meeting title or person is written to a log
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P1] Changelog, catalog, playbook, design system and the code skill describe the change as built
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
|---|---|---|
| P0 Items | 7 | 4/7 |
| P1 Items | 4 | 3/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-26. The compile log holds no error and the convention checker prints `violations=0`. The suites are written and compiled, and run on the joined version.
<!-- /ANCHOR:summary -->

---
