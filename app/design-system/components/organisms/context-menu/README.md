# Context menu

The right-click context menu of a row or region, drawn by the Menu panel at the pointer.

![Context menu gallery](context-menu.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `TranscriberItemContextMenuPresenter` |
| Code | [`item-context-menu.swift`](../../../../native/sources/native-app/design-system/organisms/item-context-menu.swift) |
| Based on | [Untitled UI context menus](https://www.untitledui.com/react/components/context-menus), with React Aria, Base UI and Radix Context Menu |
| Made for this app | Right click and the menu key open the same panel as the actions button. Row keys work in it. |

## When to use it

### Use it for

- A row or list item, such as a dictionary word or a meeting row, through `.transcriberItemContextMenu(itemID:title:sections:...)`.
- A region that needs its own actions.
- An editable Insights card for Move earlier, Move later and Hide, beside its grip and keyboard actions.

### Use something else

- A visible trigger: [Pull-down button](../pull-down-button/README.md) or [Menu trigger](../menu-trigger/README.md).
- A destructive confirmation that needs a full sentence: `NSAlert` or a sheet.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Region | `TranscriberSecondaryClickRegion`, a background view that takes no hit test | No |
| Floating panel | The Menu panel host that draws the request | No |
| Dismiss observer | `TranscriberContextMenuDismissObserver` | No |
| Host window reader | `TranscriberHostWindowReader` | No |

- The region captures a right click or Control-click and its pointer position. The coordinator opens the panel anchored there.
- An outside click or Escape dismisses the panel.
- The dismiss observer also closes it on an outside scroll, a window resize, a sheet or a resign key.
- The floating host closes it when its host window moves, resizes or starts a sheet.
- A request carries the item id, title, sections, pointer x and anchor, placeholder, footer, width, notice, query label and empty message. It also carries `staysActualSize` and the close callback.
- Pass `cornerRadius` on a card, so the ring of its open menu follows the card's own corner.

## Sizes

- The context menu stands 330 points wide and grows to 440 for a long name.

## States

| State | What changes |
|---|---|
| Closed | No menu and no item outline. |
| Open | A 1 point `defaultAccent` outline marks the item, with `cornerRadius` when given. |
| Hover, selected, dismissed | The panel shares every Menu panel state. |

- The first highlighted row comes from `TranscriberActionPanelLogic.startID(in:isPage:query:)`. A menu of choices opens on its checked value and a menu of commands opens on the first command.
- The region has no resting chrome.
- `TranscriberMenuChipLabel` and `TranscriberMenuIconLabel` draw the shared focus ring around their own shape. A button that wears one shows where the keyboard stands.

## Behaviour

### Room to the edge

- The open panel is placed at the pointer by `TranscriberMenuPanelLayout`, which keeps 12 points clear of the window edge.
- Over a window too small to hold a menu it keeps 12 points to the screen edge.
- A button, pop-up or status item menu keeps 8 points.
- The anchored rule `TranscriberContextMenuLayout` keeps 12 points to every edge of its container.
- On a floating surface item the menu keeps actual size. It draws in the floating Menu panel window, so it crosses window edges as a native menu does.

## Keyboard and VoiceOver

- The region adds the `.showMenu` accessibility action, so VoiceOver and the keyboard context menu key can open the same panel.
- The panel exposes the menu role tree.
- Escape and outside clicks close it.
- The key a row shows runs that row, Delete too, until a filter is typed.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `coordinator` | `TranscriberContextMenuCoordinator?` | `nil` | Set by tests; the live presenter follows the coordinator of the window it is in. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 24 tokens</b></summary>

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
| `cornerMenuRow` | `6 px` | The corner of a row of a menu. |
| `defaultAccent` | `#E6E6E6` | The neutral Mist step. Selection marks, tints, links and search marks derive from it. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `TranscriberMenuChipMetrics.contentSpacing` | `TranscriberTheme.spacing3` | The spacing between menu chip content parts. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `TranscriberMenuChipMetrics.height` | `rem(16)` | The height of a menu chip label. |
| `cornerMenu` | `8 px` | The corner of a menu and the command panel. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Dashboard root screen: `dashboard-root-view.swift`
- Meeting templates manager screen: `meeting-templates-manager-view.swift`
- Settings screen: `settings-page.swift`

### Other files

- Chat window controller file: `chat-window-controller.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Never add a native `.contextMenu` or `NSMenu`.
