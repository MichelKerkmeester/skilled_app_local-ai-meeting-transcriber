# Action panel

The Command-K panel of every list screen: a searchable, grouped command list that draws on the Menu panel surface. Tier 2, a behaviour model plus a Root view with named slots. Follows Raycast's ActionPanel and React Aria's Menu collection model. A floating request with `takesKeyboard: false` answers the pointer only and orders in front without becoming key, for a floating surface menu that leaves the keyboard with the app in front.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `pageTitle` | `String?` | `nil` | The title of the page the panel opens over. | stored property |
| `sections` | `[TranscriberActionSection]` | - | The panel sections the menu shows. | stored property |
| `selectedID` | `String?` | - | The id of the chosen row, when one stands. | stored property |
| `query` | `Binding<String>` | - | The filter words, held by the caller. | stored property |
| `placeholder` | `String` | `"Search actions…"` | The field's prompt on the first page, such as "Search models…". | stored property |
| `pagePlaceholder` | `String` | `"Search…"` | The field's prompt on an opened page, for a menu that names its field alike on every page. | stored property |
| `footer` | `String?` | `nil` | One line under the list that names the panel's keys, as a command menu's footer does. | stored property |
| `footerActions` | `AnyView?` | `nil` | A fixed footer of clickable actions, such as the slash list's New, Import and Manage controls. | stored property |
| `showsRowReturnHint` | `Bool` | `true` | Whether the highlighted row carries the Return key hint. Lists whose header or footer already names Return turn it off so the row keeps its own source value and chevron. | stored property |
| `width` | `CGFloat` | `TranscriberListMetrics.actionPanelWidth` | The panel's width in unzoomed points. | stored property |
| `notice` | `TranscriberActionPanelNotice?` | `nil` | A first-run tip above the list. | stored property |
| `header` | `AnyView?` | `nil` | The header view above the list, when one stands. | stored property |
| `queryLabel` | `String` | `"Search for actions"` | The field's VoiceOver name, such as "Search skills". | stored property |
| `pageQueryLabel` | `String?` | `nil` | The field's VoiceOver name on an opened page. Nil names it after the page. | stored property |
| `emptyMessage` | `String` | `TranscriberActionPanelEmpty.defaultMessage` | What the empty list says, naming what was searched, such as "No matching skills". | stored property |
| `showsFilterField` | `Bool` | `true` | False for the List variant, which has no filter field, and for a context panel before the first typed character reveals it. | stored property |
| `focusesFilterField` | `Bool` | `true` | False for a list that opens while someone types in a text, such as the slash inserter, so the keys stay in that text and narrow the list from there. | stored property |
| `onBack` | `(() -> Void)?` | `nil` | Where the back row goes when a page is open. | stored property |
| `drawsSurface` | `Bool` | `true` | Drawn by the floating host, which supplies the AppKit menu roles itself. | stored property |
| `columnSections` | `[[TranscriberActionSection]]?` | `nil` | A two-column page, such as the slash inserter, whose sections are split either side of a central hairline. Nil draws the standard single-column list. | stored property |
| `maximumHeight` | `CGFloat?` | `nil` | The most height the whole panel may take in unzoomed points, or nil for the shared list cap. A bounded panel keeps its filter field and footer and scrolls only its command list. | stored property |
| `roomCap` | `CGFloat?` | `nil` | The height the whole panel may take where its host has the room, in unzoomed points. The list grows into it up to 560 points, and `maximumHeight` still wins. Nil takes the room that `transcriberActionPanelInset` measured. | stored property |
| `onHover` | `((String) -> Void)?` | `nil` | Called when the pointer enters a row, so the pointer and the keyboard share one highlight. | stored property |
| `listedSections` | `[TranscriberActionSection]?` | `nil` | The rows before the typed filter, for a host that filters `sections` itself. Nil takes `sections`. | stored property |
| `onRun` | `(TranscriberAction) -> Void` | - | Called with the action the reader runs. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Parts in drawing order: optional back row, optional filter field, an optional `header` slot such as the slash list's Insert skill row or the model picker's pinned current model, optional notice, sections with optional title and note, rows with mark, icon, title, badges, subtitle, value, shared highlight and trailing glyph, an empty message, a `more below` line under a list that is longer than the panel, an optional preview, an optional footer key hint and an optional fixed `footer actions` slot of clickable buttons. `TranscriberActionPanelOverlay` places the panel under the trailing end of a header bar, or over the bottom trailing corner when it is passed the `footer` placement, with a click-away layer. `TranscriberActionPanelState.overlay(root:panel:)` builds that overlay for a screen whose panel owns one root list, resolving the page, filter and selection from the root and routing the chosen row back through the state. A panel takes the keyboard into its filter field when it opens. One that opens while someone types in a text, such as the slash inserter of the notes, passes `focusesFilterField: false`, so the keys stay in that text and the screen narrows the list from there. The list scrolls independently between fixed header and footer slots, keeps whole rows at rest, and the reorderable row part (`TranscriberReorderableRow`) draws the In menu checkbox column of the skills manager with drag handles and separate keyboard Move up and Move down actions.

