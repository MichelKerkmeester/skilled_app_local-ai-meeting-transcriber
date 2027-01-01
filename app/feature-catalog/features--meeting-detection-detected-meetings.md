---
title: "Skilled Transcriber app: MEETING DETECTION"
description: "Feature catalog for the MEETING DETECTION category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "meeting detection"
  - "meeting detector"
  - "detect meetings automatically"
  - "meeting signals"
  - "browser call detection"
  - "detect a call in a browser"
  - "browser meeting url"
  - "meeting in a browser tab"
  - "camera activity detection"
  - "camera in use"
  - "camera as a meeting signal"
  - "detect a video call from the camera"
  - "microphone activity detection"
  - "microphone in use"
  - "microphone as a meeting signal"
  - "app audio attribution"
  - "which app is playing audio"
  - "audio input process"
  - "call audio from an app"
  - "detected meeting prompt"
  - "meeting detected card"
  - "start transcribing from a detection"
  - "detected meeting notification"
  - "detected meeting notifications"
  - "auto-detected meetings"
  - "turn off meeting detection"
  - "meeting detection switch"
  - "mute detection for an app"
  - "mute meeting detection"
  - "muted meeting detection apps"
  - "don't notify me when a call is detected"
  - "auto-record detected meetings"
  - "auto record detected meeting"
  - "auto_record_detected_meeting_platforms"
  - "start recording without the detection prompt"
---

# Skilled Transcriber app: MEETING DETECTION

## Meeting detection

Skilled Transcriber combines microphone, camera, app, browser and audio signals to decide that a meeting is taking place.

Anyone who joins a call in a meeting app or in a browser tab meets it as the "Meeting detected" card.

### How It Works

`MeetingMonitor` starts `CameraActivityMonitor`, `MicrophoneActivityMonitor`, `RunningApplicationStore` and the sensor attribution monitor. Each of them reports a change. The monitor then runs one evaluation pass. A fallback loop runs a pass again after an interval, so a quiet system still re-checks. `installFallbackEvaluationLoop` replaces the loop only when the interval changes.

One pass builds a `MeetingSignalSnapshot` from the microphone flag, the camera flag, the calendar event, the frontmost app, the browser meetings and the audio input processes. `MeetingCandidateResolver` turns the snapshot into at most one `MeetingCandidate` with an id, a platform and the evidence behind it. A browser audio candidate without a meeting URL needs input and output on the attributed process, so a tab running dictation or a voice memo does not raise the card, while a focused meeting URL still resolves before the microphone flips. `MeetingPromptStateMachine` allows the card only after the same candidate has held for `candidateStabilityDelay`. `presentMeetingDetection` in the app controller then shows it. In this fork `autoRecordDetectedMeetingIfEnabled` runs first, and the card shows only when it returns false.

`MeetingDetector` is the pure evaluator: `MeetingSignals` in, `MeetingDetection` out, with no system calls. It ranks camera with microphone first, then a calendar event with microphone, then the app that was frontmost during the activity, then a strong meeting app, then a frontmost browser, then a weak app such as WhatsApp, while Slack is skipped at that tier because it needs attributed audio. `detectedKeys` keeps one detection per app or calendar event. After `idleResetThreshold` consecutive idle passes the detector clears that memory. `suppress` closes the detector for a time and `suppressWhileActive` closes it with no end date. No other implementation file names `MeetingDetector`, so the running app works from `MeetingCandidateResolver`. When `detectionEnabledProvider` reports false, a pass only dismisses a visible card. In this fork the provider also reports true while a platform is listed in `autoRecordDetectedMeetingPlatforms`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meeting-detector.swift` | Shared | line 68: MeetingDetector scores the signals and returns one detection |
| `native/sources/native-app/meeting-monitor.swift` | Shared | line 13: MeetingMonitor owns the sensors and runs the evaluation passes |
| `native/sources/native-app/control-center-sensor-attribution-monitor.swift` | Shared | ControlCenterSensorAttributionMonitor reads the Control Center mic and camera attributions and reports changes to MeetingMonitor |
| `native/sources/native-app/meeting-candidate-resolver.swift` | Shared | line 327: MeetingCandidateResolver turns a signal snapshot into one candidate |
| `native/sources/native-app/meeting-prompt-state-machine.swift` | Shared | line 42: MeetingPromptStateMachine decides when the card may appear |
| `native/sources/native-app/controller.swift` | Handler | line 14888: presentMeetingDetection shows the detection for a candidate |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-detector-tests.swift` | Automated test | Drives the detector through each signal priority |
| `native/tests/transcriber-tests/meeting-candidate-resolver-tests.swift` | Automated test | Drives candidate resolution from a signal snapshot |
| `native/tests/transcriber-tests/control-center-sensor-attribution-monitor-tests.swift` | Automated test | Covers the attribution log parse, snapshot persistence and stream stop |

