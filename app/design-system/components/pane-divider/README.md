#### Pane divider

The lower edge of a pane that the person pulls between named stops. Tier 1, a single component with a grip bar, a held line and a stop plate.

**Anatomy.** At rest a 28 point grip bar stands centred at the foot of the pane in a 9 point zone. While held a line crosses the pane, the up and down pointer stands on the line and a plate above the line inside the pane names the stop the edge will snap to. A host inside a wider page may run the held line to a width of its own.

**Variants and sizes.** One form as wide as its host offers. The stops are values the host names with their labels and offsets from the first stop. The grip zone is 9 points high.

**States.** Rest, hover, focused and held. While held the pane already draws the stop it will snap to, and the release writes it. A double click returns to the first stop.

**Keyboard and accessibility.** The edge is one adjustable element. VoiceOver reads its label and the stop it stands at. The up arrow grows the pane and the down arrow shrinks it, and the steps stop at the ends. The tooltip names the double click return. An edge that leaves the page while focused reports the focus loss, so its host stops keeping the arrow keys for it.

**Usage.**

- Use it under a pane whose height stands at named stops.
- Report the preview stop while held and commit only on release.
- Lay a named coordinate space over the pane so the drag tracks the pointer while the pane changes height.

Swift: `TranscriberPaneDivider(stops:selection:previewIndex:coordinateSpaceName:heldLineWidth:accessibilityLabel:onCommit:onPreview:onFocusChange:)` in `pane-divider.swift`.

---

## Gallery

![Pane divider gallery](../../../assets/screenshots/components/dark/pane-divider.png)

## Source

- [`pane-divider.swift`](../../../native/sources/native-app/design-system/molecules/pane-divider.swift)
