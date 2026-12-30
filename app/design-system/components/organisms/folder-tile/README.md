# Folder tile

The timeline tile of a folder, at three tiers with rest, hover and selected states.

![Folder tile gallery](folder-tile.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `FolderTile` |
| Code | [`meetings-folder-browser.swift`](../../../../native/sources/native-app/design-system/organisms/meetings-folder-browser.swift) |
| Based on | No Untitled UI part |
| Made for this app | A folder as a tile with a dashed edge when empty. |

## When to use it

### Use it for

- Above the folder name in a folder summary.

### Use something else

- A content card: [Card](../card/README.md).
- The meeting rows inside a folder: [List row](../../molecules/list-row/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Plate | The rounded plate at the tier's radius | No |
| Timeline | The axis and one bar per meeting in the eight week window | Yes |
| Date | The newest date at the top left | Yes |
| Length | The newest length at the top right | Yes |
| Month marks | Two month names under the axis | Yes |

- The timeline canvas draws a white axis at `opacitySubtle` across the lower half.
- One rounded bar per meeting sits at its date in the eight week window.
- A bar's height is the meeting's length capped at one hour.
- Bars draw in `textPrimary` at `opacityMedium`, with the newest bar in `accent`.
- Each month mark is centred under the part of its month the window shows and held inside the padding.
- The newest date prints from medium up, so its tint is never the only sign of meaning.

## Variants

### Tier

| Value | Picked when | Drawn as |
|---|---|---|
| `small` | Unzoomed width under 64 points | 48 points wide with `cornerSmall`, 5 point padding, 1.2 point bars and no text |
| `medium` | Unzoomed width 64 to 119 points | 96 points wide with `cornerMedium`, 9 point padding, 1.6 point bars and the newest date |
| `large` | Unzoomed width 120 points and up | 144 points wide with `cornerLarge`, 12 point padding, 2 point bars, date, length and month marks |

- The tile stands 0.78 as high as it is wide.

## States

| State | What changes |
|---|---|
| Rest | `backgroundRaised` fill with a subtle white hairline |
| Hover | `backgroundHover` fill with `surfaceBorder` |
| Selected | `surfaceSelected` fill with the `borderStrong` edge |
| Empty | An unfilled dashed plate with no text on the tile at any tier |
| Unfiled | A filled plate with a dashed edge |

- An empty tile keeps the dashed edge, `borderStrong` when selected.
- The summary pane's subtitle says `Empty` for an empty folder.

## Keyboard and VoiceOver

### Keyboard

- None. The tile takes no focus.

### VoiceOver

- The tile is hidden from VoiceOver.
- The summary pane states the count and date from its own text.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `summary` | `FolderSummary` | - | The summary the part draws. |
| `width` | `CGFloat` | - | The tile's width at 100 percent zoom: 48, 96 or 144. The tier is read from this. |
| `state` | `TranscriberTileState` | `.rest` | The state the part draws. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 50 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `opacitySubtle` | `0.1` | A subtle plain opacity step. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `cornerLarge` | `16 px` | The corner of a card. |
| `FolderBrowserViewMetrics.tilePadSmall` | `rem(5)` | The padding inside a small folder tile. |
| `FolderBrowserViewMetrics.tilePadMedium` | `rem(9)` | The padding inside a medium folder tile. |
| `FolderBrowserViewMetrics.tilePadLarge` | `rem(12)` | The padding inside a large folder tile. |
| `FolderBrowserViewMetrics.tileBarSmall` | `rem(1.2)` | The bar width of a small folder tile timeline bar. |
| `FolderBrowserViewMetrics.tileBarMedium` | `rem(1.6)` | The bar width of a medium folder tile timeline bar. |
| `FolderBrowserViewMetrics.tileBarLarge` | `rem(2)` | The bar width of a large folder tile timeline bar. |
| `FolderBrowserViewMetrics.tileMonthBand` | `rem(12)` | The band under the timeline of a large tile that holds the month names. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `FolderBrowserViewMetrics.tileDash` | `rem(4)` | The dash length of an empty or Unfiled tile's dashed edge. |
| `FolderBrowserViewMetrics.tileDashGap` | `rem(TranscriberStep.space3)` | The gap in an empty or Unfiled tile's dashed edge. |
| `FolderBrowserViewMetrics.tileShortestBar` | `rem(2)` | The shortest bar a folder tile timeline draws. |
| `accent` | `#E6E6E6` | Fills for selection marks, check boxes, progress and played bars. Never the resting face of a button. |
| `opacityMedium` | `0.4` | A medium plain opacity step. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `FolderBrowserViewMetrics.monthNameHalfWidth` | `rem(11)` | Half the width of a short month name, and how far under the axis its middle stands. |
| `FolderBrowserViewMetrics.monthNameDrop` | `rem(7)` | How far a month name stands below the tile axis. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `paneTitle` | `fontSize 16 px, fontWeight 600` | The paneTitle type role at 16 points with semibold weight. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `FolderBrowserViewMetrics.subtitleTopInset` | `TranscriberTheme.spacing3` | The inset above the folder summary subtitle. |
| `FolderBrowserViewMetrics.sectionSpacing` | `TranscriberTheme.spacing14` | The spacing between sections of the folder summary pane. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `FolderBrowserViewMetrics.paneHorizontalInset` | `TranscriberSharedSize.paneInset` | The horizontal inset of the folder preview pane. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `FolderBrowserViewMetrics.factLabelSpacing` | `TranscriberTheme.spacing10` | The gap after a fact label in the folder summary pane. |
| `FolderBrowserViewMetrics.factLabelWidth` | `TranscriberSharedSize.factLabelWidth` | The width of a fact label in the folder summary pane. |
| `FolderBrowserViewMetrics.factRowVerticalInset` | `TranscriberSharedSize.factRowInset` | The vertical inset of a fact row in the folder summary pane. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `FolderBrowserViewMetrics.glyphSlot` | `rem(TranscriberStep.glyph14)` | The leading glyph slot of a newest meeting, and the wider one of the list. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |
| `spacing14` | `14 px` | A gap or inset of 14 points on the shared spacing scale. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
- No caller outside its own file.
<!-- component-pages:where-used:end -->
