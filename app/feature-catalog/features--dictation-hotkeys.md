---
title: "Skilled Transcriber app: DICTATION"
description: "Feature catalog for the DICTATION category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "dictation hotkey"
  - "dictation shortcut"
  - "start dictation with a key"
  - "activation delay"
  - "hold to talk"
  - "push to talk"
  - "hold the shortcut to record"
  - "push to talk dictation"
  - "press to toggle"
  - "toggle dictation"
  - "press once to record"
  - "dictation recording mode"
  - "double-tap dictation"
  - "double tap dictation"
  - "hands-free mode"
  - "tap to stop dictation"
  - "insert dictated text"
  - "dictation paste"
  - "paste at the cursor"
  - "paste shortcut"
  - "custom paste shortcut"
  - "record custom shortcut"
  - "paste shortcut"
  - "automatic command v paste"
---

# Skilled Transcriber app: DICTATION

## Dictation hotkey

A keyboard shortcut that the app listens for system-wide starts and stops dictation, using the recording mode saved in Settings.

The user sets the shortcut in the "Shortcuts" screen and then uses it in other apps and in Skilled Transcriber's own text fields.

### How It Works

`HotkeyMonitor` installs a global event monitor and a local event monitor for `.flagsChanged`, `.keyDown` and `.keyUp` events. On a bare modifier shortcut, when the configured key goes down, the monitor marks the session armed and calls `onArm`. It calls `onPrepare` after a prepare delay that is shorter than the activation delay, and `onStart` after the activation delay. A release while the take is preparing calls `onCancel`. A release while it records calls `onStop`.

The "Hold to dictate" row ("Start or stop dictation" in toggle mode) of the "Shortcuts" screen shows the current shortcut in a key-cap cell that records a new one on a click or Return. When push to talk is on and the mode is not toggle, the "Options" group under the table also shows an "Activation delay" field for dictation. The field writes `hotkeyTriggerThresholdMS`, which `clampedMilliseconds` from `HotkeyTriggerTiming` keeps between `minThresholdMilliseconds` and `maxThresholdMilliseconds`. Escape cancels a take that is preparing or recording. The monitor ignores the key events that Skilled Transcriber marks as synthetic, so its own paste or typing does not cancel a take.

The controller starts the monitor with the saved `dictationHotkey` through `startDictationHotkeyMonitorIfNeeded`. On this path the monitor runs only when onboarding is complete, the `PushToTalkEnablementPolicy` permission profile is satisfied and `enablePushToTalk` is on. In every other case the controller stops the monitor. The dictation test of onboarding starts the monitor itself through `startHotkeyMonitor`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/hotkey-monitor.swift` | Handler | line 74: HotkeyMonitor installs the event monitors and runs the hold and toggle gestures |
| `native/sources/native-app/controller.swift` | Handler | line 14348: startDictationHotkeyMonitorIfNeeded applies the saved shortcut and starts the monitor when the gate allows it |
| `native/sources/native-app/shortcuts-view.swift` | Handler | Provides the "Hold to dictate" row with its key-cap recorder cell and the "Activation delay" field in the "Options" group |
| `native/sources/native-app/push-to-talk-enablement-policy.swift` | Shared | Decides whether the dictation monitor may start |
| `native/sources/native-app/models.swift` | Shared | Stores `dictationHotkey` and `hotkeyTriggerThresholdMS`, and declares the default shortcut as the Right Option key |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/models-tests.swift` | Automated test | Covers the hold, toggle and double-tap gestures and the trigger timing clamp |

### Related

