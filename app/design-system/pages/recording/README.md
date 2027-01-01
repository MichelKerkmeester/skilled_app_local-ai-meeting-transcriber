# Recording

The recording surfaces show the floating indicator, the meeting recorder card, live captions and the notch.

![Recording](../meeting/screenshots/07-meeting-recording-side-by-side.png)

| Fact | Value |
|---|---|
| Opens from | While a meeting or dictation records, Recording indicator setting |
| Main code | [`meeting-recorder-view.swift`](../../../native/sources/native-app/meeting-recorder-view.swift) |
| Island | [`recording-island.swift`](../../../native/sources/native-app/recording-island.swift) |
| Words | [`meeting-recorder-view.swift`](../../../native/sources/native-app/meeting-recorder-view.swift), [`meeting-discard.swift`](../../../native/sources/native-app/meeting-discard.swift) |

## What you can do

- See the recording state, recorded time, sound and Pause and Stop while a meeting records.
- Hover the line to open the recorder card with Open, Mark, Note, Pause and Stop.
- Type a note in the card and add it with Return.
- Right-click for Discard, or Option-click to discard, or pick a capture mode while live transcript is off.
- Read live captions under the card and scroll back through them.
- Pause or resume recording from the line, the card or the floating transcript.
- Choose the Classic, Minimal or Notch recording indicator style.
- Stop and discard a live or processing recording after confirmation.

### Hidden window

- Hide the window to a small dot for the running meeting.
- Set every meeting to start as the dot in Settings, Appearance.

## Layout

| Area | Holds |
|---|---|
| Recorder line | Recording dot, time, sound or notice, Pause and Stop |
| Recorder card | Meeting title, state and time, Open, sound, Mark, Note, Pause and Stop |
| Hidden dot | A 28 point plate with the recording mark, in the window's place |
| Note field | One field inside the card, under the actions |
| Live transcript | Header with pause, hide and copy, model row and captions |
| Meeting header | Path crumb, title, meta line, status tag and Stop |

- The floating recorder line is 416 points wide and 48 points high. The card opens at the same width on hover.
- The floating transcript panel is 360 by 320 points and sits under the card.
- The notch keeps the 110 and 78 point wings around the camera housing.
- The meeting page header stays slim. The Notes and Transcript tabs sit under the player.

## States

| State | What shows |
|---|---|
| Recording | Red dot, recorded time, live waveform, Pause and Stop |
| Starting meeting | `Starting meeting`, with no waveform and no live controls |
| Hidden | A small dot with a red mark, amber while paused |
| Paused | Amber dot, `Paused`, standing clock and Resume |
| Dictating in a meeting | `Dictating`, meeting status, waveform and Finish and Cancel dictation |
| Live text stopped | The notice takes the sound place and keeps its text in the tooltip |
| Lost sound | One amber line takes the sound place on the recorder and the time's place in the notch island. The tooltip holds the full words |
| Live transcript | `Following live` while at the newest line, `Paused` when paused |
| Indicator style | Classic, Minimal and Notch rows with At rest and Recording previews |
| Notch instruction | Listening, Working, Needs approval and Complete states |

## Rules

### Size and place

- The floating recorder stays at actual size through `TranscriberTheme.fixed`. Its host sets `transcriberZoomExempt`.
- It takes the keyboard only while the note field is open. A note left open over a dictation takes typing again after a click.
- A press on the line opens the app and a drag moves it.
- The recorder keeps its place among the ten places and at a dragged point.
- On a screen narrower than the line, the sound gives way first.
- The right-click menu answers the pointer only, so the app in front keeps the keyboard.
- With the Notch place, the standard Line style stands under the notch. Wings puts two wings beside the camera.
- Live transcript opens under the card while its setting is on.

### Reminders and motion

- Manual recordings remind after 45 seconds without new transcript text. It stays 30 seconds, pauses on hover and never stops recording.
- Paused recordings do not prompt. Resume starts a fresh quiet period.
- With Reduce Motion, live motion rests and the waveform stands still.

## Keyboard and VoiceOver

- Return adds the note text with its time. An empty field adds nothing.
- Escape closes the note field.
- Pause reads Resume while paused. The state reads Paused.
- The recorder line and card keep accessible names such as `Pause meeting`, `Resume meeting`, `Stop meeting recording` and `Mark this moment`.
- The meeting status has an accessible label and tooltip.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-words.md)
- Picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-a-picture.md)

## More about this page

- [Recorder card and live transcript](./recorder.md)
- [Stop and discard](./discard.md)
- [Notch instruction panel](./notch.md)
- [Limited glass button prototype](./glass.md)
