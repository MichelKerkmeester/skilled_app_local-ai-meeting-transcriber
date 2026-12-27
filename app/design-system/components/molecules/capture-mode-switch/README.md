<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/molecules/capture-mode-switch.md -->
# Capture mode switch

The one control that picks how a meeting listens, Live meeting or In person.

![Capture mode switch gallery](capture-mode-switch.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `MeetingCaptureModeSwitch` |
| Code | [`capture-mode-switch.swift`](capture-mode-switch.swift) |
| Follows | React Aria ToggleButtonGroup and Ark UI Segment Group |

## When to use it

### Use it for

- Choosing a meeting's listening mode on Today cards, the floating transcript and the Meeting now overlay.
- The `named` style in the Meeting now overlay, so no decision rests on an icon alone.

### Use something else

- A one-off filter or value choice: [Choice chip](../choice-chip/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Track | One segment per mode on `surfacePrimary` with a 1 point `surfaceBorder` edge | No |
| Segment glyph | One symbol at every size | No |
| Segment label | The mode label at 12 points medium | Yes |
| Segment plate | The selected plate | No |

- The track has a 2 point inset and 8 point corner.
- Live meeting draws `person.2.wave.2` with sound arcs. In person draws `person.2` without arcs.
- The named style puts `namedSpacing` between glyph and label.
- Both icon forms use the 22 point compact control height.

## Variants

### Style

| Value | Looks like | Use it for |
|---|---|---|
| `icon` | The glyph pair | Today cards and the floating transcript |
| `named` | Fixed segments of 132 and 112 points with their mode labels | The Meeting now overlay |

### Size

| Value | Looks like | Use it for |
|---|---|---|
| `mini` | A 20 by 18 point segment | A narrow Today card timeline |
| `compact` | A 26 by 18 point segment | A card with room or a dense panel |

## States

| State | What changes |
|---|---|
| Rest | The selected mode reads `accentText`, others `textSecondary` |
| Hover | The shared button hover treatment |
| Pressed | The shared button pressed treatment |
| Focused | One shared focus ring around the whole track |
| Selected | The segment fills `tinted` with its selection outline |
| Disabled | Glyphs and labels take `textTertiary` |

## Behaviour

### Named track

- The named track is 30 points high with 26 point segments alone, or 28 high with 24 point segments beside another control.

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
| `standsAlone` | `Bool` | `true` | False where a named switch shares its line with another control. |
| `onSelect` | `(MeetingCaptureMode) -> Void` | - | Called when the reader chooses. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 13 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `MeetingCaptureModeSwitchMetrics.inset` | `TranscriberStep.space2` | The track inset of the capture mode switch. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `MeetingCaptureModeSwitchMetrics.iconMiniSegment` | `CGSize(width: 20, height: TranscriberControlSize.compact.height - 2 * inset)` | Both icon forms stand with their track at the dense control height. The mini form is only narrower, so a narrow card keeps room for its start time. |
| `MeetingCaptureModeSwitchMetrics.iconCompactSegment` | `CGSize(width: 26, height: TranscriberControlSize.compact.height - 2 * inset)` | The segment size of the compact icon capture mode switch. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `MeetingCaptureModeSwitchMetrics.namedSpacing` | `TranscriberStep.space6` | The gap between the named capture mode segments. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `MeetingCaptureModeSwitchMetrics.minimumHitHeight` | `24` | The least height of the area that takes a click, however low the segment is drawn. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |

</details>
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
- Both styles share `MeetingCaptureModeSegmentButton`.
- States come from `TranscriberButtonStyle`.