**Variants and sizes.** `TranscriberActionPanelState` holds the open state, page stack, query and selection, with open, close, toggle and back. `TranscriberActionSection` groups actions with a `plain`, `radio` or `checkbox` kind. `TranscriberAction` carries title, symbol, shortcut, role, enabled, children page, chosen mark, badges, search terms, alternate command, detail page, subtitle, `stateTone`, preview, value and highlight terms. It also carries identifier and a person whose initials replace the symbol. With `symbolInMarkColumn` a command under a list of switches, such as Add tag under the ticks of the tags panel, draws its symbol small in the mark column and has no icon slot, so the panel has one glyph column. A panel without a mark column draws that row with its icon. The column is decided from every listed row, not from the rows a typed filter leaves, so typing never moves the rows sideways. A host that filters the sections itself passes the unfiltered ones as `listedSections`. Width is `TranscriberListMetrics.actionPanelWidth` or the wider picker width. Regular rows have a 32 point minimum height and rows with a description have a 46 point minimum height from `TranscriberListMetrics`. The panel has one radius. A row draws its name 13 medium and its description 12 regular, at rest and while a filter is typed. A hosted list fits its rows between 220 and 330, and only a long name takes it further, up to 440. Under a floating surface (`transcriberZoomExempt`, or `staysActualSize` on a request) every part keeps the size of 100 percent. A list longer than its cap stops on a whole row (`TranscriberActionPanelLogic.listFit`) and names what continues with `TranscriberActionPanelMore`, a 24 point centred "More below" with a caret in `textTertiary` under a hairline, which goes once the end of the list is in view. At the end the list starts on a row's top edge and takes as much of the line's place as holds whole rows (`viewportHeight`), so no row is cut and no empty band shows. The panel can stand up to one row lower there than with the line. A list that opens on a row far down puts a row's top edge at its own (`openingRowID`), with that row near the middle or among the last rows. A list cut at its top reads "More above" there, with `TranscriberActionPanelMore(edge: .top)`. The two columns of the slash inserter end their rows at different heights, so there the list stops on the lowest row end that cuts no row of either column (`columnFit`), with the same fade and "More below" line under it. A list grows past the 340 point cap to the room between its anchor and the window edge, which the host passes as `roomCap`, up to 560 points. A panel inset into the window (`transcriberActionPanelInset`) is also cut to the height the window has, under the 340 point cap where the window is low, so its frame and More below stay inside it. While a bar holds a control that has to stay in sight, such as Stop on a live recording bar, the screen passes the bar's `.global` frame as `transcriberActionPanelKeptClear` and the panel starts under the bar. A row without room for everything drops its key cap. A short value of ten characters or fewer stays whole and the title is cut at its end, while a longer value gives way before the title is cut. The room between the name and what trails it has no least width and takes no gap of its own, so a key cap leaves only where the name would be cut. A step the row runs, such as Download, wears the outlined regular button. On a row with a description the button stands after both lines, centred on the whole row, so the title line keeps the height of its text. Badges and the key cap stay on the title line. A description takes two lines in every row, and a row without one puts its badges in the room its whole name leaves: all of them, else the first, else none. A host that bounds the whole panel passes `maximumHeight` in unzoomed points, which wins over the room, and `TranscriberActionPanelLogic.listHeight` keeps the filter field, back row, preview and footer visible while only the command list scrolls, never below `TranscriberListMetrics.minimumActionPanelListHeight`.

