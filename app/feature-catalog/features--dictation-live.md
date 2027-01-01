---
title: "Skilled Transcriber app: Dictation, live"
description: "Feature catalog for the dictation category of the app skill."
version: 1.2.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "live streaming dictation"
  - "streaming dictation"
  - "nemotron 3.5 multilingual"
  - "live text at the cursor"
  - "watch text appear"
  - "buffered live dictation"
  - "live preview during dictation"
  - "watch text appear during hands-free mode"
  - "floating recording indicator"
  - "floating indicator"
  - "always show floating indicator"
  - "floating indicator position"
  - "notch recording indicator"
  - "notch indicator"
  - "activity around the camera notch"
  - "recording indicator style notch"
  - "recording indicator style"
  - "classic floating pill"
  - "minimal indicator"
  - "indicator style notch"
  - "pause media during dictation"
  - "pause music while dictating"
  - "media playback pause"
  - "resume media after dictation"
  - "mute system audio while dictating"
  - "mute system audio during dictation"
  - "audio ducking"
  - "silence other audio"
  - "app context for dictation"
  - "app context"
  - "screen ocr context for dictation"
  - "text before the cursor"
  - "microphone selection"
  - "dictation microphone"
  - "choose a microphone"
  - "automatic microphone"
---

# Skilled Transcriber app: Dictation, live

