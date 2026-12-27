<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/molecules/model-picker-header.md -->
# Model picker header

The pinned line above the model picker results that keeps the model in use visible on every page and filter.

![Model picker header gallery](model-picker-header.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberModelPickerHeader` |
| Code | [`model-picker-header.swift`](model-picker-header.swift) |
| Follows | Pinned current-value header of a Menu panel picker |

## When to use it

### Use it for

- The `header` slot of [`TranscriberMenuTrigger`](../../organisms/menu-trigger/README.md) for the chat model picker, above the grouped model rows.
- The current model only.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Label | `metadata`, 11 points medium, in `textTertiary`, such as "Current model" | No |
| Name | `captionMedium`, 12 points medium, in `textPrimary`, one line | No |

- The label and name stand in one row with a `spacing8` gap of 8 points.
- A flexible spacer follows the name.
- The row stands 28 points high at `controlHeight` with `spacing16`, 16 points, of horizontal padding.
- The picker passes both strings, so the copy stays with the chat sections that own the picker.

## States

- Rest only. The header is static and has no hover, focus, pressed or disabled state.

## Keyboard and VoiceOver

### Keyboard

- None of its own.

### VoiceOver

- The row combines into one element that reads `<label>, <name>` above the list.
- The name never truncates the label.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `label` | `String` | - | The label the caller supplies. |
| `name` | `String` | - | The name shown. |
<!-- component-pages:properties:end -->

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

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting chat screen: `meeting-chat-view.swift`

### Other files

- Chat settings inspector file: `chat-settings-inspector.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Provider group headings use `TranscriberActionSection` titles.
- Do not add a page-local copy of the header or place a menu row inside it.
