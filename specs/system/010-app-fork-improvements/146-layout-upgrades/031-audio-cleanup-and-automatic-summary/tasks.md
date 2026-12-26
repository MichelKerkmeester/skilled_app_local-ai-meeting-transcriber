---
title: "Tasks: Delete meeting audio after a set time and choose automatic summaries"
description: "Tasks for audio clean up and automatic summaries."
trigger_phrases:
  - "audio cleanup and automatic summary tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Delete meeting audio after a set time and choose automatic summaries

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

- [ ] T001 List every reader of a recording path and every summary request (`plan.md`). Verify: the list stands beside the surfaces table.
- [ ] T002 Store the gap mark for both sides (`app/native/sources/native-app/meeting-session.swift`). Verify: the meeting session suites print `issues 0`.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T003 Write the plan and one test per guard (`app/native/sources/native-app/meeting-audio-cleanup.swift`). Verify: the cleanup suite prints `issues 0`.
- [ ] T004 Add the keep flag and removal records (`app/native/sources/transcriber-core/dictation-store.swift`). Verify: the store and cleanup suites print `issues 0`.
- [ ] T005 Write the preview, run and timer (`app/native/sources/native-app/controller.swift`). Verify: the preview equals run test prints `issues 0`.
- [ ] T006 Add rows and dialog (`app/native/sources/native-app/settings-view.swift`). Verify: the settings suites print `issues 0`.
- [ ] T007 Add the keep control and the reason line (`app/native/sources/native-app/meeting-detail-view.swift`). Verify: the meeting suites print `issues 0`.
- [ ] T008 Write the summary policy and use it at stop (`app/native/sources/native-app/meeting-summary-policy.swift`). Verify: the policy suite prints `issues 0`.
- [ ] T009 Use the policy on import, full pass and resume (`app/native/sources/native-app/controller.swift`). Verify: the policy suite prints `issues 0`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T010 Run the clean up on a copy of a library and compare the folder (`implementation-summary.md`). Verify: only counted files are gone.
- [ ] T011 Sweep widths and zoom steps (`app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift`). Verify: the suite prints `issues 0`.
- [ ] T012 Check keys, VoiceOver and Reduce Motion (`app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift`). Verify: the suite prints `issues 0`.
- [ ] T013 Measure performance again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no number is above the one from setup beyond its noise.
- [ ] T014 Add the pictures and look at each (`app/native/tests/transcriber-tests/settings-state-shots.swift`). Verify: one picture per listed state.
- [ ] T015 Update documents and changelog (`app/changelog/`). Verify: all checkers print `violations=0`.
- [ ] T016 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`.
- [ ] T017 Ask the operator to try the installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T018 Run the drawing loop of the parent spec for `settings-1` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 031` prints `RESULT: PASSED`.
- [ ] T019 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`.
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

- [ ] CHK-020 [P0] The `MeetingAudioCleanup` and `PerformanceBudgetTests` suites print `issues 0`
- [ ] CHK-021 [P0] Tests use a store of their own, never the settings or the library of the app
- [ ] CHK-022 [P1] Each guard, a failed removal, a moved folder and a shared file are tested
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] No file outside the meeting recordings folder can be removed and no title or path is logged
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
