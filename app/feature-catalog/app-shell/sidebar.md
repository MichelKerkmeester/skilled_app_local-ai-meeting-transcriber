---
title: "Sidebar navigation"
description: "The sidebar lists the app screens and the meeting folders and changes the screen when a person selects a row."
trigger_phrases:
  - "sidebar navigation"
  - "dashboard sidebar"
  - "meeting folders sidebar"
  - "insights sidebar row"
  - "collapse sidebar"
version: 1.0.0.0
---

# Sidebar navigation

## 1. OVERVIEW

The sidebar lists the app screens and the meeting folders and changes the screen when a person selects a row.

A person uses it inside the dashboard window. It can collapse to a narrow rail of icons. Below the compact breakpoint the sidebar starts as the rail and opens the full sidebar as a dismissable overlay above the detail, as the responsive sidebar overlay entry describes.

An available app update shows Update on the Settings row and a downloaded app update shows Ready. Otherwise a pending cleanup-model update shows Update, with the app update winning when both exist.

---

## 2. HOW IT WORKS

The expanded sidebar is 196 points wide and keeps the titlebar's height clear for the traffic lights. A screen that opens on a 48 point bar runs up to the window's top edge beside it, every other screen keeps that strip clear, and the strips move the window. It shows the four bar logo and the "Transcriber" name, with no greeting, then a full-width primary "Start meeting" button pinned under the header on every page, then a "Search" row that opens the global search panel and shows its Command-F key cap, except on the Settings page, where Command-F finds a setting and the page's header shows the key. The icon rail's Search button names the key in its tooltip by the same rule. Start meeting calls `startMeetingFromCurrentPage`, which runs `startQuickNoteMeeting` with the selected folder while the Meetings page shows one and no folder elsewhere, and shows the Command-N key cap. Command-N belongs to the window, so it starts a meeting from any page, also when a narrow window hides the sidebar. Shift-Command-N adds a word or creates a template on those pages. While a meeting records the button becomes a two line live pill that opens the live meeting in one click, with Stop inside it, which asks the same question as every other Stop: a red dot in the icon column, the meeting title, and under it Recording and the elapsed time, at the text size of the other rows. A paused meeting shows an amber dot and Paused. A meeting that is processing leaves the button in place and adds its own pill under it, with the amber dot, Processing and a spinner, which opens its page. In the rail the pill keeps the dot with the elapsed time under it, and its tooltip names the title and the state. Stop stands well clear of it there. The collapsed rail shows the icon-only button with the same tooltip. `SidebarCaptureLogic` holds the state, folder and shortcut rules. Rows are 28 points high (`SidebarMetrics.rowHeight`), one point apart, with 13 point labels, under the label "Menu" and the person's own group headings, as [sidebar-order.md](sidebar-order.md) describes. Chat opens the Chat page and Terminal opens its page. Both stand fixed above Settings between two hairlines. One "Settings" row sits at the foot of the column and opens the Settings page in the main window like any other destination, so it is selected while that page is open. It shows Command-comma under the pointer and carries an Update or Ready badge when an app or cleanup model update is pending. The model preparation card stands above the upper hairline. The Timeline list lives in Meetings.

