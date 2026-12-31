# Achievement gallery

The Achievements section of Insights, with one tile per track and its badge.

![Achievement gallery](achievement-gallery.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `AchievementGallery` |
| Code | [`achievement-card.swift`](../../../../native/sources/native-app/design-system/organisms/achievement-card.swift) |
| Based on | No Untitled UI part |
| Made for this app | Tiles of all achievements. |

## When to use it

### Use it for

- The Achievements section of Insights.

### Use something else

- Plain totals without tiers: [Stat strip](../../molecules/stat-strip/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Section title | "Achievements" | No |
| Unlocked count | "3 of 8 unlocked" | No |
| Tiles | One per track | No |

- The section draws on a raised [Card](../card/README.md).
- A tile holds an [Achievement badge](../achievement-badge/README.md), the tier title and a supporting line.
- An unlocked tile shows the short date and the next goal, or "Every tier" at the end.
- The date adds its year when another year.
- Counts from a thousand up are compact and round down.
- A locked tile shows a progress bar and count toward the first tier.
- Each track keeps its Insights total colour.
- A tile has no fill and draws a `surfaceBorder` hairline at `cornerMedium`.

## States

| State | What changes |
|---|---|
| Rest | The quiet button rest drawing. |
| Hover | The hover plate shows through. |
| Pressed | The shared quiet button pressed drawing. |
| Focused | The shared focus ring. |

- The section has no state.

## Behaviour

### Columns

- Four columns stand when titles fit at `achievementTileMinWidth`.
- Otherwise two columns stand, else one.
- Two and one columns wrap both lines to two lines each.
- Two columns ask for `tileTwoUpMinWidth` as the least.

### Tile order

- Two columns reorder tiles so no two touching tiles share a colour or the locked grey.
- It changes only when the locked count allows.
- Four columns keep the given order.

### Showing

- Insights adds the gallery only when it has achievements.
- A first load before a library exists shows nothing.

## Keyboard and VoiceOver

### Keyboard

- Tab reaches each tile.
- Space or Return opens the tile.

### VoiceOver

- Reads the title, the full unlock date when unlocked and the full progress line. The badge is hidden from VoiceOver.
- Then says that the tile opens the details.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `badges` | `[Achievement]` | - | The badges the gallery lists. |
| `narrow` | `Bool` | `false` | Whether the part takes its narrow form. |
| `restingTile` | `(track: AchievementTrack, state: TranscriberPictureState)?` | `nil` | The tile a picture draws under the pointer or the focus ring. |
| `onSelect` | `(Achievement) -> Void` | - | Called when the reader chooses. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 45 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `chartCategory2` | `#59D499` | Categorical series 2 of a chart breakdown, in green. In the Meetings week strip and the older Calendar page it is the line of a meeting in the second top folder in side navigation order. |
| `chartCategory1` | `#56C2FF` | The first categorical series of a chart breakdown, in blue. In the Meetings week strip and the older Calendar page it is the line of a meeting in the first top folder in side navigation order. |
| `chartCategory5` | `#A48BFF` | Categorical series 5 of a chart breakdown, in violet. In the Meetings week strip and the older Calendar page it is the line of a meeting in the fourth top folder in side navigation order. |
| `chartCategory3` | `#FFC531` | Categorical series 3 of a chart breakdown, in amber. In the Meetings week strip and the older Calendar page it is the line of a meeting in the third top folder in side navigation order. |
| `chartCategory4` | `#FF6363` | Categorical series 4 of a chart breakdown, in coral. Coral stands for the present moment only and never for a folder or a calendar. |
| `chartCategory6` | `#34B7A7` | Categorical series 6 of a chart breakdown, in teal. In the Meetings week strip and the older Calendar page it is the line of a meeting in the fifth top folder in side navigation order. |
| `chartCategory7` | `#FF79C6` | Categorical series 7 of a chart breakdown, in rose. In the Meetings week strip and the older Calendar page it is the line of a meeting in the sixth top folder in side navigation order. The next top folder takes the first colour again. |
| `TranscriberChartMetrics.badgeSizeLarge` | `Double(TranscriberChartMetrics.badgeSizeLarge)` | The badge size large of a chart. |
| `TranscriberChartMetrics.badgeSize` | `Double(TranscriberChartMetrics.badgeSize)` | The badge size of a chart. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `opacityLight` | `0.2` | A light plain opacity step. |
| `opacitySubtle` | `0.1` | A subtle plain opacity step. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `TranscriberChartMetrics.badgeRingWidth` | `Double(TranscriberChartMetrics.badgeRingWidth)` | The badge ring width of a chart. |
| `glyphDisplay` | `32 px` | A glyph in an empty state. |
| `glyphLarge` | `20 px` | A glyph in headers and sheet titles. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `sectionHeading` | `fontSize 13 px, fontWeight 600` | The sectionHeading type role at 13 points with semibold weight. |
| `title3Semibold` | `fontSize 16 px, fontWeight 600` | The title3Semibold type role at 16 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `AchievementCardMetrics.celebrationWidth` | `rem(260)` | Narrow enough that the thank-you breaks into two lines with several words on the last. |
| `spacing24` | `24 px` | A gap or inset of 24 points on the shared spacing scale. |
| `TranscriberChartMetrics.achievementCardWidth` | `Double(TranscriberChartMetrics.achievementCardWidth)` | The achievement card width of a chart. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `headline` | `fontSize 13 px, fontWeight 600` | The headline type role at 13 points with semibold weight. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `TranscriberChartMetrics.tierPipSize` | `Double(TranscriberChartMetrics.tierPipSize)` | The tier pip size of a chart. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `InsightsPageMetrics.cardPadding` | `TranscriberTheme.spacing12` | The padding inside an Insights card. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `paneTitle` | `fontSize 16 px, fontWeight 600` | The paneTitle type role at 16 points with semibold weight. |
| `TranscriberChartMetrics.achievementTileMinWidth` | `Double(TranscriberChartMetrics.achievementTileMinWidth)` | The achievement tile min width of a chart. |
| `AchievementCardMetrics.tileTwoUpMinWidth` | `rem(144)` | The narrowest tile of two across: the badge and room for a title and its second line, each over two lines. The gallery takes one column only on a page that cannot hold two of these. |
| `calloutMedium` | `fontSize 13 px, fontWeight 500` | The calloutMedium type role at 13 points with medium weight. |
| `InsightsPageMetrics.tileTitleMinimumScale` | `0.8` | The smallest scale an Insights tile title shrinks to. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Insights screen: `insights-view.swift`
<!-- component-pages:where-used:end -->
