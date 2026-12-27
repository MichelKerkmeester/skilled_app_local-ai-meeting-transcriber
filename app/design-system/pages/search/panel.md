# Search panel details

The question this guide answers: what the global search panel draws in its row, empty, action and missing-source states.

## In short

- The search line is a bare 56 point bar with 14 point query text and a scope chip on the right.
- Rows are two lines at the two-line row height, 44 points.
- The panel is 12 points cornered and sits over a 60 percent black scrim.
- Last searches and last opened stand before any query.

## Search line and chip

- The scope chip reads `All kinds · By date` and opens the kind, date range and sort choices.
- It picks All or one kind: Meetings, Dictations, People, Commands, Quill, Cotypist or Chats.
- Results sort by Date or Matches. With Matches the chip reads `All kinds · By matches`.
- The chip replaces a row of kind chips, so nothing wraps or scrolls sideways.
- The field is a native text field, so composition, paste, dictation and undo work.
- The panel keeps the underlying page and chat draft mounted.

## Rows and filters

- Each result row shows the kind icon, title over excerpt with tinted matches, count and day.
- The excerpt is one sentence holding a match, with list marks removed and a long sentence trimmed before the hit.
- The app name leads the second line when one applies. A row whose excerpt repeats the title shows the app alone.
- Results group under a small gray kind heading with a count. Kind order keeps Meetings and Dictations first.
- The period choices are Any time, Today, Past 7 days and Past 30 days.
- Filter by app shows a row under the field and stays while it filters.
- Under 520 points the count column drops. Under 420 the day moves to the second line.
- A bounded result list names its cap: `Top 100 results · narrow your search for more`.

## Empty field and foot

- Last searches holds up to three searches with their day.
- Last opened holds up to four meetings with folder and length.
- Kind buttons stand under both lists. Both lists scroll together.
- Stored counts reserve rows before titles arrive, so the panel takes its height once.
- The 38 point action bar shows the count or `Type to search` on the left.
- On the right it shows Return (`Open` or `Show meetings`), Actions with Command-K and Close with the esc key cap.

## Actions and availability

### Actions

- The action panel offers Open, Copy text, Show more meetings, Back to people and Search filters.
- It also offers Remove from recent, Clear last searches, Clear last opened and Filter by app.
- Search in and Date range open as their own pages.
- Opening re-resolves the source. Short writing records show a selectable preview with Copy.
- Meetings and chats open their destinations.

### Availability and recents

- A deleted or unavailable item says `This item is temporarily unavailable.` while other results stay.
- When a source cannot be read, a helper row names the unavailable kinds with a quiet Retry action.
- Empty partial responses say no verified matches are available instead of claiming no history matches.
- Last searches and last opened stay in settings on this Mac. They hold search words and meeting ids only.
- Privacy mode hides both lists and reads them again at once if turned on while the panel is open.

## Related

- [Search](../search/README.md)
- [Search panel component](../../components/molecules/search-field/README.md)
