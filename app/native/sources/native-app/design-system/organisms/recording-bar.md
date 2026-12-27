# Recording bar

The live recording state row of the meeting page: the recording dot, state word, elapsed timer, capture mode, the sound the meeting records, and the Mark, Pause and Stop controls. Tier 1, a single organism built from the shared buttons and icons. Follows Untitled UI's button and badge patterns.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `elapsed` | `String` | - | The elapsed time words shown while recording. | stored property |
| `isPaused` | `Bool` | `false` | Whether recording stands paused. | stored property |
| `captureMode` | `String` | `""` | The words of the capture mode, "Live meeting" or "In person". | stored property |
| `captureSymbol` | `String` | `"mic"` | The glyph that stands for recording. | stored property |
| `captureSections` | `[TranscriberActionSection]` | `[]` | The two modes to choose from. Without them the mode is plain text. | stored property |
| `refusal` | `TranscriberRecordingBar.Refusal?` | `nil` | Why recording refuses to start, when it does. | stored property |
| `meter` | `MeetingLevelMeter?` | `nil` | The level of what the meeting records. Nil draws a flat wave. | stored property |
| `isEnabled` | `Bool` | `true` | Whether the part can be used. | stored property |
| `isShort` | `Bool` | `false` | A short page's lower row. | stored property |
| `onMark` | `(() -> Void)?` | `nil` | Called when the reader marks the moment. | stored property |
| `onTogglePause` | `() -> Void` | - | Called when the pause action runs. | stored property |
| `onStop` | `() -> Void` | - | Called when the reader stops recording. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** A 7 point recording dot, `Recording` or `Paused` in the state ink, the tabular elapsed timer, a 16 point divider, the capture mode as a chip with its glyph and a caret, the wave and the trailing Mark, Pause or Resume and Stop buttons. `TranscriberRecordingBarLogic` owns the words. `RecordingLevelHistory` keeps the last levels, ten a second, and says when it has been quiet for ten seconds. A level is the louder of the microphone and the call audio in a Live meeting and the microphone alone in person, both measured as the root mean square in decibels against full scale.

**Starting.** `TranscriberStartingBar` stands in the same row until audio is recorded. It shows a small progress indicator, `Starting`, one sentence that says what the start waits for and Cancel. It has no coral, no timer and no waveform, because each of those tells that sound is recorded.

**Variants and sizes.** A 44 point row with the page gutter as its horizontal margins and a 12 point gap, 36 points with `isShort` on a short page. Every control is `compact`, 22 high, and takes clicks over the 28 points of a regular control. The two lines of a narrow window stand 6 apart with 6 above and below. `isPaused` swaps the coral dot and word to the amber transcribing role and the Pause title to Resume. `captureMode` is empty when no mode is known, and without `captureSections` it is plain text. `meter` is the live level, and nil draws a flat wave. `isEnabled` disables Mark, Pause and Stop. It does not disable the capture-mode menu or Try again. Words get the room first and the wave is the only part that flexes, down to its floor of 84 points. A row short of room gives way in one order: the gaps close to 8 points and the divider and the glyph beside the mode's word leave, the mode becomes its glyph, then Mark becomes its glyph. The state word, the time, Pause and Stop always keep theirs. The row stays one line from 520 points. Under that it takes two lines with Stop last at the right edge.

**Wave.** 22 high, bars 2 wide and 2 apart. A dot is a quiet tenth of a second, and a bar grows from -50 decibels to the full height at -14, so speech from -45 to -20 moves through most of it. A level rises faster than it falls, and is read at the same rate with Reduce Motion. Under -46 decibels a level is a dot. New bars enter at the right and travel left at one place a reading, drawn at up to 30 frames a second by the wave alone. It draws nothing while every bar it shows is a dot and wakes with the next sound. A pause and a switch of mode forget the call level. On two lines the wave stands between Pause and Stop while it keeps its floor there, and else on the first line.

**States.** Recording, paused, quiet and refused. With a live meter, the quiet count advances only from readings fed while the bar is installed and its window reports visible. Removing the bar stops its feed. A closed, minimised or fully covered window stops the meter. Covered-window or removed time adds no levels and no quiet seconds, and readings resume when the bar returns or the window becomes visible. Ten seconds in which the microphone and the call are both under -46 decibels show "No sound heard" in the warning ink before grey dots. The dots keep the wave's floor as a heard wave does, so words leave in the same order, and only the narrowest one line row gives the floor up. A paused wave is standing grey dots. A mode the meeting could not take shows a warning glyph, "Couldn't switch to Live meeting" and a quiet Try again. With Reduce Motion nothing travels and the bars fill as far as the sound is loud. Rest, hover, pressed, focused and disabled states come from the shared secondary and recording button styles. Stop keeps the coral fill because it ends the live state. A paused row turns amber and names the state in words.

## Tokens

<!-- component-pages:tokens:start -->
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
| `MeetingPageMetrics.recordingLabelSize` | `14` | The font size of the recording bar title label. |
| `MeetingPageMetrics.recordingTimerSize` | `14` | The font size of the recording timer. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `MeetingPageMetrics.recordingModeSize` | `13` | The font size of the recording bar mode line. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `captionSemibold` | `fontSize 12 px, fontWeight 600` | The captionSemibold type role at 12 points with semibold weight. |
| `onRecordingFill` | `#000000` | Dark ink on a recording fill. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `MeetingPageMetrics.recordingDividerHeight` | `16` | The height of the vertical divider in the recording bar. |
| `MeetingPageMetrics.recordingWaveformWidth` | `84` | The width of the recording waveform. |
| `MeetingPageMetrics.recordingWaveformHeight` | `22` | The height of the recording waveform. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Pause is a native button with a `Pause recording` or `Resume recording` tooltip. Mark is a native button named Mark, also when only its glyph fits. The mode is a menu named "Capture mode" with the mode in force. Stop is a native button with a `Stop recording` tooltip. VoiceOver reads the state word, timer, capture mode and button names. The dot and waveform are hidden from VoiceOver, so the state never rests on hue alone.

**Usage.**

- Use `TranscriberRecordingBar` at the top of the live recording page below the meeting header.
- Use `TranscriberStartingBar` in its place while a meeting starts, and never the recording bar with a zero timer.
- Keep the model control out of the bar. A live meeting page draws it in the date line under its title at every width.
- Keep screen record and discard in the page action panel. The panel and the keys also carry the mode and Mark.
- Pin levels in a picture with `meetingRecordingRenderLevels`, never with a fixed pattern in the app.
- Do not draw a private recording row or a second stop button style.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, 3 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Recording bar gallery](../../../../../assets/screenshots/components/dark/recording-bar.png)

Swift: `TranscriberRecordingBar` and `TranscriberRecordingBarLogic` in `design-system/organisms/recording-bar.swift`, `TranscriberStartingBar` in `design-system/molecules/starting-bar.swift`.

## Source

- [`recording-bar.swift`](recording-bar.swift)
- [`starting-bar.swift`](../molecules/starting-bar.swift)
