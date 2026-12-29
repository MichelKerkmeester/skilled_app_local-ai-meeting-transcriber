---
title: "Recording player"
description: "The recording player plays the saved audio of a meeting and draws its waveform so the user can drag to another point."
trigger_phrases:
  - "recording player"
  - "play a meeting recording"
  - "recording waveform"
  - "seek in a recording"
version: 1.0.0.0
---

# Recording player

## 1. OVERVIEW

The recording player plays the saved audio of a meeting and draws its waveform so the user can drag to another point.

A user meets it in the inset player card above the Notes and Transcript tabs, whether or not the meeting also has a screen clip. On a finished meeting's date line beside the folder chip stands "Keep this meeting's audio", or "Keeping this meeting's audio" while the choice holds. The same choice stands in the page actions. A keep press while the clean up has claimed the recording for removal saves nothing and says the choice could not be saved, so the button never reads kept over removed audio. When the clean up in Settings deleted the audio, the line "The audio was deleted on <date> by the clean up in Settings. The transcript and notes are kept." stands where the player stood. Re-transcribe, split and repair then rest in the actions with that reason. A voice sample of such a meeting plays nothing. The known voice stays known.

---

## 2. HOW IT WORKS

On the finished meeting page the notes keep `MeetingRecordingPlayerView` in the details pane recording block. The transcript carries `MeetingTranscriptPlayerView` at its foot, where it stays while the rows scroll. The foot player holds the transport with its back and forward buttons, the current time, the waveform, the length, the speed menu, the "Skip silence" choice and the "Show lanes" choice. No space key cap stands in the foot player, and the play button help still names the key. A resumed meeting with more than one saved recording shows a "Recording part" menu over the transcript, and each part names when its audio was saved. A live recording uses `TranscriberRecordingBar` for its state row instead. The card above the document stands on the other pages as before. The owner method and its parts are documented below.

The finished screen video card starts closed with Show video. On a short page with an audio player the closed line is in the head and Show video opens the card under the player. Starting either playback pauses the other.

The player is one raised row in the list style: the back and forward buttons around a play button on the `surfaceSelected` step with a `textPrimary` glyph and the strong edge, the primary button treatment, the waveform, and a readout of the current position in white against the full duration in gray. The played part of the waveform and the playhead are Mist and the rest white at 36 percent, 3.32 to 1 on the row, so the player carries no hue: the color ledger in `design-system/styles/mapping.md` keeps Info Blue for agent activity, and coral stays with live recording. Hovering the waveform draws a thin line at the pointer, brightens the bars up to it and shows the time there; a click or drag seeks to it. The button carries `play.fill` while the audio rests and `pause.fill` while it runs.

Playback runs through `AVAudioPlayer`. A timer runs only while playback runs, keeping the readout and the playhead in step with no recurring ticks while paused; seeking updates the readout at once. When the audio reaches its end the next press starts again from the beginning.

Dragging on the waveform seeks. `RecordingWaveformView` reads the drag position and calls the seek handler with the fraction of the width. The peaks come from `RecordingWaveformData`. `RecordingWaveformCache` keeps them in a cache file under the support folder so a later open reuses them. A read of an earlier recording that finishes after another recording was chosen is discarded, so the player and its waveform always belong to the chosen file. A file that cannot be read shows "Recording unavailable", and the player then draws no time, speed menu or Space key.

Beside the play button sit a back button and a forward button that move the recording 15 seconds at a time, and a speed menu, drawn as the search bar's scope chip, that offers 1×, 1.25×, 1.5× and 2×. The menu shows the speed in force as its own label, and `MeetingPlaybackModel.rateLabel` drops the decimal of a whole speed. The speed is remembered, so the next meeting plays at the speed last picked.

"Skip silence" starts off. Turned on, playback passes over quiet runs of two seconds or more and keeps a quarter second at each end. `MeetingSilencePlaybackCache` reads those runs once per recording off the main thread with the playback floor. The split floor of ninety seconds stands apart from it. With one speaker chosen, playback passes over the turns of every other speaker and the player says "Playing only" the name. Both choices are remembered.

`MeetingPlaybackModel` holds the one player of the open recording, so every surface that shows that recording drives the same sound. A `space` key cap at the end of the row says that a press on Space plays or pauses while the player is on screen. "Play or pause recording" (Option-Command-P) in the Command-K panel does the same. Space plays or pauses while the player is on screen and the recording is loaded, and the key stays with the text when a text view holds the keyboard focus, so a space typed into a note never moves the audio.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meeting-recording-player-view.swift` | Handler | line 367: MeetingRecordingPlayerView runs the transport, the waveform and the time readout |
| `native/sources/native-app/design-system/organisms/recording-bar.swift` | Shared | line 183: TranscriberRecordingBar draws the live recording state row and controls |
| `native/sources/native-app/meeting-media-view.swift` | Handler | Places the player where the saved audio plays in the meeting media area |
| `native/sources/native-app/meeting-recording-player-view.swift` | Shared | line 742: MeetingPlayerLayout splits played from unplayed bars, places the pointer and words the times |
| `native/sources/native-app/meeting-recording-player-view.swift` | Handler | line 798: RecordingWaveformView draws the bars, the playhead and the hover line with its time |
| `native/sources/native-app/meeting-playback-model.swift` | Shared | `MeetingPlaybackModel` keeps the player, the speed and the skip target of the open recording |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meetings-navigation-tests.swift` | Automated test | Checks that `RecordingWaveformCacheFiles` drops the waveform cache with the saved recording |
| `native/tests/transcriber-tests/meeting-playback-model-tests.swift` | Automated test | Checks the skip bounds, the speed labels, the rule that Space belongs to a text view, and the played split, pointer clamp and time words of the player row |
| `native/tests/transcriber-tests/meeting-speaker-lanes-tests.swift` | Automated test | Checks the spans playback passes over, the silence floor on a made file and the remembered speed, lanes and silence choices |

---

## 4. SOURCE METADATA

- Group: Meetings library
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `meetings-library/recording-player.md`
- Origin: fork-changed (transcript-and-player-review)

Related references:
- [meeting-media.md](meeting-media.md) - Places the expandable screen video below the audio player, or as a closed line in the head on a short page.
- [meeting-detail.md](meeting-detail.md) - The meeting detail view that hosts the media area
