# Pane header

The header row of a detail pane, a main-window page, a full-width library page or an onboarding view.

![Pane header gallery](pane-header.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberPaneHeader` |
| Code | [`pane-header.swift`](../../../../native/sources/native-app/design-system/molecules/pane-header.swift) |
| Follows | Untitled UI Page headers and breadcrumbs for slot order, keeping the app's `paneTitle` role |

## When to use it

### Use it for

- The `.pane` style for the live-transcript and meeting-notes headers.
- A full-width page header with `fixedHeight`, `horizontalInset`, an optional bottom hairline and a trailing control.
- An item status passed through `titleInk` instead of a local styled Text.

### Use something else

- A main-window page naming its origin list and open page: [Path bar](../../organisms/path-bar/README.md). No screen draws the breadcrumb form.
- Inside a list: [`TranscriberListSectionHeader`](../section-header/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Leading | A leading icon or view at the pane's optical size, such as a 20 point page icon | Yes |
| Title | Lines in `paneTitle`, up to two, or in a larger `titleFont` without a line cap | No |
| Title field | A field in the title place while a pane edits, in place of the title words | Yes |
| Subtitle | Up to `subtitleLines` lines under the title | Yes |
| Accessory | A view beside the title, such as a Recommended badge | Yes |
| Trailing | A control or chip at the far end of a full-width page header | Yes |
| Crumbs | The breadcrumb trail in place of the pane row | Yes |

### Pane style

- The title is `paneTitle`, 15 points semibold, with a 1.55 line box, up to two lines.
- `titleFont` and `titleSize` replace the default title type and line box. On that larger step the title takes as many lines as it needs, so a long name stands whole.
- The subtitle is `caption`, 12 points regular, in `subtitleInk`, one line by default. `subtitleLines` allows more.
- The accessory sits `spacing8` after the title. `trailing` stands at the far end.

### Setup style

- Setup draws only the leading view, title and optional subtitle.
- The title is 24 points semibold at a 30 point line height with -0.6 point tracking.
- The subtitle is 14 points regular at a 20 point line height, 8 points below, in `subtitleInk` (default `textTertiary`).
- Setup ignores `accessory`, `trailing`, `titleBottomPadding`, `fixedHeight`, `horizontalInset`, `showsBottomHairline` and `combinesAccessibility`.

### Breadcrumb form

- It draws back and forward history buttons, the crumb trail and the accessory on one 55 point bar above `listHairline`.
- Each crumb draws its glyph and label in 12 point medium `textSecondary`, except the current crumb in 13 point semibold `textPrimary`.
- Each crumb before the current page carries an `open` action as a quiet link.
- Crumbs stand `crumbGap`, 6 points, apart, with a 10 point `caretRight` in `textTertiary` between them.
- History buttons use 14 point icons in a 28 point frame.
- The bar has 20 point horizontal padding and 12 point gaps between parts.

## Variants

### Style

| Value | Looks like | Use it for |
|---|---|---|
| `pane` | `paneTitle` over a `caption` subtitle | A detail pane or full-width page header |
| `setup` | Larger title over subtitle | A setup heading |

- `pane` reads `titleInk`, `subtitleInk`, `spacing`, `titleBottomPadding`, `subtitleLines`, `titleFont` and `titleSize`.
- `setup` reads only `spacing`, `titleInk` and `subtitleInk` from those inputs.
- `titleInk` dims an unavailable item, such as `textTertiary`, instead of a local styled Text.

## States

- Rest only. A pane header is static.
- Its leading view, accessory or trailing slot may draw its own state, such as a disabled trailing button.

## Behaviour

### Full-width page header

- A pane header uses its natural height unless `fixedHeight` is set.
- The fixed-height branch adds `horizontalInset`, `showsBottomHairline` and `combinesAccessibility`.
- A full-width page header takes `fixedHeight`, `horizontalInset` and `showsBottomHairline` true.
- No screen passes `TranscriberPaneHeaderMetrics.pageHeight`, 55 points, or `TranscriberPageGrid.gutter`, 24 points.
- The live-transcript and meeting-notes panes pass `MeetingPageMetrics.paneHeaderHeight` or `paneHeaderNarrowHeight` with their own inset and the bottom hairline.

## Keyboard and VoiceOver

### Keyboard

- None. A pane header takes no key of its own.

### VoiceOver

- The title carries the header trait so VoiceOver can jump to it. The subtitle reads after it.
- The leading glyph is hidden unless its own view exposes a label.
- Breadcrumb history buttons are labelled Back and Forward and are disabled without history. They keep the shared focus ring.
- Every trailing accessory keeps its own label.
- A full-width page header combines its children into one header element by default. The `combinesAccessibility: false` option keeps a trailing button separately focusable while the header row keeps the header trait.

## Properties

<!-- component-pages:properties:start -->
<details>
<summary><b>All 25 properties</b></summary>

| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `title` | `String` | - | The title shown. | init |
| `subtitle` | `String?` | `nil` | The subtitle words under the title, when one stands. | init |
| `titleInk` | `Color` | `TranscriberTheme.textPrimary` | The ink of the title. | init |
| `subtitleInk` | `Color` | `TranscriberTheme.textTertiary` | The ink of the subtitle. | init |
| `spacing` | `CGFloat` | `10` | The horizontal gap between the leading view and the title block, in unzoomed points. | init |
| `titleBottomPadding` | `CGFloat` | `2` | The gap between the title line and the subtitle, in unzoomed points. | init |
| `style` | `TranscriberPaneHeader.Style` | `.pane` | The style step the part takes. | init |
| `fixedHeight` | `CGFloat?` | `nil` | The fixed height of a full-width page header, or nil for a pane's natural height. | init |
| `horizontalInset` | `CGFloat` | `0` | The horizontal inset of a full-width page header from the page edges, in unzoomed points. | init |
| `showsBottomHairline` | `Bool` | `false` | Whether a full-width page header draws the list hairline along its bottom edge. | init |
| `combinesAccessibility` | `Bool` | `true` | Whether a full-width page header reads as one element or keeps its trailing control separately focusable. | init |
| `trailing` | `AnyView?` | `nil` | The trailing control or status chip of a full-width page header, at the far end of the row. | init |
| `trailingOnTitleLine` | `Bool` | `false` | True stands the trailing control on the title line alone, so the subtitle under it takes the full width beside the title. | init |
| `trailingWrapsUnderTitle` | `Bool` | `false` | True lets the trailing controls take their own line under a title that does not fit beside them, the way a pane head with actions beside its close reads at a narrow width or a large zoom step. | init |
| `subtitleLines` | `Int` | `1` | The lines a pane's subtitle may take, more than one for facts that must stay whole. | init |
| `titleFont` | `Font?` | `nil` | The title's type when a pane needs a step above the shared `paneTitle`, or nil for it. A host that sets this also sets `titleSize`, the line box the larger title stands in. | init |
| `titleSize` | `CGFloat` | `TranscriberStep.text16` | The title size in points, when the caller names one. | init |
| `titleField` | `AnyView?` | `nil` | A field in the title place while a pane edits, in place of the title words. | init |
| `leading` | `() -> Leading` | - | The leading content the caller supplies. | init |
| `accessory` | `() -> Accessory` | - | The trailing accessory the caller supplies. | init |
| `crumbs` | `[TranscriberPaneCrumb]` | - | When set, the header draws the shared breadcrumb form: history buttons, the crumb trail and the trailing accessory on one bar above a hairline. | extension init |
| `canGoBack` | `Bool` | `true` | Whether the pane can go back. | extension init |
| `canGoForward` | `Bool` | `false` | Whether the pane can go forward. | extension init |
| `onBack` | `() -> Void` | `{}` | Called when the reader goes back. | extension init |
| `onForward` | `() -> Void` | `{}` | Called when the reader goes forward. | extension init |

</details>
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 30 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `spacing20` | `20 px` | A gap or inset of 20 points on the shared spacing scale. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `glyphMicro` | `10 px` | A glyph inside a chip or a metadata mark. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `TranscriberPageBarMetrics.titleMinimum` | `240` | A long title gives up its end down to this width before the controls leave the line. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `TranscriberPaneHeaderMetrics.gap` | `TranscriberTheme.spacing12` | The gap between pane header parts. |
| `TranscriberPaneHeaderMetrics.crumbGap` | `TranscriberTheme.spacing6` | The gap between pane header crumbs. |
| `TranscriberPaneHeaderMetrics.separatorSize` | `TranscriberTheme.glyphMicro` | The size of a pane header separator glyph. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `TranscriberPaneHeaderMetrics.horizontalPadding` | `TranscriberTheme.spacing20` | The horizontal padding of a pane header. |
| `TranscriberPaneHeaderMetrics.barHeight` | `38 px` | The page bar, always the first row, and the inset of its title. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `TranscriberPaneHeaderMetrics.historyIconSize` | `TranscriberTheme.glyphSmall` | The size of a pane header history glyph. |
| `TranscriberPaneHeaderMetrics.currentCrumbSize` | `TranscriberStep.text13` | The font size of the current pane header crumb. |
| `TranscriberPaneHeaderMetrics.crumbSize` | `TranscriberStep.text13` | The font size of a pane header crumb. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `TranscriberPaneHeaderMetrics.historyButtonSize` | `TranscriberTheme.controlHeight` | The size of a pane header history button. |
| `TranscriberPaneHeaderSetupMetrics.subtitleSpacing` | `TranscriberStep.space8` | The spacing above a setup pane header subtitle. |
| `TranscriberPaneHeaderSetupMetrics.titleSize` | `TranscriberStep.text20` | The font size of a setup pane header title. |
| `TranscriberPaneHeaderSetupMetrics.titleTracking` | `-0.6` | The tracking of a setup pane header title. |
| `TranscriberPaneHeaderSetupMetrics.titleLineHeight` | `30` | The line height of a setup pane header title. |
| `TranscriberPaneHeaderSetupMetrics.subtitleSize` | `TranscriberStep.text13` | The font size of a setup pane header subtitle. |
| `TranscriberPaneHeaderSetupMetrics.subtitleLineHeight` | `20` | The line height of a setup pane header subtitle. |
| `paneTitle` | `fontSize 16 px, fontWeight 600` | The paneTitle type role at 16 points with semibold weight. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Components screen: `design-system/components-screen.swift`
- Meeting detail screen: `meeting-detail-view.swift`

### Parts

- [Detail pane](../../organisms/detail-pane/README.md)

### Other files

- Live recording transcript pane file: `live-recording-transcript-pane.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberPaneCrumb` carries `title`, `symbol`, `isCurrentPage` and `open`, with no Equatable conformance.
- The `.setup` style has no caller today. The onboarding view reads `TranscriberPaneHeaderSetupMetrics` directly.
- The Models screen uses local `wrappingPaneHeader` and calls no `TranscriberPaneHeader`.
