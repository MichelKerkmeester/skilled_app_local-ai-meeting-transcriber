---
title: "Skilled Transcriber app: Meeting detection, call end"
description: "Feature catalog for the meeting detection category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "stop recording when a meeting ends"
  - "meeting auto stop"
  - "meeting_auto_stop_enabled"
  - "stop recording when the call ends"
  - "call end detection"
  - "stop recording when a call ends"
  - "slack huddle end detection"
  - "browser meeting end signal"
  - "meeting silence auto stop"
---

# Skilled Transcriber app: Meeting detection, call end

[All features](feature-catalog.md) · [Stop recording automatically](#stop-recording-automatically) · [Call-end detection](#call-end-detection)

---

## Stop recording automatically

Use this setting to let the app stop a meeting recording when the call ends. The app stops only when the call end evidence is certain. When the end is only likely, a quiet notice appears and the recording continues.

### How it works

#### The setting

- The toggle sits in the "Recording" section of the Meetings settings under "Stop recording automatically".
- The row explains: "On by default. Stops recording when a call ends with confidence. A certain end stops at once with Undo or counts down first, and an unconfirmed end shows a quiet notice with Stop recording while the recording continues. The silence safety net stops a recording that stays quiet. With this off, a call end shows the notice and the recording continues."
- The setting is on by default for a person who never chose, while a stored false is left as stored.
- With the toggle on, `setMeetingAutoStopEnabled` stores `meetingAutoStopEnabled` and calls `syncMeetingAssertionAutoStop`.
- Turning the setting on judges a waiting end again. Turning it off cancels a running countdown and closes its notice at once.
- With the toggle off, the same quiet notice is shown for a call end and the recording continues.

#### What happens at a call end

- A reliable release stops at once with Undo.
- A corroborated source counts down with Keep recording.
- An unreliable source counts down with Keep recording and the silence safety net, which backs unreliable sources only.
- When the evidence is only likely the app shows the quiet notice "The call seems to have ended" with Stop recording and keeps recording. That notice comes back after a new sign.

#### Reading the source

- The recording arms `MeetingAutoStopSource` from its candidate or room.
- The source-liveness pass reads only that source through `MeetingEndSignalReader`: the tracked CoreAudio client refreshed in place, the assertion target, the camera attribution, the live browser window room state and the sensor mic line as corroboration.
- The full CoreAudio enumeration stays discovery-only except for a background seed scan when source liveness has no client of the source in the tracked list, as when a recording starts by hand from a calendar candidate.
- That seed keeps only clients of the source bundle, retries after an in-flight observation when it was skipped, logs the source and counts without naming other apps and does not hold the detector actor while it runs.
- A `call_end_client_tracking` diagnostic line records the source, source bundle, tracked count and match count when no tracked client matches the source, with no room, title or other app names.
- The browser room probe reads every tab when the browser offers its tab strip.
- A room that cannot be proven gone because a tab is unreadable or the tab strip is unavailable stays unknown, never gone.
- `syncMeetingAssertionAutoStop` never starts the assertion-only observer for a browser source, because a browser assertion is process-wide and cannot stop a browser call on its own.

#### Classes and stop paths

- `MeetingCallEndPolicy` maps the observed source to one of the eleven source rows and a class of reliable, corroborated or unreliable.
- Slack desktop, Zoom, Teams, Webex and FaceTime with a tracked client are reliable.
- A browser call is reliable when its mic client was tracked and unreliable otherwise.
- FaceTime with only camera state is corroborated.
- A source with no process or assertion is unreliable.
- A source that stops giving its reliable signal falls back to the countdown.
- `call_end_class_override` can force one source to a class.
- A corroborating signal named by a rule is checked for every class and is logged only when it was checked and held.
- For a reliable rule, a readable corroborating signal that still says the call is active holds the stop back.
- For a reliable rule, a corroborating signal that is inside its grace or unreadable also holds the stop for one grace period.
- If the second signal stays unreadable past that grace the result is the quiet notice instead of waiting without word or stopping on the primary alone.
- The reliable browser rule checks the room when it can be read, so a mute or device change does not end a call while the room is present.
- A browser call without a tracked client ends only when the assertion is clear and the room is gone, each seen active first and each held past the grace.
- An unreadable room gives the notice from the assertion alone, never an end or a countdown.
- Slack desktop has no second signal and still stops on its tracked input release.
- Camera off alone or a cleared assertion alone never stops anything and gives the notice, while the silence net still backs unreliable sources.
- For a tracked browser call the closed WebRTC connection also counts: the microphone let go and the connection gone, both past the grace, start the countdown even while the page keeps the address of the call or the tabs cannot be read.
- An open connection reads as a mute and keeps the call alive.

| Source | Class | End signal | Stop path |
|---|---|---|---|
| Slack desktop | Reliable when tracked, otherwise unreliable | Tracked input release, else silence | Stop at once when tracked, else countdown and silence net |
| Slack in a browser | Reliable when tracked, otherwise unreliable | Mic client release with room check, else assertion clear and room gone | Stop at once, else countdown, single signal notice |
| Google Meet in a browser | Reliable when tracked, otherwise unreliable | Mic client release with room check, else assertion clear and room gone | Stop at once, else countdown, single signal notice |
| Zoom app | Reliable when tracked, otherwise corroborated | Input release with assertion check when readable | Stop at once, assertion clear alone notice |
| Zoom in a browser | Reliable when tracked, otherwise unreliable | Mic client release with room check, else assertion clear and room gone | Stop at once, else countdown, single signal notice |
| Teams app | Reliable when tracked, otherwise corroborated | Input release with assertion check when readable | Stop at once, assertion clear alone notice |
| Teams in a browser | Reliable when tracked, otherwise unreliable | Mic client release with room check, else assertion clear and room gone | Stop at once, else countdown, single signal notice |
| Webex app | Reliable when tracked, otherwise corroborated | Input release with assertion check when readable | Stop at once, assertion clear alone notice |
| Webex in a browser | Reliable when tracked, otherwise unreliable | Mic client release with room check, else assertion clear and room gone | Stop at once, else countdown, single signal notice |
| FaceTime | Reliable when input held, otherwise corroborated | Input release with camera check when readable | Stop at once, else countdown, camera clear alone notice |
| Other audio devices | Unreliable | Input device idle plus silence | Countdown and silence net |

#### The stop and the notices

- VoiceOver says the countdown at its start, at ten seconds and at five, since the person may still be on the call.
- Every automatic stop, the reliable stop and the countdown finish, goes through `stopMeetingRecording` and then offers the same "Meeting stopped" notice with Undo, so no audio or notes are lost and every stop can be undone.
- A click on Undo records again at once.
- A meeting that is already finished reopens.
- One that is still processing gets a linked follow-up meeting in the same folder, so the rest of the call lands in a second meeting.
- When the audio device does not close within 10 seconds the app says that nothing is recording.
- A certain corroborated or unreliable end shows the countdown notice "Recording stops in 10 seconds" with a live count, Keep recording and Stop now.
- Keep recording cancels the pending stop, keeps the same evidence quiet and lets a new kind of evidence or a fresh silence run report once again.
- Stop now stops at once.
- A running countdown cancels itself and its notice goes when the call is seen alive again, so a short false end stops nothing.
- An uncertain end shows the quiet notice "The call seems to have ended" over "Recording is still running." with Stop recording. It comes once per kind of evidence and again after a new sign, steals no focus and leaves by itself or when the recording ends while the recording continues.
- Manual recordings keep transcript inactivity.

#### The silence safety net

- The silence safety net needs both streams quiet past `call_end_silence_threshold_seconds` (10 minutes by default, 5 to 30 minutes), applies to unreliable sources only, resets while paused or on resume and never shares a policy object with `MeetingSystemAudioWatchdog`.
- After Keep recording the net starts a fresh quiet run and reports once again.
- The "Meeting signal lost" advisory reads "Recording continues even if this notice closes." with its Stop recording button, stays for a source with no end rule at all and is no longer the only end path.
- `MeetingAutoStopFacts` keeps the 15 second online grace, 8 minute offline grace and 60 second reconnect grace for an assertion-only source.
- A tracked input release bypasses the connectivity probe.

### Limits

- Known limit: a second call that starts inside one recording is not monitored for its own end when the boundary decision merges it into the current meeting. The reader stays armed to the first call, so the merged call ends only with a manual stop or when the first call's own end evidence arrives.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-auto-stop-policy.swift` | Code | line 318: MeetingAutoStopPolicy matches a candidate to the recorded source |
| `native/sources/native-app/meeting-auto-stop-policy.swift` | Code | `MeetingAutoStopSource` builds the assertion target and the native source identity |
| `native/sources/native-app/meeting-call-end-policy.swift` | Code | `MeetingCallEndPolicy` classifies the source and decides the end action |
| `native/sources/native-app/meeting-end-signals.swift` | Code | `MeetingEndSignalReader` reads the armed source signals only |
| `native/sources/native-app/meeting-assertion-auto-stop.swift` | Code | `MeetingAutoStopObserver` polls the call assertion and `MeetingAutoStopFacts` applies the grace periods |
| `native/sources/native-app/meeting-silence-scanner.swift` | Code | `MeetingSilenceAutoStopTracker` is the silence safety net for unreliable sources |
| `native/sources/native-app/meeting-monitor.swift` | Code | `MeetingDetectionService` runs the source-liveness pass in `applyMonitoringMode` and emits the `call_end_client_tracking` diagnostic line. `AudioAttributionService.requestTrackedSeedIfNeeded` runs the background seed scan |
| `native/sources/native-app/controller.swift` | Code | `handleCallEndDecision` and `syncMeetingAssertionAutoStop` wire the end paths to the recording |
| `native/sources/native-app/settings-definitions.swift` | Code | Defines the `meeting_auto_stop` toggle and the call-end settings rows |
| `native/sources/native-app/settings-section-list.swift` | Code | Shows the rows in the "Recording" section |
| `native/sources/native-app/meeting-notification-controller.swift` | Code | Draws the countdown, Keep recording, Stop now and the post-stop Undo notice |
| `native/tests/transcriber-tests/meeting-auto-stop-policy-tests.swift` | Test | Exercises the observer, assertion patterns, room matching, policy decisions and the Slack huddle boundary |
| `native/tests/transcriber-tests/meeting-call-end-policy-tests.swift` | Test | Covers all eleven sources, the reliable and countdown paths, stale positives and tracked rechecks |
| `native/tests/transcriber-tests/meeting-silence-auto-stop-tests.swift` | Test | Covers the silence net threshold, pause, resume and Keep recording |

Origin: fork-changed (call-end-detection)

### Related

- [Call-end detection](#call-end-detection) - The per-source end signals and classes
- [Auto-record detected meetings](features--meeting-detection-detected-meetings.md#auto-record-detected-meetings) - Starts recording for a detected meeting without the prompt
- [Meeting detection](features--meeting-detection-detected-meetings.md#meeting-detection) - Detects the meeting activity that arms the stop check

---

## Call-end detection

Use this to understand how the app decides that a call has ended. It reads the signals of the call source that is recording and picks what to do from the class that source earns.

**Example:** `transcriber-cli meetings signals --bundle com.google.Chrome --watch --seconds 60 --follow-log`

### How it works

- Each call source reports its own end signal.
- A certain end stops the recording at once with Undo or counts down with a silence safety net.
- An uncertain end shows the quiet call-ended notice with Stop recording and keeps recording.
- The settings store the grace, the countdown and the per-source class override, with the call-end rows shown when auto-stop is on.
- The operator's Slack call and closed Google Meet tab cases share one fix: the recorder reads the armed source's own signals, classifies the source from what it actually emits and applies the stop path its class earns.

#### The signal reader

- `MeetingEndSignalReader` reads only the armed source: the tracked CoreAudio client refreshed in place through `refreshTrackedProcesses`, the assertion target, the camera attribution from the sensor snapshot, the live browser window room state and the sensor mic line as corroboration.
- The reader itself never walks every CoreAudio process while a recording runs, and an unavailable signal stays `.unknown`, which never ends a call.
- The tracked list the reader consumes comes from `AudioAttributionService`.
- When source liveness begins without a tracked client of the source, as when a recording starts by hand from a calendar candidate before discovery has retained a client, the service starts one background discovery seed that keeps only clients of the source bundle and retries after an in-flight observation when it was skipped, without holding the detector actor.
- A diagnostic `call_end_client_tracking` log line records the source, source bundle, tracked count and match count when no tracked client matches the source, with no room, title or other app names.
- The browser room probe reads the tab strip of every window when the browser offers it.
- A meeting tab behind another tab therefore keeps the room present.
- A room with an unreadable tab or no available tab strip reads unknown, never gone.
- The reader remembers each source client it observed running input, so a client whose process quits reads as a release with the tracked client still available instead of an unavailable signal, even after the attribution service prunes the vanished object out of its tracked list.
- A release timer already running survives that pruning.
- A live process that merely loses its CoreAudio object reads `.unknown`, so a transient refresh miss never arms the release end.
- The attribution service keeps such a client remembered by process identity and re-acquires its recreated CoreAudio object through a throttled pid-scoped enumeration that runs only inside a bounded recovery window and independently of the mic evidence, so a device switch mid-call or a call end with the app still open does not blind liveness tracking for the rest of the recording.
- A recording keeps the start prompt suppressed for its whole length.
- That suppression holds back only the full discovery scan, so the tracked refresh and the re-acquisition keep running until the recording stops.
- Liveness and re-acquisition key on the process start time read through proc_pidinfo, so a pid that was reused after the original process quit reads as gone instead of alive.
- A re-acquired activity is merged only when its bundle and start time match the remembered entry.
- A pid that no live process holds, or that another user's process took over, also reads as gone.
- When a start time cannot be read, a different app behind the pid reads as gone.
- A client remembered without a start time is merged again only when the found process already ran at the moment the client was lost.
- A tracked refresh that cannot read the input flag drops the entry instead of reading it as released, so a failed property read reads unknown through the reader's process liveness probe rather than a false release.
- A client never observed running input still reads `.unknown`, which never ends a call.

#### The policy

- `MeetingCallEndPolicy` holds one rule per source class and one decision function.
- A primary signal needs one observed positive before a release counts and the release must hold past `call_end_grace_seconds`.
- A corroborating signal named by a rule is checked for every class and the log line names it only when it was checked and held past the same grace.
- For a reliable rule, a readable corroborating signal that still says the call is active holds the stop back.
- One inside its grace or unreadable also holds the stop for one grace period.
- If the second signal stays unreadable past that grace the result is the quiet notice, never a stop on the primary alone and never waiting silently.
- The reliable browser rule checks the room for this reason, so a mute or a device change that releases the input does not end a call while the room is still present.
- A browser call without a tracked client needs both the assertion clear and the room gone, each seen active first in this recording and each held past the grace.
- When the room cannot be read, the assertion alone gives the notice, never an end or a countdown.
- The room signal stays a corroborating signal only and never ends a call on its own because the operator decided on 2026-12-21 to drop the standalone room-gone end after three review rounds could not prove it safe.
- Slack desktop has no assertion target and no second signal, so its tracked input release still stops, while the Zoom, Teams, Webex and FaceTime reliable rules check their assertion or camera when it can be read.
- Camera off alone or a cleared assertion alone never stops anything and never counts down.
- It gives the notice, once until the call is seen alive again, also when `MeetingAutoStopObserver` sees Zoom, Teams or Webex lose its assertion.
- A read that resumes after its recording stopped returns unavailable and reaches neither the controller nor the fresh reader state.
- The reader state is serialized on its own actor so a stop cannot land between the stale-read check and the state update.
- A start waits for the cleanup a stop still owes.
- A start, stop or mode change that was overtaken while it waited installs nothing.
- A certain end reports once per kind of evidence and stays silent on later polls.
- A new kind of evidence or a fresh silence run after Keep recording reports once again.
- A decision that sees the call alive re-arms every kind.
- The reliable path stops once through `stopMeetingRecording` with no prompt.
- For a tracked browser call the closed WebRTC connection also counts: the microphone let go and the connection gone, both past the grace, start the countdown even while the page keeps the address of the call or the tabs cannot be read.
- Every tab group of a window is read within 1.5 seconds.
- One that cannot be read leaves the room unknown.
- An open connection reads as a mute and keeps the call alive.

| Source | Default class | Primary end signal | Corroboration | Stop path |
|---|---|---|---|---|
| Slack desktop | Reliable when tracked, otherwise unreliable | Tracked input release, else silence | None named, no assertion target | Stop at once when tracked, else countdown and silence net |
| Slack in a browser | Reliable when a mic client is tracked, otherwise unreliable | Browser mic client release, else assertion clear | Room URL leaves the window, required with assertion clear when untracked, closed connection counts down while the room is present or unknown | Stop at once, else countdown, single signal notice |
| Google Meet in a browser | Reliable when a mic client is tracked, otherwise unreliable | Browser mic client release, else assertion clear | Room URL leaves the window, required with assertion clear when untracked, closed connection counts down while the room is present or unknown | Stop at once, else countdown, single signal notice |
| Zoom app | Reliable when tracked, otherwise corroborated | Tracked input release | Assertion clear when readable, holds release while held or inside grace | Stop at once, else countdown, assertion clear alone notice |
| Zoom in a browser | Reliable when a mic client is tracked, otherwise unreliable | Browser mic client release, else assertion clear | Room URL leaves the window, required with assertion clear when untracked, closed connection counts down while the room is present or unknown | Stop at once, else countdown, single signal notice |
| Teams app | Reliable when tracked, otherwise corroborated | Tracked input release | Assertion clear when readable, holds release while held or inside grace | Stop at once, else countdown, assertion clear alone notice |
| Teams in a browser | Reliable when a mic client is tracked, otherwise unreliable | Browser mic client release, else assertion clear | Room URL leaves the window, required with assertion clear when untracked, closed connection counts down while the room is present or unknown | Stop at once, else countdown, single signal notice |
| Webex app | Reliable when tracked, otherwise corroborated | Tracked input release | Assertion clear when readable, holds release while held or inside grace | Stop at once, else countdown, assertion clear alone notice |
| Webex in a browser | Reliable when a mic client is tracked, otherwise unreliable | Browser mic client release, else assertion clear | Room URL leaves the window, required with assertion clear when untracked, closed connection counts down while the room is present or unknown | Stop at once, else countdown, single signal notice |
| FaceTime | Reliable when input is held, otherwise corroborated | Tracked input release | Camera clear when readable, holds release while held or inside grace | Stop at once, else countdown, camera clear alone notice |
| Other audio devices | Unreliable | Input device idle plus silence | None | Countdown and silence net |

#### Fallbacks and the silence net

- A tracked input release beats a stale assertion or a stale Control Center sensor positive when the assertion is not the rule's corroboration.
- The log line names the winning signal and the positive signals it ignored.
- A source that stops giving its reliable signal falls back to the countdown.
- The silence safety net runs beside the countdown for unreliable sources only, defaults to 10 minutes, accepts 5 to 30 minutes, needs both streams quiet past the threshold and resets on pause or resume.
- After Keep recording the net starts a fresh quiet run and reports once again.
- The old signal-lost notice remains for a source with no end rule at all.

#### The stop and the notices

- Every automatic stop, including the countdown finish, shows the same post-stop notice with Undo.
- A click on Undo records again at once, a finished meeting reopens and a processing one gets a linked follow-up in the same folder.
- When the audio device does not close within 10 seconds the app says that nothing is recording.
- A certain corroborated or unreliable end shows the live `MeetingCountdownNoticeState` with Keep recording and Stop now.
- Keep recording cancels the pending stop and keeps the same evidence quiet until a new kind of evidence or a fresh silence run reports again.
- A running countdown cancels itself and its notice goes when the call is seen alive again, for a browser call also by its open connection.
- A certain end that weakens to an uncertain one withdraws its countdown and leaves the notice.
- Switching the setting on judges a waiting end again and switching it off cancels a running countdown and closes its notice at once.
- An uncertain end, and any call end while `meeting_auto_stop` is off, gives the quiet notice "The call seems to have ended" over "Recording is still running." with Stop recording.
- It comes once per kind of evidence and again after a new sign, takes no focus and leaves by itself or when the recording ends while the recording continues.

#### The notice design

- The floating call notices draw through the shared `TranscriberCallNotice` in `design-system/organisms/call-notice.swift`, each as one low row with two short lines at the left and the actions at the right.
- The countdown notice reads "Recording stops in 30 seconds" over "Call ended · still recording" with Stop now and Keep recording, carries the 3 point timed strip and has no close control.
- In the final three seconds the title reads "1 second" singular and the title and strip take the warningText role.
- The signal-lost advisory reads "Meeting signal lost" over "Recording continues even if this notice closes." with Stop recording. It never shares the countdown strip.
- The unconfirmed-end advisory and the setting-off advisory read "The call seems to have ended" over "Recording is still running." with the first word in amber, Stop recording and the same automatic leave.
- The post-stop Undo notice reads "Meeting stopped" over "Undo resumes this meeting." and shows the remaining time beside Undo, updated once per second, returning focus to the control that had it when the notice retires.
- The transcript-inactivity notice keeps its question title over "Recording · no speech for a while" with Stop recording and Keep recording.
- The scheduled-end notice also reads Stop recording.
- The close control of every notice but the countdown appears under the pointer or with the keyboard.

#### The settings

- `meeting_auto_stop` is on by default for a new configuration, while a stored false is left as stored.
- `call_end_grace_seconds` has the default 3.
- `call_end_countdown_seconds` has the default 30.
- `call_end_class_override` is empty by default, takes `source=class` entries, is set by editing the config file and is kept out of the Settings page.
- `call_end_merge_floor_seconds` has the default 10.
- `call_end_split_threshold_seconds` has the default 60.
- `call_end_silence_threshold_seconds` has the default 600.
- The Settings page shows the call-end rows only when `meeting_auto_stop` is on, puts the countdown and silence safety net first and folds the rest under **Advanced call-end timing**.
- `MeetingSignalProbe` and `transcriber-cli meetings signals` print the assertions, mic clients, camera attribution, room state and default output state with no meeting title, URL text or file path.
- The detection log writes a `call_signal mic=<bucket> system=<bucket>` line every two seconds while recording.

### Limits

- Known limit: a second call merged into one recording by the boundary decision is not monitored for its own end because the reader stays armed to the first call.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-end-signals.swift` | Code | line 13: MeetingEndSignals holds one observation of the armed source signals |
| `native/sources/native-app/meeting-end-signals.swift` | Code | line 57: MeetingEndSignalReader reads retained processes, assertion, camera and room state |
| `native/sources/native-app/meeting-call-end-policy.swift` | Code | line 9: MeetingEndSourceClass names reliable, corroborated and unreliable |
| `native/sources/native-app/meeting-call-end-policy.swift` | Code | line 64: MeetingEndRule names the primary and corroborating signal for one source |
| `native/sources/native-app/meeting-call-end-policy.swift` | Code | line 234: MeetingCallEndPolicy builds the rule and decides the end |
| `native/sources/native-app/meeting-call-boundary-policy.swift` | Code | line 12: MeetingCallBoundaryPolicy decides merge, new meeting or too short to know |
| `native/sources/native-app/meeting-silence-scanner.swift` | Code | line 206: MeetingSilenceAutoStopTracker schedules one stop after both streams stay quiet |
| `native/sources/native-app/meeting-signal-probe.swift` | Code | line 36: MeetingSignalProbe prints the signal groups without meeting content |
| `native/sources/native-app/meeting-signal-probe.swift` | Code | line 183: MeetingCallSignalLogState emits the call_signal line once per two seconds |
| `native/sources/native-app/meeting-monitor.swift` | Code | `MeetingDetectionService` runs the end reader in source liveness and logs call_signal |
| `native/sources/native-app/meeting-signal-refresh-policy.swift` | Code | `MeetingMonitoringMode.allowsTrackedAudioRefresh` allows tracked rechecks in discovery and source liveness (not while suspended). In discovery they run only when the audio episode matches and full attribution did not refresh, and prompt suppression never gates them |
| `native/sources/native-app/controller.swift` | Code | `handleCallEndDecision` routes reliable stops and countdown stops to stopMeetingRecording |
| `native/sources/native-app/meeting-notification-controller.swift` | Code | line 14: MeetingNotificationController shows the countdown, Keep recording, Stop now and post-stop Undo through TranscriberCallNotice |
| `native/sources/native-app/design-system/organisms/call-notice.swift` | Code | line 292: TranscriberCallNotice draws every floating notice card. line 90: TranscriberCallNoticeLogic holds the approved copy, the prompt words and the strip rules |
| `native/sources/native-app/meeting-notification-controller.swift` | Code | line 730: MeetingCountdownNoticeState holds the live count and cancellation state |
| `native/sources/transcriber-cli/cli.swift` | Code | line 944: MeetingsSignalsCommand exposes meetings signals |
| `native/sources/transcriber-cli/meetings-end-command.swift` | Code | `MeetingsSignalsRunner` samples one source and groups the signal rows |
| `native/tests/transcriber-tests/meeting-call-end-policy-tests.swift` | Test | Exercises the eleven source rows, the reliable and countdown classes, stale positives, tracked rechecks and a closed browser tab that only corroborates |
| `native/tests/transcriber-tests/meeting-detection-service-tests.swift` | Test | Drives the detection service through its own evaluation: the tracked refresh and call end while the prompt is suppressed, and overlapping start, stop and mode changes |
| `native/tests/transcriber-tests/meeting-signal-refresh-policy-tests.swift` | Test | Checks which refreshes each trigger, mode and suppression state allows |
| `native/tests/transcriber-tests/meeting-end-signals-tests.swift` | Test | Exercises the remembered client release, the release timer across object loss, a quit client through the policy, process identity liveness, the default wiring reads and the suspended-probe reset |
| `native/tests/transcriber-tests/meeting-silence-auto-stop-tests.swift` | Test | Exercises the silence net threshold, pause, resume and Keep recording |
| `native/tests/transcriber-tests/meeting-signal-probe-tests.swift` | Test | Checks the probe groups, no private content and the call_signal cadence |
| `native/tests/transcriber-tests/meeting-notification-controller-tests.swift` | Test | Checks the live countdown, Keep recording, Stop now and the post-stop Undo order |
| `native/tests/transcriber-tests/meeting-auto-stop-policy-tests.swift` | Test | Checks the rewritten Slack huddle boundary, the setting-off warning path and the probe bypass |

Origin: fork-added (call-end-detection)

### Related

- [Stop recording automatically](#stop-recording-automatically) - Stops the recording when a meeting ends
- [Auto-record detected meetings](features--meeting-detection-detected-meetings.md#auto-record-detected-meetings) - Starts recording for a detected meeting without the prompt
- [Split a stored long recording](features--meetings-library-processing.md#split-a-stored-long-recording) - Splits one stored long recording into separate meetings
