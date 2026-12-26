---
title: "Meetings screen"
description: "The Meetings screen is a keyboard browser of meetings with one path header, a search row with Privacy and the date range, the Today band, date-grouped rows with people, a detail pane and an action bar."
trigger_phrases:
  - "meetings screen"
  - "meetings list"
  - "open a meeting"
  - "meetings search field"
  - "meeting detail pane"
  - "privacy switch"
  - "stats line"
version: 1.0.0.0
---

# Meetings screen

## 1. OVERVIEW

The Meetings screen is a keyboard browser of meetings: an action bar heading the page, a page bar with search, chips, the count, Filter and the view switch, the Today band and the meetings in Desk or Cards. The browser is described in [folder-browser.md](folder-browser.md). Its scope menu also turns it into the activity feed that replaced the Timeline page.

The user opens it from the "Meetings" item in the sidebar. The page has no title: the path header is the top of the page.

---

## 2. HOW IT WORKS

The search field reads "Search meetings…" and narrows the meetings to those whose title holds the typed text, ignoring case and accents. The Filter menu holds the sort, the date range, the folder or source being shown and Privacy. The 38 point `TranscriberActionBar` header keeps the place, Move while a meeting is selected, Open meeting and Actions. New folder, Copy notes, Export and Ask are in the Actions panel, and Ask also answers Command-J. An activity turns the page into the activity feed, described in [meetings-activity.md](meetings-activity.md). iCloud sync is the action panel's "Sync with iCloud" command, or "Set up iCloud sync…" while sync is off. A failed sync shows "iCloud sync failed" with a Retry button in the action bar until it syncs again.

The page has no line of figures. Those stand on the activity feed, on Dictations and on Insights. A date range, a person, Privacy and another narrowing stand as chips in the page bar, each with a cross that removes it. A long folder or person name is cut inside its chip. While privacy is on, a note reads "Only meetings and their recordings are saved on this Mac. Cotypist is paused."

At All meetings and at the Meetings root the Today band stands above the list across the full width, described in [today-overview.md](today-overview.md), and steps aside while a search or a person filter is set. A live, processing or failed meeting is a card there and also a row with its status tag.

The rows arrive in day groups from `FolderBrowserLogic.sections`, each under a small gray uppercased header that reads "Today", "Yesterday", or the weekday, day and month of an older day. A meeting whose start time cannot be read keeps its own group at the end. Inside a folder the groups read This week, Last week, "Earlier in" with the name of the current month, such as Earlier in December, and then the name of each older month. Each row is one 44 point `TranscriberListRow`: a 16 point icon for its state, the title, then the accessories that `MeetingsListLogic.accessories` returns: a coral "Recording", amber "Paused" (pause glyph), gray "Starting", amber "Interrupted", amber "Processing" or coral "Failed" tag, with the state icon in the same color, the device tag of a synced meeting, the short folder name at All meetings and Unfiled, up to three of the meeting's people as initials avatars with a +N count, a small gray speaker symbol when the meeting keeps a saved recording the meeting page can play, the start time and the length, each in a column of its own. A Granola import shows no length and keeps the column empty. "Interrupted" is a stored recording without an end that is not the one running now. Its menu says so and offers no Stop, Pause or Discard. While another meeting records, the menu names it and offers **Open** for it. In a list under 400 points the state and the length start the second line and the faces draw as one face or their count, so the title keeps its room.

In a page of 667 points or more a detail pane on the right follows the selection: the title, status, date and length, the people, the folder and the template, then the notes, the agenda typed before the meeting or the transcript. The facts stay pinned at the top while the whole text scrolls under them, drawn by the meeting page's own renderer: headings, bold and italic, bullet and numbered lists, checkboxes and quotes, with nothing cut off. The people line shows two names and a count such as "+5", which opens the whole list, and a hover lists everyone; a bare address reads as the name in front of its at sign, so "jordan.vale@example.com" shows as "Jordan Vale". A calendar event shows its time, guests and link host. A narrower window hides the pane, and a click on a row then opens the meeting as before.

A quiet copy button sits beside a meeting's title in the pane, or at the end of the faces line where the title takes the whole width. Its tooltip reads "Copy summary (⇧⌘C)" when the notes have a summary section, else "Copy notes (⇧⌘C)". It puts the meeting's summary on the pasteboard as markdown: the text under the first heading that names a summary, such as "## Summary" or "## Meeting Summary", up to the next heading of the same or a higher level, without the heading itself. Notes with no such heading, or with an empty summary section or a "Summary failed" heading, copy whole, and so do an agenda or a transcript when the meeting has no notes. The button shows a check for a moment, and the action bar names what was copied for three seconds: "Copied the summary", or "Copied the notes", "Copied the agenda" or "Copied the transcript". The button is dimmed when the meeting has no text yet. The Command-K panel action does the same for the selected meeting with Shift-Command-C, under the same title, in a narrow window too, as the meeting page copies its notes with that key.

