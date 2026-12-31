---
title: "Calendar day"
description: "The Calendar page shows a calendar column, one head row, an all-day strip, a day, week or month grid and a right panel, and reads only the range it shows."
trigger_phrases:
  - "calendar day view"
  - "calendar page"
  - "calendar column"
  - "week grid"
  - "all day strip"
version: 1.0.0.0
---

# Calendar day

## 1. OVERVIEW

The page a person sees stands in `calendar-screen*.swift`, with `CalendarScreen` in `calendar-screen.swift` as its root view. It is the only calendar page.

A person opens the page from the Calendar row of the sidebar, from the Calendar button in the Today header of the Meetings page, from the Calendar row in Actions, and from the View menu on Command 8.

The page shares its width between five areas. The calendar column stands at the left, as wide as the person pulls it between 216 and 360 points. One head row stands over the rest. Under it, notice lines name a calendar that cannot be read. The all-day strip stands over the grid. The grid shows the hours of one or more days, or the month shows its week rows. The details panel stands at the right, as wide as the person pulls it between 240 and 480 points. Below 1132 unzoomed points, or while the side nav rail is pulled open, the column folds away and opens over the grid on its button. In a narrow window the panel covers the page until it is closed.

The head row carries the month and year, the week number outside a month, and the page's controls. New event stands there with its key cap C. A join button stands there when a week or month shows no panel of its own. Ask on Command J and Actions on Command K follow, then the view menu with Day, Week and Month on D, W and M, Today, the back and forward arrows, and the buttons that show and hide the column and the panel. A row too narrow for all of it gives up words before it cuts one: Ask and Actions fold into one button, the New event button loses its key cap, the month takes its short name, and the New event word gives way to its mark with a tooltip last.

The view menu chooses the days the grid shows. Day shows one, Week shows seven, Month shows the week rows, and the digit keys 1 to 9 show a run of that many days. Week is the mode the page opens in. One press of an arrow moves by what the view shows: a day, a week, the chosen run of days or a month. T brings today back. The date title opens the month picker while the column is folded, and the small month in the column picks a day at any width.

The grid draws the hours at a fixed height of 51 points with the hour labels in a gutter at the left, and scrolls. Every event stands as a block at its time in the colour of its calendar. A block in the hand, an open invitation and a past event take their own strengths of that colour, and an event no meeting stands behind reads one step quieter than a meeting, with the present tokens. Today carries a line at the present time. Overlapping events share the width of their column. A click or a double click on free time starts a new event there, and the block of a new draft stands in the colour of the calendar it lands in, keeping its active mark. A drag over free time draws one of the dragged length. A drag on a block moves it, its lower edge changes its length, and the Option key copies it instead. A click chooses the block for the panel, a double click opens it, and a right click offers its row menu.

The strip draws the all-day events and the events that last a day or more as bars over the day columns. The row stands even without bars, one line high, and a click on its free space makes an all day draft on that day through the same receiver a drag hands its proposal to, so a standing draft is answered first; a quiet plus shows on hover. An arrow at its left folds it to one row of counts, and that choice is remembered. Five rows show before it scrolls.

The month draws whole week rows. The days of the months before and after stand dimmed. An event no meeting stands behind draws its line a step quieter than a meeting's, as the grid draws its block. A press on a day chooses it and lists its events in the panel. A double press opens the day in the grid.

The panel shows four things. Idle, it names a meeting recording now, the next meeting with its join, the open tasks of the coming meetings and the facts of the week; an event no meeting stands behind is never the next meeting, also beyond the shown range, and never counts in the week's to come. Chosen, it shows one block with its facts, its calendar's colour and name, people, folder, summary or last time sentence, open tasks and join, and for an event its answer, edit, copy and remove actions; for an event without a meeting it shows no Join button and no Add to meetings as the main action, which stays in the event's menu. A day chosen in the month lists that day's events. A new or edited event fills the form in the panel.

