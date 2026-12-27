# Attachment preview

A host-supplied, transient file preview. Tier 1, a single molecule. The component never reads files.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `title` | `String` | - | The title shown. | init |
| `detail` | `String` | - | The detail words under the main words. | init |
| `icon` | `TranscriberPhosphorName` | `.fileText` | The glyph the part draws. | init |
| `preview` | `Image?` | `nil` | The preview the caller supplies, when one stands. | init |
| `showsPreview` | `Bool` | `true` | Whether the preview area stands drawn. | init |
| `onRemove` | `(() -> Void)?` | `nil` | Called when the reader removes the item. | init |
<!-- component-pages:properties:end -->

**Anatomy.** A `preview` slot 160 by 96 points on the theme surface with a 6 point corner radius, a `title` slot in 13 point ink limited to two lines, a `detail` slot in muted 12 point ink limited to one line, and an optional `remove` slot with a 24 point x button, all on a card with an 8 point corner radius. The card is 176 points wide overall, with a 160 point content frame and 8 points of padding on each side.

**Variants and sizes.** One size, 176 points wide overall, with a 160 point content frame and 8 points of padding on each side. `showsPreview` false hides the preview area, and `preview` takes a host-drawn image, falling back to the icon glyph at 32 points.

**States.** Rest, hover and pressed on the remove button when present, and focused with the shared focus ring.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The preview area is hidden from VoiceOver. The remove button announces Remove <title> and shows the same words as its tooltip.

**Usage.**

- Use `TranscriberAttachmentPreview` for a transient preview above the composer.
- Supply the image and the removal action. The component never touches the file system.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/meeting-chat-attachment-preview.swift`: Meeting chat attachment preview file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Attachment preview gallery](../../../../../assets/screenshots/components/dark/attachment-preview.png)

Swift: `TranscriberAttachmentPreview(title:detail:icon:preview:showsPreview:onRemove:)` in `design-system/molecules/attachment-preview.swift`.

## Source

- [`attachment-preview.swift`](attachment-preview.swift)
