---
title: "Tasks: The menu over selected text, and text colours"
description: "Ordered tasks for notes-bubble-and-colours."
trigger_phrases:
  - "notes-bubble-and-colours tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: The menu over selected text, and text colours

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

**Task Format**: `T### [P?] Description (file path). Verify: <command> prints <expected output>`.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [ ] T001 Check the bubble items, the four actions elsewhere, the existing colour code and the narrow note scroll in `meeting-detail-view.swift`; write the failing colour, reader and narrow note tests (lane notes, tests). Verify: each test fails on the present code.
- [ ] T002 Find every place where the four removed actions stand and whether any becomes unreachable (lane notes). Verify: the report lists each place and each reachable action.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T003 Make the bubble one row: remove the second row and divider, keep Ask, add the shared pointer and tooltip to every item (`notes-toolbar.swift`). Verify: bubble tests pass.
- [ ] T004 Remove the four actions from the bubble and its menus; repair or remove unreachable code; fix bubble placement for its new height (`notes-toolbar.swift`, `.swift`). Verify: pictures and bubble tests pass.
- [ ] T005 Add the colour button and menu with Default, Gray and present colours from one shared list; colour exact selection across blocks, keep bold and links, Default removes, undo one step (`notes-block-editor.swift`, `action-panel.swift`). Verify: colour and undo tests pass.
- [ ] T006 Add the Gray case to `NotesTextColor` with the secondary token and older-version safety; show why a block is gray in Default; chosen colour wins (`notes-block-editor.swift`, `notes-block-page.swift`). Verify: default reason and older-version tests pass.
- [ ] T007 Fix every reader to show colour or plain words, with no tag in plain outputs; keep new AI summary colours (`export`, `clipboard`, `search`, `chat`, `summaries`, `CLI`, list previews). Verify: each reader test passes and byte round trip holds.
- [ ] T008 Check contrast 4.5 to 1 and VoiceOver names, healthy normal paragraph ink values reported (`notes`). Verify: contrast tests pass and the report names ink values.
- [ ] T009 Scan the whole app for stored Markdown marks in titles, lists, menus, tooltips, notifications, search rows, export names and VoiceOver labels; report and repair each (`native-app/`), through `NotesInlineParser` plain words or `MeetingPreviewText`, with no visible `**`, `__`, backticks or leading `#` outside a code block or a source editor. Verify: each place has a test and the finder marks check passes.
- [ ] T010 Make the note in a narrow window scroll as one page, whole note first and Details after it, through `scrollsAsWhole(for:...)` and the `pageIsNarrow` VStack; check opening, scrolling to a heading, typing at the end, a suggestion card and the proof pane (`meeting-detail-view.swift`). Verify: narrow note tests pass and pictures `04-notes-narrow`, `04w-notes-narrow-740` and `05a-notes-150` are drawn.
- [ ] T011 Draw the bubble, colour menu, note with all colours and block menu at 100 and 150 percent and the page edge; update component pages, catalog, playbook and changelog. Verify: pictures looked at and checkers print `violations=0`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T012 Run the order suites and record them (`receipt.py write notes <run folder>`). Verify: `Notes|Bubble|Markdown|Export|Clipboard|Chat|DesignSystem|Convention` suites print `issues 0` and `verify_item.py notes` prints PASS.
- [ ] T013 Validate this packet (`spec.md`). Verify: `validate.sh specs/system/010-app-fork-improvements/149-ui-quality-loop/005-notes-bubble-and-colours --strict --quiet` prints `RESULT: PASSED`.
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

- [ ] CHK-001 [P0] Requirements documented in `spec.md`. Evidence: `spec.md` section 4
- [ ] CHK-002 [P0] Technical approach defined in `plan.md`. Evidence: `plan.md` section 3
- [ ] CHK-003 [P1] Failing-first tests written before the repair. Evidence: the order suites fail on the present code
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] `scripts/checks/convention_check.py app` prints `violations=0`. Evidence: its output
- [ ] CHK-011 [P0] The build and touched suites print `issues 0`. Evidence: the recorded run
- [ ] CHK-012 [P1] Comments give the durable why and name no packet or task. Evidence: convention checker
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] The order suites print `issues 0`. Evidence: the recorded receipt run
- [ ] CHK-021 [P0] Every named fault has a test that fails on the present code. Evidence: the failed-first run
- [ ] CHK-022 [P1] Pictures at 100 and 150 percent are drawn and looked at. Evidence: pictures and the report
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security
- [ ] CHK-030 [P0] Tests use an invented library only and never the operator's data. Evidence: test fixture setup
- [ ] CHK-031 [P0] No meeting, recording, template or setting is deleted or changed. Evidence: no data write in the change
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P0] Documents named by the order follow in the same change. Evidence: checkers print `violations=0`
- [ ] CHK-041 [P1] The lane report names findings, pictures, tests and choices. Evidence: the lane report
- [ ] CHK-042 [P1] No private picture or real name stands in a tracked file. Evidence: scan of the change
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization
- [ ] CHK-050 [P1] Logs and trial pictures stay outside the tracked tree. Evidence: `git status --short`
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|---|---|---|
| P0 Items | 9 | 0/9 |
| P1 Items | 6 | 0/6 |
| P2 Items | 0 | 0/0 |

**Verification Date**: Pending
<!-- /ANCHOR:summary -->

---
