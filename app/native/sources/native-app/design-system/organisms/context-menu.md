# Context menu

The right-click context menu of a row or region, drawn by the app's own Menu panel at the pointer. Tier 2, a coordinator plus a region presenter with named parts. Follows React Aria's context menu trigger, Untitled UI's Dropdowns for the grouped rows, Base UI's Context Menu for the menu anchored at the pointer, and Radix Primitives' Context Menu for its part names.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `coordinator` | `TranscriberContextMenuCoordinator?` | `nil` | Set by tests; the live presenter follows the coordinator of the window it is in. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Parts: the secondary-click region (`TranscriberSecondaryClickRegion`), the floating panel host, the dismiss observer (`TranscriberContextMenuDismissObserver`) and the host window reader (`TranscriberHostWindowReader`). The region captures a right click and its pointer position, the coordinator opens the panel anchored there and the observer dismisses it on an outside click or Escape. The floating host also closes the panel when its host window moves, resizes or starts a sheet.

**Variants and sizes.** No variant axis. A request carries the item id, title, sections, pointer x and anchor, placeholder, footer, width, notice, query label, empty message, `staysActualSize` for an item of a floating surface, and the close callback. The context variant stands 330 points wide and grows to 440 for a long name, at actual size for a floating surface item, drawn in the floating Menu panel window so it crosses window edges as a native menu does.

**States.** Closed, open, hover, selected and dismissed. The panel shares every Menu panel state. The first highlighted row comes from `TranscriberActionPanelLogic.startID(in:isPage:query:)`, so a menu of choices opened on a checked value starts on that row and a menu that opens with commands starts on the first command. The region has no resting chrome. The trigger labels, `TranscriberMenuChipLabel` for a chip and `TranscriberMenuIconLabel` for a bare glyph, draw the shared focus ring around their own shape, so a button that wears one shows where the keyboard stands.

**Room to the edge.** The open panel is placed at the pointer by `TranscriberMenuPanelLayout`, which keeps 12 points clear of the window edge, the room a page menu keeps. Over a window too small to hold a menu it keeps the same 12 to the screen edge. A menu opened from a button, a pop-up or the status item keeps 8. The anchored rule, `TranscriberContextMenuLayout`, keeps the same 12 to every edge of its container.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `TranscriberListMetrics.actionPanelWidth` | `330` | The action panel's own numbers, shared by the panel and the anchored menu placement so the measured panel and its placement cannot drift apart. |
| `TranscriberListMetrics.actionPanelMaxHeight` | `actionPanelSearchHeight + actionPanelHairline + actionPanelScrollCap` | The most height of an action panel. |
| `TranscriberListMetrics.minimumActionPanelListHeight` | `96` | The shortest a bounded command list may become while its filter and footer stay visible. |
| `TranscriberListMetrics.actionPanelSearchHeight` | `34` | The height of the action panel search field. |
| `TranscriberListMetrics.actionPanelHairline` | `1` | The hairline width in an action panel. |
| `TranscriberListMetrics.actionPanelNoticeHeight` | `76` | The notice part above the list before it is measured: a two-line callout and its margins. |
| `TranscriberListMetrics.actionPanelPreviewHeight` | `58` | The preview part under the list before it is measured: two lines of text and padding. |
| `TranscriberListMetrics.actionPanelPadding` | `TranscriberStep.space6` | The padding inside an action panel. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `defaultAccent` | `#E6E6E6` | The neutral Mist fill of primary actions and selection. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `TranscriberMenuChipMetrics.contentSpacing` | `TranscriberTheme.spacing3` | The spacing between menu chip content parts. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `TranscriberMenuChipMetrics.height` | `rem(16)` | The height of a menu chip label. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The region adds the `.showMenu` accessibility action so VoiceOver and the keyboard context menu key can open the same panel. The panel exposes the menu role tree. Escape and outside clicks close it. The key a row shows runs that row, Delete too, until a filter is typed.

**Usage.**

- Use `.transcriberItemContextMenu(itemID:title:sections:...)` on a row or list item, such as a dictionary word or a meeting row, and on a region for its actions.
- Pass `cornerRadius` on a card, so the ring of its open menu follows the card's own corner. An editable Insights card uses the same panel for Move earlier, Move later and Hide, beside its grip and keyboard actions.
- Use `TranscriberMenuButton` or `TranscriberMenuTrigger` for a visible trigger.
- Never add a native `.contextMenu` or `NSMenu`.
- Use `NSAlert` or a sheet for a destructive confirmation that needs a full sentence.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/chat-window-controller.swift`: Chat window controller file, 1 mention.
- `app/native/sources/native-app/dashboard-root-view.swift`: Dashboard root screen, 1 mention.
- `app/native/sources/native-app/meeting-templates-manager-view.swift`: Meeting templates manager screen, 1 mention.
- `app/native/sources/native-app/settings-page.swift`: Settings screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Context menu gallery](../../../../../assets/screenshots/components/dark/context-menu.png)

Swift: `TranscriberItemContextMenuPresenter` and `.transcriberItemContextMenu(...)` in `item-context-menu.swift`.

## Source

- [`item-context-menu.swift`](item-context-menu.swift)
