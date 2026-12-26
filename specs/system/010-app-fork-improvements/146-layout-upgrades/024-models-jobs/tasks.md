---
title: "Tasks: Models arranged by the four jobs they do"
description: "Tasks for the job cards of Models."
trigger_phrases:
  - "models jobs tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Models arranged by the four jobs they do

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

- [ ] T001 List every command and link of the present Models page (`plan.md`). Verify: the list stands beside the surfaces table.
- [ ] T002 Measure the resize step of the Models page (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T003 Write the speed store and its limits (`app/native/sources/native-app/model-speed-store.swift`). Verify: the score suite prints `issues 0`.
- [ ] T004 Time each real run once (`app/native/sources/native-app/transcription-runtime.swift`). Verify: the score suite and the recording transcriber suite print `issues 0`.
- [ ] T005 Add the accuracy records, each checked against its source by a second reading (`app/native/sources/native-app/model-accuracy-records.swift`). Verify: the record tests print `issues 0`.
- [ ] T006 Write the jobs value (`app/native/sources/native-app/models-jobs.swift`). Verify: the jobs suite prints `issues 0`.
- [ ] T007 Pick and order rows per job (`app/native/sources/native-app/models-list-layout.swift`). Verify: the jobs suite prints `issues 0`.
- [ ] T008 Draw the cards and the table (`app/native/sources/native-app/models-view.swift`). Verify: the models suites print `issues 0`.
- [ ] T009 Wire Use for each job and the effect line (`app/native/sources/native-app/meeting-model-controller.swift`). Verify: the unchanged keys test prints `issues 0`.
- [ ] T010 Add All models and the more models row (`app/native/sources/native-app/settings-page.swift`). Verify: the reachability test prints `issues 0`.
- [ ] T011 Point search, links and tour at the new places (`app/native/sources/native-app/settings-section-list.swift`). Verify: the search suite prints `issues 0`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T012 Walk each button state once with a small model (`app/native/tests/transcriber-tests/models-state-shots.swift`). Verify: each state has a picture.
- [ ] T013 Sweep widths and zoom steps (`app/native/tests/transcriber-tests/models-jobs-tests.swift`). Verify: the suite prints `issues 0`.
- [ ] T014 Check keys, VoiceOver and Reduce Motion (`app/native/tests/transcriber-tests/models-jobs-tests.swift`). Verify: the suite prints `issues 0`.
- [ ] T015 Measure performance again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no number is above the one from setup beyond its noise.
- [ ] T016 Add the pictures and look at each (`app/native/tests/transcriber-tests/models-state-shots.swift`). Verify: one picture per listed state.
- [ ] T017 Update documents and changelog (`app/changelog/`). Verify: all checkers print `violations=0`.
- [ ] T018 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`.
- [ ] T019 Ask the operator to try the installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T020 Run the drawing loop of the parent spec for `models-1` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 024` prints `RESULT: PASSED`.
- [ ] T021 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`.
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

- [ ] CHK-020 [P0] The `Models` and `PerformanceBudgetTests` suites print `issues 0`
- [ ] CHK-021 [P0] Tests use a store of their own, never the settings or the library of the app
- [ ] CHK-022 [P1] Too few runs, a record with an empty field, Privacy mode, unified live captions, failed downloads and empty jobs are tested
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] Keys stay in the Keychain and no hosted model is used before consent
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
