# Panel button

The trigger that opens a Menu panel from a chip, a filter or a bar action.

![Panel button gallery](panel-button.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `TranscriberPanelButton` |
| Code | [`item-context-menu.swift`](../../../../native/sources/native-app/design-system/organisms/item-context-menu.swift) |
| Based on | [Untitled UI dropdowns](https://www.untitledui.com/react/components/dropdowns), with React Aria MenuTrigger |
| Made for this app | A menu button for the app's panel. No page uses it (lane ds list). |

## When to use it

### Use it for

- Any chip or bar action that opens the Menu panel.

### Use something else

- A plain text pull-down with a chevron: `TranscriberMenuButton`.
- A closed choice control: [Pop-up button](../pop-up-button/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| `label` | The caller's label, such as a scope chip or quiet bar action | No |

- The button adds the hit region and the accessibility label.
- The panel opens anchored below the button with the shared Menu panel presentation.
- The size follows the label and the shared control height.

## Variants

### Kind

| Value | Looks like | Use it for |
|---|---|---|
| `primary` | `surfaceSelected` fill with `textPrimary` content and the strong edge | The main action |
| `recording` | `recordingFill` with dark ink | A labelled stop or record action |
| `secondary` | `surfacePrimary` fill with a border | A neutral action |
| `raised` | `backgroundRaised` fill with a border | A field-like launcher |
| `tinted` | Accent tint with `accentText` content | A light accent action |
| `destructive` | Neutral border and red text, red tint on hover | A destructive action |
| `destructiveTinted` | Red tint at rest with red text | A destructive action with tint |
| `quiet` | No resting chrome, hover and press add a neutral fill | A label that keeps its foreground |

## States

- Rest, hover, pressed, focused and open come from the wrapped label and button style.
- Disabled follows the label's own disabled drawing.
- While the panel is open, the panel draws over the anchor.

## Keyboard and VoiceOver

### Keyboard

- It maps to the WAI-ARIA menu button, as React Aria MenuTrigger does.
- A click, Return or Space opens the Menu panel.
- The panel owns its arrows, type-to-select, Return and Escape.

### VoiceOver

- The trigger reads the title as a button with the hint Opens a menu.
- The chip or bar label keeps its own text and is not hidden.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `title` | `String` | - | The title shown. |
| `sections` | `[TranscriberActionSection]` | - | The panel sections the menu shows. |
| `kind` | `TranscriberButtonStyle.Kind?` | `nil` | Nil keeps the label's own chrome, as a scope chip draws. A bar action passes its kind so it hovers and presses like the plain buttons beside it. |
| `face` | `TranscriberTriggerFace?` | `nil` | The face drawn behind a label that has none. It wins over `kind`. |
| `label` | `() -> Label` | - | The label the caller supplies. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 24 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `TranscriberListMetrics.actionPanelWidth` | `330` | The action panel's own numbers, shared by the panel and the anchored menu placement so the measured panel and its placement cannot drift apart. |
| `TranscriberListMetrics.actionPanelMaxHeight` | `actionPanelSearchHeight + actionPanelHairline + actionPanelScrollCap` | The most height of an action panel. |
| `TranscriberListMetrics.minimumActionPanelListHeight` | `96` | The shortest a bounded command list may become while its filter and footer stay visible. |
| `TranscriberListMetrics.actionPanelSearchHeight` | `34` | The height of the action panel search field. |
| `TranscriberListMetrics.actionPanelHairline` | `1` | The hairline width in an action panel. |
| `TranscriberListMetrics.actionPanelNoticeHeight` | `76` | The notice part above the list before it is measured: a two-line callout and its margins. |
| `TranscriberListMetrics.actionPanelPreviewHeight` | `58` | The preview part under the list before it is measured: two lines of text and padding. |
| `TranscriberListMetrics.actionPanelPadding` | `TranscriberStep.space6` | The padding inside an action panel. |
| `cornerMenuRow` | `6 px` | The corner of a row of a menu. |
| `defaultAccent` | `#E6E6E6` | The neutral Mist step. Selection marks, tints, links and search marks derive from it. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `TranscriberMenuChipMetrics.contentSpacing` | `TranscriberTheme.spacing3` | The spacing between menu chip content parts. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `TranscriberMenuChipMetrics.height` | `rem(16)` | The height of a menu chip label. |
| `cornerMenu` | `8 px` | The corner of a menu and the command panel. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
- No caller outside its own file.
<!-- component-pages:where-used:end -->

## Notes for engineers

- Render a scope chip inside it rather than using a bare chip label as a click target.
