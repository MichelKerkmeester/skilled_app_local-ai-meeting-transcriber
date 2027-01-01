# Meetings

The Meetings page is one folders list under a week timeline, with a side panel that opens on a click.

![Meetings](./screenshots/meetings-1.png)

| Fact | Value |
|---|---|
| Opens from | Sidebar, Command-1 |
| Main code | [`folders-page.swift`](../../../native/sources/native-app/folders-page.swift) |
| Words | [`meetings-copy.swift`](../../../native/sources/native-app/meetings-copy.swift) |

## What you can do

- Search meetings, folders and Unfiled and read the match counts.
- Filter by sort order, date range, scope, source and Privacy.
- Open folders in place and read their meetings in one tree. A sidebar folder scopes the page to that folder.
- Read a meeting or folder in the side panel and tick its open tasks.
- Copy the summary or the notes.
- Move meetings and create, rename or delete folders.
- Join or record the next meeting from the week timeline.
- Open the activity feed from the scope menu.

## Layout

| Area | Holds | Built from |
|---|---|---|
| Action bar | Place, Move, primary action, Ask and Actions | [Action bar](../../components/organisms/action-bar/README.md) |
| Week timeline | The shown day columns, week controls pinned right, month picker, the live line and the calendar access line under it | [Event card](../../components/molecules/event-card/README.md), [Notice](../../components/molecules/notice/README.md) |
| Tools row | Search, chips, count, Filter and New folder | [Page bar](../../components/molecules/page-bar/README.md) |
| Folders tree | Folders and meetings in one list at every depth | [Folder tree row](../../components/organisms/folder-tree-row/README.md) |
| Side panel | A meeting's notes or a folder's facts, with Open meeting or Open folder at the top | [Detail pane](../../components/organisms/detail-pane/README.md) |
| Action panel | Filtered meeting and page actions | [Action panel](../../components/organisms/action-panel/README.md) |

## Window width

| Width | What changes |
|---|---|
| Panel open | The columns fold in the order Tasks, People, Length, Date and time. |
| Under 700 points | The meeting count leaves the tools row. |
| Under 480 points | The search row takes two lines. |

## States

| State | What shows | Picture |
|---|---|---|
| Files held over | The white outline over the page and the folder the files go to. | [View](./screenshots/01n-meetings-held-file.png) |
| Empty library | Under the week, No meetings yet with Start meeting and Import audio, both bordered. No search row or column heads stand. | [View](./screenshots/meetings-12.png) |
| No calendar access | One quiet line under the week names the missing access with the Calendar page button. It never stands while the access is unknown or given. | [View](./screenshots/meetings-13.png) |
| Empty folder | Empty folder with Start meeting and Import audio in the scope. | [View](./screenshots/60b-meetings-folder-empty.png) |
| Search no match | No matches for the words, searched in the place, with Clear search and Search all meetings in a folder. | [View](./screenshots/60a2-meetings-folder-search-miss.png) |
| Privacy on | The Privacy switch in the tools row, lit. The list itself carries no note. | [View](./screenshots/14c-meetings-privacy-on.png) |
| Quiet week | Seven empty day columns and quiet words at the top of the list. | [View](./screenshots/meetings-10.png) |
| Folded week strip | The week header alone over the folders, with Calendar and Timeline on the right. | [View](./screenshots/02w-meetings-week-folded.png) |
| Activity feed | One-line rows by day with the figures line above. | [View](./screenshots/14-meetings-activity.png) |
| Action panel | The selected meeting and page actions. | [View](./screenshots/meetings-2.png) |

## Rules

### Action bar

- The action bar offers Move, Open meeting, Ask and Actions.
- A chosen folder that can move keeps Move beside the first action.
- The bar button and Shift-Command-M open its destinations page. A folder with nowhere to go keeps no Move.
- In a tight window it gives up Ask first and then Move, which stay in Actions.

### Folders tree

- With no meeting in the library, the welcome stands in place of the search row, the column heads and the tree. The tree returns with the first meeting.
- Unfiled stands first, then the folders in the sort order.
- An open folder shows its subfolders, its two newest meetings and a row for the older ones.
- The first use sorts by name and opens the top folders. Later opening, closing and sorting is remembered.
- Sorting by date stays possible through the Date and time head.
- Every column head starts or ends on the line of its values.

### Week timeline

- The strip stands always, also on an empty day or week.
- A busy day shows three blocks and a "+N" that opens the day in Calendar.
- Today is its number in a filled circle. A later week's first busy day wears a neutral ring.
- Each block is the shared meeting line in its row form, coloured by its folder.
- A block that is over and recorded stands grey in its words, the tertiary ink. Its bar keeps the folder colour.
- One never recorded keeps white words and its folder colour.
- Join stands beside the whole title where both fit.
- Where they do not, the title takes the whole row at rest and Join lies over its end under the pointer. It never changes length under the pointer.

### Days without meetings

- Days without meetings are hidden from the start, so shown days share the width evenly.
- The columns button shows all seven days and hides the empty ones again.
- A week without any meeting keeps all seven days, and one day only draws capped cards.
- With nothing left this week, the strip opens on the next busy week. With nothing coming at all, it shows this week and the list says so in quiet words.

### Days before today

- The past-days button stands beside the columns button, with its own word and mark.
- It hides the days before today in the week that holds it. Today always stays.
- A week wholly past or ahead keeps its days, so the strip is never empty.
- With both choices on and nothing left, the strip shows today.
- Off from the start, and the choice is remembered like the empty days.

### Fold and calendar access

- The strip folds to its header and remembers that choice.
- While no calendar can be read, one quiet line under the strip carries the Calendar page words and button.
- The line never stands while the access is unknown or given. The fold folds it away.

### Reading and copying

- Copy summary takes the summary section, or the whole notes when none stands.
- The copy button dims while the meeting has no text to copy.
- A ticked task saves only while the stored notes still match.
- A refused save keeps the stored text and says so.

### Filing

- Drag a meeting onto a folder or choose Move to folder.
- Dropping an audio file on the page imports it.
- Dropping meeting files or a Granola export opens the sheet Import meetings with them.
- While files are held over the page a white outline names the folder they go to.
- Folder actions create, rename, move, reorder and delete folders.
- The sidebar carries the same collapsible folder tree, and a folder click scopes this page.

## Keyboard and VoiceOver

### Keyboard

- `Command-1`: opens Meetings.
- `Command-K`: opens the action panel.
- `Command-J`: opens the Ask chat window.
- `Shift-Command-C`: copies the summary or notes.
- `Return` or double click: opens the selected meeting. On a folder it opens or closes it in place.
- `Escape`: closes the panel first, then clears the search.
- The floating Ask panel without a header has a cross beside Send that closes it.
- Arrow keys move the selection and letters select by title.

### Week and history keys

- `Command-T`: joins the next coming meeting, or chooses its block while a recording runs or no join stands.
- `Command-[` and `Command-]`: go back and forward in page history.

### VoiceOver

- The list is named Meetings. A row reads its title, marks and open count.
- A folder row reads its name, count, newest date and open state.
- The week strip names each day, and today only by its filled number.
- The Privacy switch announces when privacy turns on or off.
- The panel close button reads Close.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-words.md)
- A picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-a-picture.md)

## More about this page

- [Views and Today](views.md)
- [Folder browser](folder-browser.md)
