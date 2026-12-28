# Toolbar tabs

The icon-over-label tab row with optional badges.

![Toolbar tabs gallery](toolbar-tabs.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Behaviour model with slots |
| Swift type | `TranscriberToolbarTabs` |
| Code | [`toolbar-tabs.swift`](../../../../native/sources/native-app/design-system/molecules/toolbar-tabs.swift) |
| Follows | The macOS settings toolbar and the WAI-ARIA tabs pattern |

## When to use it

### Use it for

- No page draws it now. Settings uses `SettingsSectionsList` for its section navigation.

### Use something else

- In-page tabs: `TranscriberUnderlineTabs`.
- An inline mode switch: `TranscriberSegmentedControl`.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Tabs | The tab row, 6 points apart | No |
| Tab icon | A `glyphMedium` glyph over the label | No |
| Tab label | An 11 point medium title | No |
| Badge | A count capsule or dot on the glyph corner | Yes |

- `TranscriberToolbarTabButton` draws one tab at least 68 by 46 points.
- A tab pads `spacing8` wide, or `spacing4` with `distributesWidth`.
- A count capsule starts 2 points inside the glyph corner.

## Variants

### Badge

| Value | Looks like | Use it for |
|---|---|---|
| `count` | A `surfacePrimary` capsule with `surfaceBorder` hairline and 11 point semibold number, growing away from the glyph corner so digits never cover it | Search hits on a tab |
| `dot` | A 6 point `accent` circle at the glyph's top corner | Something waiting, such as an update |

### Distributes width

| Value | Looks like | Use it for |
|---|---|---|
| `false` | Each tab takes its natural width with a 68 point minimum | Default |
| `true` | Every tab takes an equal share of the row | A full-width toolbar row |

### Shows selection

| Value | Looks like | Use it for |
|---|---|---|
| `true` | The open tab takes the `surfaceSelected` fill | Default |
| `false` | No tab draws the selected fill | Selection shown elsewhere |

### Scrolls

| Value | Looks like | Use it for |
|---|---|---|
| `false` | The row stays at its own width | Default |
| `true` | A row wider than its place scrolls and keeps the open tab in sight | A row that can overflow |

## States

| State | What changes |
|---|---|
| Rest | Unselected tabs read `textSecondary`. The open tab takes `surfaceSelected` and `textPrimary` |
| Hover | An unselected tab fills `backgroundHover` |
| Focused | The shared `transcriberFocusRing` draws inside the focused tab, or on the selected tab while the row holds focus |
| Hit | A tab holding search hits reads `textPrimary` without a plate |
| Dimmed | A tab with no search match reads `textTertiary` and stays selectable |

- One label weight serves every state.
- A row never shows two rings. Arrow keys take the ring along, and a mouse click leaves none.

## Behaviour

### Scrolling

- With `distributesWidth`, tabs share the place while every name fits at minimum width.
- A row too narrow for equal tabs gives each name its width while all names fit.
- A narrower row scrolls with every tab at one width, whole at both edges.
- At an edge with more tabs, a 24 point fade draws with a caret.
- A row no wider than its place draws no fade and no caret.

## Keyboard and VoiceOver

### Keyboard

- Tab semantics. Left and Right move with wrapping and Home and End jump to the ends.
- It takes the keyboard only from a person, by Tab or by pressing a tab. A window that opens or a view that leaves never gives it the keyboard.

### VoiceOver

- VoiceOver reads the title, its place as `Tab 3 of 8`, and its badge value.
- The selected trait moves with selection.
- Each tab carries a `toolbarTab.<title>` identifier for UI checks.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `tabs` | `[TranscriberToolbarTab<ID>]` | - | The tabs the part lays out. |
| `selection` | `Binding<ID>` | - | The chosen value, held by the caller. |
| `accessibilityLabel` | `String` | - | The spoken name for the part. |
| `distributesWidth` | `Bool` | `false` | Whether every tab takes an equal share of the row. |
| `showsSelection` | `Bool` | `true` | Whether the open tab takes its selection plate. |
| `scrolls` | `Bool` | `false` | Lets a row that is wider than its place scroll and keep the open tab in sight. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 27 tokens</b></summary>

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
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `TranscriberToolbarTabsMetrics.countOverlap` | `2` | How far the capsule's leading edge reaches back over the glyph's frame. |
| `accent` | `#E6E6E6` | Fills for selection marks, check boxes, progress and played bars. Never the resting face of a button. |
| `TranscriberToolbarTabsMetrics.dotSize` | `6` | The size of a toolbar tab dot badge. |
| `TranscriberToolbarTabsMetrics.dotOffset` | `CGSize(width: 4, height: -1)` | The dot sits just off the glyph's top corner. |
| `TranscriberToolbarTabsMetrics.countTextSize` | `TranscriberStep.text11` | The count capsule: the metadata size floor, round for one digit. It starts just inside the glyph's corner and grows away from it, so more digits never cover the glyph. |
| `TranscriberToolbarTabsMetrics.countPadding` | `TranscriberStep.space4` | The horizontal padding of a toolbar tab count capsule. |
| `TranscriberToolbarTabsMetrics.countHeight` | `15` | The height of a toolbar tab count capsule. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `TranscriberToolbarTabsMetrics.countRise` | `-5` | How far a toolbar tab count capsule rises above its glyph. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
- No caller outside its own file.
<!-- component-pages:where-used:end -->
