# Toolbar tabs

The icon-over-label tab row with optional count or dot badges. No page draws it now. The Settings page draws its sections as a row list in `SettingsSectionsList` instead. Tier 2, a behaviour model and a Root with named slots. Follows the macOS settings toolbar and the WAI-ARIA tabs pattern.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `tabs` | `[TranscriberToolbarTab<ID>]` | - | The tabs the part lays out. | stored property |
| `selection` | `Binding<ID>` | - | The chosen value, held by the caller. | stored property |
| `accessibilityLabel` | `String` | - | The spoken name for the part. | stored property |
| `distributesWidth` | `Bool` | `false` | Whether every tab takes an equal share of the row. | stored property |
| `showsSelection` | `Bool` | `true` | Whether the open tab takes its selection plate. | stored property |
| `scrolls` | `Bool` | `false` | Lets a row that is wider than its place scroll and keep the open tab in sight. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Tabs laid out horizontally, 6 points apart. Each tab holds an icon at `glyphMedium` over an 11 point medium label and an optional count or dot badge. `TranscriberToolbarTabButton` draws one tab at a least size of 68 by 46 points. A count capsule starts 2 points inside the glyph's trailing corner and grows away from it, so more digits never cover the glyph. Its number is 11 point semibold `textPrimary` on a `surfacePrimary` capsule with a `surfaceBorder` hairline. The dot is a 6 point `accent` circle.

**Variants and sizes.** Four axes. `badge` has `count` and `dot`. `distributesWidth`, off by default, gives every tab an equal share of the row. `showsSelection`, on by default, hides the selected fill when false. `scrolls`, off by default, lets a row that is wider than its place scroll and keep the open tab in sight. One size from the toolbar metrics.

**States.** Rest, hover, selected, focused, hit and dimmed. A hit tab (`isHit`) holds something for the current search and draws its glyph and label in `textPrimary` without the plate. A dimmed tab draws them in `textTertiary` and stays selectable. The selected tab takes the raised fill and primary ink. One label weight serves every state. Keyboard navigation draws the shared `transcriberFocusRing` inside a tab that holds focus itself, or on the selected tab while the row alone holds focus, so a row never shows two rings. The arrow keys leave from the focused tab and take the ring along, and a mouse click leaves none.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `TranscriberToolbarTabsMetrics.tabMinWidth` | `68` | The tab's square-ish hit area: wide enough for "Experimental" in the 11 point label. |
| `TranscriberToolbarTabsMetrics.tabSpacing` | `TranscriberStep.space6` | At least six points between two tab names, so neighbouring labels never read as one word. |
| `TranscriberToolbarTabsMetrics.labelSize` | `TranscriberStep.text11` | The font size of a toolbar tab label. |
| `TranscriberToolbarTabsMetrics.distributedLabelPadding` | `TranscriberStep.space4` | The label's own room inside a tab that shares the row's width, in unzoomed points. |
| `TranscriberToolbarTabsMetrics.iconLabelSpacing` | `3` | The spacing between a toolbar tab icon and its label. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `TranscriberToolbarTabsMetrics.iconSize` | `15` | The base height of a toolbar tab icon row. |
| `TranscriberToolbarTabsMetrics.iconRowExtra` | `3` | The glyph's row is a little taller than the glyph, so a badge pinned to its corner never crowds the label under it. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `TranscriberToolbarTabsMetrics.tabHeight` | `46` | The height of a toolbar tab. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `surfaceSelected` | `#26221F` | The plate of a selected row. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `TranscriberToolbarTabsMetrics.countOverlap` | `2` | How far the capsule's leading edge reaches back over the glyph's frame. |
| `accent` | `#E6E6E6` | Fills for primary actions and selection. |
| `TranscriberToolbarTabsMetrics.dotSize` | `6` | The size of a toolbar tab dot badge. |
| `TranscriberToolbarTabsMetrics.dotOffset` | `CGSize(width: 4, height: -1)` | The dot sits just off the glyph's top corner. |
| `TranscriberToolbarTabsMetrics.countTextSize` | `TranscriberStep.text11` | The count capsule: the metadata size floor, round for one digit. It starts just inside the glyph's corner and grows away from it, so more digits never cover the glyph. |
| `TranscriberToolbarTabsMetrics.countPadding` | `TranscriberStep.space4` | The horizontal padding of a toolbar tab count capsule. |
| `TranscriberToolbarTabsMetrics.countHeight` | `15` | The height of a toolbar tab count capsule. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `TranscriberToolbarTabsMetrics.countRise` | `-5` | How far a toolbar tab count capsule rises above its glyph. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Tab semantics. `TranscriberToolbarTabsKeys` moves Left and Right with wrapping, and Home and End jump to the ends. VoiceOver reads the tab title, its place as Tab 3 of 8, and its badge value. The selected trait moves with selection. Each tab carries a `toolbarTab` accessibility identifier for UI checks.

**Usage.**

- No page draws it now. The Settings page uses `SettingsSectionsList` for its section navigation.
- Use `TranscriberUnderlineTabs` for in-page tabs.
- Use `TranscriberSegmentedControl` for an inline mode switch inside a page.

- Pass `scrolls` where the row can be wider than its place. The tabs share the place while every name fits, and scroll with the open tab in sight once they do not. With `distributesWidth`, a row too narrow for equal tabs gives each name its own width while all names fit. A narrower row scrolls with every tab at one width, so that whole tabs rest at both edges, fades 24 points over an edge where more follow and draws a caret on that fade. A row no wider than its place draws neither.

## Where it is used

<!-- component-pages:where-used:start -->
- No caller outside its own file.
<!-- component-pages:where-used:end -->

## Gallery

![Toolbar tabs gallery](../../../../../assets/screenshots/components/dark/toolbar-tabs.png)

Swift: `TranscriberToolbarTabs(tabs:selection:accessibilityLabel:distributesWidth:showsSelection:scrolls:)`, `TranscriberToolbarTabsKeys` and `TranscriberToolbarTabsLogic` in `toolbar-tabs.swift`.

## Source

- [`toolbar-tabs.swift`](toolbar-tabs.swift)
