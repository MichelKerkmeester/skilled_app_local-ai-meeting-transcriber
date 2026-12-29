# Settings form skeleton

The loading placeholder of a Settings pane: the shape of its first two groups while the first model availability scan runs.

![Settings form skeleton gallery](settings-form-skeleton.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `SettingsFormSkeleton` |
| Code | [`setting-row.swift`](../../../../native/sources/native-app/design-system/organisms/setting-row.swift) |
| Based on | [Untitled UI loading indicators](https://www.untitledui.com/react/components/loading-indicators), with shadcn/ui Skeleton |
| Made for this app | The shape of the form that comes, with one shared shimmer clock. |

## When to use it

### Use it for

- Under a pane's title while the values of the form are not known yet.

### Use something else

- A value that refreshes later: do not use it. The row keeps its last value then.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Heading bar | A 10 point bar on `surfaceSelected` at `cornerSmall` | No |
| Hairline | A list hairline between rows and under each group | No |
| Row bar | A 10 point bar for the label, on the same fill, in differing lengths | No |
| Trailing bar | A switch's 36 by 20 or a menu's 275 by 28 bar | No |

- Each group draws once in drawing order: the heading bar then its rows.
- In a narrow form a menu row stacks its 10 point label bar in a 28 point first-line frame. The menu bar below is as wide as the column.
- A switch row stays side by side in a narrow form.

## Sizes

- It draws two groups, one of two rows and one of six. They use the insets and row height of the flat form.
- A row is 44 points high at least.
- A stacked menu row is as high as its two lines and their padding.

## States

| State | What changes |
|---|---|
| Rest | The placeholder shows. It takes no pointer |
| Shimmer | The shared shimmer light crosses the bars |
| Reduce Motion | The bars hold still |

- The pane replaces the skeleton with the form when the scan lands.

## Keyboard and VoiceOver

### Keyboard

- None. It is static content.

### VoiceOver

- VoiceOver hears one "Loading settings" label and never the bars.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `Trailing` | `enum` | `toggle, menu` | The control a row's trailing bar stands for, in unzoomed points. | nested enum |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 36 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `controlHeight` | `28 px` | The height of a regular control. |
| `spacing20` | `20 px` | A gap or inset of 20 points on the shared spacing scale. |
| `gutter` | `24 px` | The side margin of cards and forms, at every window width. |
| `SettingsFormMetrics.cardHeadingInset` | `TranscriberStep.space10` | How far a settings form heading stands inside its hairline. |
| `SettingsFormMetrics.headingTopSpacing` | `TranscriberStep.space32` | The spacing above a settings form heading. |
| `SettingsFormMetrics.headingBottomSpacing` | `TranscriberStep.space8` | The gap between a heading and its first row. |
| `SettingsFormMetrics.formLineInset` | `TranscriberStep.space10` | How far a form hairline stands in from the column edge, so it passes the text by this inset. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `headline` | `fontSize 13 px, fontWeight 600` | The headline type role at 13 points with semibold weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `SettingsFormMetrics.headingIconSide` | `12` | The icon beside a card group's heading. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `SettingsFormMetrics.labelLineHeight` | `17` | A label's line. The control of a tall row is centred on it. |
| `SettingsFormMetrics.formRowInset` | `TranscriberStep.space10` | How far a form row's text stands in from its hairline, on the line the heading stands on. |
| `spacing24` | `24 px` | A gap or inset of 24 points on the shared spacing scale. |
| `SettingsFormMetrics.describedRowHeight` | `60` | A row whose label has one line of description, hairline included. |
| `compactControlHeight` | `22 px` | The height of a compact control. |
| `SettingsFormMetrics.tallLabelHeight` | `46` | A label column taller than this has three text lines or more, so its control stands on the first line. One or two lines centre it. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `SettingsFormMetrics.rowVerticalPadding` | `(rem(rowHeight) - 1 - SettingsLayout.firstLineHeight) / 2` | Vertical padding that centres a first line of `SettingsLayout.firstLineHeight` in a row whose hairline is the last of its 40 points, as a CSS border-box row draws it. |
| `SettingsFormMetrics.descriptionSpacing` | `TranscriberStep.space3` | The gap between a label and its description. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `SettingsFormMetrics.cardBlockInset` | `TranscriberStep.space16` | The space above and below content in a card that is not a row, and the tighter one for a notice or a disclosure that carries its own box or indent. |
| `SettingsFormMetrics.skeletonHeadingHeight` | `10` | The loading placeholder's bars: a heading bar and row bars, in unzoomed points. |
| `SettingsFormMetrics.skeletonHeadingLineHeight` | `18` | The line height of a settings skeleton heading. |
| `SettingsFormMetrics.cardRowInset` | `TranscriberStep.space16` | The inset of a settings card row. |
| `SettingsFormMetrics.skeletonBarHeight` | `10` | The height of a settings skeleton bar. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Settings screen: `settings-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `SettingsFormSkeleton` lives in `setting-row.swift` and its `groups` hold the heading widths and each row's label width and `Trailing` control.
- Each row uses the two-line ladder height. A stacked row gets `rowVerticalPadding`.
