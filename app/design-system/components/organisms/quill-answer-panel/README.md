<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/organisms/quill-answer-panel.md -->
# Quill answer panel

The hardware black answer surface under the notch with a scrolling answer and a fixed footer.

![Quill answer panel gallery](quill-answer-panel.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `QuillAssistantView` |
| Code | [`quill-answer-panel.swift`](quill-answer-panel.swift) |
| Follows | Untitled UI Buttons, shadcn/ui Button and React Aria Dialog |

## When to use it

### Use it for

- The answer panel shown under the notch.

### Use something else

- Non-answer status panels: [Notice](../../molecules/notice/README.md).
- Do not hide New conversation behind an unlabelled glyph.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Panel | A `hardwareBlack` surface with a 16 point inset, 16 point bottom corners and the accent edge under the camera | No |
| Question | A 12 point regular line in `textSecondary`, up to three lines | Yes |
| Answer | The answer in 14 point regular on a 21 point line height, selectable | No |
| Footer | Copy, New conversation and Follow up, 26 points high in `textSecondary` | No |

- The question and answer sit 10 points apart. The content and footer sit `spacing12` (12 points) apart.
- The footer holds Copy on the left. The right group holds New conversation with its pencil glyph and the bordered Follow up capsule with its microphone glyph.
- The right group sits `spacing12` apart.
- Copy and New conversation are compact quiet capsules with 8 points of side padding. Follow up has 10 points of side padding.
- Copy alone hangs outside the leading inset, so its glyph stands on the 16 point line of the answer.
- The New conversation focus ring stands clear of Follow up.

## Sizes

- The whole panel height stays between `minimumHeight` (96 points) and `maximumHeight` (420 points).
- `chromeHeight` is 70 points: 32 points of vertical padding, a 26 point footer and 12 points of spacing.
- The notch caller passes `height - chromeHeight` as `contentHeight`, so the scroll viewport is smaller than the panel limits.
- A short or two-line answer fits its content with the board gaps and no empty height.
- The panel stays at actual size when the main window zooms.

## States

| State | What changes |
|---|---|
| Hover or pressed on Copy or New conversation | A plate shows |

## Behaviour

### Scrolling

- Long answers scroll while the footer stays reachable.
- The lower 24 points of the viewport fade while more of the answer follows.

### Actions

- Copy shows Copied after a copy and resets when the answer changes.
- New conversation ends the shown answer and starts listening for the next question.
- The close button only ends it.
- The follow-up field keeps Return reserved for typing.
- Reduce Motion removes no state.

## Keyboard and VoiceOver

### Keyboard

- Copy, New conversation and Follow up are native buttons with visible labels.

### VoiceOver

- VoiceOver reads the question, the answer as selectable text and the three actions in order.
- New conversation also carries help text and keeps its accessibility name.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `answer` | `String` | - | The answer words shown. | init |
| `question` | `String?` | - | The question the answer answers, when one stands. | init |
| `contentHeight` | `CGFloat` | - | The height of the answer content. | init |
| `accent` | `Color` | `TranscriberTheme.accent` | The indicator's color, which inks the panel's edge. | init |
| `onFollowUp` | `() -> Void` | - | Called when a follow up is chosen. | init |
| `onDismiss` | `() -> Void` | - | Called when the part is dismissed. | init |
| `onNewConversation` | `() -> Void` | - | Runs from the New conversation button. The notch owns the close button. | stored property |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `accent` | `#E6E6E6` | Fills for primary actions and selection. |
| `hardwareBlack` | `#000000` | The camera housing black the notch surfaces continue. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Other files

- Notch indicator controller file: `notch-indicator-controller.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `onDismiss` runs the New conversation button. The notch owns the close button.
- The models are `QuillAssistantLayout`, `QuillAssistantContent` and `QuillAssistantFooter`.