The keyboard, the action bar and the action panel are described in [meetings-list-keyboard.md](meetings-list-keyboard.md). Return or a double click runs the selected row's primary action, "Open meeting", which calls `showMeetingDocument` and replaces the list with the meeting page. Escape on the meeting page goes back to the list while no text input holds the keyboard.

An empty list says why, through `MeetingsEmptyCause`. A search without a match names the typed words and the place it searched, with "Clear search", "Search all meetings" outside All meetings, and "Clear filters" while a filter is on. A date range, a source or a person that hides every row shows "No meetings match these filters" with "Clear filters", which keeps the typed words. An empty folder shows "Empty folder", takes a meeting dropped on it and offers "Start meeting" and "Import audio". Unfiled reads "Everything is filed", and an empty library "No meetings yet". Dropping an audio file on the page calls `importAudioFileFromURL`.

---

A pristine library with no meetings, query or filter merges the results and preview into one pane: the path names the place the page stands on, above one centered "No meetings yet" state with "Record a meeting or use an audio file.", a "Start meeting" with its Command-N key cap and an "Import audio" from the shared `TranscriberCreationActions` pair. Folder creation stays in the actions, and a folder for a first meeting is chosen in the sidebar or the path. The action bar states "0 meetings" once, Command-J, Command-K and the Actions panel work from the keyboard, no separate "Nothing selected" pane appears, unavailable history, sort and scope tools stay hidden and the saved view preference stays untouched until the first meeting exists. The compact rail and preview thresholds scale with the live zoom factor, so a zoomed window crosses them at the same unzoomed width. Both widths are one page, `browserPage`, with the panes of `MeetingsPaneWidths`.

---

### Desk and Cards

A place without a picked view opens in Desk. Under the Today band one `TranscriberPageBar` holds the search field, the meeting count, "Filter", the switch Desk and Cards and "Views". In a folder or Unfiled the path row stays at the top. At All meetings the action bar names the place. Under 700 points the count leaves the bar, and a narrow bar gives its controls a second line.

"Filter" holds Sort by, Order, the date range, the scope with folders, activity, sources and People, and Privacy. A person, a date range and a record source stand as chips with a cross. While Privacy is on, a Privacy switch stands in the bar with its note under it.

Desk groups the meetings as "Today", "Earlier this week", "Last week" and then months, newest first, each heading with count and recorded length. A row has the title over start and length, the state marks and "N open" for open action items. The chosen row wears a plain plate, and its meeting is read in the area beside the list: title, date, time, length and folder, faces, the copy button, the summary, the decisions, the action items with "N open", then any other section of the notes. Notes without a summary, decisions or action items, an agenda, a transcript and a calendar event draw as the preview does.

A click on a checkbox flips that line of the notes and saves it only while the stored text is the one that was read. A refused save keeps the stored text and says so.

Cards groups by "This week", "Last week" and months in a grid of cards, three at 1120 points and never more than five. A card has start and length, title, two lines of summary and a foot with faces and "N open", or "All done" when every task is ticked.

Both views start the same drag onto a folder, and a right click or Command-K opens the meeting menu. "Copy notes" is a row of the menu when the notes have a summary, and "Transcription models" is a row of the Actions panel. The action bar holds Open meeting, Move and Actions. Under 760 points the reading area folds away, a click opens the meeting and the grid takes one or two cards. The four arrows walk the grid.

---

### All folders

