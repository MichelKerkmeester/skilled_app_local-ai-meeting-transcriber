---
title: "Calendar day"
description: "The Calendar page shows one day with its hours and what to prepare or what was left open, its week and its month with a pane for the chosen meeting or day, and jumps to any day from its date picker."
trigger_phrases:
  - "calendar day view"
  - "calendar page"
  - "prepare for a meeting"
  - "left open tasks"
  - "date picker"
version: 1.0.0.0
---

# Calendar day

## 1. OVERVIEW

The Calendar page shows one day at a time. The hours stand at the left with every meeting as a block. Recorded blocks and coming blocks differ by a sand edge on the coming ones. Today carries a red line at the present time. At the right, today and later days show Prepare cards, one per meeting to come, with the open tasks of the last meeting of the same series. A past day shows Left open cards with the open tasks, their owner and due words, and the summary of the meeting. Only the next coming card carries the join button of Settings. Only the chosen past card carries Open.

A person opens the page from the Calendar row of the sidebar in Library, straight after Meetings and its folders, from the Calendar button in the Today header of the Meetings page, from the Calendar row in Actions, and from the View menu on Command 8. The button and the row reset the shown day to today. The shared action bar of the list pages stands above the page bar. It names Calendar, the Move by day hint for the arrow keys, the join of the next meeting or the open of the chosen meeting and Actions on Command K. Ask on Command J opens the chat window and the panel behind Actions lists the same day actions by name. The page bar shows the date, its facts, the arrows, Today and the Day, Week and Month choice with Day chosen. In the week the title names the month and the facts name the week with the recorded count and length and the count to come. In the month the facts name the first and last day of the month with the recorded count and the count to come.

The week shows seven day columns from the first weekday of the calendar of the Mac. The hours stand at the left and every meeting stands as a block at its time in its day. Today is circled and carries the present line. Weekend columns stand narrower, and below 600 unzoomed points they stand at one width with the rest. A name wraps by words to two lines where the block has the height and is cut beyond that. A short meeting stands as tall as its time line with two name lines when the time after it is free and stops before the next block in its lane. The whole name stands in the pane and in the help text. Below the least column width a block shows its start time only.

The month shows whole week rows. The days of the months before and after stand dimmed. A day shows at most three meetings and a count of the rest. Today draws its meetings still to come first in its cell, with the rest counted. Today is circled and the chosen day is marked. Below 600 unzoomed points, and in a weekend column, a day shows its count in place of its entries.

One pane stands beside the week and the month and opens over the grid below 760 unzoomed points. In the week it shows the chosen meeting with its summary or the last time of its series, its open tasks, then Open and Play for a recorded meeting or the join for one to come. Play stands only while the recording file is on disk. In the month it shows the chosen day with its recorded and coming meetings as cards, each with its people on the second line, and the join of the next one to come. An empty week reads Nothing this week in the pane. Left and right move by week in the week and by day in the month. Up and down walk the chosen block of the week and the chosen day of the month by a week. Return opens the chosen meeting or the chosen day. D, W and M switch the view. A press on the date title opens the month picker under it with week numbers and a filled dot for recorded meetings and an open ring for coming ones. The days of the months before and after stand dimmed in its first and last rows and its foot reads Pick a day or week. Left and Right move by a day. T brings today back. Return opens the chosen meeting or runs the join of the chosen event. Command T joins the next meeting.

The page reads only the range it shows. It asks the Mac calendar and the connected accounts for that range and reads the recorded meetings of the day from the store. It keeps its own answers and writes none of the upcoming lists. Reminders and automatic recording therefore read the same windows as before.

## 2. HOW IT WORKS

`CalendarPageModel.snapshot` builds one day from the recorded meetings, the series meetings and the merged range events. A meeting across midnight shows on its start day. An event that is already a recorded meeting shows once, as the meeting, by `CalendarMeetings.isStored`. A past day shows recorded meetings only. Two meetings at one time stand side by side in columns. The hours run from 9 to 18 and widen to whole hours that hold every block and, on today, the present time.

