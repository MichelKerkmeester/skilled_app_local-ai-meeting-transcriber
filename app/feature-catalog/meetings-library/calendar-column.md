---
title: "Calendar column"
description: "The calendar column of the Calendar page holds the search over the shown events, the small month, every calendar of the Mac and the accounts with an eye that hides or shows it on this page only, and the page's switch for events without a meeting."
trigger_phrases:
  - "calendar column"
  - "calendar search"
  - "hide calendar on page"
  - "default calendar new events"
  - "events without a meeting"
version: 1.0.0.0
---

# Calendar column

## 1. OVERVIEW

The calendar column stands at the left of the Calendar page, as wide as the person pulls it between 216 and 360 points, and as high as the page. A narrow window shows it over the grid instead, and the side nav rail pulled open takes its place. The button at the left end of the head shows and hides it, and [ does the same from the keyboard. The choice is remembered.

The column holds three things. A search field, opened by the magnifier at its top or by the / key, searches the shown events and marks their blocks in the grid. Command F stays the global search. A small month with week numbers, a filled dot for a recorded day and an open ring for a coming one picks a day. The date title of the head opens the same month as a picker while the column is folded.

Under the month stands the list of calendars, grouped by account with the Mac's calendars under On this Mac. Every calendar the Mac and the accounts hold is listed. Each row carries the colour of its calendar as a filled square, or as an outline while it is hidden. A press anywhere on the row hides that calendar on this page or shows it again. The eye hides on this page only. It silences no reminder and no automatic recording, and turning a calendar off stays in Settings. A calendar turned off in Settings stands in the list, hidden, with the same eye, and the eye can show it on this page; showing it here never turns on its reminders, its automatic recording, its join prompts, the week strip, the notifications or Settings, which keep reading the Settings choice alone. The page reads a calendar only while it shows it here, so the eye reads the range again. A hidden calendar stays hidden across launches. A row that cannot be written carries a lock and the words Read only. The row menu offers the same hide or show, and Make default for new events where the calendar can take one, never for a calendar off in Settings. Without calendar access the On this Mac group says so with the present words and the present button.

The default calendar takes a Default mark. New events go to it until the person picks another, and a copy stays with its original. Until a choice is stored, the first account's primary calendar is the default, and with no account the Mac's only calendar that takes events. Calendars turned off in Settings are not offered as the default. An account whose list could not be read says why under its name instead of showing an empty list, and the notice under the head does not repeat what a group note already says. The Add calendar account row opens the Calendar accounts pane of Settings.

Last under the list stands the page's own switch, whose row says Other events on one line while its help and spoken name say Events without a meeting, with the shared switch part; the same row stands in the Actions menu as Show events without a meeting, with no key. It is off by default and stored on the page under its own key; the page no longer follows the Only show events with a meeting link setting, and a person who turned that setting off starts with the switch on. With the switch off the page shows what it showed before; with it on, timed events without a meeting link of the shown calendars show too. While the switch is off and the shown range holds hidden ones, the row says how many, quietly, as in 3 events hidden; with none it says nothing.

## 2. HOW IT WORKS

`CalendarScreenColumnView` draws the column. Its search field writes the model's search text, which the grid reads to mark the matching blocks. An empty search that loses the caret closes itself. While the caret is in the field the page keeps its hands off the keys.

`CalendarScreenColumnModel.groups` builds the rows from the accounts, their calendars and the Mac's calendars, every calendar listed. A row is hidden by the page rule in `CalendarScreenPageCalendars`: off in Settings or hidden by the eye, unless the page's shown list names it, and the shown list wins over both. A group with a note has no rows to show; without calendar access the On this Mac group carries the access notice's words and button. `defaultCalendarID` keeps the person's choice while it can still take an event, then falls back to the first primary calendar and to the Mac's single writable calendar, and never offers a calendar turned off in Settings. `newEvent` gives the New event button its slot: the next half hour on the chosen day.

`CalendarScreenModel.setCalendar(_:shownOnPage:settingsOn:)` stores the eye's choice in two lists under `calendar.screen.hiddenCalendars` and `calendar.screen.shownCalendars`, and `pageHiddenCalendarIDs(offInSettings:)` gives the calendars the page must not read. The shell passes that set into the one read the page owns, so a hidden calendar is not read at all: the Mac read asks EventKit for the allowed calendars by name and returns early when none may be taken, for a nil or empty list would read every calendar, and the eye calls `reload()` because the page reads a calendar only while it shows it. `CalendarScreenData.hiding` leaves the same set out of what is drawn, so a fixture render never shows a hidden calendar either.

The switch writes `showsEventsWithoutMeeting` under `calendar.screen.eventsWithoutMeeting`. While that key is unset the model starts from the link setting of Settings, so a person who turned it off keeps seeing those events; once stored, the page's own choice wins. The shell passes the switch into the read as the merge's link filter, with the keys that always show — the keys a stored meeting names and the kept list — and the answer carries `hiddenEventCount`, the events the filter held back once copies are merged, counted in one pass over the same copies, which the row says quietly.

`CalendarScreenKeptEvents` remembers the stable key of an event made or changed in this app under `calendar.screen.keptEvents`, written from `calendarEventChanged` in the controller, and forgets entries older than 90 days, in the store as well as in memory. `CalendarScreenEventRules.plainEventKeys` marks the shown events no meeting stands behind; their blocks draw a step quieter and never count as a meeting. The panel marks the coming events beyond the shown range the same way, so such an event is never the next meeting and never takes Add to meetings as its main action.

`CalendarColumnMonth` reads its month once per key — the month, the reload and the calendars the page may read — and keeps only the last read, so an eye that changes the shown calendars reads again and holds nothing of the old set. The title picker and the column month are the same view in two forms.

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/calendar-screen-column-view.swift` | Handler | line 13: CalendarScreenColumnView draws the search, the small month, the calendar list and the switch row |
| `native/sources/native-app/calendar-screen-column-model.swift` | Shared | line 61: CalendarScreenColumnModel builds the groups, the default calendar and the new event slot |
| `native/sources/native-app/calendar-screen-visibility.swift` | Shared | CalendarScreenPageCalendars, CalendarScreenEventRules and CalendarScreenKeptEvents hold the page's rules and its kept list |
| `native/sources/native-app/calendar-screen-seams.swift` | Shared | line 310: CalendarScreenModel stores the hidden and shown calendars, the switch, the kept keys and the hidden column |
| `native/sources/native-app/calendar-screen.swift` | Handler | line 93: CalendarScreen folds the column below 1132 points and over the grid |
| `native/sources/native-app/calendar-screen-keys.swift` | Shared | line 30: CalendarScreenKeyLogic maps / to the search and [ to the column |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/calendar-screen-column-tests.swift` | Automated test | Checks the groups, the default calendar, the hidden calendars, the switch row and the new event slot |
| `native/tests/transcriber-tests/calendar-screen-visibility-tests.swift` | Automated test | Checks the page rule, the switch and its migration, the kept list, the merge guard and the readers that keep the Settings choice |
| `native/tests/transcriber-tests/calendar-screen-column-shots.swift` | Automated test | Draws the column with its search, its month and its calendar rows |
| `native/tests/transcriber-tests/calendar-screen-visibility-shots.swift` | Automated test | Draws the column with every kind of calendar and the week with the switch off and on |
| `native/tests/transcriber-tests/calendar-screen-frame-tests.swift` | Automated test | Checks the fold rules of the column beside the grid |

---

## 4. SOURCE METADATA

- Group: Meetings library
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `meetings-library/calendar-column.md`
- Origin: fork-added (calendar-like-notion)

Related references:
- [calendar-day.md](calendar-day.md) - The page the column stands on
- [calendar-event-writing.md](calendar-event-writing.md) - New events go to the default calendar
- [calendar-include-hide.md](../meeting-detection/calendar-include-hide.md) - Turning a calendar off in Settings, which the eye does not do
