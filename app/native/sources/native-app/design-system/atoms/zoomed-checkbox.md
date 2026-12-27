# Zoomed checkbox

The square check box of the app, which follows the zoom. Tier 1, a single component.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `showsLabel` | `Bool` | `false` | Whether the toggle label stands beside the box and ticks on click. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots: the `box` and an optional `label`. The box is a 16 point square at `cornerTiny`. While on it fills `accent` with a check glyph in `onAccent` at a 12 point line weight. While off it fills `backgroundBase` with a `borderStrong` hairline. Hover and press lay their wash over the box, darker while on because the ticked box is pale. Keyboard focus draws the shared focus ring around the box.

**Variants and sizes.** No variant axis. `showsLabel` draws the toggle's label beside the box, and a click on it ticks too. The `Face` part draws the box alone, also for a card that shows a tick and takes no click.

**States.** On and off, hover, pressed, focused and disabled. A disabled box dims as one flattened picture to `disabledGraphic`, so the box and its tick stay apart.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `stateOverlayPressed` | `0.11` | A neutral overlay over a filled face while pressed. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `surfaceSelected` | `#26221F` | The plate of a selected row. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `opacityFaint` | `0.05` | The faintest plain opacity step. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `cornerTiny` | `4 px` | A tiny corner for a small mark. |
| `accent` | `#E6E6E6` | Fills for primary actions and selection. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `ZoomedCheckboxMetrics.checkGlyph` | `12` | The size of the check glyph inside the box. |
| `onAccent` | `#454647` | Text and glyphs drawn on an `accent` fill: Iron, or white when white contrasts more. |
| `shadow` | `#000000` | Full-strength black for shadow and scrim fills, drawn with the opacity roles. |
| `ZoomedCheckboxMetrics.checkBoxSide` | `16` | The side the system box draws at actual size. Both lengths are scaled where they are drawn. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |
| `accentStateShade` | `#454647` | Hover and pressed shading over an accent fill. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The system toggle stands in for the box to VoiceOver, through an accessibility representation with the system checkbox style, so the representation never re-enters this style.

**Usage.**

- Use it for a check box in a dialog, a settings row or a picker.
- Pass `showsLabel: true` where the label stands beside the box.
- Use `TranscriberSwitchStyle` for an on and off setting.
- Use `ZoomedCheckboxStyle.Face` where a card only shows a tick and takes no click.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/calendar-integration-views.swift`: Calendar integration views file, 1 mention.
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 2 mentions.
- `app/native/sources/native-app/dictionary-browser-views.swift`: Dictionary browser views file, 1 mention.
- `app/native/sources/native-app/dictionary-review-view.swift`: Dictionary review screen, 1 mention.
- `app/native/sources/native-app/list-components.swift`: List components file, 1 mention.
- `app/native/sources/native-app/meeting-audio-cleanup-dialog.swift`: Meeting audio cleanup dialog file, 1 mention.
- `app/native/sources/native-app/meeting-chat-scope-picker.swift`: Meeting chat scope picker file, 2 mentions.
- `app/native/sources/native-app/meeting-screen-source-picker.swift`: Meeting screen source picker file, 1 mention.
- `app/native/sources/native-app/notes-block-editor.swift`: Notes block editor file, 1 mention.
- `app/native/sources/native-app/person-card-view.swift`: Person card screen, 1 mention.
- `app/native/sources/native-app/recording-confirmation.swift`: Recording confirmation file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Zoomed checkbox gallery](../../../../../assets/screenshots/components/dark/zoomed-checkbox.png)

Swift: `ZoomedCheckboxStyle(showsLabel:)` and `ZoomedCheckboxStyle.Face(isOn:overlayOpacity:)` in `screen-control-styles.swift`.

## Source

- [`screen-control-styles.swift`](screen-control-styles.swift)
