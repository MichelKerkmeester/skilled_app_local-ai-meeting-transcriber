---
title: "Skilled Transcriber app: Meetings library, meetings list"
description: "Feature catalog for the meetings library category of the app skill."
version: 1.1.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "meetings screen"
  - "meetings list"
  - "open a meeting"
  - "meetings search field"
  - "meeting detail pane"
  - "privacy switch"
  - "stats line"
  - "hide past days"
  - "week strip past days"
  - "show past days"
  - "meetings list keyboard"
  - "action panel"
  - "command k actions"
  - "action bar"
  - "command j chat"
  - "meeting list filters"
  - "filter meetings by date"
  - "sort meetings"
  - "meeting source filter"
---

# Skilled Transcriber app: Meetings library, meetings list

[All features](feature-catalog.md) · [Meetings screen](#meetings-screen) · [Hide past days](#hide-past-days) · [Meetings list keyboard and actions](#meetings-list-keyboard-and-actions) · [Meeting list filters](#meeting-list-filters)

---

## Meetings screen

The Meetings screen is the one folders page of the app. You open it from the "Meetings" item in the sidebar, and a folder in the sidebar scopes the page to that folder.

### How it works

#### The page layout

- The action bar heads the page and names Meetings. In a scoped folder the bar goes back to Meetings before the folder glyph and name.
- The week timeline stands under the bar, described in [Today overview](features--meetings-library-today.md#today-overview).
- The tools row holds the search field, the meeting count with total length, a chip per set filter, Filter and New folder.
- The list below is the folders tree of [Folder browser](features--meetings-library-folders.md#folder-browser).
- A click on a meeting or folder opens the side panel beside the list, under the week timeline. A click on a coming block on the timeline opens its panel there too.
- The Filter menu also turns the page into an activity feed or the People directory, described in [Meetings activity feed](features--meetings-library-today.md#meetings-activity-feed) and [People directory](features--meetings-library-people.md#people-directory).

#### Search and filters

- The search field reads "Search meetings and folders…" unscoped, or "Search <folder>…" scoped, and narrows the tree to matches and the folders above them.
- While a word stands in the field, each meeting row ends its name with the count of matches the search index holds, and the field ends with the total over the filtered full list, with the person and date filters applied.
- The Filter menu holds the sort, the date range and the scope with folders, activity, sources and People. It also holds Privacy.
- A date range and a person stand as chips in the tools row, each with a cross that removes it.
- While privacy is on, its switch stands in the row alone. The list carries no note.
- New folder stands in the tools row and in Actions.
- Copy notes, Export and Ask are in the Actions panel. Ask also answers Command-J.
- An activity turns the page into the activity feed. Picking Meetings in the same menus returns.
- iCloud sync is the action panel's "Sync with iCloud" command, or "Set up iCloud sync…" while sync is off.

#### Meeting rows

- Each meeting row shows up to three of its people as initials avatars, state marks such as "Recording", "Paused", "Starting", "Interrupted", "Processing" or "Failed", the device tag of a synced meeting and an "N open" tag where tasks wait.
- "Interrupted" is a stored recording without an end that is not the one running now. Its menu says so and offers no Stop, Pause or Discard.
- While another meeting records, the menu names it and offers Open for it.

#### The side panel

- The side panel follows the chosen row.
- A meeting panel shows the title with its cross, the date, time, length and folder facts, Open meeting at the top, faces with the copy button, then the summary under its heading, the decisions and the action items, then any other section of the notes, drawn by the meeting page's own renderer with nothing cut off.
- A searched meeting reads there with the found words marked.
- A folder panel shows the folder facts of [Folder browser](features--meetings-library-folders.md#folder-browser).
- A bare address in a people line reads as the name in front of its at sign.
- The panel edge pulls between 240 and 560 points and stores its width under the preview width.
- On a narrow page the open panel covers the search and list area under the week. The week stays in sight over it.
- Closing the panel brings the list back at the same place.
- A click on a checkbox in the panel flips that line of the notes and saves it only while the stored text is the one that was read. A refused save keeps the stored text and says so.

#### The copy button

- The quiet copy button stands at the end of the faces line in the panel.
- A meeting without faces has no such line, and the button stands on the line of Open meeting.
- Its tooltip reads "Copy summary (⇧⌘C)" when the notes have a summary section, else "Copy notes (⇧⌘C)".
- It puts the meeting's summary on the pasteboard as markdown.
- The button shows a check for a moment, and the action bar names what was copied for three seconds.
- The Command-K panel action does the same with Shift-Command-C.

#### Keys and navigation

- The keyboard, the action bar and the action panel are described in [Meetings list keyboard and actions](#meetings-list-keyboard-and-actions).
- Return or a double click runs the selected row's primary action, "Open meeting", which calls `showMeetingDocument` and replaces the list with the meeting page.
- Escape closes the panel first, and on the meeting page goes back to the list while no text input holds the keyboard.

#### Lengths and empty states

- A meeting length reads in one short form everywhere, such as 25m or 1h 05m.
- While a search runs, a folder row states the count, the newest day and the length of the meetings shown under it, and a folder found by its name alone keeps its own figures.
- An empty list says why. A search without a match reads "No match" with "Clear search".
- An empty folder opens to no rows and its count stands at 0, with Start meeting and Import audio in Actions.
- Unfiled with everything filed reads the same no-match state only above its rows, which are none.
- With no meeting in the library, the area under the week shows the shared empty state: "No meetings yet" and "Record a meeting or use an audio file." with Start meeting and Import audio, both bordered.
- The search row, the column heads and the tree do not stand there, and the tree returns with the first meeting.
- An empty folder and a search with no match keep the states above.
- Dropping an audio file on the page calls `importAudioFileFromURL`.

#### Search highlighting

- The meetings area adopts the shared `TranscriberSearchHighlight` and `TranscriberMatchCount` styles.
- Meeting search highlights every occurrence in titles and in the panel, keeps the meeting total separate from the occurrence total and leaves the query focus in place while arrows move selection.
- Command-F opens the shared global search panel over the preserved draft.

### Limits

- There is no view switch and no All folders entry, because this page is the folders page.
- The legacy tabbed `SearchResultsView` route is not reached from Meetings.
- A saved recording draws no symbol. VoiceOver reads Saved recording, and the panel fact line says Recording saved where one stands.
- A Granola import shows no length.
- The copy button is dimmed when the meeting has no text yet.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/folders-page.swift` | Code | line 806: MeetingsView holds the one page in its foldersPage |
| `native/sources/native-app/folders-tree.swift` | Code | The tree rows, first use, scope and columns |
| `native/sources/native-app/folders-panel.swift` | Code | The folder panel facts |
| `native/sources/native-app/meetings-week.swift` | Code | The week strip rules |
| `native/sources/native-app/meetings-week-view.swift` | Code | The week strip |
| `native/sources/native-app/meetings-pane-metrics.swift` | Code | The panel width rules shared with other panes |
| `native/sources/native-app/meetings-reading-view.swift` | Code | The reading area of the panel and the copy button |
| `native/sources/native-app/meetings-reading-layout.swift` | Code | Note parts, open counts and the reading memory |
| `native/sources/native-app/meetings-view.swift` | Code | The meeting and folder actions, filters, scope and navigation helpers |
| `native/sources/native-app/design-system/molecules/stats-line.swift` | Code | TranscriberPrivacyControl binds the Privacy switch to `private_mode` |
| `native/sources/native-app/meetings-list-layout.swift` | Code | The folder location, summaries, stored sorts and row accessories |
| `native/sources/native-app/controller.swift` | Code | showMeetingsHome sets the selected folder and the route, and showMeetingDocument sets the selected meeting and the route |
| `native/tests/transcriber-tests/meetings-navigation-tests.swift` | Test | Checks that every way in lands on the one page, at the right folder or meeting |
| `native/tests/transcriber-tests/meetings-list-layout-tests.swift` | Test | Checks the row accessories, the text Copy summary takes and its fallback |
| `native/tests/transcriber-tests/folders-tree-tests.swift` | Test | Checks the tree, first use, scope and the date sort |
| `native/tests/transcriber-tests/meetings-week-tests.swift` | Test | Checks the week strip and the folder panel facts |

Origin: fork-changed (meetings-list-review)

---

## Hide past days

Hide past days gives the week strip of the Meetings and Folders pages to today and the days ahead, so the days that count keep their width. The choice starts off and is remembered.

### How it works

#### The button

- The week strip at the top of the Meetings page and of a folder on the Folders page shows the days of one week as columns.
- Late in the week most of the strip shows days that are over. Hide past days gives the whole strip to today and the days ahead.
- The choice stands as a button in the week header, beside Hide empty days, with a clock turned back as its mark.
- The words Hide past days or Show past days are its help and its spoken label. The same choice stands in Actions.
- The choice is remembered under the key `meetings.week.hidePastDays`.
- The days that stay share the width as before.
- The button says how many days it hid, as its spoken value: N days before today hidden.

#### The rule

- `MeetingsWeekLogic.shownDays` is the one pure rule. It drops the days before today when the week holds today, keeps a week wholly past or ahead whole, keeps today in every case, and falls back to today when both choices together leave nothing.
- `hiddenDayCount` counts what the choice hid.
- `MeetingsView` keeps the choice in `@AppStorage("meetings.week.hidePastDays")`, off by default.
- The week header of `MeetingsWeekView` draws the button beside Hide empty days and hands the toggled value to the strip.
- The Folders page reads the same stored choice for its own week strip and offers the same action in its Actions panel.

### Limits

- The days before today leave the strip only in the week that holds today.
- A week wholly past or wholly ahead keeps its days, so the strip is never empty. Today always stays.
- When Hide past days and Hide empty days together leave nothing, the strip shows today.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meetings-week.swift` | Code | line 185: shownDays drops the days before today only in the week that holds today |
| `native/sources/native-app/meetings-week.swift` | Code | line 89: MeetingsWeekLogic holds the pure rules of the week strip |
| `native/sources/native-app/meetings-week-view.swift` | Code | line 52: hidePastDays carries the choice into the week header and its button |
| `native/sources/native-app/meetings-view.swift` | Code | line 562: hidePastDays stores the choice under meetings.week.hidePastDays, off by default |
| `native/sources/native-app/folders-page.swift` | Code | line 2490: weekHidePastDaysAction offers the same choice in Actions |
| `native/tests/transcriber-tests/meetings-week-tests.swift` | Test | Checks this week, last week, next week, midnight, both choices together and a week that starts on Sunday |

Origin: fork-added (hide-past-days)

### Related

- [Meetings screen](#meetings-screen) - The Meetings screen whose week strip carries the choice
- [Today overview](features--meetings-library-today.md#today-overview) - The Today band above the same page

---

## Meetings list keyboard and actions

The Meetings list works from the keyboard. The arrow keys move a selection, Return runs its primary action and Command-K opens every action.

### How it works

#### Shared pieces

- The pieces are built once for every list screen. The Meetings list was the first screen to use them.
- A meeting page (see [Meeting detail view](features--meetings-library-meeting-detail.md#meeting-detail-view)), the activity feed of the Meetings page (see [Meetings activity feed](features--meetings-library-today.md#meetings-activity-feed)) and the Dictations list use the same bar, panel and composer.

#### Selection and search

- The selection walks the rows of the one tree in display order.
- Up and down move one step and stop at either end, from the search field as well as from no field, so typing in the search field and moving through the results need no mouse.
- `TranscriberListSelection.reconciled` keeps the selection through a refresh. A surviving item stays selected and a removed one hands the selection to the item that took its place.
- A new search selects the first result. The search field takes the keyboard as the list appears.
- Control-Command-P opens the person card of the selected meeting's first person, see [Folder browser](features--meetings-library-folders.md#folder-browser).
- The search field sits in the page bar with its boxed edge and shows a clear button while it holds text.
- The x empties the query, keeps the caret in the field and brings the whole list back, the same as the first Escape.
- While a search is typed, each listed meeting ends its gray accessories with how often the words appear in its title, notes and transcript, such as "3 matches", and the bar shows the total after the field.
- The counts come from one read of the search index once the typing settles, the same count global search shows, and never from a scan per row.
- Escape empties the field, and a second Escape gives the keyboard back to the list.

#### Key routing

- `TranscriberKeyRouting.command` decides which key presses the list takes.
- A one-line field keeps typing and its editing keys and gives up only the arrows, Return, Escape and Command or Control shortcuts.
- The chat composer keeps every key except Command-J.

#### A live meeting

- A live meeting is a row like any other. Return on it opens its notes.
- Stop in its actions, the meeting page, the floating pill, Command-period and the menu bar all open one warning that names the meeting before the recording is finalized, with Cancel as the default button and Stop recording taking a click or Command-Delete.

#### The action bar

- The action bar heads the page as its first row, 38 points tall, joined to the header row beneath it with no second rule.
- On the left it shows the meeting count with an active date range, sort or source, such as "9 meetings", or a toast such as "View defaults saved" for three seconds.
- On the right it shows "Move" with Shift-Command-M while a meeting is selected, the selected item's primary action with its Return key cap, "Ask" with Command-J and "Actions" with Command-K, the last ones in gray.
- A shortcut is one key cap, "⇧⌘M": Graphite with a white glyph, a Slate edge, a 4 point radius and the inset top highlight.
- The list opens with its first row selected. Up from its first row goes on into the Today band, Down leaves the band again.
- Command-T joins the next meeting, or selects the recording or next card while one records or nothing can be joined.
- While the band is folded, Command-T runs the armed join or Add to meetings action of the next meeting in the header.
- For the meeting that records the primary action reads "Open notes".

#### Command-J

- Command-J opens the separate non-modal chat window over the library, with the same "Ask a question…" composer the floating Ask panel draws, so the list stays reachable behind it.
- The window takes the caret, and Command-J again or Escape closes it while keeping the draft.
- It is one composer instance, so a draft keeps its text, selection and undo history across close and reopen and between the list and a meeting page.
- The Meetings activity feed and the Dictations list open the same window from their Ask actions (see [Meetings activity feed](features--meetings-library-today.md#meetings-activity-feed)).
- The floating panel sits at the lower trailing corner of the page, while the action bar stays at its top.

#### Command-K

- Command-K opens the action panel under the action bar: 330 points wide with a 12 point radius, a Slate edge and a deep shadow, its "Search actions…" field at the top under a hairline.
- It lists the selected item's actions and the screen's actions in groups split by a hairline, with icons and shortcuts, the highlighted row showing the Return key cap, and filters them by every word typed in its field.
- The arrow keys move its selection, Return runs it, Escape steps back a page or closes it.
- A meeting has "Open meeting" (Return), "Copy summary", or "Copy notes" when the notes have no summary section (Shift-Command-C, see [Meetings screen](#meetings-screen)), "Pause recording" and "Stop recording" (Command-period, shown and left to the menu) while it records, "Rename…" (Command-R), "Move to folder" (Shift-Command-M, a page of Unfiled, every folder and "New folder…") and "Delete meeting…" (Control-X, coral, with a confirmation that names the meeting).
- A calendar event has its join actions, "Add to meetings", "Add to folder" and "Hide from Today".
- The date range choice and, with a week strip, its fold action stand in Filter.
- The New group holds "New folder". The Sort by and Order sections follow.
- The screen section has "Start meeting" (Command-N), "Ask about meetings" (Command-J), "Import audio file…", "Import meetings…", "Meeting templates…", "Date range", "Show people" and, with a filter on, "Clear filters".
- Every listed shortcut also works with the panel closed.
- The meeting actions belong to the marked meeting.

### Limits

- A key a menu item owns is never taken, so Command-period stays the Meeting menu's Stop Recording.
- Sheets, alerts, other windows and the global search panel floating over the window never reach the list.
- No Stop key is added to `MeetingsBottomEdge.listShortcuts`.
- There is no Group by choice.
- With no meeting marked there are no meeting actions, on the narrow page as on the wide one.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/list-keyboard.swift` | Code | line 12: TranscriberListSelection moves the selection and keeps it through a refresh |
| `native/sources/native-app/list-keyboard.swift` | Code | line 45: TranscriberKeyRouting decides which key presses a list takes |
| `native/sources/native-app/list-keyboard.swift` | Code | line 132: TranscriberKeyMonitor watches key presses in its own window |
| `native/sources/native-app/list-components.swift` | Code | line 14: TranscriberShortcut models a shortcut and checks the menu bar for it |
| `native/sources/native-app/design-system/organisms/action-bar.swift` | Code | line 165: TranscriberActionBar draws the page header row |
| `native/sources/native-app/design-system/organisms/action-panel.swift` | Code | line 184: TranscriberActionPanelLogic filters the actions and matches their shortcuts |
| `native/sources/native-app/design-system/organisms/action-panel.swift` | Code | line 887: TranscriberActionPanel draws the action list and its filter field |
| `native/sources/native-app/design-system/organisms/action-panel.swift` | Code | line 642: TranscriberActionPanelState keeps the open panel's pages, filter and selection for each screen |
| `native/sources/native-app/meetings-list-layout.swift` | Code | line 549: MeetingsBottomEdge decides whether the action bar or the composer shows and names the list shortcuts |
| `native/sources/native-app/today-card-action.swift` | Code | line 72: TodayCardActionLogic resolves the Today card row action, the hit routing and the Stop warning |
| `native/sources/native-app/folders-page.swift` | Code | line 2500: foldersActionSections builds the actions of the selected item and the screen |
| `native/sources/native-app/folders-page.swift` | Code | line 2693: handleFoldersKey routes the list keys, the panel keys and the shortcuts |
| `native/sources/native-app/meetings-list-layout.swift` | Code | line 64: MeetingsListLogic orders active cards, the finished disclosure, expanded finished rows and the list rows and resolves Command-T |
| `native/sources/native-app/design-system/molecules/search-bar.swift` | Code | `TranscriberSearchBar` draws the search line, and `TranscriberSearchFieldLogic` decides what Escape does |
| `native/sources/native-app/dashboard-root-view.swift` | Code | `bottomEdge` keeps the one composer mounted, folds it on the Meetings list and a meeting page, floats it as a panel over the page, and `headerBar` draws the action bar as the first row |
| `native/sources/native-app/meetings-list-layout.swift` | Code | line 662: MeetingsListChrome shares the bar, the chat panel and the bar requests between the list and the dashboard |
| `native/tests/transcriber-tests/meetings-list-layout-tests.swift` | Test | Checks the selection, the key routing, that no list shortcut collides with the app menu or another list key, that `listShortcuts` excludes the Stop key, the Today card row action and hit routing, the stop warning presenter, the panel filter and shortcuts, that Copy summary's key reaches the list from the search field, and that the composer stays reachable |
| `native/tests/transcriber-tests/search-bar-tests.swift` | Test | Checks Escape, the count labels and the count at the end of a meeting row's accessories |
| `native/tests/transcriber-tests/meeting-detail-chrome-tests.swift` | Test | Checks that the composer panel floats and folds back into the one composer, and the panel page stack |

Origin: fork-added (raycast-layout-pilot)

### Related

- [Meetings screen](#meetings-screen) - The Meetings list
- [Today overview](features--meetings-library-today.md#today-overview) - The Today band above the list
- [Quick note meeting](features--meeting-recording-meeting-lifecycle.md#quick-note-meeting) - Start meeting starts a quick note

---

## Meeting list filters

The search field and the Filter menu sit in the page bar of the "Meetings" list. They choose which meetings the list shows and in what order.

### How it works

- The Filter menu holds Sort by, Order, the date range, the scope, the sources and Privacy.

#### Sort

- `FolderSortKey` offers "Name", "Last meeting", "Recorded time", "Meetings" and "People".
- Each key sorts in both directions through `FolderSort`, with folders first and empty folders last.
- `MeetingsFolderBrowserMemory` stores the sort per place and the sort of the one page under `meetings.folderBrowser.v1`.
- A stored view name of the old views reads as nothing and keeps the sort.
- The Date and time head sorts meetings by their day.

#### Date range

- `MeetingBrowserFilter` offers "All time", "Last 2 days", "Last week", "Last 2 weeks", "Last month" and "Last 3 months".
- `availableFilters` always starts with `.all` and adds an option based on how far back the oldest meeting of the full folders list starts, also past the loaded rows.
- "Date range" in the Filter menu and in the action panel lists them, with a checkmark next to the active option.
- "Pick dates…" at the end of that list turns the same panel into a calendar with a back row.
- The first and last day both count, a later first pick swaps them and one day is a range too.
- The chip names the days, its cross clears them and the week strip opens on the first one.
- The arrows move a day, Page Up and Page Down a month, Return picks and Escape goes back.

#### Scope and sources

- The scope section lists "All meetings", "Unfiled" and each folder, then the activity scopes. All meetings also clears a person filter.
- When `showsDeviceOriginFilter` is true the sources section lists "All sources", "This Mac" and "From iPhone".
- The source calls `filterMeetings`, which stores the choice in `meetingOriginFilter` and reloads the rows through `recentMeetings`.
- The Filter menu also holds Privacy, which toggles `private_mode`.

#### Search and chips

- The search field, "Search meetings…", narrows the rows through `titleQuery`, matching titles without regard to case or accents, and it works beside the date range and the source.
- A date range, a person and a source stand as chips in the page bar, each with a cross that removes it.
- When filters hide every meeting, `MeetingsEmptyCause.actions` returns `.clearFilters`.
- The empty state's "Clear filters" button resets the date range to "All time", the source to "All" and the person filter, while keeping the typed words.
- The Command-K "Clear filters" action also empties the title field.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meetings-view.swift` | Code | line 47: MeetingBrowserFilter declares the date choices and their labels |
| `native/sources/native-app/sync-origin-display.swift` | Code | `RecordOriginFilter.label` names each source in the scope menu |
| `native/sources/native-app/folders-page.swift` | Code | line 2500: foldersActionSections holds the sort field and direction under "Sort by" and "Order" |
| `native/sources/native-app/meetings-list-layout.swift` | Code | line 1707: FolderSortKey and FolderSort define the five sort keys and both directions |
| `native/sources/native-app/folders-page.swift` | Code | line 1756: foldersFilterSections builds the Filter menu sections for Sort by, Order, Date, scope, Sources and Privacy |
| `native/sources/native-app/controller.swift` | Code | `filterMeetings` stores the origin and refreshes the meeting rows |
| `native/sources/native-app/app-state.swift` | Code | `meetingOriginFilter` holds the selected source |
| `native/tests/transcriber-tests/meetings-navigation-tests.swift` | Test | Exercises filter availability, date filtering, sorting, invalid dates, the title filter and the empty state actions |

Origin: fork-changed (meetings-list-review)

### Related

- [Meetings screen](#meetings-screen) - Lists meetings and opens one
- [Meeting folders](features--meetings-library-folders.md#meeting-folders) - Groups meetings into nested folders
