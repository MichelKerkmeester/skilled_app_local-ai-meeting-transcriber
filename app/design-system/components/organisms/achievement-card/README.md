# Achievement card

The card that celebrates a newly reached tier or shows one achievement in detail.

![Achievement card gallery](achievement-card.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `AchievementCard` |
| Code | [`achievement-card.swift`](../../../../native/sources/native-app/design-system/organisms/achievement-card.swift) |
| Based on | [Untitled UI modals](https://www.untitledui.com/react/components/modals) |
| Made for this app | Celebration card with two buttons. |

## When to use it

### Use it for

- A sheet with one celebration per launch.
- A tile's detail on Insights.

### Use something else

- News that needs no answer: [Notice](../../molecules/notice/README.md).
- One tile alone: [Achievement gallery](../achievement-gallery/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Large badge | An [Achievement badge](../achievement-badge/README.md) at its large size | No |
| Eyebrow | "Achievement unlocked", the tier label or "Locked" | No |
| Title | The achievement title | No |
| Subtitle | The thank-you line, or the unlock date and next goal | No |
| Progress | A bar and a line with its label and count | No |
| Tier steps | One pip and goal per tier | No |
| Support asks | The star and coffee buttons | Yes |
| Footer | Two buttons | No |

- The card draws on `backgroundRaised` at `achievementCardWidth`.
- The progress bar uses the track colour. Unreached tier pips use `listBorder`.
- The first and last tier pips stand on the edges of the bar.
- The card shows only the support asks given. `AchievementPresentation.supportActions` leaves out an ask already clicked.

## Variants

### Celebration

| Value | Looks like | Use it for |
|---|---|---|
| `false` | The tier label or "Locked" over the unlock date and next goal. Close and Share image. | A tile's detail on Insights |
| `true` | "Achievement unlocked" over the thank-you line in a `celebrationWidth` column. Later and View in Insights. | One celebration per launch |

## States

| State | What changes |
|---|---|
| Rest | The normal card. |
| Share image disabled | The button is disabled with the `primaryUnavailable` sentence in its help and accessibility hint. |

- Pass `primaryUnavailable` with a sentence rather than hiding Share image.
- The card never takes hover or selection.

## Keyboard and VoiceOver

### Keyboard

- Return runs the primary button.
- Escape runs the other button.

### VoiceOver

- Reads the card label, eyebrow, title, detail line, progress summary and tier label.
- Reads the support asks and buttons after them.
- The badge is hidden from VoiceOver.
- The tier steps read as one element that carries the tier label.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `badge` | `Achievement` | - | The badge the part draws. |
| `supportActions` | `[ContributionMilestoneAction]` | - | The milestone actions the card offers. |
| `onSupport` | `(ContributionMilestoneAction) -> Void` | - | Called with the milestone action the reader picks. |
| `onDismiss` | `() -> Void` | - | Called when the part is dismissed. |
| `onPrimary` | `() -> Void` | - | Called when the primary action runs. |
| `celebration` | `Bool` | `false` | Whether the card celebrates the achievement. |
| `primaryUnavailable` | `String?` | `nil` | Why Share image cannot run yet, such as a period with nothing to draw. Nil enables it. |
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

- Dashboard root screen: `dashboard-root-view.swift`
- Insights screen: `insights-view.swift`
<!-- component-pages:where-used:end -->
