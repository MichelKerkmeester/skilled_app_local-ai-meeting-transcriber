---
title: "Meeting folders"
description: "Meeting folders group meetings into a tree of named folders. The Folders page shows the tree in one list. The sidebar shows it under Meetings."
trigger_phrases:
  - "meeting folders"
  - "new meeting folder"
  - "new subfolder"
  - "move meeting to folder"
version: 1.0.0.0
---

# Meeting folders

## 1. OVERVIEW

Meeting folders group meetings into a tree of named folders.

The user meets folders on the Folders page, reached by All folders on the Meetings page or by a folder in the sidebar. Folders open in place in one list, under the fixed Meetings folder that holds every meeting from the newest to the oldest. Each folder row shows its name, its meeting count and a chevron for its subfolders. The sidebar's Meetings row also shows the nested, collapsible folder tree under it.

---

## 2. HOW IT WORKS

The Folders page header carries a New folder button, and the action panel offers "New folder". `createFolder(parent:)` creates "New Folder" at the top level or inside the chosen folder, reveals it on the Folders page and starts its inline name field: Return commits and Escape reverts. The context menu on a folder row, the app's own Menu panel, offers "Open folder", "New folder", "New subfolder", "Rename" and "Move folder", whose destination page lists "Top level" for a nested folder, then "Move up", "Move down" and "Delete folder…". A folder move checks for a cycle and writes the new parent in one transaction, and a refused move shows "Couldn't move <name>" with the reason and "Try again". A sibling with the same name stays allowed, so two siblings can share a name. A folder row can be dragged to reorder its siblings, and a meeting row dropped on a folder or on Unfiled moves there. Both end in the same notice with Undo.

A rename that cannot be saved says "Couldn't rename" with Try again. Command-Z takes back a rename of a folder or of a meeting, one rename in one step.

Open folder in a folder menu goes to that folder on the Meetings page. A folder row on the Folders page opens in place. `FolderBrowserLogic.entries` lists only meetings whose folderID equals the open folder. Meetings in descendant folders appear in those folders and in the parent's rolled-up counts and previews, not in its direct meeting rows.

"Move to folder" in the action panel of the Meetings list, Move in the row of actions above All meetings, or Shift-Command-M on the selected row, opens a page with "Unfiled", every other folder as a path and "New folder…", and leaves the meeting's current folder out. A choice calls `moveMeeting`, and `FilingNoticeBar` shows a card over the list titled "Moved to" and the folder with Undo for twelve seconds. When the selected meeting leaves the open folder, the next meeting takes the selection. A failed write keeps the meeting where it was and shows "Couldn't move" with Try again until it is answered, and Command-Z also undoes the move; "New folder…" asks for a name and calls `createFolderAndMoveMeeting`. The sidebar and the Folders page ask with the same dialog, which names the folder and counts its meetings. A delete from the sidebar keeps the page you are on unless the Meetings list was showing that folder. Deleting a folder moves its meetings to unfiled and reparents its subfolders to the deleted folder's parent or to the top level.

The Meetings page shows every place in one folders tree, described in [folder-browser.md](folder-browser.md). There is no Date or Folder switch in its bar: All meetings shows every meeting in the tree, and a folder scope narrows the tree to its own subfolders and direct meetings. The folder tree, its counts and the Move to folder flow above are unchanged.
---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-core/dictation-store.swift` | Shared | line 6491: createFolder inserts a folder row with an optional parent |
| `native/sources/native-app/meetings-view.swift` | Handler | line 2016: createFolder makes a folder in the browsed place and starts its inline name field |
| `native/sources/native-app/controller.swift` | Handler | `createFolder`, `createSubfolder`, `moveMeeting` and `deleteFolder` call the store and refresh app state |
| `native/sources/native-app/meetings-view.swift` | Handler | line 1172: folderSections lists the folders a meeting can move to and offers a new folder |
| `native/sources/native-app/meetings-view.swift` | Handler | line 2045: placeActions lists a folder's open, subfolder, rename, top-level and delete actions |
| `native/sources/native-app/meetings-list-layout.swift` | Shared | line 2686: sections groups a place's meetings by day, or by week and month inside a folder |
| `native/sources/native-app/meetings-view.swift` | Handler | line 2058: managedFolder adds the rename field, the context menu, reordering and meeting drops to a folder row |
| `native/sources/native-app/design-system/molecules/section-header.swift` | Shared | line 13: TranscriberListSectionHeader draws one section header per date group |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/dictation-store-tests.swift` | Automated test | Covers folder creation, nesting, reparenting, deletion and meeting moves |
| `native/tests/transcriber-tests/meetings-folder-browser-tests.swift` | Automated test | Checks the merged places for All meetings, Unfiled and a nested folder, the week and month groups inside a folder and the inline folder name commit and revert |

---

## 4. SOURCE METADATA

- Group: Meetings library
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `meetings-library/meeting-folders.md`
- Origin: fork-changed (meetings-list-review)

Related references:
- [meetings-screen.md](meetings-screen.md) - Lists meetings and opens one
- [meeting-detail.md](meeting-detail.md) - Shows notes, transcript and media for one meeting
