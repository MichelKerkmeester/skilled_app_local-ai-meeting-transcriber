---
title: "Tasks: Edit and cancel existing Google meetings"
description: "Ordered tasks so that a person changes or cancels a Google meeting in the app and knows who hears about it before it happens."
trigger_phrases:
  - "edit and cancel existing google meetings tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Edit and cancel existing Google meetings

<!-- SPECKIT_LEVEL: 1 -->
---

<!-- ANCHOR:notation -->
## Task Notation

| Prefix | Meaning |
|--------|---------|
| `[ ]` | Pending |
| `[x]` | Completed |

**Task Format**: `T### Description (file path). Verify: <check>`.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Read the present behaviour and draw it (`app/native/sources/native-app/calendar-screen-panel-view.swift`). Verify: a test or a picture shows it. — Walked in the code and through the suites of phases 008 and 010; the record of what already works stands in this phase's implementation-summary.md.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 REQ-001: Each change sends only what changed, and an error keeps what the person typed (`app/native/sources/native-app/calendar-screen-panel-view.swift`). Verify: A test per field with the stand-in client — already proven for time, guests, answer and Outlook; added `each field of an edit sends only its own keys` (title, place, notes, repeat, video link), `a change of calendar moves the event and patches nothing else` and `an error on an edit keeps what was typed and offers Try again`; all passed in `joined-calnew-8`.
- [x] T003 REQ-002: No guest gets mail before the person chose it, for a change and for cancelling (`app/native/sources/native-app/calendar-screen-actions.swift`). Verify: A test counts the calls before and after the answer — the change case was proven (`a change to an event with guests reaches no provider before the answer`); added `a cancel with guests reaches no provider before the answer, and asks every time`; both passed in `joined-calnew-8`.
- [x] T004 REQ-003: For a repeating meeting the app asks which events, and acts on exactly those (`app/native/sources/native-app/calendar-screen-question-copy.swift`). Verify: A test for one, this and following, and all — already built in phases 008/010 (`CalendarCommitSeriesTests`, `a repeating event asks which events first`, `deleting one occurrence without guests takes one card`, the span tests of `CalendarWriteRequestTests`); passed in `joined-calnew-8`, nothing to repair.
- [ ] T005 (steps in [google-review.md](google-review.md), "First real try") REQ-004: A real test event without guests is made, changed and cancelled once with the operator (`app/native/sources/native-app/calendar-write-google.swift`). Verify: The operator sees each step in Google Calendar — waits for the operator; the order of this round excludes the real test event. Everything else of the phase is done and proven with the stand-in client.
- [x] T006 REQ-005: Edit and Cancel meeting stand in the event panel, the row menu and Actions with the same words (`app/native/tests/transcriber-tests/calendar-screen-reach-tests.swift`). Verify: A test over the three places — repaired: the remove action now says Cancel meeting with guests and Delete event without, the same word in the panel, the row menu and Actions, and the row menu and Actions offer Edit event; proven by `edit and the remove word stand in the panel, the row menu and Actions with the same words` in `joined-calnew-8`.
- [x] T007 REQ-006: A meeting of someone else shows what is possible: answer or decline (`app/native/tests/transcriber-tests/calendar-screen-reach-tests.swift`). Verify: A test with a guest account — already built (`an invitation chosen with the keyboard is answered from its rows, through the gate`, the panel answer card); passed in `joined-calnew-8`, nothing to repair.
- [x] T008 REQ-007: Undo works where Google allows it, and says so where mail already went out (`app/native/tests/transcriber-tests/calendar-screen-reach-tests.swift`). Verify: A test for both — already built (`undoing a mailed change asks again before it mails anyone`, `undoing a quiet change writes it back without mail`, the undo suites of `CalendarWriteRequestTests`); passed in `joined-calnew-8`, nothing to repair.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T009 Run the named suites and look at the pictures (`app/native/tests/transcriber-tests/calendar-screen-reach-tests.swift`). Verify: `RESULT PASSED` in the run's `out.txt`. — 47 suites, `RESULT PASSED` in `runs/joined/joined-calnew-8/out.txt` (build `calnew/8-build` at `815bff61d`); the four pictures of phase 013 were opened and judged.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]` — T005 waits for the operator's real test event, which the order of this round excludes
- [x] No `[B]` blocked tasks remaining
- [x] The joined round passes — `RESULT PASSED`, `runs/joined/joined-calnew-8/out.txt`
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:cross-refs -->
## Cross-References

- **Specification**: See `spec.md`
- **Plan**: See `plan.md`
<!-- /ANCHOR:cross-refs -->
