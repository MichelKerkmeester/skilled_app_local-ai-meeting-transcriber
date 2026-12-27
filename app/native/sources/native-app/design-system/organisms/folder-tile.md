# Folder tile

The timeline tile of a folder, at three tiers with rest, hover, selected and empty states. Tier 1, a single component. Follows Finder icon view and Untitled UI's file tiles, with the timeline drawing the app's own round-four design.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `summary` | `FolderSummary` | - | The summary the part draws. | stored property |
| `width` | `CGFloat` | - | The tile's width at 100 percent zoom: 48, 96 or 144. The tier is read from this. | stored property |
| `state` | `TranscriberTileState` | `.rest` | The state the part draws. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots in drawing order: the plate at the tier's radius through `TranscriberTileState.plateFill` and `plateEdge`, the timeline canvas, the newest date at the top left, the newest length at the top right at the large tier, and two month marks under the axis at the large tier, each centred under the part of its month the window shows and held inside the padding. The plate draws `backgroundRaised` with a subtle white hairline. The canvas draws a white axis at `opacitySubtle` across the lower half and one rounded bar per meeting in the eight week window at its date, its height the meeting's length capped at one hour, in `textPrimary` at `opacityMedium` with the newest bar by date in the accent.

**Variants and sizes.** Axes are `tier` (`small`, `medium`, `large`, chosen from the unzoomed width: under 64, 64 to 119, and 120 and up, drawn at 48, 96 and 144 points) and `state` (`rest`, `hover`, `selected`). The tile stands 0.78 as high as it is wide. The tier picks the radius (`cornerSmall`, `cornerMedium`, `cornerLarge`), the padding (5, 9 and 12 points) and the bar width (1.2, 1.6 and 2 points), and what text shows: none at small, the newest date at medium, and the date, length and month marks at large. Empty shows an unfilled dashed plate with no text on the tile at any tier, and the page's info line under the name reads `0 meetings` through `FolderBrowserLogic.tileInfoLabel(_:)`. Unfiled keeps the filled plate with a dashed edge.

**States.** Rest, hover, selected and empty. Hover lifts the plate to `backgroundHover` with `surfaceBorder`. Selected moves to `surfaceSelected` and the `borderStrong` edge. An empty tile keeps the dashed edge, `borderStrong` when selected.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `surfaceSelected` | `#26221F` | The plate of a selected row. |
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
| `accent` | `#E6E6E6` | Fills for primary actions and selection. |
| `opacityMedium` | `0.4` | A medium plain opacity step. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `FolderBrowserViewMetrics.monthNameHalfWidth` | `rem(11)` | Half the width of a short month name, and how far under the axis its middle stands. |
| `FolderBrowserViewMetrics.monthNameDrop` | `rem(7)` | How far a month name stands below the tile axis. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `paneTitle` | `fontSize 15 px, fontWeight 600` | The paneTitle type role at 15 points with semibold weight. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `FolderBrowserViewMetrics.subtitleTopInset` | `TranscriberTheme.spacing3` | The inset above the folder summary subtitle. |
| `FolderBrowserViewMetrics.sectionSpacing` | `TranscriberTheme.spacing14` | The spacing between sections of the folder summary pane. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `FolderBrowserViewMetrics.paneHorizontalInset` | `rem(18)` | The horizontal inset of the folder preview pane. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `FolderBrowserViewMetrics.factLabelSpacing` | `TranscriberTheme.spacing10` | The gap after a fact label in the folder summary pane. |
| `FolderBrowserViewMetrics.factLabelWidth` | `rem(80)` | The width of a fact label in the folder summary pane. |
| `FolderBrowserViewMetrics.factRowVerticalInset` | `rem(1.75)` | The vertical inset of a fact row in the folder summary pane. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `FolderBrowserViewMetrics.glyphSlot` | `rem(TranscriberStep.glyph14)` | The leading glyph slot of a newest meeting, and the wider one of the list. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |
| `spacing14` | `14 px` | A gap or inset of 14 points on the shared spacing scale. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The tile is the decorative media of its grid cell, which owns the hover, selection, keys, default action and the one spoken summary. What holds the tile owns the keyboard. The tile reads a spoken summary with the folder name, meeting count and latest meeting, and an empty folder reads "Empty folder" even though the tile has no visible label. The timeline is hidden from VoiceOver because the summary carries its facts. Meaning never rests on the newest bar's tint alone, because the newest date prints from medium up and the summary carries the count and date in words.

**Usage.**

- Use it above the folder name in a folder summary.
- Use `TranscriberCard` for a content card and `TranscriberListRow` for the meeting rows inside a folder.

## Where it is used

<!-- component-pages:where-used:start -->
- No caller outside its own file.
<!-- component-pages:where-used:end -->

## Gallery

![Folder tile gallery](../../../../../assets/screenshots/components/dark/folder-tile.png)

Swift: `FolderTile(summary:width:state:)` in `meetings-folder-browser.swift`, with `FolderBrowserLogic.tileInfoLabel(_:)` for the `0 meetings` info line.

## Source

- [`meetings-folder-browser.swift`](meetings-folder-browser.swift)
