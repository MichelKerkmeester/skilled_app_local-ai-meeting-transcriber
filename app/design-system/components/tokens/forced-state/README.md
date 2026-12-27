# Forced interaction state

The fixed interaction state that pictures and the debug screen request.

| Fact | Value |
|---|---|
| Layer | Tokens |
| Swift type | `TranscriberForcedInteractionState` |
| Code | [`forced-state.swift`](../../../../native/sources/native-app/design-system/tokens/forced-state.swift) |

## When to use it

- The render galleries and the debug Components screen set a fixed state that cannot hover or press a view.
- A component style reads the interaction record instead of private hover and press state.
- A real screen never sets a state. It passes a picture state that the design system alone reads.

## What it holds

### Fixed states

| Name | Use it for |
|---|---|
| `rest` | The control at rest. |
| `hover` | The control under the pointer. |
| `pressed` | The control pressed. |
| `focused` | The control with keyboard focus. |
| `disabled` | The control disabled. |
| `selected` | The control selected. |

- `nil` follows the pointer and the keyboard.

### The interaction record

| Name | Use it for |
|---|---|
| `isHovered` | The pointer is over the control. |
| `isPressed` | The pointer pressed the control. |
| `isFocused` | Focus that shows after the focus rule. |
| `isEnabled` | The control is enabled. |
| `forced` | The state a picture asks for or nil. |
| `looksEnabled` | False when disabled or drawn disabled. |
| `showsHover` | Whether the control draws its hover. |
| `showsPressed` | Whether the control draws its press. |
| `showsFocus` | Whether the control draws its focus. |
| `state` | The one button face state: hover, focus and forced selection share a face. |
| `overlayOpacity` | The strength of the neutral wash over a fill that keeps its colour. |

### Increase Contrast

| Name | Use it for |
|---|---|
| `TranscriberContrastSetting` | The macOS Increase Contrast setting the theme reads. It follows the system unless a render host forces it. |

## Rules

- A forced state only replaces an input. It never adds a look the app itself does not show.
- `transcriberCoveredByPanel` keeps the page out of the keyboard while a modal panel covers it. The scrim alone dims it while controls keep their look.
- `transcriberLooksEnabled` dims the same words and key caps a real disabled control dims.

## Change it safely

1. Change the state list or interaction rules in `forced-state.swift`.
2. Run `bash scripts/app.sh look <part>` on a part with forced states and read the sheet.
3. Run `bash scripts/app.sh check-design`.
