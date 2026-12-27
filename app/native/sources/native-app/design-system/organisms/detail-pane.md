# Detail pane

The pane at the trailing side of a page for the chosen item: its title, titled sections that scroll and actions that stay at the foot. Tier 1, a single container component. Follows Untitled UI's Slideout menus for the heading, scrolling content and action footer, without their overlay.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `title` | `String?` | - | The title shown. | extension init |
| `facts` | `String?` | `nil` | The facts line the part shows, when one stands. | extension init |
| `badge` | `String?` | `nil` | A short word beside the title that says what kind of item it is. | extension init |
| `storedWidth` | `CGFloat?` | `nil` | The width on screen a host stored. Nil takes the fluid side panel width of the page. | extension init |
| `actions` | `[TranscriberDetailPaneAction]` | `[]` | The actions the part offers. | extension init |
| `onClose` | `(() -> Void)?` | `nil` | Called when the reader closes the part. | extension init |
| `headAccessory` | `AnyView?` | `nil` | A control at the trailing end of the title line, such as the Play button of a proof pane. It stands before the close button. | extension init |
| `titleFont` | `Font?` | `nil` | The title's type and size when this pane needs a step above the shared pane title. Nil and 15 keep the shared title every other pane reads. | extension init |
| `titleSize` | `CGFloat` | `TranscriberStep.text15` | The title size in points, when the caller names one. | extension init |
| `content` | `() -> Content` | - | A row that stays under the title, such as the tabs of the pane. | extension init |
| `empty` | `() -> Empty` | - | A row that stays under the title, such as the tabs of the pane. | extension init |
| `ownFoot` | `AnyView?` | `nil` | A foot of the host's own in place of the actions, for a tab that sets a line of words beside its button. | stored property |
| `leading` | `() -> Leading` | - | A face or a glyph before the title. | stored property |
| `top` | `() -> Top` | - | A row that stays under the title, such as the tabs of the pane. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots in drawing order: an optional `leading` face or glyph, the `title` with its line of `facts` through the Pane header, an optional `badge` beside the title, an optional `headAccessory` control at the trailing end of the title line, an optional `close` button after it, an optional `top` row such as tabs, the scrolling `content` made of sections, and the `actions`, or an `ownFoot` in their place that sets a line of words beside its button. The trailing controls stand on the middle line of the face and the title block, and the top row stands 4 points under the head, and a pane without one leaves no gap. A section holds a title in `calloutMedium`, an optional count and an optional fact at its end. The pane stands on `backgroundRaised` with a `surfaceBorder` hairline along its leading edge.

**Variants and sizes.** One form at full height. The width is the `sidePanel` length, 284 to 344 points at 30 percent of the page, or the width a host stored. Insets are 20 points, sections stand 20 points apart and a section's parts 8. The actions share one width at the regular size. A host whose item name is drawn a step larger than the shared pane title passes `titleFont` and `titleSize` for its own pane only, such as the Dictionary word pane at 20 point semibold, and every other pane keeps the shared title.

**States.** An item is chosen, or nothing is, and then the pane shows the `empty` state of its host. Long content scrolls between the title and the actions. The host folds the pane away on a narrow page.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `sidePanel` | `.fluid(TranscriberFluidLength.sidePanel)` | A preview, rail or inspector beside the page. |
| `spacing20` | `20 px` | A gap or inset of 20 points on the shared spacing scale. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `TranscriberDetailPaneMetrics.topHeightTolerance` | `0.5` | A height change under half a point redraws the head for no visible gain. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `calloutMedium` | `fontSize 13 px, fontWeight 500` | The calloutMedium type role at 13 points with medium weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The pane is one contained region labelled by its title. The title and every section title are headings. Escape and the selection belong to the host. The leading edge takes no clicks, so a host can lay a resize edge over it.

**Usage.**

- Use it beside a list or a table for the item that is chosen there.
- Use the Side panel for settings that belong to the whole surface.
- Use `TranscriberDetailSection` for every part of the content.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/calendar-detail-pane.swift`: Calendar detail pane file, 3 mentions.
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 1 mention.
- `app/native/sources/native-app/dictionary-word-detail-view.swift`: Dictionary word detail screen, 1 mention.
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, 1 mention.
- `app/native/sources/native-app/meeting-notes-outline.swift`: Meeting notes outline file, 1 mention.
- `app/native/sources/native-app/meetings-timeline-view.swift`: Meetings timeline screen, 1 mention.
- `app/native/sources/native-app/person-card-view.swift`: Person card screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Detail pane gallery](../../../../../assets/screenshots/components/dark/detail-pane.png)

Swift: `TranscriberDetailPane(title:facts:badge:storedWidth:actions:onClose:headAccessory:ownFoot:titleFont:titleSize:leading:top:content:empty:)` in `detail-pane.swift`.

## Source

- [`detail-pane.swift`](detail-pane.swift)