[All features](feature-catalog.md) · [Live streaming dictation](#live-streaming-dictation) · [Watch text appear](#watch-text-appear) · [Floating recording indicator](#floating-recording-indicator) · [Notch recording indicator](#notch-recording-indicator) · [Recording indicator style](#recording-indicator-style) · [Pause media during dictation](#pause-media-during-dictation) · [Mute system audio while dictating](#mute-system-audio-while-dictating) · [App context for dictation](#app-context-for-dictation) · [Microphone selection](#microphone-selection)

---

## Live streaming dictation

Use this to watch dictated words appear at the cursor while you speak. You select the "Nemotron 3.5 Multilingual" model and start a hands-free dictation session.

### How it works

#### Start

- A hands-free session with the local provider and the "Nemotron 3.5 Multilingual" model runs through `StreamingDictationController`.
- `start` begins microphone capture at once and creates the recognizer state in the background, so early audio stays queued.
- The start sound and the recording state come once the microphone runs.
- If the model has to load again first, the indicator says that the dictation is preparing.

#### Chunks and typing

- The captured samples are sliced into chunks of `chunkSamples` samples, and `drainQueue` transcribes one chunk at a time.
- `onPartialText` receives the full transcript so far.
- The controller types only the new part of each update. `receiveNemotronStreamingPartial` compares the new full text with `previousStreamText`.
- In paste mode, unless a formatting rule for the target app buffers the session, the delta goes to `typeText` in `PasteController`, so the text appears at the cursor without touching the clipboard.

#### Stop, cancel and failure

- `stop` closes capture, drains the queued audio, waits up to `stopStreamStateTimeout` for the recognizer state and returns the final transcript.
- The recording is deleted only when every chunk became text.
- `cancel` stops the recorder, deletes the recording and resets the session without a final transcript.
- When the microphone or the model fails while the person speaks, or the model does not finish the text after Finish, the recording goes to the recordings to recover.
- `currentPower` reports the microphone level that the recording indicator uses.

### Limits

- There is no separate switch for dictation streaming. The selected local model decides the path.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/streaming-dictation-controller.swift` | Code | line 36: StreamingDictationController records audio, transcribes chunks and reports the accumulated transcript |
| `native/sources/native-app/controller.swift` | Code | line 16777: receiveNemotronStreamingPartial types the new delta and startNemotronStreamingAsync builds the controller |
| `native/sources/native-app/models.swift` | Code | Lists nemotron35Multilingual as the streaming backend with the label "Nemotron 3.5 Multilingual" |
| `native/sources/native-app/dictation-provider.swift` | Code | Restricts the streaming path to the local provider |
| `native/sources/native-app/paste-controller.swift` | Code | typeText posts the text as keyboard events |
| `native/tests/transcriber-tests/nemotron-streaming-tests.swift` | Test | Covers the streaming controller start, stop, drain and failure paths |
| `manual-testing-playbook/dictation/streaming-dictation.md` | Playbook | Types each new word at the cursor while the microphone records and keeps the finished sentence after the stop |

Origin: upstream

### Related

- [Watch text appear](#watch-text-appear) - Show committed text while speaking
- [Insert dictated text](features--dictation-hotkeys.md#insert-dictated-text) - Place the finished transcript in the target app

---

## Watch text appear

Use this to see committed words land in the app you are dictating into while you speak. You turn on the "Watch text appear during hands-free mode" switch in the "Dictation" pane of Settings, under "While you speak".

### How it works

#### The switch and the session

- The switch writes `enableBufferedLiveDictation`.
- It is available for the local provider and for a Parakeet, Whisper or Bodhan model, and the app asks for the model to be downloaded first.
- When the user starts a hands-free paste session, `beginBufferedDictationIfNeeded` captures the frontmost app as a `LiveDictationTextTarget` and starts a buffered transcription session.
- Audio received while the target is being captured stays queued and is replayed in order.

#### Preview delivery

- Recognition sends `BufferedTranscriptionUpdate` values to the `offer` method of `BufferedDictationPreviewDelivery`.
- The delivery keeps only the newest pending update, sends one write at a time and passes committed text with an empty tail, so a revised hypothesis never rewrites visible text.
- `close` drops pending previews.

#### Stop

- When the user stops, `finishStandardDictationStop` closes the delivery and `deliver` from `BufferedDictationFinalizer` writes the final transcript through the same target.

### Limits

- If that final write fails, the app saves the transcript to Dictations and warns that live insertion stopped.
- When the save fails as well, or the privacy setting does not permit it, an alert shows the text instead.
- When no supported target exists, the app reports that live updates are unavailable and uses the normal paste path.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/buffered-dictation-preview-delivery.swift` | Code | line 11: BufferedDictationPreviewDelivery keeps one pending preview per revision and delivers committed text one write at a time |
| `native/sources/native-app/controller.swift` | Code | line 16441: beginBufferedDictationIfNeeded captures the target app and connects the buffered session and delivery |
| `native/sources/native-app/live-dictation-text-target.swift` | Code | Writes and rewrites the owned text range in the focused editor |
| `native/sources/native-app/buffered-dictation-finalizer.swift` | Code | BufferedDictationFinalizer.deliver writes the final transcript through the live target |
| `native/sources/native-app/settings-definitions.swift` | Code | Defines the `buffered_live_dictation` switch and its model requirements |
| `native/sources/native-app/settings-view.swift` | Code | Shows the switch in the "While you speak" section of the "Dictation" pane |
| `native/sources/native-app/models.swift` | Code | Stores `enableBufferedLiveDictation` and declares `supportsBufferedLiveTranscription` |
| `native/tests/transcriber-tests/buffered-dictation-preview-delivery-tests.swift` | Test | Covers committed-only delivery, the pending queue and the close path |
| `manual-testing-playbook/dictation/buffered-live-preview.md` | Playbook | Turns the switch on and starts a hands-free take in TextEdit to watch for words before the take stops |

Origin: upstream

### Related

- [Live streaming dictation](#live-streaming-dictation) - Text at the cursor from a streaming model
- [Insert dictated text](features--dictation-hotkeys.md#insert-dictated-text) - Place the finished transcript in the target app

---

## Floating recording indicator

Use this to stop or cancel a dictation without returning to the Skilled Transcriber window. A small floating panel shows the dictation state while Skilled Transcriber records.

### How it works

#### Clicks

- `FloatingIndicatorController` owns a borderless `InteractiveFloatingPanel` and a `HoverIndicatorView` that tracks the pointer.
- Entering that view calls `setHovered(true)` and leaving it calls `scheduleHoverExit`.
- A click on the pill reaches `handleClick`.
- While a dictation records and no meeting does, a click in the first 30 points cancels the dictation and a click on the rest stops it.
- An Option-click calls `handleOptionClick`, which cancels a dictation or discards a meeting.
- A right click opens the recorder menu during a meeting and calls `handleOptionClick` otherwise.
- A click on the meeting recorder outside its buttons opens the app.

#### Dragging

- Dragging moves the panel once the pointer passes `dragThreshold` in `FloatingIndicatorPointerIntent`.
- When the pointer is released after a drag, `savePosition` sends the new center through `onPositionSaved`.

#### Settings

- Three settings shape the panel.
- "Always show floating indicator" (the "Keep visible when idle" row in Settings) writes `showFloatingIndicator` and then calls `refreshIndicatorVisibility`.
- It is off by default, for a new install and for a saved config that never set it, so the idle pill stays hidden until the user turns it on.
- A saved choice is kept, and dictation and meeting states still show the pill.
- "Floating indicator position" writes `indicatorAnchor`.
- "Show shortcut on floating indicator hover" writes `showHotkeyOnFloatingIndicator`.
- When the notch cannot carry a message, `refreshNotchFeedbackPlacement` moves a loading, warning, success or cursor message from `NotchIndicatorController` into `showLoading`, `showWarning`, `showSuccess` or `showComputerUseCursor`.

### Limits

- "Floating indicator position" is unavailable while the recording indicator style is notch.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/floating-indicator-controller.swift` | Code | line 325: FloatingIndicatorController owns the panel, the pointer handling and the status messages |
| `native/sources/native-app/notch-indicator-controller.swift` | Code | `NotchIndicatorController` holds the notch surface that the floating panel falls back from |
| `native/sources/native-app/settings-definitions.swift` | Code | The `show_floating_indicator` and `indicator_position` definitions write the config and refresh visibility, and `show_hotkey_hover` writes the config |
| `native/tests/transcriber-tests/notch-indicator-tests.swift` | Test | Builds a `FloatingIndicatorController` and checks meeting feedback dismissal and dictation overlap routing |
| `manual-testing-playbook/dictation/floating-indicator.md` | Playbook | Stops or cancels a dictation from the pill and checks that the place you drag it to is kept |

Origin: upstream

### Related

- [Notch recording indicator](#notch-recording-indicator)
- [Recording indicator style](#recording-indicator-style)

---

## Notch recording indicator

Use this to see dictation and meeting activity around the camera notch, with outcomes reported beside it. You meet it on a display with a camera housing after choosing the Notch style for the recording indicator.

### How it works

#### Instruction panel

- The live instruction panel draws through `NotchLiveInstructionView` with `NotchInstructionLogic` in `design-system/organisms/notch-instruction.swift`.
- The working state shows the textSecondary spinner, the latest safe operation summary and a pinned Cancel.
- The review state leads with the amber Review needed line.
- It gives Review in app the sole primary action with its arrow glyph and groups Dismiss and Review in app on one baseline.
- A held Space from the former Cancel position cannot dismiss the result, and focus moves to Review in app.

#### Presentation and status

- `NotchIndicatorController` owns presentation only. Recording and meeting state stay in the controller that drives it.
- `show` receives that state as `title`, `detail`, `recording`, `paused`, `meeting`, `handsFree`, `active`, `icon` and `accent`, plus the instruction, status and notice parameters.
- `resolve` in `NotchIndicatorGeometry` builds the wings from the left and right auxiliary top areas and needs matching top edges and a cutout narrower than half the screen.
- `presentation` places a bar at the screen top when no camera housing resolves.
- `rightWingWidth` shortens the right wing to leave room for the menu bar.
- `NotchStatus` selects the kind of message: loading, warning, success or cursor.
- `NotchOutcome` maps a result to the titles "Done", "Needs input" and "Failed".
- `duration` keeps "Needs input" open while "Done" and "Failed" dismiss themselves.
- `NotchToolResult` bounds each computer use summary to 180 characters.
- `amplitude` in `NotchWaveformLevel` turns the recorded level into a bar height.
- `NotchActivityVisibility` keeps the panel alive while the activity is active or still dismissing.

#### Recording island

- While a meeting records in the Wings style, the notch draws the recording island through `RecordingIslandView`.
- In the Line style, the standard, the meeting instead shows the recorder line under the notch and the island does not draw.
- Close, the running recorded time, nine solid waveform bars, pause and stop sit in fixed slots with one 12 point gap between what each of them draws and the same at each end, so the label never crowds the close button and the pill never changes width while the level moves.
- The bars read the meeting level on the full indicator scale, never fall below a 3 point minimum and ripple out from the centre, so a quiet room still reads as live instead of as a dotted line.
- Reduce Motion holds them as a standing shape.
- Paused holds the bar slot as one flat line and shows Paused in amber with the standing recorded-time clock beside it.
- The label is one line, so the floating capsule keeps air above and below it.
- A notice, such as a dictation that could not be pasted, replaces the label.
- `labelWidth(notice:floating:)` widens the pill to the left until the sentence reads in full, up to 400 points, so the waveform, pause and stop keep their place and an open panel below does not move.
- Beside a camera housing the notice also gets a second line that names the meeting.
- In the Line style a notice stands in the recorder at its fixed size instead.
- A dragged one returns to its place afterwards, even beside a screen edge.
- Beside a camera housing the left wing carries close, the label and the waveform while pause and stop stay inside the 78 point right clearance.
- Without a housing the island floats as one capsule 3 points below the screen edge, inside the menu bar height.

#### Settings and transcript

- Settings lists "Recording indicator style" and writes the `notch` case of `RecordingIndicatorStyle`, which sets `indicatorAnchor` to notch and calls `refreshIndicatorVisibility`.
- While that style is chosen, Settings also lists the Notch style, Line or Wings, and writes `notchMeetingStyle`.
- `refreshNotchFeedbackPlacement` in the floating controller hands a message back to the floating pill when the current display loses its housing.
- When the meeting transcript is enabled during a recording, hovering the notch opens the transcript and leaving it closes the transcript after a short delay.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/notch-indicator-controller.swift` | Code | line 226: NotchIndicatorController owns the notch panel, its geometry, its statuses and its outcomes, and line 139: recordingIsland sizes the meeting island beside a housing or as a floating capsule |
| `native/sources/native-app/recording-island.swift` | Code | line 18: RecordingIslandLayout holds the island's even slots, wing widths and bar frames, and line 121: RecordingIslandView draws close, the recorded time, the live waveform, pause and stop |
| `native/sources/native-app/floating-indicator-controller.swift` | Code | Feeds the notch surface from the dictation state and takes messages back through `refreshNotchFeedbackPlacement` |
| `native/sources/native-app/settings-definitions.swift` | Code | The `indicator_style` definition selects the notch presentation |
| `native/tests/transcriber-tests/notch-indicator-tests.swift` | Test | Checks geometry resolution, the recording island wings, floating capsule, notice width and bar frames, the notch meeting styles, notch notices and pointer behavior for `NotchIndicatorController` |
| `manual-testing-playbook/dictation/notch-indicator.md` | Playbook | Checks dictation activity around the camera housing and a status that closes when the dictation ends |

Origin: upstream

### Related

- [Floating recording indicator](#floating-recording-indicator)
- [Recording indicator style](#recording-indicator-style)

---

## Recording indicator style

Use this to choose how the recording indicator looks. You meet it in Settings as the "Recording indicator style" row, and each style carries a preview of the indicator at rest and while recording.

### How it works

#### The three styles

- `RecordingIndicatorStyle` has three cases: `classic`, `minimal` and `notch`.
- `title` reads the row title from `RecordingIndicatorStyleLogic`, so the cards read "Classic", "Minimal" and "Notch".
- `RecordingIndicatorStyleLogic` owns the row models, the descriptions "A compact floating capsule.", "A quiet bar until you start recording." and "Activity around your camera notch." and the preview pairs.
- Classic and Minimal keep both previews even where they match while recording.

#### Reading and writing the choice

- `recordingIndicatorStyle` on `AppConfig` reads the saved pair and returns notch when `indicatorAnchor` is notch, minimal when `indicatorHoverStyle` is shortcutPill, and classic otherwise.
- `selectRecordingIndicatorStyle` writes the pair back.
- Choosing notch stores the previous floating anchor in `savedFloatingIndicatorAnchor`, and leaving notch restores that anchor or falls back to top center.

#### The picker

- `RecordingIndicatorStylePicker` draws the Recording indicator title, one shared Style, At rest and Recording header row and three flat full-width radio rows with a hairline between them.
- Each row holds a radio, the style name, its description and two inert 150 by 124 point dark preview fields at its trailing edge, with crisp white and recording role controls.
- The radio alone marks the selected row, and keyboard focus draws a separate 2 point accentText ring outside the row.

#### Settings rows

- Settings lists "Recording indicator style" with the choices "Classic floating pill", "Minimal" and "Notch" and reads the current style.
- While the Notch style is chosen, Settings lists one more row, Notch style, with Line and Wings.
- Line is the standard and shows a recording meeting as the recorder line under the notch. Wings brings the two wings beside the camera back.
- The row writes `notchMeetingStyle`, refreshes the indicator and reads unavailable with its reason under any other style.

### Limits

- The "Floating indicator position" row is unavailable while the style is notch, with the message "Switch to a floating indicator before changing its position."

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/design-system/organisms/recording-indicator-picker.swift` | Code | line 56: RecordingIndicatorStyle names the three styles, their labels and their descriptions |
| `native/sources/native-app/recording-indicator-style-picker.swift` | Code | `recordingIndicatorStyle` and `selectRecordingIndicatorStyle` map the saved anchor and hover pair to the three styles and keep `savedFloatingIndicatorAnchor` |
| `native/sources/native-app/models.swift` | Code | Stores `indicatorAnchor`, `indicatorHoverStyle` and `savedFloatingIndicatorAnchor` |
| `native/sources/native-app/settings-definitions.swift` | Code | The `indicator_style` and `indicator_position` definitions save the choice and refresh visibility |
| `native/tests/transcriber-tests/recording-indicator-style-tests.swift` | Test | Renders `RecordingIndicatorStylePicker` and checks `selectRecordingIndicatorStyle` round trips and the legacy style mapping |
| `manual-testing-playbook/dictation/indicator-style.md` | Playbook | Switches between the three style cards and checks the rows each choice shows |

Origin: upstream

### Related

- [Floating recording indicator](#floating-recording-indicator)
- [Notch recording indicator](#notch-recording-indicator)

---

## Pause media during dictation

Use this to pause music or a video that is playing on the speakers when a dictation starts, and to resume it when the dictation ends. You meet it in Settings, and it acts while Skilled Transcriber records a dictation.

### How it works

#### Pause and restore

- Settings lists "Pause media during dictation", which writes `pauseMediaDuringDictation`.
- The controller asks `nowPlayingPlaybackState` on `MediaPlaybackClient` before it touches playback.
- It sends a toggle only when the answer is the `playing` case of `MediaPlaybackState`.
- `restoreDictationMediaPause` asks again and sends the toggle back unless something is playing again, so media resumes after the dictation.
- A dictation that starts while a restore is still being checked keeps the media paused and takes over the restore.

#### How the toggle is sent

- `SystemMediaPlaybackClient` posts a system-defined key event with key code 16 to the HID event tap.
- `NowPlayingMediaRemoteClient` loads MediaRemote with `dlopen` and calls `MRMediaRemoteGetNowPlayingApplicationIsPlaying`.
- When the symbol is missing, or when the reply misses `queryTimeout`, the state is `unknown`.
- `waitForIdle` waits for the private queue to drain.

### Limits

- `beginDictationMediaPause` on `MediaPlaybackController` returns at once when `pauseMediaDuringDictation` is off and when the current output route is not `speakerLike`.
- The `notPlaying` and `unknown` cases send nothing, because the media key is a blind global toggle and would start paused media.
- On an `unknown` answer the controller starts no pause, and a restore still sends the toggle.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/media-playback-controller.swift` | Code | line 46: MediaPlaybackController decides when to toggle playback and how to restore it |
| `native/sources/native-app/settings-definitions.swift` | Code | The `pause_media` toggle writes `pauseMediaDuringDictation` |
| `native/tests/transcriber-tests/media-playback-controller-tests.swift` | Test | Drives `beginDictationMediaPause` and `restoreDictationMediaPause` with a fake client for the playing, paused, unknown and headphone cases |
| `manual-testing-playbook/dictation/pause-media-during-dictation.md` | Playbook | Checks that playing media pauses on a speaker output and resumes after the dictation |

Origin: upstream

### Related

- [Mute system audio while dictating](#mute-system-audio-while-dictating)
- [Dictation hotkey](features--dictation-hotkeys.md#dictation-hotkey)

---

## Mute system audio while dictating

Use this to quiet system audio while you dictate. You meet it in Settings, and it acts on the default output device while Skilled Transcriber records.

### How it works

#### The switch

- Settings lists "Mute system audio during dictation", which writes `muteSystemAudioDuringDictation`.
- `beginDictationDucking` on `AudioDuckingController` returns when that value is off. Otherwise it marks the session ducked and checks `shouldDuckCurrentOutput`: a `headphoneLike` route is skipped, `inactive` output is skipped, and `active` or `unknown` output is ducked.

#### Ducking

- `duckCurrentDefaultDevice` sets muted on each output element that it reads as unmuted and keeps the previous value in a `DeviceSnapshot`.
- When no element could be muted, it sets the volumes to zero instead and keeps those values.
- `ensureCurrentDefaultDucked` repeats the work when the default device changes during the session.

#### Restore

- `restoreDictationDucking` writes the stored values back.
- It restores at once when the default device reports its earlier sample rate.
- While the device reports a changed rate it polls every `stabilizationPollInterval` of 0.05 seconds, for at most the default `stabilizationTimeout` of 0.5 seconds.

### Limits

- A value is restored only when the element is still muted, or still at zero, so a change the user made during the dictation stays.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/audio-ducking-controller.swift` | Code | line 54: AudioDuckingController mutes the default output device, keeps the previous values and restores them |
| `native/sources/native-app/settings-definitions.swift` | Code | The `mute_audio` toggle writes `muteSystemAudioDuringDictation` |
| `native/tests/transcriber-tests/audio-ducking-controller-tests.swift` | Test | Drives `beginDictationDucking` and `restoreDictationDucking` with a fake device client for the disabled, inactive, headphone and active cases |
| `manual-testing-playbook/dictation/mute-system-audio.md` | Playbook | Checks that the output goes quiet for a dictation and the earlier values return, unless you changed them |

Origin: upstream

### Related

- [Pause media during dictation](#pause-media-during-dictation)
- [Microphone selection](#microphone-selection)

---

## App context for dictation

Use this to add app context to the cleanup prompt of a dictation. You meet it in Settings, in the "Dictation" pane under "While you speak", as the "App context" row and, one step further, as the "Screen OCR context" row.

### How it works

#### The settings rows

- "App context" writes `enableScreenContext`. Turning it on calls `requestScreenContextEnable`, and turning it off also clears `enableDictationOCRContext`.
- "Screen OCR context for dictation" writes `enableDictationOCRContext`.

#### What is captured

- `capture` in `DictationContextCapture` reads the frontmost application from `NSWorkspace.shared.frontmostApplication` and fills a `DictationContext`.
- With Accessibility it reads up to `maxDocumentChars` characters before the cursor through `kAXStringForRangeParameterizedAttribute`, reads the selected text and, for a browser, the document URL.
- The document identifier comes from the document attribute or from the window title.
- `formatForPrompt` turns the result into the block the post-processor reads, starting with "App: " and adding the document context, the selected text and the OCR text when each is present.
- `formatForStorage` writes the compact value for the `app_context` column.

#### OCR

- When OCR is on and Screen Recording is granted, `capture` calls `captureVisibleScreen` in `ScreenContextCapture`.
- The OCR text is kept only when the bundle identifier matches the Accessibility capture. When that capture holds a document identifier, it must match too.
- `ScreenContextCapture` binds the focused window by frame and title, captures that window and runs on-device OCR.

### Limits

- The "App context" row needs Accessibility and reports "Grant Accessibility in System Settings to enable app context." when `AXIsProcessTrusted()` is false.
- "Screen OCR context for dictation" reports "Enable app context first." until app context is on. It also needs Screen Recording, checked with `CGPreflightScreenCaptureAccess`.
- `ScreenContextCapture` refuses an ambiguous match.
- The screenshot is not saved and only the recognized text is used.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/screen-context-capture.swift` | Code | line 324: ScreenContextCapture binds the focused window and turns it into recognized text |
| `native/sources/native-app/settings-definitions.swift` | Code | The `app_context` and `ocr_context` rows write the two config values and request the enable flow |
| `native/tests/transcriber-tests/models-tests.swift` | Test | Checks the prompt text that `DictationContextCapture.formatForPrompt` builds |
| `manual-testing-playbook/dictation/app-context.md` | Playbook | Turns on App context, dictates and reads the stored context back from the command line |

Origin: upstream

### Related

- [Insert dictated text](features--dictation-hotkeys.md#insert-dictated-text)
- [Dictations history](features--dictation-history.md#dictations-history)

---

## Microphone selection

Use this to pick the microphone that dictation records from. You meet it in the "While you speak" section of the "Dictation" pane in the "Settings" screen.

### How it works

#### The row

- The row is labeled "Microphone" and its description says that "Automatic" uses the system input or the Mac microphone with AirPods.
- The menu lists "Automatic" and each input device by name from `AudioInputDeviceInfo`.
- A selection calls `selectDictationInputDeviceUID` and is stored in `dictationInputDeviceUID`.

#### The preferred input

- Before a dictation the route controller resolves a preferred input. A chosen device wins.
- With "Automatic", a headphone output records from the built-in microphone and a speaker output uses the system default.
- An unknown Bluetooth route without terminal data also uses the built-in microphone.

#### The device list

- The app lists devices that CoreAudio reports as input streams and skips the system default aggregate.

### Limits

- A closed lid reports the built-in microphone as unavailable.
- When the chosen device is gone, the setting reports "This microphone is no longer available." and the route uses the automatic policy.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/audio-route-controller.swift` | Code | line 58: AudioInputDeviceInfo describes an input device and the controller resolves the preferred input for dictation |
| `native/sources/native-app/controller.swift` | Code | `selectDictationInputDeviceUID` stores the choice and `refreshDictationInputDevices` refreshes the device list |
| `native/sources/native-app/settings-view.swift` | Code | The "Microphone" row renders the `dictation_microphone` control and refreshes the device list |
| `native/sources/native-app/settings-definitions.swift` | Code | Defines the "Dictation microphone" choices, readback and unavailable message |
| `native/sources/native-app/models.swift` | Code | `dictationInputDeviceUID` stores the selected device identifier |
| `native/tests/transcriber-tests/dictation-audio-route-controller-tests.swift` | Test | Checks the preferred input for headphone routes, a chosen device and a missing device |
| `manual-testing-playbook/dictation/microphone-selection.md` | Playbook | Checks that the menu lists the input devices and keeps the chosen one after a restart |

Origin: upstream

### Related

- [Dictation hotkey](features--dictation-hotkeys.md#dictation-hotkey) - Starts dictation from the keyboard
- [Dictations history](features--dictation-history.md#dictations-history) - Lists the recorded dictations
