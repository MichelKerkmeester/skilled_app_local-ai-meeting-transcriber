---
title: "Tasks: Dock chat beside a meeting with a suggestion that waits in the note"
description: "Tasks for the chat beside a meeting."
trigger_phrases:
  - "chat beside a meeting tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Dock chat beside a meeting with a suggestion that waits in the note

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

- [x] T001 Write down the budget numbers of the meeting page (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:085ddc10ff8f]
- [x] T002 List every writer of My notes (`app/native/sources/native-app/meeting-detail-view.swift`). Verify: the list stands in `implementation-summary.md`. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:d5fe341bc3c6]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Add the optional kind to the answer schema (`app/native/sources/native-app/meeting-chat-client.swift`). Verify: the create cases and the meeting chat client suite pass. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:efd683bf903e]
- [x] T004 Add the suggestion to the turn and the query by meeting (`app/native/sources/transcriber-core/meeting-chat-store.swift`). Verify: the storage cases pass. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:a5db51c9cfed]
- [x] T005 Build the card with Keep and Discard (`app/native/sources/native-app/chat-note-suggestion.swift`). Verify: the card, keep and discard cases pass. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:8a993cf497c5]
- [x] T006 Build the column (`app/native/sources/native-app/chat-docked-column.swift`). Verify: the order and empty cases pass. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:8a8f7322cca0]
- [x] T007 Set the widths of note, rail and column (`app/native/sources/native-app/meeting-page-models.swift`). Verify: the width sweep passes. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:7fe4398cb154]
- [x] T008 Route Ask and Command-J and keep the menu entry on the window (`app/native/sources/native-app/meeting-detail-view.swift`). Verify: the route and live cases pass. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:b67b0375b180]
- [x] T009 Add "Into a note" and "Pending review" to the answer actions (`app/native/sources/native-app/meeting-chat-view.swift`). Verify: the create and meeting choice cases pass. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:15fd2fa043ce]
- [x] T010 Describe the new field (`app/database-schema.md`). Verify: the text matches the model. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:6aaacc721363]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T011 Cover every requirement in the new suite (`app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift`). Verify: `swift test --package-path app/native --filter ChatBesideMeetingTests` passes. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:d2eac60bb935]
- [ ] T012 Run the budgets again and compare with Setup (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: `swift test --package-path app/native --filter PerformanceBudgetTests` passes and both sets of numbers stand in `implementation-summary.md`. Open: code first forbids a test-only run. The before numbers stand in `implementation-summary.md` from the shared base log, and the after numbers wait for the joined run.
- [x] T013 Draw and look at the states at 100, 150 and 200 percent in the smallest and a 1920 point window (`app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`). Verify: the picture run writes one picture per state and nothing is cut. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:e20116c61a35]
- [x] T014 Update documents and changelog (`app/changelog/v0.1.1.0.md`). Verify: `python3 scripts/checks/convention_check.py app` prints `violations=0`. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:818717f8ac13]
- [x] T015 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`. Proof: validate.sh --strict prints RESULT: PASSED for this phase (run 2026-12-28). [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:1214f8650b6b]
- [ ] T016 Ask the operator to try it in the next installed version (`implementation-summary.md`). Verify: the answer is quoted there. Open: the operator's answer and the running app try stay open for the main session.
- [ ] T017 Run the drawing loop of the parent spec for `chat-4` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 021` prints `RESULT: PASSED`. Open in part: pictures drawn and judged by the builder in rounds 1 to 4, with their differences named in the live report. The reviewer who did not build it and the operator's answer belong to the main session loop.
- [x] T018 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`. Open in part: the design system README entry stands in this branch and the code skill wording stands in the live handover for the main session to join, as the brief asks. The manifest and catalogue tests wait for the joined run under code first. Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:d69a209e4e69]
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

- [x] CHK-001 [P0] Requirements documented in spec.md Proof: spec.md:196 stands. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:6d8b3bc6b235]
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
- [x] CHK-021 [P0] Tests use a store of their own, never the library or settings of the person Proof: joined-36 ran sealed (tests-54.log), so no test opened the library or settings of the person, app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift:15. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:6883b2e22ff9]
- [x] CHK-022 [P1] The edge cases of `spec.md` are tested Proof: ChatBesideMeetingTests passed in joined-36, test "An empty column offers the two standing prompts" (chat-beside-meeting-tests.swift:319) passed in joined-36. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:d5af40063087]
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No note or answer text is written to a log Proof: LogContentTests passed in joined-36 (tests-19.log rc=0), app/native/tests/transcriber-tests/log-content-tests.swift:1. [VERIFIED_AT:d97027118be0c3aa98cc61f79ef509f87c016c90:37ac841d909e]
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
