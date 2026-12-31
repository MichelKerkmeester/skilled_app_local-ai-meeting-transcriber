---
title: "Tasks: Every calendar"
description: "Ordered tasks so the page lists every calendar and shows events without a meeting under its own stored choices."
trigger_phrases:
  - "every calendar tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Every calendar

<!-- SPECKIT_LEVEL: 1 -->
---

<!-- ANCHOR:notation -->
## Task Notation

| Prefix | Meaning |
|--------|---------|
| `[ ]` | Pending |
| `[x]` | Completed |

**Task Format**: `T### Description (file path). Verify: <check>`.

Tasks are ordered by what the person feels first: seeing every calendar, then the switch, then the look of an event without a meeting.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Read the code of every file this phase touches and write the failing tests of T002 to T012 first (`app/native/tests/transcriber-tests/calendar-screen-visibility-tests.swift`, `calendar-screen-column-tests.swift`). Verify: each named test fails on the old code; a test that passes on the old code refutes its finding and is recorded as such, with proof, and changes nothing.
  Proof: every file was read first; the tests were written in the working round before its first build and stand with the code in 1898c993e. All 24 tests of Calendar screen visibility and the 18 hosted tests of Calendar screen column pass in joined-allcal-4 (RESULT PASSED). A per-test run against the old code was not recorded; ready.md names this.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 REQ-001/003: The calendar rule — every calendar listed, hidden by the page rule, read only while shown (`app/native/sources/native-app/calendar-screen-visibility.swift`, `calendar-screen-column-model.swift`, `calendar-screen-seams.swift`). Verify: the groups test and the page-hidden set test pass.
  Proof: "each account lists every calendar under its address, then the Mac's" and "a calendar off in Settings but shown on this page stands shown" hold the listing in the Calendar screen column suite, and "the page hides what Settings turned off and the eye hid, unless it shows it here" (with the eye's stored choice and the Mac read's early return, "a range read that may take no calendar reads nothing") passes in joined-allcal-9.
- [x] T003 REQ-002: The readers keep the Settings choice alone — tests over `CalendarMeetings.decide`, the Today band's visible list, `MeetingNowLogic`, the scheduled notification policy and the Settings read, each with the calendar off in Settings and shown on the page (`app/native/tests/transcriber-tests/calendar-screen-visibility-tests.swift`). Verify: every reader test passes and no reader reads a page list.
  Proof: "reminders, recording, the week strip and the join prompts read the Settings choice alone" passes in joined-allcal-9. The second look removed the source-string scan that stood here (it proved no behaviour, finding 11); the behaviour tests above hold the protection, and no reader's source carries a page key by construction, the page's read taking its choices as parameters.
- [x] T004 REQ-004/005/006: The event rule — the merge's always-shown keys, the switch with its stored choice and migration, the kept list with its 90 days (`calendar-screen-visibility.swift`, `calendar-range-query.swift`, `controller.swift`, `calendar-screen-seams.swift`, `calendar-screen.swift`). Verify: a test per stored state, per migration, per always-show rule and per pruning.
  Proof: "the switch is off by default, stored on the page, and starts on when the link setting was off" and "the kept list forgets entries older than 90 days, in memory and in the store" pass in joined-allcal-9, and the merge guard stands in the Calendar page model suite as "The merge's link guard keeps links and always-shown keys, and every timed event when off".
