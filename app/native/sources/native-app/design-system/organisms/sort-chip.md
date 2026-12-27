# Sort chip

A compact chip that names the active sort and opens the shared Menu panel for sort key and direction. Tier 1, a single component. Follows Raycast's Dropdown chip and Untitled UI's Dropdown trigger anatomy, with React Aria's Menu for opening on a click, Return or Space, arrow navigation, Escape closing back to the trigger and a single chosen item.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `itemID` | `String` | - | The registry id the anchored Menu panel opens by. Unique in the window. | stored property |
| `title` | `String` | - | The current key's name, such as "Last meeting". | stored property |
| `ascending` | `Bool` | - | Which direction the key is sorted in: up for ascending, down for descending. | stored property |
| `sections` | `[TranscriberActionSection]` | - | The Menu panel's sections: the sortable keys and the two directions. | stored property |
| `width` | `CGFloat?` | `280` | The anchored panel's width in unzoomed points. | stored property |
| `compact` | `Bool` | `false` | True in a narrow toolbar where the short word no longer fits: the chip shows one sort glyph and drops the direction arrow and the chevron, while VoiceOver reads the full name and the tooltip keeps the sort sentence. | stored property |
| `variant` | `TranscriberMenuPanelVariant?` | `nil` | The Menu panel's form, for a table whose choices read as a list. | stored property |
| `spoken` | `String?` | `nil` | The words VoiceOver reads in place of the composed announcement. | stored property |
| `tooltip` | `String?` | `nil` | The tooltip in place of the composed one. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** The `chip` face of `transcriberTriggerChrome` at the 28 point regular height, on `surfacePrimary` at `cornerSmall` with a `surfaceBorder` hairline, holding through `TranscriberMenuTrigger` the label, the direction arrow and the chevron, such as "Name ↑". In the regular form the key label is 12 point medium in the chip ink, the direction arrow is `arrowUp` or `arrowDown` at `glyphSmall` in the same ink, and the trailing `caretDown` is at `glyphSmall` in `textSecondary`. The compact form takes the label's place with one `arrowsDownUp` glyph at `glyphSmall` in the chip ink. The label names the active key and the arrow shows ascending or descending.

**Variants and sizes.** No variant axis. `sections` supplies the sortable keys and the two directions. `title` and `ascending` pick the shown state. A change arrives through the actions of those sections. `TranscriberSortChip.announcement(title:ascending:)` composes the button label as `Sort: <field>, ascending` or `Sort: <field>, descending` and `TranscriberSortChip.help(title:ascending:)` composes the tooltip as `Sort by <field>, ascending` or `Sort by <field>, descending` with the field name lowercased, from the same field and order parts. The compact form shows one sort glyph and drops the key words, the direction arrow and the chevron, so the announcement carries the field and order together on focus and hover.

**States.** Rest, hover, pressed, focused and open come from the chip face. Disabled draws the key name in `textTertiary`.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `TranscriberSortChipMetrics.labelHorizontalInset` | `TranscriberTheme.spacing10` | The horizontal inset of the sort chip label. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The chip is a button with the hint that it opens choices. Click, Return, Space or Down opens the Menu panel with the sort keys and order. VoiceOver reads the field and order together, such as "Sort: Last meeting, descending", even in the compact form.

**Usage.**

- Use it in the editable table header through `TranscriberTableSortChip`, which passes its own `spoken` sentence, `tooltip` and `variant`.
- Use `TranscriberMenuButton` for a plain pull-down.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/organisms/editable-table.swift`: Editable table (design-system/organisms/editable-table.md), 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Sort chip gallery](../../../../../assets/screenshots/components/dark/sort-chip.png)

Swift: `TranscriberSortChip(itemID:title:ascending:sections:width:compact:variant:spoken:tooltip:)` with `TranscriberSortChip.announcement(title:ascending:)` and `TranscriberSortChip.help(title:ascending:)` in `sort-chip.swift`.

## Source

- [`sort-chip.swift`](sort-chip.swift)
