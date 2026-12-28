---
title: "Tasks: Make Chat a page with scope, steps and numbered sources"
description: "Tasks for the Chat page."
trigger_phrases:
  - "chat page tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Make Chat a page with scope, steps and numbered sources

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
## Phase 1: Setup

- [x] T001 Write down the budget numbers for chat search, thread scroll and a resize step (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:8a381d9bceff]
- [x] T002 Split the message, composer and history parts with no change in behavior (`app/native/sources/native-app/meeting-chat-view.swift`). Verify: `swift test --package-path app/native --filter ChatPopoverLayoutTests` passes. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:1362e65d93d3]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Build the page with three parts and the fold rules (`app/native/sources/native-app/chat-page-view.swift`). Verify: `swift test --package-path app/native --filter ChatPageLayoutTests` passes the column and width cases. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:c46aa5029d57]
- [x] T004 Build the list column and the new chat state (`app/native/sources/native-app/chat-page-view.swift`). Verify: the list and new chat cases pass. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:b5b4467ebd97]
- [x] T005 Move scope chips, model, Attach and Shortcuts into the composer (`app/native/sources/native-app/chat-popover-chrome.swift`). Verify: the scope cases pass. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:9512570f7881]
- [x] T006 Remember the scope used last and add Shift-Command-O for New chat (`app/native/sources/native-app/meeting-chat-coordinator.swift`). Verify: the starting scope and keyboard cases pass. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:b0a3833bd229]
- [x] T007 Host chat settings in the Settings tab (`app/native/sources/native-app/chat-settings-inspector.swift`). Verify: `swift test --package-path app/native --filter ChatModelSettingsTests` passes. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:a558dc73bb17]
- [x] T008 Build the source pane with times and Play (`app/native/sources/native-app/chat-source-pane.swift`). Verify: the source and time cases pass. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:dea6168956c5]
- [x] T009 Make marks choose a source in the pane (`app/native/sources/native-app/meeting-chat-citation-view.swift`). Verify: the source action cases pass. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:cc58528e36e4]
- [x] T010 Add the step list and the newest answer actions (`app/native/sources/native-app/meeting-chat-coordinator.swift`). Verify: the answering and action cases pass. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:664b6e59ff37]
- [x] T011 Add the optional follow-ups to the answer format and the turn (`app/native/sources/native-app/meeting-chat-client.swift`). Verify: the follow-up cases and the meeting chat client suite pass. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:1de1fc8f0b00]
- [x] T012 Point the sidebar entry and Find at the page (`app/native/sources/native-app/controller.swift`). Verify: the find owner tests pass. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:e8f8d880708d]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T013 Cover every requirement in the new suite (`app/native/tests/transcriber-tests/chat-page-layout-tests.swift`). Verify: `swift test --package-path app/native --filter ChatPageLayoutTests` passes. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:d77e19a7fd5c]
- [x] T014 Run the budgets again and compare with Setup (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: `swift test --package-path app/native --filter PerformanceBudgetTests` passes and both sets of numbers stand in `implementation-summary.md`. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:dc468195ca6e]
- [x] T015 Draw and look at the states at 100, 150 and 200 percent in the smallest and a 1920 point window (`app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`). Verify: the picture run writes one picture per state and nothing is cut. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:105a4c07c959]
- [x] T016 Update documents and changelog (`app/changelog/v0.1.1.0.md`). Verify: `python3 scripts/checks/convention_check.py app` prints `violations=0`. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:d5c784f7dd5b]
- [x] T017 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:fc124a173c0b]
- [ ] T018 Ask the operator to try it in the next installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T019 Run the drawing loop of the parent spec for `chat-1`, `chat-2`, `chat-3` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 020` prints `RESULT: PASSED`.
- [x] T020 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:91b572520f9b]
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
|----------|----------|-------------------|
| **[P0]** | HARD BLOCKER | Cannot claim done until complete |
| **[P1]** | Required | Must complete OR get user approval |
| **[P2]** | Optional | Can defer with documented reason |
<!-- /ANCHOR:protocol -->

---

<!-- ANCHOR:pre-impl -->
## Pre-Implementation

- [x] CHK-001 [P0] Requirements documented in spec.md Proof: spec.md:235 stands. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:4a51dae6f0eb]
- [x] CHK-002 [P0] Technical approach defined in plan.md Proof: plan.md:17 stands. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:75fbcdc7d57e]
- [x] CHK-003 [P1] Phase 001-shared-page-parts is built Proof: 001-shared-page-parts stands with its files, app/native/sources/native-app/design-system/molecules/list-row.swift:1. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:6349598b75d8]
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

- [ ] CHK-020 [P0] The new suite, the suites of the changed files and the budget suite pass
- [x] CHK-021 [P0] Tests use a store of their own, never the library or settings of the person Proof: joined-36 ran sealed (tests-62.log), so no test opened the library or settings of the person, app/native/tests/transcriber-tests/chat-page-layout-tests.swift:15. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:a6d06f1e285b]
- [x] CHK-022 [P1] The edge cases of `spec.md` are tested Proof: ChatPageLayoutTests passed in joined-36, test "the longest source titles stand whole in a card of the narrow pane" (chat-page-layout-tests.swift:612) passed in joined-36. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:789cbee1a204]
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No question, quote or meeting title is written to a log Proof: LogContentTests passed in joined-36 (tests-19.log rc=0), app/native/tests/transcriber-tests/log-content-tests.swift:1. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:da52f904f267]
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
|----------|-------|----------|
| P0 Items | 7 | 6/7 |
| P1 Items | 5 | 5/5 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-28 paperwork pass against joined-36 and the current tree
<!-- /ANCHOR:summary -->

---