A row shows its count directly to the right of its word where it has one, in the one shared count part, in the quiet `textTertiary` ink that keeps at least 4.5:1 on every plate a row takes: "Meetings" counts every meeting, "Dictations" counts the dictations, "Dictionary" its words and "Calendar" the meetings still to come today, with no count at zero, and folder rows draw no count. With the pointer over a row, the row shows the View menu key that opens it at the right end while its count stays beside its word, and its tooltip names the key. Each destination keeps its key wherever it stands, Command-1 to Command-8, as [sidebar-order.md](sidebar-order.md) lists them. Terminal has none and "Settings" keeps Command-comma. The "New" tag on "Insights" stays until the page is first opened and uses the neutral gray tag, not the accent. The mark at the right takes the room it draws and keeps none while it draws nothing, so on a narrow column the count stands while word, gap and count fit in the room that is really free, and gives way only to a key sign or tag really on show, before the word could be cut.
The Settings row at the foot reserves the icon column and the whole "Settings" label, then draws `TranscriberUpdateBadge` beside it. The badge is one text-only Update or Ready capsule at both sizes. The indicator size keeps the word with tighter horizontal padding before the fixed Settings label could truncate. The row announces the waiting update through its accessibility value and tooltip while keeping the same Settings destination. The shortcut hint and the New tag take the room they draw at the right end and keep none while nothing shows there, so revealing the key on pointer hover or keyboard focus moves nothing at the standard width, and the same hint shows on both. A New tag retires for good after its destination is visited.


The "Meetings" row opens the whole library and carries the nested, collapsible folder tree indented under it, each folder with a disclosure chevron for subfolders at the right end of its row. Folders that hold folders start closed, also a new folder and a folder that gains its first subfolder later. The folders a person opened are remembered between starts under `dashboard.sidebar.openFolders.v1` through the store passed to `DashboardSidebarPresentation`. Ids of folders that are gone leave the stored value at the next write, and an empty folder list at start leaves it alone. `FolderTreeMemo` works out the closed folders once per change of the folders or the opened set, so no row repeats that work. New subfolder and a move into a folder open that folder. A meeting held over a closed folder opens it and closes it again. A folder opened from another page does not open the tree and a closed folder that holds the selected folder shows its name. The folder list on the Meetings page keeps its own state: its first use sorts by name, opens the top folders and Unfiled and keeps child folders closed. The arrow at the right end folds the tree away, so its icon and name line up with the other pages. Before the arrow stands a plus button that creates a folder named "New Folder" and opens its rename field, both always visible. Folder rows with subfolders have their arrow in the same place at the right end, and a thin line under a parent marks the rows nested below it. With no folders the arrow is omitted and the plus stays. A folded parent that holds the selected folder keeps a quiet plate and a bright arrow, and its tooltip and VoiceOver name the folder it contains. The "Meetings" row takes the same plate while the whole tree is folded. Every folder names its whole path in its tooltip and to VoiceOver, with its level, its meeting count and whether it is open, so two folders with one name stay apart. When the row cuts the name, `SidebarNameTipOverlay` shows it whole beside the row after the pointer rests there for half a second, past the edge of the sidebar, with the folders above it on a second line. It takes the place of the system tooltip for that row. A press, a drag, an open menu or leaving the row puts it away. The title of the running meeting works the same way. With the keyboard in the tree, Up and Down walk the visible rows, Left folds a parent or goes to the row that holds it, and Right unfolds a parent or enters it. Folding a parent moves the keyboard to it when it stood inside. `SidebarTreeKeys` holds the rules, and the page beside the sidebar leaves its list keys alone while any control of the sidebar holds the keyboard, so Space reaches a focused Start meeting or Stop. On the page itself Space presses a focused button before it types into the list or plays a voice. A focused folder shows its grip, which is the next focus stop and opens the same panel. A press in the page ends that hold through `SidebarPagePressMonitor`, so the arrows and Return go to the list again. Shift-F10 or the Menu key opens the action panel of the focused folder or destination row, and opening it leaves the page where it is. A folder click opens the Folders page with that folder revealed through `controller.openFoldersPage(revealing:)`. The selected folder takes the selected fill there. A folder can be dragged to reorder its siblings through `FolderDropDelegate`, a dragged meeting can be dropped on a folder to move it there, and a folder context menu offers "Open folder", "New folder", "New subfolder", "Rename", "Move folder" with a destination page that starts at "Top level" on a subfolder, "Move up" and "Move down" among its siblings, which are disabled at either end, and "Delete folder…". Renaming edits in place in the shared outlined text field, and Escape cancels the name. Return and Escape both give the keyboard back to the folder's row, and deleting a focused folder gives it to the row above it in the tree. An empty name shows "Enter a folder name" and a sibling with the same name shows "Name already in use" on one line under the field, and editing continues. This tree was restored by operator decision after the merged browser had dropped it.

