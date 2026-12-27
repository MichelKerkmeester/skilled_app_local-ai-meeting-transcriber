# Section navigation

The question this guide answers: what draws the Settings page bar and its section navigation.

## In short

- From 1024 points the sections stand as a 180 point side list. Below, one menu sits over the page.
- The page keeps section back and forward history and reopens on its last section.

## Page bar

### Header

- The first row is the shared action bar with the gear glyph and Settings on the left.
- Find shows `Command-F`, Ask `Command-J` and Actions `Command-K`.
- A section with its own bar shows `Settings / <section>`, its count and actions.
- Ask stands on every section and dims while a shortcut records.
- Actions opens one panel with a filter, Find in settings, zoom and the eleven sections.

### Keys and focus

- `Command-K`: opens Actions under its button. `Command-F`: focuses page search.
- Actions, Find and a click in a search field end a shortcut recording.
- Opening Actions also closes Jump to section. The caret returns to the field that held it.
- The caret returns to page search while a query runs, or after Shortcuts had none.

## Section list

### Side list and menu

- The side list is 180 points wide, pulled from 180 to 320 points.
- Each row is 32 points high and shows the section name with no glyph.
- The open row takes the selected fill and primary ink. Other rows read secondary.
- Below 1024 points one menu shows the open section and each hit count.
- A section with no search hit dims to tertiary ink while a query runs.
- About carries a dot for an app update. Models carries one for a cleanup model update.
- VoiceOver reads `Update available` and `Cleanup model update available`.
- The list is marked `Settings sections`. A click opens the section at once.

### Search field

- The field tops the list, or sits over the page below 1024 points.
- It reads `Search settings…`, or `Search by action or key…` on Shortcuts.
- Models reads `Search settings and models…` and keeps the wide column less 16 points.
- Forms, results and Shortcuts take the 784 point form column.
- Models starts the field 16 points in. Others use the 20 point page inset.
- The field uses the bordered search chrome at the regular control height.

## Opening and leaving

- One route opens Settings for every caller: `Command-comma`, menus, the sidebar row and deep links.
- Any other sidebar row leaves Settings. Escape clears a query, then releases the field.
- Escape also cancels a shortcut recording and lets a list clear its own search.
- Command-W closes the main window, as on every page.
- Mouse back and forward and the trackpad swipe step the section history.
- At the ends of the history they step the app-wide page history.
- On Settings the sidebar Search row shows no key. `Command-F` finds a setting instead.

## Related

- [Settings](../settings/README.md)
- [Search results](./search.md)
- [Section panes and groups](./sections.md)
