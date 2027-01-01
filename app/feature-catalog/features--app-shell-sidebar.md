---
title: "Skilled Transcriber app: App shell, sidebar"
description: "Feature catalog for the app shell category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "sidebar navigation"
  - "dashboard sidebar"
  - "meeting folders sidebar"
  - "insights sidebar row"
  - "collapse sidebar"
  - "sidebar groups"
  - "new group in the sidebar"
  - "reorder sidebar items"
  - "fold sidebar group"
  - "reset sidebar"
  - "responsive sidebar"
  - "compact sidebar"
  - "sidebar overlay"
  - "sidebar rail"
---

# Skilled Transcriber app: App shell, sidebar

[All features](feature-catalog.md) · [Sidebar navigation](#sidebar-navigation) · [Group and reorder sidebar rows](#group-and-reorder-sidebar-rows) · [Responsive sidebar overlay](#responsive-sidebar-overlay)

---

## Sidebar navigation

You use the sidebar to move between the screens of the dashboard window and to reach your meeting folders. It can collapse to a narrow rail of icons when you need the room.

### How it works

#### Width and header

- The expanded sidebar is 196 points wide and keeps the titlebar's height clear for the traffic lights.
- A screen that opens on a 48 point bar runs up to the window's top edge beside it. Every other screen keeps that strip clear, and the strips move the window.
- It shows the four bar logo and the "Transcriber" name, with no greeting.
- A full-width primary "Start meeting" button stays pinned under the header on every page.
- The expanded sidebar has a draggable trailing edge between 168 and 320 points. A pull previews the sidebar and the detail beside it, and the release stores the width in unzoomed points.
- A double click forgets the stored width and 196 points returns.
- The icon rail keeps its 68 points at every chosen width, and the compact overlay takes the chosen width with the inline sidebar.

#### Search and starting a meeting

- A "Search" row opens the global search panel and shows its Command-F key cap.
- The icon rail's Search button names the key in its tooltip by the same rule.
- Start meeting calls `startMeetingFromCurrentPage`, which runs `startQuickNoteMeeting` with the selected folder while the Meetings page shows one and no folder elsewhere.
- It shows the Command-N key cap. Command-N belongs to the window, so it starts a meeting from any page, also when a narrow window hides the sidebar.
- Shift-Command-N adds a word or creates a template on those pages.

#### Recording states

- While a meeting records, the button becomes a two line live pill that opens the live meeting in one click, with Stop inside it.
- Stop asks the same question as every other Stop.
- The pill shows a red dot in the icon column and the meeting title, with Recording and the elapsed time under it, at the text size of the other rows.
- A paused meeting shows an amber dot and Paused.
- A meeting that is processing leaves the button in place and adds its own pill under it, with the amber dot, Processing and a spinner, which opens its page.
- In the rail the pill keeps the dot with the elapsed time under it, and its tooltip names the title and the state. Stop stands well clear of it there.
- The collapsed rail shows the icon-only button with the same tooltip.
- `SidebarCaptureLogic` holds the state, folder and shortcut rules.
- While a meeting records, the "Meetings" row carries a red dot and the time since the capture started, or an amber dot alone while the capture is paused, read to VoiceOver as "Recording paused".
- The collapsed rail shows the dot on the "Meetings" icon because the rail has no room for the time.
- Selecting the row or the icon during a recording calls `openActiveMeetingNotes` and brings the live meeting back instead of leaving it for the list, so the row never hides the meeting that is still running.

#### Rows, counts and keys

- Rows are 28 points high (`SidebarMetrics.rowHeight`), one point apart, with 13 point labels.
- They stand under the label "Menu" and the person's own group headings, as [Group and reorder sidebar rows](#group-and-reorder-sidebar-rows) describes.
- Chat opens the Chat page and Terminal opens its page. Both stand fixed above Settings between two hairlines.
- One "Settings" row sits at the foot of the column and opens the Settings page in the main window like any other destination, so it is selected while that page is open.
- It shows Command-comma under the pointer and carries an Update or Ready badge when an app or cleanup model update is pending.
- The model preparation card stands above the upper hairline. The Timeline list lives in Meetings.
- A row shows its count directly to the right of its word where it has one, in the one shared count part.
- The count uses the quiet `textTertiary` ink, which keeps at least 4.5:1 on every plate a row takes.
- "Meetings" counts every meeting, "Dictations" counts the dictations, "Dictionary" its words and "Calendar" the meetings still to come today.
- With the pointer over a row, the row shows the View menu key that opens it at the right end while its count stays beside its word. Its tooltip names the key.
- Each destination keeps its key wherever it stands, Command-1 to Command-8.
- The "New" tag on "Insights" stays until the page is first opened and uses the neutral gray tag, not the accent.
- The mark at the right takes the room it draws and keeps none while it draws nothing.
- On a narrow column the count stands while word, gap and count fit in the room that is really free, and gives way only to a key sign or tag really on show, before the word could be cut.
- The Settings row at the foot reserves the icon column and the whole "Settings" label, then draws `TranscriberUpdateBadge` beside it.
- The badge is one text-only Update or Ready capsule at both sizes.
- The indicator size keeps the word with tighter horizontal padding before the fixed Settings label could truncate.
- The row announces the waiting update through its accessibility value and tooltip while keeping the same Settings destination.
- The shortcut hint and the New tag take the room they draw at the right end and keep none while nothing shows there.
- Revealing the key on pointer hover or keyboard focus moves nothing at the standard width. The same hint shows on both.
- A New tag retires for good after its destination is visited.
- An available app update shows Update on the Settings row and a downloaded app update shows Ready.
- Otherwise a pending cleanup-model update shows Update, with the app update winning when both exist.

#### The Meetings folder tree

- The "Meetings" row opens the whole library and carries the nested, collapsible folder tree indented under it.
- Each folder has a disclosure chevron for subfolders at the right end of its row.
- Folders that hold folders start closed, also a new folder and a folder that gains its first subfolder later.
- The folders a person opened are remembered between starts under `dashboard.sidebar.openFolders.v1` through the store passed to `DashboardSidebarPresentation`.
- Ids of folders that are gone leave the stored value at the next write, and an empty folder list at start leaves it alone.
- `FolderTreeMemo` works out the closed folders once per change of the folders or the opened set, so no row repeats that work.
- New subfolder and a move into a folder open that folder.
- A meeting held over a closed folder opens it and closes it again.
- A closed folder that holds the selected folder shows its name.
- The folder list on the Meetings page keeps its own state: its first use sorts by name, opens the top folders and Unfiled and keeps child folders closed.
- The arrow at the right end folds the tree away, so its icon and name line up with the other pages.
- Before the arrow stands a plus button that creates a folder named "New Folder" and opens its rename field, both always visible.
- Folder rows with subfolders have their arrow in the same place at the right end, and a thin line under a parent marks the rows nested below it.
- A folded parent that holds the selected folder keeps a quiet plate and a bright arrow, and its tooltip and VoiceOver name the folder it contains.
- The "Meetings" row takes the same plate while the whole tree is folded.
- Every folder names its whole path in its tooltip and to VoiceOver, with its level, its meeting count and whether it is open, so two folders with one name stay apart.
- When the row cuts the name, `SidebarNameTipOverlay` shows it whole beside the row after the pointer rests there for half a second, past the edge of the sidebar, with the folders above it on a second line.
- It takes the place of the system tooltip for that row. A press, a drag, an open menu or leaving the row puts it away.
- The title of the running meeting works the same way.

#### Keyboard and folder actions

- With the keyboard in the tree, Up and Down walk the visible rows.
- Left folds a parent or goes to the row that holds it. Right unfolds a parent or enters it.
- Folding a parent moves the keyboard to it when it stood inside.
- `SidebarTreeKeys` holds the rules.
- The page beside the sidebar leaves its list keys alone while any control of the sidebar holds the keyboard, so Space reaches a focused Start meeting or Stop.
- On the page itself Space presses a focused button before it types into the list or plays a voice.
- A focused folder shows its grip, which is the next focus stop and opens the same panel.
- A press in the page ends that hold through `SidebarPagePressMonitor`, so the arrows and Return go to the list again.
- Shift-F10 or the Menu key opens the action panel of the focused folder or destination row, and opening it leaves the page where it is.
- A folder click opens the Folders page with that folder revealed through `controller.openFoldersPage(revealing:)`. The selected folder takes the selected fill there.
- A folder can be dragged to reorder its siblings through `FolderDropDelegate`. A dragged meeting can be dropped on a folder to move it there.
- A folder context menu offers "Open folder", "New folder", "New subfolder", "Rename", "Move folder", "Move up", "Move down" and "Delete folder…".
- "Move folder" opens a destination page that starts at "Top level" on a subfolder.
- "Move up" and "Move down" reorder the folder among its siblings and are disabled at either end.
- Renaming edits in place in the shared outlined text field, and Escape cancels the name.
- Return and Escape both give the keyboard back to the folder's row. Deleting a focused folder gives it to the row above it in the tree.
- An empty name shows "Enter a folder name". A sibling with the same name shows "Name already in use" on one line under the field. Editing continues.
- This tree was restored by operator decision after the merged browser had dropped it.

#### Drag and drop

- The six-dot grip takes the empty leading slot on hover, on keyboard focus and while the row drags.
- The folder grip shows an open hand under the pointer through `TranscriberDragHandCursorModifier`.
- A folder drag is the app's own drag, so its closed hand stays until the drag ends.
- Release, cancellation, a hidden handle and a window without the keyboard restore the arrow.
- Whole folder rows, destination rows and group headings keep the click pointer.
- Dragging a meeting outlines the destination, names it and unfolds a closed parent after a pause.
- Dragging a folder shows an insertion line before or after a sibling subtree.
- A dashed edge explains a blocked drop across parents.
- Move up and Move down use the same ordering rule.
- A successful move offers Undo in the shared notice. A failed write offers Try again.
- If the destination disappeared, the picker opens with the remaining paths.
- The drag carries the type `app.transcriber.local-filing`, which the app bundle exports.
- The Move to folder page opens with its search field, since a library can hold many paths.

#### Selection and the icon rail

- Selecting a row sets `appState.selectedTab`.
- Meetings, Chat and the Settings row route through controller methods such as `showMeetingsHome`, `showMeetingChatIndex` and `openSettings`. A folder row also calls `openFoldersPage(revealing:)`.
- The "People" row is a plain row, so it only sets `appState.selectedTab`.
- `SidebarToggleButton` collapses the sidebar to an icon rail.
- The rail keeps the screen icons in the sidebar's order with a short rule before the rows without a group and before each group. Tooltips name each row, its group and its keys. The rail also shows the search button.
- Chat and Terminal stay pinned between two rules above Settings.
- The rail centres the selected row, and the compact overlay opens the keyboard on the row of the page behind it.
- Its label reads Hide sidebar or Show sidebar and its tooltip adds the key, such as **Hide sidebar ⌃⌘S**.
- Control-Command-S does the same from anywhere in the dashboard window, through the View menu's **Show Sidebar** or **Hide Sidebar** item.
- Each dashboard page's Command-K panel ends with the same row and its key cap.
- `DashboardSidebarCommand` holds the key and the words for all of them.
- The column keeps its pinned leading edge, so no row is clipped on the left, also when a deeply nested folder is wider than the column.
- A list that hides rows fades at that edge, and its scroll bar lies over the rows and takes no width from them.

#### Narrow windows

- Below the compact breakpoint of 760 points at actual size, compared in unzoomed points like `usesCompactQuickNotes`, the sidebar starts as the 68 point icon rail whatever the regular collapse choice is.
- The rail's expand toggle opens the full 196 point sidebar as an overlay above the detail in a raised surface with a shadow and a scrim.
- The overlay closes on a click or tap outside it through `TranscriberOverlayDismissLayer`, on its close button, on Escape, on choosing a destination row and on the window growing past the breakpoint.
- The detail keeps its width and does not reflow. The regular collapse choice is remembered across the round trip.
- `DashboardSidebarPresentation` owns the mode, the regular choice and the overlay open state.
- See [Responsive sidebar overlay](#responsive-sidebar-overlay).

#### What the fork changed

- The fork features `people-page` and `raycast-layout-search-sidebar` changed this sidebar.

### Limits

- On the Settings page Command-F finds a setting instead of opening the global search panel. The page's header shows the key there.
- A row draws no count at zero. Folder rows draw no count.
- Terminal has no View menu key. "Settings" keeps Command-comma.
- A folder opened from another page does not open the tree.
- With no folders the arrow is omitted and the plus stays.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/design-system/organisms/sidebar-view.swift` | Code | line 70: SidebarView draws the expanded and collapsed sidebar, its surface, toggle focus and row selections |
| `native/tests/transcriber-tests/design-review-experimental-tests.swift` | Code | line 16: DesignReviewExperimentalTests covers the sidebar update row, the mark at the right, New tag retirement and overlay contract |
| `native/sources/native-app/design-system/atoms/update-badge.swift` | Code | line 13: TranscriberUpdateBadge draws the bordered update word at its label and indicator sizes |
| `native/sources/native-app/dashboard-root-view.swift` | Code | line 158: DashboardContentLayout places the sidebar or the rail and compact overlay beside the detail content |
| `native/sources/native-app/dashboard-sidebar-presentation.swift` | Code | line 43: DashboardSidebarPresentation owns the regular or compact mode, the remembered regular collapse choice and the compact overlay open state |
| `native/sources/native-app/design-system/organisms/dashboard-sidebar-overlay.swift` | Code | line 23: DashboardSidebarOverlay draws the compact overlay scrim, raised panel, shadow, motion and accessibility region |
| `native/sources/native-app/design-system/molecules/overlay-dismiss-layer.swift` | Code | line 38: TranscriberOverlayDismissLayer consumes outside clicks and Escape for an in-window overlay |
| `native/sources/native-app/sidebar-order.swift` | Code | Supplies the drag and drop modifiers, the row menu, `SidebarShortcuts` with the View menu keys and `SidebarRowAccessory` with the count beside the word and the key or New tag at the right |
| `native/sources/native-app/sidebar-layout.swift` | Code | `SidebarLayout` with the rows without a group, the groups and their folds |
| `native/sources/native-app/design-system/atoms/drag-hand-cursor.swift` | Code | line 31: DragHandCursorOwner arbitrates the open hand, closed hand and arrow, and line 211: TranscriberDragHandCursorModifier applies them without taking hits or accessibility |
| `native/sources/native-app/new-feature-badge.swift` | Code | `NewFeatureBadge` draws the gray "New" tag, which stands on Insights in the sidebar until that page is opened |
| `native/sources/native-app/app-delegate.swift` | Code | Builds the View menu items from `SidebarShortcuts` |
| `native/sources/native-app/controller.swift` | Code | Provides the navigation methods for the meetings, chat and models rows, and `openSidebarDestination` for the View menu keys |
| `native/sources/native-app/app-state.swift` | Code | Declares `DashboardTab` and `selectedTab` |
| `native/tests/transcriber-tests/window-appearance-tests.swift` | Test | Hosts `SidebarView` with a long folder tree and checks `SidebarToggleButton` in the production dashboard |
| `native/tests/transcriber-tests/sidebar-layout-tests.swift` | Test | Checks the retired rows, the tree keys, the rename warnings, the capture states, that every hint is a View menu key and the count a row shows beside its word |
| `native/tests/transcriber-tests/sidebar-counts-tests.swift` | Test | Reads the drawing decisions of the sidebar source: every count beside its word, folder rows without a count, arrows at the right end |
| `native/tests/transcriber-tests/responsive-sidebar-tests.swift` | Test | Checks the breakpoint at two zoom factors, the compact start state, the overlay open and close paths, wide memory and detail width |
| `native/tests/transcriber-tests/sidebar-groups-tests.swift` | Test | Checks the groups, their storage, keys, menus and the drawn sidebar |
| `native/tests/transcriber-tests/drag-hand-cursor-tests.swift` | Test | Checks pointer state cleanup, one owner, system drag boundaries and the folder grip integration |

Origin: fork-changed (people-page)

### Related

- [Group and reorder sidebar rows](#group-and-reorder-sidebar-rows) - Groups and order of the sidebar rows
- [Dashboard window](features--app-shell-menu-bar.md#dashboard-window) - The window that contains the sidebar
- [People page](features--meetings-library-people-page.md#people-page) - The People page that the "People" row opens

---

## Group and reorder sidebar rows

**Sidebar groups and order**

You make the sidebar your own: group rows, move rows and groups, fold them. You find them that way after a restart.

### How it works

#### The start layout

- The start is one list under the label "Menu": Insights, Calendar, Meetings with its folders, People, Dictionary, Templates and Dictations.
- Chat and Terminal stand fixed above Settings between two hairlines. They do not scroll, move or join a group.
- `SidebarLayout` holds the rows without a group, the groups and their folds.
- Every change is a pure step from one layout to the next, so no step loses a row or draws one twice.
- It is stored as JSON under `dashboard.sidebar.layout.v2` through the store passed to `DashboardSidebarPresentation`.
- The older `dashboard.sidebar.order.v1` value is left where it is and never read, so everybody starts once with the start order.
- A damaged or unknown value gives the start. A row a later version adds goes to the end of "Menu".

#### Groups

- "Menu" holds every row without a group and always stands first.
- With every row in a group the label hides and comes back as a drop place while a row is dragged.
- A group is made from a row's menu with **New group with <row>**.
- The **New group** row shows under the pointer in free room below the list and makes a group too.
- Dragging a row onto the **New group** slot makes a group too. The slot shows only while dragging.
- **View > New Sidebar Group** and Command-K make a group as well.
- The new group stands last with the cursor in its name field. Return saves, Escape undoes everything and an empty name undoes too.
- A name that is in use, "Menu" included, says "Name already in use" under the field and editing goes on.
- On the icon rail the full sidebar opens first.
- Names are drawn as typed. A cut name gives the whole name under the pointer.
- A click on a heading folds or opens its group.
- The arrow shows on hover and stays while folded. Three dots on hover open **Rename**, **Fold group**, **Move up**, **Move down**, **Remove group** and **Reset sidebar**.
- A folded group that holds the open page takes the selected fill. One that holds a recording shows the dot.
- A meeting held over a folded group that holds Meetings opens it.

#### Moving rows and groups

- A movable row's menu offers **Move up**, **Move down**, **Move to group** with the groups and "Menu", **New group with <row>** and **Reset sidebar**.
- Dragging a row in, out and between groups and dragging a heading show the line where it lands.
- **Remove group** works at once: its rows go to the end of "Menu" and a notice offers **Undo**, which Command-Z runs too.
- **Reset sidebar** brings the start back, removes the groups and offers the same Undo.
- An empty group stays and says "Drag a row here".
- The rail draws a short rule over the rows without a group and over each group, shows every icon also of a folded group and names the row and its group in the tooltip. Chat and Terminal stand above Settings between two rules.

#### Keys

- With the keyboard in the sidebar, Up and Down walk rows and headings.
- On a heading Space folds or opens, Left folds, Right opens and Return renames.
- Each destination keeps its View menu key wherever it stands: Command-1 Meetings, Command-2 Templates, Command-3 People, Command-4 Dictionary, Command-5 Dictations, Command-6 Insights, Command-7 Chat and Command-8 Calendar.
- Terminal has none and Settings keeps Command-comma.

### Limits

- "Menu" is no group: it cannot be renamed, removed, dragged or folded.
- A whole name has no tooltip.
- Option-Command-Up and Option-Command-Down move the focused row or group only while the sidebar holds the keyboard. On a meeting page without it they step between meetings.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/sidebar-layout.swift` | Code | line 20: SidebarLayout holds the groups, every move and the stored value |
| `native/sources/native-app/sidebar-order.swift` | Code | line 78: SidebarShortcuts keeps the number keys beside the words, fixed rows, drags and row menu |
| `native/sources/native-app/design-system/organisms/sidebar-view.swift` | Code | Draws Menu, the groups, their headings and menus, the name field, the notice and the fixed rows |
| `native/sources/native-app/dashboard-sidebar-presentation.swift` | Code | Keeps the layout, the name being typed and the one Undo |
| `native/sources/native-app/app-delegate.swift` | Code | Lists the View menu destinations in the sidebar's order and offers New Sidebar Group |
| `native/tests/transcriber-tests/sidebar-groups-tests.swift` | Test | Checks the start, fixed rows, naming, moves, undo, stored values, random steps, keys, menus and the drawn sidebar |
| `native/tests/transcriber-tests/sidebar-state-shots.swift` | Fixture | Declares the pictures of the group states without using the operator's preference domain |

Origin: fork-changed (raycast-layout-search-sidebar)

### Related

- [Sidebar navigation](#sidebar-navigation) - The sidebar that shows the groups
- [Settings page and panes](features--app-shell-settings.md#settings-page-and-panes) - The settings screen reached from the sidebar

---

## Responsive sidebar overlay

A narrow window should not spend its width on navigation. Below the compact breakpoint the sidebar starts as the icon rail and opens the full sidebar over the page. Your wide choice survives the round trip.

### How it works

#### When it appears

- Below the compact breakpoint the dashboard sidebar starts as the 68 point icon rail.
- A person meets it on every dashboard screen in a narrow window.
- In a regular window the sidebar keeps the inline column and its remembered collapse choice.
- A rail or list too low to hold the current row under the cue More above draws no cue and no fade over it.
- Opening it shows the full 196 point sidebar as an overlay above the detail, on a raised surface with a shadow and a scrim.
- The overlay closes on an outside click or tap, the close button, Escape, Control-Command-S, choosing a destination and the window growing past the breakpoint, which restores the remembered wide preference.
- Control-Command-S also opens it from the rail. In a regular window it switches the inline column between expanded and the rail.

#### The state model

- `DashboardSidebarPresentation` in `dashboard-sidebar-presentation.swift` owns the state: the mode (`regular` or `compact`), the remembered regular collapse choice (`isWideCollapsed`) and the compact overlay open flag (`isOverlayOpen`).
- Its `style` is `inline` (regular expanded), `rail` (regular collapsed or compact closed) or `overlay` (compact open).
- Entering compact starts as the rail whatever the regular choice is.
- Leaving compact closes the overlay and restores the regular choice.
- `toggle()` flips the regular choice in regular mode and opens or closes the overlay in compact mode.
- `outsideInteraction()`, `escapePressed()` and `destinationChosen()` close the overlay and leave the regular choice untouched.

#### The numbers

- `DashboardWindowLayout` holds the numbers.
- `sidebarOverlayBreakpoint` is 760 points at actual size, compared in unzoomed points through `rem(760)` like `usesCompactQuickNotes`.
- An inline full sidebar leaves 760 - 196 - 1 = 563 points of detail, just over the 560 point target.
- `collapsedSidebarWidth` is 68 and `sidebarWidth` is 196.
- `detailWidth(windowWidth:style:hairline:)` subtracts the rail and hairline for both `rail` and `overlay`, so opening the overlay never changes the detail width.

#### How the overlay is drawn

- `DashboardContentLayout` in `dashboard-root-view.swift` reads the model.
- In regular mode it lays out the inline column at 196 points or the rail at 68 points beside the detail.
- In compact mode it keeps the rail beside the detail and draws `DashboardSidebarOverlay` above both in a higher z order.
- The overlay is 196 points wide at the leading edge and covers the rail and the first 128 points of the detail. It pads its content below the titlebar and uses `backgroundRaised` with a 1 point `listBorder` trailing edge and the shared overlay elevation.
- The scrim is black at `TranscriberTheme.opacityStrong` (0.60).
- The motion is `TranscriberMotion.navigation` (0.15 s ease-in-out) slide and fade, removed under Reduce Motion.
- The header draws the esc key cap and a close mark in place of the collapse toggle.
- It keeps a 26 point target and reveals Hide sidebar with Control-Command-S on keyboard focus.

#### Dismissal

- `TranscriberOverlayDismissLayer` in `overlay-dismiss-layer.swift` is the reusable dismissal layer.
- It sits behind the overlay and returns nil from hit testing while inactive.
- It consumes clicks outside the protected leading panel and reports the `.outsideClick` trigger.
- It installs a local Escape monitor for the host window when its `.escape` trigger is active.
- Clicks inside the panel pass through to the sidebar content.
- Escape and an outside click dismiss without activating the dimmed meeting.

#### Focus

- Focus moves into the overlay when it opens.
- `SidebarOverlayFocus` picks the open folder, else the row of the page behind it, else the close button.
- `DashboardSidebarOverlay` moves VoiceOver focus to its contained region labelled Sidebar with the modal trait and identifier `dashboard.sidebar.overlay`.
- The scrim is hidden from accessibility and hit testing.
- The rail and the detail are disabled and hidden from accessibility and hit testing while the overlay covers them. The detail's key monitors are suspended too.
- Tab stays in the panel and the arrows never move the covered list.
- On close, keyboard focus returns to the rail toggle, except after a chosen destination, which takes the reader to its page (`returnsFocusToToggle`).

#### The one toggle command

- `DashboardSidebarCommand` in `dashboard-sidebar-presentation.swift` is the one toggle command.
- Its `shortcut` is Control-Command-S, the macOS key for a sidebar. Every place that shows the toggle reads it.
- The View menu item **Show Sidebar** or **Hide Sidebar** carries its key equivalent.
- The toggle button tooltip reads **Show sidebar ⌃⌘S** or **Hide sidebar ⌃⌘S** on the rail and on the overlay's close button.
- Each dashboard page's Command-K panel ends with the toggle row and its key cap.
- The Shortcuts table row **Show or hide sidebar** keeps that one name whatever the menu item last read.
- The menu item owns the key, so the panel row draws the cap and leaves the key press to the menu.
- The dashboard window owns the model, so the menu command and the window's own buttons change one state.
- The regular column animates with `TranscriberMotion.navigation` and none under Reduce Motion.

#### What the gate runs

- The gate runs `ResponsiveSidebarTests`, `OverlayDismissLayerTests` and `SidebarToggleShortcutTests`.
- `SidebarView` gains `onDestinationChosen`, called by its navigation rows, folder rows, Search, Settings and the Chat and Terminal window items.
- It gains a `surface` colour, defaulting to `backgroundBase` and set to `backgroundRaised` for the overlay slot.
- `usesCompactQuickNotes`, the top edge rule, folder drag and drop, reordering, hover shortcuts, the recording dot and the update badge keep their existing behaviour.

### Limits

- A sheet attached to the window or Escape in another window is left alone.
- A text input that is composing marked text, or a text field being edited inside the panel such as a folder rename, takes Escape first. The first Escape cancels the rename and the next one closes the overlay.
- The menu item acts only while the dashboard is the key window with no sheet attached.
- While compact quick notes hides the whole sidebar the model's `canToggle` is false, the menu item is disabled, the panel row is absent and an open overlay closes.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/dashboard-sidebar-presentation.swift` | Code | line 43: DashboardSidebarPresentation owns the mode, wide collapse memory and overlay state |
| `native/sources/native-app/design-system/organisms/dashboard-sidebar-overlay.swift` | Code | line 23: DashboardSidebarOverlay draws the compact scrim, raised panel, shadow, motion and accessibility region |
| `native/sources/native-app/design-system/molecules/overlay-dismiss-layer.swift` | Code | line 38: TranscriberOverlayDismissLayer consumes outside clicks and Escape for an in-window overlay |
| `native/sources/native-app/dashboard-root-view.swift` | Code | line 158: DashboardContentLayout lays out the inline column or the rail plus overlay |
| `native/sources/native-app/design-system/organisms/sidebar-view.swift` | Code | line 70: SidebarView draws the sidebar surface, toggle focus binding and destination callback |
| `native/sources/native-app/dashboard-sidebar-presentation.swift` | Code | line 485: DashboardSidebarCommand holds the Control-Command-S shortcut, the Show and Hide words, the toggle and the Command-K row |
| `native/sources/native-app/app-delegate.swift` | Code | line 521: addSidebarItem adds the View menu Show Sidebar or Hide Sidebar item with Control-Command-S |
| `native/sources/native-app/recent-history-window-controller.swift` | Code | line 117: RecentHistoryWindowController owns the window's sidebar model |
| `design-system/components.json` | Config | Registers Sidebar, Sidebar overlay and Overlay dismiss layer |
| `design-system/pages/sidebar/README.md` | Document | The Sidebar page, and the Sidebar, Sidebar overlay and Overlay dismiss layer pages beside their Swift files in `native/sources/native-app/design-system/organisms/` |
| `design-system/design-system.html` | Code | `#sidebar`, `#sidebar-overlay` and `#overlay-dismiss-layer` specimens |
| `design-system/styles/mapping.md` | Document | Compact overlay ledger row |
| `native/tests/transcriber-tests/responsive-sidebar-tests.swift` | Test | Breakpoint at two zoom factors, compact start state, overlay open and each close path, wide memory across a compact round trip, detail width unchanged, dismiss geometry, Escape for text input, the keyboard contained in an open overlay and returned on close, the Control-Command-S constant and View menu item, the toggle in both modes, the hidden sidebar and the Command-K row |
| `native/tests/transcriber-tests/window-appearance-tests.swift` | Test | Sidebar leading edge, top edge and toggle coverage updated to the presentation-driven layout |
| `native/tests/transcriber-tests/screenshot-reference-render-tests.swift` | Test | Reference renders at 600 points for the compact rail and the open overlay and the changed narrow and zoomed shots |

Origin: fork-added (responsive-sidebar-overlay)

### Related

- [Sidebar navigation](#sidebar-navigation) - The sidebar rows, folders, shortcuts and wide collapse
- [Dashboard window](features--app-shell-menu-bar.md#dashboard-window) - The window that contains the sidebar
- [Main window zoom](features--app-shell-menu-bar.md#main-window-zoom) - The zoom ladder the unzoomed breakpoint compares against
