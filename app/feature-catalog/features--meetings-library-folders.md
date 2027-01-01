---
title: "Skilled Transcriber app: Meetings library, folders"
description: "Feature catalog for the meetings library category of the app skill."
version: 1.1.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "meeting folders"
  - "new meeting folder"
  - "new subfolder"
  - "move meeting to folder"
  - "import files as meetings"
  - "import markdown file"
  - "import vtt or srt transcript"
  - "imported folder"
  - "folder browser"
  - "merged meetings browser"
  - "timeline folder tile"
  - "path bar menus"
  - "meetings view switch"
  - "person card"
  - "side panel"
---

# Skilled Transcriber app: Meetings library, folders

[All features](feature-catalog.md) · [Meeting folders](#meeting-folders) · [Import files as meetings](#import-files-as-meetings) · [Folder browser](#folder-browser)

---

## Meeting folders

Use meeting folders to group meetings into a tree of named folders. The Folders page shows the tree in one list, reached by All folders on the Meetings page or by a folder in the sidebar. The sidebar shows the tree under Meetings, and the meetings browser shows it in its first column.

### How it works

#### The Folders page

- Folders open in place in one list, under the fixed Meetings folder that holds every meeting from the newest to the oldest.
- Each folder row shows its name, its meeting count and a chevron for its subfolders.
- The sidebar's Meetings row shows the nested, collapsible folder tree under it.
- The Folders page header carries a New folder button, and the action panel offers "New folder".

#### Create and rename

- `createFolder(parent:)` creates "New Folder" at the top level or inside the chosen folder, reveals it on the Folders page and starts its inline name field.
- Return commits the name and Escape reverts it.
- The context menu on a folder row, the app's own Menu panel, offers "Open folder", "New folder", "New subfolder", "Rename" and "Move folder".
- The Move folder destination page lists "Top level" for a nested folder, then "Move up", "Move down" and "Delete folder…".
- A rename that cannot be saved says "Couldn't rename" with Try again.
- Command-Z takes back a rename of a folder or of a meeting, one rename in one step.

#### Move a folder or a meeting

- A folder move checks for a cycle and writes the new parent in one transaction.
- A refused move shows "Couldn't move <name>" with the reason and "Try again".
- A folder row can be dragged to reorder its siblings.
- A meeting row dropped on a folder or on Unfiled moves there. The reorder and the drop end in the same notice with Undo.
- "Move to folder" in the action panel of the Meetings list, Move in the row of actions above All meetings, or Shift-Command-M on the selected row, opens a page with "Unfiled", every other folder as a path and "New folder…", and leaves the meeting's current folder out.
- A choice calls `moveMeeting`, and `FilingNoticeBar` shows a card over the list titled "Moved to" and the folder with Undo for twelve seconds.
- When the selected meeting leaves the open folder, the next meeting takes the selection.
- A failed write keeps the meeting where it was and shows "Couldn't move" with Try again until it is answered. Command-Z also undoes the move.
- "New folder…" asks for a name and calls `createFolderAndMoveMeeting`.

#### Open folder and counts

- Open folder in a folder menu goes to that folder on the Meetings page. A folder row on the Folders page opens in place.
- `FolderBrowserLogic.entries` lists only meetings whose folderID equals the open folder.
- Meetings in descendant folders appear in those folders and in the parent's rolled-up counts and previews, not in its direct meeting rows.

#### Delete

- The sidebar and the Folders page ask with the same dialog, which names the folder and counts its meetings.
- A delete from the sidebar keeps the page you are on unless the Meetings list was showing that folder.
- Deleting a folder moves its meetings to unfiled and reparents its subfolders to the deleted folder's parent or to the top level.

#### The Meetings page tree

- The Meetings page shows every place in one folders tree, described in [Folder browser](#folder-browser).
- There is no Date or Folder switch in its bar. All meetings shows every meeting in the tree, and a folder scope narrows the tree to its own subfolders and direct meetings.
- The folder tree, its counts and the Move to folder flow above are unchanged.

### Limits

- A sibling with the same name stays allowed, so two siblings can share a name.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-core/dictation-store.swift` | Code | line 6494: createFolder inserts a folder row with an optional parent |
| `native/sources/native-app/meetings-view.swift` | Code | line 2030: createFolder makes a folder in the browsed place and starts its inline name field |
| `native/sources/native-app/controller.swift` | Code | `createFolder`, `createSubfolder`, `moveMeeting` and `deleteFolder` call the store and refresh app state |
| `native/sources/native-app/meetings-view.swift` | Code | line 1183: folderSections lists the folders a meeting can move to and offers a new folder |
| `native/sources/native-app/meetings-view.swift` | Code | line 2059: placeActions lists a folder's open, subfolder, rename, top-level and delete actions |
| `native/sources/native-app/meetings-list-layout.swift` | Code | line 2692: sections groups a place's meetings by day, or by week and month inside a folder |
| `native/sources/native-app/meetings-view.swift` | Code | line 2072: managedFolder adds the rename field, the context menu, reordering and meeting drops to a folder row |
| `native/sources/native-app/design-system/molecules/section-header.swift` | Code | line 13: TranscriberListSectionHeader draws one section header per date group |
| `native/tests/transcriber-tests/dictation-store-tests.swift` | Test | Covers folder creation, nesting, reparenting, deletion and meeting moves |
| `native/tests/transcriber-tests/meetings-folder-browser-tests.swift` | Test | Checks the merged places for All meetings, Unfiled and a nested folder, the week and month groups inside a folder and the inline folder name commit and revert |

Origin: fork-changed (meetings-list-review)

### Related

- [Meetings screen](features--meetings-library-meetings-list.md#meetings-screen) - Lists meetings and opens one
- [Meeting detail view](features--meetings-library-meeting-detail.md#meeting-detail-view) - Shows notes, transcript and media for one meeting

---

## Import files as meetings

Use file import to turn files into meetings. It reads `.md`, `.txt`, `.vtt` and `.srt` files, one, many or a folder, into a preview of meetings with dates, notes, transcripts, warnings and a content identity. Accepted items are stored in the top folder **Imported**.

**Example:** `transcriber-cli import notes.md transcript.vtt`

### How it works

#### The preview

- Each file becomes a preview item with its title, date and how sure that date is, notes, transcript, people, tags, content identity and warnings.
- The sheet "Import meetings" or the command line can change title, date, inclusion and paired transcript use before anything is written.
- The sheet takes files by dropping, by "Choose files…" and by files dropped on the Meetings page, where a white outline names the folder they go to.
- A wrong kind of file is named.
- The preview rows hold a title and a date to change, and the button names the number that will be stored.
- The file's change date is only offered.
- Files land in **Imported** and Granola meetings in **Granola**, said above the button.
- A dropped recording imports as before.

#### Reading files

- `FileImport.parse` is pure and works without disk. It reads YAML frontmatter, dates, notes and transcript sections from markdown and text, and cues from VTT and SRT.
- `FileImportReader` walks files and folders and decodes UTF-8, UTF-16 and Windows-1252.
- It applies the 50 MB limit, counts only supported files towards 10,000 and stops a walk after 200,000 entries.
- It skips unsupported entries and links out of the folder, and checks cancellation off the main thread.
- It returns `FileImportPreview` with `FileImportPreviewItem` rows.

#### Dates and titles

- Dates come from frontmatter keys first, then a `Date:` or `**Date:**` line in the first lines, then the file name.
- Accepted forms include `2026-12-28`, `2026-12-28 14:30`, ISO with a zone, `28.12.2026` and `28 Dec 2026`.
- A date alone uses noon local time with a no time warning.
- No date leaves the item not ready and asks for a date. The file change date is only a named suggestion and never used as the date.
- Titles come from frontmatter, else the first level-one heading which then leaves the notes, else the file name without its date.

#### Encodings and pairing

- UTF-16 without a byte order mark is read as such only when one byte order alone reads as one alphabet. Otherwise the file is read as before and warns that the encoding is unclear.
- Lines that continue a value in the frontmatter are kept.
- A list or a continued value of people becomes people, and a line that says more than a name stays under **File details**.
- A `.vtt` or `.srt` with lines that are in no cue keeps its raw text as transcript and warns.
- When a markdown file and its paired file both hold a transcript, the chosen one is the transcript and the other stands in the notes under `Transcript from <file name>`, with a warning.
- A `.vtt` or `.srt` beside a `.md` of the same name pairs into one item by default and the preview value keeps that choice.

#### Identity

- The identity is a hash of the text. A title or date that only the file name supplies is part of it, so one text under two such names is two meetings.
- Nothing changed in the preview changes it.
- A pair also records the identity of each file, so neither comes in again alone, and a pair with one file already imported lists the two separately.
- The same file name with other text becomes a new meeting with a preview warning.

#### Notes and transcripts

- Notes keep every non-transcript word as Markdown.
- Tags and unknown frontmatter keys stay at the end of the notes under **File details**, because a meeting has no tags of its own.
- Links and embedded picture text stay, and a picture gives a warning without being loaded.
- A transcript heading at any level moves that section to the transcript.
- VTT and SRT cues become stored timestamped speaker lines, same-speaker neighbours join, numbering, NOTE and STYLE blocks go, and the last cue end sets the duration.

#### Storage

- `MeetingExporter` output reads back with equal title, date, notes and transcript without changing the export format.
- `DictationStore.importFiles` stores accepted items, provenance and participants in one transaction.
- `MeetingSource.fileImport` (`file_import`) behaves as a normal structured meeting. Granola-only branches stay Granola-only.
- `transcriber-cli import` shows the same preview first and writes only with `--yes`.

### Limits

- A slash date such as `03/04/2026` is marked unclear and is not guessed.
- A file without a date is not taken until it has one.
- A file that was imported before is skipped, also after its meeting was deleted and purged.
- No HTML or script runs.
- No model summary, title or tag runs, nothing is sent anywhere, and hooks and auto-export do not run.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-core/file-import.swift` | Code | line 385: FileImport parses files, dates, notes, transcripts, pairing and preview values |
| `native/sources/transcriber-core/file-import.swift` | Code | line 215: FileImportPreviewItem is the preview row the page reads and edits |
| `native/sources/transcriber-core/file-import.swift` | Code | line 356: FileImportPreview holds the items and skipped files |
| `native/sources/transcriber-core/file-import-reader.swift` | Code | line 9: FileImportReader walks files and folders with limits and cancellation |
| `native/sources/transcriber-core/storage-models.swift` | Code | line 39: MeetingSource.fileImport is the stored source value |
| `native/sources/transcriber-core/dictation-store.swift` | Code | line 8843: importFiles stores accepted items in one transaction |
| `native/sources/transcriber-core/dictation-store.swift` | Code | line 8785: fileImportLibrarySnapshot supplies earlier identities and file names |
| `native/sources/native-app/import-meetings-view.swift` | Code | line 31: ImportMeetingsView draws the sheet |
| `native/sources/native-app/import-meetings-model.swift` | Code | line 65: ImportPreview holds what was read, its edits and the number to be stored |
| `native/sources/native-app/meetings-page-alerts.swift` | Code | line 64: MeetingsPageDrop opens the sheet and draws the outline |
| `native/sources/native-app/controller.swift` | Code | line 1709: importFileMeetings stores items without a hook or auto-export |
| `native/tests/transcriber-tests/file-import-reading-tests.swift` | Test | FileImportReadingTests covers dates, titles, notes, transcripts, pairing, encodings, limits and cancellation |
| `native/tests/transcriber-tests/file-import-reading-tests.swift` | Test | FileImportExportTests covers the app export round trip for invented meetings |
| `native/tests/transcriber-tests/import-meetings-tests.swift` | Test | ImportMeetingsTests covers the kinds taken, the button number, dates, the drop label and that reading writes nothing |
| `native/tests/transcriber-tests/file-import-store-tests.swift` | Test | FileImportStoreTests covers Imported, transactions, identity, duplicates, deletion and source behavior |

Origin: fork-added (file-import)

### Related

- [Export a meeting](features--export-and-hooks.md#export-a-meeting) - Exports a meeting that file import reads back
- [Import files from the command line](features--command-line-meetings.md#import-files-from-the-command-line) - The same reader behind transcriber-cli

---

## Folder browser

Use the folder browser to see every folder on the Meetings page in one list under the week timeline. Folders open in place with Unfiled first, and a folder scope shows only its subfolders and direct meetings. A click opens the side panel for a meeting or a folder, and meeting rows link their people to a hover person card.

### How it works

#### The page

- Meetings in the sidebar opens this page. The week timeline stands on top, described in [Today overview](features--meetings-library-today.md#today-overview).
- Under it the tools row holds the search field, the count and total length of the scope, the set filters as chips, Filter and New folder.
- The list starts with Meetings, a fixed folder of the app with every meeting from the newest to the oldest, whatever folder it is in. It opens with the five newest and a row for the older ones.
- Under it stand Unfiled and the folders, each opening in place with its subfolders, its two newest meetings and a row for the older ones.
- The edge between two column names can be pulled to make a column wider or narrower. A double click there brings back the standard width, and the widths are remembered at every zoom.
- Sidebar order, picked under Filter, lists the folders as the sidebar does, marks no column head and stays picked after a relaunch.
- The browser starts at `folderBrowserPage` in `meetings-view.swift`. Its views start at `FolderTile` in `meetings-folder-browser.swift` and `TranscriberPathBar` in `path-bar.swift`.

#### First use and sorting

- The first use sorts the folders by name and opens the top folders. Child folders start closed.
- What a person later opens, closes or sorts is remembered.
- Sorting by date stays possible through the Date and time column head, and every sort key stays in Filter and Actions.

#### Scope

- A folder clicked in the sidebar, or opened from its menu or from Scope in Filter, scopes the page to that folder.
- The scoped form shows only its subfolders and its direct meetings, and a Meetings button in the tools row goes back to all folders. The search field then names the folder.
- Search results, a person filter, a notification, a menu, a deep link and the command line all land on this page or on the meeting they name, through the same controller calls as before.

#### The side panel

- The side panel starts closed, so the list keeps its full width at rest, and a click on a meeting or a folder row opens it and shows the facts a person asked for. The cross and Esc close it.
- Its edge pulls with the shared pane divider between 240 and 560 points at its fluid standard, and the release stores the width in unzoomed points under the preview width, beside the list at every zoom.
- A double click on the edge returns to the standard width.
- A meeting panel shows the facts line, Open meeting at the top, faces, Summary, Decisions and tickable Action items.
- A folder panel shows its facts and sections from the data already read, computed off the main thread once per folder, and a line with no data is left out.
- Open meeting and Open folder stand at the top of their panels. The cross is the shared transparent close button with a quiet plate under the pointer.

#### How the list is built

- Its rules start at `FolderSummaryLogic` and `FolderBrowserLogic` in `meetings-list-layout.swift`.
- `FolderSummaryLogic.summaries` rolls each folder up from the light rows `DictationStore.folderMeetingRows` returns.
- The roll-up holds the meeting count at and under the folder, the newest date, the summed length, the distinct people, the subfolder count, the newest three meetings and the meetings of the last eight weeks.
- Unfiled holds the meetings whose folder is nil or gone.
- `FoldersTree.rows` builds the one list. The Meetings folder stands on top under `FoldersTree.libraryKey`, and its rows are `.recent`, so a meeting there and the same meeting in its folder stay two rows.
- After it Unfiled stands first, then the folders in the current sort order.
- Meetings inside a folder stand newest first, except where the sort is by their day or their length, so a name sort orders the folders alone.
- An open folder shows its folders, then its two newest meetings, then "Show N older meetings".
- A search keeps the matches and the folders above them and opens those folders.
- In a scope the same rules start at the scoped folder, with its subfolders closed on a first scoped visit and its direct meetings at the top level.
- Every row carries the same columns at every depth: Name, Tasks, People, Date and time and Length.
- A folder with no meeting and no folder inside draws no arrow.
- A length of a hundred hours or more reads in whole hours, such as "179h".
- The Date and time column carries a meeting day and clock time in one value, such as "13.11.2026 16:45".
- Meeting rows are title-first, with status tags and faces on the same line and faces collapsing to a count before the title shortens.
- Every row, day, block and "+N" has a visible hover state.

#### Narrow windows

- In a narrow window the open panel covers the search and list area under the week. The week stays in sight over it, and the list keeps its place under it.
- Beside the list the panel leaves first, then Tasks, People, Length and Date and time fold in that order. The name and the tree stay.

#### Stored state

- `FoldersPageState` keeps the open folders, the folders showing all their meetings, the chosen row, the scope and whether the panel stands open, while the app runs. `FoldersPageState.firstUse` is its first state.
- The sort stands in `MeetingsFolderBrowserMemory` under `meetings.folderBrowser.v1`, beside the per-place sorts.
- A stored view name of the old views reads as nothing and keeps its sort, so a library that opened in Desk, Cards or Timeline opens this page with its sort kept and nothing reset.
- A stored default sort from before the one page becomes the sort of the one page on its first open, so an older choice stands instead of the name sort of a fresh library.

#### The folder panel facts

- `FolderPanelLogic.stats` reads the folder panel facts from the light rows, the people by meeting and the open tasks of the notes already read.
- The facts are total length and average, longest meeting, next meeting, direct subfolders with their counts, meetings per week for the last eight weeks, people most often there, open tasks with their nearest dates and the recent meetings.
- The next meeting reads the coming calendar events that belong to the folder, by the folder of the last meeting of each event series as the week colours read it, beside any later stored meeting, so a planned meeting with no stored meeting still stands as the next one.
- `loadFolderStats` runs it in a detached utility task once per folder.
- It keeps only the newest read under a key with the subtree rows, the folders, the people, the coming events, the person filter, the reading revision, the library announcements and the day.
- A ticked task, a renamed folder or a changed filter reads afresh, while a click never waits for a store read. The facts of the same folder stay up until the new read lands.
- The panel shows a line only when the data for it stands.
- Its week bars are the shared chart bar scaled by the shared chart domain, with their width held to a maximum in a wide panel.
- Folder summaries follow a new time zone or calendar at once.

#### People

- Each meeting row shows up to three of its people as initials avatars. Hovering one opens a person card with Open in People, Meetings with the person and Rename speaker.
- One click on a face sets the person filter, whose chip stands in the tools row with a cross.
- The caret, the sort chip and the person card open the app's own Menu panel, never a native menu.
- `browserParticipants` in the speaker identity store reads each meeting's people through the same identity union the People page uses.
- `TranscriberPersonTrigger` opens the person card after a 500 ms hover, or on Control-Command-P for the selected row's first person, through the Menu panel host. Its people parts start at `TranscriberPersonTrigger` in `person-card.swift`.
- A click opens People on that person. Rename speaker opens People with that person's inline rename, the same speaker rename path.
- The sidebar's Meetings row shows the nested, collapsible folder tree under it. A folder click there scopes this page to that folder, the selected folder highlights, and folder reorder and meeting drops work in the sidebar.

#### Drag and drop

- A meeting or folder is dragged with the app's own drag, so the closed hand stays until it ends. The held row is faint and a plate with its name follows the pointer.
- A folder or Unfiled that takes a meeting is outlined and reads "Drop here to move".
- A folder over a sibling shows a line between rows where it will land.
- A place that refuses says why, such as "Already in this folder".
- The action bar reads Drop to move and Cancel.
- Escape, a release outside the window and a lost window store nothing.
- A drop stores what it stored before, with the same notice and Command-Z.

### Limits

- The fixed Meetings folder cannot be renamed, moved or deleted, and nothing can be dropped on it.
- A search and a folder scope leave the Meetings folder out.
- Nothing stands pinned at the foot of the panel.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/folder-drag-session.swift` | Code | The drag of a meeting or folder: the held thing, the one target and the one end of every drag |
| `native/sources/native-app/folder-drag-rules.swift` | Code | The pure rules of a drop: target, stored result, words and line |
| `native/sources/native-app/folder-drag-views.swift` | Code | How rows take part, the plate and line over the window and the bar words |
| `native/sources/native-app/design-system/molecules/drag-feedback.swift` | Code | The drag plate and drop outline |
| `native/sources/transcriber-core/dictation-store.swift` | Code | folderMeetingRows returns every live meeting as a light row for the summaries |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Code | browserParticipants reads each meeting's people through the People identity union |
| `native/sources/transcriber-core/storage-models.swift` | Code | FolderMeetingRow holds the date, length and folder a summary reads |
| `native/sources/native-app/meetings-list-layout.swift` | Code | The folder location, the summaries, the stored sorts and the pure browser rules |
| `native/sources/native-app/folders-tree.swift` | Code | line 173: FoldersTree builds the one list rows and their spoken forms |
| `native/sources/native-app/folders-page.swift` | Code | The one page: tools row, list, panel, keys and actions |
| `native/sources/native-app/folders-panel.swift` | Code | The folder panel facts and panel |
| `native/sources/native-app/meetings-week.swift` | Code | The week strip rules over the list |
| `native/sources/native-app/design-system/molecules/close-button.swift` | Code | The transparent cross that closes the panel |
| `native/sources/native-app/design-system/organisms/person-card.swift` | Code | The avatar stack and the person card trigger |
| `native/sources/native-app/meetings-view.swift` | Code | The meeting and folder actions, filters and navigation helpers the page shares |
| `native/sources/native-app/controller.swift` | Code | showMeetingsHome and openFolderBrowser land on the one page, scoped where a folder is named |
| `native/sources/native-app/design-system/organisms/sidebar-view.swift` | Code | The Meetings row with the nested folder tree under it |
| `native/tests/transcriber-tests/folders-tree-tests.swift` | Test | Checks the tree rows, first use, the scoped form, the older row, the search and the date sort through the heads |
| `native/tests/transcriber-tests/meetings-week-tests.swift` | Test | Checks the week strip rules and the folder panel facts |
| `native/tests/transcriber-tests/meetings-navigation-tests.swift` | Test | Checks that every way in lands on the one page and that stored old settings decode with their sort |
| `native/tests/transcriber-tests/folder-drag-tests.swift` | Test | Checks drops, refusals, every ending and the spring |
| `native/tests/transcriber-tests/screenshot-reference-render-tests.swift` | Test | Draws the five states of the one page and the open person card |

Origin: fork-changed (meetings-list-review)

### Related

- [Meeting folders](#meeting-folders) - Groups meetings into nested folders
- [Meetings screen](features--meetings-library-meetings-list.md#meetings-screen) - Lists meetings and opens one
- [Meetings list keyboard and actions](features--meetings-library-meetings-list.md#meetings-list-keyboard-and-actions) - Keyboard list, action bar and action panel
