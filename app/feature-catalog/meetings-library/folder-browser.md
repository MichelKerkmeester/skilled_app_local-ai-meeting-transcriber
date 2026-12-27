---
title: "Folder browser"
description: "The Meetings page shows Desk, Cards and Timeline under one path row, a folder opens its subfolders and meetings, the Folders page opens folders in place, and meeting rows link their people to a hover person card."
trigger_phrases:
  - "folder browser"
  - "merged meetings browser"
  - "timeline folder tile"
  - "path bar menus"
  - "meetings view switch"
  - "person card"
version: 1.0.0.0
---

# Folder browser

## 1. OVERVIEW

The Meetings page merges the old Date and Folder modes. It shows the whole library, Unfiled or one folder in Desk, Cards or Timeline, which are described in [meetings-screen.md](meetings-screen.md). A place without a picked view opens in Desk. The Folders page opens folders in place in one list and is described below.

In a folder or Unfiled, the page has one header row with back and forward, the full path and the count with the recorded time. At All meetings and at the Meetings root no path row stands above the bar. Each meeting row shows up to three of its people as initials avatars. Hovering one opens a person card with Open in People, Meetings with the person and Rename speaker. One click on a part of the path opens that place. The caret beside a part, the sort chip and the person card open the app's own Menu panel, never a native menu.

---

## 2. HOW IT WORKS

The meeting document route no longer draws a separate date meetings column. Back from a meeting returns to the same folder and selection in the merged browser, and the context rail lists the other meetings in the meeting folder.

`FolderSummaryLogic.summaries` rolls each folder up from the light rows `DictationStore.folderMeetingRows` returns: the rolled-up meeting count, the newest date, the summed length, the distinct people, the subfolder count, the newest three meetings and the date and length of every meeting in the last eight weeks. Unfiled holds the meetings whose folder is nil or gone. `librarySummary` makes the same summary over the whole library for the All meetings preview. The kept summary is keyed by the minute, the calendar and the locale, so a new time zone or calendar shows at once.

`FolderBrowserLogic` holds the pure rules. `sorted` orders summaries by the five keys, Name, Last meeting, Recorded time, Meetings and People, in both directions, folders first and empty folders last. `entries` builds what one place holds: All meetings and Unfiled pinned above the top-level folders at the root, every meeting at All meetings, and a folder's subfolders and direct meetings, narrowed by the search text. `sections` groups meeting rows by day, or by week and month inside a folder. `crumbs` builds the path from Meetings down to the selection, `FolderBrowserCrumb.destination(isLast:)` says where a click on a part goes, and `menuChoices` lists the places at each part's level. `filtered` keeps the meetings a person took part in by person id. `FolderBrowserHistory` keeps the back and forward stacks. Cards walk their grid by the rules of `meetings-reading-layout.swift`.

`MeetingsFolderBrowserMemory` stores the sort and a picked view per place under `meetings.folderBrowser.v1`. A place with no picked view opens in Desk. A stored view name the app does not know reads as no pick and keeps the sort, and a stored icon size is ignored. A pick or "Use as defaults" in the action panel wins. `migrate` runs once: it drops the stored view choices, keeps the sorts and removes the retired `meetings_grouping` preference.

The views live in `meetings-folder-browser.swift` and `person-card.swift`. `FolderTile(summary:width:state:)` draws the timeline tile above the name in a folder summary, in three tiers picked from the unzoomed width (small under 64 points, medium 64 to 119, large 120 and up, drawn at 48, 96 and 144). The page splits by `MeetingsPaneWidths.resolve(pane:)`: from 1012 points the preview takes 344 points and grows to 520 on a large window, from 904 to 1011 points it is 284 and from 760 to 903 it is 243. The meeting rows stop at 1240 points and are centred in the pane left for them, so a very wide window keeps the title, time and length of a row together. A level without meetings names its cause in the middle of the free width, and the preview steps aside. The preview pane shows a meeting's notes with person chips, `FolderSummaryDetail` for a folder, or the library summary for All meetings.

`TranscriberPathBar` is the 40 point header in a folder or Unfiled: back and forward, the path, the meta figure. Every part before the last one is a link: Meetings opens the library root, All meetings the full list, and Unfiled and each folder their own page, at the top level. Each click draws the list afresh from the top, also when its place is already open. The click ends the search and the person filter, and it leaves People or an activity feed when the meeting was opened from there, while the date range and the source stay. A pick from a part's menu does the same. The last part opens a selected folder that is not open yet and is plain text otherwise. The caret after a part lists the places inside it, as a secondary click on the part does, and it keeps its room so pointing never moves the path. A path too long for the row folds its middle into an ellipsis that lists the hidden parts. The narrow page draws the same path bar. While the path holds the keyboard, `FolderBrowserLogic.pathKeeps` leaves it Return, Space and the arrows. The action bar is the row above it, and nothing sits at the foot of the browser. At All meetings with no search or person filter, the Today band stands above the browser in every view but Timeline, also at the Meetings root, a folder with a meeting of today shows a band of its own meetings, and folded, the header alone stands there with Next, its title and start, the capture mode and model glyph menus and Join. In Timeline today is a row of its own and the band returns unchanged in the other views. View keys are Control-Command-4, 5 and 6 for Desk, Cards and Timeline. The switch reads Desk, Cards and Timeline with glyph and text. Return or Command-Down opens, Command-Up goes to the enclosing place, Command-[ and Command-] go back and forward, the mouse back and forward buttons and the trackpad swipe take the same step through the app-level page history router, deleted meetings and folders are left out of that history, arrows walk the view, and typing letters selects by title.

