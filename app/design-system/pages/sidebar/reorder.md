# Sidebar order and dragging

The question this guide answers: how sidebar destinations and sections move and what is remembered.

## In short

- Destinations move within their own section in expanded and icon layouts.
- Headings move whole sections.
- Only a completed drop changes the saved order.
- The order lives in `dashboard.sidebar.order.v1`.

## Moving rows

### Row drag

- Drag a row to the upper or lower half of another row. An accent insertion line marks the boundary.
- A row of another section never shows an insertion line. Move up and Move down step within a section.
- Meetings and its folders move as one destination. The line stays outside that group.
- Folders keep their own drag interaction with the closed hand held until the drag ends.
- The held row stays faint and a drag plate follows the pointer.

### Drop targets

- A folder that takes a meeting wears the drop outline. A folder over a sibling draws the row's drop line.
- A closed folder under a resting meeting opens after `TranscriberBrowserMetrics.hoverDelay` and closes again unless dropped into.
- A list scrolls while the pointer rests at its top or foot.
- The action bar reads `Drop to move` and Cancel with its esc cap.
- Escape, a release outside the window, a lost window and a page that goes away store nothing.
- A drop of an audio file from Finder stays a system drop.
- Reordering never selects a destination and never resets the composer draft.

## Moving sections

### Whole sections

- Library, Capture and App headings drag whole sections.
- The whole block is the drop target. The pointer's half places the same capsule mark above or below it.
- App carries Chat, the Terminal row and the model preparation card wherever it stands.
- Search, Start meeting and the header stay at the top. Only Settings stays pinned at the foot.
- The first drawn heading carries the top scroll mark. Row reveal and rail scrolling follow the shown order.

### Keys and saved order

- Number keys, the View menu, the Shortcuts page and rail tooltips count the shown destinations from the top without Calendar.
- Chat is Command-1 when App is first. Calendar keeps the fixed key Command-8.
- Terminal takes no number. Settings keeps Command-comma.
- A saved order from before Calendar gains it straight after Meetings.

## Menus and storage

- Heading menus and movable row menus offer Move section up, Move section down and Reset sidebar order.
- Headings take keyboard focus and offer VoiceOver actions with a drag hint.
- Moves use the shared navigation motion and respect Reduce Motion.
- Reset stores an empty value and restores both rows and sections.
- Section tokens stand beside row tokens. Unknown, repeated or missing tokens never drop a section.
- The drag types `com.skilled.transcriber.sidebar-tab` and `com.skilled.transcriber.sidebar-section` must stand in the packaged app's `UTExportedTypeDeclarations`.
- Folder and meeting drags keep `app.transcriber.local-filing`. Distinct payloads keep marks from crossing.
- Verify registration with a real pointer drop in the installed app, not only the order logic.

## Related

- [Sidebar](../sidebar/README.md)
- [Sidebar component](../../components/organisms/sidebar/README.md)
