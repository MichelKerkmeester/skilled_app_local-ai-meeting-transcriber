# Drag plate

The held thing under the pointer while a meeting or folder is dragged.

![Drag plate gallery](drag-plate.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberDragPlate` |
| Code | [`drag-feedback.swift`](../../../../native/sources/native-app/design-system/molecules/drag-feedback.swift) |
| Based on | No Untitled UI part, React Aria useDrag preview |
| Made for this app | A small raised copy of what is held. |

## When to use it

### Use it for

- The pointer's copy of a dragged meeting or folder.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Glyph | The waveform of a meeting or the folder glyph at `glyphSmall`, 14 points, in `textTertiary` | No |
| Title | The name at `calloutSemibold`, 13 points semibold, in `textPrimary`, on one line with a tail ellipsis | No |
| Detail | The drop words under the name at `caption`, 12 points, in `textRow`, on one line | Yes |

- The plate is `backgroundRaised` with a 1 point `borderStrong` edge at `cornerMedium`, 8 points.
- Padding is 12 points at the sides and 6 points above and below.
- The glyph and text sit `spacing8` apart. The title and detail stack with `spacing2`.
- The plate is at most 320 points wide and sizes to its content.
- The glyph is hidden from VoiceOver.

## States

- There is no state in the component. The drag layer shows the plate only while a drag runs.

## Behaviour

### Detail words

- With a `detail` the plate says what a drop would do over a row that has no cells for the words.
- Those rows are a sidebar folder and the free room of an empty folder.
- The plate is never wider than 320. A detail too long for one line wraps to a second, and the tooltip holds the whole words.

## Keyboard and VoiceOver

### Keyboard

- None. The plate is static content.

### VoiceOver

- The app speaks each new target.
- Moving without a pointer stays in the menus.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `title` | `String` | - | The title shown. |
| `glyph` | `TranscriberPhosphorName` | - | The glyph the part draws. |
| `detail` | `String?` | `nil` | The drop words under the dragged name. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 18 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `calloutSemibold` | `fontSize 13 px, fontWeight 600` | The calloutSemibold type role at 13 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `cornerSelection` | `8 px` | The corner of a selection plate in a list row. |
| `accentSubtle` | `#E6E6E6 at 0.15` | An accent tint at rest behind controls and selection. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `focusRingWidth` | `2 px` | The width of the shared keyboard focus ring. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Components screen: `design-system/components-screen.swift`

### Other files

- Folder drag views file: `folder-drag-views.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberDragPlate` and [Drop outline](../drop-outline/README.md) share `drag-feedback.swift`.
