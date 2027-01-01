---
title: "Skilled Transcriber app: MEETINGS LIBRARY"
description: "Feature catalog for the MEETINGS LIBRARY category of the app skill."
version: 1.2.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "today overview"
  - "today band"
  - "meetings of today"
  - "join and transcribe card"
  - "finished meetings disclosure"
  - "day timeline"
  - "week timeline"
  - "all activity"
  - "search activity"
  - "activity feed"
  - "timeline"
  - "load more results"
  - "paste to front app"
---

# Skilled Transcriber app: MEETINGS LIBRARY

## Today overview

The week timeline at the top of the Meetings page shows the days that hold meetings or calendar events, each as coloured lines. A busy day shows three blocks and a count that opens the day in Calendar. Today is its number in a filled circle. When the rest of this week holds nothing, the strip opens on the next busy week and rings its first busy day with a neutral circle. A coming meeting chosen on the timeline opens a panel under the strip with its join, capture mode and model choices. A live recording keeps one line under the week header. While no calendar can be read, one quiet line under the strip names the missing access with the Calendar page button.

The week timeline stands at the top of the Meetings page, above the folders list, in every scope and on an empty day or week. Day columns run Monday to Sunday, and the days without meetings are hidden from the start. Each column names its weekday and day number and holds its blocks in time order. A stored meeting shows once, in place of the calendar event that holds it. Today is its number in a filled circle, and no day takes another background for today. A columns button in the header shows all seven days and hides the empty ones again. While they are hidden, the busy days share the whole width evenly, today goes with its empty day, and a week without any meeting keeps all seven days. The choice is remembered. A second button hides the days before today in the week that holds it, off from the start and remembered like the first. Today always stays, a week wholly past or ahead keeps its days, and with both choices on and nothing left the strip shows today. One day only draws its blocks as capped cards with their folder line.

The week header names the week and its date range with a caret for the month picker on the left. On the right, pinned to the edge, stand the week arrows, Today, the empty-days button, the past-days button, Calendar and Timeline. Timeline carries a clock glyph and an eye while the week shows, a closed eye while it is folded, with the words Hide timeline or Show timeline beside it where the room allows. Under the header, one line stands only while a recording runs, with its clock and its capture mode and Stop. Folding the strip leaves the header title, Calendar and Timeline, and that line. Under the strip, one quiet line stands while no calendar can be read, and the fold folds it away with the strip.

### How It Works

`MeetingsWeekLogic.events` builds the blocks from the meeting rows of the store and the calendar events of `AppState.todayBandEvents`. A meeting that is recording counts as live while it runs, even when it started before midnight, unless it started more than 24 hours ago. `CalendarMeetings.isStored` decides whether a stored meeting already carries an event, so a recorded meeting does not show twice. `MeetingsWeekLogic.days` groups the blocks by day, shows the first three of a day and holds the rest behind a "+N" row. The "+N" row opens that day on the Calendar page. Each block is the shared meeting line in its row form, with a coloured line at its left edge in the colour of its folder and no plate at rest. A coming block stands at full colour. A past block stands at 55 percent in its folder colour, and one that is over and recorded stands grey: its time and title in the tertiary ink and its line in the tertiary ink at the same strength, so a meeting that was never recorded keeps its colour and the gap stays visible. The end time decides past, also for an event with no stored recording. A live block and a started coming block stand in coral. The folder name rides in the tooltip and the spoken label, so the colour never stands alone. A block with a call link and a join to come carries Join beside its whole title where both fit. Where they do not, the title takes the whole row at rest and Join lies over its end under the pointer, on the row plate. A click at rest on that end chooses the block, and the time and title never move. A click on a meeting block chooses the meeting in the tree, opens its folders and opens the panel under the strip. A click on a coming block opens its panel under the strip. Every block and day has a hover plate, and every block carries its meeting or event menu.

`MeetingsWeekLogic.openingWeek` chooses the week the strip opens on. While the rest of this week holds a block, it opens this week. Past that it opens on the next week that holds one and rings that week's first busy day with a neutral circle. The ring stands apart from today's filled circle, so the two marks never read as one. With no meeting or event still to come it opens this week and the list says "No meetings coming" as its first quiet line. The arrows and the month picker move the strip by whole weeks, and Today returns to the opening rule.

