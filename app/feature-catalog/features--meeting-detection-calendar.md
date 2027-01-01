---
title: "Skilled Transcriber app: MEETING DETECTION"
description: "Feature catalog for the MEETING DETECTION category of the app skill."
version: 1.1.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "calendar monitoring"
  - "calendar monitor"
  - "read calendar events"
  - "calendar attendees"
  - "calendar access"
  - "allow calendar access"
  - "calendar permission"
  - "full calendar access"
  - "include or hide calendars"
  - "disabled calendars"
  - "choose calendars"
  - "calendar include hide"
  - "google calendar account"
  - "connect google calendar"
  - "google calendar sign in"
  - "google oauth calendar"
  - "meetings with a link only"
  - "only show events with a meeting link"
  - "hide events without a meeting link"
  - "calendar meeting link filter"
---

# Skilled Transcriber app: MEETING DETECTION

## Calendar monitoring

The app reads events and attendees from the calendars that macOS Calendar exposes for meeting detection and upcoming meetings.

A person meets the result in meeting titles, the upcoming meetings list and saved participants after granting Calendar access. The monitor runs when the onboarding choice includes meetings or when a meeting feature needs calendar data.

### How It Works

`start` on `CalendarMonitor` proceeds only when `canConfirmMissingEvents` is true, which means the app has full Calendar access. Its default `requestAccess` closure calls `requestFullAccessToEvents` and a granted start registers for `.EKEventStoreChanged`. When EventKit reports a change, `onCalendarChanged` lets the controller refresh the calendar list, the upcoming events, the pending attendee data and meeting detection.

`upcomingEvents` on `CalendarMonitor` creates a fresh `EKEventStore`, queries from now to `endDate` on `UpcomingMeetingsWindow`, skips all-day events and builds a `UnifiedCalendarEvent` for each event. Each event carries its calendar, occurrence identity, meeting link from `extractMeetingURL` and attendees. The result drops hidden calendars and sorts by start date.

`CalendarMonitor` resolves the participants for a saved occurrence with `attendees` from a fresh store and skips resource and room participants. `CalendarAttendee` values are deduplicated by email address or calendar identifier. The controller uses the attendees of the listed meeting when it can, which are those of the Mac's copy and of the connected account's copy together, and calls `attendees` otherwise.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/calendar-monitor.swift` | Shared | line 116: CalendarMonitor reads events, attendees and available calendars |
| `native/sources/native-app/controller.swift` | Handler | Starts the monitor and refreshes calendar data on a change |
| `native/sources/native-app/upcoming-meetings-window.swift` | Shared | `endDate` bounds the upcoming event query |
| `native/sources/native-app/google-calendar-client.swift` | Shared | `UnifiedCalendarEvent` holds the event, occurrence and attendee values |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/calendar-monitor-lifecycle-tests.swift` | Automated test | Covers authorization, repeated starts and stops and stale callbacks |
| `native/tests/transcriber-tests/google-calendar-tests.swift` | Automated test | Covers the `findMeetingURL` extraction of meeting links |

### Related

