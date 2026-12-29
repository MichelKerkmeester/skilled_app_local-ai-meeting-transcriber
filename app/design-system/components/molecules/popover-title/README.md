# Popover title

The title line of a popover or panel header, with an optional detail line.

![Popover title gallery](popover-title.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberPopoverTitle` |
| Code | [`form-parts.swift`](../../../../native/sources/native-app/design-system/molecules/form-parts.swift) |
| Based on | No Untitled UI part, React Aria Dialog heading |
| Made for this app | A title with a detail line over a popover. |

## When to use it

### Use it for

- The top of a popover or small sheet.

### Use something else

- A detail pane: [`TranscriberPaneHeader`](../pane-header/README.md).
- A menu panel: [`TranscriberMenuTrigger`](../../organisms/menu-trigger/README.md), whose page title is built into the panel.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Title | `captionMedium`, 12 points medium, in `textPrimary` | No |
| Detail | `caption`, 12 points regular, in `textTertiary`, one line | Yes |

- The title has no line limit, so a long title wraps.
- The slots share one first baseline with an 8 point gap. A flexible spacer follows.
- One size comes from the caption roles.

## States

- Rest only. The popover or sheet owns presentation and focus.

## Keyboard and VoiceOver

### Keyboard

- None. The popover or sheet owns its keys.

### VoiceOver

- The title is read first and the detail after it.
- The title always carries the header trait.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `title` | `String` | - | The title shown. |
| `detail` | `String?` | `nil` | The detail words under the main words. |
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
<!-- component-pages:where-used:end -->