The month picker stands under the week label as a plate with the month name and its own arrows. Its grid runs Monday first. The chosen week wears one plate across its row, today wears a small coral dot, days outside the month are quiet, and the first busy day of a later week carries the open ring of a coming meeting. A pick moves the strip to that day's week and closes the picker. Escape, a click beside the picker and a second click on the week title close it too, and the caret beside the title turns up while it is open.

The line under the header stands only while a recording runs. It shows the title of the recording, its clock without pauses as the sidebar reads it, its capture mode menu and Stop. Stop asks through the shared warning first. A coming meeting keeps its choices in its panel and in the menu of its block. The panel holds Join & transcribe at the top under its facts, with the capture mode and the transcription models under it. Join follows the Settings join default from `TodayEventPrimary.resolve`, narrowed while another meeting records: a join default that would record offers Join only instead, and a record-only default offers Add to meetings. Joining is not guarded. The panel also stands the people and the folder as labelled lines, with Last time and the open tasks of the last meeting of the series under them, as the Calendar panel does. The panel stands under the timeline, beside the search row and the list, and the timeline keeps the whole page width. On a narrow page the open panel covers the search and list area under the week instead, and the list keeps its place under it.

The Timeline button folds the strip to its header and live line. The fold stands in Filter and in Actions as Hide timeline or Show timeline, with the same stored `meetingsTodayFolded` setting, so it stands after a restart. The hour axis, the row stops, the finished disclosure and the sideways scroll of the day band are gone. Finished meetings stand in the folders list below. While the app may not read the calendar, one quiet line under the strip says why coming meetings are missing, in the words of the Calendar page notice ("Calendar access has not been given", "Calendar access only allows adding events" or "Calendar access is off") with its button: Allow access asks macOS while it still asks, and Open System Settings opens Calendars in Privacy and Security after a refusal, both through `grantCalendarAccess`. The line never stands while the access is unknown (no read has landed) or given, also not while a connected account answers. The Settings switch for the calendar row turns it off, as it turns off the Calendar page row.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meetings-week.swift` | Handler | line 89: MeetingsWeekLogic holds the week rules and the opening week choice |
| `native/sources/native-app/meetings-week-view.swift` | View | The strip: header, picker, day columns, blocks and "+N" |
| `native/sources/native-app/meetings-today-overview.swift` | Handler | TodayOverviewLogic builds a day's cards and TodayCardActionLogic resolves their actions |
| `native/sources/native-app/design-system/molecules/event-card.swift` | Shared | line 449: TranscriberEventCard draws one event in its card form with its second line, its length bar and its trailing action, and in its grid and row line forms. The week blocks use its row form |
| `native/sources/native-app/design-system/molecules/pane-divider.swift` | Shared | The panel edge pull of packet 144 stands beside the list, not on this strip |
| `native/sources/native-app/today-card-action.swift` | Handler | The card action resolution and the stop warning |
| `native/sources/native-app/folders-page.swift` | Handler | The strip stands over the list and keeps the whole page width. The coming panel stands under it and holds join, capture mode and models |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meetings-week-tests.swift` | Automated test | Checks the Monday week, the opening week and its ring, nothing coming, the day overflow, the short range, the column width, the stored dedup and the live and interrupted kinds |
| `native/tests/transcriber-tests/meetings-list-layout-tests.swift` | Automated test | Checks the row action for every card state and the stop warning presenter |
| `native/tests/transcriber-tests/today-band-tests.swift` | Automated test | Checks the day overview, the count line, the next meeting line and the calendar access states |

### Related

