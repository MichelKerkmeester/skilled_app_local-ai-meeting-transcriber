#### Folder tree row

One row of a tree of folders and meetings with table columns. Tier 1.

**Anatomy.** A step of indent per level with a 1 point guide line under the arrow of each folder above, the disclosure arrow of a folder, a glyph (folder, tray for Unfiled, the meeting glyph or a caret for older meetings), the name, the count of a folder or the state marks of a meeting, then the cells Tasks, People, Date, Time and Length as the table header lays them out. A folder being renamed swaps the name for a field.

**Variants and sizes.** One axis, `kind`: `folder`, `meeting` and `more`. The row is 32 points (`TranscriberRowHeight.menu`) and the name of a folder, a meeting and the older row reads in `captionMedium`. A level steps in by `spacing24`, the glyph slot is 16 points and the plate stands inside the row edges by `listPlateInset` on both sides. The column widths come from the longest value each column holds. Name takes the rest.

**States.** The chosen row takes the selection plate and reads its figures in `textSecondary`. The pointer draws the hover plate. A held row is drawn faint. A folder row that takes a drop wears the [Drop outline](../drop-outline/README.md) and writes `Drop here to move` over its Date, Time and Length cells. A row that refuses writes why there, such as `Already in this folder`. A window too narrow for those cells writes the words after the count.

**Keyboard and accessibility.** The page owns the keys: Up and Down walk the rows, Right opens a folder, Left closes it or goes to its folder. VoiceOver reads the spoken line of the row and the arrow as a button named after the folder with Expanded or Collapsed.

**Usage.**

- Use it for the Folders page tree, under `TranscriberTableHeader` with the same column layout.
- Use `TranscriberListRow` for a flat list of meetings.

Swift: `TranscriberFolderTreeRow(content:layout:isSelected:onSelect:onOpen:onToggle:marks:people:editor:drop:)` in `folder-tree-row.swift`, over the model `FoldersTree` in `folders-tree.swift`.

---

## Gallery

![Folder tree row gallery](../../../assets/screenshots/components/dark/folder-tree-row.png)

## Source

- [`folder-tree-row.swift`](../../../native/sources/native-app/design-system/organisms/folder-tree-row.swift)
- [`folders-tree.swift`](../../../native/sources/native-app/folders-tree.swift)
