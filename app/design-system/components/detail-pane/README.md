#### Detail pane

The pane at the trailing side of a page for the chosen item: its title, titled sections that scroll and actions that stay at the foot. Tier 1, a single container component.

**Anatomy.** Slots in drawing order: an optional `leading` face or glyph, the `title` with its line of `facts` through the Pane header, an optional `badge` beside the title, an optional `headAccessory` control at the trailing end of the title line, an optional `close` button after it, an optional `top` row such as tabs, the scrolling `content` made of sections, and the `actions`, or an `ownFoot` in their place that sets a line of words beside its button. The trailing controls stand on the middle line of the face and the title block, and the top row stands 4 points under the head, and a pane without one leaves no gap. A section holds a title in `calloutMedium`, an optional count and an optional fact at its end. The pane stands on `backgroundRaised` with a `surfaceBorder` hairline along its leading edge.

**Variants and sizes.** One form at full height. The width is the `sidePanel` length, 284 to 344 points at 30 percent of the page, or the width a host stored. Insets are 20 points, sections stand 20 points apart and a section's parts 8. The actions share one width at the regular size. A host whose item name is drawn a step larger than the shared pane title passes `titleFont` and `titleSize` for its own pane only, such as the Dictionary word pane at 20 point semibold, and every other pane keeps the shared title.

**States.** An item is chosen, or nothing is, and then the pane shows the `empty` state of its host. Long content scrolls between the title and the actions. The host folds the pane away on a narrow page.

**Keyboard and accessibility.** The pane is one contained region labelled by its title. The title and every section title are headings. Escape and the selection belong to the host. The leading edge takes no clicks, so a host can lay a resize edge over it.

**Usage.**

- Use it beside a list or a table for the item that is chosen there.
- Use the Side panel for settings that belong to the whole surface.
- Use `TranscriberDetailSection` for every part of the content.

Swift: `TranscriberDetailPane(title:facts:badge:storedWidth:actions:onClose:headAccessory:ownFoot:titleFont:titleSize:leading:top:content:empty:)` in `detail-pane.swift`.

---

## Gallery

![Detail pane gallery](../../../assets/screenshots/components/dark/detail-pane.png)

## Source

- [`detail-pane.swift`](../../../native/sources/native-app/design-system/organisms/detail-pane.swift)
