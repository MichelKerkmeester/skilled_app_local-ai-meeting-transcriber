# Sidebar

The dashboard sidebar: brand mark, app title, collapse toggle, a search row, section headers and rows for the library destinations, folders and capture actions. Tier 2, a behaviour model and a Root with named slots. Follows Raycast's sidebar and macOS source list, and Untitled UI sidebar navigation for the logo, search field, nav list with section subheadings and footer items, drawn again in the mobile drawer host.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `appState` | `AppState` | - | The app state the sidebar reads. | stored property |
| `controller` | `TranscriberController` | - | The app controller the part reads. | stored property |
| `isCollapsed` | `Bool` | `false` | Whether the part stands collapsed. | stored property |
| `isOverlay` | `Bool` | `false` | Drawn as the compact overlay, which opens with the keyboard on the selected row. | stored property |
| `onToggleCollapsed` | `() -> Void` | `{}` | Called when the sidebar toggle runs. | stored property |
| `onDestinationChosen` | `() -> Void` | `{}` | Called when a destination is chosen. | stored property |
| `surface` | `Color` | `TranscriberTheme.backgroundBase` | The surface colour the part draws on. | stored property |
| `toggleFocus` | `FocusState<DashboardSidebarFocus?>.Binding?` | `nil` | The focus binding of the sidebar toggle, when one stands. | stored property |
| `toggleFocusValue` | `DashboardSidebarFocus?` | `nil` | The focus value the toggle carries. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots: brand mark, title, toggle, capture control, search, section header, row, folder row, folder disclosure, count, shortcut hint, recording dot, update badge and settings row. The brand mark is a 10 point coral diamond turned 45 degrees in a 16 point square, the title Transcriber stands in 15 point semibold `textPrimary`, and the toggle is the `sidebarSimple` glyph at `glyphMedium` in `textTertiary` in a 26 point square target reading Hide sidebar or Show sidebar, with a tooltip that adds the Control-Command-S key. `SidebarToggleButton` draws the collapse control, which is a close mark behind the esc key cap in the overlay, and the Settings-row update badge is the shared `TranscriberUpdateBadge` atom, drawn as its own button beside the Settings label. The Settings row is selected while the Settings page is open, keeps its label on one line beside the badge, and the badge reads Update or Ready and opens About for an app update and Models for a cleanup model update through the shared `TranscriberUpdateBadge.Status` rule, which also feeds the row help, the collapsed dot and the VoiceOver value. The Meetings row carries the nested, collapsible folder tree with a folder click through `openFolderBrowser`, the selected folder highlight, folder rename and delete menus, folder reorder through `FolderDropDelegate` and meeting drops onto folders. The capture control is pinned under the header on every page: a full-width primary Start meeting button with the Command-N key cap. While a meeting records, a two line live pill takes its place, the meeting title over a dot, Recording or Paused and the clock, beside a Stop button on the secondary plate. A meeting that only processes leaves the button in place and adds a pill under it with an amber dot, Processing and a spinner, without Stop. With `pausedAndProcessing`, the disabled Start meeting button stays in place, the paused live pill shows Stop and a processing pill appears below it. The spinner takes the height of its line, so this pill is as high as the paused one. The rail draws each of them icon-only with a tooltip, puts the elapsed clock under the recording dot and keeps Stop 12 points below the pill on a 40 by 36 target, which Search and Start meeting share on the rail. The rail follows the sidebar's groups in the same order, each under a 22 point rule that leaves with its first row, with Chat, Terminal and Settings in the App group, and pins only Settings. In the `.live` case, including a paused meeting without a processing meeting, `MeetingAudioWarningSidebarNotice` stands under the pill on every page but that meeting's own when the recording meeting's microphone is not heard. It appears as the compact warning notice there and as a warning glyph with the words in its tooltip in the rail. It is not attached in `.pausedAndProcessing` or `.processing`. The Capture section carries Insights with its chart glyph, label and numbered Command shortcut. Library, Capture and App draw in the saved section order, with Chat, Terminal and the model preparation card travelling with App and only Settings pinned at the foot. Library holds Meetings, Calendar, Templates, People and Dictionary, Capture holds Dictations and Insights, and destination rows stand 28 points high, one point apart.

