---
title: "Skilled Transcriber app: DICTATION"
description: "Feature catalog for the DICTATION category of the app skill."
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

# Skilled Transcriber app: DICTATION

## Live streaming dictation

With a local streaming model the transcript appears at the cursor while the user speaks, chunk by chunk.

The user selects the "Nemotron 3.5 Multilingual" model and starts a hands-free dictation session.

### How It Works

With the local provider and the "Nemotron 3.5 Multilingual" model, a hands-free dictation session uses `StreamingDictationController`. `start` begins microphone capture at once and creates the recognizer state in the background, so early audio stays queued. The start sound and the recording state come once the microphone runs. If the model has to load again first, the indicator says that the dictation is preparing. The captured samples are sliced into chunks of `chunkSamples` samples, and `drainQueue` transcribes one chunk at a time. `onPartialText` receives the full transcript so far.

The controller types only the new part of each update. `receiveNemotronStreamingPartial` compares the new full text with `previousStreamText`. In paste mode, unless a formatting rule for the target app buffers the session, it sends the delta to `typeText` in `PasteController`, so the text appears at the cursor without touching the clipboard.

`stop` closes capture, drains the queued audio, waits up to `stopStreamStateTimeout` for the recognizer state and returns the final transcript. The recording is deleted only when every chunk became text. `cancel` stops the recorder, deletes the recording and resets the session without a final transcript. When the microphone or the model fails while the person speaks, or the model does not finish the text after Finish, the recording goes to the recordings to recover. `currentPower` reports the microphone level that the recording indicator uses. There is no separate switch for dictation streaming. The selected local model decides the path.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/streaming-dictation-controller.swift` | Handler | line 36: StreamingDictationController records audio, transcribes chunks and reports the accumulated transcript |
| `native/sources/native-app/controller.swift` | Handler | line 16777: receiveNemotronStreamingPartial types the new delta and startNemotronStreamingAsync builds the controller |
| `native/sources/native-app/models.swift` | Shared | Lists nemotron35Multilingual as the streaming backend with the label "Nemotron 3.5 Multilingual" |
| `native/sources/native-app/dictation-provider.swift` | Shared | Restricts the streaming path to the local provider |
| `native/sources/native-app/paste-controller.swift` | Shared | typeText posts the text as keyboard events |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/nemotron-streaming-tests.swift` | Automated test | Covers the streaming controller start, stop, drain and failure paths |

### Related

