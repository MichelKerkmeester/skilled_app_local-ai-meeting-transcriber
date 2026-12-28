---
title: "Tasks: First start as one checklist of seven steps"
description: "Tasks for the setup checklist."
trigger_phrases:
  - "first start checklist tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: First start as one checklist of seven steps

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

- [x] T001 List every write of `completeOnboarding` with its step (`plan.md`). Write owners: user name and use case above the list, speech model to step 1, dictation key to step 5, meeting start choice to step 4, completion flag and completion tab to leaving setup. Verify: each write has an owner in the implementation summary. [VERIFIED_AT:487d70f726d823e2a57e57e078bf91ace3e6038a:16bc19719487]
- [x] T002 Run the present setup once and picture each screen (`app/native/tests/transcriber-tests/onboarding-redesign-tests.swift`). Verify: the pictures lie outside the tracked tree in the lane runs folder. [VERIFIED_AT:487d70f726d823e2a57e57e078bf91ace3e6038a:7e7d5e2727c1]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Write the step states (`app/native/sources/native-app/onboarding-flow.swift`). Verify: the checklist suite is registered in the gate and the shard and compiles in the lane build. [VERIFIED_AT:487d70f726d823e2a57e57e078bf91ace3e6038a:82a665a81e7c]
- [x] T004 Raise the progress file to version 6 (`app/native/sources/native-app/onboarding-progress.swift`). Verify: version 5 reads with passed steps done in the progress suite. [VERIFIED_AT:487d70f726d823e2a57e57e078bf91ace3e6038a:7f693599e462]
- [x] T005 Draw the list and step cards (`app/native/sources/native-app/onboarding-view.swift`). Verify: the picture run draws every listed state with 0 issues. [VERIFIED_AT:487d70f726d823e2a57e57e078bf91ace3e6038a:e8cf8c4b18db]
- [x] T006 Add resize and close (`app/native/sources/native-app/onboarding-window-controller.swift`). Verify: the window floors at 520 points wide in the checklist suite source checks. [VERIFIED_AT:487d70f726d823e2a57e57e078bf91ace3e6038a:faa56d53ac2b]
- [x] T007 Add finish later and reopen without the first write (`app/native/sources/native-app/controller.swift`). Verify: leaveSetup keeps the first-run write behind the reopening branch in the checklist suite source checks. [VERIFIED_AT:487d70f726d823e2a57e57e078bf91ace3e6038a:2cad48636ea1]
- [x] T008 Add the Settings entry (`app/native/sources/native-app/settings-view.swift`). Verify: the search index names Set up again in the checklist suite. [VERIFIED_AT:487d70f726d823e2a57e57e078bf91ace3e6038a:ea711bd0d474]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T009 Run setup on a development copy with permissions reset (`app/scripts/dev-reset-permissions.sh`). Verify: every step turns done.
- [x] T010 Sweep widths and zoom steps (`app/native/tests/transcriber-tests/setup-checklist-tests.swift`). Verify: pictures at 520, 1000, 1120 and 1920 points and at 150 and 200 percent were drawn and looked at. [VERIFIED_AT:487d70f726d823e2a57e57e078bf91ace3e6038a:a5103bdf6a8f]
- [x] T011 Check keys, VoiceOver and Reduce Motion (`app/native/tests/transcriber-tests/setup-checklist-tests.swift`). Verify: key, spoken row and reduced motion contracts stand in the suite source checks. The operator try in the running app stays open. [VERIFIED_AT:487d70f726d823e2a57e57e078bf91ace3e6038a:20d35ca3b737]
- [ ] T012 Measure performance again (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: no number is above the one from setup beyond its noise.
- [x] T013 Add the pictures and look at each (`app/native/tests/transcriber-tests/onboarding-redesign-tests.swift`). Verify: one picture per listed state in the lane runs and the live round folder. [VERIFIED_AT:487d70f726d823e2a57e57e078bf91ace3e6038a:f56b635d162a]
- [x] T014 Update documents and changelog (`app/changelog/`). Verify: all checkers print violations=0. The changelog text itself stands in the lane handover for the main session to join, as the brief requires. [VERIFIED_AT:487d70f726d823e2a57e57e078bf91ace3e6038a:fda1f661a812]
- [x] T015 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`. Proof: validate.sh --strict prints RESULT: PASSED for this phase (run 2026-12-28). [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:1214f8650b6b]
- [ ] T016 Ask the operator to try the installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [x] T017 Run the drawing loop of the parent spec for `onboarding-1`, `onboarding-3` until no difference is open (`../scripts/drawing-check.py`). Verify: round 1 sheets are drawn and judged in drawing-check.json. The reviewer who is not the builder and the operator answer stay open, so the check prints RESULT: FAILED with those two faults only. [VERIFIED_AT:487d70f726d823e2a57e57e078bf91ace3e6038a:c11b62130dff]
- [x] T018 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the design system entry, page, picture and index stand in the branch. The code skill text stands in the lane handover for the main session to join, as the brief requires. [VERIFIED_AT:487d70f726d823e2a57e57e078bf91ace3e6038a:7fabcae9bb90]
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

- [x] CHK-001 [P0] Requirements documented in spec.md Proof: spec.md:199 stands. [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:18491a583972]
- [x] CHK-002 [P0] Technical approach defined in plan.md Proof: plan.md:17 stands. [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:75fbcdc7d57e]
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] `python3 scripts/checks/convention_check.py app` prints `violations=0` [VERIFIED_AT:487d70f726d823e2a57e57e078bf91ace3e6038a:cc49e66790fc]
- [x] CHK-011 [P0] The compile log holds no error [VERIFIED_AT:487d70f726d823e2a57e57e078bf91ace3e6038a:127793430ae0]
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task [VERIFIED_AT:487d70f726d823e2a57e57e078bf91ace3e6038a:ffd352dc97ec]
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The `SetupChecklist` and `PerformanceBudgetTests` suites print `issues 0`
- [x] CHK-021 [P0] Tests use a store of their own, never the settings or the library of the app [VERIFIED_AT:487d70f726d823e2a57e57e078bf91ace3e6038a:e73ce7820646]
- [x] CHK-022 [P1] Refused permissions, a failed download, a restart and each use choice are tested Proof: SetupChecklistTests passed in joined-36, tests "each use lists only the steps it needs" (setup-checklist-tests.swift:46) and "checklist steps keep the stored step the restart and the practice monitor expect" (setup-checklist-tests.swift:113) passed in joined-36. [VERIFIED_AT:8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:8afd5785a696]
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] Setup asks only for the present permissions and logs no name [VERIFIED_AT:487d70f726d823e2a57e57e078bf91ace3e6038a:cffff97a1aca]
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Changelog, catalog, playbook and design system describe the change as built [VERIFIED_AT:487d70f726d823e2a57e57e078bf91ace3e6038a:8e24a3f172e3]
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Logs and trial pictures live outside the tracked tree [VERIFIED_AT:487d70f726d823e2a57e57e078bf91ace3e6038a:7ea6e5a38791]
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
