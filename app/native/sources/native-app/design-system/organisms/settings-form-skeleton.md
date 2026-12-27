# Settings form skeleton

The loading placeholder of a Settings pane: the shape of its first two groups while the first model availability scan runs. Tier 1, a single component. Follows [Untitled UI's Loading indicators](https://www.untitledui.com/react/components/loading-indicators) for the role and [shadcn/ui's Skeleton](https://ui.shadcn.com/docs/components/skeleton) for the bars in place of content.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `Trailing` | `enum` | `toggle, menu` | The control a row's trailing bar stands for, in unzoomed points. | nested enum |
<!-- component-pages:properties:end -->

**Anatomy.** Slots in drawing order, once per group: the `heading bar`, 10 points high on `surfaceSelected` at `cornerSmall`, then a raised `card` (`TranscriberCard`) of 44 point rows, each holding a `row bar` for the label on the same fill (10 points high, differing in length the way real labels do) and a trailing bar at the size of the control that lands there, the switch's 36 by 20 or the menu's 275 by 28. In a narrow form a menu row stacks its 10-point label bar in a 28-point first-line frame over a menu bar as wide as the column, and a switch row stays side by side.

**Variants and sizes.** No variant axis. It draws two groups, one of two rows and one of six, on the insets and row height of the form in cards, so the rows land without a jump. A row is 44 points high at least, and a stacked menu row as high as its two lines and their padding.

**States.** Rest only. It takes no pointer. The shared shimmer light crosses the bars unless Reduce Motion holds them still. The pane replaces it with the form when the scan lands.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `controlHeight` | `28 px` | The height of a regular control. |
| `spacing20` | `20 px` | A gap or inset of 20 points on the shared spacing scale. |
| `gutter` | `24 px` | The side margin of cards and forms, at every window width. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `SettingsFormMetrics.cardRowInset` | `TranscriberStep.space16` | The inset of a settings card row. |
| `SettingsFormMetrics.cardRowsVerticalInset` | `TranscriberStep.space8` | The one padding a card keeps above its first row and under its last one, the 8 point spacing step, so a control there never stands against the card's edge. The rows keep their own height. |
| `SettingsFormMetrics.headinglessTopSpacing` | `TranscriberStep.space16` | The gap above a card whose group shows no heading. |
| `SettingsFormMetrics.cardHeadingInset` | `0` | The inset of a settings card heading. |
| `SettingsFormMetrics.cardHeadingTopSpacing` | `TranscriberStep.space24` | The form in cards: the heading's gap above and below, its place on the card edge and the rows' inset inside the card. |
| `SettingsFormMetrics.cardHeadingBottomSpacing` | `TranscriberStep.space8` | The spacing below a settings card heading. |
| `SettingsFormMetrics.headingTopSpacing` | `18` | The spacing above a settings form heading. |
| `SettingsFormMetrics.headingBottomSpacing` | `TranscriberStep.space4` | The gap between a heading and its first row. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `captionSemibold` | `fontSize 12 px, fontWeight 600` | The captionSemibold type role at 12 points with semibold weight. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `paneTitle` | `fontSize 15 px, fontWeight 600` | The paneTitle type role at 15 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `SettingsFormMetrics.headingIconSide` | `12` | The icon beside a card group's heading. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `SettingsFormMetrics.labelLineHeight` | `17` | A label's line. The control of a tall row is centred on it. |
| `spacing24` | `24 px` | A gap or inset of 24 points on the shared spacing scale. |
| `SettingsFormMetrics.describedRowHeight` | `60` | A row whose label has one line of description, hairline included. |
| `compactControlHeight` | `22 px` | The height of a compact control. |
| `SettingsFormMetrics.tallLabelHeight` | `46` | A label column taller than this has three text lines or more, so its control stands on the first line. One or two lines centre it. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `SettingsFormMetrics.rowVerticalPadding` | `(rem(rowHeight) - 1 - SettingsLayout.firstLineHeight) / 2` | Vertical padding that centres a first line of `SettingsLayout.firstLineHeight` in a row whose hairline is the last of its 40 points, as a CSS border-box row draws it. |
| `SettingsFormMetrics.descriptionSpacing` | `TranscriberStep.space3` | The gap between a label and its description. |
| `body` | `fontSize 14 px, fontWeight 400` | The body type role at 14 points with regular weight. |
| `SettingsFormMetrics.cardBlockInset` | `TranscriberStep.space16` | The space above and below content in a card that is not a row, and the tighter one for a notice or a disclosure that carries its own box or indent. |
| `SettingsFormMetrics.skeletonHeadingHeight` | `10` | The loading placeholder's bars: a heading bar and row bars, in unzoomed points. |
| `SettingsFormMetrics.skeletonHeadingLineHeight` | `18` | The line height of a settings skeleton heading. |
| `SettingsFormMetrics.skeletonBarHeight` | `10` | The height of a settings skeleton bar. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** None, static content. VoiceOver hears one "Loading settings" label and never the bars.

**Usage.**

- Use it under a pane's title while the values of the form are not known yet.
- Do not use it for a value that refreshes later. The row keeps its last value then.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/settings-view.swift`: Settings screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Settings form skeleton gallery](../../../../../assets/screenshots/components/dark/settings-form-skeleton.png)

Swift: `SettingsFormSkeleton()` in `design-system/organisms/setting-row.swift`.

## Source

- [`setting-row.swift`](setting-row.swift)
