# Pane divider

The lower edge of a pane that the person pulls between named stops, and the vertical edge between two panels that the person pulls freely between a least and a most width. Tier 1, a single component with a grip bar, a held line and a plate.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `stops` | `[TranscriberPaneDividerStop]` | - | The named stops the divider edge snaps to. | stored property |
| `selection` | `Int` | `0` | The stop the pane stands at now, as an index into `stops`. | stored property |
| `previewIndex` | `Int?` | `nil` | The stop a picture or a host preview holds the edge at, or nil while it stands free. | stored property |
| `coordinateSpaceName` | `String?` | `nil` | The named space the drag reads its pointer in. Nil reads the gesture translation instead. | stored property |
| `heldLineWidth` | `CGFloat?` | `nil` | How wide the held line runs from the leading edge, in points as drawn, where a host pane stands inside a wider page. Nil runs the line across the divider itself. | stored property |
| `accessibilityLabel` | `String?` | `nil` | What VoiceOver and the tooltip name the edge. Nil takes the stop it stands at. | stored property |
| `onCommit` | `(Int) -> Void` | `{ _ in }` | Runs on release and on every keyboard, VoiceOver and double click choice. | stored property |
| `onPreview` | `((Int?) -> Void)?` | `nil` | Runs while the edge is pulled with the stop it would snap to, and with nil on release. | stored property |
| `onFocusChange` | `((Bool) -> Void)?` | `nil` | Runs while the edge holds the keyboard, so a host page can leave the arrow keys to it. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** At rest a 28 point grip bar stands centred at the foot of the pane in a 9 point zone. While held a line crosses the pane, the up and down pointer stands on the line and a plate above the line inside the pane names the stop the edge will snap to. A host inside a wider page may run the held line to a width of its own. A vertical edge draws its grip bar upright at the middle of the edge in a 9 point zone, and while held a line runs along the edge with the sideways pointer on it and a plate inside the panel beside the line names the width it stands at. While a vertical edge is pulled the sideways pointer and its plate stand at the height the pointer holds the edge, inside the edge, and at its middle for a keyboard choice. A picture may name that height instead.

**Variants and sizes.** One horizontal form as wide as its host offers, with the stops a host names with their labels and offsets from the first stop. The grip zone is 9 points high. One vertical form as tall as its host offers, with the least, standard and most width a host names. The grip zone is 9 points wide. Widths are points as drawn, so a host that stores in unzoomed points converts on commit.

**States.** Rest, hover, focused and held. While held the pane already draws the stop or the width it will take, and the release writes it. A double click returns to the first stop, or to the standard width, or forgets the stored width where the host asks for it. Nothing is written before the release.

## Tokens

<!-- component-pages:tokens:start -->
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
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The edge is one adjustable element. VoiceOver reads its label and the stop or the width it stands at. The up arrow grows the pane and the down arrow shrinks it, and the steps stop at the ends. On a vertical edge the left and right arrows move the width by one step of 8 points, in the direction the panel side reads, and a named Reset width action returns to the standard. The tooltip names the double click return. The resize pointer comes from the one cursor owner the hand pointers use. An edge that leaves the page while focused reports the focus loss, so its host stops keeping the arrow keys for it.

**Usage.**

- Use the horizontal form under a pane whose height stands at named stops.
- Report the preview stop or width while held and commit only on release.
- Lay a named coordinate space over the pane so the horizontal drag tracks the pointer while the pane changes height.
- Read the pointer in global space on a vertical edge, and compare a release with the width the pull found, so a previewed value and a moving edge cannot lose it.
- Raise the column that carries the edge over the next column, so the half of its zone over that column stays grabbable.
- Leave the side arrows to a focused edge on a page with a key monitor, through its focus report.
- Use the vertical form on the edge of a panel whose width the host fits into its page, and name the panel in its label.
- Store a committed width in unzoomed points through `TranscriberPanelWidthStore`, the one observable owner that reads each stored number once and keeps it in memory, so a write moves every reader at once, a drag step writes nothing, and the width keeps its share at another zoom.
- On the Templates page the block list stands between 160 and 280 points at its fluid standard, the editor keeps at least 360 points, and the example stands between 240 and 560 points at its fluid standard. A pull moves the panel beside the edge and the editor only, stops where the editor keeps 360 points, and names both widths beside the pointer while held. A double click forgets the chosen width. The plate stands at the height the pointer holds the edge there. Each boundary keeps its hairline inside the width the fit names, under the held line.
- On the Meetings page the Desk list stands between 240 and 560 points at its fluid standard and the reading area keeps at least 400 points. Timeline and Folders share one preview between 240 and 560 points at the same standard, and the Folders list keeps 400 points and the room its shown columns need. A pull previews the two panels beside the edge and stops where the main part keeps its least width, so a chosen width waits where the page has no room and each pane folds at the width it folds at without a chosen width. A double click forgets the chosen width. A picture holds an edge through the render state of the page and reads no stored width.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 1 mention.
- `app/native/sources/native-app/meetings-today-overview.swift`: Meetings today overview file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Pane divider gallery](../../../../../assets/screenshots/components/dark/pane-divider.png)

Swift: `TranscriberPaneDivider(stops:selection:previewIndex:coordinateSpaceName:heldLineWidth:accessibilityLabel:onCommit:onPreview:onFocusChange:)` and `TranscriberPanelWidthDivider(value:minimum:maximum:standard:side:label:growingCount:previewValue:heldLabel:previewHeldY:onPreview:onCommit:onReset:onFocusChange:)` in `pane-divider.swift`.

## Source

- [`pane-divider.swift`](pane-divider.swift)
