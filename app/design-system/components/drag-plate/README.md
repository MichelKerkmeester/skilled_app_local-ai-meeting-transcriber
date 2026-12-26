#### Drag plate

The held thing under the pointer while a meeting or folder is dragged. Tier 1, a single component. Follows the drag preview of [React Aria's useDrag](https://react-spectrum.adobe.com/react-aria/useDrag.html): a small raised copy of what is held.

**Anatomy.** Slots in drawing order: `glyph`, the waveform of a meeting or the folder, at `glyphSmall` in `textSecondary`, then `name` in the semibold callout face in `textPrimary`, then the optional `detail` under it in the caption face in `textSecondary`. The plate is `backgroundRaised` with a 1 point `borderStrong` edge and the medium corner.

**Variants and sizes.** One size, at most 320 points wide. A longer name ends in dots. There is no variant axis.

**States.** It shows only while a drag runs. With a `detail` it says what a drop would do, over a row that has no cells for the words: a sidebar folder and the free room of an empty folder.

**Keyboard and accessibility.** None, static content. The app speaks each new target, and moving without a pointer stays in the menus.

**Usage.**

- Use it for the pointer's copy of a dragged meeting or folder.
- Do not use it for a tooltip. The sidebar name tip has its own plate.

Swift: `TranscriberDragPlate(title:glyph:detail:)` in `drag-feedback.swift`.

---

## Gallery

![Drag plate gallery](../../../assets/screenshots/components/dark/drag-plate.png)

## Source

- [`drag-feedback.swift`](../../../native/sources/native-app/design-system/molecules/drag-feedback.swift)
