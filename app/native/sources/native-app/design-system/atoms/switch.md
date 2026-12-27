# Switch

The one switch style of the app. Tier 1, a single component. Follows the platform switch contract through SwiftUI's `ToggleStyle` and Raycast's switch treatment.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `size` | `TranscriberSwitchStyle.Size` | `.automatic` | The size step the part takes. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** One slot, the toggle label, which stays visually hidden because every switch sits beside its own row label. The track is a capsule and the knob is a circle. The on track uses `TranscriberTheme.toggleAccent`, which the theme sets to success green, and the off track uses `listBorder`. The knob is `textPrimary` white for the automatic sizes and `listAsh` for the compact off state.

**Variants and sizes.** One axis, `size`, with `automatic` and `compact`. `automatic` is 36 by 20 in every form and does not read `controlSize`, so a stepped control size cannot scale it twice. `compact` is 26 by 15 for a statline.

**States.** On and off, hover, pressed, focused and disabled. A disabled switch answers neither the pointer nor a press. Keyboard navigation draws the shared `transcriberFocusRing` around the capsule, and a mouse click leaves none. Disabled dims the track and knob to 45 percent. The knob slides with the shared feedback animation, which Reduce Motion removes.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `toggleAccentHex` | `successHex` | Success Green, the track of a switch that is on: an enabled setting reads as a state, the way a switch does in Raycast and macOS, and the system's white knob stays on top of it. |
| `listBorderHex` | `TranscriberPalette.slateHex` | Raycast's Slate: the edge of a disabled control and the track of a part that is not a control. An enabled edge takes `surfaceBorder`, and a field or check box `borderStrong`. |
| `textPrimaryHex` | `TranscriberPalette.whiteHex` | The hex form of the primary white ink. |
| `textLabelHex` | - | - |
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |
| `toggleAccent` | `#59D499` | The track of a switch that is on. Only `TranscriberSwitchStyle` draws it. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `shadow` | `#000000` | Full-strength black for shadow and scrim fills, drawn with the opacity roles. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Native `Toggle` semantics through an accessibility representation using the system switch style. Space toggles it. VoiceOver reads the toggle label and its on or off value. The track colour is never the only cue because the knob position and the spoken value carry the state.

**Usage.**

- Use `.toggleStyle(.transcriberSwitch)` for every switch in the app.
- Use `.toggleStyle(.transcriberCompactSwitch)` for the small stats line switch.
- Use `ZoomedCheckboxStyle` for a check box. Pass `showsLabel: true` where the label stands beside the box and a click on it ticks.
- Never give a plain switch a hue other than the shared toggle accent.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/about-view.swift`: About screen, through .transcriberSwitch, 1 mention.
- `app/native/sources/native-app/calendar-event-editing.swift`: Calendar event editing file, through .transcriberSwitch, 2 mentions.
- `app/native/sources/native-app/chat-settings-inspector.swift`: Chat settings inspector file, through .transcriberSwitch, 1 mention.
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, through .transcriberSwitch, 2 mentions.
- `app/native/sources/native-app/design-system/molecules/stats-line.swift`: Stats line (design-system/molecules/stats-line.md), through .transcriberCompactSwitch, 1 mention.
- `app/native/sources/native-app/design-system/organisms/setting-control.swift`: Setting control (design-system/organisms/setting-control.md), through .transcriberSwitch, 1 mention.
- `app/native/sources/native-app/meeting-templates-view.swift`: Meeting templates screen, through .transcriberSwitch, 2 mentions.
- `app/native/sources/native-app/mistral-connection-settings.swift`: Mistral connection settings file, through .transcriberSwitch, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Switch gallery](../../../../../assets/screenshots/components/dark/switch.png)

Swift: `TranscriberSwitchStyle(size:)` and the `.transcriberSwitch` and `.transcriberCompactSwitch` shorthands in `design-system/atoms/switch-style.swift`.

## Source

- [`switch-style.swift`](switch-style.swift)
