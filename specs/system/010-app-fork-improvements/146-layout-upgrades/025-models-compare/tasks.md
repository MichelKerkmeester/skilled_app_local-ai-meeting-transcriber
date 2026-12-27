---
title: "Tasks: Compare two models on one minute of your own recording"
description: "Tasks for the comparison of two models."
trigger_phrases:
  - "models compare tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Compare two models on one minute of your own recording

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

- [ ] T001 Note which loaded slot each backend uses (`plan.md`). Verify: the list stands in the plan.
- [ ] T002 Measure the memory and time of two passes on a fixture minute (`implementation-summary.md`). Verify: the numbers stand there.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Write the word alignment (`app/native/sources/native-app/models-compare-diff.swift`). Verify: the alignment tests print `issues 0`.
- [x] T004 Read one minute from a start time (`app/native/sources/native-app/meeting-recording-transcriber.swift`). Verify: the recording transcriber suite prints `issues 0`.
- [x] T005 Write the run with order, cancel and clean up (`app/native/sources/native-app/models-compare-run.swift`). Verify: the store and order tests print `issues 0`.
- [x] T006 Share the busy gate (`app/native/sources/native-app/controller.swift`). Verify: the busy tests print `issues 0`.
- [x] T007 Draw the page and its states (`app/native/sources/native-app/models-compare-view.swift`). Verify: the compare suite prints `issues 0`.
- [x] T008 Add the button and way back (`app/native/sources/native-app/models-view.swift`). Verify: the models suites print `issues 0`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

The tests are written and compile with the build. They did not run in this phase, by the code-first rule of 26 December 2026. The main session runs them on the joined version.

- [ ] T009 Run one comparison with two real models and dictate right after (`app/native/tests/transcriber-tests/models-compare-tests.swift`). Verify: the dictation uses the stored model.
- [ ] T010 Sweep widths and zoom steps (`app/native/tests/transcriber-tests/models-compare-tests.swift`). Verify: the suite prints `issues 0`.
- [ ] T011 Check keys, VoiceOver and Reduce Motion (`app/native/tests/transcriber-tests/models-compare-tests.swift`). Verify: the suite prints `issues 0`.
- [ ] T012 Measure performance again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no number is above the one from setup beyond its noise.
- [x] T013 Add the pictures and look at each (`app/native/tests/transcriber-tests/models-state-shots.swift`). Verify: one picture per listed state.
- [ ] T014 Update documents and changelog (`app/changelog/`). Verify: all checkers print `violations=0`.
- [ ] T015 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`.
- [ ] T016 Ask the operator to try the installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T017 Run the drawing loop of the parent spec for `models-2` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 025` prints `RESULT: PASSED`.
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

- [ ] CHK-010 [P0] `python3 scripts/checks/convention_check.py app` prints `violations=0`
- [ ] CHK-011 [P0] The compile log holds no error
- [ ] CHK-012 [P1] Comments explain the durable why and name no packet or task
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The `ModelsCompare` and `PerformanceBudgetTests` suites print `issues 0`
- [ ] CHK-021 [P0] Tests use a store of their own, never the settings or the library of the app
- [ ] CHK-022 [P1] Silent minutes, short recordings, stereo files and a deleted recording are tested
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] No clip and no text is logged or sent and temporary files are removed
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
