# Floating glass button

The limited native Liquid Glass treatment for a floating navigation control on macOS 26 and later.

![Floating glass button gallery](floating-glass-button.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `TranscriberFloatingGlassButtonStyle` |
| Code | [`floating-glass-button-style.swift`](../../../../native/sources/native-app/design-system/atoms/floating-glass-button-style.swift) |
| Based on | No Untitled UI part, the macOS glass effect |
| Made for this app | Glass over a moving page on macOS 26, solid below. Falls back for Reduce Transparency. |

## When to use it

### Use it for

- The small number of floating navigation affordances that the prototype names. No screen uses it today.

### Use something else

- Every other action: [Button](../button/README.md) or [Icon button](../icon-button/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Label | The button content, with its own geometry | No |

- On macOS 26 and later it uses the system `glassEffect` with an interactive press response.
- Outside that branch it forwards to `TranscriberButtonStyle(kind: .raised)`.
- Never layer a solid bevel or a custom blur behind native glass.

## Variants

### Shape

| Value | Looks like | Use it for |
|---|---|---|
| `rounded` | A rounded glass shape | A caller-chosen rounded shape |
| `capsule` | A capsule around the label, the default | The default floating control |
| `circle` | A circle around the label | A caller-chosen circle |
| `joined` | Only the outer corners of its group are round | A button inside a joined bar |

- There is no size axis. The label owns its geometry.

## States

| State | What changes |
|---|---|
| Rest | Glass on macOS 26 and later when enabled, otherwise the solid raised button |
| Hover | The interactive glass response reacts to the pointer |
| Pressed | A `textPrimary` wash at `stateOverlayPressed` covers the glass |
| Focused | `transcriberFocusRing` draws after keyboard navigation only, so a mouse click leaves none |
| Disabled | Falls back to the solid raised button |

- Reduce Transparency and Increase Contrast also fall back.
- Reduce Motion disables the system glass reaction while the wash stays.
- Behind the glass a neutral wash answers the state as the solid styles do. Hover or selection takes `stateOverlayHover` and a press takes `stateOverlayPressed`.

## Keyboard and VoiceOver

### Keyboard

- Native `Button` semantics come from the glass branch and the fallback branch.

### VoiceOver

- The label names the action.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `shape` | `TranscriberControlShape` | `.capsule` | The shape form the button takes. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `stateOverlayPressed` | `0.11` | A neutral overlay over a filled face while pressed. |
| `stateOverlayHover` | `0.06` | Shared neutral hover and pressed feedback steps for button fills, so every kind moves by the same two amounts. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
- No caller outside its own file.
<!-- component-pages:where-used:end -->

## Notes for engineers

- The sidebar collapse button draws `SidebarRowButtonStyle`.
- Never mirror this control into every toolbar.