`CalendarPageModel.weekSnapshot` builds the seven columns from the day snapshots of the week and `CalendarPageModel.monthSnapshot` builds the week rows of the month from the day snapshots of the grid. A recording still running from an earlier day stands only on its start day in both views, so no meeting stands twice. `CalendarPageLayout.weekBlockHeight` gives a week block the height of its time line with two name lines and stops it before the next block in its lane. The month cell of today holds its meetings still to come first. `CalendarPageModel.meetingPane` and `CalendarPageModel.dayPane` build the pane data from the same inputs. A coming meeting reads the summary and open tasks of the last meeting of its series. The page reads the range of the shown segment and caches it under its segment.

The prepare tasks of a coming meeting come from the last meeting of the same series, matched by the series of its calendar occurrence. A one-off event has no meeting from before and its card says so. Tick a task on a card and the checkbox line flips in the notes of its meeting, so the note keeps the one truth.

`CalendarRangeMerger.merge` makes one entry per meeting from the copies of the Mac and the accounts. The first copy stands and the later copies add their people and their meeting link. All-day events, hidden events and events on a disabled calendar stay out, and the choice to show only events with a meeting link applies here as it does on the other surfaces. A source that cannot be read names itself in one line under the bar. The recorded meetings still show.

Below 760 unzoomed points the two columns stack with the cards first and the hours under them in one scroll. The page bar wraps its controls onto a second line when the width left for the title falls under 240 unzoomed points.

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/calendar-page-view.swift` | Handler | line 65: CalendarPageView draws the action bar, the page bar, the day hours, the cards and the picker, loads the shown range, answers the page keys and stands the pane beside the week and the month |
| `native/sources/native-app/calendar-week-view.swift` | Handler | line 13: CalendarWeekView draws the seven day columns with the hours, the blocks and the present line |
| `native/sources/native-app/calendar-month-view.swift` | Handler | line 13: CalendarMonthView draws the week rows with at most three meetings a day and a count of the rest |
| `native/sources/native-app/calendar-detail-pane.swift` | Handler | line 12: CalendarDetailPaneView draws the chosen meeting and the chosen day in the shared detail pane |
| `native/sources/native-app/calendar-page-model.swift` | Shared | line 390: CalendarPageModel builds the blocks, cards, counts, facts, week columns, month rows and pane data from pure rules |
| `native/sources/native-app/calendar-range-query.swift` | Shared | line 18: CalendarRangeMerger merges the copies of one range into one entry per meeting |
| `native/sources/native-app/controller.swift` | Service | `calendarPageEvents(in:disabledIDs:)` reads one range from the Mac and the accounts apart from the upcoming lists, `joinCalendarEvent(_:action:)` joins from the page and `toggleCalendarTask(meetingID:line:)` writes a ticked task to its notes |
| `native/sources/native-app/design-system/organisms/date-field.swift` | Shared | line 510: TranscriberMonthPickerView draws the month grid with week numbers and dots |
| `native/sources/native-app/sidebar-order.swift` | Shared | Supplies the Calendar row after Meetings, its Library section and its fixed key Command 8 outside the row count |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/calendar-page-model-tests.swift` | Automated test | Checks the day blocks, cards, facts, overlaps, odd hours, across midnight, the merge, the keys, the layout sweep, the ticked task in its own store, that the upcoming lists stay untouched, the week columns and counts, the week block heights and frames, the month rows and counts, the cell of today and its order, the day and meeting panes, the segment keys and the segment layout rules |
| `native/tests/transcriber-tests/calendar-page-state-shots.swift` | Automated test | Draws today, another day, the open picker, an empty day, no access, a narrow window, 200 percent, the drawn week, the drawn month, the week with the next meeting chosen, the picker over the week, the week pane over the grid in a narrow window and the month counts in a narrow window in the full window |
| `native/tests/transcriber-tests/sidebar-layout-tests.swift` | Automated test | Pins every present sidebar key in the default, a reordered and a legacy order and holds Calendar on Command 8 |

---

## 4. SOURCE METADATA

- Group: Meetings library
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `meetings-library/calendar-day.md`
- Origin: fork-added (calendar-day-view)

Related references:
- [today-overview.md](today-overview.md) - The Today band whose header button also opens this page
- [calendar-access.md](../meeting-detection/calendar-access.md) - The access the page reads with
