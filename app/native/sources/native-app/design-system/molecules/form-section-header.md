# Form section header

The heading of a guided form section with an optional tag, caption, note, help line and trailing view. Tier 1, a single component. Follows Untitled UI's form section headers.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `title` | `String` | - | The title shown. | init |
| `tag` | `String?` | `nil` | The tag badge beside the title, when one stands. | init |
| `caption` | `String?` | `nil` | The caption words beside the title. | init |
| `help` | `String?` | `nil` | The help words the part carries, when it stands. | init |
| `note` | `String?` | `nil` | A plain word beside the title, such as "Optional", quieter than a badge. | init |
| `trailing` | `() -> Trailing` | - | The trailing control the caller supplies. | init |
<!-- component-pages:properties:end -->

**Anatomy.** Slots in drawing order: title, optional neutral tag badge, caption line, optional note and trailing view in the title row, with the help line under it. The title uses the headline role, the caption uses the metadata role (11 point medium) in `textTertiary` ink and truncates on one line before the trailing view, the note sits beside the title in the caption role in secondary ink and the help line is plain caption text in `textSecondary`.

**Variants and sizes.** No variant axis. Every slot except the title is optional. One size from the type ramp.

**States.** Rest only. A trailing view owns its own state.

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

**Keyboard and accessibility.** No widget pattern. The title carries the header trait, so it stands in the VoiceOver rotor and the form can be walked heading by heading. The tag and caption read in order after the title, and the help text is read after the caption.

**Usage.**

- Use it for a section inside a guided form, template editor or settings sheet.
- Use `TranscriberListSectionHeader` in a list and `TranscriberPaneHeader` in a detail pane.
- `TranscriberSteppedSlider` places this header over its track with the chosen value as its trailing label.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/chat-settings-inspector.swift`: Chat settings inspector file, 5 mentions.
- `app/native/sources/native-app/design-system/molecules/stepped-slider.swift`: Stepped slider (design-system/molecules/stepped-slider.md), 1 mention.
- `app/native/sources/native-app/meeting-templates-view.swift`: Meeting templates screen, 5 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Form section header gallery](../../../../../assets/screenshots/components/dark/form-section-header.png)

Swift: `TranscriberFormSectionHeader(_:tag:caption:help:note:trailing:)` in `form-parts.swift`.

## Source

- [`form-parts.swift`](form-parts.swift)
