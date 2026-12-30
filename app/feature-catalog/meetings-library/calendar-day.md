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

The page a person sees now stands in `calendar-screen*.swift`, with `CalendarScreen` in `calendar-screen.swift` as its root view. An unset stored choice means on, so the new page is the default, and a stored false brings the older page back. This entry describes the older page, which that choice keeps.

The Calendar page shows one day at a time. The hours fill the window height and every meeting stands as a block across the full width at its time. A block carries no plate at rest. A line at its left in the colour of its folder carries the colour, full for a meeting still to come, at 55 percent for a past one, and coral for the present moment. A meeting with no folder takes a gray line. Today carries a red line at the present time, and the red label never covers an hour label. A tall block shows the start to end times, the title, the people written out and the folder on the left, and the summary or last time sentence with the open task count on the right. At every level the block also carries its folder, its summary or last time sentence and its task count where they fit. A coming meeting carries its Join beside its words. The level of a block comes from its real height and the text zoom, so no line stands cut through its middle. Every block of the day shares one time column and one trailing action slot, and the second column starts on one fixed line near the middle of the block.

A person opens the page from the Calendar row of the sidebar in Library, straight after Meetings and its folders, from the Calendar button in the Today header of the Meetings page, from the Calendar row in Actions, and from the View menu on Command 8. The button and the row reset the shown day to today. The shared action bar of the list pages stands above the page bar. It names Calendar, the Previous or next day hint for the arrow keys, the join of the next meeting or the open of the chosen meeting and Actions on Command K. Ask on Command J opens the chat window and the panel behind Actions lists the same day actions by name. The page bar shows the date, its facts, the arrows, Today and the Day, Week and Month choice with Day chosen. Choosing another of those three views closes the pane and clears the chosen block. In the week the title names the month and the facts name the week with the recorded count and length, any live meeting and the count to come. In the month the facts name the first and last day of the month with the recorded count, any live meeting and the count to come.

The week shows seven equal day columns from the first weekday of the calendar of the Mac. The hours stand at the left and every meeting stands as a block at its time in its day. Today stands on a gray disc with a coral dot and carries the present line. Under each day name stand the number of its meetings and their total time, and nothing on an empty day. A column too narrow for both shows the count alone, then the count number. A tall week block shows its time range, its title over at most two lines, its people and its folder. A medium block shows the time range and the title. A short block shows its start time and title on one line. The whole name stands in the pane and in the help text.

The month shows whole week rows. The days of the months before and after stand dimmed. A day shows at most three meetings and a count of the rest. A low row draws fewer meetings and counts the others, so no line is cut and the more line always shows. Today draws its meetings still to come first in its cell, with the rest counted. Today is marked only by its number on a gray disc with a coral dot under it, never by a background of the day. A hovered day shows its state on its number only, and the more line carries its own hover. A press on a day chooses it without a pane. A press on a meeting line chooses that meeting for the pane beside the month grid. The more line, a double press and Return open the day. Below 600 unzoomed points, and in a weekend column, a day shows its count in place of its entries.

One pane stands beside the day, the week and the month and opens over the whole page below 760 unzoomed points. It stands closed until a meeting is clicked. Its main action stands at the top under its facts. It shows the people and the folder written out, the summary or the last time of its series, and the open tasks, then Open and Play for a recorded meeting or the join for one to come. Play stands only while the recording file is on disk. The cross and Escape close it, and its width resizes at a remembered width. Left and right move by week in the week and by day in the month. Up and down walk the chosen block of the week and the chosen day of the month by a week. Return opens the chosen meeting or the chosen day. D, W and M switch the view. A press on the date title opens the month picker under it with week numbers and a filled dot for recorded meetings and an open ring for coming ones. Those dots read again after a meeting changes or the chosen calendars change. The days of the months before and after stand dimmed in its first and last rows and its foot reads Pick a day or week. Left and Right move by a day. T brings today back. Return opens the chosen meeting or runs the join of the chosen event. Command T joins the next meeting.

The page reads only the range it shows. It asks the Mac calendar and the connected accounts for that range and reads the recorded meetings of the day from the store. It keeps its own answers and writes none of the upcoming lists. Reminders and automatic recording therefore read the same windows as before.

## 2. HOW IT WORKS

`CalendarPageModel.snapshot` builds one day from the recorded meetings, the series meetings and the merged range events. A meeting across midnight shows on its start day. An event that is already a recorded meeting shows once, as the meeting, by `CalendarMeetings.isStored`. A past day shows recorded meetings only. Two meetings at one time stand side by side in columns. The hour window trims empty hours at the start and end of the day and widens to whole hours that hold every block and, on today, the present time. An empty day and an empty week show the normal hours from 9 to 18. `CalendarPageLayout.hourHeight` gives each hour the room the window leaves from a least of 56 points, so the day and the week fill the height and scroll below it.