`browserParticipants` in the speaker identity store reads each meeting's people through the same identity union the People page uses. `TranscriberPersonTrigger` opens the person card after a 500 ms hover, or on Control-Command-P for the selected row's first person, through the Menu panel host. A click opens People on that person. Meetings with the person sets a removable filter chip beside the search field. Rename speaker opens People with that person's inline rename, the same speaker rename path. The sidebar's Meetings row shows the nested, collapsible folder tree under it. A folder click there opens the Folders page with that folder chosen, the selected folder highlights, folder reorder and meeting drops work in the sidebar, and the mouse back and forward buttons and the trackpad swipe step the same folder history as the header arrows.

---

At compact detail widths below 760 points the browser folds the reading pane away: one list takes the whole width, the path header names Meetings then the whole current scope with no leading ellipsis, the list follows the current location and search query with matching titles drawn through the shared search highlight, rows are those of the wide page, and a click on a meeting opens it. The header bar states the count and duration then Move Shift-Command-M while a meeting is selected, Open meeting, Ask Command-J and Actions Command-K. As the bar narrows it drops the duration total first and the count next, keeping the location title as its scope. When the commands still do not fit it gives up Ask first and then Move, which stay in the Actions panel. The up and down arrows walk the rows, Return opens the highlighted one, and the Actions panel lists that meeting's actions and runs them with the arrows and Return.

A page list that the window cuts rests on whole rows under a fade and More below, and keeps the system's scroll bar. The last part of a path keeps at least its first three letters and the dots, and its glyph leaves before its name does. A tight row gives up its faces, then its folder word whole. A folder chip that left a row is still spoken by VoiceOver.

The Desk list has a draggable trailing edge between 240 and 560 points at its fluid standard, and the reading area beside it keeps 400 points. The Timeline pane and the Folders preview share one leading edge and one stored width between 240 and 560 points at the same standard. On the Folders page the list keeps 400 points and the room its shown columns need. A pull previews the two panels beside the edge and the release stores the width in unzoomed points, so it keeps its share at another zoom. A double click forgets the stored width and the standard returns. Where the page has no room a chosen width waits and the stored width stands unchanged for a wider window, so each pane folds at the width it folds at without a chosen width.

---

### Folders page

The entry All folders on the Meetings page and a folder in the sidebar open the Folders page. A back link returns to Meetings. Folders open in place in one list with Unfiled first. An open folder shows its folders, its two newest meetings and a row that shows the older ones. The columns are Name, Tasks, People, Date and time and Length at every depth. The Date and time column carries a meeting day and clock time in one value, such as "13.11.2026 16:45". The order is that of the sidebar until a column head or a sort action picks another one, and Sidebar order returns to it. The chosen meeting is read beside the list, where its action items tick and Open meeting stands at the foot. In that preview the summary stands under its Summary heading. Where the title, the faces and the copy button do not fit on one line, the title takes the whole width, the facts follow it and the faces stand under the facts. A searched meeting reads in the same preview with the found words marked, and a meeting with no notes says so there. A chosen folder shows its summary. A search keeps the matches and opens the folders that hold them. Meetings drag onto folders and folders drag to order them as they do in Desk and Cards. The preview edge pulls the width the preview shares with the Timeline pane, the list keeps 400 points and the room its shown columns need, and a double click returns to the standard width. In a narrow window the preview leaves first and then Tasks, People, Length and Date and time.

