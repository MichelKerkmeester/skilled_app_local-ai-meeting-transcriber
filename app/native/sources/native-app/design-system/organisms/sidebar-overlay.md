# Sidebar overlay

The narrow-window presentation of the sidebar as a scrim and a sliding panel. Tier 2, a behaviour model and a Root with named slots. Follows the overlay drawer pattern, shadcn/ui Sheet for a side panel with an overlay behind it, and Untitled UI's mobile drawer and slideout menus for the same navigation content in a leading drawer with a dimmed page.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `isOpen` | `Bool` | - | Whether the sidebar overlay stands open. | stored property |
| `titlebarHeight` | `CGFloat` | - | The title bar height the overlay clears. | stored property |
| `protectedWidth` | `CGFloat` | - | The width of the protected content at the leading edge. | stored property |
| `onDismiss` | `(TranscriberOverlayDismissTrigger) -> Void` | - | Called when the part is dismissed. | stored property |
| `content` | `() -> SidebarContent` | - | The content the caller supplies. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots: scrim, panel, content, edge and shadow. The scrim is black at `opacityStrong` 0.60, hidden from accessibility and taking no hits. The panel hosts the sidebar content over the page on `backgroundRaised`, at the leading edge and the full window height with its content padded below the titlebar, with a 1 point `listBorder` edge hairline, the shared top highlight and the `overlay` elevation.

**Variants and sizes.** One axis, `state`, with `closed` and `open`. `DashboardSidebarPresentation` drives the state. The host resolves the panel width between 168 and 320 points, at the standard 196 points unless the reader stored another width.

**States.** Closed, opening, open and closing. The panel slides in from the leading edge and fades with the navigation motion while the scrim fades only, and the page beneath remains visible. Under Reduce Motion the animation is removed, so the overlay appears and leaves at once.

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

**Keyboard and accessibility.** The overlay dismiss layer handles Escape and outside clicks. Focus opens on the selected row, stays inside the panel while the page and the rail behind it are disabled, hidden from VoiceOver and taking no hits, and returns to the toggle on close unless a destination was chosen. The covered page keeps its look through the covered-by-panel environment while only the scrim dims it. The header draws the esc key cap and a close mark. VoiceOver reads the panel as one contained element labelled Sidebar with the modal trait, after the page.

**Usage.**

- Use it only for the narrow window sidebar, inside `DashboardContentLayout` for the compact presentation.
- Use the inline `SidebarView` presentation on a wide window.
- Do not present it as a floating `NSWindow`.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/dashboard-root-view.swift`: Dashboard root screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Sidebar overlay gallery](../../../../../assets/screenshots/components/dark/sidebar-overlay.png)

Swift: `DashboardSidebarOverlay(...)` in `dashboard-sidebar-overlay.swift`.

## Source

- [`dashboard-sidebar-overlay.swift`](dashboard-sidebar-overlay.swift)
