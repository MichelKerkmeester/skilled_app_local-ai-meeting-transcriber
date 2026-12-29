---
title: "Meetings screen"
description: "The Meetings screen is the one folders page: an action bar heading the page, a week timeline, a tools row with search, chips, the count, Filter and New folder, and the folders and meetings in one tree with a side panel that opens on a click."
trigger_phrases:
  - "meetings screen"
  - "meetings list"
  - "open a meeting"
  - "meetings search field"
  - "meeting detail pane"
  - "privacy switch"
  - "stats line"
version: 1.1.0.0
---

# Meetings screen

## 1. OVERVIEW

The Meetings screen is one page. The action bar heads it and names Meetings. In a scoped folder the bar goes back to Meetings before the folder glyph and name. The week timeline stands under the bar, described in [today-overview.md](today-overview.md). The tools row holds the search field, the meeting count with total length, a chip per set filter, Filter and New folder. The list below is the folders tree of [folder-browser.md](folder-browser.md). A click on a meeting or folder opens the side panel beside the list, under the week timeline. A click on a coming block on the timeline opens its panel there too. There is no view switch and no All folders entry, because this page is the folders page.

The user opens it from the "Meetings" item in the sidebar. A folder in the sidebar scopes the page to that folder. The Filter menu also turns the page into an activity feed or the People directory, described in [meetings-activity.md](meetings-activity.md) and [people-directory.md](people-directory.md).

---

## 2. HOW IT WORKS

The search field reads "Search meetings and folders…" unscoped, or "Search <folder>…" scoped, and narrows the tree to matches and the folders above them. While a word stands in the field, each meeting row ends its name with the count of matches the search index holds, and the field ends with the total over the filtered full list, with the person and date filters applied. The Filter menu holds the sort, the date range, the scope with folders, activity, sources and People, and Privacy. New folder stands in the tools row and in Actions. Copy notes, Export and Ask are in the Actions panel, and Ask also answers Command-J. An activity turns the page into the activity feed. Picking Meetings in the same menus returns. iCloud sync is the action panel's "Sync with iCloud" command, or "Set up iCloud sync…" while sync is off.

A date range and a person stand as chips in the tools row, each with a cross that removes it. While privacy is on, its switch stands in the row and its note stands as the first quiet line inside the list, on the text line of the names, scrolling away with the rows.

Each meeting row shows up to three of its people as initials avatars, state marks such as "Recording", "Paused", "Starting", "Interrupted", "Processing" or "Failed", the device tag of a synced meeting and an "N open" tag where tasks wait. A saved recording draws no symbol. VoiceOver reads Saved recording, and the panel fact line says Recording saved where one stands. A Granola import shows no length. "Interrupted" is a stored recording without an end that is not the one running now. Its menu says so and offers no Stop, Pause or Discard. While another meeting records, the menu names it and offers Open for it.

The side panel follows the chosen row. A meeting panel shows the title with its cross, the date, time, length and folder facts, Open meeting at the top, faces with the copy button, then the summary under its heading, the decisions and the action items, then any other section of the notes, drawn by the meeting page's own renderer with nothing cut off. A searched meeting reads there with the found words marked. A folder panel shows the folder facts of [folder-browser.md](folder-browser.md). A bare address in a people line reads as the name in front of its at sign. The panel edge pulls between 240 and 560 points and stores its width under the preview width. On a narrow page the open panel covers the search and list area under the week. The week stays in sight over it. Closing the panel brings the list back at the same place.

A click on a checkbox in the panel flips that line of the notes and saves it only while the stored text is the one that was read. A refused save keeps the stored text and says so.

The quiet copy button stands at the end of the faces line in the panel. A meeting without faces has no such line, and the button stands on the line of Open meeting. Its tooltip reads "Copy summary (⇧⌘C)" when the notes have a summary section, else "Copy notes (⇧⌘C)". It puts the meeting's summary on the pasteboard as markdown. The button shows a check for a moment, and the action bar names what was copied for three seconds. It is dimmed when the meeting has no text yet. The Command-K panel action does the same with Shift-Command-C.

The keyboard, the action bar and the action panel are described in [meetings-list-keyboard.md](meetings-list-keyboard.md). Return or a double click runs the selected row's primary action, "Open meeting", which calls `showMeetingDocument` and replaces the list with the meeting page. Escape closes the panel first, and on the meeting page goes back to the list while no text input holds the keyboard.

A meeting length reads in one short form everywhere, such as 25m or 1h 05m. While a search runs, a folder row states the count, the newest day and the length of the meetings shown under it, and a folder found by its name alone keeps its own figures. An empty list says why. A search without a match reads "No match" with "Clear search". An empty folder opens to no rows and its count stands at 0, with Start meeting and Import audio in Actions. Unfiled with everything filed reads the same no-match state only above its rows, which are none. With no meeting in the library, the area under the week shows the shared empty state: "No meetings yet" and "Record a meeting or use an audio file." with Start meeting and Import audio, both bordered. The search row, the column heads and the tree do not stand there, and the tree returns with the first meeting. An empty folder and a search with no match keep the states above. Dropping an audio file on the page calls `importAudioFileFromURL`.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/folders-page.swift` | View | line 731: MeetingsView holds the one page in its foldersPage |
| `native/sources/native-app/folders-tree.swift` | Shared | The tree rows, first use, scope and columns |
| `native/sources/native-app/folders-panel.swift` | Shared | The folder panel facts |
| `native/sources/native-app/meetings-week.swift` | Shared | The week strip rules |
| `native/sources/native-app/meetings-week-view.swift` | View | The week strip |
| `native/sources/native-app/meetings-pane-metrics.swift` | Shared | The panel width rules shared with other panes |
| `native/sources/native-app/meetings-reading-view.swift` | View | The reading area of the panel and the copy button |
| `native/sources/native-app/meetings-reading-layout.swift` | Shared | Note parts, open counts and the reading memory |
| `native/sources/native-app/meetings-view.swift` | Handler | The meeting and folder actions, filters, scope and navigation helpers |
| `native/sources/native-app/design-system/molecules/stats-line.swift` | Shared | TranscriberPrivacyControl binds the Privacy switch to `private_mode` |
| `native/sources/native-app/meetings-list-layout.swift` | Shared | The folder location, summaries, stored sorts and row accessories |
| `native/sources/native-app/controller.swift` | Handler | showMeetingsHome sets the selected folder and the route, and showMeetingDocument sets the selected meeting and the route |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meetings-navigation-tests.swift` | Automated test | Checks that every way in lands on the one page, at the right folder or meeting |
| `native/tests/transcriber-tests/meetings-list-layout-tests.swift` | Automated test | Checks the row accessories, the text Copy summary takes and its fallback |
| `native/tests/transcriber-tests/folders-tree-tests.swift` | Automated test | Checks the tree, first use, scope and the date sort |
| `native/tests/transcriber-tests/meetings-week-tests.swift` | Automated test | Checks the week strip and the folder panel facts |

## 3b. DESIGN REVIEW UPDATE

The meetings area adopts the shared `TranscriberSearchHighlight` and `TranscriberMatchCount` styles. Meeting search highlights every occurrence in titles and in the panel, keeps the meeting total separate from the occurrence total and leaves the query focus in place while arrows move selection. The legacy tabbed `SearchResultsView` route is not reached from Meetings. Command-F opens the shared global search panel over the preserved draft.

---

## 4. SOURCE METADATA

- Group: Meetings library
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `meetings-library/meetings-screen.md`
- Origin: fork-changed (meetings-list-review)