- Origin: fork-added (raycast-layout-pilot)
- [Meetings screen](features--meetings-library-meetings-list.md#meetings-screen) - The Meetings page the strip stands on
- [Meetings list keyboard and actions](features--meetings-library-meetings-list.md#meetings-list-keyboard-and-actions) - Keyboard selection, the action bar and the action panel
- [Default join action](features--meeting-detection-scheduled-meetings.md#default-join-action) - The join default action an upcoming block runs

## Meetings activity feed

The Meetings page's activity scope shows meetings and dictations in one day-grouped keyboard list of one-line rows, with search, filters and a gray line of figures. It replaced the Timeline page.

A person opens it from the scope menu right of the Meetings search field, under "Activity", or from "Activity type" in the Command-K panel. The sidebar has no Timeline row, and a name saved or typed for the Timeline opens Meetings.

### How It Works

The scope menu's "Activity" section lists "All activity" and "Dictations". Choosing one shows the feed in the Meetings page and the chip reads its name; "All meetings", a folder or a source in the same menu, or "Meetings" under "Activity type", goes back to the meetings list. The choice is kept for the session in `AppState.meetingsActivity`, so a meeting opened from the feed goes back to the feed. The Dictations page stays the dictations' own page, with voice notes, app formatting and its notices.

The first row is the path, Meetings and then the activity on screen. Meetings leads back to the list as it was left, and Command-[ and Command-] step through the pages. Under it stands the bare search bar with the placeholder "Search activity…" and the Meetings scope chip. The text typed there is the Meetings search text, so it survives a switch between the meetings and the feed. A gray line under it reads the figures, such as "6 day streak  18.2k words dictated  142 avg WPM  41 meetings" with the figures in white; each figure opens its Insights section, and the Insights header, the action bar titled "Insights", draws no back link. Escape returns to the page Insights was opened from. The same line carries the origin picker, the target application menu, the "Privacy" switch bound to `private_mode`, the compact size of `TranscriberSwitchStyle`: a Slate track with an Ash knob while off and a green track with a white knob while on, and the date menu with "All time", "Last 2 days", "Last week", "Last 2 weeks", "Last month" and "Last 3 months". With private mode on, a note under it reads "Only meetings and their recordings are saved on this Mac."

The list groups rows by day under "Today", "Yesterday" or a date such as "Thursday, 9 October". Every row is one 36 point line in the grammar of a meetings row: an icon that names the kind, the text as the title, then the gray accessories on the right ending with the start time in tabular figures. A meeting is drawn exactly as the meetings face draws it, from the same `MeetingsListLogic` builders: its status glyph (a waveform when done, a record circle while recording, a pause glyph while paused, an hourglass while processing), a coral "Recording", amber "Paused", gray "Starting", amber "Interrupted" or amber "Processing" tag, its folder, a search's match count, its day and time in one column and the length ("25m"). Other kinds take a microphone for a dictation, a tape for a voice note and a pointer for a computer-use command, with at most one gray tag such as the app before the time. A row has no buttons of its own. The rows and the line of figures stop at 1240 points. An empty feed reads "No matches" with "Clear filters" under a search or a filter, else "No activity yet", and a search that failed offers "Try again".

Up and down move the selection from the search field or from no field. Return copies a dictation, and the action bar shows "Copied". On a meeting it opens the meeting page in Meetings through `showMeetingDocument`, with the full meeting page, its path and page actions and no separate meetings column. Escape goes back to the feed, and a part of the path opens that place of the Meetings library. Command-Return pastes the text into the app that was in front before Skilled Transcriber: Skilled Transcriber hides, waits for that app and pastes with the paste shortcut of the dictation settings. Command-Y shows the full text or the computer use trace under the row. Control-X deletes a dictation behind a confirmation. Escape closes the composer first and then clears the search. Command-K opens the action panel with those actions and, under "Activity", "Ask about activity" (Command-J), "Activity type" (the scope submenu whose choices are Meetings, All activity and Dictations), "Date range", "Open insights" and the iCloud sync entry. A right click on a row offers the row's actions too. None of these keys belongs to a menu item. The meetings list's own Command-K gains "Activity type" and "Open insights" beside its "Ask about meetings", "Date range" and iCloud sync entries. `MeetingsActivityActions` builds the shared ones for both faces.

The action bar heads the page, as its first row above the search bar: the scope's name and the item count on the left, then on the right, while the selected row has text, "Paste into Mail" with Command-Return, naming the app that was in front before this window as the Dictations bar does, or "Paste to front app" when none is known, the selected row's Return action, "Ask" with Command-J and "Actions" with Command-K. The composer folds behind Command-J as on the meetings list. A failed iCloud sync shows its Retry notice; the app formatting invitation stays on the Dictations page.

The search bar is the shared `TranscriberSearchBar`: only the caret on focus, no focus ring or border. The search waits 150 milliseconds, calls `searchTimeline` with the scope's activity name, shows `searchLimit` rows (50 at first) and offers "Load more results" for the next 50. `DictationStore.timelineSearch` keeps the entries that hold the typed text, then reads how often the search matches in each kept entry in one query of the global search index, so each row ends its gray accessories with the count global search shows, such as "2 matches", and the bar shows the total after the field, with no scan per row as the list draws. One kind always asks the store; "All activity" without a search reads the loaded rows. A changed query or scope resets the page size. Without a search, an end marker loads the next page.

A failed recording stands folded until its caret is pressed, and the list keeps its day heading and one row.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/activity-feed-view.swift` | Handler | line 24: ActivityFeedView declares the search row, the figure line, the day-grouped rows and the bar content |
| `native/sources/native-app/meetings-view.swift` | Handler | line 776: scopeMenu lists the activity scopes beside the folders and sources |
| `native/sources/native-app/meetings-list-layout.swift` | Shared | line 1240: MeetingsActivityScope names the scopes and the activity each asks the store for |
| `native/sources/native-app/meetings-list-layout.swift` | Shared | line 1273: MeetingsActivityActions builds Ask, Show activity, Date range and Open insights for both faces |
| `native/sources/native-app/app-state.swift` | Shared | line 11: DashboardTab.restored opens Meetings for a stored or typed Timeline name |
| `native/sources/native-app/activity-list-layout.swift` | Shared | line 14: ActivityShortcuts names the list keys |
| `native/sources/native-app/activity-list-layout.swift` | Shared | line 75: ActivityListLogic builds one row per activity and groups rows by day |
| `native/sources/native-app/activity-list-layout.swift` | Shared | line 447: ActivityActionLogic lists the actions of a row |
| `native/sources/native-app/activity-list-layout.swift` | Shared | line 533: ActivityKeyLogic routes the list keys |
| `native/sources/native-app/activity-list-layout.swift` | Shared | line 580: ActivityStatsLogic writes the figures of the gray line |
| `native/sources/native-app/activity-list-layout.swift` | Shared | line 605: ActivityNotice picks the notice of the action bar |
| `native/sources/native-app/activity-list-components.swift` | Shared | line 17: ActivityListModel keeps the selection, the panel, the toast and the delete confirmation |
| `native/sources/native-app/activity-list-components.swift` | Shared | line 158: ActivityRowView draws one row and its details |
| `native/sources/native-app/controller.swift` | Handler | `searchTimeline`, `loadMoreTimelineEntries`, `filterTimeline` and `pasteToFrontApp` fill, filter and paste |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | `timelineEntries` reads dictations and meetings rows |
| `native/sources/transcriber-core/storage-models.swift` | Shared | `TimelineEntry` defines the row cases |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meetings-activity-tests.swift` | Automated test | Checks the scopes and their store names, the moved Command-K entries, the stored and typed Timeline names, a saved sidebar order that names the Timeline, the View menu and the Insights return |
| `native/tests/transcriber-tests/activity-list-layout-tests.swift` | Automated test | Checks the rows and accessories, the actions per kind, the keys against the app menu, the figures and the notice with its saved dismissal |
| `native/tests/transcriber-tests/meetings-navigation-tests.swift` | Automated test | Checks that a meeting opened from the feed opens in Meetings and keeps the feed's scope and filters, and that `TimelineSearchRequest` keeps rows for the same scope while the limit stays or grows |
| `native/tests/transcriber-tests/dictation-store-tests.swift` | Automated test | Checks `timelineEntries` search text and offsets |
| `native/tests/transcriber-tests/search-bar-tests.swift` | Automated test | Checks the counts `timelineSearch` returns and the count at the end of an activity row |

### 3b. DESIGN REVIEW UPDATE

The activity feed and the Meetings page share the Stats line family `TranscriberStatsLine`, `TranscriberPrivacyControl` and `TranscriberPrivacyNote`. The 12 point Privacy explanation hangs below the Privacy control from its trailing edge, appears on hover and focus before toggling even while Privacy is off, announces each change to VoiceOver while the note persists on. The action panel names its scope submenu `Activity type` with the current activity shown beside it and separates setup commands from the feed filters. Activity search rows mark matching text through the shared `TranscriberSearchHighlight`, with `TranscriberMatchCount` as the one count style. Proven by `MeetingsAreaDesignTests` and the re-taken render `14-meetings-activity`.

### Related

- Origin: fork-changed (raycast-layout-timeline-dictations)
- [Meetings screen](features--meetings-library-meetings-list.md#meetings-screen) - The Meetings page whose scope menu opens the feed
- [Insights](features--search-and-insights-insights.md#insights) - Shows the totals behind the figures
- [Dictations history](features--dictation-history.md#dictations-history) - The Dictations list, built from the same rows
- [Meetings list keyboard and actions](features--meetings-library-meetings-list.md#meetings-list-keyboard-and-actions) - The shared action bar, panel and composer
