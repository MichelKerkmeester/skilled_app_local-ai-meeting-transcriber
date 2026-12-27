# Selectable card

The look of a card that can be chosen, such as a use or a model in setup and Settings. Tier 1, a single component.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `isSelected` | `Bool` | `false` | Whether the part stands selected. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** One slot, the `label`, which owns its content and its inset. The style draws the card behind it: a `backgroundRaised` face with a `surfaceBorder` edge at `cornerMedium`, taking `surfaceSelected` with an `accent` edge while chosen. Hover and press lay the shared overlay over the face, and keyboard focus draws the shared focus ring.

**Variants and sizes.** No variant axis. `isSelected` chooses the selected fill and edge. There is no size of its own, so the label's content sets the card's size.

**States.** Rest, hover, pressed, focused, selected and disabled. A disabled card is flat on `surfacePrimary` with a `listBorder` edge and tertiary words.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `surfaceSelected` | `#26221F` | The plate of a selected row. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `accent` | `#E6E6E6` | Fills for primary actions and selection. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The caller keeps the selected trait and the value VoiceOver reads, because only it knows whether one or several cards can be chosen. The `transcriberCardInk` modifier turns a label's ink tertiary while the card is disabled, and `transcriberKeepsInkOnDisabledCard` leaves one part of the label in its own ink, for the line that says why it is disabled.

**Usage.**

- Use it behind a button label for a card a reader chooses.
- Give the label its own content and inset, and its own inks through `transcriberCardInk`.
- Use `TranscriberCard` for a card that cannot be chosen.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/chat-source-pane.swift`: Chat source pane file, 1 mention.
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 2 mentions.
- `app/native/sources/native-app/meeting-chat-view.swift`: Meeting chat screen, 1 mention.
- `app/native/sources/native-app/meeting-screen-source-picker.swift`: Meeting screen source picker file, 1 mention.
- `app/native/sources/native-app/onboarding-view.swift`: Onboarding screen, 2 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Selectable card gallery](../../../../../assets/screenshots/components/dark/selectable-card.png)

Swift: `TranscriberSelectableCardStyle(isSelected:)` in `selectable-card.swift`, with `transcriberCardInk(_:)` and `transcriberKeepsInkOnDisabledCard()`.

## Source

- [`selectable-card.swift`](selectable-card.swift)
