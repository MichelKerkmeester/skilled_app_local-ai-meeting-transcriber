# Detail pane

The pane at the trailing side of a page for the chosen item and its actions.

![Detail pane gallery](detail-pane.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `TranscriberDetailPane` |
| Code | [`detail-pane.swift`](../../../../native/sources/native-app/design-system/organisms/detail-pane.swift) |
| Based on | [Untitled UI slideout menus](https://www.untitledui.com/react/components/slideout-menus) |
| Made for this app | A pane beside the list that never covers it. |

## When to use it

### Use it for

- Beside a list or a table, for the item chosen there.
- Every part of the content through `TranscriberDetailSection`.

### Use something else

- Settings that belong to the whole surface: [Side panel](../side-panel/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Leading | A face or glyph before the title | Yes |
| Title | The pane title with its line of facts | No |
| Title field | A field in the title place while the pane edits | Yes |
| Badge | A short word beside the title naming the item kind | Yes |
| Head accessory | A control at the trailing end of the title line | Yes |
| Close | A close button after the head accessory | Yes |
| Top | A row under the title, such as the tabs of the pane | Yes |
| Content | A scrolling stack of sections | No |
| Actions | Buttons of one width at the foot, or at their own widths under the facts with `actionsAtTop` | Yes |
| Own foot | A host foot in place of actions, with words beside its button | Yes |
| Foot rule | A hairline above the own foot, in closer insets, with `footRule` | Yes |
| Empty | The host's empty state with nothing chosen | Yes |

- One form at full height.
- Trailing controls stand on the title line, so the facts under them take the full width of the head. The line of facts wraps whole, however long.
- The top row stands 4 points under the head. No top row leaves no gap.
- A section holds a `calloutMedium` title, an optional count and an optional fact at its end. A section of plain rows may pass `quietHeading` for the quiet header step.
- The pane stands on the page background `backgroundBase` with a `surfaceBorder` hairline along its leading edge, also while it covers the page.
- A host that stands the pane under its own column passes `standsBelow`. The pane then has no hairline and no side padding, so its words stand on the column's edge.
- A host that gives the pane its width, ground and edge passes `fillsHost`, and the pane draws none of the three. The right panel of the new Calendar page does.
- A host whose item name is drawn a step larger passes `titleFont` and `titleSize` for its own pane only. The Dictionary word pane uses 20 point semibold, and every other pane keeps the shared title.

## Sizes

- The pane takes the `sidePanel` fluid length, 284 to 344 points at 30 percent of the page. A host may pass a stored width.
- Insets are 20 points, sections 24 apart and a section's parts 8. `titleGap` sets the room under the title line.
- Actions share one width at the regular size. With `actionsAtTop` each action stands at its own width under the facts and no foot stands.

## States

| State | What changes |
|---|---|
| Item chosen | Title, facts, content and actions show. |
| Nothing chosen | The host's empty state shows. |
| Long content | Content scrolls between the title and actions. |
| Actions at the top | The main action stands under the facts and the content scrolls under it. |
| Narrow page | The host folds the pane away. |

## Keyboard and VoiceOver

### Keyboard

- Escape and the selection belong to the host.
- The leading edge takes no clicks, so a host can lay a resize edge over it.

### VoiceOver

- The pane is a contained region labelled by its title, or Details when empty.
- The title and every section title are headings.

## Properties

<!-- component-pages:properties:start -->
<details>
<summary><b>All 20 properties</b></summary>

| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `title` | `String?` | - | The title shown. | extension init |
| `facts` | `String?` | `nil` | The facts line the part shows, when one stands. | extension init |
| `badge` | `String?` | `nil` | A short word beside the title that says what kind of item it is. | extension init |
| `storedWidth` | `CGFloat?` | `nil` | The width on screen a host stored. Nil takes the fluid side panel width of the page. | extension init |
| `standsBelow` | `Bool` | `false` | True for a pane under the page's own column instead of beside it: no rule at its side and no side padding, so its words stand on the column's edge. | extension init |
| `actions` | `[TranscriberDetailPaneAction]` | `[]` | The actions the part offers. | extension init |
| `actionsAtTop` | `Bool` | `false` | True stands the actions under the facts at the top, each at its own width, in place of the shared foot, so a pane whose main action belongs at the top needs no foot. | extension init |
| `onClose` | `(() -> Void)?` | `nil` | Called when the reader closes the part. | extension init |
| `headAccessory` | `AnyView?` | `nil` | A control at the trailing end of the title line, such as the Play button of a proof pane. It stands before the close button. | extension init |
| `titleFont` | `Font?` | `nil` | The title's type and size when this pane needs a step above the shared pane title. Nil and 15 keep the shared title every other pane reads. | extension init |
| `titleSize` | `CGFloat` | `TranscriberStep.text16` | The title size in points, when the caller names one. | extension init |
| `titleField` | `AnyView?` | `nil` | A field in the title place while the pane edits, in place of the title words. | extension init |
| `content` | `() -> Content` | - | A row that stays under the title, such as the tabs of the pane. | extension init |
| `empty` | `() -> Empty` | - | A row that stays under the title, such as the tabs of the pane. | extension init |
| `titleGap` | `CGFloat` | `TranscriberStep.space2` | The room between the title line, with its controls, and the facts under it. | stored property |
| `ownFoot` | `AnyView?` | `nil` | A foot of the host's own in place of the actions, for a tab that sets a line of words beside its button. | stored property |
| `fillsHost` | `Bool` | `false` | True where the host gives the pane its width, its ground and its edge, so the pane draws none of the three. | stored property |
| `footRule` | `Bool` | `false` | Draws a hairline across the pane above the host's own foot, in closer insets. | stored property |
| `leading` | `() -> Leading` | - | A face or a glyph before the title. | stored property |
| `top` | `() -> Top` | - | A row that stays under the title, such as the tabs of the pane. | stored property |

</details>
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 14 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `sidePanel` | `.fluid(TranscriberFluidLength.sidePanel)` | A preview, rail or inspector beside the page. |
| `spacing24` | `24 px` | A gap or inset of 24 points on the shared spacing scale. |
| `spacing20` | `20 px` | A gap or inset of 20 points on the shared spacing scale. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `TranscriberDetailPaneMetrics.topHeightTolerance` | `0.5` | A height change under half a point redraws the head for no visible gain. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `sectionHeading` | `fontSize 13 px, fontWeight 600` | The sectionHeading type role at 13 points with semibold weight. |
| `calloutMedium` | `fontSize 13 px, fontWeight 500` | The calloutMedium type role at 13 points with medium weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Calendar screen panel screen: `calendar-screen-panel-view.swift`
- Components screen: `design-system/components-screen.swift`
- Dictionary word detail screen: `dictionary-word-detail-view.swift`
- Meeting detail screen: `meeting-detail-view.swift`
- Person card screen: `person-card-view.swift`

### Other files

- Calendar detail pane file: `calendar-detail-pane.swift`
- Meeting notes outline file: `meeting-notes-outline.swift`
<!-- component-pages:where-used:end -->
