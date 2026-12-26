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

- [x] T001 Write down the budget numbers for chat search, thread scroll and a resize step (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`.
- [x] T002 Split the message, composer and history parts with no change in behavior (`app/native/sources/native-app/meeting-chat-view.swift`). Verify: `swift test --package-path app/native --filter ChatPopoverLayoutTests` passes.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Build the page with three parts and the fold rules (`app/native/sources/native-app/chat-page-view.swift`). Verify: `swift test --package-path app/native --filter ChatPageLayoutTests` passes the column and width cases.
- [x] T004 Build the list column and the new chat state (`app/native/sources/native-app/chat-page-view.swift`). Verify: the list and new chat cases pass.
- [x] T005 Move scope chips, model, Attach and Shortcuts into the composer (`app/native/sources/native-app/chat-popover-chrome.swift`). Verify: the scope cases pass.
- [x] T006 Remember the scope used last and add Shift-Command-O for New chat (`app/native/sources/native-app/meeting-chat-coordinator.swift`). Verify: the starting scope and keyboard cases pass.
- [x] T007 Host chat settings in the Settings tab (`app/native/sources/native-app/chat-settings-inspector.swift`). Verify: `swift test --package-path app/native --filter ChatModelSettingsTests` passes.
- [x] T008 Build the source pane with times and Play (`app/native/sources/native-app/chat-source-pane.swift`). Verify: the source and time cases pass.
- [x] T009 Make marks choose a source in the pane (`app/native/sources/native-app/meeting-chat-citation-view.swift`). Verify: the source action cases pass.
- [x] T010 Add the step list and the newest answer actions (`app/native/sources/native-app/meeting-chat-coordinator.swift`). Verify: the answering and action cases pass.
- [x] T011 Add the optional follow-ups to the answer format and the turn (`app/native/sources/native-app/meeting-chat-client.swift`). Verify: the follow-up cases and the meeting chat client suite pass.
- [x] T012 Point the sidebar entry and Find at the page (`app/native/sources/native-app/controller.swift`). Verify: the find owner tests pass.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T013 Cover every requirement in the new suite (`app/native/tests/transcriber-tests/chat-page-layout-tests.swift`). Verify: `swift test --package-path app/native --filter ChatPageLayoutTests` passes.
- [x] T014 Run the budgets again and compare with Setup (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: `swift test --package-path app/native --filter PerformanceBudgetTests` passes and both sets of numbers stand in `implementation-summary.md`.
- [x] T015 Draw and look at the states at 100, 150 and 200 percent in the smallest and a 1920 point window (`app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`). Verify: the picture run writes one picture per state and nothing is cut.
- [x] T016 Update documents and changelog (`app/changelog/v0.1.1.0.md`). Verify: `python3 scripts/checks/convention_check.py app` prints `violations=0`.
- [x] T017 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`.
- [ ] T018 Ask the operator to try it in the next installed version (`implementation-summary.md`). Verify: the answer is quoted there.
- [ ] T019 Run the drawing loop of the parent spec for `chat-1`, `chat-2`, `chat-3` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 020` prints `RESULT: PASSED`.
- [x] T020 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`.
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

- [ ] CHK-030 [P0] No question, quote or meeting title is written to a log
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
| P0 Items | 7 | 7/7 |
| P1 Items | 5 | 4/5 |
| P2 Items | 0 | 0/0 |

**Verification Date**: 2026-12-26, lane run 5 passed on committed code
<!-- /ANCHOR:summary -->

---