`CalendarPageModel.weekSnapshot` builds the seven columns from the day snapshots of the week and `CalendarPageModel.monthSnapshot` builds the week rows of the month from the day snapshots of the grid. A recording still running from an earlier day stands only on its start day in both views, so no meeting stands twice. `CalendarPageLayout.blockHeight` gives a block the height of its length at the hour scale and stops it before the next block in its lane. `CalendarPageLayout.weekTextLevel` and `CalendarPageLayout.dayTextLevel` read the level of a block from its drawn height at the text zoom. The month cell of today holds its meetings still to come first. `CalendarPageModel.meetingPane` builds the pane data from the same inputs. A coming meeting reads the summary and open tasks of the last meeting of its series. The page reads the range of the shown segment and caches it under its segment.

The people, folder, summary sentence and open task count of every block are counted in the range read off the main thread. Tick a task in the pane and the checkbox line flips in the notes of its meeting, so the note keeps the one truth. A tick that cannot be saved says why, in the words the Meetings pages use, with a warning mark and "Try again". Another try finds the task by its words when its line moved. The colour of a folder comes from the place of its top folder in the side navigation order by `CalendarFolderColour.colour`. Child folders share the colour of their top folder, the row cycles after six, and a meeting with no folder takes the rest gray. `CalendarBlockPalette` holds every block colour in one place.

`CalendarRangeMerger.merge` makes one entry per meeting from the copies of the Mac and the accounts. The first copy stands and the later copies add their people and their meeting link. All-day events, hidden events and events on a disabled calendar stay out, and the choice to show only events with a meeting link applies here as it does on the other surfaces. A source that cannot be read names itself in one line under the bar. The line for missing calendar access stands at the left edge, as on Meetings. The recorded meetings still show.

Below 760 unzoomed points the meeting pane covers the whole page until closed, and closing it brings the same place back. Every block, day, week and month line stands in the shared event card line forms, whose fitting rules never cut a time or a title in its middle and drop a people line that no whole name fits. The page bar wraps its controls onto a second line when the width left for the title falls under 240 unzoomed points.

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/calendar-page-view.swift` | Handler | line 72: CalendarPageView draws the action bar, the page bar, the day timeline, loads the shown range, answers the page keys and stands the pane beside the day, the week and the month |
| `native/sources/native-app/calendar-week-view.swift` | Handler | line 13: CalendarWeekView draws the seven equal day columns with their totals, the hours, the blocks and the present line |
| `native/sources/native-app/calendar-month-view.swift` | Handler | line 14: CalendarMonthView draws the week rows with at most three meetings a day and a count of the rest |
| `native/sources/native-app/calendar-detail-pane.swift` | Handler | line 14: CalendarDetailPaneView draws the chosen meeting in the shared detail pane with its action at the top |
| `native/sources/native-app/calendar-page-model.swift` | Shared | line 683: CalendarPageModel builds the blocks, cards, counts, facts, week columns, month rows and pane data from pure rules |
| `native/sources/native-app/calendar-range-query.swift` | Shared | line 20: CalendarRangeMerger merges the copies of one range into one entry per meeting |
| `native/sources/native-app/controller.swift` | Service | `calendarPageEvents(in:disabledIDs:)` reads one range from the Mac and the accounts apart from the upcoming lists, `joinCalendarEvent(_:action:)` joins from the page and `toggleCalendarTask(meetingID:line:)` writes a ticked task to its notes |
| `native/sources/native-app/design-system/organisms/date-field.swift` | Shared | line 688: TranscriberMonthPickerView draws the month grid with week numbers and dots |
| `native/sources/native-app/sidebar-order.swift` | Shared | Supplies the Calendar row after Meetings, its Library section and its fixed key Command 8 outside the row count |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/calendar-page-model-tests.swift` | Automated test | Checks the day blocks, enrichment, counts, facts, overlaps, odd hours, across midnight, the merge, the keys, the layout sweep, the ticked task in its own store, that the upcoming lists stay untouched, the week columns, totals and block frames, the month rows and counts, the cell of today and its order, the month presses, the meeting panes, the segment keys and the segment layout rules, the hour height, the text levels, the covering rule, the present chip, the folder colours and the closed pane |
| `native/tests/transcriber-tests/calendar-page-state-shots.swift` | Automated test | Draws today, the day with its pane, another day, the open picker, an empty day, no access, a narrow window, 200 percent, the drawn week with and without its pane, the drawn month, the picker over the week, the week pane over the grid in a narrow window and the month counts in a narrow window in the full window |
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