**Tree columns.** Every tree row, Meetings included, is one full-width plate with its indent inside. A 20 point leading slot in the plate holds the chevron or the grip and each level moves in by 12, so a folder one level deep keeps a name such as Design reviews whole. Folders step 29 like the pages. Chevrons share one edge at each level and a root folder lines up with Meetings. A folder's count takes its own width, 4 points after the name's room, so no fixed column cuts a name. Counts end on one edge, New folder stands before the Meetings count, and a `listHairline` guide under each parent's chevron marks the rows nested below it.

**Scrolling.** A list that hides rows fades over 24 points at that edge. A list that rests on a whole row right above its lower band, as the recovery block of Dictations does, passes `fadesBelow: false`, so the fade does not cover that row. While rows hide below, a band of 24 points under the list carries the cue, the words More below from the row labels' inset, or a caret in the middle of the rail. While rows hide above, More above, or the caret in the rail, lies over the top 24 points of the list, in the full column and in the rail. The cue takes no room of its own, so at rest the list starts right under Search and scrolling never moves a row. While it shows, no row is drawn under it: `standsWhole` takes those 24 points as its top inset, a row under the cue takes no click, and a row the keyboard or the selection reaches from above comes in below it. The cue itself lets the pointer through, so the list scrolls under it. The room a list keeps under its last row is not a hidden row and raises no cue. A row that an edge of the list would cut is not drawn. It keeps its place in the layout, and `SidebarScrollFadeLogic.standsWhole` decides it. A row the keyboard reaches comes in with the row beyond it so neither rests under the fade, and the scroll bar lies over the rows, so it takes no width from them. A tour step that rings a sidebar row scrolls that row to the middle of the list, at once under Reduce Motion.

**Variants and sizes.** One axis, `presentation`, with `inline`, `rail` and `overlay`. Inline is the desktop column at the host-resolved width, 196 points standard between 168 and 320, rail is the 68 point compact collapsed strip, and overlay is the narrow window sheet. Below the 760 point compact breakpoint the sidebar starts as the rail whatever the regular collapse choice is, and that regular choice is remembered and restored when the window grows past the breakpoint. `DashboardSidebarPresentation` and `DashboardSidebarCommand` hold the model. The Settings row at the foot reserves the icon column and the whole Settings label, then draws the `TranscriberUpdateBadge` label size while it fits and its indicator size before the label could wrap. Destination rows share one fixed trailing column for their count and the shortcut hint, so revealing the hint on hover or keyboard focus never shifts the row. A New tag stands at the end of that column, gives way to the shortcut hint while it shows, and retires for good after its destination is visited.

**Section order.** `SidebarOrder` stores row tokens and `section:` tokens in `dashboard.sidebar.order.v1`. A value without section tokens keeps Library, Capture, App, and unknown, repeated or missing tokens still resolve to all three sections. `sections` and `displayOrder` keep their Library and Capture meaning, while `allSections` drives the wide column and rail and `numberedDisplayOrder` drives the View menu keys and rail tooltips. By default Dictations takes Command-5, Insights Command-6 and Chat Command-7 in the numbered order, while Calendar keeps its fixed Command-8 outside the count, so no present key moves when it is added or moved. Reset stores an empty value and restores both orders.

