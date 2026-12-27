# Trigger chrome

The one look of a control that opens a list of choices: a face behind a trigger's label that owns its fill, border, height and hit shape. Tier 1, a single component.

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

**Anatomy.** One slot, the `label`, which keeps its own text, padding and caret. The `field` and `chip` faces draw a `surfacePrimary` fill with a hairline edge at the regular control height, the field at `cornerMedium` and the chip at `cornerSmall`, or at a caller `size`. The `bare` face draws no fill and shows its border only on hover, while open or on keyboard focus. The chrome reaches the hit floor where a face is drawn lower than it.

**Variants and sizes.** One axis, `face`, with `field`, `chip` and `bare`. A dense panel or row passes a compact `size` to the chrome. The bare face keeps the height of its label.

**States.** Rest, hover, pressed, focused, open and disabled through the shared interaction. An open trigger reads as pressed, so its face stays filled with the stronger `borderStrong` edge while its panel is open. Keyboard focus adds no fill: the shared ring alone says where the keyboard is.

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

**Keyboard and accessibility.** Put it on the label of a button or menu trigger, after the label's own padding, and never twice on one control. The label carries the button role and its spoken name. The `transcriberTriggerIsOpen` environment value tells a label built as a chip that its panel is open, so it need not know which panel is up.

**Usage.**

- Use it behind the label of a menu trigger, a scope chip or a sort chip.
- Use `field` for a value in a form, `chip` for a filter or view choice in a header or search row, and `bare` for a label inside a table row.
- Never put it twice on one control.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, through .transcriberTriggerChrome(...), 3 mentions.
- `app/native/sources/native-app/design-system/molecules/menu-label.swift`: Menu label (design-system/molecules/menu-label.md), through .transcriberTriggerChrome(...), 1 mention.
- `app/native/sources/native-app/design-system/molecules/scope-chip.swift`: Scope chip (design-system/molecules/scope-chip.md), through .transcriberTriggerChrome(...), 1 mention.
- `app/native/sources/native-app/design-system/organisms/item-context-menu.swift`: Pull-down button, Menu trigger, Context menu, Panel button (design-system/organisms/pull-down-button.md, design-system/organisms/menu-trigger.md, design-system/organisms/context-menu.md, design-system/organisms/panel-button.md), through .transcriberTriggerChrome(...), 3 mentions.
- `app/native/sources/native-app/design-system/organisms/meeting-model-control.swift`: Meeting model control (design-system/organisms/meeting-model-control.md), through .transcriberTriggerChrome(...), 1 mention.
- `app/native/sources/native-app/design-system/organisms/recording-bar.swift`: Recording bar (design-system/organisms/recording-bar.md), through .transcriberTriggerChrome(...), 1 mention.
- `app/native/sources/native-app/design-system/organisms/sort-chip.swift`: Sort chip (design-system/organisms/sort-chip.md), through .transcriberTriggerChrome(...), 1 mention.
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, through .transcriberTriggerChrome(...), 1 mention.
- `app/native/sources/native-app/meeting-dropped-speaker-names-view.swift`: Meeting dropped speaker names screen, through .transcriberTriggerChrome(...), 1 mention.
- `app/native/sources/native-app/meeting-participants-view.swift`: Meeting participants screen, through .transcriberTriggerChrome(...), 2 mentions.
- `app/native/sources/native-app/meetings-page-controls.swift`: Meetings page controls file, through .transcriberTriggerChrome(...), 1 mention.
- `app/native/sources/native-app/meetings-today-line.swift`: Meetings today line file, through .transcriberTriggerChrome(...), 1 mention.
- `app/native/sources/native-app/meetings-today-overview.swift`: Meetings today overview file, through .transcriberTriggerChrome(...), 2 mentions.
- `app/native/sources/native-app/models-list-layout.swift`: Models list layout file, through .transcriberTriggerChrome(...), 1 mention.
- `app/native/sources/native-app/models-view.swift`: Models screen, through .transcriberTriggerChrome(...), 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Trigger chrome gallery](../../../../../assets/screenshots/components/dark/trigger-chrome.png)

Swift: `TranscriberTriggerChrome(face:isOpen:isPressed:isFocused:size:)` applied with `.transcriberTriggerChrome(_:isOpen:isPressed:isFocused:size:)` in `trigger-chrome.swift`.

## Source

- [`trigger-chrome.swift`](trigger-chrome.swift)
