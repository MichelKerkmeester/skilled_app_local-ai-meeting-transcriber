# Pull-down button

A button that opens the Menu panel List variant below itself on click, Return or Space, with a trailing chevron. Tier 1, a single component. Follows Untitled UI's Dropdown and React Aria's MenuTrigger.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `itemID` | `String` | - | The registry id the panel opens by. Unique in the window. | stored property |
| `title` | `String` | - | The title shown. | stored property |
| `sections` | `[TranscriberActionSection]` | - | The panel sections the menu shows. | stored property |
| `kind` | `TranscriberButtonStyle.Kind` | `.quiet` | The button kind the part takes. | stored property |
| `keepsSectionTitles` | `Bool` | `true` | Whether section titles stay visible in the menu. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots: label and indicator. The label is the fixed title text in the shared chip menu label at 12 point medium. The indicator is a `caretDown` at 12 points in `textSecondary`, or `textTertiary` while disabled. The `.transcriberMenuButton` modifier wraps any custom label, `TranscriberMenuTrigger` is the generic form, and this button is the plain text label in a button kind. The button opens the anchored Menu panel under its frame and through `TranscriberMenuPanelHost`, below the trigger with left edges aligned, a 4 point gap and the trigger width as the floor, flipping above when there is no room.

**Variants and sizes.** One axis, `kind`, with the eight button kinds, default quiet. `title` names the panel and VoiceOver, `sections` holds the commands, `keepsSectionTitles` keeps group headings.

**States.** Rest, hover, pressed, focused, open and disabled. The quiet kind draws only its chip face, which stays filled while the panel is open, and the other kinds draw their button style. Down opens the panel while focused.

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

**Keyboard and accessibility.** Native button with the hint that it opens a menu, mapping to the WAI-ARIA menu button. Space, Return or Down opens the panel, Escape closes it. VoiceOver reads the title and the menu panel exposes the menu role tree as a real accessibility menu through `TranscriberMenuPanelAccessibilityView`.

**Usage.**

- Use it for a pull-down with a fixed text title such as Start from a starter.
- Use `TranscriberMenuTrigger` for a label that shows a current value, with `variant: .listWithField` for a long list that needs a filter field, and `TranscriberPopUpButton` for a settings value picker.
- Never use a native SwiftUI `Menu`.

## Where it is used

<!-- component-pages:where-used:start -->
- No caller outside its own file.
<!-- component-pages:where-used:end -->

## Gallery

![Pull-down button gallery](../../../../../assets/screenshots/components/dark/pull-down-button.png)

Swift: `TranscriberMenuButton(itemID:title:sections:kind:keepsSectionTitles:)` in `item-context-menu.swift`.

## Source

- [`item-context-menu.swift`](item-context-menu.swift)
