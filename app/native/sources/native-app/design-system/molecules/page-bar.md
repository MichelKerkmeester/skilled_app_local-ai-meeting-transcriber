# Page bar

The one bar under the window title of a page: what the page shows at the left and its controls at the right, on one middle line over a hairline. Tier 1, a single component with four forms. Follows Untitled UI's Page headers for a title with supporting text beside its actions.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `back` | `String` | - | The place the back button names. | extension init |
| `title` | `String` | - | The title shown. | extension init |
| `onBack` | `() -> Void` | - | Called when the reader goes back. | extension init |
| `controls` | `() -> Controls` | - | The controls the caller supplies. | extension init |
| `facts` | `String?` | `nil` | The facts line the part shows, when one stands. | extension init |
| `inset` | `CGFloat?` | `nil` | The inset in points the caller passes. | extension init |
| `height` | `CGFloat` | `TranscriberPageGrid.pageBarHeight` | The height in points the caller passes. | extension init |
| `measureTitle` | `String` | - | The title width the controls count against. | extension init |
| `leading` | `() -> Leading` | - | The leading content the caller supplies. | extension init |
| `least` | `CGFloat?` | `nil` | The least width of the part at the left, in points, when the caller names one. | extension init |
| `search` | `() -> Leading` | - | The search field the caller supplies. | extension init |
| `tabs` | `[Option]` | - | The tabs the part lays out. | extension init |
| `selection` | `Binding<Option>` | - | The chosen value, held by the caller. | extension init |
| `accessibilityLabel` | `String` | - | The spoken name for the part. | extension init |
| `shortcut` | `(Option) -> TranscriberShortcut?` | `{ _ in nil }` | The keyboard shortcut for the part. | extension init |
<!-- component-pages:properties:end -->

**Anatomy.** Slots in drawing order: the `title` in the `paneTitle` role on `textPrimary` with its line of `facts` in `caption` on `textTertiary` under it, or a title that opens a picker under the bar in the button title form in the `title2Semibold` role, or the `search` field, or the `tabs` of the page, or the `crumb`: a quiet button back to the page a page inside a page was opened from, a caret and the name of the page itself. Then the `controls`. A `listHairline` lies along the foot. A slot that is not given leaves no gap. The crumb form is for a page opened from a card or a row, such as the Insights ranking, where Back and Escape return to the place the person came from.

**Variants and sizes.** The height is 56 points, which is a large control with 10 points over and under it, unless a caller takes a lower step with `height`: a bar that holds only regular controls takes 48 points, and a tabs bar takes the 36 point tab row. The side inset is 20 points, or the `inset` a page gives so the bar lines up with its page edges. A search field takes the second line once it has less than the `least` width the page gives, 220 points without one. Controls take the regular size. The tabs fill the height, so the underline of the open tab lies on the hairline and there is no second rule.

**States.** Rest and narrow. In a narrow window the facts leave first, whole. Then the controls take a second line, once a title has less than 240 points, a search field less than 220 or the tabs less than their own width. Under tabs that line stands 10 points lower, clear of the underline of the open tab. The title and the field always stay, and a title that is still too long ends in an ellipsis. Tabs that are wider than the whole bar scroll inside it, with a fade and a caret where more follow, and the open tab stays in sight. Nothing moves with an animation.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `pageBarHeight` | `56 px` | The height of the page bar with its inset over and under a large control. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `pageBarInset` | `10 px` | The room over and under a large control in the page bar, and the height that makes. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing20` | `20 px` | A gap or inset of 20 points on the shared spacing scale. |
| `paneTitle` | `fontSize 15 px, fontWeight 600` | The paneTitle type role at 15 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `TranscriberPageBarMetrics.titleMinimum` | `240` | A long title gives up its end down to this width before the controls leave the line. |
| `title2Semibold` | `fontSize 20 px, fontWeight 600` | The title2Semibold type role at 20 points with semibold weight. |
| `TranscriberPageBarMetrics.searchMinimum` | `220` | The narrowest search field that still shows a query beside the controls. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The bar is a container read from left to right. The title is a heading that VoiceOver reads with its facts, also while the facts are not drawn, and the tooltip holds both. The tabs keep Left, Right, Home and End. Every part exists once, so a field keeps its caret when the bar takes a second line.

**Usage.**

- Use one page bar for each page.
- Use the Path bar where the place of a page in the folders matters.
- Use the Action bar for the row that names the action of the Return key.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/calendar-page-view.swift`: Calendar screen, 1 mention.
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 2 mentions.
- `app/native/sources/native-app/dictionary-view.swift`: Dictionary screen, 1 mention.
- `app/native/sources/native-app/folders-page.swift`: Folders screen, 1 mention.
- `app/native/sources/native-app/insights-ranking-view.swift`: Insights ranking screen, 1 mention.
- `app/native/sources/native-app/insights-view.swift`: Insights screen, 1 mention.
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, 2 mentions.
- `app/native/sources/native-app/meeting-templates-view.swift`: Meeting templates screen, 2 mentions.
- `app/native/sources/native-app/meetings-page-controls.swift`: Meetings page controls file, 1 mention.
- `app/native/sources/native-app/models-view.swift`: Models screen, 1 mention.
- `app/native/sources/native-app/people-view.swift`: People screen, 1 mention.
- `app/native/sources/native-app/settings-view.swift`: Settings screen, 1 mention.
- `app/native/sources/native-app/shortcuts-view.swift`: Shortcuts screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Page bar gallery](../../../../../assets/screenshots/components/dark/page-bar.png)

Swift: `TranscriberPageBar(title:facts:inset:controls:)`, `TranscriberPageBar(measureTitle:inset:leading:controls:)`, `TranscriberPageBar(search:controls:)`, `TranscriberPageBar(tabs:selection:accessibilityLabel:title:shortcut:controls:)` and `TranscriberPageBar(back:title:onBack:controls:)` in `page-bar.swift`. The leading view of the button title form owns the title, its facts and the mark that it opens, and its measure reads the title in that role.

## Source

- [`page-bar.swift`](page-bar.swift)
