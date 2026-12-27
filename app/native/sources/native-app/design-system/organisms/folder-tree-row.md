# Folder tree row

One row of a tree of folders and meetings with table columns. Tier 1.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `content` | `TranscriberFolderTreeRowContent` | - | The row content the tree supplies. | stored property |
| `layout` | `TranscriberTableColumnLayout<FoldersColumn>` | - | The column layout of the tree. | stored property |
| `isSelected` | `Bool` | - | Whether the part stands selected. | stored property |
| `onSelect` | `() -> Void` | - | Called when the reader chooses. | stored property |
| `onOpen` | `() -> Void` | - | Called when the reader opens the part. | stored property |
| `onToggle` | `() -> Void` | - | Called when the reader toggles the part. | stored property |
| `marks` | `() -> Marks` | - | The state marks of a meeting, after its name. | stored property |
| `people` | `() -> People` | - | The state marks of a meeting, after its name. | stored property |
| `editor` | `Editor?` | - | A field that replaces the name while the folder is renamed. | stored property |
| `drop` | `TranscriberDragMark?` | `nil` | What a running drag asks of the row, nil for a row that takes no drop. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** A step of indent per level with a 1 point guide line under the arrow of each folder above, the disclosure arrow of a folder, a glyph (folder, tray for Unfiled, the meeting glyph or a caret for older meetings), the name, the count of a folder or the state marks of a meeting, then the cells Tasks, People, Date, Time and Length as the table header lays them out. A folder being renamed swaps the name for a field.

**Variants and sizes.** One axis, `kind`: `folder`, `meeting` and `more`. The row is 32 points (`TranscriberRowHeight.menu`) and the name of a folder, a meeting and the older row reads in `captionMedium`. A level steps in by `spacing24`, the glyph slot is 16 points and the plate stands inside the row edges by `listPlateInset` on both sides. The column widths come from the longest value each column holds. Name takes the rest.

**States.** The chosen row takes the selection plate and reads its figures in `textSecondary`. The pointer draws the hover plate. A held row is drawn faint. A folder row that takes a drop wears the [Drop outline](../molecules/drop-outline.md) and writes `Drop here to move` over its Date, Time and Length cells. A row that refuses writes why there, such as `Already in this folder`. A window too narrow for those cells writes the words after the count.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing24` | `24 px` | A gap or inset of 24 points on the shared spacing scale. |
| `TranscriberInlineTableMetrics.horizontalInset` | `TranscriberStep.space8` | The row's text inset from the page edge: the list's 6 point margin and the row's 10, less the cell's own inset, so a cell's text lines up with the header label above it. |
| `TranscriberInlineTableMetrics.cellInset` | `TranscriberStep.space8` | The inset inside an editable table cell. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |
| `TranscriberInlineTableMetrics.columnGap` | `.fluid(TranscriberFluidLength.columnGap)` | The gap between two columns of a page: 16 up to a page of 533, 24 from 800. |
| `TranscriberFolderTreeRowMetrics.height` | `TranscriberRowHeight.menu` | The height of a folder tree row. |
| `TranscriberInlineTableMetrics.rowRadius` | `TranscriberStep.corner8` | The corner radius of an editable table row plate. |
| `listPlateInset` | `6 px` | A list page runs its plates closer to the edge, with the text on a line of its own. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `TranscriberFolderTreeRowMetrics.glyphSlot` | `rem(TranscriberStep.glyph16)` | The room of the glyph beside the arrow, so names of folders and meetings share one x. |
| `TranscriberFolderTreeRowMetrics.indent` | `TranscriberTheme.spacing24` | The step one level adds. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The page owns the keys: Up and Down walk the rows, Right opens a folder, Left closes it or goes to its folder. VoiceOver reads the spoken line of the row and the arrow as a button named after the folder with Expanded or Collapsed.

**Usage.**

- Use it for the Folders page tree, under `TranscriberTableHeader` with the same column layout.
- Use `TranscriberListRow` for a flat list of meetings.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/folders-page.swift`: Folders screen, 3 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Folder tree row gallery](../../../../../assets/screenshots/components/dark/folder-tree-row.png)

Swift: `TranscriberFolderTreeRow(content:layout:isSelected:onSelect:onOpen:onToggle:marks:people:editor:drop:)` in `folder-tree-row.swift`, over the model `FoldersTree` in `folders-tree.swift`.

## Source

- [`folder-tree-row.swift`](folder-tree-row.swift)
- [`folders-tree.swift`](../../folders-tree.swift)