**States.** Rest, hover, selected, pressed, focused, disabled and page. The selected row draws the selection plate and hover fills the row. Disabled rows draw the title and symbol in `textTertiary` once unless `stateTone` is set. `stateTone` supplies the title and icon ink even when `isEnabled` is false. The description stays `textTertiary` and may say why. A chosen radio or checkbox row shows its mark and a destructive row uses the destructive text role. Search matches in a row title or description draw through the shared `TranscriberSearchHighlightLogic`, never a private tint. A list longer than its room fades under a small caret at its lower edge until its last row is in view. Open and close follow the overlay and the trigger.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `TranscriberListMetrics.actionPanelScrollCap` | `340` | The scroll list cap of an action panel before it grows into available room. |
| `TranscriberListMetrics.actionPanelSearchHeight` | `34` | The height of the action panel search field. |
| `TranscriberListMetrics.actionPanelHairline` | `1` | The hairline width in an action panel. |
| `TranscriberListMetrics.actionPanelBackRowHeight` | `28` | The back row of a panel child page, matching its 28 point minimum height. |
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
| `TranscriberListMetrics.actionPanelFooterHeight` | `26` | The key line under a panel's list, the height of a compact control. |
| `TranscriberListMetrics.actionPanelNoticeHeight` | `76` | The notice part above the list before it is measured: a two-line callout and its margins. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `cornerPanel` | `12 px` | The corner of a panel. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `TranscriberListMetrics.topHighlightOpacity` | `0.07` | The white line along the top edge of a raised surface. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `glyphMicro` | `10 px` | A glyph inside a chip or a metadata mark. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `TranscriberActionPanelMetrics.markColumnWidth` | `14` | The width of the mark column in panel rows. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `TranscriberListMetrics.actionPanelAvatarSize` | `TranscriberAvatarSize.row.side` | The initials of a person row in a panel, inside its 32 points. |
| `TranscriberListMetrics.actionPanelAvatarFontSize` | `TranscriberAvatarSize.row.initialsSize` | The font size of a person avatar in an action panel row. |
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |
| `TranscriberActionPanelMetrics.iconColumnWidth` | `15` | The width of the icon column in panel rows. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `calloutMedium` | `fontSize 13 px, fontWeight 500` | The calloutMedium type role at 13 points with medium weight. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `cornerMicro` | `1 px` | The smallest corner for a dash or a key cap mark. |
| `TranscriberActionPanelMetrics.mixedMarkWidth` | `8` | The width of the mixed mark dash in panel rows. |
| `TranscriberActionPanelMetrics.mixedMarkHeight` | `2` | The height of the mixed mark dash in panel rows. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `metadataRegular` | `fontSize 11 px, fontWeight 400` | The metadataRegular type role at 11 points with regular weight. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |
| `TranscriberActionPanelMetrics.dismissBoxSide` | `18` | The side of the dismiss box in a panel. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `spacing14` | `14 px` | A gap or inset of 14 points on the shared spacing scale. |
| `NotesEditorMetrics.blockMenuWidth` | `268` | The width of the block menu panel. |
| `NotesEditorMetrics.turnIntoPanelWidth` | `224` | The width of the Turn into panel. |
| `NotesEditorMetrics.slashPanelWidth` | `486` | The width of the slash inserter panel. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The panel maps to the WAI-ARIA menu pattern through an AppKit menu accessibility tree. Arrows move and wrap, Option-Up and Option-Down jump to the first and last rows, as Home and End do, typing selects by prefix, Return runs, Command-Return runs the alternate, Right opens a page or detail, Left and Escape go back one level or close, Command-K closes. A bounded list scrolls the highlighted row into view as the arrows move, keeping its filter field and footer in place. `TranscriberActionPanelLogic.checkedID(in:)` returns the row that holds the current pick, which is a chosen row or the marked row of a radio section, so an anchored choice menu seeds its initial keyboard focus from that row before the first enabled row and Return keeps the current choice. Check marks in any other section are switches, so such a list starts at its first enabled row and Return never turns off a mark that was only looked at. Every list and page takes its first highlight from `TranscriberActionPanelLogic.startID(in:isPage:query:)`. A child page of choices starts on its current row. A first list does so only when every group before that row is a group of choices, so Command-K, which opens with commands, keeps Return on the first command although a view or period further down is chosen. Switches and a typed search start on the first enabled row. A child page asks "Search…" unless the caller passes `pagePlaceholder`, as the block menu does with "Search actions" and the Re-transcribe page of a meeting with "Search models…". VoiceOver names the field after the page unless the caller passes `pageQueryLabel`, as that page does with "Search models". A child page draws no group title equal to its own, and with `filtersPage: false` on its parent row a hosted menu shows the field there only once a letter is typed. A row of a `staysOpen` section runs without closing the panel. Search filters by title, description and search terms and marks matches through the shared highlight. The skills manager's In menu checkbox, row detail target and reorder handle are separate keyboard targets, and focus returns to the opener after Done. VoiceOver skips the More below line, since it reads every row of the list. It reads the panel title, section labels, row title, its badges in the row help, value, shortcut and enabled state.

