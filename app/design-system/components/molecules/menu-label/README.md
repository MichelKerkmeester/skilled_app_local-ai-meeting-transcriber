# Menu label

The shared menu trigger label, with an optional trailing caret.

![Menu label gallery](menu-label.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberMenuLabel` |
| Code | [`menu-label.swift`](../../../../native/sources/native-app/design-system/molecules/menu-label.swift) |
| Based on | [Untitled UI dropdowns](https://www.untitledui.com/react/components/dropdowns), with React Aria MenuTrigger |
| Made for this app | The chip or inline face of a menu trigger. |

## When to use it

### Use it for

- Every menu trigger in the main window, through `.transcriberMenuLabel`.
- A fixed title in a pull-down: [`TranscriberMenuButton`](../../organisms/pull-down-button/README.md).
- A current value on a custom trigger: [`TranscriberMenuTrigger`](../../organisms/menu-trigger/README.md).

### Use something else

- A scope or search trigger: [Scope chip](../scope-chip/README.md) or [`TranscriberPanelButton`](../../organisms/panel-button/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Content | The trigger's one line | No |
| Chevron | A down caret after the text | Yes |

- Chip text is `textPrimary` and inline text takes the button's ink.
- The caret is 8 points inline (`spacing4` after, `textTertiary`) or 12 on the chip (`spacing6` after, `textRow`).
- The chip adds `spacing10` each side in the `chip` face of `transcriberTriggerChrome`.
- The inline form keeps its height as a minimum. The chip face sets it from the size, 28 when nil.

## Variants

### Variant

| Value | Looks like | Use it for |
|---|---|---|
| `inline` | One-line label in button chrome | A pull-down or menu button title |
| `chip` | The chip face | The floating Menu panel trigger |

### Size

| Value | Looks like | Use it for |
|---|---|---|
| `compact` | 22 points high, 12 point medium | A chip in a dense panel or row |
| `regular` | 28 points high, same text as `compact` | The default |
| `large` | 36 points high, 13 point medium | The large step |

## States

| State | What changes |
|---|---|
| Hover | The chip face shows its hover fill and edge |
| Open | The chip stays filled with a `borderStrong` edge |
| Focus | The keyboard ring shows on the chip face |
| Disabled | Text and chevron turn `textTertiary`, edge `listBorder` |

- The inline form adds no state. The trigger's button style carries them.

## Behaviour

### Caret

- `showsChevron` false hides the caret for a value that opens a picker elsewhere.

## Keyboard and VoiceOver

### Keyboard

- None. The enclosing trigger owns the button role and Space, Return and Down.

### VoiceOver

- The enclosing trigger carries the label and menu hint.
- The chevron is hidden.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `variant` | `TranscriberMenuLabel.Variant` | `.inline` | The menu label form the part takes. | stored property, also .transcriberMenuLabel(...) |
| `size` | `TranscriberMenuLabel.Size?` | `nil` | Nil takes the regular height. A chip in a dense panel or row passes compact. | stored property, also .transcriberMenuLabel(...) |
| `showsChevron` | `Bool` | `true` | Whether the menu label shows its chevron. | stored property, also .transcriberMenuLabel(...) |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Parts

- [Pull-down button](../../organisms/pull-down-button/README.md), [Menu trigger](../../organisms/menu-trigger/README.md), [Context menu](../../organisms/context-menu/README.md), [Panel button](../../organisms/panel-button/README.md), through .transcriberMenuLabel(...)
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberMenuLabel` is a `ViewModifier` whose `size` is a `TranscriberControlSize`.
- Never use a native SwiftUI `Menu`.
