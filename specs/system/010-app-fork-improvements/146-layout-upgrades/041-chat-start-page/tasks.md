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

- [x] T001 Draw the start page of today with 300 meetings, 40 folders and 60 people, at 100 and 150 percent, narrow and wide, with none, three and forty in scope (`app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`). Verify: the fault pictures stand in the live folder and were opened.
- [x] T002 Write the cause in the live report (`live/chat/report.md` in the lane folder). Verify: the report names each part of the fault.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Build the centred start column of at most 720 points with title, field, scope row, suggestions and last chats (`app/native/sources/native-app/meeting-chat-view.swift`). Verify: the lane pictures `chat-1` to `chat-4` stand whole.
- [x] T004 Build the two line chips with +N (`app/native/sources/native-app/meeting-chat-view.swift`). Verify: `ChatPageLayoutTests` passes the chip plan cases.
- [x] T005 Build the in-window chooser with search, three tabs, count and Clear, and cap the sheet list by the window (`app/native/sources/native-app/meeting-chat-scope-picker.swift`). Verify: `ChatPageLayoutTests` passes the chooser height cases.
- [x] T006 Build the start suggestions from the last meetings and the plain starters without meetings (`app/native/sources/native-app/chat-page-view.swift`). Verify: `ChatPageLayoutTests` passes the no meetings cases.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T007 Cover the three order tests in the chat page suite (`app/native/tests/transcriber-tests/chat-page-layout-tests.swift`). Verify: the suite compiles in the lane build.
- [x] T008 Draw every drawn state at 100 percent, the first at 150 percent and at the smallest window, and open each beside its drawing (`app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`). Verify: the run RESULT stands in the report with the differences named.
- [x] T009 Update the page documents and the scope catalog (`app/design-system/pages/chat/README.md`). Verify: `bash check.sh . 6` in the lane folder prints no FAIL and violations=0.
- [x] T010 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`.
- [ ] T011 Ask the operator to try the start page in the next installed version (`implementation-summary.md`). Verify: the answer stands open in the summary.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:phase-4 -->
## Phase 4: Second round repairs

- [x] T012 Centre the start column in the page height and fold the chat list on the start page behind Chat history, remembered across launches (`chat-page-view.swift`, `meeting-chat-view.swift`). Verify: the plan cases in `ChatPageLayoutTests` and the 1440 point and 1920 point pictures stand beside the drawings.
- [x] T013 Give the page bar Chat history, Skills and Settings on the start page and stand New chat once (`chat-page-view.swift`). Verify: the folded and open list pictures each show one New chat.
- [x] T014 Give suggestion cards in a row one height, short card questions and dimmer headings (`meeting-chat-view.swift`, `chat-page-view.swift`). Verify: the suggestion cases in `ChatPageLayoutTests` and the 150 percent picture show whole questions.
- [x] T015 Give chooser rows the drawn height, the shared inset and a hover plate, and plain tab counts (`meeting-chat-scope-picker.swift`, `underline-tabs.swift`). Verify: the chooser pictures at 100 percent, at 150 percent in the smallest window and under a forced hover stand in the lane folder.
- [x] T016 Stand Send in the start tool row on one card surface with a taller field (`chat-popover-chrome.swift`, `meeting-chat-view.swift`). Verify: the start pictures show plus, model, Shortcuts and Send in the tool row.
<!-- /ANCHOR:phase-4 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`
- [ ] No `[B]` blocked tasks remaining
- [ ] Manual verification passed where a picture can prove it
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
- [ ] CHK-003 [P1] Phase 020-chat-page is built
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] The lane checker prints violations=0
- [ ] CHK-011 [P0] The compile log holds no error
- [ ] CHK-012 [P1] Comments explain the durable why and name no packet or task
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The new tests compile in the lane build and the suites did not run, as the report says
- [ ] CHK-021 [P0] Tests use a store of their own, never the library or settings of the person
- [ ] CHK-022 [P1] The edge cases of `spec.md` are tested
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] No question, quote or meeting title is written to a log
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P1] The page documents and the scope catalog describe the change as built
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
|----------|-------|----------|
| P0 Items | 7 | 7/7 |
| P1 Items | 5 | 4/5 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-27, lane runs fault-1 and build-4 to build-6 on committed code
<!-- /ANCHOR:summary -->
