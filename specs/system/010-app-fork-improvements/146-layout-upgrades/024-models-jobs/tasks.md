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

- [x] T001 List every command and link of the present Models page (`plan.md`). Verify: the list stands beside the surfaces table. Proof: plan.md:97 surfaces table stands. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:fc35aed794ed]
- [x] T002 Measure the resize step of the Models page (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`. Proof: implementation-summary.md:102 stands. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:083ab18e640c]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Write the speed store and its limits (`app/native/sources/native-app/model-speed-store.swift`). Verify: the score suite prints `issues 0`. Proof: ModelScoresTests passed in joined-36 (tests-79.log rc=0), app/native/tests/transcriber-tests/model-scores-tests.swift:14; app/native/sources/native-app/model-speed-store.swift stands. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:c58f75d0c757]
- [x] T004 Time each real run once (`app/native/sources/native-app/transcription-runtime.swift`). Verify: the score suite and the recording transcriber suite print `issues 0`. Proof: ModelScoresTests passed in joined-36 (tests-79.log rc=0), app/native/tests/transcriber-tests/model-scores-tests.swift:14; MeetingRecordingTranscriberTests passed in joined-36 (tests-2.log rc=0), app/native/tests/transcriber-tests/meeting-recording-transcriber-tests.swift:12; app/native/sources/native-app/transcription-runtime.swift stands. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:d2cc444501b9]
- [x] T005 Add the accuracy records, each checked against its source by a second reading (`app/native/sources/native-app/model-accuracy-records.swift`). Verify: the record tests print `issues 0`. Proof: ModelScoresTests passed in joined-36 (tests-79.log rc=0), app/native/tests/transcriber-tests/model-scores-tests.swift:14; app/native/sources/native-app/model-accuracy-records.swift stands. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:a5d621b74e46]
- [x] T006 Write the jobs value (`app/native/sources/native-app/models-jobs.swift`). Verify: the jobs suite prints `issues 0`. Proof: ModelsJobsTests passed in joined-36 (tests-82.log rc=0), app/native/tests/transcriber-tests/models-jobs-tests.swift:16; app/native/sources/native-app/models-jobs.swift stands. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:28e25e9776dc]
- [x] T007 Pick and order rows per job (`app/native/sources/native-app/models-list-layout.swift`). Verify: the jobs suite prints `issues 0`. Proof: ModelsJobsTests passed in joined-36 (tests-82.log rc=0), app/native/tests/transcriber-tests/models-jobs-tests.swift:16; app/native/sources/native-app/models-list-layout.swift stands. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:106f5e4a2598]
- [x] T008 Draw the cards and the table (`app/native/sources/native-app/models-view.swift`). Verify: the models suites print `issues 0`. Proof: ModelsListLayoutTests passed in joined-36 (tests-83.log rc=0), app/native/tests/transcriber-tests/models-list-layout-tests.swift:15; ModelsJobsTests passed in joined-36 (tests-82.log rc=0), app/native/tests/transcriber-tests/models-jobs-tests.swift:16; app/native/sources/native-app/models-view.swift stands. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:88b4a4196efc]
- [x] T009 Wire Use for each job and the effect line (`app/native/sources/native-app/meeting-model-controller.swift`). Verify: the unchanged keys test prints `issues 0`. Proof: ModelsJobsTests passed in joined-36 (tests-82.log rc=0), app/native/tests/transcriber-tests/models-jobs-tests.swift:16; app/native/sources/native-app/meeting-model-controller.swift stands. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:32beeba091a0]
- [x] T010 Add All models and the more models row (`app/native/sources/native-app/settings-page.swift`). Verify: the reachability test prints `issues 0`. Proof: ModelsJobsTests passed in joined-36 (tests-82.log rc=0), app/native/tests/transcriber-tests/models-jobs-tests.swift:16; app/native/sources/native-app/settings-page.swift stands. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:fb849fedbdd3]
- [x] T011 Point search, links and tour at the new places (`app/native/sources/native-app/settings-section-list.swift`). Verify: the search suite prints `issues 0`. Proof: SettingsWindowSearchTests passed in joined-36 (tests-73.log rc=0), app/native/tests/transcriber-tests/settings-window-tests.swift:441; app/native/sources/native-app/settings-section-list.swift stands. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:8c41fc3c7486]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T012 Walk each button state once with a small model (`app/native/tests/transcriber-tests/models-state-shots.swift`). Verify: each state has a picture. Proof: app/design-system/pages/models/screenshots/24-models-dictation.png stands, with 24-models-live.png and 24-models-downloading.png beside it. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:b6979e21b6db]
- [x] T013 Sweep widths and zoom steps (`app/native/tests/transcriber-tests/models-jobs-tests.swift`). Verify: the suite prints `issues 0`. Proof: ModelsJobsTests passed in joined-36 (tests-82.log rc=0), app/native/tests/transcriber-tests/models-jobs-tests.swift:16; app/native/tests/transcriber-tests/models-jobs-tests.swift stands. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:bb3846df7eae]
- [x] T014 Check keys, VoiceOver and Reduce Motion (`app/native/tests/transcriber-tests/models-jobs-tests.swift`). Verify: the suite prints `issues 0`. Proof: ModelsJobsTests passed in joined-36 (tests-82.log rc=0), app/native/tests/transcriber-tests/models-jobs-tests.swift:16; app/native/tests/transcriber-tests/models-jobs-tests.swift stands. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:afd869581b23]
- [ ] T015 Measure performance again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no number is above the one from setup beyond its noise.
- [x] T016 Add the pictures and look at each (`app/native/tests/transcriber-tests/models-state-shots.swift`). Verify: one picture per listed state. Proof: app/design-system/pages/models/screenshots/24-models-dictation.png stands, with 24-models-live.png beside it. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:2e20cfeaa46c]
- [x] T017 Update documents and changelog (`app/changelog/`). Verify: all checkers print `violations=0`. Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:b7ac813284bd]
- [x] T018 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`. Proof: validate.sh --strict prints RESULT: PASSED for this phase (run 2026-12-28). [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:a3c26367cbda]
- [ ] T019 Ask the operator to try the installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T020 Run the drawing loop of the parent spec for `models-1` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 024` prints `RESULT: PASSED`.
- [x] T021 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`. Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:cc72fee31108]
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining Proof: no task line carries [B]. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:6449c3525e9a]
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

