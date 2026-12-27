# Permissions and recovery

The question this guide answers: how setup asks for access and what happens when a grant needs a restart.

## In short

- Each permission stands in its own checklist card with its use, status and Allow access.
- Every permission step can be skipped and stays on the list.
- The live permission gate decides what each use needs.
- Restart notices ask first and never interrupt current work.

## Permission cards

### Cards by step

- Microphone is its own step. Sound of the call holds system audio or Screen Recording.
- Dictation key holds Input Monitoring. Write in other apps holds Accessibility.

### Row states and actions

- A granted row shows a green check and `Allowed`.
- A missing row shows `Off` and an `Allow access` button.
- The button asks the native prompt or opens the System Settings guide.
- A waiting row shows a waiting state such as `Waiting` with `Open Settings`.
- A one-second poll flips the row to `Allowed` and advances the checklist.
- The System Audio row reads `Allowed` only after macOS stored an answer that allows it.
- A refused microphone says so in its card and the button opens Settings.

## What each use needs

- Dictation needs microphone, accessibility and input monitoring.
- Voice notes needs microphone and input monitoring.
- Meetings needs microphone and system audio, or screen recording when the tap is off.
- A skipped step is not counted as done and looks the same when opened again.

## Recovery

### Restart notice

- A granted access that needs a fresh process offers one restart notice on return.
- The notice has `Restart Skilled Transcriber` and `Later`.
- A native prompt dismissal or another app visit does not count as a Settings visit.
- Pending notices and saved destinations expire after 15 minutes.
- The restart notice stands above any open setup sheet and never queues behind it.
- Restart refuses to interrupt a recording, transcription, import, AI request or unsent chat draft.

### Restart rules

- Restart returns to the permissions step or the Permissions pane and rechecks access.
- A permission dialog allows macOS Quit & Reopen to reach normal shutdown.
- Never reset permissions or restart automatically on a background poll.
- The manual `Restart app…` action stays in Settings Privacy, in its Permissions card.

## Related

- [Onboarding](../onboarding/README.md)
- [Settings](../settings/README.md)
