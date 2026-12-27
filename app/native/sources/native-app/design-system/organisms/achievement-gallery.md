# Achievement gallery

The Achievements section of Insights: one tile per track with its badge, title and unlock date or progress. Tier 1, a single component. Follows [Untitled UI's metric cards](https://www.untitledui.com/react/components/metric-card) for the icon, title and supporting line in an even grid.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `badges` | `[Achievement]` | - | The badges the gallery lists. | stored property |
| `narrow` | `Bool` | `false` | Whether the part takes its narrow form. | stored property |
| `restingTile` | `(track: AchievementTrack, state: TranscriberPictureState)?` | `nil` | The tile a picture draws under the pointer or the focus ring. | stored property |
| `onSelect` | `(Achievement) -> Void` | - | Called when the reader chooses. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots: the section title, the unlocked count and the tiles. A tile holds an `AchievementBadge`, the tier title and, below it, the short unlock date, with its year when that is not this year, and the progress to the next tier, such as 9 Nov · 86 of 100, or Every tier, for an unlocked track, and a progress bar with its count for a locked one. Counts from a thousand up are compact and round down. Each measure has the colour of its Insights total. The section draws on a raised `TranscriberCard`. A tile has no fill of its own, so its hover plate shows, and a `surfaceBorder` hairline at `cornerMedium`.

**Variants and sizes.** The columns follow the width: four with whole titles and `achievementTileMinWidth` as the least, else two, else one. Two and one columns wrap the title and the second line to two lines each, and two across ask for `tileTwoUpMinWidth` (144 points) as the least. Two across reorder the tiles where needed, so no two tiles that touch share a colour or the locked grey, as far as the count of locked tiles allows.

**States.** Each tile is a quiet button with rest, hover, pressed and focused drawing. The section itself has no state. A first load shows no gallery until a library exists.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `chartCategory2` | `#59D499` | Categorical series 2 of a chart breakdown. |
| `chartCategory1` | `#56C2FF` | The first categorical series of a chart breakdown, in blue. |
| `chartCategory5` | `#A48BFF` | Categorical series 5 of a chart breakdown. |
| `chartCategory3` | `#FFC531` | Categorical series 3 of a chart breakdown. |
| `chartCategory4` | `#FF6363` | Categorical series 4 of a chart breakdown. |
| `chartCategory6` | `#34B7A7` | Categorical series 6 of a chart breakdown. |
| `chartCategory7` | `#FF79C6` | Categorical series 7 of a chart breakdown. |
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
| `sectionHeading` | `fontSize 11 px, fontWeight 600` | The sectionHeading type role at 11 points with semibold weight. |
| `title3Semibold` | `fontSize 18 px, fontWeight 600` | The title3Semibold type role at 18 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `AchievementCardMetrics.celebrationWidth` | `rem(260)` | Narrow enough that the thank-you breaks into two lines with several words on the last. |
| `spacing24` | `24 px` | A gap or inset of 24 points on the shared spacing scale. |
| `TranscriberChartMetrics.achievementCardWidth` | `Double(TranscriberChartMetrics.achievementCardWidth)` | The achievement card width of a chart. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `headline` | `fontSize 14 px, fontWeight 600` | The headline type role at 14 points with semibold weight. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `TranscriberChartMetrics.tierPipSize` | `Double(TranscriberChartMetrics.tierPipSize)` | The tier pip size of a chart. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `InsightsPageMetrics.cardPadding` | `TranscriberTheme.spacing12` | The padding inside an Insights card. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `paneTitle` | `fontSize 15 px, fontWeight 600` | The paneTitle type role at 15 points with semibold weight. |
| `TranscriberChartMetrics.achievementTileMinWidth` | `Double(TranscriberChartMetrics.achievementTileMinWidth)` | The achievement tile min width of a chart. |
| `AchievementCardMetrics.tileTwoUpMinWidth` | `rem(144)` | The narrowest tile of two across: the badge and room for a title and its second line, each over two lines. The gallery takes one column only on a page that cannot hold two of these. |
| `calloutMedium` | `fontSize 13 px, fontWeight 500` | The calloutMedium type role at 13 points with medium weight. |
| `InsightsPageMetrics.tileTitleMinimumScale` | `0.8` | The smallest scale an Insights tile title shrinks to. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Tab reaches each tile and Space or Return opens its card. VoiceOver reads the title, the full unlock date and the progress, then says that it opens the details.

**Usage.**

- Use it once, on Insights.
- Use `TranscriberStatStrip` for plain totals that have no tiers.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/insights-view.swift`: Insights screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Achievement gallery gallery](../../../../../assets/screenshots/components/dark/achievement-gallery.png)

Swift: `AchievementGallery(badges:narrow:restingTile:onSelect:)` in `achievement-card.swift`.

## Source

- [`achievement-card.swift`](achievement-card.swift)