**States.** Rest, hover, pressed, focused, selected and disabled. A folder row shows the same press plate as the other rows while the mouse button is held on it, and lets it go when a drag starts. A hovered or pressed row takes `backgroundHover` with a faint `textPrimary` overlay while pressed. The selected row uses the sidebar feedback fill and the selected trait, with its glyph in `accentText` and its label in `textPrimary`. A folder name or running meeting title that its row cuts is measured by `SidebarNameProbe` and shows whole in `SidebarNameTipOverlay` after `TranscriberBrowserMetrics.hoverDelay`, which is 500 ms or zero in a render picture: the `callout` title in `textPrimary` over an optional `caption` detail in `textSecondary` on `backgroundRaised` with a `borderStrong` hairline and the 8 point corner, 4 points right of the row and at most 320 points wide and the available width, wrapping instead of cutting. A name that fits keeps the system tooltip. Leaving the row clears the tip, a drag, a press or an open menu keeps it clear, and the delayed probe declines to show it while a menu panel is open. A folded folder that holds the selected one rests on the quiet `backgroundHover` plate with a 10 point `caretRight` in `accentText` between its name and its count, 4 points clear on both sides, and the Meetings row takes the same plate while the whole tree is folded. A rename swaps the row for the shared text field (`transcriberField`) at the same 28 points, with its 2 point `accentText` focus edge, and one `warningText` line under it reads Enter a folder name or Name already in use while editing goes on. Start meeting is disabled while a meeting records or starts. The pill uses a red dot while recording and amber while paused or processing, but the dot never carries the state alone, because the pill label and its accessibility value say Recording or Paused in words. Update marks use `TranscriberUpdateBadge` beside Settings, and the collapsed rail keeps its update dot from the same status value.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `SidebarMetrics.rowHeight` | `28` | The height of a sidebar row. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `SidebarViewMetrics.railItem` | `CGSize(width: rem(40), height: TranscriberTheme.largeControlHeight)` | The target of every rail item. |
| `largeControlHeight` | `36 px` | The height of a large control. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `surfaceSelected` | `#26221F` | The plate of a selected row. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `transcribing` | `#FFC531` | Transcriber extension amber: transcribing and processing. |
| `recording` | `#FF6363` | Live state, recording dots, waveforms and badges. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `metadataMonospaced` | `fontSize 11 px, fontWeight 500, fontDesign monospaced` | The metadataMonospaced type role at 11 points with medium weight in a monospaced design. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `SidebarViewMetrics.railRuleWidth` | `rem(22)` | The width of the rule under a rail group. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `glyphLarge` | `20 px` | A glyph in headers and sheet titles. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `SidebarViewMetrics.railDotSide` | `rem(7)` | The side of a rail status dot. |
| `SidebarViewMetrics.railDotInset` | `rem(TranscriberStep.space6)` | How far a rail item's dot stands in from the item's top trailing corner. |
| `SidebarViewMetrics.sectionHeaderTopInset` | `TranscriberTheme.spacing10` | The top inset of a sidebar section header. |
| `SidebarViewMetrics.sectionHeaderBottomInset` | `TranscriberTheme.spacing3` | The bottom inset of a sidebar section header. |
| `SidebarViewMetrics.brandMarkCorner` | `rem(2)` | The corner radius of the sidebar brand mark diamond. |
| `recordingFill` | `#FF6363` | Labelled stop/record buttons: coral, the one live color, with dark ink so the label reads. |
| `glyphMicro` | `10 px` | A glyph inside a chip or a metadata mark. |
| `paneTitle` | `fontSize 15 px, fontWeight 600` | The paneTitle type role at 15 points with semibold weight. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `SidebarViewMetrics.folderDisclosureWidth` | `rem(20)` | The width of the folder disclosure slot. |
| `SidebarViewMetrics.meetingsHeaderActionWidth` | `rem(24)` | The width of the meetings header action in the sidebar. |
| `TranscriberBrowserMetrics.hoverDelay` | `.milliseconds(500)` | Long enough that a pointer crossing a row does not open a card, short enough to feel direct. Radix HoverCard opens at 700 ms, which is slow for a dense list. |
| `SidebarViewMetrics.folderDisclosureHeight` | `rem(TranscriberRowHeight.sidebar.height)` | The height of the folder disclosure slot. |
| `successText` | `#59D499` | Success status labels, legible on cards and success tints. |
| `SidebarViewMetrics.preparationStatusLineSpacing` | `rem(1)` | The line spacing of the preparation status text. |
| `sectionHeading` | `fontSize 11 px, fontWeight 600` | The sectionHeading type role at 11 points with semibold weight. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `accent` | `#E6E6E6` | Fills for primary actions and selection. |
| `SidebarViewMetrics.heldSelectionGlyph` | `TranscriberTheme.glyphMicro` | The size of the held-selection glyph in a folded folder row. |
| `SidebarViewMetrics.heldSelectionWidth` | `rem(10)` | The width of the held-selection caret slot in a folded folder row. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `SidebarViewMetrics.dragChipMaxWidth` | `rem(320)` | The most width a dragged sidebar chip takes. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |
| `SidebarViewMetrics.cutRowOpacity` | `0.001` | - |
| `SidebarViewMetrics.scrollFadeHeight` | `rem(24)` | The height of the sidebar scroll fade band. |
| `spacing24` | `24 px` | A gap or inset of 24 points on the shared spacing scale. |
| `SidebarViewMetrics.folderDepthIndent` | `rem(TranscriberStep.space12)` | How far each folder tree level indents. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Rows are native buttons with the button role and selected trait. In the folder tree Up and Down walk the visible rows, Left folds a parent or goes to the row that holds it, and Right unfolds a parent or enters it. Shift-F10 or the Menu key opens the action panel of the focused folder or destination. Return and Escape end a rename and hand the keyboard back to the folder's row. While any control of the sidebar holds the keyboard, Start meeting and Stop included, the page leaves the arrows, Return, Space and Escape alone, and a press in the page ends that hold. Command-N starts a meeting from every page, also while a narrow window hides the sidebar. Command-K offers the same destinations and the toggle shortcut folds the column in regular mode and opens or closes the overlay in compact mode. The toggle command stands in four places that all read `DashboardSidebarCommand`: the View menu item, the toggle tooltip, the overlay close button tooltip and the last row of each dashboard page's Command-K panel. The menu item owns Control-Command-S, so the panel row draws its key cap and leaves the press to the menu, and while a layout hides the whole sidebar the menu item is disabled and the panel row is absent. The grip is a focus stop beside its row, and Space opens the folder panel from it. The rail toggle keeps a 26 point target, rail rows keep named tooltips with their Show or Hide sidebar Control-Command-S hint, Search names Command-F in the row and in the rail's tooltip except on Settings, where the key finds a setting, and on Chat, where it finds in the open chat, and keyboard navigation draws the shared 2 point focus ring and reveals the shortcut hint in place of the count. A mouse click leaves no ring and shows no keyboard hint. The Settings update badge is its own focus stop named View available update for an app update or View available model update for a model update, and its help names the same destination. VoiceOver reads sections as headers, each folder's whole path, level, count and open state, the selected folder a folded parent holds, counts with their labels and update availability on the Settings row. A section heading is a keyboard focus stop with Move section up and Move section down actions and a drag hint. Shift-F10 or the Menu key opens its shared action panel, and a movable destination row offers the same section moves beside its row moves.

