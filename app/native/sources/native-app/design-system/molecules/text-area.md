# Text area

The well of a multi-line field and of read-only text shown in its place, such as a template's instructions in the editor and in a starter's read-only detail, and the text sent to the model. Tier 1, a view modifier. Follows Untitled UI's Textareas for the label, hint and well states.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `isFocused` | `Bool` | `false` | Whether the field holds keyboard focus. | stored property, also .transcriberTextArea(...) |
| `isInvalid` | `Bool` | `false` | Whether the field stands invalid. | stored property, also .transcriberTextArea(...) |
| `fill` | `Color` | `TranscriberTheme.backgroundRaised` | The surface inside the edge. A page form raises the well above its own colour; a surface that already draws raised passes its own fill. | stored property, also .transcriberTextArea(...) |
<!-- component-pages:properties:end -->

**Anatomy.** No content slots of its own. It wraps the content in the raised surface at `cornerMedium`, which `fill` overrides for a well on a surface that already draws raised, with the boxed `TranscriberFieldStyle` edge, the same edge as a one-line field: `borderStrong` at rest, the `destructiveText` edge when invalid and the shared focus ring, `outside`, after keyboard navigation only. The native text view stays mounted inside the well.

**Variants and sizes.** One size, filling the width its column offers. The three edge states are the rest edge, the focus ring and the invalid edge. The content decides the height, from a small preview box to a tall editor.

**States.** Rest, focused and invalid, drawn through the shared field edge and the shared focus ring. A disabled well draws no ring. A read-only starter text keeps the editor's well and type so a duplicated draft reads as the same kind of box. The writer never mutates the wrapped content.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `headline` | `fontSize 14 px, fontWeight 600` | The headline type role at 14 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `compactControlHeight` | `22 px` | The height of a compact control. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `stateOverlayPressed` | `0.11` | A neutral overlay over a filled face while pressed. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `TranscriberFormPartsMetrics.addTagSide` | `18` | The square of the button that adds a tag. |
| `TranscriberFormPartsMetrics.tagContentSpacing` | `TranscriberTheme.spacing3` | The spacing inside a tag between its glyph and label. |
| `TranscriberFormPartsMetrics.insertTagFontSize` | `TranscriberStep.text11` | The font size of an insert tag label. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The native editor owns typing, selection, undo, dictation and input method composition. The page labels the editor and its hint. A read-only text keeps its text in reading order for VoiceOver and relies on the section heading above it rather than replacing its text with a label.

**Usage.**

- Use it around a multi-line editor, its preview and read-only template copy.
- Use `transcriberField(_:value:isFocused:...)` for a one-line field.
- Use `TranscriberFormSectionHeader` for the label and help above the well.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/meeting-templates-manager-view.swift`: Meeting templates manager screen, through .transcriberTextArea(...), 1 mention.
- `app/native/sources/native-app/meeting-templates-view.swift`: Meeting templates screen, through .transcriberTextArea(...), 3 mentions.
- `app/native/sources/native-app/person-card-view.swift`: Person card screen, through .transcriberTextArea(...), 1 mention.
- Manifest note: Applied through the transcriberTextArea(isFocused:isInvalid:) view modifier.
<!-- component-pages:where-used:end -->

## Gallery

![Text area gallery](../../../../../assets/screenshots/components/dark/editor.png)

Swift: `TranscriberTextAreaChrome` applied with `.transcriberTextArea(isFocused:isInvalid:fill:)` in `form-parts.swift`.

## Source

- [`form-parts.swift`](form-parts.swift)