The entry All folders stands in the bar of Desk and Cards and in Actions. It opens the Folders page described in [folder-browser.md](folder-browser.md).

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meetings-reading-layout.swift` | Shared | date groups, note parts, open counts and grid moves |
| `native/sources/native-app/meetings-desk-view.swift` | View | the Desk list and its rows |
| `native/sources/native-app/meetings-cards-view.swift` | View | the Cards grid |
| `native/sources/native-app/meetings-reading-view.swift` | View | the reading area and the copy button |
| `native/sources/native-app/meetings-page-controls.swift` | View | the page bar, the chips and the view switch |
| `native/tests/transcriber-tests/meetings-reading-layout-tests.swift` | Automated test | groups, note parts, card foot, grid moves and the guarded tick |
| `native/tests/transcriber-tests/design-review-experimental-tests.swift` | Automated test | line 16: DesignReviewExperimentalTests covers the pristine Meetings pane and the compact rail decisions |
| `native/sources/native-app/meetings-list-layout.swift` | Shared | line 3025: MeetingsEmptyLibraryLogic and MeetingsCompactRailLogic decide the pristine library and compact rail |
| `native/sources/native-app/meetings-view.swift` | Handler | line 367: MeetingsView builds the path header, the page actions, the search row, the rows, the detail pane and the action bar |
| `native/sources/native-app/meetings-page-controls.swift` | View | line 55: MeetingsReadingBar draws the search field, the chips, the count, Filter and the view switch |
| `native/sources/native-app/design-system/molecules/stats-line.swift` | Shared | line 85: TranscriberPrivacyControl binds the Privacy switch to `private_mode` |
| `native/sources/native-app/activity-list-components.swift` | Shared | line 536: StatlineDateMenu draws the date menu at the end of the search row |
| `native/sources/native-app/meetings-list-layout.swift` | Handler | line 64: MeetingsListLogic orders the selection and builds each row's accessories |
| `native/sources/native-app/meetings-list-layout.swift` | Handler | line 842: MeetingsDetailPane draws the pane that follows the selection |
| `native/sources/native-app/meetings-list-layout.swift` | Shared | line 740: MeetingsPreviewCopy picks the summary section, or the whole text, that Copy summary puts on the pasteboard |
| `native/sources/native-app/meetings-view.swift` | Handler | line 891: copySummary puts the text on the pasteboard and names it in the action bar |
| `native/sources/native-app/meetings-desk-view.swift` | View | line 129: TranscriberListSectionHeader draws one section header per date group |
| `native/sources/native-app/meetings-view.swift` | Handler | line 1901: folderActionSections lists the view, sort and Use as defaults in the action panel |
| `native/sources/native-app/meetings-list-layout.swift` | Shared | line 2395: sections groups the rows by day, or by week and month inside a folder |
| `native/sources/native-app/design-system/molecules/list-row.swift` | Shared | line 365: TranscriberListRow draws the one-line row with its accessories and selection plate |
| `native/sources/native-app/controller.swift` | Handler | `showMeetingsHome` sets the selected folder and the route, and `showMeetingDocument` sets the selected meeting and the route |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meetings-navigation-tests.swift` | Automated test | Checks browser defaults, the route into a meeting document, the day groups, the title filter, the empty state actions and selection reconcile when the browser moves from All meetings into a folder |
| `native/tests/transcriber-tests/meetings-list-layout-tests.swift` | Automated test | Checks the selection order, the row accessories, that the Meetings list trades the docked composer for the action bar, the text Copy summary takes, its fallback to the whole notes and its Shift-Command-C key |
| `native/tests/transcriber-tests/meeting-detail-chrome-tests.swift` | Automated test | Checks the saved recording symbol on a row |

## 3b. DESIGN REVIEW UPDATE

The meetings area adopts the shared `TranscriberSearchHighlight` and `TranscriberMatchCount` styles. Meeting search highlights every occurrence in titles, subtitles, the preview title and the preview Agenda and notes, keeps the meeting total separate from the occurrence total, puts per-item counts on the secondary line and leaves the query focus in place while arrows move selection. The legacy tabbed `SearchResultsView` route is no longer reached from Meetings: the search entry and Command-F open the shared global search panel over the preserved draft. The empty library spans the unused panes with one empty state, Start meeting first with the Command-N key cap and Import audio beside it. The meetings screen now opens at the All meetings browser, proven by `MeetingsAreaDesignTests` and the re-taken renders `01z-meetings-browser-all`, `01z4-meetings-search-matches` and `01z5-meetings-global-search`.

---

## 4. SOURCE METADATA

- Group: Meetings library
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `meetings-library/meetings-screen.md`
- Origin: fork-changed (meetings-list-review)

Related references:
- [meeting-filters.md](meeting-filters.md) - Filters and sorts the meeting list
- [meeting-detail.md](meeting-detail.md) - Shows notes, transcript and media for one meeting
- [today-overview.md](today-overview.md) - The Today band above the list
- [meetings-list-keyboard.md](meetings-list-keyboard.md) - Keyboard selection, the action bar and the action panel
- [meetings-activity.md](meetings-activity.md) - The activity feed the scope menu turns the page into
