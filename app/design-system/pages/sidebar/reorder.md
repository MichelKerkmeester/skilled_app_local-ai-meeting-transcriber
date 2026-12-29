# Sidebar groups and dragging

The question this guide answers: how sidebar rows and groups move and what is remembered.

## In short

- A row moves within Menu, within a group or between them.
- A group moves among the groups. Menu stays first.
- Only a completed drop or a menu choice changes the saved layout.
- The layout lives in `dashboard.sidebar.layout.v2`.

## Moving rows

### Row drag

- Drag a row to the upper or lower half of another row. An insertion line marks where it lands.
- Drop a row on a folded or empty group to put it in that group.
- Drop a row on the **New group** slot, shown only while dragging, to make a group with it.
- Meetings and its folders move as one destination. The line stays outside that block.
- Chat and Terminal do not drag and take no drop.
- Folders keep their own drag interaction with the closed hand held until the drag ends.

### Drop targets

- A folder that takes a meeting wears the drop outline. A folder over a sibling draws the row's drop line.
- A closed folder under a resting meeting opens after `TranscriberBrowserMetrics.hoverDelay` and closes again unless dropped into.
- A list scrolls while the pointer rests at its top or foot.
- The action bar reads `Drop to move` and Cancel with its esc cap.
- Escape, a release outside the window, a lost window and a page that goes away store nothing.
- A drop of an audio file from Finder stays a system drop.
- Reordering never selects a destination and never resets the composer draft.

## Groups

- Make one from a row's menu, the **New group** row below the list, the View menu or Command-K.
- Return saves the name. Escape and an empty name undo the whole step.
- Drag a heading to move the group. The heading menu has Rename, Fold, Move up, Move down, Remove group and Reset sidebar.
- Removing a group or resetting the sidebar offers Undo.

## Keys and saved layout

- Number keys are fixed per destination, so a move never changes a key. Calendar keeps Command-8.
- Terminal takes no number. Settings keeps Command-comma.
- The older `dashboard.sidebar.order.v1` value is left unread.
- The drag types `com.skilled.transcriber.sidebar-tab` and `com.skilled.transcriber.sidebar-section` must stand in the packaged app's `UTExportedTypeDeclarations`.
- Folder and meeting drags keep `app.transcriber.local-filing`. Distinct payloads keep marks from crossing.
- Verify registration with a real pointer drop in the installed app, not only the layout logic.

## Related

- [Sidebar](./README.md)
- [Sidebar component](../../components/organisms/sidebar/README.md)
