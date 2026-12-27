<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/molecules/page-bar.md -->
# Page bar

The bar under a page's window title, with the page content at the left and controls at the right.

![Page bar gallery](page-bar.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberPageBar` |
| Code | [`page-bar.swift`](page-bar.swift) |
| Follows | Untitled UI Page headers for a title with supporting text beside its actions |

## When to use it

### Use it for

- One page bar for each page.
- A page title with facts and controls.
- A page opened from a card or row such as Insights ranking, where Back and Escape return the person.

### Use something else

- A page whose place in the folders matters: [Path bar](../../organisms/path-bar/README.md).
- The row that names the action of the Return key: [Action bar](../../organisms/action-bar/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Leading form | The page title, picker title, search field, tabs or crumb | No |
| Controls | The controls the page offers | No |

### Forms

| Form | Left slot | Look |
|---|---|---|
| `title` | `title` and optional `facts` | `paneTitle` 15 points semibold on `textPrimary`, with `caption` facts on `textTertiary` under |
| `button title` | `leading` and `measureTitle` | The leading view owns the title, facts and opening mark. It measures in `title2Semibold` 20 points semibold |
| `search` | `search` and optional `least` | A search field fills what the controls leave, with a least width |
| `tabs` | `tabs`, `selection`, `accessibilityLabel`, `title` and `shortcut` | Tabs fill the height, so the open underline lies on the hairline with no second rule |
| `crumb` | `back`, `title` and `onBack` | A quiet back button with a left caret, a right caret and the page title |

### Shared

- A `listHairline` lies along the foot. A slot not given leaves no gap.
- The title form hides facts whole when they do not fit.
- The controls sit in a `spacing8` row at the trailing edge.

## Sizes

- `default`: 56 points high, a large control with `pageBarInset`, 10 points, over and under it.
- `regular controls`: 48 points high.
- `tabs`: the 36 point tab row.
- The side inset is `spacing20`, 20 points, or the page's `inset`.
- `least` gives the leading slot's least width, 220 points for a search form without one.
- Controls take the regular size.

## States

| State | What changes |
|---|---|
| Rest | The leading slot and controls stand on one middle line over the hairline |
| Narrow | The facts leave first, then the controls take a second line below |

## Behaviour

### Narrow width

- The controls take a second line once a title has less than 240 points. A search field takes it below 220 points and tabs take it below their own width.
- Under tabs the second line stands 10 points lower, clear of the open tab underline.
- The title and search field always stay. A long title ends in an ellipsis.
- Tabs wider than the bar scroll inside with a fade and caret. The open tab stays in sight and nothing moves with an animation.
- Every part exists once, so a search field keeps its caret when the bar takes a second line.

## Keyboard and VoiceOver

### Keyboard

- The tabs keep Left, Right, Home and End.

### VoiceOver

- The bar is a container read from left to right.
- The title is a heading read with its facts, also while they are not drawn. The tooltip holds both.
- In the crumb form the back button reads "Back to <back>". The current crumb is a heading.

## Properties

<!-- component-pages:properties:start -->
<details>
<summary><b>All 15 properties</b></summary>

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

</details>
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 15 tokens</b></summary>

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

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Calendar screen: `calendar-page-view.swift`
- Components screen: `design-system/components-screen.swift`
- Dictionary screen: `dictionary-view.swift`
- Folders screen: `folders-page.swift`
- Insights ranking screen: `insights-ranking-view.swift`
- Insights screen: `insights-view.swift`
- Meeting detail screen: `meeting-detail-view.swift`
- Meeting templates screen: `meeting-templates-view.swift`
- Models screen: `models-view.swift`
- People screen: `people-view.swift`
- Settings screen: `settings-view.swift`
- Shortcuts screen: `shortcuts-view.swift`

### Other files

- Meetings page controls file: `meetings-page-controls.swift`
<!-- component-pages:where-used:end -->
