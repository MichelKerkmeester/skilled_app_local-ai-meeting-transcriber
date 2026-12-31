# Achievement badge

The round badge of one achievement track, with a glyph and a progress ring.

![Achievement badge gallery](achievement-badge.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `AchievementBadge` |
| Code | [`achievement-card.swift`](../../../../native/sources/native-app/design-system/organisms/achievement-card.swift) |
| Based on | [Untitled UI progress indicators](https://www.untitledui.com/react/components/progress-indicators), with [Untitled UI featured icons](https://www.untitledui.com/react/components/featured-icons) |
| Made for this app | A ring toward the next tier. |

## When to use it

### Use it for

- Inside an [Achievement gallery](../achievement-gallery/README.md) tile.
- On an [Achievement card](../achievement-card/README.md).

### Use something else

- A plain glyph that carries no progress: [Icon](../../atoms/icon/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Disc | A tinted circle behind the glyph | No |
| Glyph | The track glyph, or a padlock while locked | No |
| Ring | A `listBorder` track and a progress stroke at `badgeRingWidth` | No |

- The ring fills from the top by the share of the way to the next tier.
- The glyph is `glyphLarge` at the regular size and `glyphDisplay` at the large size.

## Variants

### Size

| Value | Looks like | Use it for |
|---|---|---|
| `large` false | `badgeSize` with `glyphLarge` | A gallery tile |
| `large` true | `badgeSizeLarge` with `glyphDisplay` | A card |

## States

| State | What changes |
|---|---|
| Locked | Padlock glyph and `textTertiary` disc at `opacitySubtle`. Progress ring in `textTertiary` toward the first tier. |
| Unlocked, under way | Track glyph over a track-colour disc at `opacityLight`. Progress ring in the track colour. |
| Complete | The unlocked look with the progress ring full. |

- It never takes hover, focus or selection. The tile or card around it does.

## Keyboard and VoiceOver

### Keyboard

- None. The badge takes no focus.

### VoiceOver

- Hidden from VoiceOver.
- The title, count and date beside it carry the meaning, so nothing rests on the hue.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `badge` | `Achievement` | - | The badge the part draws. |
| `large` | `Bool` | `false` | Whether the badge takes its large size. |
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
- No caller outside its own file.
<!-- component-pages:where-used:end -->
