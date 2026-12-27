<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/organisms/sidebar-overlay.md -->
# Sidebar overlay

The narrow-window presentation of the sidebar as a scrim and a sliding panel.

![Sidebar overlay gallery](sidebar-overlay.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `DashboardSidebarOverlay` |
| Code | [`dashboard-sidebar-overlay.swift`](dashboard-sidebar-overlay.swift) |
| Follows | The overlay drawer pattern and shadcn/ui Sheet |

## When to use it

### Use it for

- Use it only for the narrow window sidebar in the compact presentation.

### Use something else

- A wide window: the inline [Sidebar](../sidebar/README.md) presentation.
- Never present it as a floating `NSWindow`.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Scrim | Black at `opacityStrong` (0.60), hidden from accessibility and taking no hits | No |
| Panel | Sidebar content on `backgroundRaised`, at the leading edge and full height, padded below the title bar | No |
| Edge | A 1 point `listBorder` hairline at the trailing edge | No |
| Shadow | The shared `overlay` elevation | No |

- The panel has the shared top highlight.

## Variants

### State

| Value | Looks like |
|---|---|
| `closed` | The scrim and panel are gone |
| `open` | The scrim dims the page and the panel stands at the leading edge |

- `DashboardSidebarPresentation` drives the state.

## Sizes

- The host resolves the panel width between 168 and 320 points.
- The standard width is 196 points unless another is stored.

## States

| State | What changes |
|---|---|
| Closed | The overlay is hidden |
| Opening | The panel slides in from the leading edge and fades with the navigation motion |
| Open | The scrim dims the page |
| Closing | The panel slides out and fades while the scrim fades only |

- The page shows.
- Under Reduce Motion the animation is removed, so the overlay appears and leaves at once.

## Behaviour

### Focus

- Focus opens on the selected row and stays inside the panel.
- The page and rail behind it are disabled, hidden from VoiceOver and take no hits.
- Focus returns to the toggle on close unless a destination was chosen.
- The header draws the esc key cap and a close mark.

### Covered page

- The covered page keeps its look through the covered-by-panel environment while only the scrim dims it.

## Keyboard and VoiceOver

### Keyboard

- The overlay dismiss layer handles Escape and outside clicks.

### VoiceOver

- The panel is one contained element labelled "Sidebar" with the modal trait, read after the page.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `isOpen` | `Bool` | - | Whether the sidebar overlay stands open. |
| `titlebarHeight` | `CGFloat` | - | The title bar height the overlay clears. |
| `protectedWidth` | `CGFloat` | - | The width of the protected content at the leading edge. |
| `onDismiss` | `(TranscriberOverlayDismissTrigger) -> Void` | - | Called when the part is dismissed. |
| `content` | `() -> SidebarContent` | - | The content the caller supplies. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `opacityStrong` | `0.6` | A strong plain opacity step. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `shadow` | `#000000` | Full-strength black for shadow and scrim fills, drawn with the opacity roles. |
| `DashboardSidebarOverlayMetrics.scrimOpacity` | `0.3` | The one dimming behind a sheet or panel that covers part of a page. Global search and the feature tour keep a stronger one of their own, because they hold the whole window. |
| `DashboardSidebarOverlayMetrics.transition` | `.move(edge: .leading).combined(with: .opacity)` | The panel's slide and fade transition from the leading edge. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `DashboardSidebarOverlayMetrics.edgeWidth` | `TranscriberTheme.hairline` | The width of the panel's trailing edge hairline. |
| `topHighlight` | `#FFFFFF at 0.07` | The light line along the top edge of a raised surface. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Dashboard root screen: `dashboard-root-view.swift`
<!-- component-pages:where-used:end -->

