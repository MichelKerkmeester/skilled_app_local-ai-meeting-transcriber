# Overlay dismiss layer

An invisible layer behind an overlay that closes it on an outside click or Escape.

![Overlay dismiss layer gallery](overlay-dismiss-layer.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberOverlayDismissLayer` |
| Code | [`overlay-dismiss-layer.swift`](../../../../native/sources/native-app/design-system/molecules/overlay-dismiss-layer.swift) |
| Based on | No Untitled UI part, Radix DismissableLayer |
| Made for this app | Takes Escape and outside clicks and gives the keyboard back. |

## When to use it

### Use it for

- Behind the sidebar overlay and every in-window page panel, such as the notes panels.
- A layer that fills the host window behind floating content.

### Use something else


## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Active state | Whether the layer listens for dismissal | No |
| Triggers | The `TranscriberOverlayDismissTrigger` values it answers | No |
| Protected frame | The frame that keeps its own clicks, by host size | No |
| Dismiss action | Called with the closing trigger | No |

- The layer fills the host window behind floating content.
- A point lies outside the floating content or inside an anchor that keeps its own click.
- The layer draws nothing. Its hit test answers only outside the protected frame and only while active.

## Variants

### Trigger

| Value | Looks like | Use it for |
|---|---|---|
| `outsideClick` | A mouse down outside the protected frame | Closing on an outside click |
| `escape` | Escape in the host window | Closing from the keyboard |

- A host passes the pointer hit test and the Escape action.
- The layer installs nothing while inactive, so a closed overlay intercepts no input.
- The layer has no size.

## States

- Active while the overlay is open and removed when it closes.

## Behaviour

### Escape

- A text field being edited inside the protected frame takes Escape first, so the innermost editor gets the key first.
- Marked-text composition also keeps Escape.

### Clicks

- A click inside the protected frame passes through to the content.
- A click outside the protected frame calls `onDismiss(.outsideClick)`.

## Keyboard and VoiceOver

### Keyboard

- Escape triggers the named action when the overlay owns the key.
- Beside the layer, `TranscriberOverlayFocusKeeper` gives the keyboard back with its caret when the overlay goes, unless something else took it.

### VoiceOver

- The layer is hidden from assistive technology.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `isActive` | `Bool` | - | Whether the part stands active. |
| `triggers` | `Set<TranscriberOverlayDismissTrigger>` | `[.outsideClick, .escape]` | The dismiss triggers the layer answers. |
| `protectedFrame` | `(CGSize) -> CGRect` | - | The frame that stays protected, by size. |
| `onDismiss` | `(TranscriberOverlayDismissTrigger) -> Void` | - | Called when the part is dismissed. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
No token roles were found in the component file.
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Insights screen: `insights-view.swift`

### Parts

- [Sidebar overlay](../../organisms/sidebar-overlay/README.md)

### Other files

- Custom panel file: `custom-panel.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Floating Menu panels, date panels and the chat window live in their own windows and dismiss themselves.
- The layer is an `NSViewRepresentable` over `OverlayDismissView`.
