# Attachment preview

A host-supplied transient file preview that never reads files.

![Attachment preview gallery](attachment-preview.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberAttachmentPreview` |
| Code | [`attachment-preview.swift`](../../../../native/sources/native-app/design-system/molecules/attachment-preview.swift) |
| Based on | [Untitled UI file uploaders](https://www.untitledui.com/react/components/file-uploaders) |
| Made for this app | A larger preview of an attached file. |

## When to use it

### Use it for

- A transient preview above the composer.

### Use something else

- A compact file chip beside the composer: [Attachment](../attachment/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Preview | A host image or an icon glyph in a 160 by 96 point frame | Yes |
| Title | Up to two lines at `callout`, 13 points | No |
| Detail | One line at `caption`, 12 points, in muted ink | No |
| Remove | An 11 point x in a 24 point target | Yes |

- The card is 176 points wide overall, with a 160 point content frame and 8 points of padding on each side.
- The preview sits on the theme surface at `cornerSmall`, 6 points. It clips its image to that corner.
- The card sits on the theme surface at `cornerMedium`, 8 points, with a `hairline` border.
- The preview and the text row stack with `spacing6` between them.
- The title and detail stack with `spacing2` between them. The remove button centres on that two line block with `spacing4` beside it.

## Variants

### Preview

| Value | Looks like | Use it for |
|---|---|---|
| `preview` supplied | The host image scaled to fit | A real file preview |
| `preview` nil | The `icon` glyph at `glyphDisplay`, 32 points, in muted ink | A placeholder preview |
| `showsPreview: false` | No preview area, title and detail only | A compact preview card |

## States

| State | What changes |
|---|---|
| Rest | The card and text hold their resting look |
| Hover | The remove button takes the shared hover treatment |
| Pressed | The remove button takes the shared pressed treatment |
| Focused | The remove button draws the shared focus ring |

- Rest only without `onRemove`.

## Behaviour

### Removal

- The host supplies the image and the removal action. The component never touches the file system.

## Keyboard and VoiceOver

### Keyboard

- The remove button takes focus when `onRemove` is set.

### VoiceOver

- The preview area is hidden from VoiceOver.
- The remove button announces `Remove <title>` and shows the same words as its tooltip.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `title` | `String` | - | The title shown. |
| `detail` | `String` | - | The detail words under the main words. |
| `icon` | `TranscriberPhosphorName` | `.fileText` | The glyph the part draws. |
| `preview` | `Image?` | `nil` | The preview the caller supplies, when one stands. |
| `showsPreview` | `Bool` | `true` | Whether the preview area stands drawn. |
| `onRemove` | `(() -> Void)?` | `nil` | Called when the reader removes the item. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Other files

- Meeting chat attachment preview file: `meeting-chat-attachment-preview.swift`
<!-- component-pages:where-used:end -->
