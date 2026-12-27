<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/organisms/card.md -->
# Card

The card chrome of the main window: a rounded surface with a hairline edge.

![Card gallery](card.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `TranscriberCard` |
| Code | [`card.swift`](card.swift) |
| Follows | Untitled UI Card and shadcn/ui Card surface, in the Raycast warm ladder |

## When to use it

### Use it for

- A raised insights panel, a Today card or a grouped block of reading content with `style: .raised`.
- A Settings group, a People card, a template block or a clickable stat tile with `style: .inset`.

### Use something else

- A card that can be chosen, such as a use or model in setup: [Selectable card](../../molecules/selectable-card/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Content | The caller's content, drawn inside the inset | No |

- The card paints a fill in a rounded rectangle and strokes a 1 point edge inside the same shape.
- The fill is `backgroundRaised` and the edge is `surfaceBorder`. A stateful card can pass its own `fill` and `border` roles.
- An `accentSheen` gradient overlays the fill when passed.

## Variants

### Style

| Value | Looks like | Use it for |
|---|---|---|
| `raised` | A `cornerLarge` radius, 16 points | Panels and reading blocks |
| `inset` | A `cornerMedium` radius, 8 points | Settings groups and tiles |

- The `inset` property sets the padding, defaulting to `spacing16`.
- `showsBorder` turns the edge off for a filled tile with no border.
- There are two sizes only, so an off-scale radius snaps to one of them.

## States

| State | What changes |
|---|---|
| Rest | `backgroundRaised` fill and `surfaceBorder` edge. |
| Hover on an interactive card | The caller passes `backgroundHover` and `textSecondary` as fill and border. |

- The card itself never changes.

## Keyboard and VoiceOver

### Keyboard

- The card adds no keys and no focus ring of its own.
- An interactive card keeps the native `Button` around its content, so keyboard semantics stay with the control.
- A page that makes a card reorderable adds its own focus ring around the content, not inside the chrome.

### VoiceOver

- No widget pattern. The card adds no traits.
- An interactive card keeps its native `Button`, so VoiceOver semantics stay with the control.
- A reorderable card adds its own VoiceOver actions around the content, not inside the chrome.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `style` | `TranscriberCardStyle` | `.raised` | The style step the part takes. |
| `inset` | `CGFloat` | `TranscriberTheme.spacing16` | The inset in points the caller passes. |
| `fill` | `Color?` | `nil` | The surface fill, when the caller names one. |
| `border` | `Color?` | `nil` | The edge colour, when the caller names one. |
| `showsBorder` | `Bool` | `true` | Whether the card draws its border. |
| `accentSheen` | `LinearGradient?` | `nil` | The sheen gradient over the card face, when drawn. |
| `content` | `() -> Content` | - | The content the caller supplies. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `cornerLarge` | `16 px` | The corner of a card. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- About screen: `about-view.swift`
- Agent terminal screen: `agent-terminal-screen.swift`
- Chat skills manager screen: `chat-skills-manager-view.swift`
- Components screen: `design-system/components-screen.swift`
- Dictation formatting settings screen: `dictation-formatting-settings-view.swift`
- Feature tour screen: `feature-tour-view.swift`
- Granola import screen: `granola-import-view.swift`
- Insights ranking screen: `insights-ranking-view.swift`
- Insights screen: `insights-view.swift`
- Meeting detail screen: `meeting-detail-view.swift`
- Meeting dropped speaker names screen: `meeting-dropped-speaker-names-view.swift`
- Meeting media screen: `meeting-media-view.swift`
- Meeting split confirmation screen: `meeting-split-confirmation-view.swift`
- Meeting templates blocks screen: `meeting-templates-blocks-view.swift`
- Meetings cards screen: `meetings-cards-view.swift`
- Models compare screen: `models-compare-view.swift`
- Models screen: `models-view.swift`
- Onboarding screen: `onboarding-view.swift`
- People screen: `people-view.swift`
- Person card screen: `person-card-view.swift`
- Person details screen: `person-details-view.swift`
- Stats header screen: `stats-header-view.swift`

### Parts

- [Achievement badge](../achievement-badge/README.md), [Achievement card](../achievement-card/README.md), [Achievement gallery](../achievement-gallery/README.md)
- [Settings form skeleton](../settings-form-skeleton/README.md)

### Other files

- About acknowledgements file: `about-acknowledgements.swift`
- Calendar detail pane file: `calendar-detail-pane.swift`
- Calendar event editing file: `calendar-event-editing.swift`
- Calendar integration views file: `calendar-integration-views.swift`
- Compositions file: `overlay-artwork/compositions.swift`
- Iphone bridge card file: `iphone-bridge-card.swift`
- Meeting audio cleanup dialog file: `meeting-audio-cleanup-dialog.swift`
- Settings section list file: `settings-section-list.swift`
- Voice test card file: `voice-test-card.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- For an editable Insights card, keep `TranscriberCard` as the content and compose the grip, Hide button and drop mark around it.
- `InsightsEditableCard` is page-local and adds no editing state.
- Use `TranscriberGripDots`, the shared button styles, `TranscriberMenuTrigger` for Cards and `.transcriberItemContextMenu` for the card actions.
- The grip and a static card heading use `.dragHandCursor(isDragging:)`. It gives an open hand on hover and a closed hand through the drag.
- The Curiosities disclosure keeps the arrow because a click expands it.
- Never paint a raised fill and a `strokeBorder` in a rounded rectangle in a screen. Add a card style or a parameter instead.