The six-dot grip takes the empty leading slot on hover, on keyboard focus and while the row drags. The folder grip shows an open hand under the pointer through `TranscriberDragHandCursorModifier`. A folder drag is the app's own drag, so its closed hand stays until the drag ends. Release, cancellation, a hidden handle and a window without the keyboard restore the arrow. Whole folder rows, destination rows and group headings keep the click pointer. Dragging a meeting outlines the destination, names it and unfolds a closed parent after a pause. Dragging a folder shows an insertion line before or after a sibling subtree. A dashed edge explains a blocked drop across parents. Move up and Move down use the same ordering rule. A successful move offers Undo in the shared notice. A failed write offers Try again. If the destination disappeared, the picker opens with the remaining paths. The drag carries the type `app.transcriber.local-filing`, which the app bundle exports. The Move to folder page opens with its search field, since a library can hold many paths.

Selecting a row sets `appState.selectedTab`. Meetings, Chat and the Settings row route through controller methods such as `showMeetingsHome`, `showMeetingChatIndex` and `openSettings`, and a folder row also calls `openFoldersPage(revealing:)`. The "People" row is a plain row, so it only sets `appState.selectedTab`. `SidebarToggleButton` collapses the sidebar to an icon rail, which keeps the screen icons in the sidebar's order with a short rule before the rows without a group and before each group, their names, group and keys in the tooltips, and the search button. Chat and Terminal stay pinned between two rules above Settings. The rail centres the selected row and the compact overlay opens the keyboard on the row of the page behind it. Its label reads Hide sidebar or Show sidebar and its tooltip adds the key, such as **Hide sidebar ⌃⌘S**. Control-Command-S does the same from anywhere in the dashboard window, through the View menu's **Show Sidebar** or **Hide Sidebar** item, and each dashboard page's Command-K panel ends with the same row and its key cap. `DashboardSidebarCommand` holds the key and the words for all of them. The column keeps its pinned leading edge, so no row is clipped on the left, also when a deeply nested folder is wider than the column. A list that hides rows fades at that edge, and its scroll bar lies over the rows and takes no width from them.

Below the compact breakpoint of 760 points at actual size, compared in unzoomed points like `usesCompactQuickNotes`, the sidebar starts as the 68 point icon rail whatever the regular collapse choice is. The rail's expand toggle opens the full 196 point sidebar as an overlay above the detail in a raised surface with a shadow and a scrim. The overlay closes on a click or tap outside it through `TranscriberOverlayDismissLayer`, its close button, Escape, choosing a destination row, and the window growing past the breakpoint. The detail keeps its width and does not reflow. The regular collapse choice is remembered across the round trip. `DashboardSidebarPresentation` owns the mode, the regular choice and the overlay open state. See [sidebar-overlay.md](sidebar-overlay.md).

While a meeting records, the "Meetings" row carries a red dot and the time since the capture started, or an amber dot alone while the capture is paused, read to VoiceOver as "Recording paused", and the collapsed rail shows the dot on the "Meetings" icon because the rail has no room for the time. Selecting the row or the icon during a recording calls `openActiveMeetingNotes` and brings the live meeting back instead of leaving it for the list, so the row never hides the meeting that is still running.

