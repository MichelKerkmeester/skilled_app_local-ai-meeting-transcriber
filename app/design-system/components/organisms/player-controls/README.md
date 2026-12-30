# Player controls

The transport row of the recording player: skip back, the play or pause circle and skip forward.

![Player controls gallery](player-controls.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `TranscriberPlayerControls` |
| Code | [`player-controls.swift`](../../../../native/sources/native-app/design-system/organisms/player-controls.swift) |
| Based on | [Untitled UI video players](https://www.untitledui.com/react/components/video-players) |
| Made for this app | Back and forward 15 seconds and Space for play over a meeting recording. |

## When to use it

### Use it for

- The transport row of `MeetingRecordingPlayerView`.
- The meeting page player keeps one row at every width (`keepsOneRow`). The waveform gives way first, then the Space key cap.
- A missing recording draws the same card with `isMissing` and says Recording unavailable.

### Use something else

- Other icon buttons and a non-media primary circle: [Button](../../atoms/button/README.md).
- Never add a private play button style.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Skip back | A quiet icon button with a counterclockwise arrow and a small 15 in 8 point digits | No |
| Play or pause | A circular button with a `surfaceSelected` fill, the strong edge and the `textPrimary` glyph | No |
| Skip forward | A quiet icon button with a clockwise arrow and the same 15 | No |

- The three buttons sit in a tight group, `spacing4` (4 points) apart.
- The play circle is `TranscriberPlayerMetrics.playSize` (30 points) with a `glyphMedium` (16 points) glyph.
- The skip buttons have `skipTarget` (28 points) targets and a `TranscriberStep.glyph20` glyph.

## States

| State | What changes |
|---|---|
| Hover | The play circle takes its hover shade and the skip buttons take the quiet fill |
| Pressed | The shade deepens |
| Focused | The shared `transcriberFocusRing` shows |
| Playing | The circle shows the pause glyph |
| Paused | The circle shows the play glyph, shifted 1 point right while paused |
| Disabled | While no recording is loaded, the circle takes a neutral fill and a tertiary glyph. A skip button draws no plate |

- A disabled control answers neither the pointer nor a press.

## Behaviour

### Disabled player

- The player around them turns off its speed chip and Space key cap with them.

## Keyboard and VoiceOver

### Keyboard

- Native buttons activate with Space, Return and the pointer.
- The player's Space monitor toggles playback when no text field holds the keyboard.

### VoiceOver

- The skip buttons read Back 15 seconds and Forward 15 seconds.
- The play button's help and label read Play recording or Pause recording.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `isPlaying` | `Bool` | - | Whether playback is running. |
| `isEnabled` | `Bool` | - | Whether the part can be used. |
| `onTogglePlayback` | `() -> Void` | - | Called when play or pause runs. |
| `onSkipBack` | `() -> Void` | - | Called when the reader skips back. |
| `onSkipForward` | `() -> Void` | - | Called when the reader skips forward. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `TranscriberPlayerMetrics.playGlyphNudge` | `rem(1)` | A play triangle looks left of centre until it moves this far right. |
| `TranscriberPlayerMetrics.playSize` | `30` | The size of the player play circle. |
| `TranscriberPlayerMetrics.skipGlyph` | `TranscriberStep.glyph20` | The size of a player skip glyph. |
| `TranscriberPlayerMetrics.skipLabelSize` | `8` | The font size of the player skip seconds label. |
| `TranscriberPlayerMetrics.skipTarget` | `28` | The target size of a player skip button. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Components screen: `design-system/components-screen.swift`
- Meeting recording player screen: `meeting-recording-player-view.swift`
- Meeting transcript player screen: `meeting-transcript-player-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- The play circle uses `TranscriberPlayerButtonStyle`, a `surfaceSelected` fill with a `textPrimary` glyph, the strong edge and lighter hover and press steps. It replaces the shared button depth lip because it sits over a waveform.