**Dragging and ordering.** The six-dot grip takes the empty leading slot on hover, on keyboard focus and while the row drags, and the count stays visible. The folder grip and the Library, Capture and App headings show an open hand under the pointer. Their system drag sessions request a closed hand at the drag boundary, but macOS owns the pointer during the system drag and may replace it. Release, cancellation, a hidden handle and a window without the keyboard release the claim and restore the arrow. Whole folder and destination rows keep the arrow because a click opens them. Dragging a meeting outlines the destination, names it and unfolds a closed parent after a pause. Dragging a folder shows an insertion line before or after a sibling subtree. A dashed edge explains a blocked drop across parents. Move up and Move down use the same ordering rule. A successful move offers Undo in the shared notice. A failed write offers Try again. If the destination disappeared, the picker opens with the remaining paths.

A section heading drags the whole section through `com.skilled.transcriber.sidebar-section`, exported in the app bundle. The whole block is the drop target and the pointer's half chooses the same capsule mark above or below it that a row uses. Rows keep `com.skilled.transcriber.sidebar-tab`, and folders and meetings keep `app.transcriber.local-filing`, so no drag type shows another type's mark. The rows inside a section keep their own drops. Heading and row menus offer Move section up, Move section down and Reset sidebar order, with boundary actions disabled. Moves use `TranscriberMotion.navigation` and respect Reduce Motion, and a physical release clears a mark even when SwiftUI omits the exit callback.

**Usage.**

- Use `SidebarView` once in the dashboard.
- Use `DashboardSidebarOverlay` for the overlay presentation in narrow windows, with `TranscriberOverlayDismissLayer` for its outside interaction and Escape.
- Drive the compact breakpoint, the regular collapse memory and the overlay state from `DashboardSidebarPresentation`, never a second open or collapse flag in a row or a screen.
- Use `DashboardSidebarCommand` for every place that shows or runs the sidebar toggle, and never write its key, its glyphs or the Show and Hide words a second time.
- Use a list row (`TranscriberListRow`) or a toolbar tab (`TranscriberToolbarTabs`) for content navigation that is not the dashboard sidebar.
- Draw the Settings-row update with the shared `TranscriberUpdateBadge` atom and `TranscriberUpdateBadge.Status`, never a private badge copy.
- Use `.dragHandCursor(identifier:)` only on the folder grip and section headings. The existing `FolderDragSession` and `SidebarDragSession` release the shared owner when their providers clear.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/dashboard-root-view.swift`: Dashboard root screen, 4 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Sidebar gallery](../../../../../assets/screenshots/components/dark/sidebar.png)

Swift: `SidebarView(appState:controller:isCollapsed:)` in `sidebar-view.swift`.

## Source

- [`sidebar-view.swift`](sidebar-view.swift)
- [`drag-hand-cursor.swift`](../atoms/drag-hand-cursor.swift)
- [`sidebar-order.swift`](../../sidebar-order.swift)
