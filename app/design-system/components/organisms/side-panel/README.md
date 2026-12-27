<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/organisms/side-panel.md -->
# Side panel

The side panel of the chat window: a titled trailing panel with a close button, a scrolling body and a footer.

![Side panel gallery](settings-rows.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `TranscriberSidePanel` |
| Code | [`side-panel.swift`](side-panel.swift) |
| Follows | Untitled UI Drawers, Radix Dialog and React Aria Dialog |

## When to use it

### Use it for

- The chat settings inspector and any later trailing settings panel.

### Use something else

- A scoped modal task: a sheet.
- Each setting block in the body: [Form section header](../../molecules/form-section-header/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Title | The panel title in the header, with the heading trait | No |
| Badge | A short neutral badge beside the title, such as "This chat" | Yes |
| Key cap | A key cap before the close control, such as esc | Yes |
| Close | A close button with its own accessibility label and Escape hint | No |
| Content | The scrolling body between the header and footer | No |
| Footer | The fixed action bar | Yes |

- The title carries the heading trait.
- The close button draws an `x` at `spacing32` (32 points).
- Content stands in a column with `spacing20` (20 points) and `spacing16` (16 points) padding.
- The leading edge and dividers are a 1 point `surfaceBorder` hairline.
- Docked, the panel paints `backgroundBase` with a hairline leading edge.
- Overlaid, the panel paints `backgroundRaised` with the `floating` elevation. The host draws the shared `scrim` over the reading area behind it.

## Sizes

- One form, as wide as the host offers and full height.
- The host sets the width. The chat inspector takes the `sidePanel` length, 284 to 344 points at 30 percent of the surface.
- The header and footer bars are 44 points at 100 percent zoom, measured in unzoomed points.

## States

| State | What changes |
|---|---|
| Open, docked | The panel docks at its edge on `backgroundBase` |
| Open, overlaid | The panel stands on `backgroundRaised` with the `floating` elevation and the host draws the scrim |
| Closed | The host closes the panel |

- The header and footer remain fixed while the body scrolls.
- It never takes a disabled state.

## Behaviour

### Placement

- The `docks` flag selects the docked base surface or the overlaid raised surface with its elevation.
- The chat window docks the inspector only when three columns fit side by side. They are a 268 point history column, a 420 point minimum reading column and a 300 point panel.
- That docking step is 988 points and wider. Both side columns then draw their fluid widths.
- Below that width and in the floating panel the inspector overlays and history hides temporarily, so the conversation keeps 420 points.

### Copy

- The header badge "This chat" names the live scope. The footer action "Use for new chats" names the future audience.

### Dismissal

- The chat scrim takes an outside click to dismiss the overlay.
- Dismissal restores the sidebar, the reading position and the opener's focus.

## Keyboard and VoiceOver

### Keyboard

- Escape ordering belongs to the host, so a nested search or menu dismisses before the panel closes.
- Tab walks the body controls and footer actions in order inside the overlay. Docked panes keep independent keyboard navigation.

### VoiceOver

- The panel is one contained accessibility region labelled by its title.
- The title is a heading and the close button is named.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `title` | `String` | - | The title shown. |
| `closeLabel` | `String` | - | The spoken name of the close button. |
| `badge` | `String?` | `nil` | An optional short badge beside the title, such as the live scope This chat. |
| `keyCap` | `String?` | `nil` | An optional key cap before the close button, such as the Escape key that dismisses the panel. |
| `docks` | `Bool` | - | Whether the panel docks to its edge. |
| `onClose` | `() -> Void` | - | Called when the reader closes the part. |
| `content` | `() -> Content` | - | The content the caller supplies. |
| `footer` | `() -> Footer` | - | The footer the caller supplies, when one stands. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing20` | `20 px` | A gap or inset of 20 points on the shared spacing scale. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `spacing32` | `32 px` | A gap or inset of 32 points on the shared spacing scale. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Other files

- Chat settings inspector file: `chat-settings-inspector.swift`
<!-- component-pages:where-used:end -->