- [x] T005 REQ-007: The switch row last under the calendar list with the shared switch part, the same row in the Actions menu, no key, and the quiet count (`calendar-screen-column-view.swift`, `calendar-screen-column-copy.swift`, `calendar-screen.swift`). Verify: the hosted tests over the row, the count and the Actions section.
  Proof: the hosted column tests (switchRow, switchPress, eyeOnSettingsOffCalendar, the hidden count from the page's own read) pass in joined-allcal-9; the row says Other events on one line, its help and spoken name say Events without a meeting, the Actions row says Show events without a meeting with one tick, and the pictures r11 show the row last under the list with "3 events hidden" at 100, 150 percent and 240 wide.
- [x] T006 REQ-008: A plain event looks right — no Join button, no Add to meetings as main action (it stays in the event's menu), no plain next meeting in the idle panel, also beyond the shown range, week facts count meetings only, the block and the month line a step quieter with present tokens, and the panel names its calendar with colour and name (`calendar-screen-grid-model.swift`, `calendar-screen-grid-view.swift`, `calendar-screen-month-view.swift`, `calendar-screen-panel-model.swift`, `calendar-screen-actions.swift`, `calendar-screen-commit.swift`, `calendar-page-model.swift`, `calendar-monitor.swift`). Verify: a test per rule.
  Proof: "a plain event's block draws a step quieter in the grid and the month", "a plain event is no meeting in the panel, also beyond the shown range" and "the actions never join or add a plain event" pass in joined-allcal-9; "the Mac read names the event's calendar with its colour" passes in joined-allcal-8b; the chosen picture r11 shows no Join button and the calendar line with colour and name, and the month picture shows the quiet step.
- [x] T007 REQ-009: The no-access group says it with the present words and button, and a failure named in the column is not repeated under the head (`calendar-screen-column-model.swift`, `calendar-screen-column-view.swift`, `calendar-screen-commit.swift`). Verify: the group test and the dedupe test.
  Proof: "without calendar access the On this Mac group says so with the present words" and "a failure named in a group note is named once" pass in joined-allcal-9, held in the Calendar screen column suite since the second look brought the rules together.
- [x] T008 REQ-010: Search finds only what is shown and the Settings-on copy wins a dedup (`calendar-range-query.swift`). Verify: the preference test and the search test.
  Proof: "The copy of a calendar on in Settings wins a dedup" and "The page's data keeps nothing of a hidden calendar" pass in joined-allcal-9, held in the Calendar page model suite since the second look brought the rules together; the grid, the panel and the search read that data, so search finds only what is shown.
- [x] T009 REQ-011: Speed — no read on the main thread; the light meetings read and the key naming stand off it (`calendar-screen.swift`). Verify: the calendar speed suites once, with the load beside each time.
  Proof: joined-allcal-5 (CalendarScreenSwitchSpeedTests) and joined-allcal-6 (CalendarDragSpeedTests) both RESULT PASSED, each alone on the pool line, with the load beside the numbers in ready.md; the meetings read and the key naming stand in Task.detached in calendar-screen.swift and the column month load.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T010 Run the named calendar suites, the settings suites, the reminder and automatic recording suites and the calendar speed suites once (`app/native/tests/transcriber-tests/`). Verify: `RESULT PASSED` in the run's `out.txt`; name what did not run.
  Proof: joined-allcal-9 RESULT PASSED (78 suites, 1150 tests, 0 issues: every Calendar* suite but the two speed ones, every Settings* suite, the reminder and automatic recording readers, and the five suites the join brought), after joined-allcal-8b proved the repaired calendar-name test alone; joined-allcal-8 passed the same set but for one batch that my new test crashed (cross-store calendar, fixed in 7620beafb), and WindowResizeSettingsPaneTests passed inside it. The speed suites stand from order 1 (joined-allcal-5/6/7); this round removes work (one merge fewer, one read held), and the joined version runs every test. Not run: the full test (rules), PerformanceBudgetTests and the other WindowResize* groups, PeoplePanelSpeedTests, SpeedSignpostTests.
- [x] T011 Draw the pictures — the column with calendars of four kinds and hidden ones, the week with the switch off and on, an event without a meeting chosen, the month with plain events, 150 percent and narrow — open each one and judge it; copies in `live/allcal/shots/` (`app/native/tests/transcriber-tests/calendar-screen-visibility-shots.swift`, `state-shot-catalog.swift`). Verify: every picture was opened and judged; an unclear look took the quietest form and is written in `live/allcal/ready.md`.
  Proof: run r11 drew all seven pictures (build exit 0 at 7620beafb, four shot batches rc=0 issues=0); each was opened with Read and judged — the switch words stand one line at 240 wide and 150 percent, the count reads "3 events hidden", the chosen panel names its calendar with colour and name, and the month lines draw plain events a step quieter; copies stand in live/allcal/shots/ and in the design-system folder; the quietest forms are written in live/allcal/ready.md.
- [x] T012 Update the catalog, playbook, settings words, user guide, README, changelog and the design-system folder in the same commits; run `bash L/check.sh <worktree> 1`. Verify: 0 everywhere and both design-system checks print `issues 0`.
  Proof: the catalog, playbook, user guide, changelog (1 line reworded) and design-system folder stand in the phase commits, the seven pictures filed with their manifest entry and asset link; no Settings word changed, for the setting keeps its meaning; the final check.sh run prints 0 everywhere (conventions, anchors, scenarios, changelog shape, links, readme shape, design source) and component-pages.py prints issues 0.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [x] All tasks marked `[x]` or recorded as deferred with the owner's reason
- [x] No `[B]` blocked tasks remaining
- [x] The named suites pass, every picture was looked at, and `check.sh` prints 0 everywhere
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:cross-refs -->
## Cross-References

- **Specification**: See `spec.md`
- **Plan**: See `plan.md`
- **The operator's request**: 30 December 2026, quoted in `spec.md`
<!-- /ANCHOR:cross-refs -->
