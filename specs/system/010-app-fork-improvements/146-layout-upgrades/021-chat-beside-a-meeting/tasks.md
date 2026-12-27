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

- [x] T001 Write down the budget numbers of the meeting page (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: the numbers stand in `implementation-summary.md`.
- [x] T002 List every writer of My notes (`app/native/sources/native-app/meeting-detail-view.swift`). Verify: the list stands in `implementation-summary.md`.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T003 Add the optional kind to the answer schema (`app/native/sources/native-app/meeting-chat-client.swift`). Verify: the create cases and the meeting chat client suite pass.
- [x] T004 Add the suggestion to the turn and the query by meeting (`app/native/sources/transcriber-core/meeting-chat-store.swift`). Verify: the storage cases pass.
- [x] T005 Build the card with Keep and Discard (`app/native/sources/native-app/chat-note-suggestion.swift`). Verify: the card, keep and discard cases pass.
- [x] T006 Build the column (`app/native/sources/native-app/chat-docked-column.swift`). Verify: the order and empty cases pass.
- [x] T007 Set the widths of note, rail and column (`app/native/sources/native-app/meeting-page-models.swift`). Verify: the width sweep passes.
- [x] T008 Route Ask and Command-J and keep the menu entry on the window (`app/native/sources/native-app/meeting-detail-view.swift`). Verify: the route and live cases pass.
- [x] T009 Add "Into a note" and "Pending review" to the answer actions (`app/native/sources/native-app/meeting-chat-view.swift`). Verify: the create and meeting choice cases pass.
- [x] T010 Describe the new field (`app/database-schema.md`). Verify: the text matches the model.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T011 Cover every requirement in the new suite (`app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift`). Verify: `swift test --package-path app/native --filter ChatBesideMeetingTests` passes.
- [ ] T012 Run the budgets again and compare with Setup (`app/native/tests/transcriber-tests/performance-budget-tests.swift`). Verify: `swift test --package-path app/native --filter PerformanceBudgetTests` passes and both sets of numbers stand in `implementation-summary.md`. Open: code first forbids a test-only run. The before numbers stand in `implementation-summary.md` from the shared base log, and the after numbers wait for the joined run.
- [x] T013 Draw and look at the states at 100, 150 and 200 percent in the smallest and a 1920 point window (`app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`). Verify: the picture run writes one picture per state and nothing is cut.
- [x] T014 Update documents and changelog (`app/changelog/v0.1.1.0.md`). Verify: `python3 scripts/checks/convention_check.py app` prints `violations=0`.
- [ ] T015 Validate this packet (`spec.md`). Verify: `validate.sh --strict --quiet` prints `RESULT: PASSED`.
- [ ] T016 Ask the operator to try it in the next installed version (`implementation-summary.md`). Verify: the answer is quoted there. Open: the operator's answer and the running app try stay open for the main session.
- [ ] T017 Run the drawing loop of the parent spec for `chat-4` until no difference is open (`../scripts/drawing-check.py`). Verify: `python3 ../scripts/drawing-check.py check 021` prints `RESULT: PASSED`. Open in part: pictures drawn and judged by the builder in rounds 1 to 4, with their differences named in the live report. The reviewer who did not build it and the operator's answer belong to the main session loop.
- [ ] T018 Bring the design system and the code skill up to date (`sk-code--skilled-transcriber/SKILL.md`). Verify: the manifest and catalogue tests print `issues 0`. Open in part: the design system README entry stands in this branch and the code skill wording stands in the live handover for the main session to join, as the brief asks. The manifest and catalogue tests wait for the joined run under code first.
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

- [ ] CHK-030 [P0] No note or answer text is written to a log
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
