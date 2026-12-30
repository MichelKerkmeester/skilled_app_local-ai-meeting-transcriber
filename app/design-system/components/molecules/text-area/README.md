# Text area

The well of a multi-line field and of read-only text shown in its place.

![Text area gallery](editor.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberTextAreaChrome` |
| Code | [`form-parts.swift`](../../../../native/sources/native-app/design-system/molecules/form-parts.swift) |
| Based on | [Untitled UI textareas](https://www.untitledui.com/react/components/textareas) |
| Made for this app | The well of a native editor, which keeps undo and dictation. An invalid one says why underneath. |

## When to use it

### Use it for

- A multi-line editor, its preview or read-only template copy.
- A read-only starter text. It keeps the editor's well and type so a duplicated draft reads as the same box.

### Use something else

- A one-line field: `transcriberField(_:value:isFocused:...)`.
- The label and help above the well: `TranscriberFormSectionHeader`.

## Anatomy

- The well wraps its content in `backgroundRaised` at `cornerMedium`.
- `fill` overrides the surface for a well on a surface that already draws raised.
- It draws the boxed field edge: `borderStrong` at rest and `destructiveText` when invalid.
- The native text view stays mounted inside the well.
- One size fills the width its column offers. The content decides the height, from a small preview box to a tall editor.

## States

| State | What changes |
|---|---|
| Rest | The well draws `backgroundRaised` and the `borderStrong` edge |
| Focused | The shared focus ring draws outside, after keyboard navigation |
| Invalid | The edge turns `destructiveText` and a field error stands under the well |
| Disabled | The well draws no focus ring |

## Keyboard and VoiceOver

### Keyboard

- The native editor owns typing, selection, undo, dictation and input method composition.

### VoiceOver

- The page labels the editor and its hint.
- An invalid well says why underneath, with the word Error before it.
- A read-only text reads in order and relies on the section heading above rather than a label.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `isFocused` | `Bool` | `false` | Whether the field holds keyboard focus. | stored property, also .transcriberTextArea(...) |
| `isInvalid` | `Bool` | `false` | Whether the field stands invalid. | stored property, also .transcriberTextArea(...) |
| `message` | `String?` | `nil` | What is wrong, said under an invalid well so the red edge never stands alone. | stored property, also .transcriberTextArea(...) |
| `fill` | `Color` | `TranscriberTheme.backgroundRaised` | The surface inside the edge. A page form raises the well above its own colour; a surface that already draws raised passes its own fill. | stored property, also .transcriberTextArea(...) |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 29 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `headline` | `fontSize 13 px, fontWeight 600` | The headline type role at 13 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `compactControlHeight` | `22 px` | The height of a compact control. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `stateOverlayPressed` | `0.11` | A neutral overlay over a filled face while pressed. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `cornerTag` | `6 px` | The corner of a tag and a filter chip. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `TranscriberFormPartsMetrics.tagContentSpacing` | `TranscriberTheme.spacing3` | The spacing inside a tag between its glyph and label. |
| `TranscriberFormPartsMetrics.insertTagFontSize` | `TranscriberStep.text11` | The font size of an insert tag label. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting templates manager screen: `meeting-templates-manager-view.swift`, through .transcriberTextArea(...)
- Meeting templates screen: `meeting-templates-view.swift`, through .transcriberTextArea(...)
- Person card screen: `person-card-view.swift`, through .transcriberTextArea(...)

### Other files

- Calendar screen event form file: `calendar-screen-event-form.swift`, through .transcriberTextArea(...)

### Note

- Manifest note: Applied through the transcriberTextArea(isFocused:isInvalid:) view modifier.
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberTextAreaChrome` applies through the `.transcriberTextArea(isFocused:isInvalid:fill:)` modifier.
- The writer never mutates the wrapped content.
