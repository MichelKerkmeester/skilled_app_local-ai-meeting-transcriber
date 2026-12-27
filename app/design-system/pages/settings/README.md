# Settings

Settings is a page of the main window that holds every preference and links to Models, Shortcuts and About.

![Settings](./screenshots/23g-settings-page.png)

| Fact | Value |
|---|---|
| Opens from | Sidebar Settings row, `Command-comma`, app menu |
| Main code | [`settings-page.swift`](../../../native/sources/native-app/settings-page.swift) |
| Panes | [`settings-view.swift`](../../../native/sources/native-app/settings-view.swift) |
| Words | [`settings-copy.swift`](../../../native/sources/native-app/settings-copy.swift) |

## What you can do

- Open one of eleven sections.
- Search settings and shortcuts.
- Change a setting live.
- Open a found result.
- Grant a missing permission or review access.
- Open Models, Shortcuts and About here.
- Turn on privacy mode or clear history.
- Set when meeting audio is deleted.

## Layout

| Area | Holds |
|---|---|
| Header | Title, count, Find, Ask and Actions |
| Section navigation | Side list from 1024 points or menu |
| Search field | In the list or over the page |
| Section pane | Grouped cards in the form column |

- The side list is 180 points wide, pulled from 180 to 320. The form stops at 784.
- Rows are 46 points high, or 60 with a description. Below 540 points controls stack.
- A card's menus share one width between 160 and 240 points.
- A dependent row stands 24 points in and rides its switch.

## States

| State | What shows |
|---|---|
| Loading | Heading and row bars, read as `Loading settings` |
| Search results | Matching settings in cards, then shortcuts |
| No matches | `No settings found`, a hint and Clear search |
| Update waiting | An accent dot on About or Models |
| Shortcut recording | Ask dims, Find keeps keys, Actions drops its key |
| Permission missing | The grant, its reason and `Review access` |

## Rules

- Settings is a page, not a window. A sidebar row leaves it and Escape never does.
- `Command-comma` and deep links open Settings on their section.
- The page reopens on the last section under `settings.window.tab.v1`.
- Privacy mode is off by default and stays local.
- Menus, checkboxes and date fields use the app's own controls.
- Pasted fields wear the one field face and draw the shared ring for click, Tab or Shift-Tab.
- The paste shortcut closes on key caps. The template sheet actions stand in the sheet footer.
- Confirmation and alert titles keep sentence case, as every settings title does.

## Keyboard and VoiceOver

- `Command-F`: page search. `Shift-Command-F`: global search.
- `Command-J`: Ask or the chat window. `Command-K`: Actions.
- Escape clears the query, then leaves the field. `Command-W` closes the window.
- Back and forward history follows the mouse buttons and trackpad swipe.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/recipes/change-words.md)
- Picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/recipes/change-a-picture.md)

## More about this page

- [Section navigation](./navigation.md)
- [Search results](./search.md)
- [Section panes and groups](./sections.md)
- [Audio clean-up dialog and removed audio line](./audio-cleanup.md)
- [Privacy mode](./privacy-mode.md)
