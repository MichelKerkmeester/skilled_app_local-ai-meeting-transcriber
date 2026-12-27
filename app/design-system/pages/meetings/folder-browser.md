# Folder browser

This guide explains how Meetings browses folders and how the Folders page differs.

## In short

- Meetings shows Desk, Cards and Timeline in one browser.
- The Folders page opens folders in place as one tree of folders and meetings.
- A folder opens or closes in place, and its meetings stand under its subfolders.
- Every path part before the last opens its place on click.
- The caret beside a path part opens a Menu panel of places at that level.

## Meetings browser

### Path and places

### Path

- A folder or Unfiled page has one 40 point path bar above the content.
- The path bar has back, forward, the full path and the count with recorded time.
- At All meetings no path bar stands above the page bar.
- The path bar is drawn above the Today band, never under it.
- A path too long folds its middle into an ellipsis that lists hidden parts.

### Parts and menus

- A click on a path part opens that place and starts its list from the top.
- A click ends the search and person filter, while date range and source stay.
- The caret after a path part opens the places inside it.
- A secondary click on a path part opens the same menu.

### Sort and scope

- Sort keys are Name, Last meeting, Recorded time, Meetings and People.
- Each key sorts in both directions, with folders first and empty folders last.
- The sort and view are stored per place under `meetings.folderBrowser.v1`.
- A stored view the app does not know reads as no pick and keeps the sort.
- Use as defaults copies the place settings to the defaults and clears overrides.
- The Filter menu holds Sort by, Order, date range, scope and Privacy.
- Timeline rests the sort and says it always shows meetings in time order.

### Pane widths

- Desk list edge pulls between 240 and 560 points and keeps 400 points of reading.
- Timeline and Folders share one preview width from 240 to 560 points.
- A chosen width waits where the page has no room.
- A double click returns a pane edge to its standard width.
- Under 760 points the reading area folds away.
- From 1012 points the preview starts at 344 points and grows to 520 points.

### Keys

- Return or Command-Down opens the selected row.
- Command-Up goes to the enclosing place.
- Command-[ and Command-] go back and forward.
- Arrow keys walk the view.
- Typing letters selects by title.
- The mouse back and forward buttons and the trackpad swipe take the same step.

### People and filters

- A meeting row shows up to three people as initial avatars.
- Hovering a face opens the person card after 500 ms.
- The person card offers Open in People, Meetings with the person and Rename speaker.
- Control-Command-P opens the card for the selected row's first person.
- Meetings with the person sets a removable chip beside the search field.
- Clearing the filters removes the chip.
- Calendar associations mark an invitation, not verified attendance.

### Folder actions

- The sidebar carries the nested collapsible folder tree under Meetings.
- A sidebar folder click opens the Folders page with that folder chosen.
- Folder reorder and meeting drops work in the sidebar.
- New folder, Move folder, Rename and Delete folder stand in the folder menu.
- Moving a folder offers Top level and every other folder path.
- Move up and Move down rest on the first and last sibling with a reason.

## Folders page

- The Folders page is described in its own page document.
- It has no path bar and no Today band.
- It lists folders and meetings in one in-place tree.

## Related

- [Meetings](README.md)
- [Views and Today](views.md)
- [Folders](../folders/README.md)
