# Folders

Folders is the scoped and unscoped tree of the Meetings page, under its week timeline, and files meetings and folders by drag.

![Folders](../meetings/screenshots/meetings-2.png)

| Fact | Value |
|---|---|
| Opens from | Sidebar Meetings row, a sidebar folder row, or Scope in Filter |
| Main code | [`folders-page.swift`](../../../native/sources/native-app/folders-page.swift) |
| Words | [`folders-copy.swift`](../../../native/sources/native-app/folders-copy.swift) |

## What you can do

- Open a folder or Unfiled in place to see its contents. A sidebar folder scopes the page to it.
- Show older meetings in an open folder.
- Search meetings and folders with match counts.
- Create a folder or rename, move and delete one.
- Sort the tree by name, people, date or length.
- Drag a meeting to a folder to move it.
- Drag a folder to reorder it among its siblings.
- Read a meeting or a folder in the side panel beside the list.

## Layout

| Area | Holds | Built from |
|---|---|---|
| Action bar | Meetings or the scoped folder name, primary action, Drop to move and Cancel | [Action bar](../../components/organisms/action-bar/README.md) |
| Week timeline | Seven day columns over the tree | [Event card](../../components/molecules/event-card/README.md) |
| Tools row | Search with a total count, set filter chips, Filter and New folder | [Search field](../../components/molecules/search-field/README.md) |
| Tree list | Name, Tasks, People, Date and time and Length columns | [Folder tree row](../../components/organisms/folder-tree-row/README.md) |
| Side panel | A meeting's notes or a folder's facts, opened by a click | [Detail pane](../../components/organisms/detail-pane/README.md) |
| Drag layer | Faint row, floating plate and drop line or outline | [Drag plate](../../components/molecules/drag-plate/README.md) |
| Action panel | Selected meeting or folder actions and page actions | [Action panel](../../components/organisms/action-panel/README.md) |

## Window width

| Width | What changes |
|---|---|
| Under 700 points | The tools row meeting count hides. |
| Panel open in a narrow window | The columns fold before the panel, in the order Tasks, People, Length, Date and time. |
| At the narrowest | Only Name stays, with at least 200 points. |
| Panel pull | The panel size runs from 240 to 560 points and keeps the list least width beside it. |
| No room for a chosen panel width | The chosen width waits for a wider window. |

## States

| State | What shows | Picture |
|---|---|---|
| No choice | The first row is acted on and no row wears the chosen plate, and no panel stands. | - |
| Open folder | Subfolders, two newest meetings and Show older meetings. | - |
| Chosen folder | The folder panel with Open folder at the top, its facts and sections. | - |
| Chosen meeting | The meeting panel with Open meeting at the top, summary, decisions and tasks. | - |
| Scoped folder | Only its subfolders and direct meetings, with a Meetings button back. | - |
| Search no match | No matches for the words, searched in All meetings, with Clear search. | [View](./screenshots/31d-folders-no-match.png) |
| Drag over folder | Drop outline and Drop here to move. | - |
| Drag order | A line between sibling rows shows the landing place. | - |
| Refused drop | Already in this folder, Same level only or Meetings only. | - |

## Rules

### Tree

- Unfiled stands first, then top folders in the sort order.
- The first use sorts by name and opens the top folders. Child folders start closed.
- An open folder shows subfolders before its direct meetings.
- Only direct meetings list inside a folder, while summaries count all below.
- Search opens every folder that holds a match and leaves stored expansion alone.
- A scoped folder shows only its subfolders and direct meetings.
- A folder click in the sidebar scopes this page to that folder.

### Drag

- A meeting moves into a dragged-over folder or Unfiled.
- A folder reorders only over a sibling at the same level.
- A closed folder springs open after 500 ms over a dragged meeting.
- A drop notice offers Undo, and Escape cancels a drag.
- Dropping a meeting onto the sidebar uses the same move.
- A drag on the bar reads Drop to move with Cancel.

### Panel

- The panel stands closed at rest until a click opens it. The cross and Esc close it.
- A meeting panel shows Open meeting at the top, then summary, decisions and tickable tasks. Nothing stands pinned at the foot.
- A folder panel shows Open folder at the top, its facts and sections.
- A line with no data is left out.
- The close button is the shared transparent part with a quiet hover plate.

## Keyboard and VoiceOver

### Keyboard

- `Up` and `Down`: walk the rows.
- `Left`: closes an open folder or picks its parent.
- `Right`: opens a closed folder.
- `Return` or `Command-Down`: opens the chosen row. `Escape` closes the panel first, then clears the search.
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

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-words.md)
- A picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-a-picture.md)
