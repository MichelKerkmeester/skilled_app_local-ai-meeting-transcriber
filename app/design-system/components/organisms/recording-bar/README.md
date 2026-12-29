# Recording bar

The live recording row of a meeting: state, timer, capture mode, wave and controls.

![Recording bar gallery](recording-bar.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `TranscriberRecordingBar` |
| Code | [`recording-bar.swift`](../../../../native/sources/native-app/design-system/organisms/recording-bar.swift) |
| Follows | Untitled UI button and badge patterns |

## When to use it

### Use it for

- The top of the live recording page below the meeting header.

### Use something else

- While a meeting starts: `TranscriberStartingBar`, never this bar with a zero timer.
- A private recording row or a second stop button style: none.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Dot | A 7 point circle in the state ink | No |
| State word | "Recording" or "Paused" in the state ink | No |
| Timer | The tabular elapsed clock in `textPrimary` | Yes |
| Divider | A 1 point rule, 16 points high | Yes |
| Capture mode | A chip with its glyph, the mode and a caret, or plain text | Yes |
| Wave | The sound | No |
| Mark | A secondary button with a bookmark glyph and the word Mark | Yes |
| Pause or Resume | A secondary button with a pause or play glyph and its word | No |
| Stop | A recording button with a stop glyph and the word Stop | No |

- `TranscriberRecordingBarLogic` owns the words.
- `RecordingLevelHistory` keeps the last levels, ten a second, and says when it has been quiet for ten seconds.
- A level is the louder of the microphone and the call audio in a Live meeting, and the microphone alone in person. Both are root mean square in decibels against full scale.

## Sizes

- The row is `recordingBarHeight` (44 points), or `recordingBarShortHeight` (36 points) with `isShort`.
- The gap is `recordingBarGap` (12 points) and the margins are the page gutter.
- Every control is `recordingControlSize` (`.compact`), 22 points high with a hit area as high as a regular control.
- Two lines stand `recordingLineGap` (6 points) apart, 6 above and below.

## States

| State | What changes |
|---|---|
| Recording | The dot and word take `recording`. Stop keeps its coral fill because it ends the live state |
| Paused | The dot and word take amber `transcribing`, the word reads Paused and Pause becomes Resume. The wave is standing grey dots |
| Quiet | "No sound heard" shows in `warningText` before grey dots |
| Refused mode | A warning glyph, "Couldn't switch to Live meeting" and a quiet Try again show |
| Rest, hover, pressed, focused and disabled | These come from the shared secondary and recording button styles |

## Behaviour

### Row fit

- Words get the room first. The wave is the only part that flexes, down to its floor of `recordingWaveformWidth` (84 points).
- A short row gives way in one order. The gaps close to 8 points and the divider and the glyph beside the mode's word leave.
- Then the mode becomes its glyph. Then Mark becomes its glyph.
- The state word, the time, Pause and Stop always keep their words.
- The row stays one line from 520 points. Under that it takes two lines, Stop last at the right edge.
- On two lines the wave stands between Pause and Stop while it keeps its floor there, else on the first line.
- `captureMode` is empty when no mode is known. Without `captureSections` the mode is plain text.
- `isEnabled` disables Mark, Pause and Stop. It does not disable the capture-mode menu or Try again.

### Wave

- The wave is `recordingWaveformHeight` (22 points) high. Bars are `recordingWaveformBarWidth` (2 points) wide and `recordingWaveformBarGap` (2 points) apart.
- A dot is a quiet tenth of a second.
- A bar grows from -50 decibels to the full height at -14. Speech from -45 to -20 moves through most of it.
- A level rises faster than it falls, and is read at the same rate with Reduce Motion.

### Level

- Under -46 decibels a level is a dot.
- New bars enter at the right and travel left at one place a reading. The wave draws at up to 30 frames a second.
- It draws nothing while every bar it shows is a dot and wakes with the next sound.
- A pause and a switch of mode forget the call level.
- With Reduce Motion nothing travels and the bars fill as far as the sound is loud.

### Quiet

- With a live meter, the quiet count advances only from readings fed while the bar is installed and its window reports visible.
- Removing the bar stops its feed. A closed, minimised or fully covered window stops the meter.
- Covered-window or removed time adds no levels and no quiet seconds. Readings resume when the bar returns or the window becomes visible.
- Ten seconds in which the microphone and the call are both under -46 decibels show "No sound heard".
- The dots keep the wave's floor as a heard wave does, so words leave in the same order. Only the narrowest one line row gives the floor up.

### Starting bar

- `TranscriberStartingBar` stands in the same row until audio is recorded.
- It shows a small progress indicator, "Starting", one sentence of what the start waits for and Cancel.
- It has no coral, no timer and no waveform, because each of those tells that sound is recorded.

### Page rules

- Keep the model control out of the bar. A live meeting page draws it in the date line under its title at every width.
- Keep screen record and discard in the page action panel. Its keys also carry the mode and Mark.
- Pin levels in a picture with `meetingRecordingRenderLevels`, never with a fixed pattern in the app.

## Keyboard and VoiceOver

### Keyboard

- Pause, Mark and Stop are native buttons. The mode is a menu named "Capture mode" with the mode in force.

### VoiceOver

- VoiceOver reads the state word, timer, capture mode and button names.
- Pause reads `Pause recording` or `Resume recording`. Stop reads `Stop recording`.
- Mark stays named Mark when only its glyph fits.
- The dot and waveform are hidden from VoiceOver, so the state never rests on hue alone.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `elapsed` | `String` | - | The elapsed time words shown while recording. |
| `isPaused` | `Bool` | `false` | Whether recording stands paused. |
| `captureMode` | `String` | `""` | The words of the capture mode, "Live meeting" or "In person". |
| `captureSymbol` | `String` | `"mic"` | The glyph that stands for recording. |
| `captureSections` | `[TranscriberActionSection]` | `[]` | The two modes to choose from. Without them the mode is plain text. |
| `refusal` | `TranscriberRecordingBar.Refusal?` | `nil` | Why recording refuses to start, when it does. |
| `meter` | `MeetingLevelMeter?` | `nil` | The level of what the meeting records. Nil draws a flat wave. |
| `isEnabled` | `Bool` | `true` | Whether the part can be used. |
| `isShort` | `Bool` | `false` | A short page's lower row. |
| `onMark` | `(() -> Void)?` | `nil` | Called when the reader marks the moment. |
| `onTogglePause` | `() -> Void` | - | Called when the pause action runs. |
| `onStop` | `() -> Void` | - | Called when the reader stops recording. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 32 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `transcribing` | `#FFC531` | Transcriber extension amber: transcribing and processing. |
| `recording` | `#FF6363` | Live state, recording dots, waveforms and badges. |
| `MeetingPageMetrics.recordingWaveformBarGap` | `2` | The gap between recording waveform bars. |
| `MeetingPageMetrics.recordingWaveformBarWidth` | `2` | The width of a recording waveform bar. |
| `MeetingPageMetrics.recordingControlSize` | `.compact` | The step of every control of the bar. Their hit areas stay as high as a regular control. |
| `MeetingPageMetrics.recordingBarShortHeight` | `36` | The height of the recording bar on a short page. |
| `MeetingPageMetrics.recordingBarHeight` | `44` | The height of the recording bar. |
| `MeetingPageMetrics.recordingLineGap` | `6` | Between and around the two lines of a narrow window's bar. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `MeetingPageMetrics.recordingBarGap` | `12` | The gap between recording bar parts. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `MeetingPageMetrics.recordingDotSize` | `7` | The size of the recording dot. |
| `MeetingPageMetrics.recordingLabelSize` | `TranscriberStep.text13` | The font size of the recording bar title label. |
| `MeetingPageMetrics.recordingTimerSize` | `TranscriberStep.text13` | The font size of the recording timer. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `MeetingPageMetrics.recordingModeSize` | `TranscriberStep.text13` | The font size of the recording bar mode line. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `captionSemibold` | `fontSize 13 px, fontWeight 600` | The captionSemibold type role at 13 points with semibold weight. |
| `onRecordingFill` | `#000000` | Dark ink on a recording fill. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `MeetingPageMetrics.recordingDividerHeight` | `16` | The height of the vertical divider in the recording bar. |
| `MeetingPageMetrics.recordingWaveformWidth` | `84` | The width of the recording waveform. |
| `MeetingPageMetrics.recordingWaveformHeight` | `22` | The height of the recording waveform. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting detail screen: `meeting-detail-view.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberStartingBar` lives in [`starting-bar.swift`](../../../../native/sources/native-app/design-system/molecules/starting-bar.swift).
