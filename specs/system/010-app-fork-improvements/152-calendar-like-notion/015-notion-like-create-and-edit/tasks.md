---
title: "Tasks: Notion-like create and edit"
description: "Ordered tasks so the felt gaps of making and changing events are closed against Notion Calendar, most felt first."
trigger_phrases:
  - "notion like create and edit tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Notion-like create and edit

<!-- SPECKIT_LEVEL: 1 -->
---

<!-- ANCHOR:notation -->
## Task Notation

| Prefix | Meaning |
|--------|---------|
| `[ ]` | Pending |
| `[x]` | Completed |

**Task Format**: `T### Description (file path). Verify: <check>`.

Tasks are ordered by what the person feels most: the gesture that makes an event, then the loss of typed work, then what the new block looks like, then the keys, then the length.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Read `live/ncalgap/gaps.md` and the code of every file this phase touches, and write the failing tests of T002 to T005 first (`app/native/tests/transcriber-tests/calendar-screen-reach-tests.swift`). Verify: each named test fails on the old code; a test that passes on the old code refutes its finding and is recorded as such, with proof, and changes nothing. — Done: the tests were written first and each failed on the old code in `joined-ncalui-1` (rows 20, 29, 7, 30) and `joined-ncalui-2` (row 5); the controls passed there, so no finding was refuted. The proof table stands in `implementation-summary.md`.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 REQ-001: A double-click on free time starts a new draft, and a press on the draft block keeps the form open (`app/native/sources/native-app/calendar-screen-grid-view.swift`). Verify: the gesture test of T001 passes; the suspected fault of gaps.md row 20 is proven and repaired or refuted with proof. Waits for the owner's answer to question 1. — The owner's order of this round answers question 1 yes. The fault was proven first (`the second click closed the form`, `joined-ncalui-1`) and repaired: a press on the draft block keeps the form and returns the caret; proven by `a double click on free time makes a draft and keeps its form, with the caret in the title` and `a double click on an existing block still chooses and opens it` in `joined-ncalui-9`.
- [x] T003 REQ-002: Escape or Cancel on a filled-in new draft asks before discarding; an empty draft drops silently; an edit draft returns to its event (`app/native/sources/native-app/calendar-screen-event-form.swift`, words in `calendar-screen-question-copy.swift`). Verify: a test per state (empty new, filled new, edit). Waits for the owner's answer to question 3. — The owner's order answers question 3 yes (ask once). Proven by `Escape on a filled new draft asks before dropping it, and an empty one goes quietly` (hosted) and the `CalendarFormDropTests` tests, all in `joined-ncalui-9`; the fault was proven first in `joined-ncalui-1`.
- [x] T004 REQ-003: The draft block is drawn in the hue of the default calendar, keeping the active mark (`app/native/sources/native-app/calendar-screen-grid-model.swift`). Verify: a test over the block's hue and a hosted picture, looked at. Starts without an answer. — Proven by `the draft block's hue follows the calendar the form chooses` and `the draft block stands in the hue of the calendar it lands in, with its active mark` in `joined-ncalui-9`; the fault was proven first in `joined-ncalui-2`. The picture `calendar-screen-notion-draft-hue.png` was drawn, opened and judged: the block stands in the green of the calendar the form names.
- [x] T005 REQ-004: N chooses the next block and B (shift-N) the previous one (`app/native/sources/native-app/calendar-screen-keys.swift`, `calendar-screen-actions.swift`). Verify: a test over the key logic beside the existing choose-block keys. Starts without an answer. — Proven by `N chooses the next block, and B or shift-N the one before` (key logic), `N chooses the next event and B or shift-N the one before, through the real page` (hosted) and `the list of shortcuts names N and B`, all in `joined-ncalui-9`; the fault was proven first in `joined-ncalui-1`.
- [x] T006 REQ-005: On the owner's yes only, the length beside the times is typeable ("1h", "90m", "1:30") and moves the end (`app/native/sources/native-app/calendar-screen-form-model.swift`, `calendar-screen-event-form.swift`). Verify: a test per accepted and per refused input. Waits for the owner's answer to question 4. — The owner's order answers question 4 yes. Proven by `the typed length reads minutes, hours and clock words, and refuses the rest` (accepted and refused inputs) and `the length beside the times is a field that takes typed words` (hosted: the end follows, a wrong text reverts), both in `joined-ncalui-9`; the fault was proven first in `joined-ncalui-1`. The picture `calendar-screen-notion-length.png` was drawn, opened and judged: the field stands beside the times, mid-edit with "1h 30m".
- [x] T007 REQ-006: Review the diff against the keep-apart list of gaps.md: our colours, fonts, icons and parts, the quiet mark of today, the Folder field, the idle panel, Meet with left out, no wider permission, and no Notion artwork, icon, name or text copied. Verify: the review is written in the implementation summary. — Written in `implementation-summary.md`, section The Keep-Apart Review: every item holds, nothing was copied.
- [x] T009 REQ-007: Order-2 saving has one pure rule and gate, automatic saves without guests, explicit choices with guests, held destinations, floating suggestions and unbroken-only ETag handoff (`calendar-screen-save-rule.swift`, `calendar-screen-seams.swift`, `calendar-commit-gate.swift`, `calendar-write-journal.swift`, `calendar-screen-guest-field.swift`). Verify: the old code fails the new proofs, then the invariant table, eight hosted tests, both ETag chains, series wording, named suites and pictures pass. — The old production at `d21d77598` failed the eight hosted tests, the outside-change chain and the unsafe table rows in `joined-ncalui-12`; the unbroken-chain control passed. A hands a new ETag only along an unbroken chain, B makes every trigger wait during a write, and C replaces the determinism-only check with 2304 invariant rows. The extended series test proves Send update instead of Continue. Final run and picture proof stands in T008 and `implementation-summary.md`.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T008 Run the named suites once and look at the pictures (`app/native/tests/transcriber-tests/calendar-screen-reach-tests.swift` and every suite that reads a changed file). Verify: `RESULT PASSED` in the run's `out.txt`; the pictures were opened and judged; the design-system checks print `issues 0`. Name what did not run. — Clean build `r26` passed at `00a36e8`. The final 43 explicitly named suites passed 471 tests in `runs/joined/joined-ncalui-20/out.txt`, every batch `rc=0 issues=0`. `CalendarDragSpeedTests` passed once in `joined-ncalui-21` (8.475 s), and `CalendarScreenSwitchSpeedTests` passed once in `joined-ncalui-22` (22.458 s, load 30 beside its measurements). Ten final-`r26` pictures were drawn, opened and judged; accepted copies are in `live/ncalui/shots/` and the Calendar design-system folder. Their sources are `r26shots-main`, `r26shots-length` and `r26shots-suggestions`. The full lane checker prints zero issues or violations for convention, catalog, playbook, changelog shape, links, README shape and design source. Not run: the full test and unrelated speed groups (forbidden in a lane), ScreenshotReferenceRender as a suite (shots were drawn by name), or a real account, library, network or visible window.

Rounds 4 to 6 (2026-12-31, recorded only as far as they ran). Round 4 committed the twelve order-4 repairs and ran `joined-ncalui-28`: 46 named suites in seven batches, six batches passed 513 tests, `tests-0` failed one issue — the Escape question test, no Discard button on the card — `RESULT FAILED`. Round 5 repaired that test with one key monitor on the staying ZStack (`c13f78e46`), finished the stacked button plate (`c915d7936`) and merged join-1225 (`80018fa09`); proven by parse and reasoning only, build `r32` queued without a result, no test run by this lane. Tests of rounds 5 and 6 are run by the main session and are not claimed here. Round 6 changed text pages only: catalog, playbook, user guide and this proof follow the code; `bash L/check.sh <worktree> 1` prints 0 everywhere.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [x] All tasks marked `[x]` — T001 to T009 each carry their proof above, including the order-2 saving work in T009
- [x] No `[B]` blocked tasks remaining
- [ ] The named suites pass and every row this phase took is SAME in `live/ncalgap/gaps.md` — the final named suites pass (`RESULT PASSED`, `runs/joined/joined-ncalui-20/out.txt`) and rows 5, 7, 20, 29 and 30 read SAME by the proof in `implementation-summary.md`; the marks in `live/ncalgap/gaps.md` itself are the ncalgap lane's to write, and this lane writes only in its own folder
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:cross-refs -->
## Cross-References

- **Specification**: See `spec.md`
- **Plan**: See `plan.md`
- **Measured gaps and sources**: `live/ncalgap/gaps.md` (outside this repository)
<!-- /ANCHOR:cross-refs -->
