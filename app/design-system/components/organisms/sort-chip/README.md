# Sort chip

A compact chip that names the active sort and opens the shared Menu panel for sort key and direction.

![Sort chip gallery](sort-chip.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `TranscriberSortChip` |
| Code | [`sort-chip.swift`](../../../../native/sources/native-app/design-system/organisms/sort-chip.swift) |
| Based on | [Untitled UI dropdowns](https://www.untitledui.com/react/components/dropdowns), with Raycast Dropdown chip and React Aria Menu |
| Made for this app | Sort key and order in one menu. |

## When to use it

### Use it for

- The editable table header, through `TranscriberTableSortChip`, which passes its own `spoken` sentence, `tooltip` and `variant`.

### Use something else

- A plain pull-down: [Pull-down button](../pull-down-button/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Label | The active key, such as "Name", in 12 point medium | No |
| Direction arrow | `arrowUp` or `arrowDown` at `glyphSmall` in the same ink | No |
| Chevron | `caretDown` at `glyphSmall` in `textRow` | No |
| Compact glyph | `arrowsDownUp` at `glyphSmall` in the chip ink, in place of the whole label group | Yes |

- The chip is the `chip` face of `transcriberTriggerChrome` at the 28 point regular height, on `surfacePrimary` at `cornerSmall` with a `surfaceBorder` hairline.
- It holds its parts through `TranscriberMenuTrigger`.
- The label names the active key and the arrow shows ascending or descending.
- The label has `spacing6` (6 points) between the parts and a horizontal inset of `labelHorizontalInset` (10 points).
- In the regular form the label and arrow sit `spacing4` (4 points) apart.
- The compact form shows one sort glyph and drops the key words, the direction arrow and the chevron.

## States

| State | What changes |
|---|---|
| Rest | The chip face shows |
| Hover, pressed, focused and open | These come from the chip face |
| Disabled | The key name draws in `textTertiary` |

## Behaviour

### Announced words

- `sections` supplies the sortable keys and the two directions.
- `title` and `ascending` pick the shown state. A change arrives through their actions.
- `TranscriberSortChip.announcement(title:ascending:)` composes the button label as "Sort: <field>, ascending" or "Sort: <field>, descending".
- `TranscriberSortChip.help(title:ascending:)` composes the tooltip as "Sort by <field>, ascending" or "Sort by <field>, descending", with the field name lowercased.
- Both use the same field and order parts.
- In the compact form the announcement carries the field and order together on focus and hover.

## Keyboard and VoiceOver

### Keyboard

- The chip is a button with the hint that it opens choices.
- Click, Return, Space or Down opens the Menu panel with the sort keys and order.

### VoiceOver

- VoiceOver reads the field and order together, such as "Sort: Last meeting, descending", even in the compact form.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `itemID` | `String` | - | The registry id the anchored Menu panel opens by. Unique in the window. |
| `title` | `String` | - | The current key's name, such as "Last meeting". |
| `ascending` | `Bool` | - | Which direction the key is sorted in: up for ascending, down for descending. |
| `sections` | `[TranscriberActionSection]` | - | The Menu panel's sections: the sortable keys and the two directions. |
| `width` | `CGFloat?` | `280` | The anchored panel's width in unzoomed points. |
| `compact` | `Bool` | `false` | True in a narrow toolbar where the short word no longer fits: the chip shows one sort glyph and drops the direction arrow and the chevron, while VoiceOver reads the full name and the tooltip keeps the sort sentence. |
| `variant` | `TranscriberMenuPanelVariant?` | `nil` | The Menu panel's form, for a table whose choices read as a list. |
| `spoken` | `String?` | `nil` | The words VoiceOver reads in place of the composed announcement. |
| `tooltip` | `String?` | `nil` | The tooltip in place of the composed one. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `TranscriberSortChipMetrics.labelHorizontalInset` | `TranscriberTheme.spacing10` | The horizontal inset of the sort chip label. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Parts

- [Editable table](../editable-table/README.md)
<!-- component-pages:where-used:end -->

