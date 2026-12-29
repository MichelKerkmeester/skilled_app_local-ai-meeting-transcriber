---
title: "Folder browser"
description: "The Meetings page is one folders list under a week timeline. Folders open in place with Unfiled first, and a folder scope shows only its subfolders and direct meetings. A click opens the side panel for a meeting or a folder. Meeting rows link their people to a hover person card."
trigger_phrases:
  - "folder browser"
  - "merged meetings browser"
  - "timeline folder tile"
  - "path bar menus"
  - "meetings view switch"
  - "person card"
  - "side panel"
version: 1.1.0.0
---

# Folder browser

## 1. OVERVIEW

Meetings in the sidebar opens this page. The week timeline stands on top, described in [today-overview.md](today-overview.md). Under it the tools row holds the search field, the count and total length of the scope, the set filters as chips, Filter and New folder. The list starts with Meetings, a fixed folder of the app with every meeting from the newest to the oldest, whatever folder it is in. It opens with the five newest and a row for the older ones. It cannot be renamed, moved or deleted and nothing can be dropped on it. A search and a folder scope leave it out. Under it stand Unfiled and the folders, each opening in place with its subfolders, its two newest meetings and a row for the older ones. The edge between two column names can be pulled to make a column wider or narrower. A double click there brings back the standard width, and the widths are remembered at every zoom. Sidebar order, picked under Filter, lists the folders as the sidebar does, marks no column head and stays picked after a relaunch.

The first use sorts the folders by name and opens the top folders. Child folders start closed. What a person later opens, closes or sorts is remembered. Sorting by date stays possible through the Date and time column head, and every sort key stays in Filter and Actions.

A folder clicked in the sidebar, or opened from its menu or from Scope in Filter, scopes the page to that folder. The scoped form shows only its subfolders and its direct meetings, and a Meetings button in the tools row goes back to all folders. The search field then names the folder. Search results, a person filter, a notification, a menu, a deep link and the command line all land on this page or on the meeting they name, through the same controller calls as before.

The side panel starts closed. A click on a meeting or a folder row opens it. The cross and Esc close it. Its edge pulls with the shared pane divider between 240 and 560 points at its fluid standard, and the release stores the width in unzoomed points under the preview width, beside the list at every zoom. A double click on the edge returns to the standard width. Nothing stands pinned at the foot of the panel. A meeting panel shows the facts line, Open meeting at the top, faces, Summary, Decisions and tickable Action items. A folder panel shows its facts and sections from the data already read, computed off the main thread once per folder, and a line with no data is left out.

---

## 2. HOW IT WORKS

`FolderSummaryLogic.summaries` rolls each folder up from the light rows `DictationStore.folderMeetingRows` returns: the meeting count at and under the folder, the newest date, the summed length, the distinct people, the subfolder count, the newest three meetings and the meetings of the last eight weeks. Unfiled holds the meetings whose folder is nil or gone.

`FoldersTree.rows` builds the one list. The Meetings folder stands on top under `FoldersTree.libraryKey`, and its rows are `.recent`, so a meeting there and the same meeting in its folder stay two rows. After it Unfiled stands first, then the folders in the current sort order. Meetings inside a folder stand newest first, except where the sort is by their day or their length, so a name sort orders the folders alone. An open folder shows its folders, then its two newest meetings, then "Show N older meetings". A search keeps the matches and the folders above them and opens those folders. In a scope the same rules start at the scoped folder, with its subfolders closed on a first scoped visit and its direct meetings at the top level. Every row carries the same columns at every depth: Name, Tasks, People, Date and time and Length. A folder with no meeting and no folder inside draws no arrow. A length of a hundred hours or more reads in whole hours, such as "179h". The Date and time column carries a meeting day and clock time in one value, such as "13.11.2026 16:45". In a narrow window the open panel covers the search and list area under the week. The week stays in sight over it, and the list keeps its place under it. Beside the list the panel leaves first, then Tasks, People, Length and Date and time fold in that order. The name and the tree stay.

`FoldersPageState` keeps the open folders, the folders showing all their meetings, the chosen row, the scope and whether the panel stands open, while the app runs. `FoldersPageState.firstUse` is its first state. The sort stands in `MeetingsFolderBrowserMemory` under `meetings.folderBrowser.v1`, beside the per-place sorts. A stored view name of the old views reads as nothing and keeps its sort, so a library that opened in Desk, Cards or Timeline opens this page with its sort kept and nothing reset. A stored default sort from before the one page becomes the sort of the one page on its first open, so an older choice stands instead of the name sort of a fresh library.

