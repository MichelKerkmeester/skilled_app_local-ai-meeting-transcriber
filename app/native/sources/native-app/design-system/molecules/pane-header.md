# Pane header

The top of a detail pane, a main-window page, a full-width library page or an onboarding view. The pane row has an icon glyph, title, optional subtitle, accessory and trailing control. Setup has the leading view, title and optional subtitle. The shared breadcrumb bar has back and forward history, the crumb trail and trailing accessories. Tier 1, a single component with two styles and a full-width page header form. Follows Untitled UI's Page headers and breadcrumbs for the slot order and keeps the app's `paneTitle` role for panes.

## Properties

<!-- component-pages:properties:start -->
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
| `subtitleLines` | `Int` | `1` | The lines a pane's subtitle may take, more than one for facts that must stay whole. | init |
| `titleFont` | `Font?` | `nil` | The title's type when a pane needs a step above the shared `paneTitle`, or nil for it. A host that sets this also sets `titleSize`, the line box the larger title stands in. | init |
| `titleSize` | `CGFloat` | `15` | The title size in points, when the caller names one. | init |
| `leading` | `() -> Leading` | - | The leading content the caller supplies. | init |
| `accessory` | `() -> Accessory` | - | The trailing accessory the caller supplies. | init |
| `crumbs` | `[TranscriberPaneCrumb]` | - | When set, the header draws the shared breadcrumb form: history buttons, the crumb trail and the trailing accessory on one bar above a hairline. | extension init |
| `canGoBack` | `Bool` | `true` | Whether the pane can go back. | extension init |
| `canGoForward` | `Bool` | `false` | Whether the pane can go forward. | extension init |
| `onBack` | `() -> Void` | `{}` | Called when the reader goes back. | extension init |
| `onForward` | `() -> Void` | `{}` | Called when the reader goes forward. | extension init |
<!-- component-pages:properties:end -->

**Anatomy.** The pane row draws the leading icon, title block, optional accessory and optional trailing view. The fixed-height branch adds `fixedHeight`, `horizontalInset`, `showsBottomHairline` and `combinesAccessibility`. Setup draws only `leading`, the title and the optional subtitle. In the `pane` style the title is `paneTitle` at 15 point semibold with the header trait and a compact line box, and the subtitle is 12 point regular under it, one line in the tertiary ink by default. In the `setup` style the title is 24 point semibold at 30 point line height with -0.6 point tracking and the subtitle is 14 point regular at 20 point line height in `textSecondary`, 8 points below the title. `accessory` and `trailing` belong to the pane row. The accessory sits beside the title, such as a Recommended badge, and the trailing view sits at the far end of a full-width page header, such as a status chip or a primary button, separated from the title by an 8 point minimum gap. The leading icon sits beside the title at the pane's optical size, such as the 20 point page icon. `titleBottomPadding` also belongs to the pane row. Setup uses `spacing`, `titleInk` and `subtitleInk` but ignores `accessory`, `trailing`, `titleBottomPadding`, `fixedHeight`, `horizontalInset`, `showsBottomHairline` and `combinesAccessibility`. Breadcrumb form: back and forward history buttons, the crumb trail with a glyph and label per crumb, a separator between crumbs and the trailing accessory on one 55 point bar above a `listHairline` rule.

**Variants and sizes.** Axis `style` has `pane` and `setup`. The pane row reads `titleInk`, `subtitleInk`, `spacing` and `titleBottomPadding` with the `paneTitle` role, and `titleInk` picks `textPrimary` or `textTertiary` for an unavailable item. Setup reads only `spacing`, `titleInk` and `subtitleInk` from those inputs. A pane header uses its natural height for a detail pane. The full-width page header takes `fixedHeight`, `horizontalInset` and `showsBottomHairline` true for the hairline along the bottom edge. No screen passes `TranscriberPaneHeaderMetrics.pageHeight` at 55 points or `TranscriberPageGrid.gutter` at 24 points: the live transcript pane and the meeting notes pane draw the fixed-height form with `MeetingPageMetrics.paneHeaderHeight` or `paneHeaderNarrowHeight` and their own inset, both with the bottom hairline. The breadcrumb form takes `crumbs` of `TranscriberPaneCrumb`, each crumb before the current page carrying an `open` action that draws it as a link, `canGoBack`, `canGoForward`, `onBack` and `onForward`, with 12 point medium `textSecondary` crumbs, a 13 point semibold `textPrimary` current crumb and a 12 point accessory row.

