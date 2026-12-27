<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/molecules/event-card.md -->
# Event card

One meeting or event on a timeline, with its length bar and one trailing action.

![Event card gallery](event-card.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberEventCard` |
| Code | [`event-card.swift`](event-card.swift) |
| Follows | Own design |

## When to use it

### Use it for

- One event of a day on an hour axis.
- A timeline view or a calendar day, with the host laying out its start and lanes.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Title | One line at `captionMedium`, 12 points medium, in `textPrimary`, with a full-title tooltip | No |
| Meta line | Host-composed parts at `metadata`, 11 points, in part tone with tabular digits | No |
| Length bar | A foot bar at `barHeight`, 3 points | Yes |
| Action | A primary button at regular size with an optional symbol | Yes |

- Title, meta line and meta parts sit at `spacing2`.
- Each meta part takes its own tone.
- Padding is 8 leading, 4 trailing, 4 vertical.
- The foot bar clips at the corners and hides on nil or zero `barWidth`.
- The action's whole label stays as the title truncates.
- The host sets width, height and bar width.

## Variants

### Tone

| Value | Looks like | Use it for |
|---|---|---|
| `recorded` | No wash | A recorded event |
| `upcoming` | An `upcoming` wash | An upcoming event |
| `live` | `recording` wash and edge at `liveBorderAlpha` | A live event |

## States

| State | What changes |
|---|---|
| Rest | `surfacePrimary` face, `listBorder` edge |
| Hover | `backgroundHover` face |
| Selected | `surfaceSelected` face, `borderStrong` edge |

- A live card keeps its edge when selected.

## Behaviour

### Selection

- A click selects, a double click activates. The trailing action runs its own command and never selects.

## Keyboard and VoiceOver

### Keyboard

- Return and the default VoiceOver action activate the card.

### VoiceOver

- One element reads title, time, state and capture mode.
- Beside the default, spoken actions name the primary action and any switch without room.
- The trailing button is hidden.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `title` | `String` | - | The title shown. |
| `meta` | `[TranscriberEventCardMetaPart]` | `[]` | The second line, composed by the host from time, length and state parts. |
| `barWidth` | `CGFloat?` | `nil` | The length bar's width as drawn, or nil for an event with no length to draw. |
| `barTone` | `TranscriberEventCardBarTone` | `.neutral` | The tone of the event card bar. |
| `tone` | `TranscriberEventCardTone` | `.recorded` | The tone the part takes. |
| `isSelected` | `Bool` | `false` | Whether the part stands selected. |
| `action` | `TranscriberEventCardAction?` | `nil` | The trailing action, such as Join or Stop. Nil leaves the card to selection alone. |
| `accessibilityLabel` | `String?` | `nil` | What VoiceOver reads for the card as one element. |
| `accessibilityActions` | `[TranscriberEventCardAccessibilityAction]` | `[]` | The card's actions beside its default, such as its primary action read in words and a capture mode switch the card face has no room for. |
| `onSelect` | `() -> Void` | `{}` | Called when the reader chooses. |
| `onActivate` | `() -> Void` | `{}` | Called when the part is activated. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 23 tokens</b></summary>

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
| `TranscriberEventCardMetrics.barHeight` | `3` | The height of the length bar along the foot. |
| `surfaceSelected` | `#26221F` | The plate of a selected row. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `liveBorderAlpha` | `0.45` | The strength of the edge of a meeting, day or week block that is live now. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `upcomingWash` | `0.08` | The wash a meeting still to come takes over its fill. |
| `liveWash` | `0.08` | The wash a meeting in progress takes over its fill. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Components screen: `design-system/components-screen.swift`
- Meetings timeline screen: `meetings-timeline-view.swift`

### Other files

- Meetings today overview file: `meetings-today-overview.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberEventCardBarTone` has `neutral`, `upcoming`, `live` and `warning`.
- `TranscriberEventCardMetaTone` has `primary`, `secondary`, `tertiary`, `upcoming`, `live` and `warning`.
- `TranscriberEventCardAction` holds a label, optional symbol and help, and a run closure.
- `TranscriberEventCardAccessibilityAction` holds a title and run closure.
- The action hit outset keeps its click out of selection.
