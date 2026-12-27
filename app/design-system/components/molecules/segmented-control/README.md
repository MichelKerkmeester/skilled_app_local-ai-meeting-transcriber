<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/molecules/segmented-control.md -->
# Segmented control

A row of mutually exclusive choices, such as view modes or a meeting start choice.

![Segmented control gallery](segmented-switch.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberSegmentedControl` |
| Code | [`segmented-control.swift`](segmented-control.swift) |
| Follows | Untitled UI's Button group, React Aria's ToggleButtonGroup, Ark UI's Segment Group and Mantine's SegmentedControl |

## When to use it

### Use it for

- Two or three views or modes that switch in place.
- The onboarding Ask me and Manual start choice at `regular` size.
- The Calendar page header Day, Week and Month choice (`style: .keyed`).
- A page-header choice with a key cap per segment (`style: .keyed`).
- A narrow panel that stacks switches: pass `fillsWidth: true`.

### Use something else

- Four or more choices: the Menu panel through `TranscriberMenuButton`.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Segments | The track and its row of segments | No |
| Segment icon | A `glyphSmall` glyph before the label | Yes |
| Segment label | `captionMedium` text, 12 points medium | No |
| Key cap | A `TranscriberShortcutHint` in the keyed style | Yes |
| Indicator | The chosen plate, and its outline where shown | Yes |
| Unset state | A quieter secondary face and the value Default | Yes |

- The switch track is `surfacePrimary`, a `surfaceBorder` hairline, a 2 point inset and an 8 point corner.
- The keyed track is `backgroundRaised` at `cornerMedium`, 28 points high, with a `surfaceBorder` hairline.
- A switch segment pads `spacing12` wide, or `spacing8` when compact.
- A keyed segment pads `spacing10` wide and is 24 points high.
- One label weight serves every state, so choosing never shifts width.
- Switch-only: `symbol`, `size`, `fillsWidth`, `selectedKind` and `unset`. Keyed-only: `shortcut` and its key cap.

## Variants

### Style

| Value | Looks like | Use it for |
|---|---|---|
| `switch` | Switch track with `selectedKind` on the chosen segment | Form and toolbar mode switches |
| `keyed` | Keyed track with the same `tinted` plate and outline on the chosen segment | A page-header choice with key caps |

### Size

| Value | Looks like | Use it for |
|---|---|---|
| `regular` | A 26 point segment in a 30 point track | A control alone in its row |
| `compact` | An 18 point segment in a 22 point track | A dense panel |
| `control` | Track 22, 28 or 36 points high, segment 4 points shorter | A switch sharing a row with buttons and fields |

### Selected kind

| Value | Looks like | Use it for |
|---|---|---|
| `primary` | Primary button kind with `onAccent` ink | A switch that is the page's own choice |
| `tinted` | `tinted` plate, `accentText` ink and selection outline | A filter below a page's primary action |
| `recording`, `secondary`, `raised`, `destructive`, `destructiveTinted`, `quiet` | That button kind | Not set by current screens |

### Fills width

| Value | Looks like | Use it for |
|---|---|---|
| `false` | The track fits its segments | A control alone in its row |
| `true` | Every segment takes an equal share of the column | A stack of switches that share one width in a narrow panel |

## States

| State | What changes |
|---|---|
| Rest | The chosen segment takes its kind |
| Hover | The shared button hover feedback shows on the pointer's segment |
| Pressed | The shared button pressed feedback shows |
| Focused | The shared focus ring shows only when keyboard navigation reaches a segment, never after a click |
| Selected | Takes its kind. Adds the outline for `tinted`, an unset option or a disabled control |
| Disabled | Text turns `textTertiary`. The chosen segment keeps its outline and draws no plate |

- Choosing cross-fades the fills briefly. Reduce Motion applies the change at once.

## Behaviour

### Unset options

- An option the caller marks `unset` takes a quieter secondary face with primary text and the selection outline.
- In the chat inspector Provider default is unset and hides the creativity slider. Custom takes the regular chosen face and reveals the slider.

## Keyboard and VoiceOver

### Keyboard

- Maps to a WAI-ARIA radio group in single selection.
- The arrows move to the adjacent segment, choose it and wrap at the ends. Home and End jump to the first and last.
- Each segment is a Button. With Keyboard navigation on, Tab reaches it and Space or Return chooses it.
- A click moves the keyboard only with Keyboard navigation on. Otherwise nothing moves.

### VoiceOver

- Reads the group label, then each segment name with the selected trait on the chosen one.
- `accessibilityTitle` names a segment whose drawn title is empty, such as an icon-only switch.
- A chosen unset segment reads Default as its value.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `options` | `[Option]` | - | The options to choose between. |
| `selection` | `Binding<Option>` | - | The chosen value, held by the caller. |
| `accessibilityLabel` | `String` | - | The spoken name for the part. |
| `selectedKind` | `TranscriberButtonStyle.Kind` | `.primary` | `.primary` for a switch that is the page's own choice, and `.tinted` for a filter that sits below a page's primary action. The keyed style ignores it and always takes the tinted plate. |
| `size` | `TranscriberSegmentedControl.Size` | `.regular` | The size step the part takes. |
| `style` | `TranscriberSegmentedControl.Style` | `.switch` | The style step the part takes. |
| `fillsWidth` | `Bool` | `false` | Stretches the switch track to its column and keeps the segments at the leading edge, for a stack of switches that share one width in a narrow panel. |
| `title` | `(Option) -> String` | - | The title for a segment, by option. |
| `symbol` | `(Option) -> String?` | `{ _ in nil }` | The glyph for a segment, by option. |
| `shortcut` | `(Option) -> TranscriberShortcut?` | `{ _ in nil }` | The keyboard shortcut for the part. |
| `accessibilityTitle` | `(Option) -> String?` | `{ _ in nil }` | The VoiceOver name of a segment whose visible title is empty, such as an icon-only view switch, so its name never comes from a glyph. |
| `unset` | `(Option) -> Bool` | `{ _ in false }` | Options that represent an unset default rather than a chosen value, such as Provider default on the chat creativity control. The chosen unset segment keeps a quieter secondary face. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 19 tokens</b></summary>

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

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Appearance screen: `appearance-view.swift`
- Calendar screen: `calendar-page-view.swift`
- Components screen: `design-system/components-screen.swift`
- Dictionary screen: `dictionary-view.swift`
- Insights ranking screen: `insights-ranking-view.swift`
- Insights screen: `insights-view.swift`
- Meeting detail screen: `meeting-detail-view.swift`
- Meeting templates screen: `meeting-templates-view.swift`
- Meetings screen: `meetings-view.swift`
- Onboarding screen: `onboarding-view.swift`

### Parts

- [Sample notes preview](../sample-notes-preview/README.md)

### Other files

- Chat settings inspector file: `chat-settings-inspector.swift`
- Meeting chat scope picker file: `meeting-chat-scope-picker.swift`
- Meeting page shells file: `meeting-page-shells.swift`
- Meeting screen source picker file: `meeting-screen-source-picker.swift`
- Meetings page controls file: `meetings-page-controls.swift`
- Notch instruction preview file: `notch-instruction-preview.swift`
- Sync origin display file: `sync-origin-display.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberSegmentedControlLogic` holds the radio group rules.
- Its hit outset is `max(0, 24 - plainSegmentHeight) / 2`, 3 points for the 18 point compact segment.
