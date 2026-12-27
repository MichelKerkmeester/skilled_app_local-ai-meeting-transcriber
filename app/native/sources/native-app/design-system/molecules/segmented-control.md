# Segmented control

A row of mutually exclusive choices, such as the folder browser's view modes, the Meetings and People switch or the onboarding meeting start sentence. Tier 1, a single configurable component with two styles. Follows Untitled UI's Button group for the track and segment anatomy, React Aria's ToggleButtonGroup for single selection, Ark UI's Segment Group for the radio group parts and Mantine's SegmentedControl for the sliding indicator.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `options` | `[Option]` | - | The options to choose between. | init |
| `selection` | `Binding<Option>` | - | The chosen value, held by the caller. | init |
| `accessibilityLabel` | `String` | - | The spoken name for the part. | init |
| `selectedKind` | `TranscriberButtonStyle.Kind` | `.primary` | `.primary` for a switch that is the page's own choice, and `.tinted` for a filter that sits below a page's primary action. The keyed style ignores it and always takes the tinted plate. | init |
| `size` | `TranscriberSegmentedControl.Size` | `.regular` | The size step the part takes. | init |
| `style` | `TranscriberSegmentedControl.Style` | `.switch` | The style step the part takes. | init |
| `fillsWidth` | `Bool` | `false` | Stretches the switch track to its column and keeps the segments at the leading edge, for a stack of switches that share one width in a narrow panel. | init |
| `title` | `(Option) -> String` | - | The title for a segment, by option. | init |
| `symbol` | `(Option) -> String?` | `{ _ in nil }` | The glyph for a segment, by option. | init |
| `shortcut` | `(Option) -> TranscriberShortcut?` | `{ _ in nil }` | The keyboard shortcut for the part. | init |
| `accessibilityTitle` | `(Option) -> String?` | `{ _ in nil }` | The VoiceOver name of a segment whose visible title is empty, such as an icon-only view switch, so its name never comes from a glyph. | init |
| `unset` | `(Option) -> Bool` | `{ _ in false }` | Options that represent an unset default rather than a chosen value, such as Provider default on the chat creativity control. The chosen unset segment keeps a quieter secondary face. | init |
<!-- component-pages:properties:end -->

**Anatomy.** Five slots: `segments` is the track, `segment icon` is an optional glyph, `segment label` is the 12 point label, `key cap` is the optional shortcut hint in the keyed style and `indicator` is the chosen plate. In the switch style the track is `surfacePrimary` at 8 points and the chosen segment draws its button kind, in the keyed style the track is `backgroundRaised` at corner 8 and 28 points high with a `surfaceBorder` edge and the chosen segment sits on the tinted plate with its selection outline.

**Variants and sizes.** `symbol`, `size`, `fillsWidth`, `selectedKind` and `unset` are switch-only. `fillsWidth` stretches the switch track to its column and gives every segment an equal share of that width. `style` has `switch` and `keyed`. `size` has `regular` (26 point segment in a 30 point track, for a control alone in its row) and `compact` (18 point segment in a 22 point track, for a dense panel). `control(_:)` takes a `TranscriberControlSize` and makes the whole track exactly 22, 28 or 36 points high, for a switch that shares a row with buttons and fields. `selectedKind` is the button kind the chosen switch segment takes: `primary`, `recording`, `secondary`, `raised`, `tinted`, `destructive`, `destructiveTinted` or `quiet`. A compact segment draws 18 points high inside its 22-point track and takes clicks 3 points above and below that segment, for a 24-point target. Regular draws 26 points inside 30. Control-sized segments draw control height - 4. The vertical outset is `max(0, 24 - plainSegmentHeight) / 2`. Keyed draws the title and optional key cap on the regular 28-point track with the tinted plate. The Calendar page header uses it for Day, Week and Month.

