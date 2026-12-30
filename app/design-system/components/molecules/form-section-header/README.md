# Form section header

The heading of a guided form section, with optional tag, caption, note, help line and trailing view.

![Form section header gallery](form-section-header.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberFormSectionHeader` |
| Code | [`form-parts.swift`](../../../../native/sources/native-app/design-system/molecules/form-parts.swift) |
| Based on | [Untitled UI's public section headers page](https://www.untitledui.com/react/components/section-headers) (public page, not in the open library) |
| Made for this app | A heading with a tag, caption and help line for settings forms. |

## When to use it

### Use it for

- A section inside a guided form, template editor or settings sheet.

### Use something else

- A list section: [List section header](../section-header/README.md).
- A detail pane heading: [Pane header](../pane-header/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Title | One line at `headline`, 14 points semibold, in `textPrimary` | No |
| Tag | A neutral badge beside the title | Yes |
| Caption | One line at `metadata`, 11 points medium, in `textTertiary` | Yes |
| Note | A plain word at `caption`, 12 points, in `textRow` | Yes |
| Trailing | A trailing view at the end of the title row | Yes |
| Help | A plain line at `caption`, 12 points, in `textRow` under the title row | Yes |

- Slots draw in order: title, tag, caption, note and trailing view.
- The title row sits at baseline alignment with `spacing8` between its slots.
- The title row and help line stack with `spacing4` between them.
- The caption truncates on one line before the trailing view. The help line wraps.

## States

- Rest only. A trailing view owns its own state.

## Keyboard and VoiceOver

### Keyboard

- No widget pattern. A trailing view keeps its own keyboard behavior.

### VoiceOver

- The title carries the header trait, so a long form can be walked heading by heading in the VoiceOver rotor.
- The tag and caption read in order after the title.
- The help line reads after the caption.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `title` | `String` | - | The title shown. |
| `tag` | `String?` | `nil` | The tag badge beside the title, when one stands. |
| `caption` | `String?` | `nil` | The caption words beside the title. |
| `help` | `String?` | `nil` | The help words the part carries, when it stands. |
| `note` | `String?` | `nil` | A plain word beside the title, such as "Optional", quieter than a badge. |
| `trailing` | `() -> Trailing` | - | The trailing control the caller supplies. |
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

- Meeting templates screen: `meeting-templates-view.swift`

### Parts

- [Stepped slider](../stepped-slider/README.md)

### Other files

- Chat settings inspector file: `chat-settings-inspector.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberFormSectionHeader` shares `form-parts.swift` with the callout and the other form parts.
- `TranscriberSteppedSlider` places this header over its track with the chosen value as its trailing label.
