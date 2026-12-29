# Selectable card

The look of a card that can be chosen, such as a use or a model in setup and Settings.

![Selectable card gallery](selectable-card.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberSelectableCardStyle` |
| Code | [`selectable-card.swift`](../../../../native/sources/native-app/design-system/molecules/selectable-card.swift) |
| Based on | [Untitled UI radio buttons](https://www.untitledui.com/react/components/radio-buttons) |
| Made for this app | A whole card is the choice, with the reason when it is off. |

## When to use it

### Use it for

- A card a reader chooses, such as a use or a model in setup and Settings.
- Behind a Button label that owns its content, its inset and its inks.

### Use something else

- A card that cannot be chosen: `TranscriberCard`.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Label | The card content and its own inset | No |

- The face behind the label is `backgroundRaised` with a `surfaceBorder` edge at `cornerMedium`.
- The edge and the focus ring use the shared hairline and ring shapes.
- There is no size of its own. The label's content sets the card's size.

## States

| State | What changes |
|---|---|
| Rest | The face is `backgroundRaised` with a `surfaceBorder` edge |
| Hover | The shared overlay shows over the face |
| Pressed | The shared pressed overlay shows over the face |
| Focused | The shared focus ring draws around the card |
| Selected | The face turns `surfaceSelected` and the edge turns `accent` |
| Disabled | The face flattens to `surfacePrimary` with a `listBorder` edge and tertiary words |

## Keyboard and VoiceOver

### Keyboard

- No keys of its own. The Button that carries the style keeps its button behaviour.

### VoiceOver

- The caller keeps the selected trait and the value VoiceOver reads. Only it knows whether one or several cards can be chosen.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `isSelected` | `Bool` | `false` | Whether the part stands selected. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `accent` | `#E6E6E6` | Fills for selection marks, check boxes, progress and played bars. Never the resting face of a button. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Components screen: `design-system/components-screen.swift`
- Meeting chat screen: `meeting-chat-view.swift`
- Onboarding screen: `onboarding-view.swift`

### Other files

- Chat source pane file: `chat-source-pane.swift`
- Meeting screen source picker file: `meeting-screen-source-picker.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Give the label its own content and inset.
- Apply `transcriberCardInk` to the label's inks so they turn tertiary while the card is disabled.
- `transcriberKeepsInkOnDisabledCard` leaves one part of the label in its own ink, for the line that says why it is disabled.
