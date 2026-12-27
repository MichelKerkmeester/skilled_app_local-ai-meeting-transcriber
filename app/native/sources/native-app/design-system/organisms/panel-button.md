# Panel button

The trigger button that opens a Menu panel from a chip, a filter or a bar action, without the visual chrome of a plain label. Tier 1, a single configurable component with a label slot. Follows Untitled UI's Dropdowns for the trigger anatomy and React Aria's MenuTrigger for opening on click, Return or Space and announcing that it opens a menu.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `title` | `String` | - | The title shown. | stored property |
| `sections` | `[TranscriberActionSection]` | - | The panel sections the menu shows. | stored property |
| `kind` | `TranscriberButtonStyle.Kind?` | `nil` | Nil keeps the label's own chrome, as a scope chip draws. A bar action passes its kind so it hovers and presses like the plain buttons beside it. | stored property |
| `face` | `TranscriberTriggerFace?` | `nil` | The face drawn behind a label that has none. It wins over `kind`. | stored property |
| `label` | `() -> Label` | - | The label the caller supplies. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** One slot, the `label`. The label keeps its own look, such as a scope chip, a sort chip or a quiet bar action, and the button adds the hit region, the accessibility label and the Opens a menu hint. The panel opens anchored below the button with the shared Menu panel presentation.

**Variants and sizes.** One axis, `kind`, with the eight `TranscriberButtonStyle.Kind` values. Nil keeps the label's own chrome, such as a chip, and a bar action passes `.quiet` so it hovers and presses like the plain buttons beside it. `face` draws the face behind a label that has none and wins over `kind`. The size follows the label and the shared control height.

**States.** Rest, hover, pressed, focused, open and disabled come from the wrapped label and button style. While the panel is open the panel draws over the anchor. Disabled follows the label's own disabled drawing.

## Tokens

<!-- component-pages:tokens:start -->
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
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `defaultAccent` | `#E6E6E6` | The neutral Mist fill of primary actions and selection. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `TranscriberMenuChipMetrics.contentSpacing` | `TranscriberTheme.spacing3` | The spacing between menu chip content parts. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `TranscriberMenuChipMetrics.height` | `rem(16)` | The height of a menu chip label. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Maps to the WAI-ARIA menu button through React Aria's MenuTrigger contract. A click, Return or Space opens the Menu panel, and the panel owns its arrows, type-to-select, Return and Escape. VoiceOver reads the title as a button with the hint Opens a menu. The chip or bar label keeps its own text and is not hidden.

**Usage.**

- Use it for a filter chip, sort chip or bar action that opens the Menu panel.
- Use `TranscriberMenuButton` for a plain text pull-down with a chevron and `TranscriberPopUpButton` for a closed choice control.
- Render a scope chip inside it rather than using a bare chip label as a click target.

## Where it is used

<!-- component-pages:where-used:start -->
- No caller outside its own file.
<!-- component-pages:where-used:end -->

## Gallery

![Panel button gallery](../../../../../assets/screenshots/components/dark/panel-button.png)

Swift: `TranscriberPanelButton(title:sections:kind:face:label:)` in `item-context-menu.swift`.

## Source

- [`item-context-menu.swift`](item-context-menu.swift)