**States.** Rest only. A pane header is static. Its leading view, accessory or trailing slot may draw its own state, such as a disabled trailing button, and an unavailable item dims its title through `titleInk`.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing20` | `20 px` | A gap or inset of 20 points on the shared spacing scale. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `glyphMicro` | `10 px` | A glyph inside a chip or a metadata mark. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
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
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `TranscriberPaneHeaderMetrics.currentCrumbSize` | `TranscriberStep.text13` | The font size of the current pane header crumb. |
| `TranscriberPaneHeaderMetrics.crumbSize` | `TranscriberStep.text12` | The font size of a pane header crumb. |
| `TranscriberPaneHeaderMetrics.historyButtonSize` | `TranscriberTheme.controlHeight` | The size of a pane header history button. |
| `TranscriberPaneHeaderSetupMetrics.subtitleSpacing` | `TranscriberStep.space8` | The spacing above a setup pane header subtitle. |
| `TranscriberPaneHeaderSetupMetrics.titleSize` | `TranscriberStep.text24` | The font size of a setup pane header title. |
| `TranscriberPaneHeaderSetupMetrics.titleTracking` | `-0.6` | The tracking of a setup pane header title. |
| `TranscriberPaneHeaderSetupMetrics.titleLineHeight` | `30` | The line height of a setup pane header title. |
| `TranscriberPaneHeaderSetupMetrics.subtitleSize` | `TranscriberStep.text14` | The font size of a setup pane header subtitle. |
| `TranscriberPaneHeaderSetupMetrics.subtitleLineHeight` | `20` | The line height of a setup pane header subtitle. |
| `paneTitle` | `fontSize 15 px, fontWeight 600` | The paneTitle type role at 15 points with semibold weight. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** No widget pattern. The title carries the header trait so VoiceOver can jump to it. The leading glyph is hidden unless its own view exposes a label. The subtitle is read after the title. In the breadcrumb form the history buttons are labelled Back and Forward, are disabled when no history exists and keep the shared focus ring, and every trailing accessory keeps its own label. A full-width page header combines its children into one header element by default, and `combinesAccessibility: false` keeps a trailing button separately focusable while the header row keeps the header trait.

**Usage.**

- Use the `pane` style for the live-transcript and meeting-notes headers. Models detail uses its local `wrappingPaneHeader` so the title, subtitle and Recommended badge can wrap. No Models screen calls `TranscriberPaneHeader`.
- Use the `setup` style at the top of an onboarding view: 24 over 14 heading with a 32 point gap to the content.
- Use `TranscriberPathBar`, which has its own component page, for a main-window page that names its origin list and open page. No screen draws the breadcrumb form.
- Use `TranscriberListSectionHeader` inside a list and `PageHeader` at the top of a whole page.
- Pass the item's status through `titleInk` instead of a local styled Text.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 1 mention.
- `app/native/sources/native-app/design-system/organisms/detail-pane.swift`: Detail pane (design-system/organisms/detail-pane.md), 1 mention.
- `app/native/sources/native-app/live-recording-transcript-pane.swift`: Live recording transcript pane file, 1 mention.
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Pane header gallery](../../../../../assets/screenshots/components/dark/pane-header.png)

Swift: `TranscriberPaneHeader(title:subtitle:titleInk:subtitleInk:spacing:titleBottomPadding:style:fixedHeight:horizontalInset:showsBottomHairline:combinesAccessibility:trailing:subtitleLines:titleFont:titleSize:leading:accessory:)` and `TranscriberPaneHeader(crumbs:canGoBack:canGoForward:onBack:onForward:accessory:)` in `design-system/molecules/pane-header.swift`. The `pane` style reads `titleFont` and `titleSize` when a host passes them, and the shared `paneTitle` role at 15 points otherwise.

## Source

- [`pane-header.swift`](pane-header.swift)
