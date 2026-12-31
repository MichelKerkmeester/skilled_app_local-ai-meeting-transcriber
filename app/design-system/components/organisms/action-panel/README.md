# Action panel

The Command-K panel of a list screen: a searchable, grouped command list on the Menu panel surface.

![Action panel gallery](action-panel.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `TranscriberActionPanel` |
| Code | [`action-panel.swift`](../../../../native/sources/native-app/design-system/organisms/action-panel.swift) |
| Based on | [Untitled UI dropdowns](https://www.untitledui.com/react/components/dropdowns), with Raycast ActionPanel and React Aria Menu |
| Made for this app | Type to select, keys on rows and pages that Escape steps back from. Arrows say the row and its place. |

## When to use it

### Use it for

- The Command-K commands of a list screen, with `TranscriberActionPanel` and `TranscriberActionSection`.
- A menu that opens from a row or chip inside its page: `TranscriberPageMenu` in `custom-panel.swift`.
- A floating panel with content of its own at a button or table cell: `TranscriberCustomPanelHost`.
- A floating panel over a screen: `TranscriberActionPanelOverlay`.
- A screen with one root action list: `TranscriberActionPanelState.overlay(root:panel:)`.

### Use something else

- A pull-down that opens the same panel family: [Pull-down button](../pull-down-button/README.md) or [Menu trigger](../menu-trigger/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Back row | The page title and a back chevron | Yes |
| Filter field | The search prompt and a hairline under it | Yes |
| Header | A host view above the list | Yes |
| Notice | A first-run tip above the list | Yes |
| Sections | An optional title and note, a divider and rows | No |
| Rows | Mark, icon or avatar, title, badges, subtitle, value, key cap and chevron | No |
| Empty message | One line when nothing matches the filter | Yes |
| More line | A More below or More above line with a caret, on the left edge of the rows | Yes |
| Preview | The title and text of the highlighted row | Yes |
| Footer | A key hint line or fixed footer actions | Yes |

- The panel has one radius, `cornerPanel`. With `drawsSurface` true it draws on `backgroundRaised` with a `listBorder` hairline edge.
- The floating host supplies the AppKit menu roles itself.
- `TranscriberAction` carries its title, symbol, shortcut, role, enabled state, chosen mark, badges, subtitle and search terms.
- It also carries the children page, alternate command, detail page, `stateTone`, preview, value, highlight terms and identifier.
- A person can replace its symbol with initials.
- A row draws its name in `calloutMedium` and description in `caption`.
- The list scrolls between fixed header and footer slots and keeps whole rows at rest.

## Variants

### Section kind

| Value | Looks like | Use it for |
|---|---|---|
| `plain` | Rows run their action | Commands |
| `radio` | Keeps one row on with its mark | A choice of one |
| `checkbox` | Toggles each row independently and may stay open | Switches or filters |

### Row role

| Value | Looks like | Use it for |
|---|---|---|
| `normal` | Resting ink | Usual commands |
| `destructive` | `destructiveText` title and icon | A command that destroys |

### Row mark

| Value | Looks like | Use it for |
|---|---|---|
| `none` | No mark | A plain command |
| `on` | A check mark at the right of the row | A chosen radio or ticked box |
| `off` | An empty mark cell | An unticked box |
| `mixed` | A dash at the right of the row | A partly on set |

### Panel variant

| Value | Looks like | Use it for |
|---|---|---|
| `commandK` | A filter field and the Command-K panel | A list screen panel |
| `context` | A filter field revealed by the first typed character | A pointer context menu |
| `list` | No filter field | A pull-down list |
| `listWithField` | A filter field always | A searchable pull-down |

## Sizes

- A regular row is at least 32 points high and a described row at least 46.
- The panel is `actionPanelWidth` wide by default. A hosted list is as wide as its longest row.
- A name stops at 440 and a description wraps at 330.

## States

| State | What changes |
|---|---|
| Rest | The normal row on `backgroundRaised`. |
| Selected | The row draws the shared selection plate. |
| Hover | A host that passes `onHover` moves the selection to the row under the pointer. |
| Pressed, focused | The shared row button states draw. |
| Disabled | Title and symbol take `textTertiary` once unless `stateTone` is set. The description stays `textTertiary`. |
| State tone | `stateTone` supplies title and icon ink even when the row is disabled. |
| Chosen radio or checkbox | The row shows its mark. |
| Destructive | The row title takes `destructiveText`. |
| Page | A child page shows a back row, its own title and its sections. |

- Open and close follow the overlay and its trigger.

## Behaviour

### Lists and height

- A list longer than its cap stops on a whole row through `listFit`. It names what continues with a 24 point More below line and caret in `textTertiary` under a hairline.
- At the end the list starts on a row's top edge and takes the line's place as far as whole rows fit. No row is cut and no empty band shows.
- The More line and the fade at a cut edge go once the end is in view. A list cut at its top reads More above through `TranscriberActionPanelMore(edge: .top)`.
- A list that opens on a row far down puts that row's top edge at its own through `openingRowID`. The row then stands near the middle or among the last rows.
- The two columns of the slash inserter end their rows at different heights. The list stops on the lowest row end that cuts no row of either column through `columnFit`.
- A list grows past the 340 point cap into the room between its anchor and the window edge, passed as `roomCap`. It stops at 560 points.
- A panel inset into the window through `transcriberActionPanelInset` is cut to the window height under the 340 point cap. Its frame and More line stay inside.
- A bar with a control to keep in sight, such as Stop on a live recording bar, passes `.global` frame as `transcriberActionPanelKeptClear`. The panel starts under the bar.

### Rows and marks

- The column is decided from every listed row, not the rows a typed filter leaves, so typing never moves rows sideways.
- A host that filters the sections itself passes the unfiltered ones as `listedSections`.

### Tight rows

- A row without room for everything drops its key cap.
- A short value of ten characters or fewer stays whole and the title is cut at its end. A longer value gives way before the title is cut.
- The room between name and what trails it has no least width and takes no gap of its own. A key cap leaves only where the name would be cut.
- A step the row runs, such as Download, wears an outlined regular button.
- On a row with a description the step stands after both lines, centred on the whole row. Badges and the key cap stay on the title line.
- A description takes two lines in every row. A row without one puts its badges in the room its whole name leaves: all, else the first, else none.
- A host that bounds the whole panel passes `maximumHeight` in unzoomed points, which wins over the room. The `listHeight` helper keeps filter field, back row, preview and footer visible and scrolls only the list.
- The list never shrinks below `minimumActionPanelListHeight`.

### Pages and search

- A panel takes the keyboard into its filter field when it opens. With `focusesFilterField: false`, as the slash inserter passes, keys stay in the text.
- A child page asks its search prompt unless the caller passes `pagePlaceholder`. The block menu passes Search actions and the Re-transcribe page Search models…
- VoiceOver names the field after the page unless the caller passes `pageQueryLabel`, as that page does.
- A child page draws no group title equal to its own. With `filtersPage: false` on the parent row, a hosted menu shows the field there only once a letter is typed.
- Search filters by title, description and search terms on every word and drops a section with no match. A search-only row appears only while text is typed.
- A row that opts in through `highlightsQuery` or `highlightTerms` marks matches in title and description with `TranscriberSearchHighlightLogic`.
- A row of a `staysOpen` section runs without closing the panel.
- A row with children opens a page and keeps the panel open. Any other leaf closes the panel and returns the action.

### Overlays and hosts

- `TranscriberActionPanelOverlay` places the panel under the trailing end of a header bar, or over the bottom trailing corner with `footer` placement. A click-away layer closes it.
- `TranscriberActionPanelState.overlay(root:panel:)` builds that overlay for a screen whose panel owns one root list. It resolves page, filter and selection from the root and routes the chosen row through the state.
- `TranscriberActionPanelState` holds the open state, page stack, query and selection, with open, close, toggle and back.
- `TranscriberPageMenu` in `custom-panel.swift` opens a menu from a row or chip inside its page. Put it in an overlay over the whole page and pass the row's frame.
- It opens below the row, above it near the lower edge, and keeps 12 points to every edge. It marks its first or current row, owns the keys while open and gives the caret back.
- `TranscriberPagePanel` is the same place for a panel with content of its own. A menu neither side holds moves along the page edge, beside what opened it where there is room.
- A `keepsTriggerClear` panel, such as block and slash menus, never covers a trigger as wide as its column. It uses the larger side and scrolls there, and a low page keeps it on the edge.
- `TranscriberCustomPanelHost` hosts a floating panel with content of its own at a button or one table cell. Its window follows the content height.

### Guest suggestions

- The Calendar guest field floats `TranscriberActionPanel` under the text. Arrows, Return and hover choose a row without moving the form.
- The open guest row stays above later rows, so their text never draws through the panel.

## Keyboard and VoiceOver

### Keyboard

- The panel maps to the WAI-ARIA menu pattern through an AppKit menu accessibility tree.
- Arrows move and wrap. Option-Up and Option-Down jump to the first and last rows, as Home and End do.
- Typing selects by prefix. Return runs the row and Command-Return runs its alternate command.
- Right opens a page or detail, and Left or Escape goes back one level or closes. Command-K closes.
- A bounded list scrolls the highlighted row into view as arrows move and keeps its filter field and footer in place.
- The checked row of a choice group takes the first focus, so Return keeps the current choice. Marked rows in other sections are switches that start at the first enabled row.
- A child page starts on its current row, and a first list only when the groups before it are choice groups. A typed search starts at the first enabled row.
- The skills manager's In menu checkbox, row detail target and reorder handle are separate targets. Focus returns to the opener after Done.

### VoiceOver

- The caret stays in the field, so the arrows say the chosen row and its place, such as Move, 2 of 3. Typing first says how many rows stand.
- VoiceOver skips the More below line, since it reads every row of the list.
- It reads the panel title, the section labels and the row title.
- It reads the row's badges through the row help, its shortcut and its enabled state.
- A row whose mark is on reads Current.
- The row value text is hidden from VoiceOver.
- The preview reads as Preview, then its title and text.

## Properties

<!-- component-pages:properties:start -->
<details>
<summary><b>All 27 properties</b></summary>

| Property | Type | Default | Meaning |
|---|---|---|---|
| `pageTitle` | `String?` | `nil` | The title of the page the panel opens over. |
| `sections` | `[TranscriberActionSection]` | - | The panel sections the menu shows. |
| `selectedID` | `String?` | - | The id of the chosen row, when one stands. |
| `query` | `Binding<String>` | - | The filter words, held by the caller. |
| `placeholder` | `String` | `"Search actions…"` | The field's prompt on the first page, such as "Search models…". |
| `pagePlaceholder` | `String` | `"Search…"` | The field's prompt on an opened page, for a menu that names its field alike on every page. |
| `footer` | `String?` | `nil` | One line under the list that names the panel's keys, as a command menu's footer does. |
| `footerActions` | `AnyView?` | `nil` | A fixed footer of clickable actions, such as the slash list's New, Import and Manage controls. |
| `showsRowReturnHint` | `Bool` | `true` | Whether the highlighted row carries the Return key hint. Lists whose header or footer already names Return turn it off so the row keeps its own source value and chevron. |
| `width` | `CGFloat` | `TranscriberListMetrics.actionPanelWidth` | The panel's width in unzoomed points. |
| `notice` | `TranscriberActionPanelNotice?` | `nil` | A first-run tip above the list. |
| `header` | `AnyView?` | `nil` | The header view above the list, when one stands. |
| `pageContent` | `AnyView?` | `nil` | A page that draws itself, in place of the list. |
| `queryLabel` | `String` | `"Search for actions"` | The field's VoiceOver name, such as "Search skills". |
| `pageQueryLabel` | `String?` | `nil` | The field's VoiceOver name on an opened page. Nil names it after the page. |
| `emptyMessage` | `String` | `TranscriberActionPanelEmpty.defaultMessage` | What the empty list says, naming what was searched, such as "No matching skills". |
| `showsFilterField` | `Bool` | `true` | False for the List variant, which has no filter field, and for a context panel before the first typed character reveals it. |
| `focusesFilterField` | `Bool` | `true` | False for a list that opens while someone types in a text, such as the slash inserter, so the keys stay in that text and narrow the list from there. |
| `onBack` | `(() -> Void)?` | `nil` | Where the back row goes when a page is open. |
| `drawsSurface` | `Bool` | `true` | Drawn by the floating host, which supplies the AppKit menu roles itself. |
| `columnSections` | `[[TranscriberActionSection]]?` | `nil` | A two-column page, such as the slash inserter, whose sections are split either side of a central hairline. Nil draws the standard single-column list. |
| `maximumHeight` | `CGFloat?` | `nil` | The most height the whole panel may take in unzoomed points, or nil for the shared list cap. A bounded panel keeps its filter field and footer and scrolls only its command list. |
| `roomCap` | `CGFloat?` | `nil` | The height the whole panel may take where its host has the room, in unzoomed points. The list grows into it up to 560 points, and `maximumHeight` still wins. Nil takes the room that `transcriberActionPanelInset` measured. |
| `onHover` | `((String) -> Void)?` | `nil` | Called when the pointer enters a row, so the pointer and the keyboard share one highlight. |
| `scrollRoom` | `CGFloat` | `0` | The room beside the rows for the scroll bar of a list that scrolls, in unzoomed points. |
| `listedSections` | `[TranscriberActionSection]?` | `nil` | The rows before the typed filter, for a host that filters `sections` itself. Nil takes `sections`. |
| `onRun` | `(TranscriberAction) -> Void` | - | Called with the action the reader runs. |

</details>
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 63 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `TranscriberListMetrics.actionPanelScrollCap` | `340` | The scroll list cap of an action panel before it grows into available room. |
| `TranscriberListMetrics.actionPanelSearchHeight` | `34` | The height of the action panel search field. |
| `TranscriberListMetrics.actionPanelHairline` | `1` | The hairline width in an action panel. |
| `TranscriberListMetrics.actionPanelBackRowHeight` | `TranscriberRowHeight.list.height` | The back row of a panel child page, tall enough that its words stand clear of the top edge. |
| `TranscriberListMetrics.actionPanelPreviewHeight` | `58` | The preview part under the list before it is measured: two lines of text and padding. |
| `TranscriberListMetrics.minimumActionPanelListHeight` | `96` | The shortest a bounded command list may become while its filter and footer stay visible. |
| `TranscriberListMetrics.actionPanelRoomCap` | `560` | The most a list grows to where its panel has the room, and the fade at an edge that cuts a scrolled list. |
| `TranscriberListMetrics.actionPanelMoreHeight` | `24` | The More below line under a list that is longer than its panel. |
| `TranscriberListMetrics.actionPanelPadding` | `TranscriberStep.space6` | The padding inside an action panel. |
| `TranscriberListMetrics.actionPanelRowHeight` | `TranscriberRowHeight.menu.height` | The height of an action panel row. |
| `TranscriberListMetrics.actionPanelTwoLineRowHeight` | `46` | A row with a description line under its title, as a skill or a template lists. |
| `TranscriberListMetrics.actionPanelFadeHeight` | `24` | The height of the fade at a cut edge of a scrolling action panel list. |
| `TranscriberListMetrics.actionPanelWidth` | `330` | The action panel's own numbers, shared by the panel and the anchored menu placement so the measured panel and its placement cannot drift apart. |
| `TranscriberActionPanelMetrics.windowEdgeRoom` | `16` | What a capped panel keeps free on each side of the visible width. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `destructiveTintHover` | `0.13` | A red tint under the pointer. |
| `TranscriberListMetrics.actionPanelFooterHeight` | `26` | The key line under a panel's list, the height of a compact control. |
| `TranscriberListMetrics.actionPanelNoticeHeight` | `76` | The notice part above the list before it is measured: a two-line callout and its margins. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `TranscriberActionPanelMetrics.iconColumnWidth` | `15` | The width of the icon column in panel rows. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `cornerMenu` | `8 px` | The corner of a menu and the command panel. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `TranscriberListMetrics.topHighlightOpacity` | `0.07` | The white line along the top edge of a raised surface. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `glyphMicro` | `10 px` | A glyph inside a chip or a metadata mark. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `TranscriberListMetrics.menuRowSidePadding` | `TranscriberStep.space16` | The side padding of every row, title and foot of a dropdown, and the back row height. |
| `cornerMenuRow` | `6 px` | The corner of a row of a menu. |
| `TranscriberListMetrics.actionPanelAvatarSize` | `TranscriberAvatarSize.row.side` | The initials of a person row in a panel, inside its 32 points. |
| `TranscriberListMetrics.actionPanelAvatarFontSize` | `TranscriberAvatarSize.row.initialsSize` | The font size of a person avatar in an action panel row. |
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `calloutMedium` | `fontSize 13 px, fontWeight 500` | The calloutMedium type role at 13 points with medium weight. |
| `TranscriberActionPanelMetrics.markColumnWidth` | `14` | The width of the mark column in panel rows. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `cornerMicro` | `1 px` | The smallest corner for a dash or a key cap mark. |
| `TranscriberActionPanelMetrics.mixedMarkWidth` | `8` | The width of the mixed mark dash in panel rows. |
| `TranscriberActionPanelMetrics.mixedMarkHeight` | `2` | The height of the mixed mark dash in panel rows. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `TranscriberActionPanelMetrics.dismissBoxSide` | `18` | The side of the dismiss box in a panel. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `spacing14` | `14 px` | A gap or inset of 14 points on the shared spacing scale. |
| `NotesEditorMetrics.blockMenuWidth` | `268` | The width of the block menu panel. |
| `NotesEditorMetrics.turnIntoPanelWidth` | `224` | The width of the Turn into panel. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `NotesEditorMetrics.slashPanelWidth` | `486` | The width of the slash inserter panel. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Calendar screen: `calendar-page-view.swift`
- Calendar screen: `calendar-screen.swift`
- Dictionary screen: `dictionary-view.swift`
- Insights screen: `insights-view.swift`
- Meeting chat screen: `meeting-chat-view.swift`
- Meeting detail screen: `meeting-detail-view.swift`
- Meeting templates screen: `meeting-templates-view.swift`
- Meetings screen: `meetings-view.swift`
- Settings screen: `settings-view.swift`

### Parts

- [Meeting now overlay](../meeting-now-overlay/README.md)
- [Pop-up button](../pop-up-button/README.md)

### Other files

- About acknowledgements file: `about-acknowledgements.swift`
- Calendar screen guest field file: `calendar-screen-guest-field.swift`
- Custom panel file: `custom-panel.swift`
- Global search panel file: `global-search-panel.swift`
- Notes block editor file: `notes-block-editor.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberReorderableRow` draws the In menu checkbox column of the skills manager with drag handles. It has separate keyboard Move up and Move down actions.
- Under a floating surface (`transcriberZoomExempt`, or `staysActualSize` on a request) every part keeps 100 percent size.
- A floating request with `takesKeyboard: false` answers the pointer only and orders in front without becoming key. It serves a floating surface menu that leaves the keyboard with the app.
