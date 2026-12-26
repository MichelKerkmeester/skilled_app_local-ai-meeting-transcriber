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

- [x] T001 Write down the budget numbers of a long list (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6]
- [x] T002 Read the send and bracketed paste code of the pinned terminal library (`app/native/sources/native-app/agent-terminal-view.swift`). Verify: the two call names stand in `implementation-summary.md`. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Write the drop text rule with its hostile titles (`app/native/sources/native-app/terminal-drop-text.swift`). Verify: the quoting and control character cases pass. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6]
- [x] T004 Allow one session per tab and end all in private mode (`app/native/sources/native-app/agent-terminal-view.swift`). Verify: `swift test --package-path app/native --filter AgentTerminal` passes. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6]
- [x] T005 Build the meeting list (`app/native/sources/native-app/terminal-meeting-list.swift`). Verify: the list, empty and long cases pass. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6]
- [x] T006 Build the page with tabs and drop target (`app/native/sources/native-app/terminal-page-view.swift`). Verify: the drag, tab and width cases pass. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6]
- [x] T007 Point the sidebar row at the page (`app/native/sources/native-app/design-system/organisms/sidebar-view.swift`). Verify: the sidebar suites pass. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6]
- [x] T008 Keep the window face working with the same session (`app/native/sources/native-app/chat-window-controller.swift`). Verify: `swift test --package-path app/native --filter ChatWindowControllerTests` passes. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T009 Cover every requirement in the new suite (`app/native/tests/transcriber-tests/terminal-meeting-files-tests.swift`). Verify: `swift test --package-path app/native --filter TerminalMeetingFilesTests` passes. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6]
- [ ] T010 Run the budgets again and compare with Setup (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: `swift test --package-path app/native --filter PerformanceBudgetTests` passes and both sets of numbers stand in `implementation-summary.md`.
- [x] T011 Draw and look at the states at 100, 150 and 200 percent in the smallest and a 1920 point window (`app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`). Verify: the picture run writes one picture per state and nothing is cut. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6]
- [x] T012 Update documents and changelog (`app/changelog/v0.1.1.0.md`). Verify: `python3 scripts/checks/convention_check.py app` prints `violations=0`. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6]
- [ ] T013 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`.
- [ ] T014 Ask the operator to try it in the next installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T015 Run the drawing loop of the parent spec for `terminal-1` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 022` prints `RESULT: PASSED`.
- [x] T016 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`. [VERIFIED_AT:408d8ea3b9321ee1603ec60ed2883de9454915f6]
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
- [ ] CHK-003 [P1] Phase 001-shared-page-parts is built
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

- [ ] CHK-020 [P0] The new suite, the suites of the changed files and the budget suite pass
- [ ] CHK-021 [P0] Tests use a store of their own, never the library or settings of the person
- [ ] CHK-022 [P1] The edge cases of `spec.md` are tested
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] No dropped text, title or terminal output is written to a log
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
|----------|-------|----------|
| P0 Items | 7 | 0/7 |
| P1 Items | 5 | 0/5 |
| P2 Items | 0 | 0/0 |

**Verification Date**: none, nothing is built
<!-- /ANCHOR:summary -->

---