**Usage.**

- Use `TranscriberActionPanel` with `TranscriberActionSection` for the Command-K commands of a list screen.
- Use `TranscriberMenuButton` or `TranscriberMenuTrigger` for a pull-down that opens the same panel family.
- Use `TranscriberActionPanelOverlay` for the floating placement over a screen instead of a local wrapper.
- Use `TranscriberPageMenu` in `custom-panel.swift` for a menu that opens from a row or chip inside its page, such as a block menu of the notes. Put it in an overlay over the whole page and pass the frame of the row. It opens below the row, above it near the lower edge, keeps 12 points to every edge, marks its first or current row, owns the keys while it is open and gives the caret back. `TranscriberPagePanel` is the same place for a panel with content of its own. A menu that neither side holds and the page does moves along the edge of the page, beside what opened it where there is room. A panel with `keepsTriggerClear`, such as the block and slash menus of the notes, whose trigger is a row as wide as its column, never covers that row this way: where it cannot stand beside it, it takes the larger side and scrolls there. On a page too low for either side it still stands along the edge.
- Use `TranscriberCustomPanelHost` for a floating panel with content of its own, at a button or one cell of a table. Its window follows the height of the content.
- Use `TranscriberActionPanelState.overlay(root:panel:)` for a screen with one root action list, so no page assembles its own overlay.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/about-acknowledgements.swift`: About acknowledgements file, 1 mention.
- `app/native/sources/native-app/calendar-page-view.swift`: Calendar screen, 1 mention.
- `app/native/sources/native-app/custom-panel.swift`: Custom panel file, 1 mention.
- `app/native/sources/native-app/design-system/organisms/meeting-now-overlay.swift`: Meeting now overlay (design-system/organisms/meeting-now-overlay.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/menu-panel.swift`: Pop-up button (design-system/organisms/pop-up-button.md), 2 mentions.
- `app/native/sources/native-app/dictionary-view.swift`: Dictionary screen, 1 mention.
- `app/native/sources/native-app/global-search-panel.swift`: Global search panel file, 1 mention.
- `app/native/sources/native-app/insights-view.swift`: Insights screen, 1 mention.
- `app/native/sources/native-app/meeting-chat-view.swift`: Meeting chat screen, 2 mentions.
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, 1 mention.
- `app/native/sources/native-app/meeting-templates-view.swift`: Meeting templates screen, 1 mention.
- `app/native/sources/native-app/meetings-view.swift`: Meetings screen, 1 mention.
- `app/native/sources/native-app/notes-block-editor.swift`: Notes block editor file, 4 mentions.
- `app/native/sources/native-app/settings-view.swift`: Settings screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Action panel gallery](../../../../../assets/screenshots/components/dark/action-panel.png)

Swift: `TranscriberActionPanel(pageTitle:sections:selectedID:query:placeholder:pagePlaceholder:footer:footerActions:showsRowReturnHint:width:notice:header:queryLabel:pageQueryLabel:emptyMessage:showsFilterField:focusesFilterField:onBack:drawsSurface:columnSections:maximumHeight:roomCap:onHover:listedSections:onRun:)`, `TranscriberActionPanelOverlay(...)`, `TranscriberActionPanelState.overlay(root:panel:)`, `TranscriberActionPanelState.handle(_:root:)`, `TranscriberActionPanelState`, `TranscriberActionSection`, `TranscriberAction` and `TranscriberActionPanelLogic.listHeight(maximumHeight:roomCap:limit:showsFilterField:hasBackRow:hasPreview:footerReserved:noticeReserved:)` in `design-system/organisms/action-panel.swift`.

## Source

- [`action-panel.swift`](action-panel.swift)
