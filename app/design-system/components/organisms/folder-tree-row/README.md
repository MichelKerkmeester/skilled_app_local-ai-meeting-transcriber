# Folder tree row

One tree row of folders and meetings with table columns.

![Folder tree row gallery](folder-tree-row.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `TranscriberFolderTreeRow` |
| Code | [`folder-tree-row.swift`](../../../../native/sources/native-app/design-system/organisms/folder-tree-row.swift) |
| Based on | [Untitled UI's public tree views page](https://www.untitledui.com/react/components/tree-views) (public page, not in the open library) |
| Made for this app | A table row that folds, takes drops and says why it refuses one. |

## When to use it

### Use it for

- The Folders page tree under `TranscriberTableHeader`.

### Use something else

- A flat list of meetings: [List row](../../molecules/list-row/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Disclosure | Folder arrow, only on a folder with `hasContent` | Yes |
| Glyph | Folder, tray, meeting or caret glyph | No |
| Name | Folder or meeting name | No |
| Count | Folder count | Yes |
| Marks | Meeting state marks | Yes |
| Tasks | Open task count badge | Yes |
| People | People stack | Yes |
| Date and time | Meeting day and clock time in one value | Yes |
| Length | Meeting length | Yes |
| Editor | Rename field | Yes |
| Guide lines | 1 point line per level | Yes |

- One level steps in by `spacing24`, each guide line under the arrow above.
- Rows are 28 points high.
- A folder with no meeting and no folder inside draws no arrow and keeps its room.
- From a hundred hours on, a total reads in whole hours such as `179h`, so the Length column keeps its width.

### Text and lines

- A folder name is semibold, a meeting name regular and the older row takes the softer ink.
- Date and length read at 13 points in gray. The task badge stands at the left of its column.
- A line parts each top folder from the block above it.
- The 16 point glyph slot aligns folder and meeting names.
- `listPlateInset` sets the plate in from both row edges.
- `trailingInset` keeps the last value 8 points inside the plate, and the Length heading above it.
- Column widths come from the longest value. Name takes the rest.
- Cells follow the header columns.

### Free room

- A name runs on into the empty cells that follow it. A filled cell stops it and keeps its own column.

## Variants

### Kind

| Value | Shows | Use it for |
|---|---|---|
| `folder` | Arrow, folder or tray glyph, name and count | A folder or Unfiled |
| `meeting` | Meeting or status glyph, name, marks and cells | A meeting row |
| `more` | Caret glyph and older meetings title | The older meetings a folder holds back |

## States

- The chosen row takes the selection plate and reads figures in `textTertiary`.
- Hover draws the hover plate.
- A cut name keeps its whole words as its tooltip. A name shown whole gets no tooltip.
- A held row is faint.
- A drop row wears the `TranscriberDropOutline` and writes `Drop here to move` over its Date and time and Length cells.
- A refusing row writes why there, such as `Already in this folder`.
- A narrow window writes the words after the count.

## Keyboard and VoiceOver

### Keyboard

- The page owns the keys.
- Up and Down walk the rows.
- Right opens a folder.
- Left closes an open folder or goes up a level.

### VoiceOver

- It reads the row's spoken line.
- The arrow is a button named after the folder with `Expanded` or `Collapsed`.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `content` | `TranscriberFolderTreeRowContent` | - | The row content the tree supplies. |
| `layout` | `TranscriberTableColumnLayout<FoldersColumn>` | - | The column layout of the tree. |
| `isSelected` | `Bool` | - | Whether the part stands selected. |
| `forceHover` | `Bool` | `false` | Draws the hover plate without a pointer, for a gallery or a picture. |
| `separatesAbove` | `Bool` | `false` | Draws the line that parts one top folder and its rows from the block above. |
| `onSelect` | `() -> Void` | - | Called when the reader chooses. |
| `onOpen` | `() -> Void` | - | Called when the reader opens the part. |
| `onToggle` | `() -> Void` | - | Called when the reader toggles the part. |
| `marks` | `() -> Marks` | - | The state marks of a meeting, after its name. |
| `people` | `() -> People` | - | The state marks of a meeting, after its name. |
| `editor` | `Editor?` | - | A field that replaces the name while the folder is renamed. |
| `drop` | `TranscriberDragMark?` | `nil` | What a running drag asks of the row, nil for a row that takes no drop. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 22 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `spacing24` | `24 px` | A gap or inset of 24 points on the shared spacing scale. |
| `listPlateInset` | `6 px` | A list page runs its plates closer to the edge, with the text on a line of its own. |
| `TranscriberInlineTableMetrics.cellInset` | `TranscriberStep.space8` | The inset inside an editable table cell. |
| `TranscriberInlineTableMetrics.horizontalInset` | `TranscriberStep.space8` | The row's text inset from the page edge: the list's 6 point margin and the row's 10, less the cell's own inset, so a cell's text lines up with the header label above it. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |
| `captionSemibold` | `fontSize 13 px, fontWeight 600` | The captionSemibold type role at 13 points with semibold weight. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `TranscriberInlineTableMetrics.columnGap` | `.fluid(TranscriberFluidLength.columnGap)` | The gap between two columns of a page: 16 up to a page of 533, 24 from 800. |
| `TranscriberFolderTreeRowMetrics.trailingInset` | `TranscriberPageGrid.listPlateInset + TranscriberInlineTableMetrics.cellInset` | The room after the last column, in unzoomed points: the plate stands in from the row edge, and the value stands a cell inset in from the plate. |
| `TranscriberFolderTreeRowMetrics.height` | `TranscriberRowHeight.sidebar` | The height of a folder tree row. |
| `TranscriberInlineTableMetrics.rowRadius` | `TranscriberStep.corner8` | The corner radius of an editable table row plate. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `TranscriberFolderTreeRowMetrics.glyphSlot` | `rem(TranscriberStep.glyph16)` | The room of the glyph beside the arrow, so names of folders and meetings share one x. |
| `TranscriberFolderTreeRowMetrics.indent` | `TranscriberTheme.spacing24` | The step one level adds. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Folders screen: `folders-page.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- The tree model is `FoldersTree` in `folders-tree.swift`.
- `TranscriberFolderTreeRowLayout` proposes the remaining width to Name after the fixed trailing cells and gaps, with the header's column order and zero floor. A width step inside one column set changes only that proposal.
- The name text, task badge and figure cells are equatable leaves compared on content, column, fixed width, zoom, selection and interaction state. Marks, people, rename, drop coverage and actions stay live outside those leaves.
