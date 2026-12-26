#### Event card

One meeting or event on a timeline: its title over a second line of time and state, its true length as a bar along its foot, and the one action it offers at its trailing edge. Tier 1, a single component with three tones.

**Anatomy.** The `title` in `captionMedium` on `textPrimary` over the host composed `meta` parts in `metadata`. Each part takes its own tone, so a countdown can stand in `upcoming` and a live state in the recording hue. The length bar lies along the foot in its tone. The trailing `action` is a primary button at the regular size. The face is `surfacePrimary` at `cornerMedium` over a hairline edge. An upcoming tone adds an `upcoming` wash and the live tone adds a recording wash and edge.

**Variants and sizes.** The tones are `recorded`, `upcoming` and `live`. The host sets the width and the bar width, and the height is the two line row height where the host asks for it. A chosen card takes the `surfaceSelected` fill and a strong edge.

**States.** Rest, hover, chosen and live. A click selects the card and a double click activates it. The trailing action runs its own command and never selects. Without an action the card is selection alone.

**Keyboard and accessibility.** The card is one element that reads its title, time, state and capture mode in one label. Return and the default VoiceOver action activate it. Its spoken actions beside the default read the primary action in words and any switch the card face has no room for. The tooltip holds the full title while the title ends in an ellipsis.

**Usage.**

- Use it for one event of a day on an hour axis.
- Use it in a timeline view or a calendar day, with the host laying out its start and lanes.
- Give it no action where the host carries the action in a header instead.

Swift: `TranscriberEventCard(title:meta:barWidth:barTone:tone:isSelected:action:accessibilityLabel:accessibilityActions:onSelect:onActivate:)` in `event-card.swift`.

---

## Gallery

![Event card gallery](../../../assets/screenshots/components/dark/event-card.png)

## Source

- [`event-card.swift`](../../../native/sources/native-app/design-system/molecules/event-card.swift)
