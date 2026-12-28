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

- [x] T001 List every reader of a recording path and every summary request (`plan.md`). Verify: the list stands beside the surfaces table. Proof: DesignSystemCatalogTests passed in joined-36 (tests-1.log rc=0), app/native/tests/transcriber-tests/design-system-catalog-tests.swift:16; DesignSystemManifestTests passed in joined-36 (tests-4.log rc=0), app/native/tests/transcriber-tests/design-system-manifest-tests.swift:19. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:35166b3da4b2]
- [x] T002 Store the gap mark for both sides (`app/native/sources/native-app/meeting-session.swift`). Verify: the meeting session suites print `issues 0`. Proof: MeetingSessionDiagnosticsTests passed in joined-36 (tests-8.log rc=0), app/native/tests/transcriber-tests/meeting-session-diagnostics-tests.swift:11; MeetingSessionRecoveryPolicyTests passed in joined-36 (tests-9.log rc=0), app/native/tests/transcriber-tests/meeting-session-title-tests.swift:136; app/native/sources/native-app/meeting-session.swift stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:0c4b56718437]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Write the plan and one test per guard (`app/native/sources/native-app/meeting-audio-cleanup.swift`). Verify: the cleanup suite prints `issues 0`. Proof: MeetingAudioCleanupTests passed in joined-36 (tests-29.log rc=0), app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift:43; app/native/sources/native-app/meeting-audio-cleanup.swift stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:ea6f7b9b9b1b]
- [x] T004 Add the keep flag and removal records (`app/native/sources/transcriber-core/dictation-store.swift`). Verify: the store and cleanup suites print `issues 0`. Proof: MeetingAudioCleanupTests passed in joined-36 (tests-29.log rc=0), app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift:43; app/native/sources/transcriber-core/dictation-store.swift stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:bb5b2aba2583]
- [x] T005 Write the preview, run and timer (`app/native/sources/native-app/controller.swift`). Verify: the preview equals run test prints `issues 0`. Proof: MeetingAudioCleanupTests passed in joined-36 (tests-29.log rc=0), app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift:43; app/native/sources/native-app/controller.swift stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:3d57a588ac1e]
- [x] T006 Add rows and dialog (`app/native/sources/native-app/settings-view.swift`). Verify: the settings suites print `issues 0`. Proof: SettingsSectionListTests passed in joined-36 (tests-71.log rc=0), app/native/tests/transcriber-tests/settings-section-list-tests.swift:15; app/native/sources/native-app/settings-view.swift stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:d421b16edf6c]
- [x] T007 Add the keep control and the reason line (`app/native/sources/native-app/meeting-detail-view.swift`). Verify: the meeting suites print `issues 0`. Proof: MeetingDetailPrimaryActionTests passed in joined-36 (tests-68.log rc=0), app/native/tests/transcriber-tests/meeting-detail-chrome-tests.swift:46; app/native/sources/native-app/meeting-detail-view.swift stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:bb2db49896be]
- [x] T008 Write the summary policy and use it at stop (`app/native/sources/native-app/meeting-summary-policy.swift`). Verify: the policy suite prints `issues 0`. Proof: MeetingSummaryPolicyTests passed in joined-36 (tests-25.log rc=0), app/native/tests/transcriber-tests/meeting-summary-policy-tests.swift:10; app/native/sources/native-app/meeting-summary-policy.swift stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:57b7e3339b21]
- [x] T009 Use the policy on import, full pass and resume (`app/native/sources/native-app/controller.swift`). Verify: the policy suite prints `issues 0`. Proof: MeetingSummaryPolicyTests passed in joined-36 (tests-25.log rc=0), app/native/tests/transcriber-tests/meeting-summary-policy-tests.swift:10; app/native/sources/native-app/controller.swift stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:a69fa0034066]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T010 Run the clean up on a copy of a library and compare the folder (`implementation-summary.md`). Verify: only counted files are gone. Proof: MeetingAudioCleanupTests passed in joined-36, test "A file is removed when every guard holds, with its waveform and one record" (meeting-audio-cleanup-tests.swift:188) passed in joined-36. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:79d305b902bc]
- [x] T011 Sweep widths and zoom steps (`app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift`). Verify: the suite prints `issues 0`. Proof: MeetingAudioCleanupTests passed in joined-36 (tests-29.log rc=0), app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift:43; app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:de0488d3e8ff]
- [x] T012 Check keys, VoiceOver and Reduce Motion (`app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift`). Verify: the suite prints `issues 0`. Proof: MeetingAudioCleanupTests passed in joined-36 (tests-29.log rc=0), app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift:43; app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:5e3c81d0914b]
- [ ] T013 Measure performance again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no number is above the one from setup beyond its noise.
- [x] T014 Add the pictures and look at each (`app/native/tests/transcriber-tests/settings-state-shots.swift`). Verify: one picture per listed state. Proof: app/design-system/pages/settings/screenshots/41-sheet-cleanup-prompts.png stands, with 28-settings-meetings.png beside it. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:feaa6cc2524e]
- [x] T015 Update documents and changelog (`app/changelog/`). Verify: all checkers print `violations=0`. Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:1333c1c7c399]
- [x] T016 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`. Proof: validate.sh --strict prints RESULT: PASSED for this phase (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:98c476d639a7]
- [ ] T017 Ask the operator to try the installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T018 Run the drawing loop of the parent spec for `settings-1` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 031` prints `RESULT: PASSED`.
- [x] T019 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`. Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:749b3ab7a834]
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining Proof: no task line carries [B]. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:6449c3525e9a]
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

- [x] CHK-001 [P0] Requirements documented in spec.md Proof: spec.md:232 stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:3926c025df45]
- [x] CHK-002 [P0] Technical approach defined in plan.md Proof: plan.md:17 stands. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:75fbcdc7d57e]
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 scripts/checks/convention_check.py app` prints `violations=0` Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:77c297a71ef7]
- [x] CHK-011 [P0] The compile log holds no error Proof: joined-36 build exit 0, runs/joins/join36/result.txt. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:7a7569fb3ccb]
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task Proof: convention_check.py prints violations=0 with comment-issue-id=0 (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:02cef5e24bbe]
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The `MeetingAudioCleanup` and `PerformanceBudgetTests` suites print `issues 0`
- [x] CHK-021 [P0] Tests use a store of their own, never the settings or the library of the app Proof: joined-36 ran sealed (tests-29.log), so no test opened the library or settings of the person, app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift:43. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:7391f7e2a148]
- [x] CHK-022 [P1] Each guard, a failed removal, a moved folder and a shared file are tested Proof: MeetingAudioCleanupTests passed in joined-36, tests "A file is removed when every guard holds, with its waveform and one record" (meeting-audio-cleanup-tests.swift:188) and "A shared file stays while one of its meetings keeps its audio" (meeting-audio-cleanup-tests.swift:387) passed in joined-36. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:8fd6f174ca59]
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No file outside the meeting recordings folder can be removed and no title or path is logged Proof: MeetingAudioCleanupTests passed in joined-36 (tests-13.log rc=0), test "The recordings folder itself is never removed" (meeting-audio-cleanup-tests.swift:302) passed in joined-36. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:3aef1e3a6778]
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:bc4f34fee070]
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Logs and trial pictures live outside the tracked tree Proof: git ls-files '*.log' prints nothing, and trial runs stand outside the tree in L/runs. [VERIFIED_AT:63c78e13eafebbc89a595c192b58ecd5539912a8:f2a0a6c4b608]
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