The form holds more than the fields: an add-to-meetings foot with a meetings picker, a trash for a stored event, the all day row, a zone word beside it that wears a caret and answers the pointer with a hover edge and a hand, and a type row on a Google calendar. The form shows and reads its dates and typed times in the zone of the draft, so a zone choice keeps the clock time on screen and moves the moment; the grid stays in this Mac's zone. A stored event opens with its own clock times and its own zone word, and an event whose zone name this Mac cannot read shows no word. A choice back to this Mac's zone writes that zone on all three providers, Undo puts the zone and both moments back, and a series keeps its wall clock over a daylight change. The zone menu builds its rows only when it opens and keeps its recent zones in the page model's store. On a primary Google calendar a new timed draft offers a type, written with its properties and shown as busy, and such an event offers no guests and no Meet.

The page keeps the shared key rules in `CalendarPageKeyLogic` and adds its own. The arrows step, Up and Down choose the block before or after, N chooses the next event and B or Shift N the one before, Return opens the chosen meeting or event, Command T joins the next meeting, D W and M choose the view, and Escape closes what stands open. C starts a new event, J and K step back and forward, / opens the column's search, ? lists the shortcuts, [ and ] show and hide the column and the panel, the digits 1 to 9 choose a run of days, Delete removes the chosen event after its question, Command with an arrow moves the chosen event by 15 minutes or a day, Command Shift with Up or Down changes where it ends, and Command Z takes back the last write.

The page reads only the range it shows, and only the calendars it shows: the page's own stored lists decide which calendars are read, so nothing of a hidden calendar is read or kept. The recorded meetings land first, beside the events a reload already holds, and the account events and the series they name follow. A reload keeps the last content on screen until its replacement lands. The page's own switch for events without a meeting decides whether timed events without a link join the answer; recorded meetings, events with a link, events already added to meetings and events made or changed in this app always show. Copies of one event in two calendars show once, and the copy of a calendar on in Settings wins, so its reminder and link stay. The page writes none of the upcoming lists, so reminders and automatic recording read the same windows as before.

## 2. HOW IT WORKS

`CalendarScreenModel` holds the state the areas share: the mode, the chosen panel content, the hidden calendars, the folded strip, the search text, the proposals the gate holds open and the drag in hand. The hidden calendars, the hidden column, the hidden panel and the folded strip are stored under their own keys and stay so across launches. Only the drawing layer of a drag follows the pointer, so no area draws again as a block moves.

`CalendarScreenSpan.readRange` gives the range a mode reads, and it does not depend on the width, so a resize never reads again. `CalendarScreenSpan.make` trims the day columns to the room the grid has, never below the least width of a column, and keeps the chosen day among them.

`CalendarScreenData` holds everything read for the shown range. The recorded meetings and the account events land apart, and a day may only be called empty once both have landed. `hiding(calendarIDs:)` leaves out the calendars the eye hid on this page.

`CalendarScreenLayout` shares the width. The column folds below 1132 unzoomed points or while the rail is pulled open. The panel shows for a chosen item, or idle where a whole week still fits beside it, and the person's own press on its button goes before both. Each area takes at most the room that leaves a whole week its days.

`CalendarScreenTint` gives every area the same strengths for one state, so a block, a bar and a month entry of one event look alike.

`CalendarScreenKeyLogic` maps each key to an action. A field being typed in keeps its keys, and a form being filled in keeps its event and its page: no key may choose, change or delete another event, or step away from the days the form stands on.

