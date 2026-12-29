# Attachment

A compact removable context attachment, with removal semantics owned by the host.

![Attachment gallery](attachment.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberAttachment` |
| Code | [`attachment.swift`](../../../../native/sources/native-app/design-system/molecules/attachment.swift) |
| Based on | [Untitled UI file uploaders](https://www.untitledui.com/react/components/file-uploaders) |
| Made for this app | A small chip for a file in the composer. |

## When to use it

### Use it for

- A file or context chip beside the composer.
- A chip that names a limit in words alone, with `showsIcon: false`.

### Use something else

- A transient preview above the composer: [Attachment preview](../attachment-preview/README.md).
- A small status or source label: [Badge](../../atoms/badge/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Icon | A Phosphor glyph at `glyphSmall`, 14 points | Yes |
| Title | One line at `caption`, 12 points | No |
| Remove | A 12 point x in a 24 point target | No |

- The chip sits on the theme surface at `cornerSmall`, 6 points, with a `hairline` border.
- The parts sit in a row with `spacing6` between them.
- Padding is 8 points at the leading side, 2 points at the trailing side and 2 points above and below.
- The title never runs past the width it is offered.
- The chip is 28 points high.

## Variants

### Glyph

| Value | Looks like | Use it for |
|---|---|---|
| `showsIcon: true` | The leading glyph and the title | A file or context chip |
| `showsIcon: false` | The title alone | A chip that names a limit in words |

## States

| State | What changes |
|---|---|
| Rest | The chip and its glyph use their resting ink |
| Hover | The remove button takes the shared hover treatment |
| Pressed | The remove button takes the shared pressed treatment |
| Focused | The remove button draws the shared focus ring |
| Disabled | The chip and glyph take `textTertiary` once |

## Behaviour

### Long titles

- `maximumTitleWidth` caps the title in a row that scrolls.
- An ellipsis marks a title cut at its end.

### Removal

- The component never deletes anything itself.

## Keyboard and VoiceOver

### Keyboard

- The remove button takes focus.

### VoiceOver

- The remove button announces `Remove <title>` and shows the same words as its tooltip.
- The leading glyph is hidden.
- The title reads as text.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `title` | `String` | - | The title shown. |
| `icon` | `TranscriberPhosphorName` | `.fileText` | The glyph the part draws. |
| `showsIcon` | `Bool` | `true` | False draws the title without its glyph, for a chip that names a limit in words alone. |
| `maximumTitleWidth` | `CGFloat` | `.infinity` | The most width the attachment title may take, in points. |
| `onRemove` | `() -> Void` | - | Called when the reader removes the item. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `hairline` | `1 px` | A one point rule at every zoom. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting chat screen: `meeting-chat-view.swift`

### Other files

- Chat popover chrome file: `chat-popover-chrome.swift`
<!-- component-pages:where-used:end -->
