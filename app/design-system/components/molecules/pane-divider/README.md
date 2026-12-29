# Pane divider

The lower edge of a pane and the vertical edge between two panels, each pulled to named stops or limits.

![Pane divider gallery](pane-divider.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberPaneDivider` |
| Code | [`pane-divider.swift`](../../../../native/sources/native-app/design-system/molecules/pane-divider.swift) |
| Based on | No Untitled UI part, the Mac split view |
| Made for this app | Drag, arrows and double click to size a pane. No page uses it (lane ds list). |

## When to use it

### Use it for

- The horizontal form under a pane whose height stands at named stops.
- The vertical form on a panel edge whose width the host fits into its page, with the panel named in the label.

### Use something else

- A static hairline between areas that does not resize: [Divider](../../atoms/divider/README.md).

## Anatomy

### Horizontal form

| Slot | Holds | Optional |
|---|---|---|
| Grip zone | A 9 point high zone at the pane foot | No |
| Grip bar | A 28 by 3 point capsule, 2 points above the foot | No |
| Held line | A 2 point `textPrimary` line across the pane | While held |
| Plate | A `metadata` label above the line naming the nearest stop | While held |
| Pointer | A 20 point `caretUpDown` on the held line | While held |

- Stops carry a label and an offset from the first stop, from the largest pane to the smallest. The first stop wins a tie.
- The plate stands 8 points above the foot in `metadata` on `backgroundRaised` at `cornerSmall`.

### Vertical form

| Slot | Holds | Optional |
|---|---|---|
| Grip zone | A 9 point wide zone at the middle of the edge | No |
| Grip bar | A 3 by 28 point capsule at the middle of the edge | No |
| Held line | A 2 point `textPrimary` line along the edge | While held |
| Plate | A `metadata` label inside the panel beside the line | While held |
| Pointer | A 20 point `caretUpDown`, turned 90 degrees | While held |

- The pointer and plate stand at the pointer's height inside the edge. A keyboard choice stands them at the middle and `previewHeldY` names that height for a picture.
- The plate stands 12 points from the line and reads `heldLabel` or the width in points.
- The form takes `value`, `minimum`, `maximum`, `standard`, `side` and `growingCount`. `side` is `leading` or `trailing`.
- The horizontal form is as wide as its host and the vertical as tall as its host. Widths are drawn points, so a host storing unzoomed points converts on commit.

## States

| State | What changes |
|---|---|
| Rest | The grip bar shows in `borderStrong` |
| Hover | The grip bar turns `textPrimary` |
| Focused | The grip bar turns `textPrimary` |
| Held | A line, pointer and plate draw. The pane already draws the stop or width it will take |

- A double click returns a horizontal edge to the first stop or a vertical edge to the standard width. Where the host asks, as Templates and Meetings do, it forgets the stored width instead.

## Behaviour

### Pull and preview

- Report the stop or width while held and commit only on release.
- Lay a named coordinate space over the pane so the horizontal drag tracks the pointer while the pane changes height.
- Read the pointer in global space on a vertical edge. Compare the release with the width the pull found.
- Raise the edge column over the next column so the half of its zone there stays grabbable.
- Leave side arrows to a focused edge through its focus report.

### Panel width store

- Store a committed width in unzoomed points through `TranscriberPanelWidthStore`, the one observable owner.
- It reads each stored number once and keeps it in memory, so a write moves every reader at once. A drag step writes nothing and the width keeps its share at another zoom.

### Templates page

- The block list stands between 160 and 280 points at its fluid standard.
- The editor keeps at least 360 points. The example stands between 240 and 560 points at its fluid standard.
- A pull moves the panel beside the edge and the editor only, stopping where the editor keeps 360 points. It names both widths beside the pointer while held.
- The plate stands at the pointer's height and each boundary keeps its hairline inside the width the fit names.

### Meetings page

- The Desk list stands between 240 and 560 points at its fluid standard. The reading area keeps at least 400 points.
- Timeline and Folders share one preview between 240 and 560 points at the same standard. The Folders list keeps 400 points and the room its shown columns need.
- A pull previews the two panels beside the edge and stops where the main part keeps its least width.
- A chosen width waits where the page has no room. Each pane folds at the width it folds at without a chosen width.
- A picture holds an edge through the render state and reads no stored width.

## Keyboard and VoiceOver

### Keyboard

- Up grows the horizontal pane and Down shrinks it. The steps stop at the ends.
- On a vertical edge Left and Right move the width by one 8 point step in the side direction. A key step that changes nothing is ignored.
- The tooltip names the double click return: the first stop horizontally and the standard width vertically.
- An edge that leaves the page while focused reports the focus loss through `onFocusChange`.
- The resize pointer comes from the one cursor owner the hand pointers use.
- It takes the keyboard only from a person, by Tab or by pressing the edge. A window that opens or a view that leaves never gives it the keyboard.

### VoiceOver

- The edge is one adjustable element that reads its label and its stop or width.
- The horizontal edge names its stop, with "Resize pane" as default label.
- The vertical edge reads its width in points such as "320 points". Its "Reset width" action returns to the standard width.
- The pointer and plate are hidden from VoiceOver.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `stops` | `[TranscriberPaneDividerStop]` | - | The named stops the divider edge snaps to. |
| `selection` | `Int` | `0` | The stop the pane stands at now, as an index into `stops`. |
| `previewIndex` | `Int?` | `nil` | The stop a picture or a host preview holds the edge at, or nil while it stands free. |
| `coordinateSpaceName` | `String?` | `nil` | The named space the drag reads its pointer in. Nil reads the gesture translation instead. |
| `heldLineWidth` | `CGFloat?` | `nil` | How wide the held line runs from the leading edge, in points as drawn, where a host pane stands inside a wider page. Nil runs the line across the divider itself. |
| `accessibilityLabel` | `String?` | `nil` | What VoiceOver and the tooltip name the edge. Nil takes the stop it stands at. |
| `onCommit` | `(Int) -> Void` | `{ _ in }` | Runs on release and on every keyboard, VoiceOver and double click choice. |
| `onPreview` | `((Int?) -> Void)?` | `nil` | Runs while the edge is pulled with the stop it would snap to, and with nil on release. |
| `onFocusChange` | `((Bool) -> Void)?` | `nil` | Runs while the edge holds the keyboard, so a host page can leave the arrow keys to it. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 22 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `TranscriberPaneDividerMetrics.edgeHeight` | `9` | The height of the grip zone under a pane in unzoomed points. |
| `TranscriberPaneDividerMetrics.heldLineHeight` | `2` | The line a held edge draws across the pane. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `TranscriberPaneDividerMetrics.gripWidth` | `28` | The grip bar a resting edge draws. |
| `TranscriberPaneDividerMetrics.gripHeight` | `3` | The height of the horizontal pane divider grip. |
| `TranscriberPaneDividerMetrics.gripBottomInset` | `TranscriberStep.space2` | The bottom inset of the pane divider grip. |
| `glyphLarge` | `20 px` | A glyph in headers and sheet titles. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `TranscriberPaneDividerMetrics.heldPlateBottomInset` | `TranscriberStep.space8` | How far the plate that names the stop stands above the foot of the zone. |
| `TranscriberPaneDividerMetrics.heldMarkHalfHeight` | `12` | Half the height of the mark a held edge carries, in unzoomed points, so the mark stays inside the edge at either end. |
| `TranscriberPaneDividerMetrics.verticalEdgeWidth` | `9` | The width of the grab zone of a vertical edge, in unzoomed points. |
| `TranscriberPaneDividerMetrics.verticalGripWidth` | `3` | The grip bar a resting vertical edge draws, in unzoomed points. |
| `TranscriberPaneDividerMetrics.verticalGripHeight` | `28` | The height of the vertical pane divider grip. |
| `TranscriberPaneDividerMetrics.verticalPlateInset` | `TranscriberStep.space12` | How far the plate that names a pulled width stands from the held line, in unzoomed points. |
| `TranscriberPaneDividerMetrics.keyboardStep` | `8` | One arrow step of a vertical edge, in unzoomed points. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Components screen: `design-system/components-screen.swift`
<!-- component-pages:where-used:end -->
