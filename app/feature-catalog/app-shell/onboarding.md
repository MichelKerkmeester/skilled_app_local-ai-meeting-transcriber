---
title: "Onboarding"
description: "The first-start checklist page: every setup step on one page with a count and progress bar, any step opening in a card and opening again, a skip per step, Finish setup later and Close when all steps are done, in a resizable window. The speech model download, the shortcut recorder, every permission, the practice dictation and the calendar step keep their present behavior inside their cards."
trigger_phrases:
  - "onboarding"
  - "first start checklist"
  - "first run setup"
  - "setup window"
  - "finish setup later"
  - "set up again"
  - "speech model download"
  - "dictation shortcut preview"
version: 1.2.0.0
---

# Onboarding

## 1. OVERVIEW

The first-start window opens at 800 by 560 in the one Dark appearance and can be resized down to 520 points wide and closed. A top bar holds the brand mark and Transcriber at the left and Finish setup later at the right, or Close once every step is done. Below it, a centered column holds the title "Set up in three minutes", the count such as "1 of 7 done" with "Your audio and text go only to services you set up.", the progress bar, a "What you use it for" line, and the checklist rows. Once every step is done the title reads "You're ready", the line at the right reads "Select a step to change it.", and Start meeting and Open Transcriber stand under the list.

A full setup lists seven steps in order: Speech model, Microphone, Try your voice, Sound of the call, Dictation key, Write in other apps and Your calendar. A use that needs fewer steps lists fewer. Dictation alone lists five, meetings alone four and voice notes alone four. Name and use choice are not steps. They stand above the list behind a Change button that opens both.

A row opens its step in a card under the row. A done row carries a check and its result. A skipped row says Skipped and is not counted as done. Any row can be opened again. Finishing or skipping a step opens the next step that waits.

---

## 2. HOW IT WORKS

While `config.hasCompletedOnboarding` is false the app opens the setup window instead of the dashboard. `SetupChecklistLogic` in `onboarding-flow.swift` derives the steps for the chosen use case, which steps the live facts already satisfy, and where a stored step opens next. Progress version 6 in `OnboardingProgress` stores the done and skipped checklist steps and reads version 5, marking the steps a saved walk had passed as done.

The "What you use it for" line names the chosen workflows. Change opens the name field and the four use cards from the welcome screen: Voice notes, Dictation, Meetings and Everything, with multi-select semantics. Changing the use relists the steps at once.

Speech model opens the two compare cards, Parakeet Unified and Parakeet v3, with the download block under them: title, percentage, progress track, byte line, time left, pause or resume, the line "The download will continue while you finish setup.", a ready state and a failed state with retry. The download continues in the background through later steps, after Finish setup later and after the window closes. The first speech model stays the one the app picks today, and its row names it with its real state.

Microphone opens the "Record your voice" card with its reason, Allow microphone and Skip for now, and until access is allowed the line about the macOS question. A refused microphone says so in the card and its button opens Settings.

Try your voice holds the voice test. The card names a sentence in the language the chosen model is set to, with automatic detection reading the English sentence. It records from the chosen microphone with no key to hold, shows the words while the person speaks with the unfinished end dimmed, and says whether the voice was loud enough and whether the words match. Live models show words live and Apple Speech shows them after a pause. After a pause the card keeps Checking for a match while a live model finishes its words. Words that arrive in that time are judged again. A verdict that is not a match stands only after the finish time. A match stops the capture at once and the words stay. That works is enabled only for a loud enough match and marks the step Voice test passed. Skip is there in every state and Again starts over. One session owns the capture and the model and stops both when the card closes, the window closes, the step is skipped, a meeting starts, the attempt reaches 20 seconds, the device fails or the app quits. A dictation start or a computer use command stops it too. The test never starts while a meeting, a dictation or a computer use command holds the microphone. The card then names the owner and Skip still works. Each attempt writes in its own folder and removes only that folder. No sound and no text of the test is kept or pasted and its temporary file is removed on every stop. The microphone menu lists Automatic and the present input devices and sets the dictation microphone. Without microphone access the card names the reason and opens the Microphone step. While the model downloads the card shows the download state of the Speech model step.

Sound of the call holds the System Audio row, or Screen Recording where the app uses it, and the "When a call starts" choice with Ask me and Manual. Dictation key holds the Input Monitoring row, the shortcut recorder with its keyboard preview and the supported keys. Below the recorder it holds the practice dictation with the key: the practice card keeps its live dot, listening state, timer, waveform, transcript, held key cap and discard notice, and a successful practice shows its text without completing the step. When the key or a permission the practice needs is missing, the practice section names the step that grants it and opens that step. The permission restart is offered before the practice test only when a permission was granted in this sitting and every permission practice needs is in place. Write in other apps holds the Accessibility row with its System Settings drag guide. Your calendar holds calendar access and the "Google or Exchange" row that opens the accounts of macOS. Every permission keeps its present macOS call, polling, Waiting state, Open Settings action and drag guide.

Once every step is done, the quick reference keys, the model line and the summary service with Choose stand under the list. Start meeting shows only when meetings are chosen and starts a meeting on the Meetings page. Open Transcriber opens the same page the old finish button opened, Meetings when meetings are chosen and Dictations otherwise.

