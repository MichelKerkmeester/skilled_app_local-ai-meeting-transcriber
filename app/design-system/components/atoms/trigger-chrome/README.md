# Trigger chrome

The one look of a control that opens a list of choices.

![Trigger chrome gallery](trigger-chrome.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `TranscriberTriggerChrome` |
| Code | [`trigger-chrome.swift`](../../../../native/sources/native-app/design-system/atoms/trigger-chrome.swift) |
| Follows | Own design |

## When to use it

### Use it for

- Behind the label of a menu trigger, a scope chip or a sort chip.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Label | The trigger's own label | No |

## Variants

### Face

| Value | Looks like | Use it for |
|---|---|---|
| `field` | `surfacePrimary` fill, hairline edge, `cornerMedium` at 28 points | A value in a form |
| `chip` | `surfacePrimary` fill, hairline edge, `cornerSmall` at 28 points | A filter or view choice in a header |
| `bare` | No resting fill, border on hover, press, open or focus | A table row label |

- A dense panel or row passes compact `size`.

## Sizes

| Size | Face height | Bare height |
|---|---|---|
| `regular` | 28 points, the default | Label height |
| `compact` | 22 points | Label height |

- A caller `size` replaces it.
- A compact face drawn at 22 takes clicks over the 24 point floor.

## States

| State | What changes |
|---|---|
| Rest | The fill and edge of the face |
| Hover | `stateOverlayHover` covers the face. A bare face shows its border |
| Pressed | `stateOverlayPressed` covers the face |
| Focused | The shared ring marks keyboard focus and adds no fill. A bare face shows its border |
| Open | An enabled trigger reads as pressed, with the pressed wash and a `borderStrong` edge |
| Disabled | Fill and wash rest. The edge takes `listBorder` |

## Keyboard and VoiceOver

### Keyboard

- The label carries the button role.

### VoiceOver

- The label carries the spoken name.
- `transcriberTriggerIsOpen` tells a label built as a chip that its panel is open, so it need not know which panel is up.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `face` | `TranscriberTriggerFace` | - | The trigger face drawn behind the label. | stored property, also .transcriberTriggerChrome(...) |
| `isOpen` | `Bool` | - | Whether the sidebar overlay stands open. | stored property, also .transcriberTriggerChrome(...) |
| `isPressed` | `Bool` | - | Whether the key cap stands pressed. | stored property, also .transcriberTriggerChrome(...) |
| `isFocused` | `Bool?` | - | Whether the field holds keyboard focus. | stored property, also .transcriberTriggerChrome(...) |
| `size` | `TranscriberControlSize?` | - | The size step the part takes. | stored property, also .transcriberTriggerChrome(...) |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Components screen: `design-system/components-screen.swift`, through .transcriberTriggerChrome(...)
- Meeting detail screen: `meeting-detail-view.swift`, through .transcriberTriggerChrome(...)
- Meeting dropped speaker names screen: `meeting-dropped-speaker-names-view.swift`, through .transcriberTriggerChrome(...)
- Meeting participants screen: `meeting-participants-view.swift`, through .transcriberTriggerChrome(...)
- Models screen: `models-view.swift`, through .transcriberTriggerChrome(...)

### Parts

- [Meeting model control](../../organisms/meeting-model-control/README.md), through .transcriberTriggerChrome(...)
- [Menu label](../../molecules/menu-label/README.md), through .transcriberTriggerChrome(...)
- [Pull-down button](../../organisms/pull-down-button/README.md), [Menu trigger](../../organisms/menu-trigger/README.md), [Context menu](../../organisms/context-menu/README.md), [Panel button](../../organisms/panel-button/README.md), through .transcriberTriggerChrome(...)
- [Recording bar](../../organisms/recording-bar/README.md), through .transcriberTriggerChrome(...)
- [Scope chip](../../molecules/scope-chip/README.md), through .transcriberTriggerChrome(...)
- [Sort chip](../../organisms/sort-chip/README.md), through .transcriberTriggerChrome(...)

### Other files

- Meetings page controls file: `meetings-page-controls.swift`, through .transcriberTriggerChrome(...)
- Meetings today line file: `meetings-today-line.swift`, through .transcriberTriggerChrome(...)
- Meetings today overview file: `meetings-today-overview.swift`, through .transcriberTriggerChrome(...)
- Models list layout file: `models-list-layout.swift`, through .transcriberTriggerChrome(...)
<!-- component-pages:where-used:end -->

## Notes for engineers

- Put it on a button or menu trigger label after the label's own padding. Never put it twice on one control.
- `.transcriberTriggerPress()` lets a label that wears the chrome answer a press with `stateOverlayPressed`. Use it in place of `.plain`.
- A split button half reads the same press state. Its chevron shades and compresses while the pointer is down.
- The chrome owns fill, border, height and hit shape. The label keeps its own text, padding and caret.
