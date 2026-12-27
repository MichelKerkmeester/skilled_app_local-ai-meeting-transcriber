# Selection plate

The filled plate behind a selected or hovered keyboard list row. Tier 1, a single component. Follows Raycast's selected item plate.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `isSelected` | `Bool` | - | Whether the part stands selected. | stored property |
| `isHovering` | `Bool` | `false` | Whether the pointer stands over the plate. | stored property |
| `radius` | `CGFloat` | `TranscriberTheme.cornerMedium` | The corner radius in points. | stored property |
| `onRaisedSurface` | `Bool` | `false` | True on a raised panel or sheet, where the hover fill of the page cannot be seen, so hover lays the shared white overlay over the surface. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** One slot, the plate shape behind the row. Selected rows draw a `surfaceSelected` rounded rectangle, a plain fill with no line along its top. Hovered unselected rows draw `backgroundHover`. The plate never paints at rest.

**Variants and sizes.** No variant axis. `radius` defaults to `cornerMedium`, and `TranscriberListRow` passes the same 8 points. `isSelected` and `isHovering` choose the state, and `onRaisedSurface` picks the hover of a panel or sheet.

**States.** Rest, hover and selected. Hover uses `backgroundHover` on the page and the `stateOverlayHover` white overlay on a raised surface, where the page fill cannot be seen. Selected uses `surfaceSelected` alone, and a one point `textSecondary` edge under Increase Contrast. Disabled is not a state.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `topHighlightOpacity` | `0.07` | The white line along the top edge of a raised surface. |
| `TranscriberListMetrics.columnTextSize` | `TranscriberStep.text11` | The point size of a trailing column's text, the metadata face. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `TranscriberListMetrics.dropLineHeight` | `2` | The line that shows where a dragged row would land. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `surfaceSelected` | `#26221F` | The plate of a selected row. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `stateOverlayHover` | `0.06` | Shared neutral hover and pressed feedback steps for button fills, so every kind moves by the same two amounts. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `TranscriberListMetrics.rowInset` | `TranscriberStep.space10` | The side inset of a list row's content. A row drawn without a plate may pass zero. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `TranscriberListMetrics.rowHeight` | `TranscriberRowHeight.list.height` | The height of a list row. |
| `TranscriberListMetrics.avatarRowHeight` | `TranscriberRowHeight.twoLine.height` | A row carrying an avatar stack grows to leave room for the faces and their hover ring. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `TranscriberListMetrics.leadingTextWidth` | `56` | The width of the leading text column in a list row. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `TranscriberListMetrics.stackedTitleSize` | `TranscriberStep.text14` | A stacked two-line row title, such as the speaker picker's person name. |
| `TranscriberListMetrics.titleSize` | `TranscriberStep.text13` | The font size of a list row title. |
| `TranscriberListMetrics.leastTitleWidth` | `96` | What a one line row keeps of a long title before its folder chip has to leave. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `TranscriberListMetrics.caretHitSize` | `24` | - |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `TranscriberListMetrics.setupSpacing` | `TranscriberStep.space12` | The spacing between setup row parts. |
| `TranscriberListMetrics.setupTextSpacing` | `4` | The spacing between setup row text lines. |
| `calloutSemibold` | `fontSize 13 px, fontWeight 600` | The calloutSemibold type role at 13 points with semibold weight. |
| `TranscriberListMetrics.setupSubtitleSize` | `TranscriberStep.text12` | The font size of a setup row subtitle. |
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
| `TranscriberListMetrics.setupStatusSize` | `TranscriberStep.text12` | The font size of setup row status text. |
| `successText` | `#59D499` | Success status labels, legible on cards and success tints. |
| `TranscriberListMetrics.setupActionHeight` | `28` | The height of a setup row action. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `info` | `#56C2FF` | Agent activity on screen and an available update. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `TranscriberListMetrics.iconBoxSide` | `15` | The box a row's leading glyph or swatch stands in. |
| `cornerTiny` | `4 px` | A tiny corner for a small mark. |
| `TranscriberListMetrics.dotSide` | `6` | The live status dot and the slightly wider open ring of an ended one. |
| `TranscriberListMetrics.ringSide` | `7` | The side of a ring accessory in a list row. |
| `calloutMedium` | `fontSize 13 px, fontWeight 500` | The calloutMedium type role at 13 points with medium weight. |
| `TranscriberListMetrics.statWidth` | `rem(32)` | The width of a stat accessory column in a list row. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `TranscriberListMetrics.percentWidth` | `rem(44)` | The width of a percent accessory column in a list row. |
| `recording` | `#FF6363` | Live state, recording dots, waveforms and badges. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Decorative and hidden from hit testing and assistive technology. The row that paints it owns the button trait, the selected trait and the focus.

**Usage.**

- Use `TranscriberListRow`, `TranscriberActionRow` or `TranscriberReorderableRow` rather than painting a plate by hand.
- Use `transcriberSelectionOutline` when a selected chip or control needs a structural outline instead of a fill.
- Use `TranscriberInlineCellState` for an editable table cell's own hover and focus chrome.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/activity-list-components.swift`: Activity list components file, 1 mention.
- `app/native/sources/native-app/design-system/organisms/action-panel.swift`: Action panel (design-system/organisms/action-panel.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/editable-table.swift`: Editable table (design-system/organisms/editable-table.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/folder-tree-row.swift`: Folder tree row (design-system/organisms/folder-tree-row.md), 1 mention.
- `app/native/sources/native-app/dictation-feed-row.swift`: Dictation feed row file, 1 mention.
- `app/native/sources/native-app/dictionary-review-view.swift`: Dictionary review screen, 1 mention.
- `app/native/sources/native-app/dictionary-view.swift`: Dictionary screen, 2 mentions.
- `app/native/sources/native-app/list-components.swift`: List components file, 1 mention.
- `app/native/sources/native-app/meetings-today-overview.swift`: Meetings today overview file, 1 mention.
- `app/native/sources/native-app/models-list-layout.swift`: Models list layout file, 1 mention.
- `app/native/sources/native-app/notes-block-editor.swift`: Notes block editor file, 3 mentions.
- `app/native/sources/native-app/people-table.swift`: People table file, 1 mention.
- `app/native/sources/native-app/shortcuts-view.swift`: Shortcuts screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Selection plate gallery](../../../../../assets/screenshots/components/dark/selection-plate.png)

Swift: `TranscriberSelectionPlate(isSelected:isHovering:radius:onRaisedSurface:)` in `design-system/molecules/list-row.swift`.

## Source

- [`list-row.swift`](list-row.swift)
