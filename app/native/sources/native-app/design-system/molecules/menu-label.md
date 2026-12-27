# Menu label

The shared inline label of a menu trigger, with an optional trailing chevron. Tier 1, a modifier. Follows Untitled UI's Dropdown trigger and React Aria's MenuTrigger label treatment.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `variant` | `TranscriberMenuLabel.Variant` | `.inline` | The menu label form the part takes. | stored property, also .transcriberMenuLabel(...) |
| `size` | `TranscriberMenuLabel.Size?` | `nil` | Nil takes the regular height. A chip in a dense panel or row passes compact. | stored property, also .transcriberMenuLabel(...) |
| `showsChevron` | `Bool` | `true` | Whether the menu label shows its chevron. | stored property, also .transcriberMenuLabel(...) |
<!-- component-pages:properties:end -->

**Anatomy.** One content slot, the trigger text, followed by an optional caret glyph. The modifier sets a one-line medium label of 12 points, 13 at large. The inline variant keeps a minimum height of 22 points at `compact`, 28 at `regular` and 36 at `large`. With no size passed the inline variant takes the regular 28. The chip variant adds 10 points of side padding, a white value, a 12 point caret 6 points after it and the `chip` face of `transcriberTriggerChrome`, which keeps the same height per size and takes 28 from the chip face minimum height when no size is passed.

**Variants and sizes.** Two axes: `variant` (`chip`, `inline`) and `size` (`compact`, `regular`, `large`). `size` takes a `TranscriberControlSize` with 12, 12 and 13 point text. `showsChevron` hides the caret for a value that opens a picker elsewhere.

**States.** The inline variant adds no state of its own, the trigger's button style carries them. The chip variant takes hover, open, focus and disabled ink from the chip face.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** No widget pattern. The enclosing trigger owns the button role, the accessibility label, the hint that it opens a menu and the Space, Return and Down keys. The chevron is hidden from VoiceOver.

**Usage.**

- Use `.transcriberMenuLabel` on every menu trigger label in the main window instead of styling the text and caret per site.
- Use `TranscriberMenuButton` when the label is the fixed text title and `TranscriberMenuTrigger` when the label shows a current value.
- No native SwiftUI `Menu` is used for a dropdown.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/organisms/item-context-menu.swift`: Pull-down button, Menu trigger, Context menu, Panel button (design-system/organisms/pull-down-button.md, design-system/organisms/menu-trigger.md, design-system/organisms/context-menu.md, design-system/organisms/panel-button.md), through .transcriberMenuLabel(...), 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Menu label gallery](../../../../../assets/screenshots/components/dark/menu-label.png)

Swift: `TranscriberMenuLabel(variant:size:showsChevron:)` and `.transcriberMenuLabel(...)` in `design-system/molecules/menu-label.swift`.

## Source

- [`menu-label.swift`](menu-label.swift)
