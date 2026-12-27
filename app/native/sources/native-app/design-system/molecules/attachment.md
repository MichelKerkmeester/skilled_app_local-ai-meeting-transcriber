# Attachment

A compact removable context attachment. Tier 1, a single molecule. Removal semantics belong to the host.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `title` | `String` | - | The title shown. | init |
| `icon` | `TranscriberPhosphorName` | `.fileText` | The glyph the part draws. | init |
| `showsIcon` | `Bool` | `true` | False draws the title without its glyph, for a chip that names a limit in words alone. | init |
| `maximumTitleWidth` | `CGFloat` | `.infinity` | The most width the attachment title may take, in points. | init |
| `onRemove` | `() -> Void` | - | Called when the reader removes the item. | init |
<!-- component-pages:properties:end -->

**Anatomy.** An `icon` slot with a 14 point Phosphor glyph in muted ink, a one-line `title` slot in 12 point ink that ends in an ellipsis, and a `remove` slot with a 12 point x in a 24 point target, on the theme surface with a 6 point corner radius and a hairline border.

**Variants and sizes.** One size, 28 points high. `maximumTitleWidth` limits the title in a row that scrolls. The icon defaults to `fileText` and takes any Phosphor name. `showsIcon: false` draws the title without its glyph, for a chip that names a limit in words alone.

**States.** Rest, hover and pressed on the remove button, and focused with the shared focus ring. Disabled takes the tertiary ink once.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `hairline` | `1 px` | A one point rule at every zoom. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The remove button announces Remove <title> and shows the same words as its tooltip. The leading glyph is hidden.

**Usage.**

- Use `TranscriberAttachment` for a file or context chip beside the composer.
- Pass `onRemove`. The component never deletes anything itself.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/chat-popover-chrome.swift`: Chat popover chrome file, 1 mention.
- `app/native/sources/native-app/meeting-chat-view.swift`: Meeting chat screen, 2 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Attachment gallery](../../../../../assets/screenshots/components/dark/attachment.png)

Swift: `TranscriberAttachment(title:icon:showsIcon:maximumTitleWidth:onRemove:)` in `design-system/molecules/attachment.swift`.

## Source

- [`attachment.swift`](attachment.swift)
