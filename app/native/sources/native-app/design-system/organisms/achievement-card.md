# Achievement card

The card that celebrates a newly reached tier and shows one achievement in detail. Tier 1, a single component. Follows [Untitled UI's Modals](https://www.untitledui.com/react/components/modals) for the featured icon, centred title and two-button footer.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `badge` | `Achievement` | - | The badge the part draws. | stored property |
| `supportActions` | `[ContributionMilestoneAction]` | - | The milestone actions the card offers. | stored property |
| `onSupport` | `(ContributionMilestoneAction) -> Void` | - | Called with the milestone action the reader picks. | stored property |
| `onDismiss` | `() -> Void` | - | Called when the part is dismissed. | stored property |
| `onPrimary` | `() -> Void` | - | Called when the primary action runs. | stored property |
| `celebration` | `Bool` | `false` | Whether the card celebrates the achievement. | stored property |
| `primaryUnavailable` | `String?` | `nil` | Why Share image cannot run yet, such as a period with nothing to draw. Nil enables it. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots in drawing order: the large badge, the eyebrow, the title, the line with the unlock date and next goal, such as Next: 200 meetings, the progress bar, the tier steps with the first and last on the edges of the bar, the support asks and the two buttons. The card draws on the raised surface with the badge's own colour in the bar and the reached steps.

**Variants and sizes.** One axis, `celebration`. True says Achievement unlocked, shows the thank-you line alone in a narrower column of two lines and pairs Later with View in Insights. False shows the tier label and unlock date for an unlocked badge, the word Locked and only the next-goal line for a locked one. It pairs Close with Share image. One size, `achievementCardWidth` in `TranscriberChartMetrics`.

**States.** Rest, and Share image disabled with its reason when the period has nothing to draw. A support ask the user already answered is left out. The card never takes hover or selection.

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

**Keyboard and accessibility.** Return runs the primary button and Escape the other one. VoiceOver reads the title, the date, the next tier and the count, then each button. The badge is hidden from VoiceOver and the tier steps read as one element carrying the tier label.

**Usage.**

- Use it as a sheet for one celebration per launch and for a tile's detail on Insights.
- Pass `primaryUnavailable` with a sentence rather than hiding Share image.
- Use `TranscriberNotice` for news that needs no answer.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/dashboard-root-view.swift`: Dashboard root screen, 1 mention.
- `app/native/sources/native-app/insights-view.swift`: Insights screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Achievement card gallery](../../../../../assets/screenshots/components/dark/achievement-card.png)

Swift: `AchievementCard(badge:supportActions:onSupport:onDismiss:onPrimary:celebration:primaryUnavailable:)` in `achievement-card.swift`.

## Source

- [`achievement-card.swift`](achievement-card.swift)
