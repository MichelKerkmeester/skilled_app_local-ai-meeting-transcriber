---
title: "Skilled Transcriber app: Dictation, hotkeys"
description: "Feature catalog for the dictation category of the app skill."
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

# Skilled Transcriber app: Dictation, hotkeys

[All features](feature-catalog.md) · [Dictation hotkey](#dictation-hotkey) · [Hold to talk](#hold-to-talk) · [Press to toggle](#press-to-toggle) · [Double-tap dictation](#double-tap-dictation) · [Insert dictated text](#insert-dictated-text) · [Custom paste shortcut](#custom-paste-shortcut)

---

## Dictation hotkey

Use this to start and stop dictation from any app with one keyboard shortcut. The app listens for the shortcut system-wide and uses the recording mode saved in Settings. You set the shortcut in the "Shortcuts" screen and then use it in other apps and in Skilled Transcriber's own text fields.

### How it works

#### The monitor

- `HotkeyMonitor` installs a global event monitor and a local event monitor for `.flagsChanged`, `.keyDown` and `.keyUp` events.
- On a bare modifier shortcut, the monitor marks the session armed and calls `onArm` when the configured key goes down.
- The monitor calls `onPrepare` after a prepare delay that is shorter than the activation delay, and `onStart` after the activation delay.
- A release while the take is preparing calls `onCancel`. A release while it records calls `onStop`.
- Escape cancels a take that is preparing or recording.
- The monitor ignores the key events that Skilled Transcriber marks as synthetic, so its own paste or typing does not cancel a take.

#### The "Shortcuts" screen

- The "Hold to dictate" row ("Start or stop dictation" in toggle mode) shows the current shortcut in a key-cap cell that records a new one on a click or Return.
- When push to talk is on and the mode is not toggle, the "Options" group under the table also shows an "Activation delay" field for dictation.
- The field writes `hotkeyTriggerThresholdMS`, which `clampedMilliseconds` from `HotkeyTriggerTiming` keeps between `minThresholdMilliseconds` and `maxThresholdMilliseconds`.

#### When the monitor runs

- The controller starts the monitor with the saved `dictationHotkey` through `startDictationHotkeyMonitorIfNeeded`.
- The dictation test of onboarding starts the monitor itself through `startHotkeyMonitor`.

### Limits

- Through `startDictationHotkeyMonitorIfNeeded` the monitor runs only when onboarding is complete, the `PushToTalkEnablementPolicy` permission profile is satisfied and `enablePushToTalk` is on. In every other case the controller stops the monitor.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/hotkey-monitor.swift` | Code | line 74: HotkeyMonitor installs the event monitors and runs the hold and toggle gestures |
| `native/sources/native-app/controller.swift` | Code | line 14348: startDictationHotkeyMonitorIfNeeded applies the saved shortcut and starts the monitor when the gate allows it |
| `native/sources/native-app/shortcuts-view.swift` | Code | Provides the "Hold to dictate" row with its key-cap recorder cell and the "Activation delay" field in the "Options" group |
| `native/sources/native-app/push-to-talk-enablement-policy.swift` | Code | Decides whether the dictation monitor may start |
| `native/sources/native-app/models.swift` | Code | Stores `dictationHotkey` and `hotkeyTriggerThresholdMS`, and declares the default shortcut as the Right Option key |
| `native/tests/transcriber-tests/models-tests.swift` | Test | Covers the hold, toggle and double-tap gestures and the trigger timing clamp |

Origin: upstream

### Related

- [Hold to talk](#hold-to-talk) - Hold the shortcut to record
- [Press to toggle](#press-to-toggle) - Press the shortcut to start and stop

---

## Hold to talk

Use this to record while you hold the dictation shortcut. Releasing the key stops the take. You meet the mode in the "Shortcuts" screen as the switch on the "Hold to dictate" row of the "Dictation" section.

### How it works

#### The gesture

- While the user holds the shortcut, `HotkeyMonitor` arms the session on key down and starts recording after the activation delay.
- Releasing the key calls `handleStop`, which ends the audio session and sends the take to transcription.
- For a key combination, the `pushToTalk` activation ends the session when the chord key or one of its modifiers is released. `finishCombinationPushToTalk` calls `onStop` after recording started and `onCancel` when the take was only prepared.

#### The "Shortcuts" screen

- The row shows no detail line while it is idle with the switch on.
- With the switch off the line reads "Push to Talk is turned off." when the setup use case includes push to talk, and "Dictation wasn’t enabled during setup." otherwise.
- While a new shortcut is being recorded the line reads "Press a modifier for Hold to talk, or a modifier and a key for Toggle. Escape cancels, Delete clears."

#### Permissions

- The `PermissionProfile` of `PushToTalkEnablementPolicy` chooses the `.paste` or `.voiceNote` permission set. The `.paste` set also requires Accessibility.
- When permissions are missing, `missingPermissionsMessage` states them, for example "Grant Microphone, Accessibility and Input Monitoring to use Push to Talk."
- A pending enable is stored by `PushToTalkEnablementIntentStore` under `pushToTalk.pendingEnable`, and the app asks for the missing permissions.
- `reconcilePendingPushToTalkEnableIfReady` retries the enable after onboarding, and the monitor starts when the permission profile is satisfied.

### Limits

- If the key comes up before recording starts, the monitor calls `onCancel` and keeps no take. With double tap on, a short tap delays that call through `scheduleArmCancel` for the double tap window.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/push-to-talk-enablement-policy.swift` | Code | line 32: PushToTalkEnablementPolicy decides when the dictation monitor may start and which permissions the chosen use case needs |
| `native/sources/native-app/hotkey-monitor.swift` | Code | Runs the held-key gesture and reports the start and stop callbacks |
| `native/sources/native-app/controller.swift` | Code | updatePushToTalkEnabled applies the switch, stores a pending request and starts or stops the monitor |
| `native/sources/native-app/shortcuts-view.swift` | Code | Shows the "Dictation" section with the switch and the permission message |
| `native/sources/native-app/settings-definitions.swift` | Code | Defines the `push_to_talk` setting with the label "Push to talk dictation" |
| `native/sources/native-app/models.swift` | Code | Stores `enablePushToTalk` |
| `native/tests/transcriber-tests/push-to-talk-enablement-policy-tests.swift` | Test | Covers the start gate, the permission outcomes and the pending enable policy |

Origin: upstream

### Related

- [Dictation hotkey](#dictation-hotkey) - The shortcut that runs dictation
- [Press to toggle](#press-to-toggle) - Press the shortcut to start and stop

---

## Press to toggle

Use this to start dictation with one press of a key combination and stop it with the next press. You choose the mode in the "Shortcuts" screen under "Recording mode" in the "Options" section.

### How it works

- `AppConfig` stores the mode in `dictationCombinationActivation`, which is `.pushToTalk` or `.toggle`.
- With `.toggle`, a single key press calls `fireCombinationToggle`, which calls `onToggleStart`. The next press calls `onToggleStop`.
- The controller sets `combinationToggleRequiresHold` to false on the dictation monitor, so the press does not wait for a hold.
- Escape cancels a hands-free take.
- The "Options" section of the "Shortcuts" screen shows a "Recording mode" menu backed by the `dictation_activation` setting, with the detail "Dictation: hold to talk, or press once to start and again to stop". Its choices are "Hold to talk" and "Press to toggle".
- The mode-dependent prompt is `dictationStartPrompt`, which the floating indicator shows while the pointer hovers over it, not a caption under "Dictation": "Hold <shortcut label> to dictate" in hold mode and "Press <shortcut label> to dictate" in toggle mode.

### Limits

- Toggle mode applies only when `dictationHotkey` is a key combination.
- The menu is disabled while push to talk is off, while a shortcut is being recorded and while a dictation session is active.
- Selecting "Press to toggle" while the shortcut is a bare modifier starts a shortcut capture. `updateDictationCombinationActivation` rejects toggle mode without a combination, and the setting reports "Choose a modifier + key before enabling Press to toggle."
- Assigning a bare modifier shortcut later returns the mode to `.pushToTalk`.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Code | line 2296: dictationCombinationActivation stores the chosen mode and isDictationCombinationToggle requires a saved key combination |
| `native/sources/native-app/hotkey-monitor.swift` | Code | Fires the toggle on the key press when the monitor does not require a hold |
| `native/sources/native-app/settings-definitions.swift` | Code | Defines the "Dictation recording mode" setting with the "Hold to talk" and "Press to toggle" choices |
| `native/sources/native-app/shortcuts-view.swift` | Code | Shows the "Recording mode" menu in the "Options" section with its detail line |
| `native/sources/native-app/controller.swift` | Code | updateDictationCombinationActivation validates the mode and handleToggleStart and handleToggleStop run the session |
| `native/tests/transcriber-tests/models-tests.swift` | Test | Covers the immediate toggle gesture and the saved activation value |
| `native/tests/transcriber-tests/computer-use-settings-tests.swift` | Test | Covers the recording mode setting transaction and the reset to push to talk |

Origin: upstream

### Related

- [Hold to talk](#hold-to-talk) - Hold the shortcut to record
- [Dictation hotkey](#dictation-hotkey) - The shortcut that runs dictation

---

## Double-tap dictation

Use this to start a hands-free dictation session with two quick taps of the dictation key. A later press stops it. You turn the gesture on in the "Shortcuts" screen on the "Hands-free mode" row of the "Options" section.

### How it works

- `enableDoubleTapDictation` in `AppConfig` is on by default. The controller copies it to `doubleTapEnabled` on the dictation monitor and on the computer use monitor.
- On a bare modifier shortcut, the monitor remembers a short tap in `lastTapWasShort` and its time in `lastTapUpTime`. A second key down within `doubleTapWindow` sets `toggleActive` and calls `onToggleStart`.
- The next key down while `toggleActive` stops the session through `onToggleStop`. Escape cancels the take.
- The "Options" section holds the `double_tap_dictation` switch on its "Hands-free mode" row, with the detail "Double-tap dictation or Computer Use to start, and tap again to stop". The setting label is "Double tap dictation".

### Limits

- A key release does not stop a toggle.
- If the second press arrives after `doubleTapWindow`, the monitor arms a normal held session instead of a toggle.
- Turning the switch off removes the toggle gesture, so a short tap no longer starts a hands-free session.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Code | line 2293: enableDoubleTapDictation stores the switch that the controller copies to each monitor |
| `native/sources/native-app/hotkey-monitor.swift` | Code | Detects the second tap inside doubleTapWindow and runs the hands-free start and stop |
| `native/sources/native-app/controller.swift` | Code | Applies enableDoubleTapDictation to the dictation and computer use monitors |
| `native/sources/native-app/settings-definitions.swift` | Code | Defines the `double_tap_dictation` switch with the label "Double tap dictation" |
| `native/sources/native-app/shortcuts-view.swift` | Code | Shows the "Hands-free mode" row of the "Options" section with the double-tap switch |
| `native/tests/transcriber-tests/models-tests.swift` | Test | Covers the double-tap window, the hands-free lifecycle and the window guard for bare modifiers |

Origin: upstream

### Related

- [Dictation hotkey](#dictation-hotkey) - The shortcut that runs dictation
- [Press to toggle](#press-to-toggle) - Press the shortcut to start and stop

---

## Insert dictated text

Use this to insert a finished dictation at the cursor of a notes app or another text field. The app stages the transcript on the clipboard, pastes it into the frontmost app and restores the previous clipboard contents.

### How it works

- When the user stops a dictation, `completeDictationPaste` calls `paste` in `PasteController` with the final text and `appendDictationSentenceSpace` set to true.
- `paste` saves the current clipboard, writes the transcript to the general pasteboard, sends the paste chord and restores the previous clipboard after `clipboardRestoreDelay`.
- The paste chord comes from `PasteShortcut`. "Automatic (⌘V)" resolves Command and the key that types "v" in the current keyboard layout. A custom chord is used as recorded.
- `simulatePaste` posts the chord as a synthetic key event that Skilled Transcriber marks.
- When the paste is dispatched, the same completion saves the prepared text and starts dictionary correction monitoring if it is enabled.
- The "Paste shortcut" row in the "Dictations" screen selects the automatic chord or starts the recording of a custom chord.

### Limits

- The restore is skipped when the clipboard changed in between, and content that an app renders on demand may come back in part.
- If the clipboard write fails or another app takes the clipboard before dispatch, the app sends no paste. The app still saves the transcript to Dictations when privacy mode allows it. It then shows the warning "Dictation wasn't pasted. Find it in Dictations."

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/paste-controller.swift` | Code | line 10: PasteController stages the text, dispatches the paste chord and restores the clipboard |
| `native/sources/native-app/controller.swift` | Code | line 17379: completeDictationPaste calls the paste and saves or warns after the clipboard settles |
| `native/sources/native-app/paste-shortcut.swift` | Code | Defines PasteShortcut and resolves the automatic Command-V chord for the current layout |
| `native/sources/native-app/settings-definitions.swift` | Code | Defines the `paste_shortcut` menu with the label "Paste shortcut" |
| `native/sources/native-app/settings-view.swift` | Code | Shows the "Paste shortcut" row in the "When you stop" section of the "Dictation" pane |
| `native/sources/native-app/models.swift` | Code | Stores `pasteShortcut` |
| `native/tests/transcriber-tests/paste-controller-tests.swift` | Test | Covers clipboard-preserving paste, keyboard simulation and clipboard restoration |

Origin: upstream

### Related

- [Dictation hotkey](#dictation-hotkey) - The shortcut that runs dictation
- [Live streaming dictation](features--dictation-live.md#live-streaming-dictation) - Text at the cursor from a streaming model

---

## Custom paste shortcut

Use this to record the keyboard chord that Skilled Transcriber sends to paste text and save it as the paste shortcut. You meet the control in Settings, and the chord it records is the one Skilled Transcriber sends when it pastes.

### How it works

- Settings lists a "Paste shortcut" row. The menu offers "Automatic (⌘V)" and, when a custom chord is already saved, that chord. The last choice is "Record custom shortcut…", which hands the work to `PasteShortcutRecorder`.
- The recorder asks for "Press a modifier + key. Escape cancels."
- A free chord is committed through `updatePasteShortcut` and stored as the `custom` case of `PasteShortcut`.
- With the `automatic` case, `resolve` in `PasteKeyboardLayout` finds the key that types "v" under Command in the current input layout at dispatch time and falls back to the ASCII-capable layout.

### Limits

- A chord is kept only after the key and the modifier are released, and `supportedModifiers` on `PasteKeyChord` limits the modifiers to Command, Control, Option and Shift.
- Caps Lock and Fn flags are not part of a saved chord, and a modifier key code is refused.
- The recorder also stops when Skilled Transcriber resigns active, when a window of the app loses key focus, when dictation leaves idle, when a meeting starts or records and when Find, Actions or a click in a text field takes the keyboard. `paste-shortcut-control.swift` ends the attempt after 30 seconds.
- A chord that already activates another Skilled Transcriber feature is refused with "That shortcut activates another Skilled Transcriber feature. Choose a different chord."
- No global hotkey is registered for the chord.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/paste-shortcut-control.swift` | Code | line 125: PasteShortcutControl draws the menu, the capture state and the messages |
| `native/sources/native-app/paste-shortcut.swift` | Code | `PasteShortcut`, `PasteKeyChord` and `PasteKeyboardLayout` hold the saved chord and resolve the automatic key |
| `native/sources/native-app/settings-definitions.swift` | Code | The `paste_shortcut` definition selects Automatic or the saved chord |
| `native/tests/transcriber-tests/paste-shortcut-tests.swift` | Test | Checks `PasteKeyboardLayout.commandChord` mapping and the pop-up built from "Automatic (⌘V)" |

Origin: upstream

### Related

- [Insert dictated text](#insert-dictated-text)
- [Dictation hotkey](#dictation-hotkey)
