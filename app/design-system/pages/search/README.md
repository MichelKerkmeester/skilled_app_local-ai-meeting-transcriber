# Search

Global search finds meetings, dictations, people and history from one panel.

![Search](./screenshots/46b-panel-global-search-results.png)

| Fact | Value |
|---|---|
| Opens from | Sidebar Search row, `Command-F` outside Settings |
| Main code | [`global-search-panel.swift`](../../../native/sources/native-app/global-search-panel.swift) |
| Layout | [`global-search-layout.swift`](../../../native/sources/native-app/global-search-layout.swift) |
| Words | [`search-copy.swift`](../../../native/sources/native-app/search-copy.swift) |

## What you can do

- Type to search all kinds or choose a kind or people.
- Filter by date range, app or person.
- Sort results by date or match count.
- Open a result or copy its text preview.
- Run a last search again or reopen a meeting.
- Open Actions for the selected result or search filters.
- See unavailable sources and try again.

## Layout

| Area | Holds |
|---|---|
| Search line | Query field with clear cross and scope chip |
| Filter row | App filter while it applies |
| Results | Kind headings and two-line rows with count and day |
| Action bar | Result count or hint, Open, Actions and Close |

- The panel is 680 points wide, 80 points under the window top, at `cornerPanel` radius.
- It keeps its height while loading and grows for results or actions.
- Under 520 points the count column drops. Under 420 the day moves.
- The page stays mounted under a 60 percent scrim.
- The field is a bare 56 point search bar with 14 point query text and a scope chip.

## States

| State | What shows |
|---|---|
| Empty | Last searches, last opened and kind buttons |
| Searching | `Searching…` in place of the count |
| People | The people list with meeting counts |
| No matches | Other words, Clear filters or Try again |
| Unavailable source | A helper row naming the source with Retry |
| Privacy mode | Both recent lists are hidden |

## Rules

- Results group by kind in a fixed order. Up and Down walk them.
- The scope chip holds kind, date, app filter and sort order.
- A query matches a document holding every word. Quoted words stay together.
- The panel rechecks its query while visible and keeps selection.
- Opening a meeting lands on the notes or transcript match.
- Last searches and last opened stay on this Mac and hold words and ids.
- Nothing new is kept in privacy mode.

## Keyboard and VoiceOver

- `Command-F`: opens the panel. Escape clears a query, then closes it.
- Up and Down move the selection. Return opens it. `Command-K`: Actions.
- Tab moves between field, app filter and kind buttons.
- VoiceOver reads the count and the match highlight.
- It is told the row the arrows choose, and after typing the count.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-words.md)
- Picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-a-picture.md)

## More about this page

- [Search panel details](./panel.md)
