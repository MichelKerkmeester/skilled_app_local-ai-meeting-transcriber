# Event card

One meeting or event on a timeline. A calendar draws it as a coloured line or as a filled block.

![Event card gallery](event-card.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberEventCard` |
| Code | [`event-card.swift`](../../../../native/sources/native-app/design-system/molecules/event-card.swift) |
| Based on | No Untitled UI part |
| Made for this app | A calendar block with a line form for short events. |

## When to use it

### Use it for

- One event of a day on an hour axis.
- A timeline view or a calendar day, week or month, with the host laying out its start and lanes.
- The week timeline on top of Meetings, in the row form.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Title | One line at `captionMedium`, 12 points medium, in `textPrimary`, read in the block's tooltip | No |
| Meta line | Host-composed parts at `metadata`, 11 points, in part tone with tabular digits | No |
| Length bar | A foot bar at `barHeight`, 3 points | Yes |
| Action | A primary button at regular size with an optional symbol | Yes |
| Line | A coloured line at the leading edge over the full height | All forms, where a colour is given |
| Time | The range, then the start, then nothing, at `metadata` with tabular digits | Grid and row forms |
| People and folder | Labelled lines under the title, whole or not at all | Grid form, tall |
| Second column | The summary or last time words with the open task count | Split arrangement |

- Title, meta line and meta parts sit at `spacing2`.
- Each meta part takes its own tone.
- Padding is 8 leading, 4 trailing, 4 vertical on the card form.
- The foot bar clips at the corners and hides on nil or zero `barWidth`.
- The action's whole label stays as the title truncates.
- The host sets width, height and bar width.

### Line forms

- A line form takes plain values and no page model. The host passes the width it measured in unzoomed points, the line colour, the inks, and the level its height holds.
- A time stands whole as its range, then as its start, then not at all. A grid title breaks between whole words.
- A row title ends at the last letter that fits beside its time.
- On a short line the range stands only beside the whole title. Without room for both, the start stands and the title takes the room.
- Without room for the start beside the first letter, the title stands alone. A room that holds not even that letter leaves the title out.

### Rows and split blocks

- At rest the title takes the whole row. The trailing action stands beside it only where the whole title and the action fit together.
- Where they do not, the action lies over the row end under the pointer, on the row plate. The title and time never move, and a click at rest on that end selects the row.
- A row time stands from its coloured line by the same room as grid text.
- A split block shares one time column width and one trailing action slot across its rows. Its second column starts at the fixed share in `splitLeftShare`.

### Block form

- The face is opaque under the hue, so an upper block hides a lower one.
- The bar at the left is the hue, weakened on a past block.
- The title stands over the time and takes up to three lines, broken between words. Lines under the time show whole or not at all.
- A block too low for two lines holds its title, then its start where the whole title and the start fit.
- The action stands at the upper right only beside the whole title.
- A dot marks a meeting being recorded, a small waveform marks one that has a recording.
- Chosen takes a `textPrimary` edge at `strokeStrong`.
- An invitation with no answer takes an edge in its hue. A declined one is struck through.

## Variants

### Form

| Value | Looks like | Use it for |
|---|---|---|
| `card` | A plate with a meta line and a length bar | A timeline strip |
| `grid` | A coloured leading line, no plate at rest, stacked or split | A calendar day or week block |
| `row` | One line with its start time and title | A calendar month line or a timeline row |
| `block` | A filled face in the hue with its title over its time | An hour grid with a fixed hour |

### Arrangement

| Value | Looks like | Use it for |
|---|---|---|
| `stacked` | The time over the title in a narrow column | A week block |
| `split` | A fixed time column, the title, then a second column | A wide day block |

### Text level

| Value | Looks like | Use it for |
|---|---|---|
| `short` | The time and the title on one line | A block under two lines tall |
| `medium` | The time range over the title with its people | A block holding two lines |
| `tall` | The title with its people and its folder | A block holding three lines |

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
- The whole block has one tooltip with its title and its time, also beside the action. The action keeps its own.
- A line form stands clear at rest with its coloured line alone. Hover takes the quiet plate and choice takes the stronger plate with its edge.

## Behaviour

### Selection

- A click selects, a double click activates. The trailing action runs its own command and never selects.
- A time gives way when it and the title's first letter cannot share the line. A short time counts with the least width it takes.

A narrow cell can ask `TranscriberEventCardLineLayout.rowKeepsStart` before it shows a start.

The answer is no where the title's first word would be cut. The page then puts the start in the tooltip.

## Keyboard and VoiceOver

### Keyboard

- Tab lands on the card, with the shared ring outside it, and selects it.
- Return and the default VoiceOver action activate the card.

### VoiceOver

- One element reads title, time, state and capture mode.
- Beside the default, spoken actions name the primary action and any switch without room.
- The trailing button is hidden.

## Properties

<!-- component-pages:properties:start -->
<details>
<summary><b>All 37 properties</b></summary>

| Property | Type | Default | Meaning |
|---|---|---|---|
| `title` | `String` | - | The title shown. |
| `meta` | `[TranscriberEventCardMetaPart]` | `[]` | The second line, composed by the host from time, length and state parts. |
| `barWidth` | `CGFloat?` | `nil` | The length bar's width as drawn, or nil for an event with no length to draw. |
| `barTone` | `TranscriberEventCardBarTone` | `.neutral` | The tone of the event card bar. |
| `tone` | `TranscriberEventCardTone` | `.recorded` | The tone the part takes. |
| `isSelected` | `Bool` | `false` | Whether the part stands selected. |
| `action` | `TranscriberEventCardAction?` | `nil` | The trailing action, such as Join or Stop. Nil leaves the card to selection alone. |
| `form` | `TranscriberEventCardForm` | `.card` | The form the card takes. The card form is the default, so a host that names no form keeps the timeline card it has. |
| `arrangement` | `TranscriberEventCardArrangement` | `.stacked` | How a grid block arranges its text, stacked in a narrow column or split wide. |
| `lineColor` | `Color?` | `nil` | The colour of the line at the leading edge of a form, such as a folder colour. |
| `timeRangeText` | `String?` | `nil` | The whole time range, such as "14:00 to 14:45". It stands whole or gives way to the start. |
| `startText` | `String?` | `nil` | The start time alone, such as "14:00", or "Now" for a meeting that stands at this moment. |
| `availableWidth` | `CGFloat` | `0` | The width the host measures for the block, in unzoomed points. Zero draws without a measure, so the range and the whole title stand. |
| `textLevel` | `TranscriberEventCardTextLevel` | `.tall` | How much text a grid block shows at its height. |
| `titleLines` | `Int` | `1` | How many lines the title may take in a grid block. |
| `titleFont` | `Font?` | `nil` | The title type when a host needs a step from the form default. |
| `titleTextSize` | `CGFloat` | `TranscriberStep.text13` | The title size and weight the fitting rules measure with. |
| `titleTextWeight` | `NSFont.Weight` | `.semibold` | - |
| `peopleNames` | `[String]` | `[]` | The first names of the people, in order. They stand whole or not at all. |
| `folderText` | `String?` | `nil` | The folder name of the meeting, when it holds one. |
| `secondaryLabel` | `String?` | `nil` | A word before the summary sentence, such as Last time. It stands only with its sentence. |
| `secondaryText` | `String?` | `nil` | The summary sentence of a recorded meeting, or the last time words of a coming one. |
| `taskText` | `String?` | `nil` | The open task count in words, such as "3 open tasks". |
| `timeColumnWidth` | `CGFloat` | `0` | The width of the time column of a split block, in unzoomed points. Every block of a day shares one width, so every title starts on one edge. |
| `actionReserveWidth` | `CGFloat` | `0` | The width of the trailing action slot of a split block, in unzoomed points. The slot stands in every row a host reserves it in, action or none, so the second column never moves when the action comes and goes. |
| `fill` | `TranscriberEventCardFill?` | `nil` | The colours of the block form, which draws nothing without them. |
| `details` | `[TranscriberEventCardDetail]` | `[]` | The lines of a block under its time, in the order they give way from the last. |
| `availableHeight` | `CGFloat` | `0` | The height the host gives a block, in unzoomed points. |
| `titleInk` | `Color?` | `nil` | The inks of a line form. Nil takes the primary ink of the title and the row ink of the time. |
| `timeInk` | `Color?` | `nil` | - |
| `helpText` | `String?` | `nil` | The tooltip of a line form, such as the title with its folder. |
| `forceHover` | `Bool` | `false` | Draws the hover plate without a pointer, for a gallery or a picture. |
| `accessibilityLabel` | `String?` | `nil` | What VoiceOver reads for the card as one element. |
| `accessibilityActions` | `[TranscriberEventCardAccessibilityAction]` | `[]` | The card's actions beside its default, such as its primary action read in words and a capture mode switch the card face has no room for. |
| `onSelect` | `() -> Void` | `{}` | Called when the reader chooses. |
| `onActivate` | `() -> Void` | `{}` | Called when the part is activated. |
| `onAccessibilityActivate` | `(() -> Void)?` | `nil` | The spoken default, when a host separates it from the activated action a double click runs. |

</details>
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 36 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `upcoming` | `#E8C9A0` | A meeting that is still to come. |
| `recording` | `#FF6363` | Live state, recording dots, waveforms and badges. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `transcribing` | `#FFC531` | Transcriber extension amber: transcribing and processing. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `TranscriberEventCardMetrics.lineWidth` | `3` | The width of the line at the leading edge of a line form. |
| `cornerEventBlock` | `6 px` | The corner of a meeting block of a week or calendar. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `captionSemibold` | `fontSize 13 px, fontWeight 600` | The captionSemibold type role at 13 points with semibold weight. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `TranscriberEventCardMetrics.barHeight` | `3` | The height of the length bar along the foot. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `liveBorderAlpha` | `0.45` | The strength of the edge of a meeting, day or week block that is live now. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `upcomingWash` | `0.08` | The wash a meeting still to come takes over its fill. |
| `liveWash` | `0.08` | The wash a meeting in progress takes over its fill. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `opacityFaint` | `0.05` | The faintest plain opacity step. |
| `glyphMicro` | `10 px` | A glyph inside a chip or a metadata mark. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `strokeStrong` | `metrics.strokeStrong` | A two point stroke, for a rule that must stand apart from every fill. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `TranscriberEventCardMetrics.splitLeftShare` | `0.42` | The share of a wide block the title column takes before the second column starts. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Calendar month screen: `calendar-month-view.swift`
- Calendar screen grid screen: `calendar-screen-grid-view.swift`
- Calendar screen month screen: `calendar-screen-month-view.swift`
- Calendar screen: `calendar-page-view.swift`
- Calendar week screen: `calendar-week-view.swift`
- Components screen: `design-system/components-screen.swift`
- Meetings week screen: `meetings-week-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberEventCardBarTone` has `neutral`, `upcoming`, `live` and `warning`.
- `TranscriberEventCardMetaTone` has `primary`, `secondary`, `tertiary`, `upcoming`, `live` and `warning`.
- `TranscriberEventCardAction` holds a label, optional symbol and help, and a run closure.
- `TranscriberEventCardAccessibilityAction` holds a title and run closure.
- The action hit outset keeps its click out of selection.
