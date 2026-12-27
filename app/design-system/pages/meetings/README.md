# Meetings

The Meetings page browses the meeting library and opens one meeting.

![Meetings](./screenshots/30a-meetings-desk.png)

| Fact | Value |
|---|---|
| Opens from | Sidebar, Command-1 |
| Main code | [`meetings-view.swift`](../../../native/sources/native-app/meetings-view.swift) |
| Words | [`meetings-copy.swift`](../../../native/sources/native-app/meetings-copy.swift) |

## What you can do

- Search meetings, folders and Unfiled and read the match counts.
- Filter by sort order, date range, scope and Privacy.
- Switch between Desk, Cards and Timeline.
- Read a meeting summary and tick its open tasks.
- Copy the summary or the notes.
- Move meetings and create, rename or delete folders.
- Use the Today band to join or record a meeting.
- Open the activity feed from the scope menu.

## Layout

| Area | Holds | Built from |
|---|---|---|
| Action bar | Place, Move, primary action, Ask and Actions | [Action bar](../../components/organisms/action-bar/README.md) |
| Path bar | Back, forward, path and count with recorded time | [Path bar](../../components/organisms/path-bar/README.md) |
| Today band | Today's events, finished group and next meeting | [Event card](../../components/molecules/event-card/README.md) |
| Page bar | Search, chips, count, Filter and view switch | [Page bar](../../components/molecules/page-bar/README.md) |
| Desk list | Date groups of rows with people and open task badges | [List row](../../components/molecules/list-row/README.md) |
| Reading area | Summary, decisions, action items and notes preview | [Markdown block](../../components/organisms/markdown-block/README.md) |
| Cards grid | Meeting cards grouped by week and month | [Card](../../components/organisms/card/README.md) |
| Timeline | Two weeks of day rows on an hour axis with a preview | [Event card](../../components/molecules/event-card/README.md) |
| Action panel | Filtered meeting and page actions | [Action panel](../../components/organisms/action-panel/README.md) |

## Window width

| Width | What changes |
|---|---|
| Under 760 points | The reading area folds away and a click opens the meeting. |
| 760 to 903 points | The preview takes 243 points and the places column 200 points. |
| 904 to 1011 points | The preview takes 284 points and the places column 220 points. |
| 1012 points and wider | The preview starts at 344 points and grows to 520 points. |
| Under 700 points | The meeting count leaves the page bar. |
| Under 480 points | The search row takes two lines. |

## States

| State | What shows | Picture |
|---|---|---|
| Empty library | One pane reads No meetings yet with Start meeting and Import audio. | [View](./screenshots/03-meetings-empty.png) |
| Empty folder | A folder drop hint with Start meeting and Import audio. | - |
| Search no match | The query, its scope and Clear search. | [View](./screenshots/01z4-meetings-search-matches.png) |
| Privacy on | The Privacy switch and its note under the bar. | [View](./screenshots/14c-meetings-privacy-on.png) |
| Quiet day | The Today header with the next event and no cards. | [View](./screenshots/02b-meetings-today-quiet-day.png) |
| Folded Today band | One header row with Next and its action. | [View](./screenshots/02w-meetings-day-folded.png) |
| Activity feed | One-line rows by day with the figures line above. | [View](./screenshots/14-meetings-activity.png) |
| Action panel | The selected meeting and page actions. | [View](./screenshots/01z3-meetings-today-actions.png) |

## Rules

### Action bar

- The action bar offers Move, Open meeting, Ask and Actions.
- In a tight window it gives up Ask first and then Move, which stay in Actions.

### Views

- A place without a picked view opens in Desk.
- Desk shows grouped rows beside a reading area.
- Cards shows meeting cards grouped by week and month.
- Timeline shows the current and previous week on an hour axis.
- View keys are Control-Command-4, 5 and 6 for Desk, Cards and Timeline.
- The view and sort are remembered per place.

### Today band

- The band sits above the browser at All meetings and at the Meetings root.
- A search or person filter hides it, and Timeline shows today as a row.
- The band folds to its header and remembers that choice.

### Reading and copying

- Copy summary takes the summary section, or the whole notes when none stands.
- The copy button dims while the meeting has no text to copy.
- A ticked task saves only while the stored notes still match.
- A refused save keeps the stored text and says so.

### Filing

- Drag a meeting onto a folder or choose Move to folder.
- Dropping an audio file on the page imports it.
- Folder actions create, rename, move, reorder and delete folders.
- The sidebar carries the same collapsible folder tree.

## Keyboard and VoiceOver

### Keyboard

- `Command-1`: opens Meetings.
- `Control-Command-4`, `5` and `6`: switch Desk, Cards and Timeline.
- `Command-K`: opens the action panel.
- `Command-J`: opens the Ask chat window.
- `Shift-Command-C`: copies the summary or notes.
- `Return` or double click: opens the selected meeting.
- `Command-[` and `Command-]`: go back and forward in page history.
- Arrow keys move the selection and letters select by title. Tab lands on a row or card, selects it and rings it.

### VoiceOver

- The list is named Meetings and a row reads its title, marks and open count.
- The Today band is named Today and the resize edge speaks rows or Folded.
- The Privacy switch announces when privacy turns on or off.
- The view switch reads View and names the three views with their keys.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/recipes/change-words.md)
- A picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/recipes/change-a-picture.md)

## More about this page

- [Views and Today](views.md)
- [Folder browser](folder-browser.md)
