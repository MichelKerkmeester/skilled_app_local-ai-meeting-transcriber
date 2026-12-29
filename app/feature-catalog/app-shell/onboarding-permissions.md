---
title: "Onboarding permission gate"
description: "Each permission of first-start setup stands in its own checklist step card with its purpose, status and Allow access action, and keeps the real permission gate authoritative. The microphone card asks once with Skip microphone beside it. A step can be skipped, and a refused permission says what to do in its card."
trigger_phrases:
  - "onboarding permission gate"
  - "permission step"
  - "allow access"
  - "setup permissions"
  - "microphone card"
version: 1.1.0.0
---

# Onboarding permission gate

## 1. OVERVIEW

Each permission of first-start setup stands in its own checklist step card. Microphone is step 2, the sound of the call is step 4, Input Monitoring stands in the Dictation key step and Accessibility stands in Write in other apps. Each card keeps the present request code, polling, Waiting state, Open Settings action and drag guide, and the `OnboardingPermissionGate` stays authoritative for what a use case needs.

A new user meets the cards in list order and can open any of them again. A user who resumes a half finished setup finds the granted permissions already done.

---

## 2. HOW IT WORKS

`OnboardingPermissionGate` reads an `OnboardingPermissionSnapshot` and answers whether the chosen use case has what it needs. Dictation needs microphone, accessibility and input monitoring. Voice notes needs microphone and input monitoring. Meetings needs microphone plus system audio through the Core Audio tap. When the tap is off it needs screen recording instead.

`OnboardingSetupState.permissionRows` builds the row for each step in the shared `TranscriberListRow` setup layout: `Microphone` with "Hear your voice for dictation and meetings.", `Accessibility` with "Insert dictated text into other apps.", `Screen Recording` with "Capture other speakers’ audio in calls." or the `System Audio` equivalent, and `Input Monitoring` when push-to-talk needs it. A granted row shows a success check and `Allowed`. A missing row shows `Off` and an `Allow access` button. Pressing it requests the existing native prompt or opens the existing System Settings guide, the row shows a waiting state such as `Waiting` with `Open Settings`, and the one-second poll flips the row to `Allowed` on its own and advances the checklist. The `System Audio` row stays `Off` until macOS stored an answer that allows it. `AccessibilityPermissionGuideController`, the System Settings yield behavior and the restart prompt through `confirmPermissionRestart` stay authoritative.

The microphone card asks once, with "Record your voice", its reason, Allow microphone, Skip microphone and the line "When macOS asks for microphone access, choose Allow.". While macOS waits, its button reads Open Settings. A refused microphone says so in the card and its button opens Settings.

Each permission step can be skipped. A skipped step is not counted as done and its card is the same when opened again. Granting a permission marks its step done and opens the next step that waits. The restart for push-to-talk is offered before the practice test only when a permission was granted in this sitting and the required permissions stand.

`Meeting setup` shows in the Sound of the call card: `When a call starts`, `Choose when to start taking notes.` and the compact `TranscriberSegmentedControl` with `Ask me` selected by default and `Manual`. The choice persists to the existing meeting prompt preference (`showMeetingDetectionNotification`) and neither choice starts a recording automatically.

`OnboardingPermissionGate.resumeStep` still returns the shared permissions step when a resume asks to pass it with access missing, and the checklist opens at the Microphone card for that stored step.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/onboarding-progress.swift` | Shared | line 18: OnboardingPermissionGate answers the per use case checks and line 72: resumeStep gates resuming past the shared view |
| `native/sources/native-app/onboarding-view.swift` | Handler | line 28: OnboardingView draws the permission cards, requests access and polls the system state |
| `native/sources/native-app/onboarding-setup-state.swift` | Shared | line 718: permissionRows builds the rows, status labels and waiting state for the chosen use case |
| `native/sources/native-app/controller.swift` | Handler | line 6958: completeOnboarding persists the meeting start choice and prepares the window before a native prompt |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/onboarding-progress-tests.swift` | Automated test | Requirement checks per use case, resume gate and schema migration |
| `native/tests/transcriber-tests/onboarding-flow-tests.swift` | Automated test | Advance, restart and re-entry rules |
| `native/tests/transcriber-tests/onboarding-redesign-tests.swift` | Automated test | Permission row copy, status and action labels, waiting state and meeting choice mapping |
| `native/tests/transcriber-tests/setup-checklist-tests.swift` | Automated test | Derived done marks per permission and the refused and waiting cards |

---

## 4. SOURCE METADATA

- Group: App shell
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `app-shell/onboarding.md`
- Origin: upstream

Related references:
- [onboarding.md](onboarding.md) - The checklist page that holds the permission cards
- [accessibility-guide.md](accessibility-guide.md) - The drag guide shown over System Settings
