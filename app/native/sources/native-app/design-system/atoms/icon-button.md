# Icon button

A square icon-only control with a shared hit target and the shared button chrome. Tier 1, a single component. Follows Untitled UI's icon-only button rule, a glyph with its own accessible label, and React Aria's Button for keyboard activation.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `size` | `TranscriberIconButtonStyle.Size` | `.regular` | The size step the part takes. | stored property, also .transcriberIcon(...) |
| `tone` | `TranscriberIconButtonStyle.Tone` | `.quiet` | The tone the part takes. | stored property, also .transcriberIcon(...) |
| `shape` | `TranscriberControlShape?` | `nil` | Nil takes the button corner of the shared chrome. | stored property, also .transcriberIcon(...) |
| `disabledPlate` | `Bool` | `true` | False draws a disabled button as its bare glyph, with no fill and no edge. | stored property, also .transcriberIcon(...) |
<!-- component-pages:properties:end -->

**Anatomy.** One slot, the icon label, drawn inside the square target. The button draws 22, 28 or 36 points depending on size. The click target keeps the 24 point floor of `TranscriberHitFloor`: a compact button draws 22 points and takes clicks one point above and below. Regular and large keep their drawn height as the target. The optional `TranscriberIconLabelStyle` pairs a glyph with a title in one horizontal label and sizes the glyph frame from the same control size.

**Variants and sizes.** Three axes: `size`, `tone` and `shape`. `size` is a `TranscriberControlSize`. `compact` draws 22 points with a 24 point target and `glyphSmall` 14. `regular` draws 28 with `glyphMedium` 16. `large` draws 36 with `glyphLarge` 20. `tone` picks `quiet`, `raised`, `secondary` or `primary` chrome. `shape` is rounded, capsule or circle. `TranscriberIconLabelStyle` takes the same size, optional spacing and `showsTitle`.

**States.** Rest, hover, pressed, focused and disabled through the shared button chrome. Quiet adds a neutral fill on hover and press. Raised and secondary carry edge depth. Primary keeps lifted depth. Keyboard navigation draws the shared `transcriberFocusRing`, and a mouse click leaves none. Disabled dims the ink. `disabledPlate: false` draws no fill and no edge on a disabled button.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `stateOverlayPressed` | `0.11` | A neutral overlay over a filled face while pressed. |
| `stateOverlayHover` | `0.06` | Shared neutral hover and pressed feedback steps for button fills, so every kind moves by the same two amounts. |
| `onAccent` | `#454647` | Text and glyphs drawn on an `accent` fill: Iron, or white when white contrasts more. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `accent` | `#E6E6E6` | Fills for primary actions and selection. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `accentStateShade` | `#454647` | Hover and pressed shading over an accent fill. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Native `Button` semantics. The glyph is hidden from VoiceOver, so the button must pass an accessibility label and help text. Return and Space activate it. The square click target never shrinks below the 24 point floor.

**Usage.**

- Use it for a single glyph action in a toolbar, header, field or row.
- Pass an accessibility label that names the action, never the glyph.
- Use `TranscriberButtonStyle` for a text action and `TranscriberSwitchStyle` for an on and off setting.
- Use `TranscriberPlayerButtonStyle` for a circular media play control over a waveform.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/calendar-event-editing.swift`: Calendar event editing file, through .transcriberIcon(...), 3 mentions.
- `app/native/sources/native-app/calendar-page-view.swift`: Calendar screen, through .transcriberIcon(...), 1 mention.
- `app/native/sources/native-app/chat-docked-column.swift`: Chat docked column file, through .transcriberIcon(...), 2 mentions.
- `app/native/sources/native-app/chat-page-view.swift`: Chat screen, through .transcriberIcon(...), 1 mention.
- `app/native/sources/native-app/chat-popover-chrome.swift`: Chat popover chrome file, through .transcriberIcon(...), 1 mention.
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, through .transcriberIcon(...), 3 mentions.
- `app/native/sources/native-app/design-system/molecules/transcript-turn.swift`: Transcript turn (design-system/molecules/transcript-turn.md), through .transcriberIcon(...), 1 mention.
- `app/native/sources/native-app/design-system/organisms/date-field.swift`: Date field, Calendar (design-system/organisms/date-field.md, design-system/organisms/calendar.md), through .transcriberIcon(...), 1 mention.
- `app/native/sources/native-app/design-system/organisms/detail-pane.swift`: Detail pane (design-system/organisms/detail-pane.md), through .transcriberIcon(...), 1 mention.
- `app/native/sources/native-app/dictation-formatting-settings-view.swift`: Dictation formatting settings screen, through .transcriberIcon(...), 1 mention.
- `app/native/sources/native-app/dictionary-review-view.swift`: Dictionary review screen, through .transcriberIcon(...), 4 mentions.
- `app/native/sources/native-app/dictionary-word-detail-view.swift`: Dictionary word detail screen, through .transcriberIcon(...), 1 mention.
- `app/native/sources/native-app/feature-tour-view.swift`: Feature tour screen, through .transcriberIcon(...), 1 mention.
- `app/native/sources/native-app/iphone-bridge-card.swift`: Iphone bridge card file, through .transcriberIcon(...), 1 mention.
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, through .transcriberIcon(...), 1 mention.
- `app/native/sources/native-app/meeting-dropped-speaker-names-view.swift`: Meeting dropped speaker names screen, through .transcriberIcon(...), 1 mention.
- `app/native/sources/native-app/meeting-participants-view.swift`: Meeting participants screen, through .transcriberIcon(...), 3 mentions.
- `app/native/sources/native-app/meeting-templates-view.swift`: Meeting templates screen, through .transcriberIcon(...), 3 mentions.
- `app/native/sources/native-app/models-compare-view.swift`: Models compare screen, through .transcriberIcon(...), 1 mention.
- `app/native/sources/native-app/models-list-layout.swift`: Models list layout file, through .transcriberIcon(...), 1 mention.
- `app/native/sources/native-app/people-table.swift`: People table file, through .transcriberIcon(...), 1 mention.
- `app/native/sources/native-app/person-card-view.swift`: Person card screen, through .transcriberIcon(...), 2 mentions.
- `app/native/sources/native-app/person-details-view.swift`: Person details screen, through .transcriberIcon(...), 2 mentions.
- `app/native/sources/native-app/settings-view.swift`: Settings screen, through .transcriberIcon(...), 2 mentions.
- `app/native/sources/native-app/shortcuts-view.swift`: Shortcuts screen, through .transcriberIcon(...), 2 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Icon button gallery](../../../../../assets/screenshots/components/dark/icon-button.png)

Swift: `TranscriberIconButtonStyle(size:tone:shape:disabledPlate:)` and `.transcriberIcon(size:tone:shape:disabledPlate:)` in `design-system/atoms/icon-button.swift`.

## Source

- [`icon-button.swift`](icon-button.swift)
