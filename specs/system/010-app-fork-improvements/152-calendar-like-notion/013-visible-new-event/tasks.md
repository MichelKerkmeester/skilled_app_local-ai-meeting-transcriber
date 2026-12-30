---
title: "Tasks: A visible way to make a new event"
description: "Ordered tasks so that a person sees at once how to plan a meeting, and it stands in their Google Calendar after they confirm."
trigger_phrases:
  - "a visible way to make a new event tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: A visible way to make a new event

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

- [x] T001 Read the present behaviour and draw it (`app/native/sources/native-app/calendar-screen-head.swift`). Verify: a test or a picture shows it. — Read in the code; the four pictures of run `calnew/8-build` show the head with the button.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 REQ-001: The head shows New event at every width, as a button with words or an icon with a tooltip (`app/native/sources/native-app/calendar-screen-head.swift`). Verify: A test over the forms of the head — `CalendarScreenFrameTests` (button at 1440/1024/760/520, narrow tooltip, one row) passed in run `joined-calnew-8`. The order-3 round let the word stand while it fits (cap first, mark last): `headShowsNewEventWords` and `headNewEventMarkOnlyWhereWordFitsNot` passed in `joined-calnew-10`, and `tightJoinKeepsNewEventReachable` proves key C and Actions beside a join button.
- [x] T003 REQ-002: Nothing is written and no guest gets mail before the person confirms (`app/native/sources/native-app/calendar-screen-event-form.swift`). Verify: A test with the stand-in client counts the calls — `CalendarScreenNewEventWalkthroughTests` counts zero writes before Save and before the mail answer, passed in `joined-calnew-8`.
- [x] T004 REQ-003: An error keeps everything the person typed (`app/native/tests/transcriber-tests/calendar-screen-reach-tests.swift`). Verify: A test with a refusing client — `an error keeps what was typed and offers Try again` passed in `joined-calnew-8`.
- [x] T005 REQ-004: Without write access the form says what is needed and offers the way there (`app/native/tests/transcriber-tests/calendar-screen-reach-tests.swift`). Verify: A test with a read-only account — `without write consent…`, `with only read access…` and `with no account connected…` passed in `joined-calnew-8`; the no-account draft now shows the connect offer (repair of this round).
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T006 Run the named suites and look at the pictures (`app/native/tests/transcriber-tests/calendar-screen-reach-tests.swift`). Verify: `RESULT PASSED` in the run's `out.txt`. — 47 suites, `RESULT PASSED` in `runs/joined/joined-calnew-8/out.txt` (build `calnew/8-build` at `815bff61d`); the four pictures were opened and judged. The month Return case of 004 AC-003 passed in the same run. The order-3 round re-ran 61 suites with `RESULT PASSED` in `runs/joined/joined-calnew-10/out.txt` (build `calnew/10-build` at `08ee14366`) and judged the three `r3-` pictures.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [x] All tasks marked `[x]`
- [x] No `[B]` blocked tasks remaining
- [x] The joined round passes — `RESULT PASSED`, `runs/joined/joined-calnew-8/out.txt`
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:cross-refs -->
## Cross-References

- **Specification**: See `spec.md`
- **Plan**: See `plan.md`
<!-- /ANCHOR:cross-refs -->