Finish setup later and Close leave setup and open the app. The first run writes its settings once, through `completeOnboarding`, and a running model download continues through `continueModelPreparationAfterOnboarding`. Finish setup later keeps the progress file with its done and skipped steps.

Setup opens again from Settings, General, under "Set up again", and from Command-K on every dashboard page. A reopened setup reads the live settings and writes only what changes in a step: the model step writes the speech model, the key step writes the dictation key, and the name, use and meeting start choice write their own setting. Opening a step starts no model download for the model already chosen. Opening and closing a reopened setup changes no setting by itself.

Tab moves through rows and card buttons, Space opens a row, Return runs the main button of the open card and is That works in the voice test while it is enabled, Escape closes the open card and is Skip in the voice test, and Command-W is Finish setup later. With Reduce Motion on, a card opens without movement, the voice test waveform stands still and the bar jumps to its value.

Setup also shows when `config.json` exists but cannot be read. The app then keeps that file as `config-unreadable-<date>.json` beside it before its first save, and a message names the copy and offers Show in Finder. One unreadable word, template, cleanup prompt or suggestion no longer empties its list: the app leaves that entry out, keeps the rest and keeps a copy of the file in the same way.

A speech model that cannot run is dimmed, and the line that says why keeps its red. Without a microphone the voice test card names No microphone and the practice card names No microphone.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/onboarding-view.swift` | Handler | line 28: OnboardingView composes the checklist page, its cards and leaveSetup at line 3243 |
| `native/sources/native-app/voice-test-session.swift` | Shared | line 101: VoiceTestPresentation holds one attempt and line 250: VoiceTestSession owns the capture and the model session |
| `native/sources/native-app/voice-test-card.swift` | Handler | line 21: VoiceTestCard draws the Try your voice step card |
| `native/sources/native-app/onboarding-setup-state.swift` | Shared | line 311: OnboardingSetupState holds the pure welcome, model, shortcut, permission, practice, checklist row and finish view state, and VoiceTestSentences after it holds one sentence per model language |
| `native/sources/native-app/onboarding-flow.swift` | Shared | line 7: OnboardingFlow orders the stored steps and line 256: SetupChecklistLogic derives the checklist steps, done marks and pending navigation |
| `native/sources/native-app/onboarding-progress.swift` | Shared | line 91: OnboardingProgress stores the schema six resume file with done and skipped steps and line 35: the current schema version |
| `native/sources/native-app/onboarding-window-controller.swift` | Handler | line 33: OnboardingWindowController builds the resizable window and hands the view the saved progress |
| `native/sources/native-app/controller.swift` | Handler | line 6517: showOnboardingAgain reopens setup, line 6947: stopVoiceTestForMeetingStart stops the voice test, line 6952: stopVoiceTestForMicrophoneUse stops it for the other microphone owners and line 7172: completeOnboarding saves the choices once and opens the dashboard |
| `native/sources/native-app/design-system/molecules/setup-steps.swift` | Shared | line 110: TranscriberSetupSteps draws the catalogued rail, line 58: TranscriberSetupStepsLogic resolves its states and line 340: TranscriberSetupChecklistRow draws one checklist row |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/setup-checklist-tests.swift` | Automated test | Steps per use case, derived done marks, skip and reopen rules, progress version 6, the window floor, keys and the Settings entry |
| `native/tests/transcriber-tests/onboarding-flow-tests.swift` | Automated test | Stored step order per use case, counts, resume and completion tab |
| `native/tests/transcriber-tests/onboarding-progress-tests.swift` | Automated test | Progress schema six, version five migration, meeting choice persistence and permission gate resume |
| `native/tests/transcriber-tests/onboarding-redesign-tests.swift` | Automated test | Pure welcome cards, model comparison and download formatting, shortcut key mapping, permission rows, practice phases, finish quick reference and window metrics |
| `native/tests/transcriber-tests/voice-test-tests.swift` | Automated test | Level and match rules, live and after-pause words, every stop way out, sentences for every model language and the card at every width |
| `native/tests/transcriber-tests/design-system-components-tests.swift` | Automated test | Setup steps model and rail state cases |
| `native/tests/transcriber-tests/design-system-atom-tests.swift` | Automated test | Key cap preview and chip metrics and shortcut hint cases |
| `native/tests/transcriber-tests/design-system-molecule-tests.swift` | Automated test | List row setup accessories and pane header setup metrics |
| `native/tests/transcriber-tests/design-system-organism-tests.swift` | Automated test | Action bar setup footer metrics |
| `native/tests/transcriber-tests/design-system-manifest-tests.swift` | Automated test | Manifest entries and axes for the changed components |
| `native/tests/transcriber-tests/screenshot-reference-render-tests.swift` | Automated render | Onboarding renders and the changed component galleries |

---

## 4. SOURCE METADATA

- Group: App shell
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `app-shell/onboarding.md`
- Origin: upstream

Related references:
- [onboarding-permissions.md](onboarding-permissions.md) - The per-step permission cards inside the checklist
- [permissions.md](permissions.md) - The same permissions later in Settings