`CalendarScreen.load` reads the shown range once per range and reload token. The recorded meetings are counted off the main thread, so a month of meetings never stalls the page that draws it.

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/calendar-screen.swift` | Handler | line 93: CalendarScreen draws the column, the head, the strip, the grid or month and the panel, and reads the shown range |
| `native/sources/native-app/calendar-screen-visibility.swift` | Shared | CalendarScreenPageCalendars, CalendarScreenEventRules and CalendarScreenKeptEvents hold the page's calendar and event rules and its kept list |
| `native/sources/native-app/calendar-screen-seams.swift` | Shared | line 15: CalendarScreenMode names day, week, month and a run of days |
| `native/sources/native-app/calendar-screen-seams.swift` | Shared | line 41: CalendarScreenSpan gives the days drawn and the range read |
| `native/sources/native-app/calendar-screen-seams.swift` | Shared | line 310: CalendarScreenModel holds the state the areas share |
| `native/sources/native-app/calendar-screen-head.swift` | Handler | line 13: CalendarScreenHead draws the one head row and folds its controls as the width shrinks |
| `native/sources/native-app/calendar-screen-column-view.swift` | Handler | line 13: CalendarScreenColumnView draws the search, the small month and the calendar list |
| `native/sources/native-app/calendar-screen-strip-view.swift` | Handler | line 210: CalendarScreenStripView draws the all-day bars and folds to a row of counts |
| `native/sources/native-app/calendar-screen-grid-view.swift` | Handler | line 12: CalendarScreenGridView draws the hours, the blocks, the now line and the drag surface |
| `native/sources/native-app/calendar-screen-grid-model.swift` | Shared | line 109: CalendarScreenGridModel builds the days and their blocks from pure rules |
| `native/sources/native-app/calendar-screen-month-view.swift` | Handler | line 148: CalendarScreenMonthView draws the week rows of the month |
| `native/sources/native-app/calendar-screen-panel-view.swift` | Handler | line 13: CalendarScreenPanelView draws the idle panel, the chosen item, the day list and the form |
| `native/sources/native-app/calendar-screen-panel-model.swift` | Shared | line 137: CalendarScreenPanelModel works out what the panel says from the inputs the grid reads |
| `native/sources/native-app/calendar-screen-keys.swift` | Shared | line 30: CalendarScreenKeyLogic maps each key to an action |
| `native/sources/native-app/calendar-screen-commit.swift` | Handler | line 13: CalendarScreenNoticeView draws the lines under the head that name what cannot be read |
| `native/sources/native-app/sidebar-order.swift` | Shared | Supplies the Calendar row after Meetings and its fixed key Command 8 outside the row count |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/calendar-screen-frame-tests.swift` | Automated test | Checks the rail, the span, the layout rules and the model's stored choices |
| `native/tests/transcriber-tests/calendar-screen-state-shots.swift` | Automated test | Draws the page in its modes, widths and panel states |
| `native/tests/transcriber-tests/calendar-screen-grid-tests.swift` | Automated test | Checks the days, blocks, overlaps and the now line |
| `native/tests/transcriber-tests/calendar-screen-column-tests.swift` | Automated test | Checks the column groups, the default calendar and the new event slot |
| `native/tests/transcriber-tests/calendar-screen-visibility-tests.swift` | Automated test | Checks the page's calendar and event rules, the switch and the readers that keep the Settings choice |
| `native/tests/transcriber-tests/calendar-screen-visibility-shots.swift` | Automated test | Draws the column with every kind of calendar and the week with the switch off and on |
| `native/tests/transcriber-tests/calendar-screen-panel-tests.swift` | Automated test | Checks the idle panel, the chosen detail and the day list |
| `native/tests/transcriber-tests/calendar-screen-reach-tests.swift` | Automated test | Checks the head forms, the New event button and the ways into the page |
| `native/tests/transcriber-tests/sidebar-layout-tests.swift` | Automated test | Pins every present sidebar key and holds Calendar on Command 8 |

---

## 4. SOURCE METADATA

- Group: Meetings library
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `meetings-library/calendar-day.md`
- Origin: fork-added (calendar-day-view)

Related references:
- [today-overview.md](today-overview.md) - The Today band whose header button also opens this page
- [calendar-access.md](../meeting-detection/calendar-access.md) - The access the page reads with
- [calendar-event-writing.md](calendar-event-writing.md) - The writes this page proposes
- [calendar-column.md](calendar-column.md) - The calendar column with search and hiding
- [calendar-commit-gate.md](calendar-commit-gate.md) - The question before a write and Undo
- [calendar-invitation.md](calendar-invitation.md) - Answering an invitation on this page
