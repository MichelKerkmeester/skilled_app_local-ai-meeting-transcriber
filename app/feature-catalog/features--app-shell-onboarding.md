---
title: "Skilled Transcriber app: App shell, onboarding"
description: "Feature catalog for the app shell category of the app skill."
version: 1.2.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "onboarding"
  - "first start checklist"
  - "first run setup"
  - "setup window"
  - "finish setup later"
  - "set up again"
  - "speech model download"
  - "dictation shortcut preview"
  - "onboarding permission gate"
  - "permission step"
  - "allow access"
  - "setup permissions"
  - "microphone card"
  - "permission drag guide"
  - "drag Skilled Transcriber into accessibility"
  - "system settings guide"
  - "add Skilled Transcriber to the permission list"
---

# Skilled Transcriber app: App shell, onboarding

[All features](feature-catalog.md) · [Onboarding](#onboarding) · [Onboarding permission gate](#onboarding-permission-gate) · [Permission drag guide](#permission-drag-guide)

---

## Onboarding

Set up Skilled Transcriber when it starts for the first time. The setup window puts every step on one checklist page, and each step opens in a card where you do it, skip it or come back to it.

### How it works

#### The window and the page

- The first-start window opens at 800 by 560 in the one Dark appearance and can be resized down to 520 points wide and closed.
- A top bar holds the brand mark and Transcriber at the left and Finish setup later at the right, or Close once every step is done.
- Below it a centered column holds the title "Set up in three minutes", the count such as "1 of 7 done" with "Your audio and text go only to services you set up.", the progress bar, a "What you use it for" line and the checklist rows.
- Once every step is done the title reads "You're ready", the line at the right reads "Select a step to change it." and Start meeting and Open Transcriber stand under the list.

#### The checklist rows

- A full setup lists seven steps in order: Speech model, Microphone, Try your voice, Sound of the call, Dictation key, Write in other apps and Your calendar.
- A use that needs fewer steps lists fewer. Dictation alone lists five, meetings alone four and voice notes alone four.
- A row opens its step in a card under the row. A done row carries a check and its result. Any row can be opened again.
- Finishing or skipping a step opens the next step that waits.
- The speech model download, the shortcut recorder, every permission, the practice dictation and the calendar step keep their present behavior inside their cards.

#### What the app does behind the page

- While `config.hasCompletedOnboarding` is false the app opens the setup window instead of the dashboard.
- `SetupChecklistLogic` in `onboarding-flow.swift` derives the steps for the chosen use case, which steps the live facts already satisfy, and where a stored step opens next.
- Progress version 6 in `OnboardingProgress` stores the done and skipped checklist steps and reads version 5, marking the steps a saved walk had passed as done.
- The "What you use it for" line names the chosen workflows.
- Change opens the name field and the four use cards from the welcome screen: Voice notes, Dictation, Meetings and Everything, with multi-select semantics.
- Changing the use relists the steps at once.

#### Speech model

- Speech model opens the two compare cards, Parakeet Unified and Parakeet v3, with the download block under them: title, percentage, progress track, byte line, time left, pause or resume.
- The download block also holds the line "The download will continue while you finish setup.", a ready state and a failed state with retry.
- The download continues in the background through later steps, after Finish setup later and after the window closes.
- The first speech model stays the one the app picks today, and its row names it with its real state.

#### Microphone

- Microphone opens the "Record your voice" card with its reason, Allow microphone and Skip for now. Until access is allowed it also holds the line about the macOS question.
- A refused microphone says so in the card and its button opens Settings.

#### Try your voice

- Try your voice holds the voice test. The card names a sentence in the language the chosen model is set to, with automatic detection reading the English sentence.
- It records from the chosen microphone with no key to hold. It shows the words while the person speaks with the unfinished end dimmed. It says whether the voice was loud enough and whether the words match.
- Live models show words live and Apple Speech shows them after a pause.
- After a pause the card keeps Checking for a match while a live model finishes its words. Words that arrive in that time are judged again.
- A verdict that is not a match stands only after the finish time. A match stops the capture at once and the words stay.
- That works is enabled only for a loud enough match and marks the step Voice test passed. Skip is there in every state and Again starts over.
- One session owns the capture and the model and stops both when the card closes, the window closes, the step is skipped, a meeting starts, the attempt reaches 20 seconds, the device fails or the app quits.
- A dictation start or a computer use command stops it too.
- Each attempt writes in its own folder and removes only that folder.
- The microphone menu lists Automatic and the present input devices and sets the dictation microphone.
- Without microphone access the card names the reason and opens the Microphone step.
- While the model downloads the card shows the download state of the Speech model step.

#### The other steps

- Sound of the call holds the System Audio row, or Screen Recording where the app uses it. It also holds the "When a call starts" choice with Ask me and Manual.
- Dictation key holds the Input Monitoring row, the shortcut recorder with its keyboard preview and the supported keys.
- Below the recorder it holds the practice dictation with the key: the practice card keeps its live dot, listening state, timer, waveform, transcript, held key cap and discard notice.
- When the key or a permission the practice needs is missing, the practice section names the step that grants it and opens that step.
- Write in other apps holds the Accessibility row with its System Settings drag guide.
- Your calendar holds calendar access and the "Google or Exchange" row that opens the accounts of macOS.
- Every permission keeps its present macOS call, polling, Waiting state, Open Settings action and drag guide.

#### Finishing and reopening

- Once every step is done, the quick reference keys, the model line and the summary service with Choose stand under the list.
- Open Transcriber opens the same page the old finish button opened, Meetings when meetings are chosen and Dictations otherwise.
- Finish setup later and Close leave setup and open the app.
- The first run writes its settings once, through `completeOnboarding`. A running model download continues through `continueModelPreparationAfterOnboarding`.
- Finish setup later keeps the progress file with its done and skipped steps.
- Setup opens again from Settings, General, under "Set up again" and from Command-K on every dashboard page.
- A reopened setup reads the live settings and writes only what changes in a step: the model step writes the speech model, the key step writes the dictation key and the name, use and meeting start choice write their own setting.

#### Keys and Reduce Motion

- Tab moves through rows and card buttons. Space opens a row.
- Return runs the main button of the open card and is That works in the voice test while it is enabled.
- Escape closes the open card and is Skip in the voice test. Command-W is Finish setup later.
- With Reduce Motion on, a card opens without movement, the voice test waveform stands still and the bar jumps to its value.

### Limits

- Name and use choice are not steps. They stand above the list behind a Change button that opens both.
- A skipped row says Skipped and is not counted as done.
- Start meeting shows only when meetings are chosen and starts a meeting on the Meetings page.
- A successful practice shows its text without completing the step.
- The permission restart is offered before the practice test only when a permission was granted in this sitting and every permission practice needs is in place.
- The test never starts while a meeting, a dictation or a computer use command holds the microphone. The card then names the owner and Skip still works.
- No sound and no text of the test is kept or pasted and its temporary file is removed on every stop.
- Opening a step starts no model download for the model already chosen. Opening and closing a reopened setup changes no setting by itself.
- Setup also shows when `config.json` exists but cannot be read. The app then keeps that file as `config-unreadable-<date>.json` beside it before its first save. A message names the copy and offers Show in Finder.
- One unreadable word, template, cleanup prompt or suggestion no longer empties its list: the app leaves that entry out, keeps the rest and keeps a copy of the file in the same way.
- A speech model that cannot run is dimmed. The line that says why keeps its red. Without a microphone the voice test card names No microphone and the practice card names No microphone.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/onboarding-view.swift` | Code | line 28: OnboardingView composes the checklist page, its cards and leaveSetup at line 3243 |
| `native/sources/native-app/voice-test-session.swift` | Code | line 101: VoiceTestPresentation holds one attempt and line 250: VoiceTestSession owns the capture and the model session |
| `native/sources/native-app/voice-test-card.swift` | Code | line 21: VoiceTestCard draws the Try your voice step card |
| `native/sources/native-app/onboarding-setup-state.swift` | Code | line 311: OnboardingSetupState holds the pure welcome, model, shortcut, permission, practice, checklist row and finish view state, and VoiceTestSentences after it holds one sentence per model language |
| `native/sources/native-app/onboarding-flow.swift` | Code | line 7: OnboardingFlow orders the stored steps and line 256: SetupChecklistLogic derives the checklist steps, done marks and pending navigation |
| `native/sources/native-app/onboarding-progress.swift` | Code | line 91: OnboardingProgress stores the schema six resume file with done and skipped steps and line 35: the current schema version |
| `native/sources/native-app/onboarding-window-controller.swift` | Code | line 33: OnboardingWindowController builds the resizable window and hands the view the saved progress |
| `native/sources/native-app/controller.swift` | Code | line 6632: showOnboardingAgain reopens setup, line 6950: stopVoiceTestForMeetingStart stops the voice test, line 6955: stopVoiceTestForMicrophoneUse stops it for the other microphone owners and line 7175: completeOnboarding saves the choices once and opens the dashboard |
| `native/sources/native-app/design-system/molecules/setup-steps.swift` | Code | line 110: TranscriberSetupSteps draws the catalogued rail, line 58: TranscriberSetupStepsLogic resolves its states and line 340: TranscriberSetupChecklistRow draws one checklist row |
| `native/tests/transcriber-tests/setup-checklist-tests.swift` | Test | Steps per use case, derived done marks, skip and reopen rules, progress version 6, the window floor, keys and the Settings entry |
| `native/tests/transcriber-tests/onboarding-flow-tests.swift` | Test | Stored step order per use case, counts, resume and completion tab |
| `native/tests/transcriber-tests/onboarding-progress-tests.swift` | Test | Progress schema six, version five migration, meeting choice persistence and permission gate resume |
| `native/tests/transcriber-tests/onboarding-redesign-tests.swift` | Test | Pure welcome cards, model comparison and download formatting, shortcut key mapping, permission rows, practice phases, finish quick reference and window metrics |
| `native/tests/transcriber-tests/voice-test-tests.swift` | Test | Level and match rules, live and after-pause words, every stop way out, sentences for every model language and the card at every width |
| `native/tests/transcriber-tests/design-system-components-tests.swift` | Test | Setup steps model and rail state cases |
| `native/tests/transcriber-tests/design-system-atom-tests.swift` | Test | Key cap preview and chip metrics and shortcut hint cases |
| `native/tests/transcriber-tests/design-system-molecule-tests.swift` | Test | List row setup accessories and pane header setup metrics |
| `native/tests/transcriber-tests/design-system-organism-tests.swift` | Test | Action bar setup footer metrics |
| `native/tests/transcriber-tests/design-system-manifest-tests.swift` | Test | Manifest entries and axes for the changed components |
| `native/tests/transcriber-tests/screenshot-reference-render-tests.swift` | Test | Onboarding renders and the changed component galleries |

Origin: upstream

### Related

- [Onboarding permission gate](#onboarding-permission-gate) - The per-step permission cards inside the checklist
- [Permissions settings](features--app-shell-preferences.md#permissions-settings) - The same permissions later in Settings

---

## Onboarding permission gate

Give Skilled Transcriber the macOS permissions a use case needs without leaving setup. Each permission stands in its own checklist step card with its purpose, its status and an Allow access action. The real permission gate stays authoritative for what the use case needs.

### How it works

#### What each use case needs

- `OnboardingPermissionGate` reads an `OnboardingPermissionSnapshot` and answers whether the chosen use case has what it needs. It stays authoritative for what a use case needs.
- Dictation needs microphone, accessibility and input monitoring.
- Voice notes needs microphone and input monitoring.
- Meetings needs microphone plus system audio through the Core Audio tap. When the tap is off it needs screen recording instead.

#### The permission rows

- Microphone is step 2, the sound of the call is step 4, Input Monitoring stands in the Dictation key step and Accessibility stands in Write in other apps.
- `OnboardingSetupState.permissionRows` builds the row for each step in the shared `TranscriberListRow` setup layout.
- `Microphone` carries "Hear your voice for dictation and meetings.", `Accessibility` carries "Insert dictated text into other apps." and `Screen Recording` carries "Capture other speakers’ audio in calls." or the `System Audio` equivalent.
- `Input Monitoring` appears when push-to-talk needs it.
- A granted row shows a success check and `Allowed`. A missing row shows `Off` and an `Allow access` button.
- Pressing Allow access requests the existing native prompt or opens the existing System Settings guide.
- The row then shows a waiting state such as `Waiting` with `Open Settings`. The one-second poll flips the row to `Allowed` on its own and advances the checklist.
- Each card keeps the present request code, polling, Waiting state, Open Settings action and drag guide.
- `AccessibilityPermissionGuideController`, the System Settings yield behavior and the restart prompt through `confirmPermissionRestart` stay authoritative.

#### The microphone card

- The microphone card asks once with Skip microphone beside it.
- The card holds "Record your voice", its reason, Allow microphone, Skip for now and the line "When macOS asks for microphone access, choose Allow.".
- While macOS waits, its button reads Open Settings.
- A refused microphone says so in the card and its button opens Settings.

#### Skipping, granting and resuming

- A new user meets the cards in list order and can open any of them again.
- A user who resumes a half finished setup finds the granted permissions already done.
- Each permission step can be skipped.
- Granting a permission marks its step done and opens the next step that waits.
- `OnboardingPermissionGate.resumeStep` still returns the shared permissions step when a resume asks to pass it with access missing. The checklist opens at the Microphone card for that stored step.

#### The meeting start choice

- `Meeting setup` shows in the Sound of the call card: `When a call starts`, `Choose when to start taking notes.` and the compact `TranscriberSegmentedControl` with `Ask me` selected by default and `Manual`.
- The choice persists to the existing meeting prompt preference (`showMeetingDetectionNotification`).

### Limits

- A skipped step is not counted as done and its card is the same when opened again.
- A refused permission says what to do in its card.
- Neither meeting start choice starts a recording automatically.
- The `System Audio` row stays `Off` until macOS stored an answer that allows it.
- The restart for push-to-talk is offered before the practice test only when a permission was granted in this sitting and the required permissions stand.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/onboarding-progress.swift` | Code | line 18: OnboardingPermissionGate answers the per use case checks and line 72: resumeStep gates resuming past the shared view |
| `native/sources/native-app/onboarding-view.swift` | Code | line 28: OnboardingView draws the permission cards, requests access and polls the system state |
| `native/sources/native-app/onboarding-setup-state.swift` | Code | line 718: permissionRows builds the rows, status labels and waiting state for the chosen use case |
| `native/sources/native-app/controller.swift` | Code | line 7164: completeOnboarding persists the meeting start choice and prepares the window before a native prompt |
| `native/tests/transcriber-tests/onboarding-progress-tests.swift` | Test | Requirement checks per use case, resume gate and schema migration |
| `native/tests/transcriber-tests/onboarding-flow-tests.swift` | Test | Advance, restart and re-entry rules |
| `native/tests/transcriber-tests/onboarding-redesign-tests.swift` | Test | Permission row copy, status and action labels, waiting state and meeting choice mapping |
| `native/tests/transcriber-tests/setup-checklist-tests.swift` | Test | Derived done marks per permission and the refused and waiting cards |

Origin: upstream

### Related

- [Onboarding](#onboarding) - The checklist page that holds the permission cards
- [Permission drag guide](#permission-drag-guide) - The drag guide shown over System Settings

---

## Permission drag guide

Add Skilled Transcriber to a permission list in System Settings by dragging the row the app shows you. You meet the guide after pressing Grant for "Accessibility", "Input Monitoring" or "Screen Recording", in onboarding or in Settings.

### How it works

- A small floating guide sits over System Settings and shows a draggable row the user can drop into the permission list.
- The onboarding permission step calls `beginSystemPermissionGuide`. `FeaturePermission.openSettings` asks the guide controller directly.
- Both reach `AccessibilityPermissionGuideController.showWhenSystemSettingsIsAvailable`. The guide starts at `AccessibilityPermissionGuideController` in `accessibility-permission-guide-controller.swift`.
- A borderless panel then carries an instruction such as "Drag this row up into this list" and a second panel carries the draggable row with the app icon and name.
- After a drop that counts as an attempt the guide shows the title from `SetupGuideCopy.Accessibility.attemptedDropTitle` with the detail "If it appears above, turn on its switch".
- `shouldRestoreDragSource` brings the row back when Skilled Transcriber comes forward. It also brings the row back after `attemptedDropRetryWindow` while the access is still missing.
- The controller reads the permission state every `permissionCheckInterval` and dismisses the guide once access exists.
- The setup window stays mounted behind System Settings. `applySystemSettingsGuidePresentation` hides it while a usable guide is on screen.

### Limits

- `AccessibilityPermissionGuideDropPolicy` treats a drop as an attempt only when the drag ends inside the permission list region of the frontmost System Settings page.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/setup-guide-copy.swift` | Code | line 8: SetupGuideCopy holds the title and the detail shown after an attempted drop |
| `native/sources/native-app/interaction-permission-monitor.swift` | Code | `FeaturePermission` maps a permission to its guide and starts the guide before System Settings opens |
| `native/sources/native-app/onboarding-window-controller.swift` | Code | `applySystemSettingsGuidePresentation` hides, restores or activates the setup window around the guide |
| `native/sources/native-app/controller.swift` | Code | `beginSystemPermissionGuide` and `dismissSystemPermissionGuide` forward the request to the guide controller |
| `native/tests/transcriber-tests/accessibility-permission-guide-tests.swift` | Test | Checks the panel layout, the drop region test and the text shown after an attempted drop |

Origin: upstream

### Related

- [Permissions settings](features--app-shell-preferences.md#permissions-settings) - The Settings rows that start the guide
- [Onboarding permission gate](#onboarding-permission-gate) - The setup step that starts the guide