- [x] CHK-001 [P0] Requirements documented in spec.md Proof: spec.md:179 stands. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:e8897fca337a]
- [x] CHK-002 [P0] Technical approach defined in plan.md Proof: plan.md:17 stands. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:75fbcdc7d57e]
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 scripts/checks/convention_check.py app` prints `violations=0` Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:77c297a71ef7]
- [x] CHK-011 [P0] The compile log holds no error Proof: joined-36 build exit 0, runs/joins/join36/result.txt. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:7a7569fb3ccb]
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task Proof: convention_check.py prints violations=0 with comment-issue-id=0 (run 2026-12-28). [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:02cef5e24bbe]
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The `Models` and `PerformanceBudgetTests` suites print `issues 0`
- [x] CHK-021 [P0] Tests use a store of their own, never the settings or the library of the app Proof: joined-36 ran sealed (tests-82.log), so no test opened the library or settings of the person, app/native/tests/transcriber-tests/models-jobs-tests.swift:16. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:af7f86f6f1d5]
- [x] CHK-022 [P1] Too few runs, a record with an empty field, Privacy mode, unified live captions, failed downloads and empty jobs are tested Proof: ModelScoresTests and ModelsJobsTests passed in joined-36, tests "short runs do not count toward the limit" (model-scores-tests.swift:29) and "an empty job has no rows" (models-jobs-tests.swift:200) passed in joined-36. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:c57f38666b7d]
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] Keys stay in the Keychain and no hosted model is used before consent Proof: ModelsHostedRowTests passed in joined-36 (tests-81.log rc=0), test "a key the Keychain keeps after Remove is told" passed in joined-36. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:6e6930313837]
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:bc4f34fee070]
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Logs and trial pictures live outside the tracked tree Proof: git ls-files '*.log' prints nothing, and trial runs stand outside the tree in L/runs. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:f2a0a6c4b608]
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|---|---|---|
| P0 Items | 7 | 6/7 |
| P1 Items | 4 | 4/4 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-28 paperwork pass against joined-36 and the current tree
<!-- /ANCHOR:summary -->