- Origin: upstream
- [Watch text appear](#watch-text-appear) - Show committed text while speaking
- [Insert dictated text](features--dictation-hotkeys.md#insert-dictated-text) - Place the finished transcript in the target app

## Watch text appear

Buffered live dictation writes committed text into the focused app while the user speaks, before the final transcript replaces it.

The user turns on the "Watch text appear during hands-free mode" switch in the "Dictation" pane of Settings, under "While you speak".

### How It Works

The switch writes `enableBufferedLiveDictation`. It is available for the local provider and for a Parakeet, Whisper or Bodhan model, and the app asks for the model to be downloaded first. When the user starts a hands-free paste session, `beginBufferedDictationIfNeeded` captures the frontmost app as a `LiveDictationTextTarget` and starts a buffered transcription session. Audio received while the target is being captured stays queued and is replayed in order.

Recognition sends `BufferedTranscriptionUpdate` values to the `offer` method of `BufferedDictationPreviewDelivery`. The delivery keeps only the newest pending update, sends one write at a time and passes committed text with an empty tail, so a revised hypothesis never rewrites visible text. `close` drops pending previews.

When the user stops, `finishStandardDictationStop` closes the delivery and `deliver` from `BufferedDictationFinalizer` writes the final transcript through the same target. If that write fails, the app saves the transcript to Dictations and warns that live insertion stopped. When the save fails as well, or the privacy setting does not permit it, an alert shows the text instead. When no supported target exists, the app reports that live updates are unavailable and uses the normal paste path.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/buffered-dictation-preview-delivery.swift` | Handler | line 11: BufferedDictationPreviewDelivery keeps one pending preview per revision and delivers committed text one write at a time |
| `native/sources/native-app/controller.swift` | Handler | line 16441: beginBufferedDictationIfNeeded captures the target app and connects the buffered session and delivery |
| `native/sources/native-app/live-dictation-text-target.swift` | Shared | Writes and rewrites the owned text range in the focused editor |
| `native/sources/native-app/buffered-dictation-finalizer.swift` | Shared | BufferedDictationFinalizer.deliver writes the final transcript through the live target |
| `native/sources/native-app/settings-definitions.swift` | Handler | Defines the `buffered_live_dictation` switch and its model requirements |
| `native/sources/native-app/settings-view.swift` | Handler | Shows the switch in the "While you speak" section of the "Dictation" pane |
| `native/sources/native-app/models.swift` | Shared | Stores `enableBufferedLiveDictation` and declares `supportsBufferedLiveTranscription` |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/buffered-dictation-preview-delivery-tests.swift` | Automated test | Covers committed-only delivery, the pending queue and the close path |

### Related

- Origin: upstream
- [Live streaming dictation](#live-streaming-dictation) - Text at the cursor from a streaming model
- [Insert dictated text](features--dictation-hotkeys.md#insert-dictated-text) - Place the finished transcript in the target app

## Floating recording indicator

A small floating panel shows the dictation state and offers stop and cancel controls while Skilled Transcriber records.

The user meets it as a panel of its own, so a dictation can be stopped or cancelled without returning to the Skilled Transcriber window.

### How It Works

`FloatingIndicatorController` owns a borderless `InteractiveFloatingPanel` and a `HoverIndicatorView` that tracks the pointer. Entering that view calls `setHovered(true)` and leaving it calls `scheduleHoverExit`. A click on the pill reaches `handleClick`. While a dictation records and no meeting does, a click in the first 30 points cancels the dictation and a click on the rest stops it. An Option-click calls `handleOptionClick`, which cancels a dictation or discards a meeting. A right click opens the recorder menu during a meeting and calls `handleOptionClick` otherwise. A click on the meeting recorder outside its buttons opens the app.

Dragging moves the panel once the pointer passes `dragThreshold` in `FloatingIndicatorPointerIntent`. When the pointer is released after a drag, `savePosition` sends the new center through `onPositionSaved`.

Three settings shape the panel. "Always show floating indicator" (the "Keep visible when idle" row in Settings) writes `showFloatingIndicator` and then calls `refreshIndicatorVisibility`. It is off by default, for a new install and for a saved config that never set it, so the idle pill stays hidden until the user turns it on. A saved choice is kept, and dictation and meeting states still show the pill. "Floating indicator position" writes `indicatorAnchor` and is unavailable while the recording indicator style is notch. "Show shortcut on floating indicator hover" writes `showHotkeyOnFloatingIndicator`. When the notch cannot carry a message, `refreshNotchFeedbackPlacement` moves a loading, warning, success or cursor message from `NotchIndicatorController` into `showLoading`, `showWarning`, `showSuccess` or `showComputerUseCursor`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/floating-indicator-controller.swift` | Handler | line 325: FloatingIndicatorController owns the panel, the pointer handling and the status messages |
| `native/sources/native-app/notch-indicator-controller.swift` | Handler | `NotchIndicatorController` holds the notch surface that the floating panel falls back from |
| `native/sources/native-app/settings-definitions.swift` | Handler | The `show_floating_indicator` and `indicator_position` definitions write the config and refresh visibility, and `show_hotkey_hover` writes the config |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/notch-indicator-tests.swift` | Automated test | Builds a `FloatingIndicatorController` and checks meeting feedback dismissal and dictation overlap routing |

### Related

- Origin: upstream
- [Notch recording indicator](#notch-recording-indicator)
- [Recording indicator style](#recording-indicator-style)

## Notch recording indicator

The notch surface shows dictation and meeting activity around the camera notch and reports outcomes beside it.

The user meets it on a display with a camera housing after choosing the Notch style for the recording indicator.

### How It Works

#### Instruction panel

The live instruction panel draws through `NotchLiveInstructionView` with `NotchInstructionLogic` in `design-system/organisms/notch-instruction.swift`. The working state shows the textSecondary spinner, the latest safe operation summary and a pinned Cancel. The review state leads with the amber Review needed line, gives Review in app the sole primary action with its arrow glyph and groups Dismiss and Review in app on one baseline. A held Space from the former Cancel position cannot dismiss the result and focus moves to Review in app.

#### Presentation and status

`NotchIndicatorController` owns presentation only. Recording and meeting state stay in the controller that drives it, and `show` receives that state as `title`, `detail`, `recording`, `paused`, `meeting`, `handsFree`, `active`, `icon` and `accent`, plus the instruction, status and notice parameters. `resolve` in `NotchIndicatorGeometry` builds the wings from the left and right auxiliary top areas and needs matching top edges and a cutout narrower than half the screen. `presentation` places a bar at the screen top when no camera housing resolves. `rightWingWidth` shortens the right wing to leave room for the menu bar.

`NotchStatus` selects the kind of message: loading, warning, success or cursor. `NotchOutcome` maps a result to the titles "Done", "Needs input" and "Failed", and `duration` keeps "Needs input" open while "Done" and "Failed" dismiss themselves. `NotchToolResult` bounds each computer use summary to 180 characters. `amplitude` in `NotchWaveformLevel` turns the recorded level into a bar height. `NotchActivityVisibility` keeps the panel alive while the activity is active or still dismissing.

#### Recording island

While a meeting records in the Wings style, the notch draws the recording island through `RecordingIslandView`. In the Line style, the standard, the meeting instead shows the recorder line under the notch and the island does not draw. Close, the running recorded time, nine solid waveform bars, pause and stop sit in fixed slots with one 12 point gap between what each of them draws and the same at each end, so the label never crowds the close button and the pill never changes width while the level moves. The bars read the meeting level on the full indicator scale, never fall below a 3 point minimum and ripple out from the centre, so a quiet room still reads as live instead of as a dotted line, and Reduce Motion holds them as a standing shape. Paused holds the bar slot as one flat line and shows Paused in amber with the standing recorded-time clock beside it. The label is one line, so the floating capsule keeps air above and below it. A notice, such as a dictation that could not be pasted, replaces the label. `labelWidth(notice:floating:)` widens the pill to the left until the sentence reads in full, up to 400 points, so the waveform, pause and stop keep their place and an open panel below does not move. Beside a camera housing the notice also gets a second line that names the meeting. In the Line style a notice stands in the recorder at its fixed size instead. A dragged one returns to its place afterwards, even beside a screen edge. Beside a camera housing the left wing carries close, the label and the waveform while pause and stop stay inside the 78 point right clearance. Without a housing the island floats as one capsule 3 points below the screen edge, inside the menu bar height.

#### Settings and transcript

Settings lists "Recording indicator style" and writes the `notch` case of `RecordingIndicatorStyle`, which sets `indicatorAnchor` to notch and calls `refreshIndicatorVisibility`. While that style is chosen, Settings also lists the Notch style, Line or Wings, and writes `notchMeetingStyle`. `refreshNotchFeedbackPlacement` in the floating controller hands a message back to the floating pill when the current display loses its housing. When the meeting transcript is enabled during a recording, hovering the notch opens the transcript and leaving it closes the transcript after a short delay.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/notch-indicator-controller.swift` | Handler | line 226: NotchIndicatorController owns the notch panel, its geometry, its statuses and its outcomes; line 139: recordingIsland sizes the meeting island beside a housing or as a floating capsule |
| `native/sources/native-app/recording-island.swift` | Handler | line 18: RecordingIslandLayout holds the island's even slots, wing widths and bar frames; line 121: RecordingIslandView draws close, the recorded time, the live waveform, pause and stop |
| `native/sources/native-app/floating-indicator-controller.swift` | Handler | Feeds the notch surface from the dictation state and takes messages back through `refreshNotchFeedbackPlacement` |
| `native/sources/native-app/settings-definitions.swift` | Handler | The `indicator_style` definition selects the notch presentation |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/notch-indicator-tests.swift` | Automated test | Checks geometry resolution, the recording island wings, floating capsule, notice width and bar frames, the notch meeting styles, notch notices and pointer behavior for `NotchIndicatorController` |

### Related

- Origin: upstream
- [Floating recording indicator](#floating-recording-indicator)
- [Recording indicator style](#recording-indicator-style)

## Recording indicator style

The recording indicator style chooses between the classic floating pill, the minimal style and the notch surface.

The user meets it in Settings as the "Recording indicator style" row, and each style carries a preview of the indicator at rest and while recording.

### How It Works

`RecordingIndicatorStyle` has three cases: `classic`, `minimal` and `notch`. `title` reads the row title from `RecordingIndicatorStyleLogic`, so the cards read "Classic", "Minimal" and "Notch". `RecordingIndicatorStyleLogic` owns the row models, descriptions "A compact floating capsule.", "A quiet bar until you start recording." and "Activity around your camera notch." and the preview pairs. Classic and Minimal keep both previews even where they match while recording.

`recordingIndicatorStyle` on `AppConfig` reads the saved pair and returns notch when `indicatorAnchor` is notch, minimal when `indicatorHoverStyle` is shortcutPill, and classic otherwise. `selectRecordingIndicatorStyle` writes the pair back. Choosing notch stores the previous floating anchor in `savedFloatingIndicatorAnchor`, and leaving notch restores that anchor or falls back to top center.

`RecordingIndicatorStylePicker` draws the Recording indicator title, one shared Style, At rest and Recording header row and three flat full-width radio rows with a hairline between them. Each row holds a radio, the style name, its description and two inert 150 by 124 point dark preview fields at its trailing edge, with crisp white and recording role controls. The radio alone marks the selected row, and keyboard focus draws a separate 2 point accentText ring outside the row. Settings lists "Recording indicator style" with the choices "Classic floating pill", "Minimal" and "Notch" and reads the current style. The "Floating indicator position" row is unavailable while the style is notch, with the message "Switch to a floating indicator before changing its position." While the Notch style is chosen, Settings lists one more row, Notch style, with Line and Wings. Line is the standard and shows a recording meeting as the recorder line under the notch. Wings brings the two wings beside the camera back. The row writes `notchMeetingStyle`, refreshes the indicator and reads unavailable with its reason under any other style.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/design-system/organisms/recording-indicator-picker.swift` | Component | line 56: RecordingIndicatorStyle names the three styles, their labels and their descriptions |
| `native/sources/native-app/recording-indicator-style-picker.swift` | Shared | `recordingIndicatorStyle` and `selectRecordingIndicatorStyle` map the saved anchor and hover pair to the three styles and keep `savedFloatingIndicatorAnchor` |
| `native/sources/native-app/models.swift` | Shared | Stores `indicatorAnchor`, `indicatorHoverStyle` and `savedFloatingIndicatorAnchor` |
| `native/sources/native-app/settings-definitions.swift` | Handler | The `indicator_style` and `indicator_position` definitions save the choice and refresh visibility |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/recording-indicator-style-tests.swift` | Automated test | Renders `RecordingIndicatorStylePicker` and checks `selectRecordingIndicatorStyle` round trips and the legacy style mapping |

### Related

- Origin: upstream
- [Floating recording indicator](#floating-recording-indicator)
- [Notch recording indicator](#notch-recording-indicator)

## Pause media during dictation

Pause media during dictation pauses media that is already playing on the speakers when a dictation starts and resumes it when the dictation ends.

The user meets it in Settings, and it acts when music or a video plays while Skilled Transcriber records a dictation.

### How It Works

Settings lists "Pause media during dictation", which writes `pauseMediaDuringDictation`. `beginDictationMediaPause` on `MediaPlaybackController` returns at once when that value is off and when the current output route is not `speakerLike`.

The controller asks `nowPlayingPlaybackState` on `MediaPlaybackClient` before it touches playback. It sends a toggle only when the answer is the `playing` case of `MediaPlaybackState`. The `notPlaying` and `unknown` cases send nothing, because the media key is a blind global toggle and would start paused media. `restoreDictationMediaPause` asks again and sends the toggle back unless something is playing again, so media resumes after the dictation. A dictation that starts while a restore is still being checked keeps the media paused and takes over the restore.

`SystemMediaPlaybackClient` posts a system-defined key event with key code 16 to the HID event tap. `NowPlayingMediaRemoteClient` loads MediaRemote with `dlopen` and calls `MRMediaRemoteGetNowPlayingApplicationIsPlaying`. When the symbol is missing, or when the reply misses `queryTimeout`, the state is `unknown`. On that answer the controller starts no pause, and a restore still sends the toggle. `waitForIdle` waits for the private queue to drain.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/media-playback-controller.swift` | Shared | line 46: MediaPlaybackController decides when to toggle playback and how to restore it |
| `native/sources/native-app/settings-definitions.swift` | Handler | The `pause_media` toggle writes `pauseMediaDuringDictation` |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/media-playback-controller-tests.swift` | Automated test | Drives `beginDictationMediaPause` and `restoreDictationMediaPause` with a fake client for the playing, paused, unknown and headphone cases |

### Related

- Origin: upstream
- [Mute system audio while dictating](#mute-system-audio-while-dictating)
- [Dictation hotkey](features--dictation-hotkeys.md#dictation-hotkey)

## Mute system audio while dictating

Mute system audio while dictating quiets the default output device for the length of a dictation and puts the previous values back afterwards.

The user meets it in Settings, and it acts on the default output device while Skilled Transcriber records.

### How It Works

Settings lists "Mute system audio during dictation", which writes `muteSystemAudioDuringDictation`. `beginDictationDucking` on `AudioDuckingController` returns when that value is off. Otherwise it marks the session ducked and checks `shouldDuckCurrentOutput`: a `headphoneLike` route is skipped, `inactive` output is skipped, and `active` or `unknown` output is ducked.

`duckCurrentDefaultDevice` sets muted on each output element that it reads as unmuted and keeps the previous value in a `DeviceSnapshot`. When no element could be muted, it sets the volumes to zero instead and keeps those values. `ensureCurrentDefaultDucked` repeats the work when the default device changes during the session.

`restoreDictationDucking` writes the stored values back. It restores at once when the default device reports its earlier sample rate. While the device reports a changed rate it polls every `stabilizationPollInterval` of 0.05 seconds, for at most the default `stabilizationTimeout` of 0.5 seconds. A value is restored only when the element is still muted, or still at zero, so a change the user made during the dictation stays.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/audio-ducking-controller.swift` | Shared | line 54: AudioDuckingController mutes the default output device, keeps the previous values and restores them |
| `native/sources/native-app/settings-definitions.swift` | Handler | The `mute_audio` toggle writes `muteSystemAudioDuringDictation` |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/audio-ducking-controller-tests.swift` | Automated test | Drives `beginDictationDucking` and `restoreDictationDucking` with a fake device client for the disabled, inactive, headphone and active cases |

### Related

- Origin: upstream
- [Pause media during dictation](#pause-media-during-dictation)
- [Microphone selection](#microphone-selection)

## App context for dictation

App context for dictation reads the frontmost app, the text before the cursor and the selected text and adds them to the cleanup prompt for a dictation.

The user meets it in Settings, in the "Dictation" pane under "While you speak", as the "App context" row and, one step further, as the "Screen OCR context" row.

### How It Works

"App context" writes `enableScreenContext`. The row needs Accessibility and reports "Grant Accessibility in System Settings to enable app context." when `AXIsProcessTrusted()` is false. Turning it on calls `requestScreenContextEnable`, and turning it off also clears `enableDictationOCRContext`. "Screen OCR context for dictation" writes `enableDictationOCRContext` and reports "Enable app context first." until app context is on. It also needs Screen Recording, checked with `CGPreflightScreenCaptureAccess`.

`capture` in `DictationContextCapture` reads the frontmost application from `NSWorkspace.shared.frontmostApplication` and fills a `DictationContext`. With Accessibility it reads up to `maxDocumentChars` characters before the cursor through `kAXStringForRangeParameterizedAttribute`, reads the selected text and, for a browser, the document URL. The document identifier comes from the document attribute or from the window title. `formatForPrompt` turns the result into the block the post-processor reads, starting with "App: " and adding the document context, the selected text and the OCR text when each is present. `formatForStorage` writes the compact value for the `app_context` column.

When OCR is on and Screen Recording is granted, `capture` calls `captureVisibleScreen` in `ScreenContextCapture` and keeps the OCR text only when the bundle identifier matches the Accessibility capture. When that capture holds a document identifier, it must match too. `ScreenContextCapture` binds the focused window by frame and title, refuses an ambiguous match, captures that window and runs on-device OCR. The screenshot is not saved and only the recognized text is used.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/screen-context-capture.swift` | Shared | line 324: ScreenContextCapture binds the focused window and turns it into recognized text |
| `native/sources/native-app/settings-definitions.swift` | Handler | The `app_context` and `ocr_context` rows write the two config values and request the enable flow |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/models-tests.swift` | Automated test | Checks the prompt text that `DictationContextCapture.formatForPrompt` builds |

### Related

- Origin: upstream
- [Insert dictated text](features--dictation-hotkeys.md#insert-dictated-text)
- [Dictations history](features--dictation-history.md#dictations-history)

## Microphone selection

The microphone setting chooses the input device that dictation records from or lets the app follow the system input.

Users meet it in the "While you speak" section of the "Dictation" pane in the "Settings" screen.

### How It Works

The row is labeled "Microphone" and its description says that "Automatic" uses the system input or the Mac microphone with AirPods. The menu lists "Automatic" and each input device by name from `AudioInputDeviceInfo`. A selection calls `selectDictationInputDeviceUID` and is stored in `dictationInputDeviceUID`.

Before a dictation the route controller resolves a preferred input. A chosen device wins. With "Automatic", a headphone output records from the built-in microphone and a speaker output uses the system default. An unknown Bluetooth route without terminal data also uses the built-in microphone. A closed lid reports the built-in microphone as unavailable.

The app lists devices that CoreAudio reports as input streams and skips the system default aggregate. When the chosen device is gone, the setting reports "This microphone is no longer available." and the route uses the automatic policy.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/audio-route-controller.swift` | Shared | line 58: AudioInputDeviceInfo describes an input device and the controller resolves the preferred input for dictation |
| `native/sources/native-app/controller.swift` | Handler | `selectDictationInputDeviceUID` stores the choice and `refreshDictationInputDevices` refreshes the device list |
| `native/sources/native-app/settings-view.swift` | Handler | The "Microphone" row renders the `dictation_microphone` control and refreshes the device list |
| `native/sources/native-app/settings-definitions.swift` | Shared | Defines the "Dictation microphone" choices, readback and unavailable message |
| `native/sources/native-app/models.swift` | Shared | `dictationInputDeviceUID` stores the selected device identifier |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/dictation-audio-route-controller-tests.swift` | Automated test | Checks the preferred input for headphone routes, a chosen device and a missing device |

### Related

- Origin: upstream
- [Dictation hotkey](features--dictation-hotkeys.md#dictation-hotkey) - Starts dictation from the keyboard
- [Dictations history](features--dictation-history.md#dictations-history) - Lists the recorded dictations