### Related

- Origin: fork-changed (auto-record-detected-meetings)
- [Browser call detection](#browser-call-detection) - Reads a meeting URL from a browser tab
- [Detected meeting prompt](#detected-meeting-prompt) - Shows the card for a detected meeting

## Browser call detection

Skilled Transcriber reads the page URL of a browser window or tab and reports a call that runs there.

A person who joins a call in Safari, Chrome, Brave, Arc, Edge or Aside meets it as a detected meeting in Skilled Transcriber.

### How It Works

`BrowserMeetingActivityCollector` keeps only the running apps whose bundle ID is in `browserApps`. For each one it probes the document URL of the focused window through the accessibility attribute `kAXDocumentAttribute`. A meeting page comes back at once. A focused page that is not a meeting is remembered. The collector then asks the browser for its active tab through ScriptingBridge. That fallback runs only for the bundle IDs in `scriptingBridgeActiveTabBrowserBundleIDs` and stops at `activeTabFallbackDeadline`. A timed-out fallback marks the result inconclusive and keeps the cached meeting. When the focused page was read and is not a meeting, the timeout counts as no meeting instead. A switch to a browser or meeting app probes at once, while a switch to another app waits out a 15 second pause (3 seconds while suspicious), and timer or calendar refreshes keep the mode's pause (3 seconds while suspicious, 120 seconds idle). The active-tab fallback is asked at most every 15 seconds, and every accessibility read has a 0.5 second reply limit.

`MeetingURLNormalizer.normalize` decides what counts as a meeting. It accepts `meet.google.com`, `zoom.us`, `teams.microsoft.com`, `teams.live.com`, `webex.com`, `facetime.apple.com` and Slack huddle links. It returns an id, a URL and a platform. The collector keeps each result in `cachedMeetings` for `cachedMeetingTTL`, so a pass that runs without a refresh returns the cache. `MeetingSignalCollector` calls `collect` and hands the `BrowserMeetingContext` values to the evaluation pass.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/browser-meeting-activity-collector.swift` | Shared | line 62: BrowserMeetingActivityCollector probes browser windows and tabs |
| `native/sources/native-app/meeting-candidate-resolver.swift` | Shared | line 239: MeetingURLNormalizer decides which URLs are meetings |
| `native/sources/native-app/meeting-monitor.swift` | Shared | line 409: MeetingSignalCollector calls collect on each pass |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/browser-meeting-activity-collector-tests.swift` | Automated test | Covers the probe results and the browser allowlist |

### Related

- Origin: upstream
- [Meeting detection](#meeting-detection) - Combines the signals into one meeting
- [App audio attribution](#app-audio-attribution) - Finds the process that holds the microphone

## Camera activity detection

Skilled Transcriber listens to the system camera devices and reports when any of them is running.

A person in a video call meets it as one of the signals that leads to a detected meeting.

### How It Works

`CameraActivityMonitor` is a main actor facade over `CoreMediaIOCameraActivityObserver`. `start()`, `stop()` and `refresh()` hand their work to a serial queue, so a stalled media driver does not hold the main thread. A generation counter drops callbacks that arrive after a stop. `onCameraStateChanged` fires only when the flag really changes.

The observer enumerates camera input streams through `kCMIOHardwarePropertyDevices` and adds a listener for `kCMIODevicePropertyDeviceIsRunningSomewhere` on every device. A second listener on the system object picks up cameras that are plugged in or removed. `isCameraActive` is true when any monitored device reports that it is running.

The flag is one input, not a detection of its own. `MeetingMediaSignalFilter` drops the camera while Skilled Transcriber is the app that owns it. `bestForegroundCameraApp` in the resolver returns nil unless the microphone is running too. `currentDetection` in `MeetingDetector` follows the same rule.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/camera-activity-monitor.swift` | Shared | line 14: CameraActivityMonitor runs its observer on a serial queue and publishes the camera state on the main actor |
| `native/sources/native-app/meeting-monitor.swift` | Shared | line 331: MeetingMediaSignalFilter removes the camera signal that Skilled Transcriber owns |
| `native/sources/native-app/meeting-candidate-resolver.swift` | Shared | line 327: MeetingCandidateResolver needs the microphone for a camera app |
| `native/sources/native-app/meeting-detector.swift` | Shared | line 68: MeetingDetector ranks camera with microphone first |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/camera-activity-monitor-tests.swift` | Automated test | Checks that camera work stays off the main actor and stops cleanly |

### Related

- Origin: upstream
- [Microphone activity detection](#microphone-activity-detection) - Reports when the microphone is running
- [Meeting detection](#meeting-detection) - Combines the signals into one meeting

## Microphone activity detection

Skilled Transcriber watches the default input device and reports when the microphone is running.

A person who speaks on a call meets it as one of the signals behind a detected meeting.

### How It Works

`MicrophoneActivityMonitor` holds one `MicrophoneActivitySnapshot` with `deviceID`, `isActive` and `isMuted`. It calls `onActivityChanged` after each update. `start()` and `stop()` hand the work to a serial queue. A generation counter drops a snapshot that arrives after a stop.

`CoreAudioMicrophoneActivityObserver` reads the device from `kAudioHardwarePropertyDefaultInputDevice`, adds a listener for `kAudioDevicePropertyDeviceIsRunningSomewhere` and reinstalls the listener when the default device changes. A failed registration of that listener is written to stderr and leaves `isActive` empty rather than false. `isMuted` is filled only when the observer is created with `observesMute`. `MicrophoneActivityMonitor` creates its observer without that flag.

The flag is one input, not a detection of its own. `MeetingMediaSignalFilter` drops the microphone while Skilled Transcriber is the app that owns it. `MeetingDetector` then needs a second signal, such as a calendar event, a frontmost app or a known meeting app, before it reports a meeting.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/microphone-activity-observer.swift` | Shared | line 18: MicrophoneActivityMonitor publishes the input device state |
| `native/sources/native-app/meeting-monitor.swift` | Shared | line 331: MeetingMediaSignalFilter removes the microphone signal that Skilled Transcriber owns |
| `native/sources/native-app/meeting-detector.swift` | Shared | line 68: MeetingDetector pairs the microphone with a second signal |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/microphone-activity-monitor-tests.swift` | Automated test | Checks that listener work stays off the main actor and stops cleanly |

### Related

- Origin: upstream
- [Camera activity detection](#camera-activity-detection) - Reports when a camera is running
- [Meeting detection](#meeting-detection) - Combines the signals into one meeting

## App audio attribution

Skilled Transcriber asks CoreAudio which processes are running audio input and maps each one to an app.

A person whose call runs inside a desktop app meets it as the app name on the detected meeting.

### How It Works

`activeInputProcesses()` on `AudioProcessAttributionCollector` reads the process list from `kAudioHardwarePropertyProcessObjectList` and keeps the objects where `kAudioProcessPropertyIsRunningInput` is true. For each one it reads `kAudioProcessPropertyPID` and `kAudioProcessPropertyBundleID`, and it records the process start time through proc_pidinfo so a pid reused after the original process quit can be told apart from the process that was remembered.

A missing bundle ID is taken from `NSRunningApplication(processIdentifier:)`. A missing app name falls back to the same running application, then to `MeetingCandidateResolver.browserApps` or `MeetingCandidateResolver.dedicatedApps`, then to the bundle ID. `deviceIDsForInput` lists the input devices the process holds.

`refreshTrackedProcesses` rechecks only the objects kept by the previous full pass and drops one whose PID no longer matches, so a later pass does not enumerate every CoreAudio client again, and it carries the remembered start time forward so the liveness probe can compare it against the live process, or fills it in when it could not be read before. `AudioAttributionService` runs the collection on a private queue and wakes the detector when a full pass completes or a tracked pass changed something, so a blocked HAL call does not hold the detector actor.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/audio-process-attribution-collector.swift` | Shared | line 149: AudioProcessAttributionCollector maps audio input processes to apps |
| `native/sources/native-app/meeting-monitor.swift` | Shared | line 410: AudioAttributionService runs the collection off the detector actor |
| `native/sources/native-app/meeting-candidate-resolver.swift` | Shared | line 327: MeetingCandidateResolver names apps the collector cannot resolve |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-candidate-resolver-tests.swift` | Automated test | Builds audio process activities and resolves candidates from them |
| `native/tests/transcriber-tests/audio-process-attribution-collector-tests.swift` | Automated test | Checks the default host enumeration, the pid scoped enumeration, failed property reads and process identity |

### Related

- Origin: upstream
- [Browser call detection](#browser-call-detection) - Reads a meeting URL from a browser tab
- [Meeting detection](#meeting-detection) - Combines the signals into one meeting

## Detected meeting prompt

A small card names the detected meeting and offers to start transcribing it.

A person in a call meets it as a panel in the top right corner of the screen, with a countdown before it goes away. In this fork a call on a platform listed in `autoRecordDetectedMeetingPlatforms` starts recording without the card. Each detected call gets one automatic attempt, and the card stays the fallback.

### How It Works

When the prompt state machine returns a show decision, `presentMeetingDetection` checks `showMeetingDetectionNotification`, then checks that no calendar prompt and no recording is in the way. It calls `show` on `MeetingNotificationController` with the calendar title, the platform name or the app name as title. The second line reads the state and time of the matched calendar event, or "now · meeting detected" without one.

The card is a borderless `NSPanel` that does not take focus and sits at screen saver level. A bar along the bottom counts down `dismissDuration`. Hovering over the card pauses the countdown and leaving resumes it. When the countdown ends the panel fades out and calls `onAutoDismiss`, which marks the candidate as auto-dismissed. The call is skipped when a hover paused the countdown during the fade.

The detected meeting card carries no join link, so it shows one button labelled "Start transcribing", with the platform's icon when the platform is known. A prompt that passes a `meetingURL` with a join handler instead uses a split button: `MeetingJoinDefaultAction` picks the armed action from "Join & transcribe", "Join only" and "Transcribe only". A chevron opens the other actions. Closing the card calls `onClose`. The app controller then marks the prompt closed.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meeting-notification-controller.swift` | Handler | line 14: MeetingNotificationController builds and dismisses the panel |
| `native/sources/native-app/controller.swift` | Handler | line 14888: presentMeetingDetection supplies the text and the callbacks |
| `native/sources/native-app/meeting-prompt-state-machine.swift` | Shared | line 42: MeetingPromptStateMachine decides when a card may appear |
| `native/sources/native-app/meeting-join-default-action.swift` | Shared | line 10: MeetingJoinDefaultAction holds the button labels |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-notification-controller-tests.swift` | Automated test | Covers the auto-dismiss and close callback guards and the button labels |

### Related

- Origin: fork-changed (auto-record-detected-meetings)
- [Detected meeting notifications](#detected-meeting-notifications) - Turns the detected meeting card on or off
- [Meeting detection](#meeting-detection) - Combines the signals into one meeting

## Detected meeting notifications

A Settings switch turns the detected meeting card on or off.

A person meets it in the "Settings" window under the "When a meeting starts" section of the "Notifications" pane, in a row named "Auto-detected meetings".

### How It Works

`showMeetingDetectionNotification` in `AppConfig` is a boolean that defaults to true. The value is stored in the config JSON under `show_meeting_detection_notification`. Decoding falls back to the default when the key is missing. A missing key also leaves `showScheduledMeetingNotifications` on the same value.

The control in that row is `settingsControl("meeting_detection")`. The definition in the settings catalog is `toggle("meeting_detection", "Detected meeting notifications", \.showMeetingDetectionNotification)`. The row carries the text "Detects calls from browser, camera, microphone, or app audio activity.".

`detectionEnabledProvider` reads the switch on every detection pass. When it reports false, a visible card is dismissed and no new card appears. `syncMeetingDetectionMonitor` stops the monitor once no meeting setting needs it and dismisses a presented detection. In this fork a platform listed in `autoRecordDetectedMeetingPlatforms` counts as such a setting, so the monitor keeps running while the switch is off. While the switch is off, the muted app list under it is hidden, so `mutedMeetingDetectionAppBundleIDs` cannot be edited there.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Shared | line 2251: showMeetingDetectionNotification holds the saved value |
| `native/sources/native-app/settings-definitions.swift` | Shared | line 172: toggle declares the setting id and its label |
| `native/sources/native-app/settings-view.swift` | Handler | line 3459: settingsCompactRow draws the row and hosts the control |
| `native/sources/native-app/controller.swift` | Handler | line 5139: syncMeetingDetectionMonitor stops the monitor when nothing needs it |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/models-tests.swift` | Automated test | Checks the default value and the saved value of the switch |

### Related

- Origin: fork-changed (auto-record-detected-meetings)
- [Detected meeting prompt](#detected-meeting-prompt) - Shows the card for a detected meeting
- [Meeting detection](#meeting-detection) - Combines the signals into one meeting

## Mute detection for an app

The app skips meeting detection for calls that come from applications a person marks as muted.

A person marks apps in the "Muted apps" disclosure under Settings > Notifications > When a meeting starts. The choices appear while "Auto-detected meetings" is on.

### How It Works

The app shows a checkbox button for each app in `meetingDetectionAppOptions`. Pressing a button calls `updateMutedMeetingDetectionApp` and sends the change through `setSettingFromUI` with a key that starts with `mute_meeting_detection_`. The setting definition adds or removes the bundle ID in `mutedMeetingDetectionAppBundleIDs` and stores the sorted list.

`MeetingMonitor` reads the list through `mutedDetectionBundleIDsProvider` and places it in `mutedBundleIDs` in the evaluation context. A detected candidate whose `sourceBundleID` is in that set becomes nil before the prompt decision, so the app shows no prompt and reports no activity.

The controller also ignores a muted bundle ID in `recentMeetingActivityCandidate`. That candidate supplies the auto-stop source for a new recording.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Shared | line 2255: mutedMeetingDetectionAppBundleIDs stores the muted bundle IDs in the app config |
| `native/sources/native-app/settings-view.swift` | Handler | Builds the app buttons and sends each change through `setSettingFromUI` |
| `native/sources/native-app/settings-options.swift` | Shared | `meetingDetectionAppOptions` lists the app names and bundle IDs |
| `native/sources/native-app/settings-definitions.swift` | Handler | Defines a `mute_meeting_detection_` setting for each app with the choices "Muted" and "Not muted" |
| `native/sources/native-app/meeting-monitor.swift` | Shared | Reads `mutedBundleIDs` and clears a candidate from a muted app |
| `native/sources/native-app/controller.swift` | Handler | Supplies the muted set and ignores a muted recent candidate |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-notification-controller-tests.swift` | Automated test | Checks that a muted bundle ID clears the cached meeting candidate |
| `native/tests/transcriber-tests/models-tests.swift` | Automated test | Checks the default and the config round trip for `mutedMeetingDetectionAppBundleIDs` |

### Related

- Origin: upstream
- [Detected meeting prompt](#detected-meeting-prompt) - Shows the prompt for a detected meeting
- [Detected meeting notifications](#detected-meeting-notifications) - Turns detected meeting prompts on or off

## Auto-record detected meetings

A detected meeting starts recording at once when its platform is listed in the auto-record configuration.

In this fork, a platform in the list starts a recording without a click on the detection prompt. The list is stored in the config field `autoRecordDetectedMeetingPlatforms` under the key `auto_record_detected_meeting_platforms`.

### How It Works

The meeting monitor sends a detected candidate to `onPromptCandidateChanged`. The controller calls `autoRecordDetectedMeetingIfEnabled` before it calls `presentMeetingDetection`. The automatic start happens when the platform raw value is in `autoRecordDetectedMeetingPlatforms`, or when `autoRecordMeetings` is on and the call's room matches a calendar event that a source vouches for with an answer of at most 150 seconds old. A call of a hidden meeting, or of one that already has a recording, never starts by itself and shows the prompt instead. Either way the start also needs a detected session with no earlier automatic attempt, no visible calendar notification, no active recording and no recording that is starting.

`detectedCallMatch` in `ScheduledMeetingNotificationPolicy` decides whose call it is. In one room a hidden or recorded meeting that is running comes first, then another running meeting, then a hidden or recorded one whose call still goes on, then the meeting that starts within five minutes. `CalendarMeetingKeys` keeps such a done meeting past its end until its call has been gone for five minutes, and counts it from an hour before its start for someone who joins early. A desktop call has no link, and only Google Meet and Zoom links name their room. A call that may therefore belong to a done meeting on the same service asks as well. That does not hold back a meeting that a calendar says is running on that service now, when the done one is past its end or has yet to start, so the second of two meetings back to back is recorded and its call does not keep the first one on. A done entry without a link of a known service, such as a hidden focus block, holds back only a call that has no link and no known service either. A done meeting with a link of its own on each calendar knows its call by any of them, also after one of those accounts is switched off during the call. When the app records a call, `recordedMeeting` names the one calendar meeting that then counts as recorded once the recording captures, also for one started by hand while the call is on. `RecordedCall` holds that choice, and what the calendars said at the start for a call that is first seen after the recording. That meeting gets no **switch recording?** question at its start either. It is the meeting whose room the call is in. Without a clear room it is the meeting that runs on the service, or the one that starts within five minutes when none runs and no hidden or recorded one is still on. The next of two meetings back to back therefore keeps its own recording when the first call is recorded shortly before it.

The function records the attempt in `autoRecordAttemptedSuppressionID` and calls `startRecordingFromDetectedMeeting`. An automatic start takes the title of the meeting the decision named, and a click takes it from a matching event in the list. When no event matches, it uses the app name for an unknown platform and the platform display name otherwise. It starts the recording through `startMeetingRecordingFromEntryPoint` with the detected candidate as the auto-stop source and `startOrigin` set to `.detectedPrompt`, then tells the meeting monitor that recording started.

If the start fails, the controller refreshes the meeting monitor and falls through to `presentMeetingDetection` and the prompt path. Each detected session gets one automatic attempt. A non-empty list also counts as a reason to run the meeting monitor. An empty list leaves the prompt path in place for every platform, except a call that calendar auto-record matches to an event.

While a recording runs, `MeetingCallBoundaryPolicy` compares the observed gap since the last media evidence with the stored merge floor (10 seconds by default) and split threshold (60 seconds by default). A gap under the merge floor, or between the merge floor and the split threshold, keeps one recording. A gap at or past the split threshold, or a switch to another meeting platform, is a new meeting. A next call in the room of a hidden meeting ends the recording and starts none. The pending recording switch in the controller is shared by the calendar switch and the detected-call boundary, so the finished meeting transcribes before the next recording starts, and a failed stop leaves the old recording running with no new row.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/controller.swift` | Handler | line 14834: autoRecordDetectedMeetingIfEnabled decides and starts the automatic recording |
| `native/sources/native-app/scheduled-meeting-notification-policy.swift` | Shared | `detectedCallMatch` names the meeting a call belongs to, or that it is a done one, and `RecordedCall` the meeting a recording counts for |
| `native/sources/native-app/meeting-call-boundary-policy.swift` | Shared | line 12: MeetingCallBoundaryPolicy decides merge or a new meeting from the observed gap |
| `native/sources/native-app/models.swift` | Shared | `autoRecordDetectedMeetingPlatforms` stores the platform list under `auto_record_detected_meeting_platforms` |
| `native/sources/native-app/meeting-candidate-resolver.swift` | Shared | `MeetingCandidate` holds the platform, app name and `suppressionID` used by the guard |
| `native/sources/native-app/meeting-auto-stop-policy.swift` | Shared | `MeetingAutoStopSource` carries the detected candidate into the recording |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/calendar-meetings-tests.swift` | Automated test | Checks that the call of a hidden or recorded meeting starts nothing, beside the next meeting in its room, without a link and past its end, and that it holds back neither the next meeting on its service nor any call for want of a link |
| `native/tests/transcriber-tests/models-tests.swift` | Automated test | Checks the default and the config round trip for `autoRecordDetectedMeetingPlatforms` |

### Related

- Origin: fork-added (auto-record-detected-meetings)
- [Detected meeting prompt](#detected-meeting-prompt) - Shows the prompt when a meeting is detected
- [Stop recording automatically](features--meeting-detection-call-end.md#stop-recording-automatically) - Stops the recording when the call signal disappears
- [Call-end detection](features--meeting-detection-call-end.md#call-end-detection) - Reads each source's end signal and class
- [Split a stored long recording](features--meetings-library-processing.md#split-a-stored-long-recording) - Splits one stored long recording
