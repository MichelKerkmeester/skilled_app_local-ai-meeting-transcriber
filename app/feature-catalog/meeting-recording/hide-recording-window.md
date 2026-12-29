---
title: "Hide the recording window"
description: "The floating recording window can be a small dot during a meeting, by a button for this meeting or by a setting for every new one."
trigger_phrases:
  - "hide the recording window"
  - "small recording dot"
  - "during a meeting setting"
  - "show recording window"
version: 1.0.0.0
---

# Hide the recording window

## 1. OVERVIEW

The floating recording window can be a small dot during a meeting, by a button for this meeting or by a setting for every new one.

A user hides it with the eye button beside **Open** on the recorder card, with the same button on the line under the pointer, from the right-click menu, from the menu bar or from a Command-K panel of the live meeting. The setting **During a meeting** in Settings, Appearance, Recording indicator, takes **Show window** or **Small dot** and says what every new meeting starts with.

---

## 2. HOW IT WORKS

The dot is 28 points wide with the red mark in it, amber while paused. It stands where the window stood: the same screen and anchor, under the camera housing for the Notch place, or on the dragged place, and it can be dragged. The window round it is the dot, and its corners let a click through to the app below. With the Wings notch style, hiding takes the wings away and the dot stands under the camera.

A pointer that stays on the dot for a moment opens the card, and a click opens it at once. Leaving the card goes back to the dot. The card then shows **Keep shown** in the place of the hide button, which brings the line back for this meeting. The live transcript does not open by itself from the dot. The card offers **Show transcript** where the transcript setting is on.

A lost call side, a silent microphone, a full or nearly full disk and a notice of the meeting open the card. It goes back to the dot when the trouble clears or when the pointer has been on the card and left. The question before a stop is its own alert and the automatic stop countdown is its own notice, so neither needs the window.

The choice made during a meeting ends with that meeting. A change of the setting replaces it at once. The setting is stored as `meeting_window_style`, and the command line names it `during_meeting`.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/floating-indicator-controller.swift` | Handler | line 2300: setRecorderHidden holds the choice of the meeting and opens the card for a warning |
| `native/sources/native-app/meeting-recorder-view.swift` | Handler | line 166: dotFrame places the dot of a hidden recorder |
| `native/sources/native-app/status-bar-controller.swift` | Handler | line 488: hideWindow is the menu bar row of the live meeting |
| `native/sources/native-app/settings-definitions.swift` | Handler | line 304: during_meeting writes the setting and refreshes the indicator |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/floating-recorder-tests.swift` | Automated test | Checks the dot, the hover delay, the warnings, the setting and the menus |

---

## 4. SOURCE METADATA

- Group: Meeting recording
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `meeting-recording/hide-recording-window.md`
- Origin: fork-added (hide-recording-window)

Related references:
- [floating-transcript.md](floating-transcript.md) - Shows the transcript under the recorder card
- [pause-resume-recording.md](pause-resume-recording.md) - Pauses the recording from the same window
