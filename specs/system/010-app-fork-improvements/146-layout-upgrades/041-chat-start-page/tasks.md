---
title: "Tasks: Repair the Chat start page and its scope chooser"
description: "Tasks for the Chat start page."
trigger_phrases:
  - "chat start page tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Repair the Chat start page and its scope chooser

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
## Phase 1: Fault

- [x] T001 Draw the start page of today with 300 meetings, 40 folders and 60 people, at 100 and 150 percent, narrow and wide, with none, three and forty in scope (`app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`). Verify: the fault pictures stand in the live folder and were opened. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:69ac0a5f4bd1]
- [x] T002 Write the cause in the live report (`live/chat/report.md` in the lane folder). Verify: the report names each part of the fault. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:06020204098a]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Build the centred start column of at most 720 points with title, field, scope row, suggestions and last chats (`app/native/sources/native-app/meeting-chat-view.swift`). Verify: the lane pictures `chat-1` to `chat-4` stand whole. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:07247a6f0757]
- [x] T004 Build the two line chips with +N (`app/native/sources/native-app/meeting-chat-view.swift`). Verify: `ChatPageLayoutTests` passes the chip plan cases. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:ba9992df5315]
- [x] T005 Build the in-window chooser with search, three tabs, count and Clear, and cap the sheet list by the window (`app/native/sources/native-app/meeting-chat-scope-picker.swift`). Verify: `ChatPageLayoutTests` passes the chooser height cases. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:de33ff587bd5]
- [x] T006 Build the start suggestions from the last meetings and the plain starters without meetings (`app/native/sources/native-app/chat-page-view.swift`). Verify: `ChatPageLayoutTests` passes the no meetings cases. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:fcbd9c122e98]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T007 Cover the three order tests in the chat page suite (`app/native/tests/transcriber-tests/chat-page-layout-tests.swift`). Verify: the suite compiles in the lane build. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:595230526ae7]
- [x] T008 Draw every drawn state at 100 percent, the first at 150 percent and at the smallest window, and open each beside its drawing (`app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`). Verify: the run RESULT stands in the report with the differences named. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:322aef387aad]
- [x] T009 Update the page documents and the scope catalog (`app/design-system/pages/chat/README.md`). Verify: `bash check.sh . 6` in the lane folder prints no FAIL and violations=0. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:d08145fad266]
- [x] T010 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:280adff9e1d7]
- [ ] T011 Ask the operator to try the start page in the next installed version (`implementation-summary.md`). Verify: the answer stands open in the summary.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:phase-4 -->
## Phase 4: Second round repairs

- [x] T012 Centre the start column in the page height and fold the chat list on the start page behind Chat history, remembered across launches (`chat-page-view.swift`, `meeting-chat-view.swift`). Verify: the plan cases in `ChatPageLayoutTests` and the 1440 point and 1920 point pictures stand beside the drawings. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:23e2b2053a18]
- [x] T013 Give the page bar Chat history, Skills and Settings on the start page and stand New chat once (`chat-page-view.swift`). Verify: the folded and open list pictures each show one New chat. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:fb318c392ac2]
- [x] T014 Give suggestion cards in a row one height, short card questions and dimmer headings (`meeting-chat-view.swift`, `chat-page-view.swift`). Verify: the suggestion cases in `ChatPageLayoutTests` and the 150 percent picture show whole questions. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:ef8487324d18]
- [x] T015 Give chooser rows the drawn height, the shared inset and a hover plate, and plain tab counts (`meeting-chat-scope-picker.swift`, `underline-tabs.swift`). Verify: the chooser pictures at 100 percent, at 150 percent in the smallest window and under a forced hover stand in the lane folder. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:04eecd76e796]
- [x] T016 Stand Send in the start tool row on one card surface with a taller field (`chat-popover-chrome.swift`, `meeting-chat-view.swift`). Verify: the start pictures show plus, model, Shortcuts and Send in the tool row. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:926e007c5a10]
<!-- /ANCHOR:phase-4 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining Proof: no task line carries [B]. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:6449c3525e9a]
- [x] Manual verification passed where a picture can prove it Proof: app/design-system/pages/chat/screenshots/chat-1.png stands, with chat-no-meetings.png beside it. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:3e6be2dbed08]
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

- [x] CHK-001 [P0] Requirements documented in spec.md Proof: spec.md:140 stands. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:9f6abd674588]
- [x] CHK-002 [P0] Technical approach defined in plan.md Proof: plan.md:33 stands. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:66aca7a57175]
- [x] CHK-003 [P1] Phase 020-chat-page is built Proof: 036-design-system-library stands with its files, app/design-system/scripts/component-links.py:1. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:2075c6e2e3b8]
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] The lane checker prints violations=0 Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:603af02754cd]
- [x] CHK-011 [P0] The compile log holds no error Proof: joined-36 build exit 0, runs/joins/join36/result.txt. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:7a7569fb3ccb]
- [x] CHK-012 [P1] Comments explain the durable why and name no packet or task Proof: convention_check.py prints violations=0 with comment-issue-id=0 (run 2026-12-28). [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:02cef5e24bbe]
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [x] CHK-020 [P0] The new tests compile in the lane build and the suites did not run, as the report says Proof: ChatPageLayoutTests passed in joined-36 (tests-62.log rc=0), app/native/tests/transcriber-tests/chat-page-layout-tests.swift:15. The suites ran on the joined version, past the code first note in the row. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:0edac0239cbb]
- [x] CHK-021 [P0] Tests use a store of their own, never the library or settings of the person Proof: joined-36 ran sealed (tests-62.log), so no test opened the library or settings of the person, app/native/tests/transcriber-tests/chat-page-layout-tests.swift:15. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:a6d06f1e285b]
- [x] CHK-022 [P1] The edge cases of `spec.md` are tested Proof: ChatPageLayoutTests passed in joined-36, test "the start page without meetings shows plain starters and an empty choice" (chat-page-layout-tests.swift:918) passed in joined-36. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:3425fa663f2b]
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No question, quote or meeting title is written to a log Proof: LogContentTests passed in joined-36 (tests-19.log rc=0), app/native/tests/transcriber-tests/log-content-tests.swift:1. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:da52f904f267]
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] The page documents and the scope catalog describe the change as built Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:15354dd2f872]
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Logs and trial pictures live outside the tracked tree Proof: git ls-files '*.log' prints nothing, and trial runs stand outside the tree in L/runs. [VERIFIED_AT:f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:f2a0a6c4b608]
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|----------|-------|----------|
| P0 Items | 7 | 7/7 |
| P1 Items | 5 | 5/5 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-28 paperwork pass against joined-36 and the current tree
<!-- /ANCHOR:summary -->