A meeting or folder is dragged with the app's own drag, so the closed hand stays until it ends. The held row is faint and a plate with its name follows the pointer. A folder or Unfiled that takes a meeting is outlined and reads "Drop here to move". A folder over a sibling shows a line between rows where it will land. A place that refuses says why, such as "Already in this folder". A closed folder under a resting meeting opens and closes again unless the drop went into it. The action bar reads Drop to move and Cancel. Escape, a release outside the window and a lost window store nothing. A drop stores what it stored before, with the same notice and Command-Z.

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/folder-drag-session.swift` | Shared | The app's own drag of a meeting or folder: the held thing, the one target, the spring, the edge scroll, the hand and the one end of every drag |
| `native/sources/native-app/folder-drag-rules.swift` | Shared | The pure rules of a drop: target, stored result, words and line |
| `native/sources/native-app/folder-drag-views.swift` | Shared | How rows take part, the plate and line over the window and the bar words |
| `native/sources/native-app/design-system/molecules/drag-feedback.swift` | Shared | The drag plate and drop outline |
| `native/tests/transcriber-tests/folder-drag-tests.swift` | Automated test | Checks drops, refusals, every ending, the spring and which rows redraw |
| `native/tests/transcriber-tests/design-review-experimental-tests.swift` | Automated test | line 16: DesignReviewExperimentalTests covers the compact rail view resolution, preview hide order, path scope and action bar commands |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | line 1835: folderMeetingRows returns every live meeting as a light row for the summaries |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 1253: browserParticipants reads each meeting's people through the People identity union |
| `native/sources/transcriber-core/storage-models.swift` | Shared | line 1338: FolderMeetingRow holds the date, length and folder a summary reads |
| `native/sources/native-app/meetings-list-layout.swift` | Shared | line 1328: MeetingsFolderLocation names the root, All meetings, a folder and Unfiled |
| `native/sources/native-app/meetings-list-layout.swift` | Shared | line 1413: FolderSummaryLogic rolls the folders up and makes the library summary |
| `native/sources/native-app/meetings-list-layout.swift` | Shared | line 1798: MeetingsFolderBrowserMemory stores sort and a picked view per place and migrates once |
| `native/sources/native-app/meetings-list-layout.swift` | Shared | line 1976: FolderBrowserHistory keeps the back and forward stacks |
| `native/sources/native-app/meetings-list-layout.swift` | Shared | line 2007: FolderBrowserLogic builds entries, crumbs, menus and the keyboard order |
| `native/sources/native-app/meetings-page-controls.swift` | View | MeetingsViewSwitch draws Desk, Cards and Timeline |
| `native/sources/native-app/design-system/organisms/meetings-folder-browser.swift` | View | line 40: FolderTile draws the round-four timeline tile in three tiers and three states |
| `native/sources/native-app/design-system/organisms/meetings-folder-browser.swift` | View | line 196: FolderSummaryDetail draws the folder or library preview with its facts and newest meetings |
| `native/sources/native-app/design-system/organisms/path-bar.swift` | View | line 294: TranscriberPathBar draws the one header row with a link per part and a Menu panel per caret |
| `native/sources/native-app/meetings-today-line.swift` | View | line 22: FolderBrowserTodayLine is the catalogued line no page draws now, and its capture helpers serve the folded Today header |
| `native/sources/native-app/design-system/organisms/person-card.swift` | View | line 86: TranscriberAvatarStack draws up to three faces and the overflow count, collapsing to the count under width pressure |
| `native/sources/native-app/design-system/organisms/person-card.swift` | View | line 394: TranscriberPersonTrigger opens the person card on hover or key and People on a click |
| `native/sources/native-app/meetings-view.swift` | Handler | line 1588: folderBrowserPage draws the header, search row, views and preview pane |
| `native/sources/native-app/meetings-view.swift` | Handler | line 2214: handleFolderKey routes the browser keys to navigation, views, opening and the person card |
| `native/sources/native-app/meetings-view.swift` | Handler | line 2581: personLinks builds each person's card, People route, filter and rename |
| `native/sources/native-app/controller.swift` | Handler | line 7628: openFolderBrowser moves the browser and keeps the selected folder in step |
| `native/sources/native-app/design-system/organisms/sidebar-view.swift` | Handler | line 867: meetingsSection draws the Meetings row with the nested, collapsible folder tree under it |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meetings-folder-browser-tests.swift` | Automated test | Checks the summaries, the newest bar and month marks, sorting, entries, path menus and nested paths, history, per-place memory, the Desk default, unknown stored views, the migration, date and week groups, the avatar overflow, the person filter and the person key |
| `native/tests/transcriber-tests/path-bar-navigation-tests.swift` | Automated test | Clicks the parts of the path on the Meetings list, in a nested folder, on a narrow window and on an opened meeting, also from People, an activity feed, a search and a person filter, and reads where the app is afterwards |
| `native/tests/transcriber-tests/screenshot-reference-render-tests.swift` | Automated test | Draws Desk, Cards and the Folders page, a nested folder, a narrow window and the open person card |

## 3b. DESIGN REVIEW UPDATE

Meeting rows are title-first: the title takes the first line and the folder and match count move to the secondary line, status tags and faces stay visible and faces collapse to a count before the title shortens. At the compact rail the preview drops out before the titles are squeezed. An empty folder tile shows `0 meetings`, the path menu root reads `Open Meetings` with counts and the active destination marked, the sort chip announces its field and order together. Folded, the Today header stands alone with Next, the event title, its start and wait together, the capture mode and model glyph menus and Join. The join action's help names the active recording when joining will not transcribe. The source lives in `meetings-list-layout.swift`, `meetings-view.swift`, `design-system/organisms/meetings-folder-browser.swift` and `design-system/organisms/person-card.swift`, proven by `MeetingsAreaDesignTests` and the re-taken board renders `01z-meetings-browser-all`, `01z1-meetings-browser-nested` and `01z2-meetings-browser-rail`.

---

## 4. SOURCE METADATA

- Group: Meetings library
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `meetings-library/folder-browser.md`
- Origin: fork-changed (meetings-list-review)

Related references:
- [meeting-folders.md](meeting-folders.md) - Groups meetings into nested folders
- [meetings-screen.md](meetings-screen.md) - Lists meetings and opens one
- [meetings-list-keyboard.md](meetings-list-keyboard.md) - Keyboard list, action bar and action panel
