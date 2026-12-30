---
title: "Acceptance Criteria: Switch over, tests and docs"
description: "Evidence for switch over, tests and docs."
trigger_phrases:
  - "calendar switch over acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Switch over, tests and docs

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/152-calendar-like-notion/012-switch-over`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given invented data, when the phase is checked, then REQ-001 holds: Every row of the parent's function list has a named test or picture. | The table under Function list proof. Some rows are only read in the code | Unmet | - | - |
| AC-002 | REQ-002 | Given invented data, when the phase is checked, then REQ-002 holds: The joined full test run passes, both design checks print `issues 0` and catalog, playbook and convention checks print `violations=0`. | Full run log, check outputs, the ticked function list. | Pending | - | - |
| AC-003 | REQ-003 | Given invented data, when the phase is checked, then REQ-003 holds: Upcoming lists, reminders, automatic recording and Settings calendar behave as before. | Full run log, check outputs, the ticked function list. | Pending | - | - |
| AC-004 | REQ-004 | Given invented data, when the phase is checked, then REQ-004 holds: Opening the page and moving a week are no slower than the old page on the same invented fixture. | `CalendarSwitchSpeed.Quiet`, run joined-calask-19, debug build, 36 invented events, seven rounds in turn, medians, load 14. Open: present 633 million instructions and 72 ms, new 1085 million and 134 ms. Move a week: present 1839 million and 91 ms, new 919 million and 101 ms | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:function-proof -->
### Function list proof

Test files are `app/native/tests/transcriber-tests/calendar-screen-<name>-tests.swift`. A row that says "read in the code" has no test or picture that shows it.

| Present page | Proof |
|---|---|
| Title Calendar in the action bar | `with the choice on the new page takes the rail, and leaving gives the nav back` (frame) |
| Primary action Join or Open meeting | `a double press and the screen reader's default action join a coming block, or add it` (reach-drag); `a coming event offers the default join first, then the others and the add` (panel) |
| Move by week or day hint | `each typed key does its job, and the open picker keeps all but today` (reach); `the arrows, Return, Delete and the Command keys each do their job` (reach) |
| Back to today | `each typed key does its job, and the open picker keeps all but today` (reach) |
| Ask and Actions | picture `calendar-screen-reach-week` |
| The Actions rows: previous, next, choose a day, today, join next, open chosen, open day, side nav rows | picture `calendar-screen-reach-actions`. The rows of the side nav are read in the code only |
| Date title that opens the month picker | `a day of the small month chooses that day, and its marks have words` (column); picture `calendar-screen-reach-picker` |
| Picker week numbers, recorded and coming dots | `a stored meeting marks its day recorded and its event no longer marks it coming` (column) |
| Facts line: week, range, recorded, total, live, to come | `idle shows the next event that is not declined, its last time, open tasks and the week` (panel) |
| Meeting count under each week day | `a day head says its count and a press opens the day` (grid) |
| Day, Week, Month switch and D W M | `keys pressed in the page change its view, choose, make and search` (reach) |
| Previous and next arrows | `at every width the head keeps each control whole, apart and in reach` (reach); `keys pressed in the page change its view, choose, make and search` (reach) |
| Click a block for the pane | `a press on a block chooses it` (grid) |
| Join or add from a coming block in Day view | `a double press and the screen reader's default action join a coming block, or add it` (reach-drag) |
| Join and transcribe, Join only, Record only | `a coming event offers the default join first, then the others and the add` (panel) |
| Add to meetings | `a coming event offers the default join first, then the others and the add` (panel) |
| Open tasks, tick them | `a tick writes to the meeting notes and reads the range again` (panel) |
| Summary and Last time | picture `calendar-screen-panel-recorded`; `idle shows the next event that is not declined, its last time, open tasks and the week` (panel) |
| Play or stop, only with a file on disk | `a stored meeting finds its event and plays only a recording that is on disk` (panel) |
| Open meeting, open a day | `one press on a day moves the page to it and lists it in the panel` (strip-month); `a double press on a month day and Return on the chosen day open that day` (reach-drag) |
| Tall week block shows people and folder | picture `calendar-screen-reach-size-day-1372-100`. People and folder lines are read in the code only |
| Folder colour line | `a calendar colour takes the nearest hue, never coral, and a gray one the rest gray` (grid) |
| Live block says Now | the grid state pictures, which hold a running recording. Read in the code (`showsRecordDot`) |
| Side by side overlaps | `close starts share the width and a later start lies over the right part` (grid) |
| Seven days stretched, hours grow with the window | `a grid opens with the morning, or where the present time is in view` (grid) |
| Past days show recorded meetings only | `a stored event shows once in its calendar's hue, and a past event shows dimmed` (grid) |
| Month entries, counts, N more, press, double press, Return, press a line | `a cell takes as many lines as it holds and keeps one for the more line` (strip-month); `a press on a line chooses it, and the more line opens the day` (strip-month); `a double press on a month day and Return on the chosen day open that day` (reach-drag) |
| Month counts only under 600, count under 56 per cell | `a narrow month shows a count per day and no lines` (strip-month) |
| Keys Command-8, arrows, up, down, T, D W M, Return, Command-T, Escape | `keys pressed in the page change its view, choose, make and search` (reach); `the arrows, Return, Delete and the Command keys each do their job` (reach). Command-8 is the side nav, unchanged |
| Pane resizable, remembered, cross and Escape | `the head hides and shows the column and the panel` (frame); `the cross clears the choice` (panel) |
| Calendar access notice with Allow access or Open System Settings | the write state pictures, which set an access notice. Read in the code (`CalendarScreenNoticeView`) |
| Recorded meetings still show failure line | `the line of a calendar that cannot be read has one full stop after the reason` (commit) |
| Loading, Nothing on this day, Nothing recorded | `an empty day says so` (grid) |
| VoiceOver labels for title, day heads, blocks, month cells, picker | `a screen reader finds the title, the days, the events and the column by name` (reach); `a screen reader finds the month's days, the picker's days and the all day events by name` (reach) |
| Popover: guests with Show all, organizer and optional marks | picture `calendar-screen-panel-invite`. Show all is read in the code only |
| Popover: Yes, Maybe, No | `answer, edit, duplicate and delete each send one proposal and nothing else` (panel) |
| Popover: Join, Open in Google or Outlook | `a coming event offers the default join first, then the others and the add` (panel). Open in Google or Outlook is read in the code only |
| Popover: edit, delete with confirm | `a delete without guests asks once, and Return never deletes` (commit) |
| Popover: view-only sentence | `an ended event has no join, a view only account no change, a Mac event no answer` (panel) |
| Popover: save and create failures with Try again | `a refused write puts the block back and Try again makes it once` (commit) |
| Popover: errors for unreadable time and end before start | `unreadable words and an end before the start are refused` (form) |
| Popover: Changes only this occurrence | `a repeating event asks which events first, with this and following off` (commit) |
<!-- /ANCHOR:function-proof -->


<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-001 and AC-004 are Unmet. AC-002 and AC-003 are not checked. The switch is not made.
<!-- /ANCHOR:closure -->
