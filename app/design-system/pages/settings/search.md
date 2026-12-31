# Search results

The question this guide answers: how the Settings search field finds settings and shortcuts.

## In short

- One field searches the settings index and the Shortcuts table at once.
- Up and Down move the selection. Return or Go to setting opens it.
- A setting opens its section at its heading. A shortcut opens Shortcuts filtered with its row selected.

## Matches and header

### Matching and header

- A row matches when every typed word is in its label, description, definition label, heading or page.
- The index also carries the words of buttons, card titles, disclosure rows and plain rows that are no setting. Connect Google or Calendar accounts answer too.
- One walk over the page sources asks the index for each word drawn, so a new row without search words fails it.
- On the Settings page the head of the results is the page bar of the content column, its rule edge to edge.
- It takes the column's full width on the same edges, and the results and empty state stand in that column.
- The header names the query in quotes at the pane title role and gives its count.
- Then it shows Go to setting with a Return cap and Clear with an Escape cap.
- With no hit the header drops Go to setting. The page reads `No settings found` over `Try another word or clear your search.` and a primary Clear search button.

### Results and selection

- Each source group stands flat under its heading with tab path and count, and a hairline under the group.
- Matching settings keep their live controls. Matching shortcuts keep their key caps.
- Matching words carry the shared search highlight.
- While a query runs, each section row shows its hit count. A section with no hit dims.
- The first hit is selected in display order. Up and Down move the selection.
- The selected result stands on `surfaceSelected` among its rows. Return opens it.

## Filtering sections

- Models and Shortcuts filter their own rows. Their matches stay in place with live controls.
- Other matches follow in the list. Up and Down walk on from the last row into them.
- If no row matches and a setting does, the settings results take the rows' place.
- Back to results restores the last query after a hit opened its section.
- A shortcut result shows scope, availability, key cap and parent group.
- A missing permission shows beside its label with one Review access action.
- A result can open its recovery action, such as Download or Connect.

## Empty and cut results

- With nothing narrowing the search, no match suggests other words.
- With a filter active, the empty state offers Clear filters.
- Partial results keep the unavailable-source notice and Try again.
- A source group cut by the panel height counts with a plus.
- Query and scroll position survive crossing the 1024 point threshold.
- Escape clears a query in the field and stays on the page.

## Related

- [Settings](../settings/README.md)
- [Section navigation](./navigation.md)
- [Shortcuts](../shortcuts/README.md)
