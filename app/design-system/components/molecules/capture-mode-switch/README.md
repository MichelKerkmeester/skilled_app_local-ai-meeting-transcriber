# Capture mode switch

The one control that picks how a meeting listens, Live meeting or In person.

![Capture mode switch gallery](capture-mode-switch.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `MeetingCaptureModeSwitch` |
| Code | [`capture-mode-switch.swift`](../../../../native/sources/native-app/design-system/molecules/capture-mode-switch.swift) |
| Based on | [Untitled UI button groups](https://www.untitledui.com/react/components/button-groups), with React Aria ToggleButtonGroup |
| Made for this app | Two modes of a recording with Command-L. |

## When to use it

### Use it for

- Choosing a meeting's listening mode on Today cards, the floating transcript and the Meeting now overlay.
- The `named` style in the Meeting now overlay, so no decision rests on an icon alone.

### Use something else

- A one-off filter or value choice: [Choice chip](../choice-chip/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Bar | A [Segmented control](../segmented-control/README.md) with one button per mode | No |
| Glyph | One symbol at every size | No |
| Name | The mode name | Yes |

- Live meeting draws `person.2.wave.2` with sound arcs. In person draws `person.2` without arcs.
- Both icon forms use the 22 point compact control height.
- The switch draws nothing of its own. It passes its choices to the segmented control.

## Variants

### Style

| Value | Looks like | Use it for |
|---|---|---|
| `icon` | The glyph pair | Today cards and the floating transcript |
| `named` | Glyph and mode name | The Meeting now overlay |

### Size

| Value | Looks like | Use it for |
|---|---|---|
| `mini` | A 14 point glyph box | A narrow Today card timeline |
| `compact` | An 18 point glyph box | A card with room or a dense panel |

## States

| State | What changes |
|---|---|
| Rest | The chosen mode fills `surfaceSelected` and reads `textPrimary`, the other reads `textLabel` |
| Hover | The shared button hover treatment |
| Pressed | The shared button pressed treatment |
| Focused | The shared focus ring on the focused button |
| Disabled | The whole bar fades to `disabledGraphic` |

## Behaviour

- Arrow keys do not switch the mode, because a change acts on a running recording.

## Keyboard and VoiceOver

### Keyboard

- Two radio-like buttons. Return or Space activates the focused segment.
- The selected segment carries the trait.
- Command-L switches the mode.

### VoiceOver

- The control reads `Capture mode` with the mode label as its value.
- Each segment reads its visible label.
- The tooltip names the consequence and the Command-L switch.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `mode` | `MeetingCaptureMode` | - | The capture mode in use. |
| `size` | `MeetingCaptureModeSwitch.Size` | `.compact` | The size step the part takes. |
| `style` | `MeetingCaptureModeSwitch.Style` | `.icon` | The style step the part takes. |
| `modes` | `[MeetingCaptureMode]` | `MeetingCaptureModeControl.order` | The modes the control offers. A no-link event offers In person alone, never a silent flip of a hidden Live meeting segment. |
| `notice` | `String?` | `nil` | The notice words shown under the switch, when one stands. |
| `onSelect` | `(MeetingCaptureMode) -> Void` | - | Called when the reader chooses. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `MeetingCaptureModeSwitchMetrics.miniGlyphWidth` | `14` | - |
| `MeetingCaptureModeSwitchMetrics.compactGlyphWidth` | `18` | - |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Parts

- [Meeting now overlay](../../organisms/meeting-now-overlay/README.md)

### Other files

- Compositions file: `overlay-artwork/compositions.swift`
- Floating meeting transcript panel file: `floating-meeting-transcript-panel.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Copy and metrics live in `MeetingCaptureModeControl`.
- Both styles render through `TranscriberSegmentedControl`.
- States come from `TranscriberButtonStyle`.
