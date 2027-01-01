# Shortcuts

The Shortcuts page lists every app shortcut and lets you change the global ones.

![Shortcuts](./screenshots/22-shortcuts.png)

| Fact | Value |
|---|---|
| Opens from | Settings, Shortcuts section |
| Main code | [`shortcuts-view.swift`](../../../native/sources/native-app/shortcuts-view.swift) |
| Layout | [`shortcuts-table-layout.swift`](../../../native/sources/native-app/shortcuts-table-layout.swift) |
| Words | [`shortcuts-copy.swift`](../../../native/sources/native-app/shortcuts-copy.swift) |

## What you can do

- Search by action, area, scope or key.
- Filter rows by All, Changed or Free.
- Record, edit or clear a global shortcut.
- Add a shortcut that is off.
- Reset all shortcuts, delays and options to defaults.
- Open the action panel with `Command-K`.

## Layout

| Area | Holds |
|---|---|
| Page bar | Title, conflict count, filters, Record shortcut and Reset all |
| Shortcut table | Area headings and two-line rows with keys, scope and availability |
| Options | Recording mode, Hands-free mode, activation delays and Reset |

- Rows stand in the form column. Below 560 points the keys and buttons move under the row text.
- Area and Options headings read in gray capitals in the row name style, as every settings heading does.
- They keep the settings heading space, 32 points over and 8 under. VoiceOver reads the words as they stand in copy.
- The table scrolls under a More above cue. Area headings, rows and the Options heading and rows leave whole under it, so none stands cut at the top.
- Rows group by area in one fixed order from Recording to App and window.
- Global rows show editable key caps, Edit and Clear or Add shortcut. Every other row reads Fixed.
- A fixed row is read, not chosen. A click selects nothing, hover draws no plate, and the arrow keys walk over it.

## States

| State | What shows |
|---|---|
| Recording | `Press new keys…`, Cancel and the held keys |
| Saving | A spinner and `Saving…` |
| Off global shortcut | `Add shortcut` in place of its keys |
| Missing access | The missing grant, its reason and `Review access` |
| One conflict | The conflict chip starts `Replace shortcut` at once |
| Several conflicts | The chip visits each conflicted row in table order |
| Empty search or filter | An empty state with Clear search or Show all |

## Rules

- A conflict sentence under a row names the taken key and its owner.
- Clear turns a shortcut off and keeps its stored key.
- Delete while recording clears the shortcut. Escape keeps the saved key.
- Reset all asks first and restores shortcuts, delays and options.
- Find, Actions or a click in a search field ends a recording.
- Fixed rows cover menu bar items, list keys and the meeting page.
- A fixed row shows no toast and takes no active look. The selection stands only on the rows that can change, and VoiceOver still reads it as fixed.

## Keyboard and VoiceOver

- `Command-K`: opens Actions for the selected row and the page.
- Up and Down move the selection over the rows that can change, walking over the fixed ones. Return records on a global row.
- VoiceOver reads each row's help, keys and availability word.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-words.md)
- Picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-a-picture.md)
