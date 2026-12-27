# Drag plate

The held thing under the pointer while a meeting or folder is dragged. Tier 1, a single component. Follows the drag preview of [React Aria's useDrag](https://react-spectrum.adobe.com/react-aria/useDrag.html): a small raised copy of what is held.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `title` | `String` | - | The title shown. | stored property |
| `glyph` | `TranscriberPhosphorName` | - | The glyph the part draws. | stored property |
| `detail` | `String?` | `nil` | The drop words under the dragged name. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots in drawing order: `glyph`, the waveform of a meeting or the folder, at `glyphSmall` in `textSecondary`, then `name` in the semibold callout face in `textPrimary`, then the optional `detail` under it in the caption face in `textSecondary`. The plate is `backgroundRaised` with a 1 point `borderStrong` edge and the medium corner.

**Variants and sizes.** One size, at most 320 points wide. A longer name ends in dots. There is no variant axis.

**States.** It shows only while a drag runs. With a `detail` it says what a drop would do, over a row that has no cells for the words: a sidebar folder and the free room of an empty folder.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `calloutSemibold` | `fontSize 13 px, fontWeight 600` | The calloutSemibold type role at 13 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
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
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** None, static content. The app speaks each new target, and moving without a pointer stays in the menus.

**Usage.**

- Use it for the pointer's copy of a dragged meeting or folder.
- Do not use it for a tooltip. The sidebar name tip has its own plate.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 2 mentions.
- `app/native/sources/native-app/folder-drag-views.swift`: Folder drag views file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Drag plate gallery](../../../../../assets/screenshots/components/dark/drag-plate.png)

Swift: `TranscriberDragPlate(title:glyph:detail:)` in `drag-feedback.swift`.

## Source

- [`drag-feedback.swift`](drag-feedback.swift)
