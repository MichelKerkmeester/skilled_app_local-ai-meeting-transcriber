---
title: "Tasks: A voice test that shows words live"
description: "Tasks for the voice test."
trigger_phrases:
  - "first start voice test tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: A voice test that shows words live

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

- [x] T001 Read how a live session is fed and finished (`plan.md`). Verify: the calls stand in `makeBufferedTranscriptionSession` and the buffered session enqueue and cancel used by the voice test session. [VERIFIED_AT:4b1665ffb9979cf8ae73c601d579a806deb6591a:c66aac3605bc]
- [ ] T002 Record level values of two microphones (`implementation-summary.md`). Verify: the values stand there. Open for a person with a real microphone. No test here opens one.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Write level and word match (`app/native/sources/native-app/voice-test-session.swift`). Verify: the rules stand in `VoiceTestJudge` and `VoiceTestThresholds` and compile in the lane build. The suite itself runs on the joined version by the code first lane rule. [VERIFIED_AT:4b1665ffb9979cf8ae73c601d579a806deb6591a:47eafca99e2a]
- [x] T004 Add capture, live session and stop paths (`app/native/sources/native-app/voice-test-session.swift`). Verify: one test per way out stands in the voice test suite and the suite compiles in the lane build. [VERIFIED_AT:4b1665ffb9979cf8ae73c601d579a806deb6591a:8b285c6f670e]
- [x] T005 Draw the card (`app/native/sources/native-app/voice-test-card.swift`). Verify: the picture run draws every listed state in lane runs build-1 to build-4. [VERIFIED_AT:4b1665ffb9979cf8ae73c601d579a806deb6591a:5f9f5448a3a4]
- [x] T006 Show it in step 3 and stop it on meeting start (`app/native/sources/native-app/onboarding-view.swift`). Verify: the card stands in step 3, the practice stands in the Dictation key step and `stopVoiceTestForMeetingStart` stands first in `startMeetingRecording`. The onboarding suites compile in the lane build and run on the joined version. [VERIFIED_AT:4b1665ffb9979cf8ae73c601d579a806deb6591a:6bebe2358824]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T007 Say the sentence with three microphones (`app/native/tests/transcriber-tests/voice-test-tests.swift`). Verify: the operator reports each result. Open for a person with a real microphone.
- [x] T008 Sweep widths and zoom steps (`app/native/tests/transcriber-tests/voice-test-tests.swift`). Verify: pictures at 560, 1000, 1120 and 1920 points and at 150 and 200 percent were drawn in lane runs build-3, zoom150 and zoom200 and looked at. The width sweep test compiles in the lane build and runs on the joined version. [VERIFIED_AT:4b1665ffb9979cf8ae73c601d579a806deb6591a:1a11e225df86]
- [x] T009 Check keys, VoiceOver and Reduce Motion (`app/native/tests/transcriber-tests/voice-test-tests.swift`). Verify: the Escape, Return, spoken result and reduced motion contracts stand in the suite and the card. The operator try in the running app stays open. [VERIFIED_AT:4b1665ffb9979cf8ae73c601d579a806deb6591a:d36a8d74d75c]
- [ ] T010 Measure performance again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no number is above the one from setup beyond its noise. Not taken here. The code first lane rule reserves it for the joined run and the before numbers stand in runs/002/base.
- [x] T011 Add the pictures and look at each (`app/native/tests/transcriber-tests/onboarding-redesign-tests.swift`). Verify: one picture per listed state in the lane runs and the live round folders. [VERIFIED_AT:4b1665ffb9979cf8ae73c601d579a806deb6591a:6ac73c0c66fc]
- [x] T012 Update documents and changelog (`app/changelog/`). Verify: all checkers print `violations=0`. The changelog text itself stands in the lane handover for the main session to join, as the brief requires. [VERIFIED_AT:4b1665ffb9979cf8ae73c601d579a806deb6591a:ad6cd49c9f4d]
- [x] T013 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`. [VERIFIED_AT:4b1665ffb9979cf8ae73c601d579a806deb6591a:ad50cafe8f87]
- [ ] T014 Ask the operator to try the installed version (`implementation-summary.md`). Verify: the answer is quoted there. Open.
- [x] T015 Run the drawing loop of the parent spec for `onboarding-2` (`../scripts/drawing-check.py`). Verify: the rounds are drawn in the lane runs and looked at beside the drawing in drawing-check.json rounds. The reviewer who is not the builder and the operator answer stay open, so the check prints RESULT: FAILED with those two faults only. [VERIFIED_AT:4b1665ffb9979cf8ae73c601d579a806deb6591a:ad3dfe6b7468]
- [x] T016 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the design system paragraph stands in the branch and the code skill text stands in the lane handover for the main session to join, as the brief requires. The manifest and catalogue tests compile in the lane build and run on the joined version. [VERIFIED_AT:4b1665ffb9979cf8ae73c601d579a806deb6591a:cf3ec870e27c]
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining Proof: no task line carries [B]. [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:6449c3525e9a]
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

- [x] CHK-001 [P0] Requirements documented in spec.md [VERIFIED_AT:4b1665ffb9979cf8ae73c601d579a806deb6591a:6b81ec863404]
- [x] CHK-002 [P0] Technical approach defined in plan.md [VERIFIED_AT:4b1665ffb9979cf8ae73c601d579a806deb6591a:d316328cc723]
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 scripts/checks/convention_check.py app` prints `violations=0` [VERIFIED_AT:4b1665ffb9979cf8ae73c601d579a806deb6591a:cc49e66790fc]
- [x] CHK-011 [P0] The compile log holds no error [VERIFIED_AT:4b1665ffb9979cf8ae73c601d579a806deb6591a:127793430ae0]
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task [VERIFIED_AT:4b1665ffb9979cf8ae73c601d579a806deb6591a:ffd352dc97ec]
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The `VoiceTest` and `PerformanceBudgetTests` suites print `issues 0`. Not run on phase runs by the code first lane rule. Open for the joined run.
- [x] CHK-021 [P0] Tests use a store of their own, never the settings or the library of the app [VERIFIED_AT:4b1665ffb9979cf8ae73c601d579a806deb6591a:e73ce7820646]
- [x] CHK-022 [P1] Silence, a quiet voice, a wrong sentence and a lost device are tested. The tests stand in the suite and compile in the lane build. Execution stays with the joined run. Proof: VoiceTestTests passed in joined-36, tests "the level rule reads silence, quiet and loud buffers on the present scale" (voice-test-tests.swift:225) and "a failed device stops the capture and offers Again" (voice-test-tests.swift:459) passed in joined-36. [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:3fc5329553c2]
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No audio and no text is stored, logged or sent [VERIFIED_AT:4b1665ffb9979cf8ae73c601d579a806deb6591a:be2c56d4a8d6]
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built. The changelog text stands in the lane handover for the main session to join. [VERIFIED_AT:4b1665ffb9979cf8ae73c601d579a806deb6591a:ab38717621b4]
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Logs and trial pictures live outside the tracked tree [VERIFIED_AT:4b1665ffb9979cf8ae73c601d579a806deb6591a:7ea6e5a38791]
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
