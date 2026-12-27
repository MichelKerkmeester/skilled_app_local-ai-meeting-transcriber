# Event card

One meeting or event on a timeline: its title over a second line of time and state, its true length as a bar along its foot, and the one action it offers at its trailing edge. Tier 1, a single component with three tones.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `title` | `String` | - | The title shown. | stored property |
| `meta` | `[TranscriberEventCardMetaPart]` | `[]` | The second line, composed by the host from time, length and state parts. | stored property |
| `barWidth` | `CGFloat?` | `nil` | The length bar's width as drawn, or nil for an event with no length to draw. | stored property |
| `barTone` | `TranscriberEventCardBarTone` | `.neutral` | The tone of the event card bar. | stored property |
| `tone` | `TranscriberEventCardTone` | `.recorded` | The tone the part takes. | stored property |
| `isSelected` | `Bool` | `false` | Whether the part stands selected. | stored property |
| `action` | `TranscriberEventCardAction?` | `nil` | The trailing action, such as Join or Stop. Nil leaves the card to selection alone. | stored property |
| `accessibilityLabel` | `String?` | `nil` | What VoiceOver reads for the card as one element. | stored property |
| `accessibilityActions` | `[TranscriberEventCardAccessibilityAction]` | `[]` | The card's actions beside its default, such as its primary action read in words and a capture mode switch the card face has no room for. | stored property |
| `onSelect` | `() -> Void` | `{}` | Called when the reader chooses. | stored property |
| `onActivate` | `() -> Void` | `{}` | Called when the part is activated. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** The `title` in `captionMedium` on `textPrimary` over the host composed `meta` parts in `metadata`. Each part takes its own tone, so a countdown can stand in `upcoming` and a live state in the recording hue. The length bar lies along the foot in its tone. The trailing `action` is a primary button at the regular size. The face is `surfacePrimary` at `cornerMedium` over a hairline edge. An upcoming tone adds an `upcoming` wash and the live tone adds a recording wash and edge.

**Variants and sizes.** The tones are `recorded`, `upcoming` and `live`. The host sets the width and the bar width, and the height is the two line row height where the host asks for it. A chosen card takes the `surfaceSelected` fill and a strong edge.

**States.** Rest, hover, chosen and live. A click selects the card and a double click activates it. The trailing action runs its own command and never selects. Without an action the card is selection alone.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `upcoming` | `#E8C9A0` | A meeting that is still to come. |
| `recording` | `#FF6363` | Live state, recording dots, waveforms and badges. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `transcribing` | `#FFC531` | Transcriber extension amber: transcribing and processing. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `TranscriberEventCardMetrics.barHeight` | `38 px` | The page bar, always the first row, and the inset of its title. |
| `surfaceSelected` | `#26221F` | The plate of a selected row. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `TranscriberEventCardMetrics.liveBorderAlpha` | `0.45` | The strength of the live card's edge. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `upcomingWash` | `0.08` | The wash a meeting still to come takes over its fill. |
| `liveWash` | `0.08` | The wash a meeting in progress takes over its fill. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The card is one element that reads its title, time, state and capture mode in one label. Return and the default VoiceOver action activate it. Its spoken actions beside the default read the primary action in words and any switch the card face has no room for. The tooltip holds the full title while the title ends in an ellipsis.

**Usage.**

- Use it for one event of a day on an hour axis.
- Use it in a timeline view or a calendar day, with the host laying out its start and lanes.
- Give it no action where the host carries the action in a header instead.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 1 mention.
- `app/native/sources/native-app/meetings-timeline-view.swift`: Meetings timeline screen, 1 mention.
- `app/native/sources/native-app/meetings-today-overview.swift`: Meetings today overview file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Event card gallery](../../../../../assets/screenshots/components/dark/event-card.png)

Swift: `TranscriberEventCard(title:meta:barWidth:barTone:tone:isSelected:action:accessibilityLabel:accessibilityActions:onSelect:onActivate:)` in `event-card.swift`.

## Source

- [`event-card.swift`](event-card.swift)
