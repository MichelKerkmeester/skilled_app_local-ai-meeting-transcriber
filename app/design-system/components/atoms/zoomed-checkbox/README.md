# Zoomed checkbox

The square check box of the app, which follows the zoom.

![Zoomed checkbox gallery](zoomed-checkbox.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `ZoomedCheckboxStyle` |
| Code | [`screen-control-styles.swift`](../../../../native/sources/native-app/design-system/atoms/screen-control-styles.swift) |
| Follows | Own design |

## When to use it

### Use it for

- A check box in a dialog, a settings row or a picker.

### Use something else

- An on and off setting: [Switch](../switch/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Box | A square at `cornerTiny`, scaled through `rem` | No |
| Label | The toggle label beside the box | Yes, with `showsLabel` |

- The check glyph uses the `line` weight.
- A mixed face fills like a ticked box and carries a dash, for a set that stands partly marked.
- The wash is darker while on because the ticked box is pale.
- `ZoomedCheckboxStyle.Face` draws the box alone, for a card that shows a tick and takes no click.

## States

| State | What changes |
|---|---|
| On | `accent` fill, `accent` edge and `onAccent` check glyph |
| Mixed | `accent` fill and edge with an `onAccent` dash |
| Off | `backgroundBase` fill and a `borderStrong` hairline |
| Hover | A `textPrimary` wash when off and a `shadow` wash when on |
| Pressed | The wash deepens to `stateOverlayPressed` |
| Focused | `transcriberFocusRing` draws around the box after keyboard navigation |
| Disabled | The box and tick dim as one flattened picture to `disabledGraphic`, 0.45 |

## Keyboard and VoiceOver

### Keyboard

- The box is a `Button`. Keyboard activation toggles it.

### VoiceOver

- The system toggle stands in for the box to VoiceOver through an accessibility representation with the system checkbox style.
- The representation never re-enters this style.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `showsLabel` | `Bool` | `false` | Whether the toggle label stands beside the box and ticks on click. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 24 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `stateOverlayPressed` | `0.11` | A neutral overlay over a filled face while pressed. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `opacityFaint` | `0.05` | The faintest plain opacity step. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `cornerTiny` | `4 px` | A tiny corner for a small mark. |
| `accent` | `#E6E6E6` | Fills for selection marks, check boxes, progress and played bars. Never the resting face of a button. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `onAccent` | `#454647` | Text and glyphs drawn on an `accent` mark: Iron, or white when white contrasts more. |
| `ZoomedCheckboxMetrics.mixedMarkWidth` | `8` | The dash of a mixed box, half the box wide so the fill still reads around it. |
| `ZoomedCheckboxMetrics.mixedMarkHeight` | `2` | - |
| `ZoomedCheckboxMetrics.checkGlyph` | `12` | The size of the check glyph inside the box. |
| `shadow` | `#000000` | Full-strength black for shadow and scrim fills, drawn with the opacity roles. |
| `ZoomedCheckboxMetrics.checkBoxSide` | `16` | The side the system box draws at actual size. Both lengths are scaled where they are drawn. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Components screen: `design-system/components-screen.swift`
- Dictionary review screen: `dictionary-review-view.swift`
- Dictionary screen: `dictionary-view.swift`
- Person card screen: `person-card-view.swift`

### Other files

- Calendar integration views file: `calendar-integration-views.swift`
- Dictionary browser views file: `dictionary-browser-views.swift`
- List components file: `list-components.swift`
- Meeting audio cleanup dialog file: `meeting-audio-cleanup-dialog.swift`
- Meeting chat scope picker file: `meeting-chat-scope-picker.swift`
- Meeting screen source picker file: `meeting-screen-source-picker.swift`
- Notes block editor file: `notes-block-editor.swift`
- Recording confirmation file: `recording-confirmation.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `ZoomedCheckboxStyle.Face(isOn:isMixed:overlayOpacity:)` takes an `isMixed` default of false and an `overlayOpacity` default of 0.
- The box runs `compositingGroup` before the disabled opacity.
