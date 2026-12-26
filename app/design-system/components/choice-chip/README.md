#### Choice chip

One choice out of a row of filters or values, such as the category of a dictionary word. Tier 1, a single component. Follows [Untitled UI's Tags](https://www.untitledui.com/react/components/tags) for a small rounded choice with its own chosen state.

**Anatomy.** A one-line `title` and an optional `symbol` after it, in a capsule with a hairline edge. A chip with an empty title draws its glyph alone and takes its name from `spokenTitle`. The chosen chip fills with `surfaceSelected` behind a `borderStrong` edge and the others stay clear behind `surfaceBorder`.

**Variants and sizes.** No variant axis. The height is the compact control size, 22 points, and the chip is as wide as its words.

**States.** Rest and chosen. One chip of a row is chosen. The press and keyboard focus are those of a plain button.

**Keyboard and accessibility.** The chip is a button that Tab reaches and Space runs. VoiceOver reads `spokenTitle`, or the title when none is given, and says which chip is selected.

**Usage.**

- Use a row of chips for a short set of filters or values that are all worth seeing.
- Use `TranscriberSegmentedControl` for a mode switch that changes the whole page.
- Use `TranscriberScopeChipLabel` for a value that opens a menu.

Swift: `TranscriberChoiceChip(title:symbol:isChosen:spokenTitle:action:)` in `choice-chip.swift`.

---

## Gallery

![Choice chip gallery](../../../assets/screenshots/components/dark/choice-chip.png)

## Source

- [`choice-chip.swift`](../../../native/sources/native-app/design-system/molecules/choice-chip.swift)
