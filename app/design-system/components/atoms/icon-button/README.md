# Icon button

A square icon-only control with a shared hit target and the shared button chrome.

![Icon button gallery](icon-button.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `TranscriberIconButtonStyle` |
| Code | [`icon-button.swift`](../../../../native/sources/native-app/design-system/atoms/icon-button.swift) |
| Based on | [Untitled UI utility buttons](https://www.untitledui.com/react/components/utility-buttons), with React Aria Button |
| Made for this app | Cannot be made without the words of its tooltip and VoiceOver. |

## When to use it

### Use it for

- A single glyph action in a toolbar, header, field or row.

### Use something else

- A text action: [Button](../button/README.md).
- An on and off setting: [Switch](../switch/README.md).
- A glyph beside a title: [Icon label](../icon-label/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Icon label | The glyph alone inside the square target | No |

## Variants

### Tone

| Value | Looks like | Use it for |
|---|---|---|
| `quiet` | No resting chrome, the default | A plain icon action |
| `raised` | `backgroundRaised` fill with edge depth and a border | A raised icon action |
| `secondary` | `surfacePrimary` fill with a border, flat | A neutral icon action |
| `primary` | `surfaceSelected` fill with edge depth and the strong edge | The one primary icon action |

### Shape

| Value | Looks like | Use it for |
|---|---|---|
| `rounded` | The button corner of the shared chrome, `cornerButton` at 8 points | The default button corner |
| `capsule` | A pill with half-circle ends | A caller-named capsule |
| `circle` | A circle | A caller-named circle |
| `joined` | Only the outer corners of its group are round | A button inside a joined bar |

## Sizes

| Size | Drawn side | Hit target | Glyph |
|---|---|---|---|
| `compact` | 22 points | 24 points | `glyphSmall`, 14 points |
| `regular` | 28 points | 28 points | `glyphMedium`, 16 points |
| `large` | 36 points | 36 points | `glyphLarge`, 20 points |

## States

| State | What changes |
|---|---|
| Rest | The fill, border and depth of the tone |
| Hover | Quiet adds a neutral fill and every tone takes `stateOverlayHover` |
| Pressed | The fill takes `stateOverlayPressed`. Raised and primary compress to 98 percent |
| Focused | `transcriberFocusRing` draws after keyboard navigation, so a mouse click leaves none |
| Disabled | The ink dims to `textTertiary`. `disabledPlate: false` draws the bare glyph with no fill and no edge |

## Keyboard and VoiceOver

### Keyboard

- Native `Button` semantics. Return and Space activate it.

### VoiceOver

- The glyph is hidden from VoiceOver. The button passes an accessibility label that names the action, never the glyph.
- A button takes this look through `transcriberIconButton(help:)`. `help` is the words of the tooltip and of VoiceOver help. An icon button cannot be made without them.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `size` | `TranscriberIconButtonStyle.Size` | `.regular` | The size step the part takes. | stored property, also .transcriberIconButton(...) |
| `tone` | `TranscriberIconButtonStyle.Tone` | `.quiet` | The tone the part takes. | stored property, also .transcriberIconButton(...) |
| `shape` | `TranscriberControlShape?` | `nil` | Nil takes the button corner of the shared chrome. | stored property, also .transcriberIconButton(...) |
| `disabledPlate` | `Bool` | `true` | False draws a disabled button as its bare glyph, with no fill and no edge. | stored property, also .transcriberIconButton(...) |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `stateOverlayPressed` | `0.11` | A neutral overlay over a filled face while pressed. |
| `stateOverlayHover` | `0.06` | Shared neutral hover and pressed feedback steps for button fills, so every kind moves by the same two amounts. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Calendar screen panel screen: `calendar-screen-panel-view.swift`, through .transcriberIconButton(...)
- Calendar screen strip screen: `calendar-screen-strip-view.swift`, through .transcriberIconButton(...)
- Calendar screen: `calendar-page-view.swift`, through .transcriberIconButton(...)
- Chat screen: `chat-page-view.swift`, through .transcriberIconButton(...)
- Components screen: `design-system/components-screen.swift`, through .transcriberIconButton(...)
- Dictation formatting settings screen: `dictation-formatting-settings-view.swift`, through .transcriberIconButton(...)
- Dictionary review screen: `dictionary-review-view.swift`, through .transcriberIconButton(...)
- Dictionary word detail screen: `dictionary-word-detail-view.swift`, through .transcriberIconButton(...)
- Feature tour screen: `feature-tour-view.swift`, through .transcriberIconButton(...)
- Meeting chat screen: `meeting-chat-view.swift`, through .transcriberIconButton(...)
- Meeting detail screen: `meeting-detail-view.swift`, through .transcriberIconButton(...)
- Meeting dropped speaker names screen: `meeting-dropped-speaker-names-view.swift`, through .transcriberIconButton(...)
- Meeting participants screen: `meeting-participants-view.swift`, through .transcriberIconButton(...)
- Meeting templates blocks screen: `meeting-templates-blocks-view.swift`, through .transcriberIconButton(...)
- Meeting templates screen: `meeting-templates-view.swift`, through .transcriberIconButton(...)
- Meetings week screen: `meetings-week-view.swift`, through .transcriberIconButton(...)
- Models compare screen: `models-compare-view.swift`, through .transcriberIconButton(...)
- Person card screen: `person-card-view.swift`, through .transcriberIconButton(...)
- Person details screen: `person-details-view.swift`, through .transcriberIconButton(...)
- Settings screen: `settings-view.swift`, through .transcriberIconButton(...)
- Shortcuts screen: `shortcuts-view.swift`, through .transcriberIconButton(...)

### Parts

- [Close button](../../molecules/close-button/README.md), through .transcriberIconButton(...)
- [Month grid](../../organisms/month-grid/README.md), through .transcriberIconButton(...)
- [Transcript turn](../../molecules/transcript-turn/README.md), through .transcriberIconButton(...)

### Other files

- Activity list layout file: `activity-list-layout.swift`, through .transcriberIconButton(...)
- Calendar event editing file: `calendar-event-editing.swift`, through .transcriberIconButton(...)
- Calendar screen event form file: `calendar-screen-event-form.swift`, through .transcriberIconButton(...)
- Calendar screen guest field file: `calendar-screen-guest-field.swift`, through .transcriberIconButton(...)
- Calendar screen head file: `calendar-screen-head.swift`
- Chat docked column file: `chat-docked-column.swift`, through .transcriberIconButton(...)
- Chat popover chrome file: `chat-popover-chrome.swift`, through .transcriberIconButton(...)
- Meeting audio warning notice file: `meeting-audio-warning-notice.swift`, through .transcriberIconButton(...)
- Meeting chat scope picker file: `meeting-chat-scope-picker.swift`, through .transcriberIconButton(...)
- Models list layout file: `models-list-layout.swift`, through .transcriberIconButton(...)
- People table file: `people-table.swift`, through .transcriberIconButton(...)
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberPlayerButtonStyle` draws a circular media play control over a waveform.