**States.** Rest, hover, pressed, focused, selected and disabled come from the shared button style in the switch style. The chosen segment takes its kind, and a `tinted` choice adds the selection outline so the state never rests on the tint alone. Focus rings appear only when keyboard navigation reaches a segment, never after a mouse click. An `unset` option is a distinct unset state: the chat inspector's Provider default segment keeps a quieter secondary face with primary text and the selection outline, and reads Default to VoiceOver rather than a chosen value, and Custom takes the regular chosen face while it reveals the creativity slider. One label weight serves both states, so choosing never shifts a segment's width. The keyed style takes the same tinted plate and outline for its chosen segment, so the two styles read as one chosen state. Disabled segments draw in `textTertiary` and keep the selection outline for every kind, so the chosen segment stays visible and never reads dimmer than its neighbours. A disabled segment draws no plate or edge of its own, since the track is its plate.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `compactControlHeight` | `22 px` | The height of a compact control. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `onAccent` | `#454647` | Text and glyphs drawn on an `accent` fill: Iron, or white when white contrasts more. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `controlHeight` | `28 px` | The height of a regular control. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Maps to the WAI-ARIA radio group in single selection. The arrows move to the adjacent segment and choose it, wrapping at the ends, and Home and End jump to the first and last. Each segment is a Button, so with macOS Keyboard navigation on Tab reaches it and Space or Return chooses it. A click moves the keyboard to the segment only then. Otherwise the keyboard stays where it was, so a click never selects a text field of the page. VoiceOver reads the group label, then each segment's name with the selected trait on the chosen one.

**Usage.**

- Use it for two or three views or modes that switch in place.
- Use the `regular` size for the onboarding Ask me and Manual meeting start choice.
- Use the `keyed` style where each segment shows its own key cap on a page header.
- Pass `fillsWidth: true` in a narrow panel that stacks several switches, so their tracks share one width and every segment takes an equal share.
- Use the Menu panel through `TranscriberMenuButton` for four or more choices.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/appearance-view.swift`: Appearance screen, 2 mentions.
- `app/native/sources/native-app/calendar-page-view.swift`: Calendar screen, 1 mention.
- `app/native/sources/native-app/chat-settings-inspector.swift`: Chat settings inspector file, 1 mention.
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 1 mention.
- `app/native/sources/native-app/design-system/molecules/sample-notes-preview.swift`: Sample notes preview (design-system/molecules/sample-notes-preview.md), 1 mention.
- `app/native/sources/native-app/dictionary-view.swift`: Dictionary screen, 1 mention.
- `app/native/sources/native-app/insights-ranking-view.swift`: Insights ranking screen, 1 mention.
- `app/native/sources/native-app/insights-view.swift`: Insights screen, 1 mention.
- `app/native/sources/native-app/meeting-chat-scope-picker.swift`: Meeting chat scope picker file, 1 mention.
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, 1 mention.
- `app/native/sources/native-app/meeting-page-shells.swift`: Meeting page shells file, 1 mention.
- `app/native/sources/native-app/meeting-screen-source-picker.swift`: Meeting screen source picker file, 1 mention.
- `app/native/sources/native-app/meeting-templates-view.swift`: Meeting templates screen, 1 mention.
- `app/native/sources/native-app/meetings-page-controls.swift`: Meetings page controls file, 1 mention.
- `app/native/sources/native-app/meetings-view.swift`: Meetings screen, 1 mention.
- `app/native/sources/native-app/notch-instruction-preview.swift`: Notch instruction preview file, 1 mention.
- `app/native/sources/native-app/onboarding-view.swift`: Onboarding screen, 1 mention.
- `app/native/sources/native-app/sync-origin-display.swift`: Sync origin display file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Segmented control gallery](../../../../../assets/screenshots/components/dark/segmented-switch.png)

Swift: `TranscriberSegmentedControl(options:selection:accessibilityLabel:selectedKind:size:style:fillsWidth:title:symbol:shortcut:accessibilityTitle:unset:)` in `segmented-control.swift`, with the radio group model `TranscriberSegmentedControlLogic`.

## Source

- [`segmented-control.swift`](segmented-control.swift)
