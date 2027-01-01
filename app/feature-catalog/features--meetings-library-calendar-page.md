---
title: "Skilled Transcriber app: Meetings library, calendar page"
description: "Feature catalog for the meetings library category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "calendar day view"
  - "calendar page"
  - "calendar column"
  - "week grid"
  - "all day strip"
  - "calendar column"
  - "calendar search"
  - "hide calendar on page"
  - "default calendar new events"
  - "events without a meeting"
  - "answer invitation"
  - "calendar yes maybe no"
  - "rsvp calendar"
  - "decline meeting"
---

# Skilled Transcriber app: Meetings library, calendar page

[All features](feature-catalog.md) · [Calendar day](#calendar-day) · [Calendar column](#calendar-column) · [Calendar invitation answer](#calendar-invitation-answer)

---

## Calendar day

Use the Calendar page to see your recorded meetings and calendar events in one grid, by day, week or month. Your calendars stand in a column at the left, and the panel at the right shows the chosen meeting or event. It is the only calendar page.

### How it works

#### The page and its code

- The page a person sees stands in `calendar-screen*.swift`, with `CalendarScreen` in `calendar-screen.swift` as its root view.
- The shared day rules of the page start at `CalendarPageModel` in `calendar-page-model.swift`.
- The page is the fork feature `calendar-day-view`, implemented by the fork feature `calendar-like-notion`.
- A person opens the page from the Calendar row of the sidebar, from the Calendar button in the Today header of the Meetings page, from the Calendar row in Actions and from the View menu on Command 8.

#### The five areas

- The page shares its width between five areas.
- The calendar column stands at the left, as wide as the person pulls it between 216 and 360 points.
- One head row stands over the rest, and notice lines under it name a calendar that cannot be read.
- The all-day strip stands over the grid.
- The grid shows the hours of one or more days, or the month shows its week rows.
- The details panel stands at the right, as wide as the person pulls it between 240 and 480 points.
- Below 1132 unzoomed points, or while the side nav rail is pulled open, the column folds away and opens over the grid on its button.
- In a narrow window the panel covers the page until it is closed.

#### The head row

- The head row carries the month and year, the week number outside a month and the page's controls.
- New event stands there with its key cap C.
- A join button stands there when a week or month shows no panel of its own.
- Ask on Command J and Actions on Command K follow, then the view menu with Day, Week and Month on D, W and M, Today, the back and forward arrows and the buttons that show and hide the column and the panel.

A row too narrow for all of it gives up words before it cuts one, in this order:

1. Ask and Actions fold into one button.
2. The New event button loses its key cap.
3. The month takes its short name.
4. The New event word gives way to its mark with a tooltip last.

#### The view menu

- The view menu chooses the days the grid shows. Day shows one, Week shows seven, Month shows the week rows and the digit keys 1 to 9 show a run of that many days.
- Week is the mode the page opens in.
- One press of an arrow moves by what the view shows: a day, a week, the chosen run of days or a month.
- T brings today back.
- The date title opens the month picker while the column is folded, and the small month in the column picks a day at any width.

#### The grid

- The grid draws the hours at a fixed height of 51 points with the hour labels in a gutter at the left, and scrolls.
- Every event stands as a block at its time in the colour of its calendar.
- A block in the hand, an open invitation and a past event take their own strengths of that colour.
- An event no meeting stands behind reads one step quieter than a meeting, with the present tokens.
- Today carries a line at the present time.
- Overlapping events share the width of their column.
- A click or a double click on free time starts a new event there, and the block of a new draft stands in the colour of the calendar it lands in, keeping its active mark.
- A drag over free time draws one of the dragged length.
- A drag on a block moves it, its lower edge changes its length, and the Option key copies it instead.
- A click chooses the block for the panel, a double click opens it, and a right click offers its row menu.

#### The all-day strip

- The strip draws the all-day events and the events that last a day or more as bars over the day columns.
- The row stands even without bars, one line high.
- A click on its free space makes an all day draft on that day through the same receiver a drag hands its proposal to, so a standing draft is answered first. A quiet plus shows on hover.
- An arrow at its left folds it to one row of counts, and that choice is remembered.
- Five rows show before it scrolls.

#### The month

- The month draws whole week rows, and the days of the months before and after stand dimmed.
- An event no meeting stands behind draws its line a step quieter than a meeting's, as the grid draws its block.
- A press on a day chooses it and lists its events in the panel.
- A double press opens the day in the grid.

#### The panel

- The panel shows four things.
- Idle, it names a meeting recording now, the next meeting with its join, the open tasks of the coming meetings and the facts of the week.
- Chosen, it shows one block with its facts, its calendar's colour and name, people, folder, summary or last time sentence, open tasks and join, and for an event its answer, edit, copy and remove actions.
- A day chosen in the month lists that day's events.
- A new or edited event fills the form in the panel.

#### The form

- The form holds more than the fields: an add-to-meetings foot with a meetings picker, a trash for a stored event and the all day row.
- A zone word beside the all day row wears a caret and answers the pointer with a hover edge and a hand.
- A type row stands on a Google calendar.
- The form shows and reads its dates and typed times in the zone of the draft, so a zone choice keeps the clock time on screen and moves the moment.
- The grid stays in this Mac's zone.
- A stored event opens with its own clock times and its own zone word.
- A choice back to this Mac's zone writes that zone on all three providers. Undo puts the zone and both moments back, and a series keeps its wall clock over a daylight change.
- The zone menu builds its rows only when it opens and keeps its recent zones in the page model's store.
- On a primary Google calendar a new timed draft offers a type, written with its properties and shown as busy.

#### Keys

- The page keeps the shared key rules in `CalendarPageKeyLogic` and adds its own.
- The arrows step, and Up and Down choose the block before or after.
- N chooses the next event and B or Shift N the one before.
- Return opens the chosen meeting or event, and Command T joins the next meeting.
- D W and M choose the view, and Escape closes what stands open.
- C starts a new event, and J and K step back and forward.
- / opens the column's search, and ? lists the shortcuts.
- [ and ] show and hide the column and the panel.
- The digits 1 to 9 choose a run of days.
- Delete removes the chosen event after its question.
- Command with an arrow moves the chosen event by 15 minutes or a day.
- Command Shift with Up or Down changes where it ends.
- Command Z takes back the last write.

#### What the page reads

- The page reads only the range it shows and only the calendars it shows. The page's own stored lists decide which calendars are read, so nothing of a hidden calendar is read or kept.
- The recorded meetings land first, beside the events a reload already holds, and the account events and the series they name follow.
- A reload keeps the last content on screen until its replacement lands.
- The page's own switch for events without a meeting decides whether timed events without a link join the answer. Recorded meetings, events with a link, events already added to meetings and events made or changed in this app always show.
- Copies of one event in two calendars show once, and the copy of a calendar on in Settings wins, so its reminder and link stay.

#### State and drawing

- `CalendarScreenModel` holds the state the areas share: the mode, the chosen panel content, the hidden calendars, the folded strip, the search text, the proposals the gate holds open and the drag in hand.
- The hidden calendars, the hidden column, the hidden panel and the folded strip are stored under their own keys and stay so across launches.
- Only the drawing layer of a drag follows the pointer, so no area draws again as a block moves.
- `CalendarScreenSpan.readRange` gives the range a mode reads. It does not depend on the width, so a resize never reads again.
- `CalendarScreenSpan.make` trims the day columns to the room the grid has, never below the least width of a column, and keeps the chosen day among them.
- `CalendarScreenData` holds everything read for the shown range. The recorded meetings and the account events land apart, and a day may only be called empty once both have landed.
- `hiding(calendarIDs:)` leaves out the calendars the eye hid on this page.
- `CalendarScreenLayout` shares the width. The column folds below 1132 unzoomed points or while the rail is pulled open.
- The panel shows for a chosen item, or idle where a whole week still fits beside it, and the person's own press on its button goes before both.
- Each area takes at most the room that leaves a whole week its days.
- `CalendarScreenTint` gives every area the same strengths for one state, so a block, a bar and a month entry of one event look alike.
- `CalendarScreenKeyLogic` maps each key to an action.
- A field being typed in keeps its keys, and a form being filled in keeps its event and its page.
- No key may choose, change or delete another event, or step away from the days the form stands on.
- `CalendarScreen.load` reads the shown range once per range and reload token. The recorded meetings are counted off the main thread, so a month of meetings never stalls the page that draws it.

### Limits

- An event no meeting stands behind is never the next meeting, also beyond the shown range, and never counts in the week's to come.
- For an event without a meeting the panel shows no Join button and no Add to meetings as the main action. Add to meetings stays in the event's menu.
- An event whose zone name this Mac cannot read shows no zone word.
- On a primary Google calendar an event with a type written with its properties and shown as busy offers no guests and no Meet.
- The page writes none of the upcoming lists, so reminders and automatic recording read the same windows as before.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/calendar-screen.swift` | Code | line 93: CalendarScreen draws the column, the head, the strip, the grid or month and the panel, and reads the shown range |
| `native/sources/native-app/calendar-screen-visibility.swift` | Code | CalendarScreenPageCalendars, CalendarScreenEventRules and CalendarScreenKeptEvents hold the page's calendar and event rules and its kept list |
| `native/sources/native-app/calendar-screen-seams.swift` | Code | line 15: CalendarScreenMode names day, week, month and a run of days |
| `native/sources/native-app/calendar-screen-seams.swift` | Code | line 41: CalendarScreenSpan gives the days drawn and the range read |
| `native/sources/native-app/calendar-screen-seams.swift` | Code | line 310: CalendarScreenModel holds the state the areas share |
| `native/sources/native-app/calendar-screen-head.swift` | Code | line 13: CalendarScreenHead draws the one head row and folds its controls as the width shrinks |
| `native/sources/native-app/calendar-screen-column-view.swift` | Code | line 13: CalendarScreenColumnView draws the search, the small month and the calendar list |
| `native/sources/native-app/calendar-screen-strip-view.swift` | Code | line 210: CalendarScreenStripView draws the all-day bars and folds to a row of counts |
| `native/sources/native-app/calendar-screen-grid-view.swift` | Code | line 12: CalendarScreenGridView draws the hours, the blocks, the now line and the drag surface |
| `native/sources/native-app/calendar-screen-grid-model.swift` | Code | line 109: CalendarScreenGridModel builds the days and their blocks from pure rules |
| `native/sources/native-app/calendar-screen-month-view.swift` | Code | line 148: CalendarScreenMonthView draws the week rows of the month |
| `native/sources/native-app/calendar-screen-panel-view.swift` | Code | line 13: CalendarScreenPanelView draws the idle panel, the chosen item, the day list and the form |
| `native/sources/native-app/calendar-screen-panel-model.swift` | Code | line 137: CalendarScreenPanelModel works out what the panel says from the inputs the grid reads |
| `native/sources/native-app/calendar-screen-keys.swift` | Code | line 30: CalendarScreenKeyLogic maps each key to an action |
| `native/sources/native-app/calendar-screen-commit.swift` | Code | line 13: CalendarScreenNoticeView draws the lines under the head that name what cannot be read |
| `native/sources/native-app/sidebar-order.swift` | Code | Supplies the Calendar row after Meetings and its fixed key Command 8 outside the row count |
| `native/tests/transcriber-tests/calendar-screen-frame-tests.swift` | Test | Checks the rail, the span, the layout rules and the model's stored choices |
| `native/tests/transcriber-tests/calendar-screen-state-shots.swift` | Test | Draws the page in its modes, widths and panel states |
| `native/tests/transcriber-tests/calendar-screen-grid-tests.swift` | Test | Checks the days, blocks, overlaps and the now line |
| `native/tests/transcriber-tests/calendar-screen-column-tests.swift` | Test | Checks the column groups, the default calendar and the new event slot |
| `native/tests/transcriber-tests/calendar-screen-visibility-tests.swift` | Test | Checks the page's calendar and event rules, the switch and the readers that keep the Settings choice |
| `native/tests/transcriber-tests/calendar-screen-visibility-shots.swift` | Test | Draws the column with every kind of calendar and the week with the switch off and on |
| `native/tests/transcriber-tests/calendar-screen-panel-tests.swift` | Test | Checks the idle panel, the chosen detail and the day list |
| `native/tests/transcriber-tests/calendar-screen-reach-tests.swift` | Test | Checks the head forms, the New event button and the ways into the page |
| `native/tests/transcriber-tests/sidebar-layout-tests.swift` | Test | Pins every present sidebar key and holds Calendar on Command 8 |

Origin: fork-added (calendar-day-view)

### Related

- [Today overview](features--meetings-library-today.md#today-overview) - The Today band whose header button also opens this page
- [Calendar access](features--meeting-detection-calendar.md#calendar-access) - The access the page reads with
- [Calendar event writing](features--meetings-library-calendar-writing.md#calendar-event-writing) - The writes this page proposes
- [Calendar column](#calendar-column) - The calendar column with search and hiding
- [Calendar commit gate](features--meetings-library-calendar-writing.md#calendar-commit-gate) - The question before a write and Undo
- [Calendar invitation answer](#calendar-invitation-answer) - Answering an invitation on this page

---

## Calendar column

Use the calendar column to search the events the page shows, to pick a day in the small month and to hide or show each calendar on this page only. The page's own switch for events without a meeting stands last, under the list.

### How it works

#### Where the column stands

- The calendar column stands at the left of the Calendar page, as wide as the person pulls it between 216 and 360 points, and as high as the page.
- A narrow window shows it over the grid instead, and the side nav rail pulled open takes its place.
- The button at the left end of the head shows and hides it, and [ does the same from the keyboard. The choice is remembered.

#### Search and the small month

- The column holds three things: a search field, a small month and the list of calendars.
- A search field, opened by the magnifier at its top or by the / key, searches the shown events and marks their blocks in the grid.
- A small month with week numbers, a filled dot for a recorded day and an open ring for a coming one picks a day.
- The date title of the head opens the same month as a picker while the column is folded.

#### The list of calendars

- Under the month stands the list of calendars, grouped by account with the Mac's calendars under On this Mac. Every calendar the Mac and the accounts hold is listed.
- Each row carries the colour of its calendar as a filled square, or as an outline while it is hidden.
- A press anywhere on the row hides that calendar on this page or shows it again.
- A calendar turned off in Settings stands in the list, hidden, with the same eye, and the eye can show it on this page.
- The page reads a calendar only while it shows it here, so the eye reads the range again.
- A hidden calendar stays hidden across launches.
- A row that cannot be written carries a lock and the words Read only.
- The row menu offers the same hide or show, and Make default for new events where the calendar can take one.
- Without calendar access the On this Mac group says so with the present words and the present button.

#### The default calendar

- The default calendar takes a Default mark. New events go to it until the person picks another, and a copy stays with its original.
- Until a choice is stored, the first account's primary calendar is the default, and with no account the Mac's only calendar that takes events.
- An account whose list could not be read says why under its name instead of showing an empty list, and the notice under the head does not repeat what a group note already says.
- The Add calendar account row opens the Calendar accounts pane of Settings.

#### The switch for events without a meeting

- Last under the list stands the page's own switch. Its row says Other events on one line while its help and spoken name say Events without a meeting, with the shared switch part.
- The same row stands in the Actions menu as Show events without a meeting, with no key.
- It is off by default and stored on the page under its own key.
- The page no longer follows the Only show events with a meeting link setting, and a person who turned that setting off starts with the switch on.
- With the switch off the page shows what it showed before. With it on, timed events without a meeting link of the shown calendars show too.
- While the switch is off and the shown range holds hidden ones, the row says how many, quietly, as in 3 events hidden. With none it says nothing.

#### How the column works

- `CalendarScreenColumnView` draws the column. Its search field writes the model's search text, which the grid reads to mark the matching blocks.
- An empty search that loses the caret closes itself. While the caret is in the field the page keeps its hands off the keys.
- `CalendarScreenColumnModel.groups` builds the rows from the accounts, their calendars and the Mac's calendars, every calendar listed.
- A row is hidden by the page rule in `CalendarScreenPageCalendars`: off in Settings or hidden by the eye, unless the page's shown list names it, and the shown list wins over both.
- A group with a note has no rows to show. Without calendar access the On this Mac group carries the access notice's words and button.
- `defaultCalendarID` keeps the person's choice while it can still take an event, then falls back to the first primary calendar and to the Mac's single writable calendar.
- `newEvent` gives the New event button its slot: the next half hour on the chosen day.
- `CalendarScreenModel.setCalendar(_:shownOnPage:settingsOn:)` stores the eye's choice in two lists under `calendar.screen.hiddenCalendars` and `calendar.screen.shownCalendars`.
- `pageHiddenCalendarIDs(offInSettings:)` gives the calendars the page must not read.
- The shell passes that set into the one read the page owns, so a hidden calendar is not read at all.
- The Mac read asks EventKit for the allowed calendars by name and returns early when none may be taken, for a nil or empty list would read every calendar.
- The eye calls `reload()` because the page reads a calendar only while it shows it.
- `CalendarScreenData.hiding` leaves the same set out of what is drawn, so a fixture render never shows a hidden calendar either.
- The switch writes `showsEventsWithoutMeeting` under `calendar.screen.eventsWithoutMeeting`.
- While that key is unset the model starts from the link setting of Settings, so a person who turned it off keeps seeing those events. Once stored, the page's own choice wins.
- The shell passes the switch into the read as the merge's link filter, with the keys that always show, the keys a stored meeting names and the kept list.
- The answer carries `hiddenEventCount`, the events the filter held back once copies are merged, counted in one pass over the same copies, which the row says quietly.
- `CalendarScreenKeptEvents` remembers the stable key of an event made or changed in this app under `calendar.screen.keptEvents`, written from `calendarEventChanged` in the controller.
- It forgets entries older than 90 days, in the store as well as in memory.
- `CalendarScreenEventRules.plainEventKeys` marks the shown events no meeting stands behind. Their blocks draw a step quieter and never count as a meeting.
- The panel marks the coming events beyond the shown range the same way, so such an event is never the next meeting and never takes Add to meetings as its main action.
- `CalendarColumnMonth` reads its month once per key, the month, the reload and the calendars the page may read, and keeps only the last read.
- An eye that changes the shown calendars reads again and holds nothing of the old set.
- The title picker and the column month are the same view in two forms.

### Limits

- The eye hides a calendar on this page only. It silences no reminder and no automatic recording, and turning a calendar off stays in Settings.
- Showing a calendar on this page never turns on its reminders, its automatic recording, its join prompts, the week strip, the notifications or Settings, which keep reading the Settings choice alone.
- Calendars turned off in Settings are not offered as the default, and the row menu never offers Make default for new events for one.
- Command F stays the global search.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/calendar-screen-column-view.swift` | Code | line 13: CalendarScreenColumnView draws the search, the small month, the calendar list and the switch row |
| `native/sources/native-app/calendar-screen-column-model.swift` | Code | line 61: CalendarScreenColumnModel builds the groups, the default calendar and the new event slot |
| `native/sources/native-app/calendar-screen-visibility.swift` | Code | CalendarScreenPageCalendars, CalendarScreenEventRules and CalendarScreenKeptEvents hold the page's rules and its kept list |
| `native/sources/native-app/calendar-screen-seams.swift` | Code | line 310: CalendarScreenModel stores the hidden and shown calendars, the switch, the kept keys and the hidden column |
| `native/sources/native-app/calendar-screen.swift` | Code | line 93: CalendarScreen folds the column below 1132 points and over the grid |
| `native/sources/native-app/calendar-screen-keys.swift` | Code | line 30: CalendarScreenKeyLogic maps / to the search and [ to the column |
| `native/tests/transcriber-tests/calendar-screen-column-tests.swift` | Test | Checks the groups, the default calendar, the hidden calendars, the switch row and the new event slot |
| `native/tests/transcriber-tests/calendar-screen-visibility-tests.swift` | Test | Checks the page rule, the switch and its migration, the kept list, the merge guard and the readers that keep the Settings choice |
| `native/tests/transcriber-tests/calendar-screen-column-shots.swift` | Test | Draws the column with its search, its month and its calendar rows |
| `native/tests/transcriber-tests/calendar-screen-visibility-shots.swift` | Test | Draws the column with every kind of calendar and the week with the switch off and on |
| `native/tests/transcriber-tests/calendar-screen-frame-tests.swift` | Test | Checks the fold rules of the column beside the grid |

Origin: fork-added (calendar-like-notion)

### Related

- [Calendar day](#calendar-day) - The page the column stands on
- [Calendar event writing](features--meetings-library-calendar-writing.md#calendar-event-writing) - New events go to the default calendar
- [Include or hide calendars](features--meeting-detection-calendar.md#include-or-hide-calendars) - Turning a calendar off in Settings, which the eye does not do

---

## Calendar invitation answer

Answer an invitation on the Calendar page with Yes, Maybe or No, in the right panel or in the row menu of the event. The answer goes through the commit gate like every other write, and the gate asks whether the organizer gets mail.

### How it works

#### Where an invitation shows

- An event that someone else organized and that waits for an answer shows as an invitation on the Calendar page.
- Its block carries the pending strength of its calendar's colour, and the panel names who invited and that the person has not answered.

#### The two places to answer

- The answer stands two places.
- The panel shows an answer card at the top of a coming invitation, with the question Going and the buttons Yes, Maybe and No.
- The current answer stands filled, and a press on another submits it.
- The row menu of the event offers the same three answers under Going, with a checkmark on the current one, for an event that has not ended.

#### The gate and its questions

- The gate asks whether the organizer gets mail: Send answer, Answer without mail where the provider allows a quiet answer, or Cancel.
- A repeating event asks first which events are meant, This event or All events.
- No answer is remembered, so every answer is asked again.

#### After the answer

- After the answer the page says Answer saved.
- A declined event stays on the page with its block struck through, and the panel says You declined.

#### Undo

- Undo takes an answer back to the answer before it, and asks about mail again where the first answer mailed the organizer.

#### How the answer works

- `CalendarScreenPanelModel.allow` sets `canAnswer` for a consented account whose event carries the person's own response, and `viewOnly` where the account may not change events.
- `CalendarPanelDetail.answerSentence` names the organizer and the open answer, or the decline.
- `CalendarScreenPanelView.answerCard` draws the card and its three buttons. A press on the current answer does nothing. Any other submits a proposal of kind answer with the chosen response.
- `CalendarScreenBlockMenu.sections` offers the same three answers in the row menu, each as a proposal of kind answer, with a checkmark on the current one.
- `CalendarScreenCommit` treats an answer as a write that always concerns guests.
- `scopeQuestion` offers This event and All events for a repeating event.
- `mailQuestion` offers Send answer and Answer without mail.
- The writer records the previous answer in the journal, so `undo` can put it back, and names the case where Microsoft took no answer and there is nothing to undo.

### Limits

- A Mac calendar takes no answer, because it cannot change a participant.
- An account that may not change events shows the invitation read only.
- An answer that Microsoft never took cannot be undone, and the page says so.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/calendar-screen-panel-view.swift` | Code | line 13: CalendarScreenPanelView draws the answer card and its three buttons |
| `native/sources/native-app/calendar-screen-panel-model.swift` | Code | line 137: CalendarScreenPanelModel sets canAnswer and the answer sentence |
| `native/sources/native-app/calendar-screen-commit.swift` | Code | line 259: CalendarScreenBlockMenu offers the answers in the row menu |
| `native/sources/native-app/calendar-commit-gate.swift` | Code | line 1033: mailQuestion asks whether the organizer gets mail |
| `native/sources/native-app/calendar-writer.swift` | Code | line 647: undo puts the previous answer back |
| `native/sources/native-app/calendar-write-capabilities.swift` | Code | line 23: CalendarWriteCapabilities takesAnswers says which providers answer |
| `native/tests/transcriber-tests/calendar-screen-commit-tests.swift` | Test | Checks the answer questions and the undo of an answer with a stand-in client |
| `native/tests/transcriber-tests/calendar-screen-panel-tests.swift` | Test | Checks the answer card states of the panel |
| `native/tests/transcriber-tests/calendar-screen-reach-tests.swift` | Test | Checks the answer proposals the keys and rows send |

Origin: fork-added (calendar-like-notion)

### Related

- [Calendar commit gate](features--meetings-library-calendar-writing.md#calendar-commit-gate) - The gate an answer goes through
- [Calendar day](#calendar-day) - The page the invitation stands on
- [Calendar event writing](features--meetings-library-calendar-writing.md#calendar-event-writing) - The other writes of the same page
