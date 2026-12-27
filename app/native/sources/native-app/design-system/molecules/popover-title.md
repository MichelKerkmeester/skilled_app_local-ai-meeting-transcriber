# Popover title

The title line of a popover or panel header with an optional detail. Tier 1, a single component. Follows Untitled UI's popover header and React Aria's Popover, whose Dialog heading names it.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `title` | `String` | - | The title shown. | stored property |
| `detail` | `String?` | `nil` | The detail words under the main words. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Two slots: title in `captionMedium`, 12 point medium, in `textPrimary` and optional detail in `caption`, 12 point, in `textTertiary`. The detail takes one line and the title has no line limit, so a long title wraps.

**Variants and sizes.** No variant axis. One size from the caption roles.

**States.** Rest only. The popover or sheet owns presentation and focus.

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

**Keyboard and accessibility.** No widget pattern. The title is read first and the detail after. The title carries the header trait when it names the popover.

**Usage.**

- Use it at the top of a popover or small sheet.
- Use `TranscriberPaneHeader` for a detail pane and `PageHeader` for a page.
- Use `TranscriberMenuTrigger` for a menu panel, whose page title is built into the panel.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/meeting-templates-view.swift`: Meeting templates screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Popover title gallery](../../../../../assets/screenshots/components/dark/popover-title.png)

Swift: `TranscriberPopoverTitle(title:detail:)` in `form-parts.swift`.

## Source

- [`form-parts.swift`](form-parts.swift)