The expanded sidebar has a draggable trailing edge between 168 and 320 points. A pull previews the sidebar and the detail beside it and the release stores the width in unzoomed points. A double click forgets the stored width and 196 points returns. The icon rail keeps its 68 points at every chosen width, and the compact overlay takes the chosen width with the inline sidebar.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/design-system/organisms/sidebar-view.swift` | Handler | line 70: SidebarView draws the expanded and collapsed sidebar, its surface, toggle focus and row selections |
| `native/tests/transcriber-tests/design-review-experimental-tests.swift` | Automated test | line 16: DesignReviewExperimentalTests covers the sidebar update row, the mark at the right, New tag retirement and overlay contract |
| `native/sources/native-app/design-system/atoms/update-badge.swift` | Shared | line 13: TranscriberUpdateBadge draws the bordered update word at its label and indicator sizes |
| `native/sources/native-app/dashboard-root-view.swift` | Handler | line 158: DashboardContentLayout places the sidebar or the rail and compact overlay beside the detail content |
| `native/sources/native-app/dashboard-sidebar-presentation.swift` | Shared | line 43: DashboardSidebarPresentation owns the regular or compact mode, the remembered regular collapse choice and the compact overlay open state |
| `native/sources/native-app/design-system/organisms/dashboard-sidebar-overlay.swift` | Shared | line 23: DashboardSidebarOverlay draws the compact overlay scrim, raised panel, shadow, motion and accessibility region |
| `native/sources/native-app/design-system/molecules/overlay-dismiss-layer.swift` | Shared | line 38: TranscriberOverlayDismissLayer consumes outside clicks and Escape for an in-window overlay |
| `native/sources/native-app/sidebar-order.swift` | Shared | Supplies the drag and drop modifiers, the row menu, `SidebarShortcuts` with the View menu keys and `SidebarRowAccessory` with the count beside the word and the key or New tag at the right |
| `native/sources/native-app/sidebar-layout.swift` | Shared | `SidebarLayout` with the rows without a group, the groups and their folds |
| `native/sources/native-app/design-system/atoms/drag-hand-cursor.swift` | Shared | line 31: DragHandCursorOwner arbitrates the open hand, closed hand and arrow, and line 211: TranscriberDragHandCursorModifier applies them without taking hits or accessibility |
| `native/sources/native-app/new-feature-badge.swift` | Shared | `NewFeatureBadge` draws the gray "New" tag, which stands on Insights in the sidebar until that page is opened |
| `native/sources/native-app/app-delegate.swift` | Handler | Builds the View menu items from `SidebarShortcuts` |
| `native/sources/native-app/controller.swift` | Handler | Provides the navigation methods for the meetings, chat and models rows, and `openSidebarDestination` for the View menu keys |
| `native/sources/native-app/app-state.swift` | Shared | Declares `DashboardTab` and `selectedTab` |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/window-appearance-tests.swift` | Automated test | Hosts `SidebarView` with a long folder tree and checks `SidebarToggleButton` in the production dashboard |
| `native/tests/transcriber-tests/sidebar-layout-tests.swift` | Automated test | Checks the retired rows, the tree keys, the rename warnings, the capture states, that every hint is a View menu key and the count a row shows beside its word |
| `native/tests/transcriber-tests/sidebar-counts-tests.swift` | Automated test | Reads the drawing decisions of the sidebar source: every count beside its word, folder rows without a count, arrows at the right end |
| `native/tests/transcriber-tests/responsive-sidebar-tests.swift` | Automated test | Checks the breakpoint at two zoom factors, the compact start state, the overlay open and close paths, wide memory and detail width |
| `native/tests/transcriber-tests/sidebar-groups-tests.swift` | Automated test | Checks the groups, their storage, keys, menus and the drawn sidebar |
| `native/tests/transcriber-tests/drag-hand-cursor-tests.swift` | Automated test | Checks pointer state cleanup, one owner, system drag boundaries and the folder grip integration |

---

## 4. SOURCE METADATA

- Group: App shell
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `app-shell/sidebar.md`
- Origin: fork-changed (people-page)

Related references:
- [sidebar-order.md](sidebar-order.md) - Groups and order of the sidebar rows
- [dashboard-window.md](dashboard-window.md) - The window that contains the sidebar
- [people-page.md](../meetings-library/people-page.md) - The People page that the "People" row opens