- Origin: upstream
- [Hold to talk](#hold-to-talk) - Hold the shortcut to record
- [Press to toggle](#press-to-toggle) - Press the shortcut to start and stop

## Hold to talk

Holding the dictation shortcut records while the key is down, and releasing it stops the take.

The user meets the mode in the "Shortcuts" screen as the switch on the "Hold to dictate" row of the "Dictation" section. The row shows no detail line while it is idle with the switch on. With the switch off the line reads "Push to Talk is turned off." when the setup use case includes push to talk, and "Dictation wasn’t enabled during setup." otherwise. While a new shortcut is being recorded the line reads "Press a modifier for Hold to talk, or a modifier and a key for Toggle. Escape cancels, Delete clears."

### How It Works

While the user holds the shortcut, `HotkeyMonitor` arms the session on key down and starts recording after the activation delay. Releasing the key calls `handleStop`, which ends the audio session and sends the take to transcription. If the key comes up before recording starts, the monitor calls `onCancel` and keeps no take. With double tap on, a short tap delays that call through `scheduleArmCancel` for the double tap window.

For a key combination, the `pushToTalk` activation ends the session when the chord key or one of its modifiers is released. `finishCombinationPushToTalk` calls `onStop` after recording started and `onCancel` when the take was only prepared.

The `PermissionProfile` of `PushToTalkEnablementPolicy` chooses the `.paste` or `.voiceNote` permission set. The `.paste` set also requires Accessibility. When permissions are missing, `missingPermissionsMessage` states them, for example "Grant Microphone, Accessibility and Input Monitoring to use Push to Talk." A pending enable is stored by `PushToTalkEnablementIntentStore` under `pushToTalk.pendingEnable`, and the app asks for the missing permissions. `reconcilePendingPushToTalkEnableIfReady` retries the enable after onboarding, and the monitor starts when the permission profile is satisfied.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/push-to-talk-enablement-policy.swift` | Shared | line 32: PushToTalkEnablementPolicy decides when the dictation monitor may start and which permissions the chosen use case needs |
| `native/sources/native-app/hotkey-monitor.swift` | Handler | Runs the held-key gesture and reports the start and stop callbacks |
| `native/sources/native-app/controller.swift` | Handler | updatePushToTalkEnabled applies the switch, stores a pending request and starts or stops the monitor |
| `native/sources/native-app/shortcuts-view.swift` | Handler | Shows the "Dictation" section with the switch and the permission message |
| `native/sources/native-app/settings-definitions.swift` | Handler | Defines the `push_to_talk` setting with the label "Push to talk dictation" |
| `native/sources/native-app/models.swift` | Shared | Stores `enablePushToTalk` |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/push-to-talk-enablement-policy-tests.swift` | Automated test | Covers the start gate, the permission outcomes and the pending enable policy |

### Related

- Origin: upstream
- [Dictation hotkey](#dictation-hotkey) - The shortcut that runs dictation
- [Press to toggle](#press-to-toggle) - Press the shortcut to start and stop

## Press to toggle

A key combination can be set to start dictation on one press and stop it on the next press.

The user chooses the mode in the "Shortcuts" screen under "Recording mode" in the "Options" section.

### How It Works

`AppConfig` stores the mode in `dictationCombinationActivation`, which is `.pushToTalk` or `.toggle`. Toggle mode applies only when `dictationHotkey` is a key combination. With `.toggle`, a single key press calls `fireCombinationToggle`, which calls `onToggleStart`. The next press calls `onToggleStop`. The controller sets `combinationToggleRequiresHold` to false on the dictation monitor, so the press does not wait for a hold. Escape cancels a hands-free take.

The "Options" section of the "Shortcuts" screen shows a "Recording mode" menu backed by the `dictation_activation` setting, with the detail "Dictation: hold to talk, or press once to start and again to stop". Its choices are "Hold to talk" and "Press to toggle". The menu is disabled while push to talk is off, while a shortcut is being recorded and while a dictation session is active. The mode-dependent prompt is `dictationStartPrompt`, which the floating indicator shows while the pointer hovers over it, not a caption under "Dictation": "Hold <shortcut label> to dictate" in hold mode and "Press <shortcut label> to dictate" in toggle mode.

Selecting "Press to toggle" while the shortcut is a bare modifier starts a shortcut capture. `updateDictationCombinationActivation` rejects toggle mode without a combination, and the setting reports "Choose a modifier + key before enabling Press to toggle." Assigning a bare modifier shortcut later returns the mode to `.pushToTalk`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Shared | line 2296: dictationCombinationActivation stores the chosen mode and isDictationCombinationToggle requires a saved key combination |
| `native/sources/native-app/hotkey-monitor.swift` | Handler | Fires the toggle on the key press when the monitor does not require a hold |
| `native/sources/native-app/settings-definitions.swift` | Handler | Defines the "Dictation recording mode" setting with the "Hold to talk" and "Press to toggle" choices |
| `native/sources/native-app/shortcuts-view.swift` | Handler | Shows the "Recording mode" menu in the "Options" section with its detail line |
| `native/sources/native-app/controller.swift` | Handler | updateDictationCombinationActivation validates the mode and handleToggleStart and handleToggleStop run the session |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/models-tests.swift` | Automated test | Covers the immediate toggle gesture and the saved activation value |
| `native/tests/transcriber-tests/computer-use-settings-tests.swift` | Automated test | Covers the recording mode setting transaction and the reset to push to talk |

### Related

- Origin: upstream
- [Hold to talk](#hold-to-talk) - Hold the shortcut to record
- [Dictation hotkey](#dictation-hotkey) - The shortcut that runs dictation

## Double-tap dictation

Two quick taps of the dictation key start a hands-free session, and a later press stops it.

The user turns the gesture on in the "Shortcuts" screen on the "Hands-free mode" row of the "Options" section.

### How It Works

`enableDoubleTapDictation` in `AppConfig` is on by default. The controller copies it to `doubleTapEnabled` on the dictation monitor and on the computer use monitor. On a bare modifier shortcut, the monitor remembers a short tap in `lastTapWasShort` and its time in `lastTapUpTime`. A second key down within `doubleTapWindow` sets `toggleActive` and calls `onToggleStart`.

The next key down while `toggleActive` stops the session through `onToggleStop`. A key release does not stop a toggle. Escape cancels the take. If the second press arrives after `doubleTapWindow`, the monitor arms a normal held session instead of a toggle.

The "Options" section holds the `double_tap_dictation` switch on its "Hands-free mode" row, with the detail "Double-tap dictation or Computer Use to start, and tap again to stop". The setting label is "Double tap dictation". Turning the switch off removes the toggle gesture, so a short tap no longer starts a hands-free session.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Shared | line 2293: enableDoubleTapDictation stores the switch that the controller copies to each monitor |
| `native/sources/native-app/hotkey-monitor.swift` | Handler | Detects the second tap inside doubleTapWindow and runs the hands-free start and stop |
| `native/sources/native-app/controller.swift` | Handler | Applies enableDoubleTapDictation to the dictation and computer use monitors |
| `native/sources/native-app/settings-definitions.swift` | Handler | Defines the `double_tap_dictation` switch with the label "Double tap dictation" |
| `native/sources/native-app/shortcuts-view.swift` | Handler | Shows the "Hands-free mode" row of the "Options" section with the double-tap switch |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/models-tests.swift` | Automated test | Covers the double-tap window, the hands-free lifecycle and the window guard for bare modifiers |

### Related

- Origin: upstream
- [Dictation hotkey](#dictation-hotkey) - The shortcut that runs dictation
- [Press to toggle](#press-to-toggle) - Press the shortcut to start and stop

## Insert dictated text

The finished transcript is staged on the clipboard, pasted into the frontmost app and the previous clipboard contents are restored.

The user finishes a dictation in a notes app or another text field and the app inserts the text at the cursor.

### How It Works

When the user stops a dictation, `completeDictationPaste` calls `paste` in `PasteController` with the final text and `appendDictationSentenceSpace` set to true. `paste` saves the current clipboard, writes the transcript to the general pasteboard, sends the paste chord and restores the previous clipboard after `clipboardRestoreDelay`. The restore is skipped when the clipboard changed in between, and content that an app renders on demand may come back in part.

The paste chord comes from `PasteShortcut`. "Automatic (⌘V)" resolves Command and the key that types "v" in the current keyboard layout. A custom chord is used as recorded. `simulatePaste` posts the chord as a synthetic key event that Skilled Transcriber marks.

If the clipboard write fails or another app takes the clipboard before dispatch, the app sends no paste. The app still saves the transcript to Dictations when privacy mode allows it. It then shows the warning "Dictation wasn't pasted. Find it in Dictations." When the paste is dispatched, the same completion saves the prepared text and starts dictionary correction monitoring if it is enabled. The "Paste shortcut" row in the "Dictations" screen selects the automatic chord or starts the recording of a custom chord.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/paste-controller.swift` | Shared | line 10: PasteController stages the text, dispatches the paste chord and restores the clipboard |
| `native/sources/native-app/controller.swift` | Handler | line 17379: completeDictationPaste calls the paste and saves or warns after the clipboard settles |
| `native/sources/native-app/paste-shortcut.swift` | Shared | Defines PasteShortcut and resolves the automatic Command-V chord for the current layout |
| `native/sources/native-app/settings-definitions.swift` | Handler | Defines the `paste_shortcut` menu with the label "Paste shortcut" |
| `native/sources/native-app/settings-view.swift` | Handler | Shows the "Paste shortcut" row in the "When you stop" section of the "Dictation" pane |
| `native/sources/native-app/models.swift` | Shared | Stores `pasteShortcut` |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/paste-controller-tests.swift` | Automated test | Covers clipboard-preserving paste, keyboard simulation and clipboard restoration |

### Related

- Origin: upstream
- [Dictation hotkey](#dictation-hotkey) - The shortcut that runs dictation
- [Live streaming dictation](features--dictation-live.md#live-streaming-dictation) - Text at the cursor from a streaming model

## Custom paste shortcut

The paste shortcut control records the keyboard chord that Skilled Transcriber sends to paste text and saves it as the paste shortcut.

A user meets it in Settings, and the chord it records is the one Skilled Transcriber sends when it pastes.

### How It Works

Settings lists a "Paste shortcut" row. The menu offers "Automatic (⌘V)" and, when a custom chord is already saved, that chord. The last choice is "Record custom shortcut…", which hands the work to `PasteShortcutRecorder`.

The recorder asks for "Press a modifier + key. Escape cancels." A chord is kept only after the key and the modifier are released, and `supportedModifiers` on `PasteKeyChord` limits the modifiers to Command, Control, Option and Shift. Caps Lock and Fn flags are not part of a saved chord, and a modifier key code is refused. The recorder also stops when Skilled Transcriber resigns active, when a window of the app loses key focus, when dictation leaves idle, when a meeting starts or records, and when Find, Actions or a click in a text field takes the keyboard. `paste-shortcut-control.swift` ends the attempt after 30 seconds.

A chord that already activates another Skilled Transcriber feature is refused with "That shortcut activates another Skilled Transcriber feature. Choose a different chord." A free chord is committed through `updatePasteShortcut` and stored as the `custom` case of `PasteShortcut`. With the `automatic` case, `resolve` in `PasteKeyboardLayout` finds the key that types "v" under Command in the current input layout at dispatch time and falls back to the ASCII-capable layout. No global hotkey is registered for the chord.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/paste-shortcut-control.swift` | Handler | line 125: PasteShortcutControl draws the menu, the capture state and the messages |
| `native/sources/native-app/paste-shortcut.swift` | Shared | `PasteShortcut`, `PasteKeyChord` and `PasteKeyboardLayout` hold the saved chord and resolve the automatic key |
| `native/sources/native-app/settings-definitions.swift` | Handler | The `paste_shortcut` definition selects Automatic or the saved chord |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/paste-shortcut-tests.swift` | Automated test | Checks `PasteKeyboardLayout.commandChord` mapping and the pop-up built from "Automatic (⌘V)" |

### Related

- Origin: upstream
- [Insert dictated text](#insert-dictated-text)
- [Dictation hotkey](#dictation-hotkey)
