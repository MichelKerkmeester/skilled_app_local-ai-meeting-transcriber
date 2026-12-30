# Selection plate

The filled plate behind a selected or hovered keyboard list row.

![Selection plate gallery](selection-plate.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberSelectionPlate` |
| Code | [`list-row.swift`](../../../../native/sources/native-app/design-system/molecules/list-row.swift) |
| Based on | No Untitled UI part, Raycast selected item |
| Made for this app | A plate with no accent colour that stays visible with Increase Contrast. |

## When to use it

### Use it for

- The plate behind a selected or hovered keyboard list row.
- Let `TranscriberListRow`, `TranscriberActionRow` or `TranscriberReorderableRow` paint it. Do not paint a plate by hand.

### Use something else

- A selected chip or control that needs a structural outline: `transcriberSelectionOutline`.
- An editable table cell's own hover and focus chrome: `TranscriberInlineCellState`.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Plate | A rounded rectangle behind the row | No |

- The plate is a plain fill with no line along its top. It never paints at rest.
- `radius` defaults to `cornerMedium`. The list row passes the same 8 points.

## States

| State | What changes |
|---|---|
| Rest | Nothing paints |
| Hover on a page | `backgroundHover` fills the plate |
| Hover on a raised surface | `stateOverlayHover` white overlay fills the plate |
| Selected | `surfaceSelected` fills the plate and wins over hover |
| Selected with Increase Contrast | A 1 point `textLabel` edge joins the fill |

- Disabled is not a state of its own.
- A raised surface is a panel or sheet, where the page hover fill cannot be seen.

## Keyboard and VoiceOver

### Keyboard

- None. The plate takes no interaction.

### VoiceOver

- Decorative and hidden from hit testing and assistive technology. The row that paints it owns the button trait, the selected trait and the focus.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `isSelected` | `Bool` | - | Whether the part stands selected. |
| `isHovering` | `Bool` | `false` | Whether the pointer stands over the plate. |
| `radius` | `CGFloat` | `TranscriberTheme.cornerSelectedRow` | The corner radius in points. |
| `onRaisedSurface` | `Bool` | `false` | True on a raised panel or sheet, where the hover fill of the page cannot be seen, so hover lays the shared white overlay over the surface. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 63 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `topHighlightOpacity` | `0.07` | The white line along the top edge of a raised surface. |
| `TranscriberListMetrics.columnTextSize` | `TranscriberStep.text11` | The point size of a trailing column's text, the metadata face. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `TranscriberListMetrics.dropLineHeight` | `2` | The line that shows where a dragged row would land. |
| `cornerSelectedRow` | `6 px` | The corner of the plate of a selected row. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `stateOverlayHover` | `0.06` | Shared neutral hover and pressed feedback steps for button fills, so every kind moves by the same two amounts. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `TranscriberListMetrics.rowInset` | `TranscriberStep.space10` | The side inset of a list row's content. A row drawn without a plate may pass zero. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `TranscriberListMetrics.rowHeight` | `TranscriberRowHeight.list.height` | The height of a list row. |
| `TranscriberListMetrics.avatarRowHeight` | `TranscriberRowHeight.twoLine.height` | A row carrying an avatar stack grows to leave room for the faces and their hover ring. |
| `TranscriberListMetrics.titleSize` | `TranscriberStep.text13` | The font size of a list row title. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `TranscriberListMetrics.leadingTextWidth` | `56` | The width of the leading text column in a list row. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `TranscriberListMetrics.stackedTitleSize` | `TranscriberStep.text13` | A stacked two-line row title, such as the speaker picker's person name. |
| `TranscriberListMetrics.leastTitleWidth` | `96` | What a one line row keeps of a long title before its folder chip has to leave. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `TranscriberListMetrics.caretHitSize` | `24` | - |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `TranscriberListMetrics.setupSpacing` | `TranscriberStep.space12` | The spacing between setup row parts. |
| `TranscriberListMetrics.setupTextSpacing` | `TranscriberStep.space4` | The spacing between setup row text lines. |
| `calloutSemibold` | `fontSize 13 px, fontWeight 600` | The calloutSemibold type role at 13 points with semibold weight. |
| `TranscriberListMetrics.setupSubtitleSize` | `TranscriberStep.text13` | The font size of a setup row subtitle. |
| `TranscriberListMetrics.setupAccessorySpacing` | `TranscriberStep.space8` | The spacing of setup row accessories. |
| `TranscriberListMetrics.setupHorizontalPadding` | `TranscriberStep.space16` | The horizontal padding of a setup row. |
| `TranscriberListMetrics.setupRowHeight` | `64` | The taller setup row used by the onboarding permission and quick-reference cards. |
| `glyphLarge` | `20 px` | A glyph in headers and sheet titles. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `surfaceMark` | `#454647` | Initials, an icon square and a label on a Mist fill. |
| `TranscriberListMetrics.meterRadius` | `rem(TranscriberStep.corner4)` | The corner radius of a list row meter. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `TranscriberListMetrics.meterMinWidth` | `rem(40)` | The least width of a list row meter. |
| `TranscriberListMetrics.meterHeight` | `rem(6)` | A meter accessory's track and fill, and the trailing columns beside it. |
| `TranscriberListMetrics.setupStatusSpacing` | `TranscriberStep.space4` | The spacing of a setup row status. |
| `TranscriberListMetrics.setupStatusGlyphSize` | `15` | The size of a setup row status glyph. |
| `TranscriberListMetrics.setupStatusSize` | `TranscriberStep.text13` | The font size of setup row status text. |
| `successText` | `#59D499` | Success status labels, legible on cards and success tints. |
| `TranscriberListMetrics.setupActionHeight` | `28` | The height of a setup row action. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `info` | `#56C2FF` | Agent activity on screen and an available update. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `TranscriberListMetrics.iconBoxSide` | `15` | The box a row's leading glyph or swatch stands in. |
| `cornerTiny` | `4 px` | A tiny corner for a small mark. |
| `TranscriberListMetrics.dotSide` | `6` | The live status dot and the slightly wider open ring of an ended one. |
| `TranscriberListMetrics.ringStroke` | `rem(1.5)` | - |
| `TranscriberListMetrics.ringSide` | `7` | The side of a ring accessory in a list row. |
| `calloutMedium` | `fontSize 13 px, fontWeight 500` | The calloutMedium type role at 13 points with medium weight. |
| `TranscriberListMetrics.statWidth` | `rem(32)` | The width of a stat accessory column in a list row. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `TranscriberListMetrics.percentWidth` | `rem(44)` | The width of a percent accessory column in a list row. |
| `recording` | `#FF6363` | Live state, recording dots, waveforms and badges. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Dictionary review screen: `dictionary-review-view.swift`
- Dictionary screen: `dictionary-view.swift`
- Shortcuts screen: `shortcuts-view.swift`

### Parts

- [Action panel](../../organisms/action-panel/README.md)
- [Disclosure](../disclosure/README.md)
- [Editable table](../../organisms/editable-table/README.md)
- [Folder tree row](../../organisms/folder-tree-row/README.md)

### Other files

- Activity list components file: `activity-list-components.swift`
- Dictation feed row file: `dictation-feed-row.swift`
- List components file: `list-components.swift`
- Models list layout file: `models-list-layout.swift`
- Notes block editor file: `notes-block-editor.swift`
- People table file: `people-table.swift`
<!-- component-pages:where-used:end -->
