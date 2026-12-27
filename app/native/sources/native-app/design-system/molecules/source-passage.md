# Source passage

A passage within a source group, with the original citation number, readable metadata, a preview and the action that opens the source. Tier 1, a single molecule.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `number` | `Int` | - | The passage number shown in the plate. | init |
| `metadata` | `String` | - | The metadata words under the preview. | init |
| `preview` | `String` | - | The preview the caller supplies, when one stands. | init |
| `action` | `() -> Void` | - | Called when the action runs. | init |
<!-- component-pages:properties:end -->

**Anatomy.** A `number` slot in a monospaced 11 point plate of at least 22 points on the theme surface with a 4 point corner radius, a `metadata` slot in muted 11 point medium, a `preview` slot in 12 point ink limited to three lines, and a trailing 12 point open glyph.

**Variants and sizes.** One size. The caller supplies the original citation number, so numbering stays stable across groups.

**States.** Rest, hover and pressed from the quiet button style, whose plate reaches 8 points past the text, and focused with the shared focus ring.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** One combined button announces the number, metadata and preview with the hint Open source passage. The trailing glyph is hidden.

**Usage.**

- Use `TranscriberSourcePassage` for every passage in a chat citations group.
- Pass the action that opens the source. The component never builds a URL itself.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/meeting-chat-citation-view.swift`: Meeting chat citation screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Source passage gallery](../../../../../assets/screenshots/components/dark/source-passage.png)

Swift: `TranscriberSourcePassage(number:metadata:preview:action:)` in `design-system/molecules/source-passage.swift`.

## Source

- [`source-passage.swift`](source-passage.swift)
