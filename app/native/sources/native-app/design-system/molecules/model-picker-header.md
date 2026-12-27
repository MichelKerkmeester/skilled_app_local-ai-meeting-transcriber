# Model picker header

The pinned line above the model picker results: the model the surface uses now stays visible whichever page or filter the results show. Tier 1, a single static component. It follows the pinned current-value header of a Menu panel picker.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `label` | `String` | - | The label the caller supplies. | stored property |
| `name` | `String` | - | The name shown. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots in drawing order: the `label` in the metadata ink, such as `Current model`, and the model `name` in `captionMedium` `textPrimary` on one line, with a flexible spacer after it. The row is 28 points high with 16 points of horizontal padding. VoiceOver reads it as one combined element named `<label>, <name>`.

**Variants and sizes.** No variant axis. One size and one row height from `rem(28)`. The component receives both strings from the picker that hosts it, so the copy stays with the chat sections that own the picker.

**States.** Rest only. The header is static and has no hover, focus, pressed or disabled state.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `controlHeight` | `28 px` | The height of a regular control. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** No key of its own. The row combines its children so VoiceOver reads the label and model name in one stop above the list, and the name never truncates the label.

**Usage.**

- Use it in the `header` slot of `TranscriberMenuTrigger` for the chat model picker, above the grouped model rows.
- Use `TranscriberActionSection` titles for provider group headings and keep this header for the current model only.
- Do not add a page-local copy of the pinned header, and do not place a menu row in it.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/chat-settings-inspector.swift`: Chat settings inspector file, 1 mention.
- `app/native/sources/native-app/meeting-chat-view.swift`: Meeting chat screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Model picker header gallery](../../../../../assets/screenshots/components/dark/model-picker-header.png)

Swift: `TranscriberModelPickerHeader(label:name:)` in `design-system/molecules/model-picker-header.swift`.

## Source

- [`model-picker-header.swift`](model-picker-header.swift)