- Origin: upstream
- [Calendar access](#calendar-access) - Requests and reports Calendar access
- [Include or hide calendars](#include-or-hide-calendars) - Chooses which calendars supply meetings

## Calendar access

The app asks for full macOS Calendar access and shows whether that access is allowed.

A person meets it in the "Calendars" row under Settings > Privacy > Permissions and in the "Calendars on this Mac" card under Settings > Calendar > Your calendars. Onboarding asks in its calendar step. The background calendar monitor starts only when access is already granted, so it never prompts on its own.

### How It Works

`CalendarPermissionState` in `calendar-integration-views.swift` holds the macOS authorization status for onboarding, the Calendar pane and the Privacy permissions row. `granted` is true once macOS reports full access and `canRequest` is true only while macOS has not answered, so a status read never prompts. A request asks through `requestFullAccessToEvents`. `calendarAccessDidChange` on the controller then syncs the calendar monitor and refreshes the calendars and the upcoming events.

The "Calendars" row under Settings > Privacy > Permissions carries the description "Used to show upcoming meetings and reminders." It reads "Granted" beside a small green dot while access exists. Without access the row offers a button titled "Grant" while macOS can still ask and "Open System Settings" once it cannot, beside an arrow button whose help reads "Open in System Settings". Both open the Calendars pane of Privacy & Security. The "Calendars on this Mac" card under Settings > Calendar > Your calendars shows the same state either as "Access granted" with a check or as a notice that reads "Calendar access is off. Allow it to show meetings from calendars on your Mac." while macOS can still ask and "Calendar access is off in macOS." once it cannot, with the action "Allow access" or "Review access". The Settings screen rereads the state when a pane is selected, when the app becomes active and on first display.

The Calendar page reads the range it shows from the same calendars and accounts with the same filters. It holds its own answers apart from the upcoming lists, so reminders and automatic recording keep the window chosen in Settings. A source that cannot be read names itself on the page, and the recorded meetings still show.

Onboarding includes a calendar step titled "Bring in your calendar" when the setup is for meetings. Its "Calendar access" row reads "Allowed", "Off" or "Waiting for macOS" and offers "Allow access" while macOS can still ask or "Open Settings" once it cannot. A grant calls `calendarAccessDidChange`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/calendar-integration-views.swift` | Shared | line 44: CalendarPermissionState holds the authorization status and requests access, and `CalendarMacCard` draws the "Calendars on this Mac" card |
| `native/sources/native-app/settings-view.swift` | Handler | Shows the "Calendars" row under Privacy > Permissions and the "Calendars on this Mac" card under Calendar > Your calendars |
| `native/sources/native-app/onboarding-view.swift` | Handler | Shows the "Calendar access" row in the calendar step and handles its action |
| `native/sources/native-app/controller.swift` | Handler | `calendarAccessDidChange` syncs the monitor and refreshes the calendar data after a grant |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/calendar-permission-state-tests.swift` | Automated test | Covers permission reads, explicit requests, denied states and refresh tracking |

### Related

- Origin: upstream
- [Calendar monitoring](#calendar-monitoring) - Reads events and attendees from the local calendar
- [Include or hide calendars](#include-or-hide-calendars) - Chooses which calendars supply meetings

## Include or hide calendars

A person chooses which calendars supply meetings and hides the other calendars from the meeting lists.

The choices sit under "Your calendars" in the "Calendar" section of Settings after calendar access is granted. The app stores hidden calendar identifiers in `disabledCalendarIDs`. Connected Google and Microsoft accounts use the same include switch per account.

### How It Works

`calendarSourcesControl` groups the calendars by account source. Each calendar has a checkbox button with the accessibility value "Included" or "Hidden". Pressing a button calls `updateDisabledCalendar` and sends the change through `setSettingFromUI`. The per-calendar setting adds or removes the ID in `disabledCalendarIDs` and refreshes the upcoming calendar events.

The filter drops an event when its `calendarID` is in the set. An event with no calendar ID passes through. `upcomingEvents` on `CalendarMonitor` applies the filter to EventKit events, and `refreshUpcomingCalendarEvents` passes the same hidden calendar IDs to `CalendarAccountLoop` so disabled account calendars are skipped too.

When every calendar is hidden, the upcoming list can be empty. The settings list still shows each calendar so a person can turn it back on. The Calendar page lists every calendar under its own stored choices: one turned off here stands hidden in the column with the same eye and can be shown on that page, which never turns it on here — the reminders, the automatic recording, the join prompts, the week strip, the notifications and this Settings list keep reading `disabledCalendarIDs` alone.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Shared | line 2401: disabledCalendarIDs stores hidden calendar IDs in the app config |
| `native/sources/native-app/settings-view.swift` | Handler | `calendarSourcesControl` draws the calendar buttons and sends each change |
| `native/sources/native-app/settings-definitions.swift` | Handler | Defines a per-calendar setting with "Included" and "Hidden" choices |
| `native/sources/native-app/calendar-monitor.swift` | Shared | `upcomingEvents` filters events from hidden calendars |
| `native/sources/native-app/google-calendar-client.swift` | Shared | `filter` on `UnifiedCalendarEvent` drops hidden events |
| `native/sources/native-app/controller.swift` | Handler | `refreshUpcomingCalendarEvents` passes the hidden IDs to the calendar query |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/disabled-calendar-filter-tests.swift` | Automated test | Checks the per-calendar filter for empty, matching, unknown and missing calendar IDs |

### Related

- Origin: upstream
- [Calendar monitoring](#calendar-monitoring) - Reads events and attendees from the local calendar
- [Upcoming meetings window](features--meeting-detection-scheduled-meetings.md#upcoming-meetings-window) - Sets how far ahead meetings are listed

## Google Calendar account

The Google Calendar account layer signs in with OAuth and keeps access and refresh tokens in the credential vault.

The calendar account layer signs Google and Microsoft accounts in with OAuth and keeps their tokens in the credential vault. Settings, Calendar tab, under Your calendars shows a Calendar accounts card: Connect Google and Connect Microsoft in its header, one row per connected account with a Show box, the address and provider, and Can edit with Make view only or View only with Allow editing, and a Microsoft Graph setup row that folds the client ID field with **Open app registrations** and says Configured or Not configured. Allow editing first opens a consent card inside the row that names the account and the provider, with Cancel and Continue. Showing an account's calendars and editing on it are separate choices. The Calendars section opens with an intro line and an **Add event** button, whose form takes the place of both cards until it is saved or cancelled. Its dates name their weekday, and **Add end date** in the Date row shows a second date for an event that ends on another day. A Calendars on this Mac card below carries Manage accounts and Open Calendar and, while macOS access is off, a warning notice with Allow access or Review access. The connected accounts feed the upcoming events through the account loop, and the events listed under the Mac card open their details, the answer to an invitation, Edit and Delete in place.

### How It Works

`load` on `GoogleCalendarCredentials` reads `google-oauth.json` from the app bundle first, then a development copy in the user config folder. The file supplies `client_id`, `client_secret` and `verified`. Without that file `isAvailable` is false and `signIn` throws the error "Google Calendar credentials not configured".

`signIn` makes a PKCE verifier and challenge, starts a loopback listener on the port in `redirectURI`, opens the Google authorization page and waits for the redirect for `callbackTimeoutSeconds`. The request asks for the read-only calendar events scope unless write consent is on. The manager compares the returned state with the expected value and answers the browser with "Sign-in failed" on a mismatch. A valid code leads to the token exchange and to a page that reads "Google Calendar connected".

Tokens go to `CredentialFileMigration` under `access_token`, `refresh_token` and `expires_at`, and the older `google-calendar-auth.json` file is migrated into the vault. `validAccessToken` returns the stored token while it is still valid and refreshes an expired one. Without a readable `expires_at` it returns the stored token as it is. `signOut` deletes the stored tokens. `isVerified` reports the `verified` flag of the credentials.

`connectGoogleCalendarAccount` runs `signIn`, reads the primary calendar address and adds a `CalendarAccount` to `CalendarAccountStore`. `connectMicrosoftCalendarAccount` runs `MicrosoftCalendarAuth.signIn` with the PKCE loopback listener, reads the account address from Graph, saves the tokens under the account id and adds the account. `MicrosoftCalendarAuthSettings` reads the client id from `microsoftCalendarClientID`, which the Settings field writes. The PKCE generator checks the random source status and aborts the sign-in on failure, and the loopback callback escapes the error parameter before it enters its HTML page.

`refreshUpcomingCalendarEvents` shows the macOS calendar events first, together with the account events it already knows, and asks the accounts. `CalendarAccountLoop` asks every enabled account at the same time and hands over each answer as it arrives, so an account whose server stalls holds back neither the Mac's own meetings nor another account's. `CalendarAnswers` keeps the last good answer of the Mac and of each account with the time it was asked for. A read that fails or times out records its error and changes nothing else, and when only some calendars of an account fail, those keep their events. A good answer without events removes them. A late answer counts unless a newer good one has already arrived or an event changed in the app after it was asked for. A calendar read gives up after 20 silent seconds.

An answer covers a range of days, so a meeting that moved out of it is only missing. `CalendarAnswers.missing` names what a calendar held before and leaves out now, and `CalendarAccountFetchResult.follow` asks the account for each of those events by its ID, at most 20 at a time. `CalendarReader.currentEvents` does the same for macOS Calendar. A moved event tells its new time, so its old time is over on every calendar. A deleted one is gone from that calendar only. When the question fails the event leaves the list and is asked for again with the next answer. When a whole series moves within the range, its new events take the place of the old ones.

`CalendarMeetings.decide` turns those answers, the time and the stored keys into the list and the meetings the app may act on. It has no clock, network or state of its own. Copies are one meeting when they share the provider's ID, or their title and a start within five minutes, or when one repeats a time another calendar has taken back. Two entries in one calendar are always two meetings, also when they share a title and a time and also when a third calendar holds a copy between them. Each entry then finds its own copy: the one it was known with before, then the same link, then the nearest start. The meeting keeps the ID it was first shown under for as long as that copy is there, with the Mac's copy first when several are new. Whichever copy is shown, the listed event has the people of the Mac's copy as well as its own. The newest calendar answer that changes the meeting's time or title sets it. A calendar merely repeating an older time does not move it back. The prompt, overlay and automatic recording checks run after each answer and act only on a meeting that is not hidden and that a source vouches for with an answer of at most 150 seconds old. An older one stays in the list. `CalendarMeetingKeys` remembers each meeting with its entries and what was hidden, dismissed, snoozed, prompted, handled or recorded, for every copy of it at once and never for its namesake. Switching an account off removes its meetings before anything is read again. Microsoft accounts read through `MicrosoftCalendarClient.fetch` with the Graph transport and token provider. Google accounts read through `GoogleCalendarClient.fetchCalendarList` and `fetchUpcomingEvents`. `GoogleCalendarClient.parseEvent` fills guests, the user response, organizer, write permission, location, notes, link and recurrence, and `GoogleCalendarClient.parseCalendarListEntry` keeps the calendar access role.

`GoogleCalendarWriteClient` and `MicrosoftCalendarClient` send edits, deletes, responses and new events for an account whose write consent is on and refuse every write with `CalendarClientError.writeNotConsented` when it is off. Editing Google events is not yet tested with a real account. `CalendarEventForms` holds which form is open, one at a time. `CalendarEventFormCard` draws the new or edit form with a labelled row each for the title, starts, ends, location and notes, a typed time beside each date through `CalendarTimeEntry`, the destination calendar named on the save button and warning notices that carry the error of a refused save, and on the edit form the save button reads Try again once a save has failed. Text still being typed in a date or time field counts when the button is pressed, through `CalendarTypedDates`, and text that cannot be read keeps the form open with a notice instead of sending the old time. A typed end before the start turns the button off and says so in the same moment. `CalendarAccountEvents` lists the upcoming account events with their details, RSVP and confirm delete. `calendarEventChanged` puts a saved, answered or deleted event in that list at once and reads the calendars again, as switching an account on or off and connecting one do. `CalendarRoutingEditingClient` sends a new event to the client that owns the selected account.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/google-calendar-auth-manager.swift` | Shared | line 36: GoogleCalendarAuthManager runs the sign-in, the refresh and the token storage |
| `native/sources/native-app/google-calendar-credentials.swift` | Shared | line 8: GoogleCalendarCredentials loads the client values from the bundled file |
| `native/sources/native-app/google-calendar-client.swift` | Shared | line 149: GoogleCalendarClient reads calendar events with the access token |
| `native/sources/native-app/microsoft-calendar-client.swift` | Shared | `MicrosoftCalendarClient` reads Graph calendars and events and sends consented writes |
| `native/sources/native-app/microsoft-calendar-auth.swift` | Shared | `MicrosoftCalendarAuth` runs the PKCE loopback sign-in, token refresh and token storage |
| `native/sources/native-app/calendar-client.swift` | Shared | `CalendarAccountLoop` asks the enabled accounts together and hands over each answer or failure as it arrives |
| `native/sources/native-app/calendar-meetings.swift` | Shared | `CalendarAnswers` keeps what each calendar last said and `CalendarMeetings` decides what is shown and what may be acted on |
| `native/sources/native-app/calendar-event-editing.swift` | Handler | `CalendarEventPopover` and `CalendarNewEventPopover` draw the event cards inside the page, and `CalendarTimeEntry` reads typed times. Invalid dates disable Add while leaving the form editable. A failed save keeps the draft. Provider refresh and local calendar access have separate status lines |
| `native/sources/native-app/calendar-integration-views.swift` | Handler | `CalendarAccountsControl` lists and connects accounts, `CalendarEventForms` keeps one form open and `CalendarAccountEvents` lists the account events |
| `native/sources/native-app/controller.swift` | Handler | `refreshUpcomingCalendarEvents`, `connectGoogleCalendarAccount`, `connectMicrosoftCalendarAccount` and the editing client factory wire the accounts into the app |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/credential-migration-tests.swift` | Automated test | Checks that the stored Google tokens migrate into the vault and that sign out removes them |
| `native/tests/transcriber-tests/google-calendar-tests.swift` | Automated test | Checks the event parsing, people fields and the choice of the event for a detected call |
| `native/tests/transcriber-tests/calendar-meetings-tests.swift` | Automated test | Checks the merge and the decision with a named test per earlier fault and thousands of random sequences of answers, failures and changes |
| `native/tests/transcriber-tests/microsoft-calendar-client-tests.swift` | Automated test | Checks the Graph read and write fixtures, the PKCE loopback auth and the missing organizer default |
| `native/tests/transcriber-tests/calendar-account-loop-tests.swift` | Automated test | Checks the account loop, consent, the editing round trips and the controller account wiring |

### Related

- Origin: upstream
- [Calendar access](#calendar-access) - Grants macOS calendar access, which the app's calendar list uses
- [Calendar monitoring](#calendar-monitoring) - Builds the calendar event list the meeting features read

## Meetings with a link only

The meeting link filter hides calendar events that have no join link from the calendar surfaces while the cached event list keeps them.

A person sets it in Settings, on the "Meetings" pane under "Calendars", with the "Only show events with a meeting link" switch. The switch starts on. It governs the reminders, the prompts and the lists; the Calendar page keeps its own switch, Events without a meeting, under the page's own stored key, and no longer follows this setting. A person who turned this setting off before starts with the page's switch on, so their page keeps showing what it showed.

### How It Works

`updateCalendarMeetingLinkFilter` writes `calendarMeetingLinksOnly` through `updateConfig`, then refreshes the status bar menu and the meeting monitor with the `calendarChanged` trigger. `visibleUpcomingCalendarEvents` on `AppState` reads the cached `upcomingCalendarEvents` and drops the all-day events and the events in `hiddenCalendarEventIDs`. While the setting is on it also drops the events that carry no `meetingURL`. The cached list itself is not changed.

The menu bar section built by `upcomingSections` and the Today band of the Meetings page both work from the filtered list. Scheduled prompts and auto-record read the unfiltered cache and call `isJoinableMeeting`, which needs a link, so turning the filter off does not widen them. The Calendar page reads its own range through `calendarPageEvents`, which takes the page's own switch as its link filter with the keys that always show, so this setting no longer reaches the page.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/controller.swift` | Handler | line 3748: updateCalendarMeetingLinkFilter saves the switch and refreshes the calendar surfaces |
| `native/sources/native-app/app-state.swift` | Shared | line 426: visibleUpcomingCalendarEvents applies the link filter to the cached events |
| `native/sources/native-app/models.swift` | Shared | line 2617: calendarMeetingLinksOnly stores the switch |
| `native/sources/native-app/scheduled-meeting-notification-policy.swift` | Shared | line 218: isJoinableMeeting keeps the link requirement for prompts and auto-record |
| `native/sources/native-app/status-bar-controller.swift` | Handler | line 406: upcomingSections builds the status panel event sections from the filtered list |
| `native/sources/native-app/settings-definitions.swift` | Shared | Declares the `calendar_meeting_links_only` toggle labelled "Only show events with a meeting link" |
| `native/sources/native-app/settings-view.swift` | Handler | Renders the "Only show events with a meeting link" row in the "Calendars" section |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/google-calendar-tests.swift` | Automated test | Checks the filtered list, the kept cache and the unchanged prompt candidates |
| `native/tests/transcriber-tests/computer-use-settings-tests.swift` | Automated test | Checks that the setting persists both choices through the shared settings executor |

### Related

- Origin: upstream
- [Upcoming meetings in the menu bar](features--meeting-detection-scheduled-meetings.md#upcoming-meetings-in-the-menu-bar) - Lists the filtered events in the menu bar
- [Upcoming meetings window](features--meeting-detection-scheduled-meetings.md#upcoming-meetings-window) - Sets how far ahead the cached event list reaches
