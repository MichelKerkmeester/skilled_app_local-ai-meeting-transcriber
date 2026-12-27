# Callout

An informational or suggestion callout inside a guided form, with optional actions. Tier 1, a single component. Follows Untitled UI's Alert boxes.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `message` | `Text` | - | The message words shown. | init |
| `tone` | `TranscriberCallout.Tone` | `.info` | The tone the part takes. | init |
| `actions` | `() -> Actions` | - | The actions the part offers. | init |
<!-- component-pages:properties:end -->

**Anatomy.** Three slots: a leading info or suggestion glyph at `glyphSmall` in `textSecondary`, the message text in `caption` `textSecondary` with an optional lead line in semibold `textPrimary`, and optional actions under the message. Both tones draw the `backgroundRaised` surface with a 1 point `surfaceBorder` hairline at `cornerMedium`. The suggestion tone carries a lightbulb glyph instead of the info glyph.

**Variants and sizes.** One axis, `tone`, with `info` and `suggestion`. The message takes plain text or an attributed lead line. Actions are any trailing view. One size from the body and callout roles.

**States.** Rest only. Buttons inside draw their own states.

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

**Keyboard and accessibility.** No widget pattern. The message is read as static text in place and is never posted as an announcement, and actions read as buttons. The leading glyph is hidden. Meaning is carried by the words, not the tint.

**Usage.**

- Use it for guidance inside a form or editor.
- Use `TranscriberNotice` for a page-level status, warning or progress notice.
- Use a `TranscriberFormSectionHeader` help line for one sentence tied to a field.
- Use `NSAlert` or a sheet for a confirmation that needs an explicit choice.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/chat-settings-inspector.swift`: Chat settings inspector file, 1 mention.
- `app/native/sources/native-app/meeting-templates-view.swift`: Meeting templates screen, 2 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Callout gallery](../../../../../assets/screenshots/components/dark/callout.png)

Swift: `TranscriberCallout(_:tone:actions:)` in `form-parts.swift`.

## Source

- [`form-parts.swift`](form-parts.swift)
