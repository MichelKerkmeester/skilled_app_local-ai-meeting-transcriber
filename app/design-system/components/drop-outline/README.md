#### Drop outline

The faint fill and accent outline of the one row that takes a drop. Tier 1, a single component.

**Anatomy.** One slot, `outline`: a fill of `accentSubtle` with an edge of the focus ring width in `accentText`, in the corner of the row under it. The words of the target stand in the row itself.

**Variants and sizes.** It takes the size and corner of its row. There is no variant axis.

**States.** It draws only while the row's mark says the row takes the drop. A row that refuses draws nothing here and says why in words. A new folder order draws the list row's drop line instead.

**Keyboard and accessibility.** None, it is decoration. The app speaks the target, such as "Move to Personal".

**Usage.**

- Read the mark of the row's own target, so a drag redraws that row alone.
- Never light two rows. The drag holds one target.

Swift: `TranscriberDropOutline(mark:radius:)` with `TranscriberDragMark` in `drag-feedback.swift`.

---

## Gallery

![Drop outline gallery](../../../assets/screenshots/components/dark/drop-outline.png)

## Source

- [`drag-feedback.swift`](../../../native/sources/native-app/design-system/molecules/drag-feedback.swift)
