---
title: "Skilled Transcriber app: Meeting detection, scheduled meetings"
description: "Feature catalog for the meeting detection category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "upcoming meetings window"
  - "next 6 hours"
  - "today only"
  - "upcoming_meetings_day_count"
  - "scheduled meeting reminders"
  - "scheduled meeting notifications"
  - "meeting reminder timing"
  - "calendar meeting reminder"
  - "calendar auto-record"
  - "auto-record calendar meetings"
  - "start recording from a calendar event"
  - "automatic meeting recording"
  - "default join action"
  - "default meeting join action"
  - "join and transcribe"
  - "transcribe only"
  - "upcoming meetings in the menu bar"
  - "menu bar meeting list"
  - "next meeting in menu bar"
  - "menu bar calendar events"
---

# Skilled Transcriber app: Meeting detection, scheduled meetings

[All features](feature-catalog.md) · [Upcoming meetings window](#upcoming-meetings-window) · [Scheduled meeting reminders](#scheduled-meeting-reminders) · [Calendar auto-record](#calendar-auto-record) · [Default join action](#default-join-action) · [Upcoming meetings in the menu bar](#upcoming-meetings-in-the-menu-bar)

---

## Upcoming meetings window

Use this to choose how far ahead the menu bar and the reminder checks look for calendar meetings. The calendar cache and the Meetings Today band can also show later events from the widest three-day read. You pick the window under "Upcoming meetings" in the "Calendar" section of Settings, where the row text reads "How far ahead to show meetings and check reminders."

### How it works

- The choices are "Next 6 hours", "Next 12 hours", "Today only", "Two days" and "Three days".
- The default is "Today only".
- An hour choice ends the window a number of hours from now.
- A day choice ends it at the start of the day that many days from today.
- Every choice reaches at least two hours ahead, so late in the evening a meeting just after midnight still shows and still gets its reminder.
- `updateUpcomingMeetingsWindow` stores `upcomingMeetingsDayCount` and `upcomingMeetingsHourCount`, then refreshes the upcoming events, checks the scheduled meeting notifications and refreshes meeting detection.
- `refreshUpcomingCalendarEvents` reads `UpcomingMeetingsWindow.maxDayCount` (3).
- `publishUpcomingCalendarEvents` applies `isInUpcomingWindow` to split `upcomingCalendarEvents` from `laterCalendarEvents`.
- `CalendarMonitor.upcomingEvents` applies `UpcomingMeetingsWindow.endDate` to the day and hour values passed for each read.

### Limits

- `staleHiddenEventIDs` prunes hidden event IDs only when the selected window reaches `maxDayCount`.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/upcoming-meetings-window.swift` | Code | line 7: UpcomingMeetingsWindow defines the choices, labels and end date |
| `native/sources/native-app/models.swift` | Code | `upcomingMeetingsDayCount`, `upcomingMeetingsHourCount` and `upcomingMeetingsWindow` hold the selection |
| `native/sources/native-app/controller.swift` | Code | `updateUpcomingMeetingsWindow` saves the choice and refreshes calendar data |
| `native/sources/native-app/settings-definitions.swift` | Code | Defines the `upcoming_meetings` setting |
| `native/sources/native-app/settings-view.swift` | Code | Shows the "Upcoming meetings" row in the "Upcoming meetings" section of the "Calendar" pane |
| `native/sources/native-app/calendar-monitor.swift` | Code | `upcomingEvents` uses the window end date for the event query |
| `native/sources/native-app/app-state.swift` | Code | `laterCalendarEvents` and `todayBandEvents` keep later cache entries available to the Meetings Today band |
| `native/sources/native-app/status-bar-controller.swift` | Code | The menu bar reads `visibleUpcomingCalendarEvents` only |
| `native/tests/transcriber-tests/upcoming-meetings-window-tests.swift` | Test | Covers hour and day windows, invalid values and config decoding |

Origin: upstream

### Related

- [Include or hide calendars](features--meeting-detection-calendar.md#include-or-hide-calendars) - Chooses which calendars supply meetings
- [Scheduled meeting reminders](#scheduled-meeting-reminders) - Sends reminders for scheduled meetings

---

## Scheduled meeting reminders

Use this to get a reminder panel for a calendar meeting with a join link, at its start time or a chosen lead time before it. You set it in Settings, on the "Notifications" pane under "When a meeting starts", with the "Scheduled meetings" switch and the "Reminder timing" menu. The reminder appears as a panel over other windows.

### How it works

#### The lead time

- `ScheduledMeetingNotificationLeadTime` holds the choices `atStart`, `oneMinute`, `threeMinutes` and `fiveMinutes`.
- `seconds` turns each choice into a `TimeInterval`.
- The menu labels read "At start" or a count of minutes followed by "minutes before".
- The saved default is `atStart`.

#### Which events earn a reminder

- `upcomingCandidates` in `ScheduledMeetingNotificationPolicy` keeps the events that `isJoinableMeeting` accepts.
- With the zero lead time the event must already have started within `startPromptGracePeriod`.
- With a lead time above zero the event must start inside that lead time.

#### The check and the panel

- `checkUpcomingCalendarNotifications` on `TranscriberController` runs after each calendar answer on the events of `calendarEventsToActOn` and marks each event once.
- `handleUpcomingMeeting` opens the panel with the event title over a line that holds the state and the time of the event.
- The state reads "in 2 min", "now" or "started 3 min ago".
- When the lead time is above zero and the start is not imminent, the app also sets a timer for the start and then shows a second panel that reads "now".
- When no calendar has vouched for the event in the last 150 seconds, for example just after the Mac wakes, that panel looks again every five seconds until one does and stays away if the meeting is gone.
- The primary button runs the action that `resolved` picks on `MeetingJoinDefaultAction`.
- It reads "Join Google Meet", "Join Zoom" and so on when that action only joins. Otherwise it names the action.
- The split button keeps "Join & transcribe", "Join only" and "Transcribe only" reachable.
- Dismissing the panel suppresses the meeting monitor for the rest of the event.

### Limits

- An event needs a `meetingURL` and must not be all-day or hidden to earn a reminder.
- The panel closes on its own after `dismissDuration` unless the pointer rests on it.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/scheduled-meeting-notification-lead-time.swift` | Code | line 7: ScheduledMeetingNotificationLeadTime declares the lead time choices and their seconds |
| `native/sources/native-app/scheduled-meeting-notification-policy.swift` | Code | line 114: upcomingCandidates selects the events that earn a reminder |
| `native/sources/native-app/controller.swift` | Code | line 5498: checkUpcomingCalendarNotifications shows the reminder from the calendar refresh |
| `native/sources/native-app/meeting-notification-controller.swift` | Code | Builds the panel, its countdown and its split action button |
| `native/sources/native-app/meeting-join-default-action.swift` | Code | Supplies the action labels that the primary button and the dropdown show |
| `native/sources/native-app/models.swift` | Code | line 2245: scheduledMeetingNotificationLeadTime stores the chosen lead time |
| `native/sources/native-app/settings-definitions.swift` | Code | Declares the `meeting_reminders` toggle and the `meeting_reminder_time` menu |
| `native/sources/native-app/settings-view.swift` | Code | Renders the "When a meeting starts" section of the "Notifications" pane with the "Scheduled meetings" and "Reminder timing" rows |
| `native/tests/transcriber-tests/meeting-notification-controller-tests.swift` | Test | Checks the candidate lists for the start-time policy and for a lead time |
| `native/tests/transcriber-tests/models-tests.swift` | Test | Checks the default lead time and its round trip through the config file |

Origin: upstream

### Related

- [Calendar auto-record](#calendar-auto-record) - Starts the recording from the same calendar check
- [Upcoming meetings window](#upcoming-meetings-window) - Sets how far ahead calendar events are read

---

## Calendar auto-record

Use this to start a recording when a calendar event with a join link begins. The app asks first when a call may already be active. You turn it on in Settings, on the "Meetings" pane under "Recording", with the "Auto-record calendar meetings" switch.

### How it works

#### Which events qualify

- In this fork, calendar auto-record also acts on an event that has already started, up to `autoRecordGracePeriod` after its start.
- With `autoRecordMeetings` on, `checkUpcomingCalendarNotifications` on `TranscriberController` asks `autoRecordCandidates` in `ScheduledMeetingNotificationPolicy` for the events that qualify.
- A candidate must pass `isJoinableMeeting`, so it needs a `meetingURL` and must not be all-day or hidden.
- The events come from `calendarEventsToActOn`.
- A meeting counts only while macOS Calendar or a connected account vouches for it with an answer of at most 150 seconds old, both when it is found and again right before the recording starts.
- The call passes `autoRecordGracePeriod`, so an event that started up to that window before the check still qualifies.

#### The recording decision

- For each new candidate the app calls `autoRecordDecision`.
- A running recording stays as it is.
- A detected call in the event's own room gives `recordDetectedCall` and is recorded at once.
- Any other detected call or a call assertion that reports a meeting gives `askBeforeRecording` and a panel with the event title over its state and time, with the split button of the default join action.
- A failed assertion read leaves the value unknown and gives the same decision and panel.
- When neither a detected call nor a call assertion is present the app starts the meeting recording at once and marks the event as handled.

#### Late events

- While a recording runs, `markLateAutoRecordEventsHandled` marks the events from `lateAutoRecordEvents` as handled in `CalendarMeetingKeys`.
- Those are the events that started after `startPromptGracePeriod` and before `autoRecordGracePeriod`, so they do not open a second prompt.

#### Which meeting a recording counts for

- A recording started by hand, from the hotkey, the menu bar, **New recording** or Shortcuts, counts for the meeting whose call is on at that moment.
- A finished meeting that is resumed counts as itself when the call that is on fits it and else for the meeting of that call.
- A meeting counts as recorded once capture runs.
- In calendar auto-record's `.startRecording` branch, the handled mark is written before `startMeetingRecording` is called.
- A call joined more than five minutes early counts for the meeting in its room from the start of that meeting on.
- A call that turns up within 30 seconds after the stop asks first, unless it is another call than the one seen at the start.
- That time is longer after a discard or a dictation, since it ends 15 seconds after detection looks again.
- The same holds for a recording that was started for a meeting's link while detection never saw its call, as with a call in a desktop app after **Stop, Join, Record**.
- A call that cannot be the one behind that link still records.
- When the recording had found no meeting, the first one that ran during it and fits that call then counts as recorded, also when it has ended since.
- While the recorded call goes on, its meeting stays on past its end and starts nothing by itself, also when it is recorded by hand a second time or resumed.
- That also holds for a detected call that is or may be the call of such a meeting or of a hidden one, which then asks through the normal prompt.
- The next meeting in the same room is recorded from its own start on and not before.
- A call without a link in the second of two meetings on one service counts as the second one's from its start on.
- The same meeting on several calendars counts as one, so the mark holds whichever copy is shown next.
- Two entries in one calendar are two meetings, so each of them has its own mark.
- A meeting that moves by five minutes or more counts as new.

### Limits

- An event that has ended is dropped.
- A meeting that has a recording never gets another one by itself, whoever started or stopped the first.
- One recording counts for one meeting.
- Detection rests while a recording by hand runs.
- A failed or cancelled attempt does not clear the handled mark, so subsequent candidate guards reject the event.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/scheduled-meeting-notification-policy.swift` | Code | line 166: lateAutoRecordEvents lists the late events a running recording marks as handled |
| `native/sources/native-app/controller.swift` | Code | line 5163: markLateAutoRecordEventsHandled marks the late events as handled while a recording runs |
| `native/sources/native-app/calendar-meetings.swift` | Code | `CalendarMeetings` decides which meetings may be acted on and `CalendarMeetingKeys` remembers what was done with them |
| `native/sources/native-app/models.swift` | Code | line 2238: autoRecordMeetings stores the switch |
| `native/sources/native-app/settings-definitions.swift` | Code | Declares the `auto_record_meetings` toggle labelled "Auto-record calendar meetings" |
| `native/sources/native-app/settings-view.swift` | Code | Renders the "Recording" section with the "Auto-record calendar meetings" row |
| `native/tests/transcriber-tests/meeting-notification-controller-tests.swift` | Test | Checks the auto-record candidates, the late event window, the recording decision, which meeting a recording by hand counts for and that a cancelled start counts for none |
| `native/tests/transcriber-tests/calendar-meetings-tests.swift` | Test | Checks that a hidden or handled meeting stays so on every calendar and that an old answer starts nothing |

Origin: fork-changed (late-calendar-auto-record)

### Related

- [Scheduled meeting reminders](#scheduled-meeting-reminders) - Reminds about a meeting before the recording starts
- [Auto-record detected meetings](features--meeting-detection-detected-meetings.md#auto-record-detected-meetings) - Auto-records a detected call instead of a calendar event

---

## Default join action

Use this to choose which of the three meeting actions the primary button of the meeting panel arms. You set it in Settings, on the "Notifications" pane under "When a meeting starts", in the "Default action" row. The stored action is used by the calendar notification panel and by the upcoming cards of the Today band on the Meetings page and its folded header.

### How it works

#### The three actions

- `MeetingJoinDefaultAction` holds `joinAndRecord`, `joinOnly` and `recordOnly`.
- `buttonLabel` gives the labels "Join & transcribe", "Join only" and "Transcribe only".
- `symbolName` gives the icon of each action.
- `glyph` gives the same sign to the Join buttons of the Calendar page: a camera for Join & transcribe, an open arrow for Join only and a waveform for Transcribe only, so a join that records nothing shows no microphone.
- Transcribe only wears the waveform of a meeting, in the prompt's menu as on Meeting now and the Meetings menus.
- `fallback` is `joinAndRecord`.
- `meetingJoinDefaultAction` on `AppConfig` starts from it, so an install without a saved value keeps "Join & transcribe".

#### The resolved action

- `resolved` picks the action that the prompt can run, from the two availability flags the panel passes.
- A prompt without a join link falls back to `recordOnly`, because a calendar event without a meeting link can still be transcribed.
- `availableAlternatives` returns the other actions that the prompt can run. The panel puts them behind the chevron next to the primary button.
- An empty list leaves a plain single button.
- `MeetingNotificationController` arms the primary button with the resolved action and runs the handler for it.

#### The Today band

- On the Meetings list, `eventPrimary` (`TodayEventPrimary.resolve`) makes the resolved action the primary action of an upcoming card with a meeting link while nothing records.
- Its label shows on the card and in the action bar with the Return key. The other two sit in the action panel.
- While a recording runs or starts, `TodayEventPrimary` keeps the part of the default that does not record.
- That part is "Join only" for the "Join & transcribe" and "Join only" defaults.
- For a "Transcribe only" default it is "Add to meetings".
- The row's caption in Settings reads "Used in notifications and on Today's upcoming meetings." under Transcribe only and adds "Joining in another browser? Choose Transcribe only." under the two joining defaults.
- Each one goes to the controller through `performJoinAction`.
- The value is saved in the config under `meeting_join_default_action`.

#### The Google account in a Meet link

- A Google Meet link opens under the Google account of the meeting, not under the first account the browser is signed in to.
- `MeetingJoinLink` puts that address in the link.
- It comes from the person's own guest entry, else from the calendar or the connected Google account.
- When one meeting stands in a work and a private calendar, the work address goes first.
- The detail panel's Join button and the Today cards use the same link.

### Limits

- While a recording runs or starts, the panel lists no action that would start a second recording.
- Links of other call apps are opened unchanged, and so is a Meet link whose event names no address.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-join-default-action.swift` | Code | line 10: MeetingJoinDefaultAction declares the three actions, their labels and the fallbacks |
| `native/sources/native-app/meeting-join-link.swift` | Code | Puts the Google account of the meeting in a Meet link before it opens |
| `native/sources/native-app/meeting-notification-controller.swift` | Code | line 92: show arms the primary button and fills the chevron dropdown |
| `native/sources/native-app/meetings-view.swift` | Code | line 920: eventPrimary arms an upcoming card and the folded Today header with the resolved action |
| `native/sources/native-app/meetings-today-overview.swift` | Code | line 568: TodayEventPrimary picks the card's action from the default and the recording state |
| `native/sources/native-app/models.swift` | Code | line 2246: meetingJoinDefaultAction stores the chosen action |
| `native/sources/native-app/settings-definitions.swift` | Code | Declares the `meeting_join_action` menu labelled "Default meeting join action" |
| `native/sources/native-app/settings-view.swift` | Code | Renders the "Default action" row in the "When a meeting starts" section of the "Notifications" pane |
| `native/tests/transcriber-tests/meeting-notification-controller-tests.swift` | Test | Checks the resolved action, the dropdown alternatives, the labels and the saved default |
| `native/tests/transcriber-tests/meeting-join-link-tests.swift` | Test | Checks the account in a Meet link, the order of accounts and that other links stay |
| `native/tests/transcriber-tests/meeting-detail-chrome-tests.swift` | Test | Checks an upcoming card's action and alternatives with and without a recording running |

Origin: upstream

### Related

- [Scheduled meeting reminders](#scheduled-meeting-reminders) - Shows the reminder panel that carries this button
- [Meetings with a link only](features--meeting-detection-calendar.md#meetings-with-a-link-only) - Decides which events with a link reach the calendar surfaces

---

## Upcoming meetings in the menu bar

Use this to see the coming calendar meetings grouped in the menu bar, with the time of each event and a submenu to record it or hide it. You open the Skilled Transcriber menu from the menu bar. The list sits above the menu commands and is absent when no event is coming up.

### How it works

#### Menu content

- `StatusBarController` rebuilds the menu each time it opens through `makeRootSections`, which `openStatusPanel` calls.
- `makeRootSections` reads `visibleUpcomingCalendarEvents` from `AppState` and passes the events to `upcomingSections` whether the list is empty or not.
- It then composes the recording rows and the usual commands in `StatusPanelMenu.sections`.
- `upcomingSections` drops the events that have already started and sorts the rest by start.
- The events that start within the coming hour share one header that reads "Starts in" followed by the time left.
- Later events are grouped by day under a "Today", "Tomorrow" or date header.
- A row shows the event title and its start and end time.
- Each row carries a submenu.
- "Record meeting" starts a recording for the event.
- "Hide from Today" hides the occurrence from the Today band of the Meetings page and from reminders without deleting the calendar event.

#### Menu bar title

- `updateMenuBarTitle` writes the menu bar title.
- With `showNextMeetingInMenuBar` on, it takes the first visible event that starts before the end of the day, shortens a long title and adds the time left while the start is within the hour.

### Limits

- Each day group shows only its first events.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/status-bar-controller.swift` | Code | line 406: upcomingSections groups the events and builds their page rows |
| `native/sources/native-app/app-state.swift` | Code | line 426: visibleUpcomingCalendarEvents filters the cached events for the list |
| `native/sources/native-app/models.swift` | Code | line 2395: showNextMeetingInMenuBar stores the menu bar title switch |
| `native/sources/native-app/settings-definitions.swift` | Code | Declares the `show_next_meeting` toggle labelled "Show next meeting in menu bar" |
| `native/sources/native-app/settings-view.swift` | Code | Renders the "Show next meeting in menu bar" row in Settings |
| `native/tests/transcriber-tests/google-calendar-tests.swift` | Test | Checks which events `visibleUpcomingCalendarEvents` keeps for the calendar surfaces |

Origin: upstream

### Related

- [Meetings with a link only](features--meeting-detection-calendar.md#meetings-with-a-link-only) - Hides events without a join link from this list
- [Upcoming meetings window](#upcoming-meetings-window) - Sets how far ahead the list reads events
