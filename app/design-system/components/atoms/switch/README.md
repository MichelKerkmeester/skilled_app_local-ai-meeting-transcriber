# Switch

The one switch style of the app.

![Switch gallery](switch.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `TranscriberSwitchStyle` |
| Code | [`switch-style.swift`](../../../../native/sources/native-app/design-system/atoms/switch-style.swift) |
| Based on | [Untitled UI toggles](https://www.untitledui.com/react/components/toggles), with SwiftUI ToggleStyle |
| Made for this app | 36 by 20 in every place, the size of their small toggle. Green says on. |

## When to use it

### Use it for

- Every switch in the app, with `.toggleStyle(.transcriberSwitch)`.
- The small stats line switch, with `.toggleStyle(.transcriberCompactSwitch)`.

### Use something else

- A check box: [Zoomed checkbox](../zoomed-checkbox/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Label | The toggle label, visually hidden, because every switch sits beside its row label | No |

- The track is a capsule and the knob is a circle.
- A shade keeps the knob apart from the track at the automatic size only.
- The style draws the switch itself because the native switch ignores the tint while its window is not key.
- Never give a switch another hue than `toggleAccent`.

## Sizes

| Size | Track | Knob | Use it for |
|---|---|---|---|
| `automatic` | 36 by 20 points | 16 points | The form switch, the default |
| `compact` | 26 by 15 points | 11 points | The small Privacy switch of a stats line |

- `automatic` does not read `controlSize`, so a stepped size cannot scale it twice.
- Both sizes keep a 24 point hit extent.
- The switch follows the zoom once.

## States

| State | What changes |
|---|---|
| On and off | The track uses `toggleAccent` on and `listBorder` off. The knob moves, is `textPrimary`, and the compact off knob is `textLabel` |
| Hover | The track takes `stateOverlayHover` |
| Pressed | The track takes `stateOverlayPressed` |
| Focused | `transcriberFocusRing` draws around the capsule after keyboard navigation, so a mouse click leaves none |
| Disabled | The track and knob dim as one to `disabledGraphic`, 0.45. They answer neither pointer nor press |

- The knob slides with the shared animation, which Reduce Motion removes.

## Keyboard and VoiceOver

### Keyboard

- Native `Toggle` semantics through an accessibility representation using the system switch style.
- Space toggles it.

### VoiceOver

- VoiceOver reads the toggle label and its on or off value.
- The track colour is never the only cue. Knob position and the spoken value carry the state.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `size` | `TranscriberSwitchStyle.Size` | `.automatic` | The size step the part takes. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `toggleAccentHex` | `successHex` | Success Green, the track of a switch that is on: an enabled setting reads as a state, the way a switch does in Raycast and macOS, and the system's white knob stays on top of it. |
| `surfaceMarkHex` | `TranscriberPalette.ironHex` | Raycast Iron for initials, an icon square and the label on a Mist fill. |
| `textPrimaryHex` | `TranscriberPalette.whiteHex` | The hex form of the primary white ink. |
| `textLabelHex` | `TranscriberPalette.ashHex` | Raycast Ash for labels in a detail pane and a keyboard list. It stays lighter than the tertiary text step, so it keeps its contrast on a selected row. |
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |
| `toggleAccent` | `#59D499` | The track of a switch that is on. Only `TranscriberSwitchStyle` draws it. |
| `surfaceMark` | `#454647` | Initials, an icon square and a label on a Mist fill. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `shadow` | `#000000` | Full-strength black for shadow and scrim fills, drawn with the opacity roles. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- About screen: `about-view.swift`, through .transcriberSwitch
- Calendar screen column screen: `calendar-screen-column-view.swift`, through .transcriberSwitch
- Components screen: `design-system/components-screen.swift`, through .transcriberSwitch
- Meeting templates screen: `meeting-templates-view.swift`, through .transcriberSwitch

### Parts

- [Setting control](../../organisms/setting-control/README.md), through .transcriberSwitch
- [Stats line](../../molecules/stats-line/README.md), through .transcriberCompactSwitch

### Other files

- Calendar event editing file: `calendar-event-editing.swift`, through .transcriberSwitch
- Calendar screen event form file: `calendar-screen-event-form.swift`, through .transcriberSwitch
- Chat settings inspector file: `chat-settings-inspector.swift`, through .transcriberSwitch
- Insights card editing file: `insights-card-editing.swift`, through .transcriberSwitch
- Mistral connection settings file: `mistral-connection-settings.swift`, through .transcriberSwitch
<!-- component-pages:where-used:end -->

## Notes for engineers

- The knob shade is 0.3 opacity with a 1 point blur and 0.5 point drop.