`FolderPanelLogic.stats` reads the folder panel facts from the light rows, the people by meeting and the open tasks of the notes already read: total length and average, longest meeting, next meeting, direct subfolders with their counts, meetings per week for the last eight weeks, people most often there, open tasks with their nearest dates and the recent meetings. The next meeting reads the coming calendar events that belong to the folder, by the folder of the last meeting of each event series as the week colours read it, beside any later stored meeting, so a planned meeting with no stored meeting still stands as the next one. `loadFolderStats` runs it in a detached utility task once per folder and keeps only the newest read under a key with the subtree rows, the folders, the people, the coming events, the person filter, the reading revision, the library announcements and the day, so a ticked task, a renamed folder or a changed filter reads afresh while a click never waits for a store read. The facts of the same folder stay up until the new read lands. The panel shows a line only when the data for it stands. Its week bars are the shared chart bar scaled by the shared chart domain, with their width held to a maximum in a wide panel.

Each meeting row shows up to three of its people as initials avatars. Hovering one opens a person card with Open in People, Meetings with the person and Rename speaker. One click on a face sets the person filter, whose chip stands in the tools row with a cross. The caret, the sort chip and the person card open the app's own Menu panel, never a native menu.

`browserParticipants` in the speaker identity store reads each meeting's people through the same identity union the People page uses. `TranscriberPersonTrigger` opens the person card after a 500 ms hover, or on Control-Command-P for the selected row's first person, through the Menu panel host. A click opens People on that person. Rename speaker opens People with that person's inline rename, the same speaker rename path. The sidebar's Meetings row shows the nested, collapsible folder tree under it. A folder click there scopes this page to that folder, the selected folder highlights, and folder reorder and meeting drops work in the sidebar.

---

A meeting or folder is dragged with the app's own drag, so the closed hand stays until it ends. The held row is faint and a plate with its name follows the pointer. A folder or Unfiled that takes a meeting is outlined and reads "Drop here to move". A folder over a sibling shows a line between rows where it will land. A place that refuses says why, such as "Already in this folder". The action bar reads Drop to move and Cancel. Escape, a release outside the window and a lost window store nothing. A drop stores what it stored before, with the same notice and Command-Z.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/folder-drag-session.swift` | Shared | The drag of a meeting or folder: the held thing, the one target and the one end of every drag |
| `native/sources/native-app/folder-drag-rules.swift` | Shared | The pure rules of a drop: target, stored result, words and line |
| `native/sources/native-app/folder-drag-views.swift` | Shared | How rows take part, the plate and line over the window and the bar words |
| `native/sources/native-app/design-system/molecules/drag-feedback.swift` | Shared | The drag plate and drop outline |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | folderMeetingRows returns every live meeting as a light row for the summaries |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | browserParticipants reads each meeting's people through the People identity union |
| `native/sources/transcriber-core/storage-models.swift` | Shared | FolderMeetingRow holds the date, length and folder a summary reads |
| `native/sources/native-app/meetings-list-layout.swift` | Shared | The folder location, the summaries, the stored sorts and the pure browser rules |
| `native/sources/native-app/folders-tree.swift` | Shared | line 173: FoldersTree builds the one list rows and their spoken forms |
| `native/sources/native-app/folders-page.swift` | View | The one page: tools row, list, panel, keys and actions |
| `native/sources/native-app/folders-panel.swift` | Shared | The folder panel facts and panel |
| `native/sources/native-app/meetings-week.swift` | Shared | The week strip rules over the list |
| `native/sources/native-app/design-system/molecules/close-button.swift` | Shared | The transparent cross that closes the panel |
| `native/sources/native-app/design-system/organisms/person-card.swift` | View | The avatar stack and the person card trigger |
| `native/sources/native-app/meetings-view.swift` | Handler | The meeting and folder actions, filters and navigation helpers the page shares |
| `native/sources/native-app/controller.swift` | Handler | showMeetingsHome and openFolderBrowser land on the one page, scoped where a folder is named |
| `native/sources/native-app/design-system/organisms/sidebar-view.swift` | Handler | The Meetings row with the nested folder tree under it |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/folders-tree-tests.swift` | Automated test | Checks the tree rows, first use, the scoped form, the older row, the search and the date sort through the heads |
| `native/tests/transcriber-tests/meetings-week-tests.swift` | Automated test | Checks the week strip rules and the folder panel facts |
| `native/tests/transcriber-tests/meetings-navigation-tests.swift` | Automated test | Checks that every way in lands on the one page and that stored old settings decode with their sort |
| `native/tests/transcriber-tests/folder-drag-tests.swift` | Automated test | Checks drops, refusals, every ending and the spring |
| `native/tests/transcriber-tests/screenshot-reference-render-tests.swift` | Automated test | Draws the five states of the one page and the open person card |

## 3b. DESIGN REVIEW UPDATE

Meeting rows are title-first, with status tags and faces on the same line and faces collapsing to a count before the title shortens. The panel starts closed, so the list keeps its full width at rest, and a click opens the facts a person asked for. Open meeting and Open folder stand at the top of their panels. The cross is the shared transparent close button with a quiet plate under the pointer. Every row, day, block and "+N" has a visible hover state.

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
