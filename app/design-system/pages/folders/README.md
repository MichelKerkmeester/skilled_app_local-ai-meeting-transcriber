# Folders

Folders shows folders and meetings in one tree and files them by drag.

![Folders](../../components/organisms/folder-tree-row/folder-tree-row.png)

| Fact | Value |
|---|---|
| Opens from | Sidebar folder row, All folders in Meetings |
| Main code | [`folders-page.swift`](../../../native/sources/native-app/folders-page.swift) |
| Words | [`folders-copy.swift`](../../../native/sources/native-app/folders-copy.swift) |

## What you can do

- Open a folder or Unfiled in place to see its contents.
- Show older meetings in an open folder.
- Search meetings and folders with match counts.
- Create a folder or rename, move and delete one.
- Sort the tree by name, people, date or length.
- Drag a meeting to a folder to move it.
- Drag a folder to reorder it among its siblings.
- Read the meeting preview or folder summary beside the list.

## Layout

| Area | Holds | Built from |
|---|---|---|
| Action bar | Folders title, primary action, Drop to move and Cancel | [Action bar](../../components/organisms/action-bar/README.md) |
| Page bar | Meetings back link, All folders, facts, Privacy and New folder | [Page bar](../../components/molecules/page-bar/README.md) |
| Search row | Search meetings and folders with a total count | [Search field](../../components/molecules/search-field/README.md) |
| Tree list | Name, Tasks, People, Date, Time and Length columns | [Folder tree row](../../components/organisms/folder-tree-row/README.md) |
| Preview pane | Folder summary for a folder or meeting summary and tasks | [Folder tile](../../components/organisms/folder-tile/README.md) |
| Drag layer | Faint row, floating plate and drop line or outline | [Drag plate](../../components/molecules/drag-plate/README.md) |
| Action panel | Selected meeting or folder actions and page actions | [Action panel](../../components/organisms/action-panel/README.md) |

## Window width

| Width | What changes |
|---|---|
| Under 700 points | The header meeting count and recorded time hide. |
| Too narrow for the preview and list | The preview folds away first. |
| Too narrow for every column | Tasks, People, Length, Time and Date leave in that order. |
| At the narrowest | Only Name stays, with at least 200 points. |
| Preview pull | The preview size runs from 240 to 560 points and keeps 400 points of list. |
| No room for a chosen preview width | The preview folds away at its standard width. |

## States

| State | What shows | Picture |
|---|---|---|
| No choice | The first row is acted on and no row wears the chosen plate. | - |
| Open folder | Subfolders, two newest meetings and Show older meetings. | - |
| Chosen folder | Folder summary with tile, facts and three newest meetings. | - |
| Chosen meeting | Meeting preview with summary, tasks and Open meeting. | - |
| Search no match | No match with Clear search. | - |
| Drag over folder | Drop outline and Drop here to move. | - |
| Drag order | A line between sibling rows shows the landing place. | - |
| Refused drop | Already in this folder, Same level only or Meetings only. | - |

## Rules

### Tree

- Unfiled stands first, then top folders in sidebar order.
- An open folder shows subfolders before its direct meetings.
- Only direct meetings list inside a folder, while summaries count all below.
- Search opens every folder that holds a match and leaves stored expansion alone.
- No path bar and no Today band stand on this page.
- A folder click in the sidebar opens this page with that folder chosen.

### Drag

- A meeting moves into a dragged-over folder or Unfiled.
- A folder reorders only over a sibling at the same level.
- A closed folder springs open after 500 ms over a dragged meeting.
- A drop notice offers Undo, and Escape cancels a drag.
- Dropping a meeting onto the sidebar uses the same move.
- A drag on the bar reads Drop to move with Cancel.

### Preview

- A meeting preview shows summary, tasks and a pinned Open meeting button.
- A folder preview shows the folder tile, Last meeting, Recorded and People facts.
- The preview folds before a table column does.
- A double click on the preview edge returns the standard width.

## Keyboard and VoiceOver

### Keyboard

- `Up` and `Down`: walk the rows.
- `Left`: closes an open folder or picks its parent.
- `Right`: opens a closed folder.
- `Return` or `Command-Down`: opens the chosen row.
- `Command-Up`: selects the parent row.
- `Command-[` and `Command-]`: go back and forward.
- `Command-K`: opens the action panel.
- Type letters: select a row by its title.

### VoiceOver

- The list is named Folders.
- A folder row reads its name, meetings, newest date, open state and level.
- A meeting row reads its title, marks, open count, people, date, time and length.
- A drag target announces Move to or Place before or after.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/recipes/change-words.md)
- A picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/recipes/change-a-picture.md)
