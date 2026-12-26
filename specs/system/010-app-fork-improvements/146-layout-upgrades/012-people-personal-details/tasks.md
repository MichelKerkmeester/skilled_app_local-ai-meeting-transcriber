---
title: "Tasks: Let a person keep typed details about the people they meet"
description: "Ordered tasks for people personal details."
trigger_phrases:
  - "people personal details tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Let a person keep typed details about the people they meet

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:notation -->
## Task Notation

| Prefix | Meaning |
|---|---|
| `[ ]` | Pending |
| `[x]` | Completed |
| `[P]` | Parallelizable |
| `[B]` | Blocked |

**Task Format**: `T### [P?] Description (file path). Verify: <command> prints <expected output>`. When `spec.md` declares a Watch Set, a `[x]` task appends `[VERIFIED_AT:<sha>]` naming the commit its Verify ran at, plus `:<digest12>` copied from the `expected_digest` detail EVIDENCE_STATE_FINGERPRINT prints with `--digests`.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 List every path that reads or changes a person on the present head (`plan.md`). Verify: the surfaces table names each one.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 Add the backup step and the two tables (`app/native/sources/transcriber-core/dictation-store.swift`). Verify: migration tests print `issues 0`.
- [x] T003 Build the details store with value checks (`app/native/sources/transcriber-core/person-details-store.swift`). Verify: store tests print `issues 0`.
- [x] T004 Join merge, undo, removal check and clearing (`app/native/sources/transcriber-core/dictation-store.swift`). Verify: merge and removal tests print `issues 0`.
- [x] T005 List people with details and no voice (`app/native/sources/transcriber-core/speaker-identity-store.swift`). Verify: view model tests print `issues 0`.
- [x] T006 Build the Details tab and edit state (`app/native/sources/native-app/person-details-view.swift`). Verify: view tests print `issues 0`.
- [x] T007 Add the note and the fourth tab (`app/native/sources/native-app/person-card-view.swift`). Verify: card tests print `issues 0`.
- [x] T008 Show job title and company in the table (`app/native/sources/native-app/people-table.swift`). Verify: People table suite prints `issues 0`.
- [x] T009 Show the storage line under the privacy line and write it in the schema guide, catalog page and changelog (`app/native/sources/native-app/person-details-view.swift`). Verify: the line tests print `issues 0`.
- [x] T010 Write the privacy test (`app/native/tests/transcriber-tests`). Verify: it prints `issues 0`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T011 Sweep widths and zoom steps (`app/native/tests/transcriber-tests`). Verify: layout tests print `issues 0`.
- [ ] T012 Measure the budget again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no People figure is worse.
- [x] T013 Write the pictures (`app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`). Verify: the named states exist.
- [x] T014 Update schema guide, catalog, playbook and changelog (`app/`). Verify: all checkers print `violations=0`.
- [x] T015 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`.
- [ ] T016 Ask the operator to try it in the next installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T017 Run the drawing loop of the parent spec for `people-3`, `people-4` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 012` prints `RESULT: PASSED`.
- [ ] T018 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`.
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
|---|---|---|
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

- [x] CHK-010 [P0] `scripts/checks/convention_check.py app` prints `violations=0`
- [ ] CHK-011 [P0] The compile log holds no error
- [ ] CHK-012 [P1] Comments explain the durable why and name no packet or task
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The suites named in `plan.md` print `issues 0`
- [x] CHK-021 [P0] Tests use a store of their own, never the library of the app
- [ ] CHK-022 [P1] Narrow windows, zoom steps, empty, long and many are tested
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No name, detail, word or sentence of a library is written to a log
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
|---|---|---|
| P0 Items | 7 | 0/7 |
| P1 Items | 4 | 0/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: none, nothing is built
<!-- /ANCHOR:summary -->

---

