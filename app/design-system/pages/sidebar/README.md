# Sidebar

The sidebar lists the app screens and meeting folders and changes the screen when you choose a row.

![Sidebar](./screenshots/23h-sidebar-live-meeting.png)

| Fact | Value |
|---|---|
| Opens from | Every dashboard screen in the main window |
| Main code | [`sidebar-view.swift`](../../components/organisms/sidebar/README.md) |
| Layout | [`dashboard-root-view.swift`](../../../native/sources/native-app/dashboard-root-view.swift) |
| Model | [`dashboard-sidebar-presentation.swift`](../../../native/sources/native-app/dashboard-sidebar-presentation.swift) |

## What you can do

- Open a screen or a folder from the sidebar.
- Start a meeting or open the running meeting from the live pill.
- Search all history from the Search row.
- Collapse the sidebar to the 68 point icon rail.
- Drag the trailing edge to change its width.
- Make, rename, fold, move and remove your own groups of rows, or reset the sidebar.
- Create, rename, move or delete a folder in the tree.
- Open Settings from the pinned row at the foot.

## Layout

| Area | Holds |
|---|---|
| Header | Brand mark and Transcriber, with the collapse toggle |
| Capture | Start meeting button, or the live meeting pill and Stop |
| Search | Search row with its key cap |
| List | The Menu label with its rows, then each group under its heading |
| Footer | Chat and Terminal between two dividers, then the Settings row with its update badge |

- Rows are 28 points high, one point apart, with 13 point labels.
- Menu starts with Insights, Calendar, Meetings with its folder tree, People, Dictionary, Templates and Dictations.
- Chat and Terminal stay fixed above Settings.
- An expanded sidebar is 196 points wide and pulled between 168 and 320 points.
- The icon rail is 68 points wide and keeps only its icons with the keys in tooltips.
- Every count stands directly right of its word where a row has one, in the quiet `textTertiary` ink. Folder rows draw no count, and the pointer shows the row's key at the right end.
- The key and the New tag take the room they draw and keep none while nothing shows.
- On a narrow column a count gives way only when word, gap and count do not fit.

## States

| State | What shows |
|---|---|
| Regular expanded | The full column beside the detail |
| Regular collapsed | The 68 point icon rail beside the detail |
| Compact closed | The icon rail below 760 points |
| Compact overlay | The 196 point column over the detail with a scrim |
| Recording | Meetings row carries a red dot and elapsed time, or an amber dot while paused |
| Processing | A pill under Start meeting with the amber dot and spinner |
| Update waiting | An `Update` or `Ready` capsule on the Settings row |
| Selected row | The selected fill and primary ink |
| Folded parent | A quiet plate and chevron naming the open folder inside |
| Closed folders | Every folder that holds folders starts closed and the opened ones are remembered between starts |

## Rules

### Folder tree

- Folders in the Meetings tree start closed, also a new folder and one that gains its first subfolder later.
- The folders a person opened are remembered between starts under `dashboard.sidebar.openFolders.v1`.
- New subfolder and a move into a folder open that folder. A meeting held over a closed folder opens it and closes it again.
- A folder opened from another page does not open the tree and the closed parent shows the selected folder's name.

### Breakpoint and overlay

- Below 760 points at actual size the window starts with the compact rail.
- The overlay closes on an outside click, its close button, Escape, Control-Command-S, a chosen destination and the window growing past 760 points.
- Opening the overlay moves focus inside it. Closing returns focus to the rail toggle unless a destination was chosen.
- The compact rail scrolls the selected row to its centre, Terminal included.
- The detail keeps its width while the overlay is open.
- The regular collapse choice is remembered across a compact round trip.

### Toggle and badges

- Control-Command-S toggles the sidebar in both modes from the View menu, the toggle tooltip and the Command-K row.
- Selecting Meetings or its icon during a recording opens the live meeting instead of leaving it.
- The Settings row opens the page on the section whose badge it carries.
- An app update wins over a cleanup model update when both wait.

## Keyboard and VoiceOver

- `Control-Command-S`: shows or hides the sidebar.
- Up and Down walk rows, headings and the tree. Left folds or leaves a parent and Right unfolds or enters it.
- Option-Command-Up and Down move the focused row or group while the sidebar holds the keyboard.
- Shift-F10 or Menu opens the row's action panel.
- VoiceOver reads each folder's full path, level, count and open state, and each group's name, row count and open state.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-words.md)
- Picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-a-picture.md)

## More about this page

- [Sidebar groups and dragging](./reorder.md)
- [Sidebar component](../../components/organisms/sidebar/README.md)
- [Sidebar overlay component](../../components/organisms/sidebar-overlay/README.md)
