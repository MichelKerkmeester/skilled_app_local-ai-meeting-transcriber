---
title: "Tasks: Put the meeting list beside the shell and let a drag insert it"
description: "Tasks for the Terminal page."
trigger_phrases:
  - "terminal meeting files tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Put the meeting list beside the shell and let a drag insert it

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

- [x] T001 Write down the budget numbers of a long list (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6:94d2eaa399a6]
- [x] T002 Read the send and bracketed paste code of the pinned terminal library (`app/native/sources/native-app/agent-terminal-view.swift`). Verify: the two call names stand in `implementation-summary.md`. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6:e5c7eb16c03d]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Write the drop text rule with its hostile titles (`app/native/sources/native-app/terminal-drop-text.swift`). Verify: the quoting and control character cases pass. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6:d9ee17ea3e8c]
- [x] T004 Allow one session per tab and end all in private mode (`app/native/sources/native-app/agent-terminal-view.swift`). Verify: `swift test --package-path app/native --filter AgentTerminal` passes. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6:60d2ad352c7e]
- [x] T005 Build the meeting list (`app/native/sources/native-app/terminal-meeting-list.swift`). Verify: the list, empty and long cases pass. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6:d6b8f39f1cb2]
- [x] T006 Build the page with tabs and drop target (`app/native/sources/native-app/terminal-page-view.swift`). Verify: the drag, tab and width cases pass. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6:a088d1c2af29]
- [x] T007 Point the sidebar row at the page (`app/native/sources/native-app/design-system/organisms/sidebar-view.swift`). Verify: the sidebar suites pass. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6:3fa9a6f94613]
- [x] T008 Keep the window face working with the same session (`app/native/sources/native-app/chat-window-controller.swift`). Verify: `swift test --package-path app/native --filter ChatWindowControllerTests` passes. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6:9b2dd16d6a73]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T009 Cover every requirement in the new suite (`app/native/tests/transcriber-tests/terminal-meeting-files-tests.swift`). Verify: `swift test --package-path app/native --filter TerminalMeetingFilesTests` passes. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6:132f6caac1d5]
- [ ] T010 Run the budgets again and compare with Setup (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: `swift test --package-path app/native --filter PerformanceBudgetTests` passes and both sets of numbers stand in `implementation-summary.md`.
- [x] T011 Draw and look at the states at 100, 150 and 200 percent in the smallest and a 1920 point window (`app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`). Verify: the picture run writes one picture per state and nothing is cut. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6:3939da0d2c07]
- [x] T012 Update documents and changelog (`app/changelog/v0.1.1.0.md`). Verify: `python3 scripts/checks/convention_check.py app` prints `violations=0`. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6:10bc99aed74b]
- [x] T013 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`. Proof: validate.sh --strict prints RESULT: PASSED for this phase (run 2026-12-28). [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:0545824cf15a]
- [ ] T014 Ask the operator to try it in the next installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T015 Run the drawing loop of the parent spec for `terminal-1` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 022` prints `RESULT: PASSED`.
- [x] T016 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6:902051375e21]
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

- [x] CHK-001 [P0] Requirements documented in spec.md Proof: spec.md:188 stands. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:7e6272a9bb9d]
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
- [x] CHK-021 [P0] Tests use a store of their own, never the library or settings of the person Proof: joined-36 ran sealed (tests-60.log), so no test opened the library or settings of the person, app/native/tests/transcriber-tests/terminal-meeting-files-tests.swift:16. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:8d6178897701]
- [x] CHK-022 [P1] The edge cases of `spec.md` are tested Proof: TerminalMeetingFilesTests passed in joined-36, test "An empty title inserts two single quotes" (terminal-meeting-files-tests.swift:85) passed in joined-36. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:8f827fa0740c]
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No dropped text, title or terminal output is written to a log Proof: LogContentTests passed in joined-36 (tests-19.log rc=0), app/native/tests/transcriber-tests/log-content-tests.swift:1. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:24f9dd30669d]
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
