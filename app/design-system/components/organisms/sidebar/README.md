# Sidebar

The dashboard's navigation column: brand, search, capture control, destinations, folder tree and Settings foot.

![Sidebar gallery](sidebar.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `SidebarView` |
| Code | [`sidebar-view.swift`](../../../../native/sources/native-app/design-system/organisms/sidebar-view.swift) |
| Based on | [Untitled UI sidebar navigations](https://www.untitledui.com/react/components/sidebar-navigations) |
| Made for this app | Folder tree with drag and drop, inline rename and a rail and overlay form. Shortcuts show on hover. |

## When to use it

### Use it for

- The dashboard's navigation column, once in the dashboard.

### Use something else

- A narrow window: [Sidebar overlay](../sidebar-overlay/README.md), with `TranscriberOverlayDismissLayer` for outside interaction and Escape.
- Content navigation that is not the dashboard sidebar: [List row](../../molecules/list-row/README.md).
- Update marks: the shared [Update badge](../../atoms/update-badge/README.md) atom and `TranscriberUpdateBadge.Status`, never a private copy.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Brand mark | The [Brand mark](../../atoms/brand-mark/README.md), 16 points high | No |
| Title | "Transcriber" in `paneTitle`, 15 points semibold in `textPrimary` | No |
| Toggle | The `sidebarSimple` glyph at `glyphMedium` in `textTertiary`, in a 26 point square target | No |
| Capture control | The Start meeting button or the live and processing pills | No |
| Search | A search row with its magnifier and Command-F hint | No |
| Heading | The Menu label and each group's heading | Yes |
| Row | A destination row, 28 points high and one point apart | No |
| Folder row | A folder in the Meetings tree | No |
| Count | A destination count directly beside its word, in the shared `SidebarCount` part, in the quiet `textTertiary` ink | Yes |
| Shortcut hint | A View menu key on hover or focus | Yes |
| Update badge | A shared `TranscriberUpdateBadge` beside Settings | Yes |
| Settings row | The pinned Settings destination | No |

- The toggle reads "Hide sidebar" or "Show sidebar". Its tooltip adds the Control-Command-S key.
- The Meetings row carries the nested collapsible folder tree. A folder click opens the browser through `openFolderBrowser`.
- The folder tree carries the selected folder highlight, rename and delete menus and folder reorder through `FolderDropDelegate`.
- Meetings drop onto folders in the tree.

## Variants

### Presentation

| Value | Looks like | Use it for |
|---|---|---|
| `inline` | The desktop column at the host-resolved width, 196 points standard between 168 and 320 | A wide window |
| `rail` | The 68 point compact collapsed strip | A collapsed sidebar or compact window |
| `overlay` | The narrow window sheet | The compact presentation, with [Sidebar overlay](../sidebar-overlay/README.md) |

- Below the 760 point compact breakpoint the sidebar starts as the rail whatever the regular collapse choice is.
- The regular choice is remembered and restored when the window grows past the breakpoint.

## States

| State | What changes |
|---|---|
| Hover | The row takes `backgroundHover` and shows its shortcut hint at the right end, while its count stays beside its word |
| Pressed | `backgroundHover` shows with a faint `textPrimary` overlay at `opacityFaint` |
| Focused | The shared 2 point focus ring shows and the shortcut hint shows at the right end |
| Selected | `surfaceSelected` fills the row and the selected trait shows. The glyph is `accentText` and the label `textPrimary` |
| Disabled | Start meeting is disabled while a meeting records or starts |

### Pressed row

- A folder row shows the same press plate while the mouse button is held and lets it go when a drag starts.

### Cut names

- A folder name or running meeting title that its row cuts is measured by `SidebarNameProbe`.
- The whole name shows in `SidebarNameTipOverlay` after `TranscriberBrowserMetrics.hoverDelay` (500 ms, or zero in a render picture).
- The tip shows a `callout` title in `textPrimary` over an optional `caption` detail in `textPrimary`.
- The tip sits on `backgroundRaised` with a `borderStrong` hairline and the 8 point corner.
- It stands 4 points right of the row and at most 320 points wide and the available width. It wraps instead of cutting.
- A name that fits keeps the system tooltip. Leaving the row clears the tip.
- A drag, a press or an open menu keeps the tip clear. The delayed probe declines while a menu panel is open.

### Folded selection

- The Meetings folder tree starts with every folder that holds folders closed. A new folder or one that gains its first subfolder later also starts closed.
- The opened folders are remembered between starts under `dashboard.sidebar.openFolders.v1`.
- A folded folder that holds the selected one rests on the quiet `backgroundHover` plate.
- Its arrow turns to `accentText`, the sign that the open folder is inside.
- The Meetings row takes the same plate and arrow while the whole tree is folded.

### Rename

- A rename swaps the row for the shared text field (`transcriberField`) at the same 28 points. The field has a 2 point `accentText` focus edge.
- One `warningText` line under it reads "Enter a folder name" or "Name already in use" while editing goes on.

## Behaviour

### Capture control

- The capture control is pinned under the header on every page. At rest it is a quiet full-width Start meeting row with the Command-N key cap, and its plate comes with the pointer.
- While a meeting records, a two line live pill takes its place. It is one container with the meeting title over Recording or Paused and the clock.
- The pill keeps the columns and the text size of the rows under it. The dot stands where their icons stand, and the words where their names stand.
- Stop is a coral icon inside the pill. It ends where the shortcuts end, and its own plate comes with the pointer.
- The pill uses a red dot while recording and amber while paused or processing. The dot never carries the state alone.
- The pill label and its accessibility value say Recording or Paused in words.

### Processing pill

- A meeting that only processes leaves the button in place and adds a pill under it. The pill shows an amber dot, Processing and a spinner, without Stop.
- With `pausedAndProcessing`, the disabled Start meeting button stays in place. The paused live pill shows Stop and a processing pill appears below it.
- The spinner stands where Stop stands, so this pill is as high as the paused one.

### Rail

- The rail draws each capture control icon-only with a tooltip. It puts the elapsed clock under the recording dot.
- It keeps Stop 12 points below the pill on a 40 by 36 target. Search and Start meeting share that target on the rail.
- The rail follows the sidebar's groups in the same order, each under a 22 point rule that leaves with its first row.
- Chat and Terminal stand above Settings between two rules and never scroll with the rows.
- The rail scrolls the selected row to its centre, Terminal included. The overlay opens its keyboard on the row of the page behind it, Terminal too.

### Audio warning

- In the live case, including a paused meeting without a processing meeting, an audio warning stands under the pill.
- `MeetingAudioWarningSidebarNotice` shows on every page but that meeting's own when the recording meeting's microphone is not heard.
- It appears as the compact warning notice there and as a warning glyph with the words in its tooltip in the rail.
- It is not attached in `pausedAndProcessing` or `processing`.

### Groups and order

- Every row that is in no group stands under **Menu**, always first. Menu has no rename, remove, drag or fold, and hides while it is empty unless a row is being dragged.
- A person makes, renames, folds, moves and removes their own groups. A new group stands last and opens with the keyboard in its name field.
- A name shows as typed. A name in use, **Menu** included, gets "Name already in use" under the field and editing goes on.
- A heading folds on a click. Its arrow shows on hover and stays while folded, and its three dots open the group menu.
- A folded group that holds the open page or the running recording shows that on its heading.
- An empty group stays and reads "Drag a row here".
- Removing a group puts its rows at the end of Menu and offers Undo in a notice and on Command-Z.
- Chat and Terminal stand fixed above Settings between two dividers, without a label. They never scroll, move, drag or join a group.

### Saved layout

- `SidebarLayout` stores the Menu rows, the groups, their rows and their folds in `dashboard.sidebar.layout.v2`.
- The older `dashboard.sidebar.order.v1` value is left unread.
- A damaged or unknown value gives the start layout. A row the value does not name goes to the end of Menu.
- The start is one Menu list: Insights, Calendar, Meetings, People, Dictionary, Templates and Dictations.
- The number keys are fixed per destination, so moving a row never moves its key.
- Meetings is 1, Templates 2, People 3, Dictionary 4, Dictations 5, Insights 6, Chat 7 and Calendar 8.

### Settings row and accessories

- The Settings row is selected while the Settings page is open and keeps its label on one line beside the badge.
- The update badge reads "Update" or "Ready" as a bordered word. It opens About for an app update and Models for a cleanup model update.
- The badge's status also feeds the row help, the collapsed dot and the VoiceOver value.
- The Settings row at the foot reserves the icon column and the whole Settings label.
- It draws the update badge label size while it fits, then its indicator size before the label could wrap.
- Update marks use `TranscriberUpdateBadge` beside Settings. The collapsed rail keeps its update dot from the same status value.

### The mark at the right of a row

- Destination rows keep no fixed column at the right.
- The shortcut hint and the New tag take the room they draw and keep none while nothing shows.
- The count beside the word stands while word, gap and count fit in the room that is really free.
- It gives way only to a mark really on show, before the word could be cut.
- At the standard width revealing the hint on hover or focus moves nothing.
- A New tag stands at the right end of the row. It gives way to the shortcut hint while it shows and retires for good after its destination is visited.

### Tree columns

- Every tree row, Meetings included, is one full-width plate with its indent inside.
- A 20 point leading slot in the plate holds the grip. Each level moves in by 12 points.
- A folder one level deep keeps a name such as Design reviews whole. Folders step 29 points like the pages.
- The Meetings icon and name stand on the line of the rows above and below it.
### Tree arrows

- A row that holds folders draws its arrow at the right end of the row, Meetings included. Folder rows draw no count.
- The arrow takes 16 points and its target is 24, which reaches 4 points past its room on each side.
- The Meetings count stands directly beside its word, 4 points after it. On a narrow column it gives way before the word is cut.
- New folder stands before the arrow of the Meetings row.
- A `listHairline` guide under each parent's leading slot marks the rows nested below it.

### Edges and cues

- A list that hides rows fades over 24 points at that edge.
- A list that rests on a whole row right above its lower band passes `fadesBelow: false`. The fade then does not cover that row, as the recovery block of Dictations does.
- While rows hide below, a band of 24 points under the list carries the cue. It shows "More below" from the row labels' inset or a caret in the middle of the rail.
- While rows hide above, "More above", or the caret in the rail, lies over the top 24 points of the list. This holds in the full column and in the rail.
- The cue takes no room of its own. At rest the list starts right under Search, so scrolling never moves a row.
- While it shows, no row is drawn under it. `standsWhole` takes those 24 points as its top inset.
- A row under the cue takes no click. A row the keyboard or selection reaches from above comes in below it.
- The cue lets the pointer through, so the list scrolls under it.

### Hidden rows

- The room a list keeps under its last row is not a hidden row and raises no cue.
- A row that an edge of the list would cut is not drawn. It keeps its place in the layout, and `SidebarScrollFadeLogic.standsWhole` decides it.
- A row the keyboard reaches comes in with the row beyond it, so neither rests under the fade.
- The scroll bar lies over the rows, so it takes no width from them.
- A tour step that rings a sidebar row scrolls that row to the middle of the list, at once under Reduce Motion.

### Dragging and ordering

- The six-dot grip takes the empty leading slot on hover, on keyboard focus and while the row drags.
- The folder grip shows an open hand under the pointer. A group heading keeps the arrow because a click folds it.
- Release, cancellation, a hidden handle and a window without the keyboard release the claim and restore the arrow.
- Whole folder and destination rows keep the arrow because a click opens them.

### Drops

- A dragged row shows an insertion line where it lands. A folded group takes a row on its heading.
- While a row is dragged a **New group** slot stands under the list and a drop there makes a group.
- A dragged group never lands above Menu.
- Dragging a meeting outlines the destination, names it and unfolds a closed parent after a pause.
- Dragging a folder shows an insertion line before or after a sibling subtree. A dashed edge explains a blocked drop across parents.
- Move up and Move down use the same ordering rule. A successful move offers Undo in the shared notice.
- A failed write offers Try again. If the destination disappeared, the picker opens with the remaining paths.

### Narrow rows

- A rail too low for a row under the upper cue drops that cue, so the selected page keeps its icon. The lower cue stays.
- Without folders the Meetings row draws no arrow.

## Keyboard and VoiceOver

### Keyboard

### Rows and groups

- Rows are native buttons with the button role and selected trait.
- Up and Down walk rows and headings. On a heading Space folds or opens, Left folds, Right opens and Return renames.
- Option-Command-Up and Down move the focused row or group only while the sidebar holds the keyboard. On a meeting page they step between meetings.

### Folder tree and page

- In the folder tree Up and Down walk the visible rows. Left folds a parent or goes to the row that holds it, and Right unfolds a parent or enters it.
- Shift-F10 or the Menu key opens the action panel of the focused folder or destination.
- Return and Escape end a rename and hand the keyboard back to the folder's row.
- While any control of the sidebar holds the keyboard, the page leaves its keys alone. That includes Start meeting and Stop.
- A press in the page ends that hold.
- Command-N starts a meeting from every page, also while a narrow window hides the sidebar.

### Toggle and rail

- Command-K offers the same destinations. The toggle shortcut folds the column in regular mode and opens or closes the overlay in compact mode.
- The toggle command stands in four places that all read `DashboardSidebarCommand`. They are the View menu item, the toggle tooltip, the overlay close tooltip and the last row of each page's Command-K panel.
- The menu item owns Control-Command-S, so the panel row draws its key cap and leaves the press to the menu.
- While a layout hides the whole sidebar the menu item is disabled and the panel row is absent.
- The grip is a focus stop beside its row. Space opens the folder panel from it.
- The rail toggle keeps a 26 point target. Rail rows keep named tooltips with their Show or Hide sidebar Control-Command-S hint.
- Search names Command-F in the row and in the rail's tooltip.
- On Settings the key finds a setting. On Chat it finds in the open chat.

### Focus

- Keyboard navigation draws the shared 2 point focus ring and reveals the shortcut hint at the right end. The count stays beside its word.
- A mouse click leaves no ring and shows no keyboard hint.
- The Settings update badge is its own focus stop. For an app update it reads "View available update".
- For a model update it reads "View available model update". Its help names the same destination.

### VoiceOver

- VoiceOver reads each group heading as a header with its name, "group", its row count and whether it is open. It reads each folder's whole path, level, count and open state.
- It reads the selected folder a folded parent holds, counts with their labels and update availability on the Settings row.
- A group heading is a keyboard focus stop with Rename, Fold, Move and Remove actions.
- Shift-F10 or the Menu key opens its shared action panel. A row's panel offers Move up, Move down, Move to group and New group with.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `appState` | `AppState` | - | The app state the sidebar reads. |
| `controller` | `TranscriberController` | - | The app controller the part reads. |
| `isCollapsed` | `Bool` | `false` | Whether the part stands collapsed. |
| `isOverlay` | `Bool` | `false` | Drawn as the compact overlay, which opens with the keyboard on the selected row. |
| `onToggleCollapsed` | `() -> Void` | `{}` | Called when the sidebar toggle runs. |
| `onDestinationChosen` | `() -> Void` | `{}` | Called when a destination is chosen. |
| `surface` | `Color` | `TranscriberTheme.backgroundBase` | The surface colour the part draws on. |
| `toggleFocus` | `FocusState<DashboardSidebarFocus?>.Binding?` | `nil` | The focus binding of the sidebar toggle, when one stands. |
| `toggleFocusValue` | `DashboardSidebarFocus?` | `nil` | The focus value the toggle carries. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 60 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `SidebarMetrics.rowHeight` | `TranscriberRowHeight.sidebar.height` | The height of a sidebar row. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `SidebarViewMetrics.railItem` | `CGSize(width: rem(40), height: TranscriberTheme.largeControlHeight)` | The target of every rail item. |
| `largeControlHeight` | `36 px` | The height of a large control. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `cornerNavRow` | `6 px` | The corner of a side navigation row. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `transcribing` | `#FFC531` | Transcriber extension amber: transcribing and processing. |
| `recording` | `#FF6363` | Live state, recording dots, waveforms and badges. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `metadataMonospaced` | `fontSize 11 px, fontWeight 500, fontDesign monospaced` | The metadataMonospaced type role at 11 points with medium weight in a monospaced design. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `SidebarViewMetrics.railRuleWidth` | `rem(22)` | The width of the rule under a rail group. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `glyphLarge` | `20 px` | A glyph in headers and sheet titles. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `SidebarViewMetrics.railDotSide` | `rem(7)` | The side of a rail status dot. |
| `SidebarViewMetrics.railDotInset` | `rem(TranscriberStep.space6)` | How far a rail item's dot stands in from the item's top trailing corner. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `SidebarViewMetrics.headingTopInset` | `TranscriberTheme.spacing4` | The room over a label or heading, which parts it from the rows above. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `SidebarViewMetrics.groupActionsWidth` | `rem(24)` | - |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `paneTitle` | `fontSize 16 px, fontWeight 600` | The paneTitle type role at 16 points with semibold weight. |
| `SidebarViewMetrics.meetingsHeaderActionWidth` | `rem(24)` | The width of the meetings header action in the sidebar. |
| `SidebarViewMetrics.folderArrowRoom` | `rem(16)` | The room the arrow takes at the right end of a row. |
| `SidebarViewMetrics.folderDisclosureTarget` | `rem(24)` | The arrow's own target, which reaches past its room so the row keeps its columns. |
| `SidebarViewMetrics.folderArrowOverhang` | `(folderDisclosureTarget - folderArrowRoom) / 2` | - |
| `TranscriberBrowserMetrics.hoverDelay` | `.milliseconds(500)` | Long enough that a pointer crossing a row does not open a card, short enough to feel direct. Radix HoverCard opens at 700 ms, which is slow for a dense list. |
| `SidebarViewMetrics.folderDisclosureWidth` | `rem(20)` | The width of the folder disclosure slot. |
| `SidebarViewMetrics.folderDisclosureHeight` | `rem(TranscriberRowHeight.sidebar.height)` | The height of the folder disclosure slot. |
| `successText` | `#59D499` | Success status labels, legible on cards and success tints. |
| `SidebarViewMetrics.preparationStatusLineSpacing` | `rem(1)` | The line spacing of the preparation status text. |
| `sectionHeading` | `fontSize 13 px, fontWeight 600` | The sectionHeading type role at 13 points with semibold weight. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `SidebarViewMetrics.rowClickOutset` | `0.5` | Half the point between two rows, in plain points. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `accent` | `#E6E6E6` | Fills for selection marks, check boxes, progress and played bars. Never the resting face of a button. |
| `spacing20` | `20 px` | A gap or inset of 20 points on the shared spacing scale. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `SidebarViewMetrics.dragChipMaxWidth` | `rem(320)` | The most width a dragged sidebar chip takes. |
| `SidebarViewMetrics.cutRowOpacity` | `0.001` | - |
| `SidebarViewMetrics.scrollFadeHeight` | `rem(24)` | The height of the sidebar scroll fade band. |
| `spacing24` | `24 px` | A gap or inset of 24 points on the shared spacing scale. |
| `SidebarViewMetrics.folderDepthIndent` | `rem(TranscriberStep.space12)` | How far each folder tree level indents. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Dashboard root screen: `dashboard-root-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Use `SidebarView` once in the dashboard.
- Drive the compact breakpoint, the regular collapse memory and the overlay state from `DashboardSidebarPresentation`. Never a second open or collapse flag in a row or a screen.
- Use `DashboardSidebarCommand` for every place that shows or runs the sidebar toggle. Never write its key, glyphs or Show and Hide words a second time.
- `DashboardSidebarPresentation` and `DashboardSidebarCommand` hold the model.
- Use `.dragHandCursor(identifier:)` only on the folder grip. `FolderDragSession` releases the shared owner when its provider clears.
- `SidebarRailLogic` holds the rail's scroll rules and centres the selected destination, Terminal included.
- `SidebarCaptureLogic` holds the capture state rules and the Command-N ownership.
- `SidebarFooterHeightHost` chooses the pinned footer column above `pinnedFooterMinimumHeight` and the scrolling column below. Only the height predicate feeds that choice.
