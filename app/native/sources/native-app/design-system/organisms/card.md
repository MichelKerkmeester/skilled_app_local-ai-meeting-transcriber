# Card

The one card chrome of the main window: a rounded surface with a hairline edge around a block of content. Tier 1, a single component. Follows Untitled UI's Card and shadcn/ui's Card surface, translated into the Raycast warm ladder.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `style` | `TranscriberCardStyle` | `.raised` | The style step the part takes. | init |
| `inset` | `CGFloat` | `TranscriberTheme.spacing16` | The inset in points the caller passes. | init |
| `fill` | `Color?` | `nil` | The surface fill, when the caller names one. | init |
| `border` | `Color?` | `nil` | The edge colour, when the caller names one. | init |
| `showsBorder` | `Bool` | `true` | Whether the card draws its border. | init |
| `accentSheen` | `LinearGradient?` | `nil` | The sheen gradient over the card face, when drawn. | init |
| `content` | `() -> Content` | - | The content the caller supplies. | init |
<!-- component-pages:properties:end -->

**Anatomy.** One slot, the content, drawn inside an inset. The card paints a fill in a rounded rectangle and strokes a one point edge inside the same shape. The fill is `backgroundRaised` and the edge is `surfaceBorder` unless a stateful card passes its own `fill` and `border` roles.

**Variants and sizes.** One axis, `style`, with `raised` (the `cornerLarge` radius, 16 points) and `inset` (the `cornerMedium` radius, 8 points). `inset` sets the padding, defaulting to `spacing16`. `showsBorder` can turn the edge off for a filled tile that has no border in the design. There are two sizes only, so an off-scale radius snaps to one of them.

**States.** Rest only by default. An interactive card that sits inside a `Button`, such as a stat card, passes `backgroundHover` and `textSecondary` as its fill and border while hovered. The card itself never changes.

A card that can be chosen, such as a use or a model in setup, is a `Button` with `TranscriberSelectableCardStyle(isSelected:)` from `design-system/molecules/selectable-card.swift`. It draws rest, hover, pressed, focused and selected, and the caller adds the selected trait.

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

**Keyboard and accessibility.** No widget pattern, static content. An interactive card keeps the native `Button` around its content so keyboard and VoiceOver semantics stay with the control. The card adds no traits and no focus ring of its own. A page that makes a card reorderable keeps those semantics and adds its own focus ring and VoiceOver actions around the content, not inside the shared chrome.

**Usage.**

- Use `TranscriberCard(style: .raised)` for an insights panel, a Today card or a grouped block of reading content.
- For an editable Insights card, keep `TranscriberCard` as the content and compose the grip, Hide button and drop mark around it. `InsightsEditableCard` is page-local and adds no editing state to this component. Use `TranscriberGripDots`, the shared button styles, `TranscriberMenuTrigger` for Cards and `.transcriberItemContextMenu` for the card actions. The grip and a static card heading use `.dragHandCursor(isDragging:)` for an open hand on hover and a closed hand throughout their own drag. The Curiosities disclosure keeps the arrow because a click expands it.
- Use `TranscriberCard(style: .inset)` for a Settings group, a People card, a template block or a clickable stat tile.
- Never paint a raised fill and a `strokeBorder` in a rounded rectangle in a screen. Add a card style or a parameter instead.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/about-acknowledgements.swift`: About acknowledgements file, 2 mentions.
- `app/native/sources/native-app/about-view.swift`: About screen, 1 mention.
- `app/native/sources/native-app/agent-terminal-screen.swift`: Agent terminal screen, 1 mention.
- `app/native/sources/native-app/calendar-detail-pane.swift`: Calendar detail pane file, 1 mention.
- `app/native/sources/native-app/calendar-event-editing.swift`: Calendar event editing file, 2 mentions.
- `app/native/sources/native-app/calendar-integration-views.swift`: Calendar integration views file, 2 mentions.
- `app/native/sources/native-app/chat-skills-manager-view.swift`: Chat skills manager screen, 1 mention.
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 2 mentions.
- `app/native/sources/native-app/design-system/organisms/achievement-card.swift`: Achievement badge, Achievement card, Achievement gallery (design-system/organisms/achievement-badge.md, design-system/organisms/achievement-card.md, design-system/organisms/achievement-gallery.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/setting-row.swift`: Settings form skeleton (design-system/organisms/settings-form-skeleton.md), 4 mentions.
- `app/native/sources/native-app/dictation-formatting-settings-view.swift`: Dictation formatting settings screen, 1 mention.
- `app/native/sources/native-app/feature-tour-view.swift`: Feature tour screen, 2 mentions.
- `app/native/sources/native-app/granola-import-view.swift`: Granola import screen, 2 mentions.
- `app/native/sources/native-app/insights-ranking-view.swift`: Insights ranking screen, 3 mentions.
- `app/native/sources/native-app/insights-view.swift`: Insights screen, 9 mentions.
- `app/native/sources/native-app/iphone-bridge-card.swift`: Iphone bridge card file, 1 mention.
- `app/native/sources/native-app/meeting-audio-cleanup-dialog.swift`: Meeting audio cleanup dialog file, 1 mention.
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, 2 mentions.
- `app/native/sources/native-app/meeting-dropped-speaker-names-view.swift`: Meeting dropped speaker names screen, 1 mention.
- `app/native/sources/native-app/meeting-media-view.swift`: Meeting media screen, 1 mention.
- `app/native/sources/native-app/meeting-split-confirmation-view.swift`: Meeting split confirmation screen, 1 mention.
- `app/native/sources/native-app/meeting-templates-blocks-view.swift`: Meeting templates blocks screen, 2 mentions.
- `app/native/sources/native-app/meetings-cards-view.swift`: Meetings cards screen, 1 mention.
- `app/native/sources/native-app/models-compare-view.swift`: Models compare screen, 3 mentions.
- `app/native/sources/native-app/models-view.swift`: Models screen, 2 mentions.
- `app/native/sources/native-app/onboarding-view.swift`: Onboarding screen, 8 mentions.
- `app/native/sources/native-app/overlay-artwork/compositions.swift`: Compositions file, 4 mentions.
- `app/native/sources/native-app/people-view.swift`: People screen, 1 mention.
- `app/native/sources/native-app/person-card-view.swift`: Person card screen, 1 mention.
- `app/native/sources/native-app/person-details-view.swift`: Person details screen, 1 mention.
- `app/native/sources/native-app/settings-section-list.swift`: Settings section list file, 1 mention.
- `app/native/sources/native-app/stats-header-view.swift`: Stats header screen, 1 mention.
- `app/native/sources/native-app/voice-test-card.swift`: Voice test card file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Card gallery](../../../../../assets/screenshots/components/dark/card.png)

Swift: `TranscriberCard(style:inset:fill:border:showsBorder:accentSheen:content:)` and `TranscriberCardStyle` in `design-system/organisms/card.swift`.

## Source

- [`card.swift`](card.swift)
- [`drag-hand-cursor.swift`](../atoms/drag-hand-cursor.swift)
