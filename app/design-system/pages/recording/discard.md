# Stop and discard

The question this guide answers: how a live or processing recording is stopped without saving it.

## In short

- Stopping a recording without processing it is one action with one name.
- App panels read `Stop and discard…`. Native menus read `Stop and Discard Recording…`.
- The destructive rows stand last in their own Delete group.
- A meeting still processing after a plain Stop can be discarded too.

## Names and keys

- The shortcut is `Option-Command-period`, the Stop key with Option.
- The names live in `MeetingDiscardCopy`, the sheet in `MeetingDiscardSheet` and the panel order in `MeetingsMeetingActionLayout`.
- The recorder's right-click menu says `Stop and discard…` beside the capture modes.
- An Option-click on the recorder discards with the same question.
- After a plain Stop, the same slot reads `Discard and stop processing…` until the meeting is saved.

## Action order

- A meeting's actions go: the meeting itself, Recording with Stop first, Organize, then the destructive rows last.
- Stop and discard leads the Delete group, above Delete meeting.
- A section header and at least two rows stand between Stop and discard, so a slip from Stop never discards.
- A native menu never makes discard an Option alternate of Stop.
- Destructive rows use `destructiveText` ink on the panel's own row plate and the same key cap as every row.
- The key draws with `shortcutIsMenuOwned`, since the Meeting menu answers it from every window.
- The status bar menu shows no key equivalent. Native menus use title case, panels sentence case.

## The sheet

- The live sheet title is `Stop and discard?`, with the meeting name at the head of its message. The header glyph takes the state ink: coral, destructive or secondary.
- The processing sheet title is `Discard “<meeting>”?`.
- Its buttons come in order: Cancel, `Save & Process instead`, then `Stop and discard` last with Command-Delete.
- Cancel answers Return and Escape.
- With written notes the sheet adds one checkbox, `Keep my written notes as a note-only meeting`, unticked by default.
- The message explains that unchecked written notes are deleted too.
- The processing sheet offers only Cancel and `Discard and stop processing`.
- AppKit fills the default button with the system accent, so Cancel keeps the safe key and system fill.

## What discard does

- A live discard stops capture, deletes audio and the live transcript and processes nothing.
- It skips the final transcript, summary, notes export, meeting hook and full pass.
- When the row cannot be removed it is marked failed and shows in Meetings.
- A discarded meeting's detection stays quiet for the rest of that call, at least two minutes.
- A processing discard cancels the stop task and stops at the first gate it has not passed.
- The gates are before audio save, diarization, title and summary. The persist gate runs with the save.
- Once the meeting is saved, discard is refused and Delete meeting takes over.

## The Stop warning

- The Stop warning puts a green `Save & Process` on top, which answers Return. Cancel comes next and answers Escape.
- `Discard recording` stands last under a line, with the red edge of a delete and no key.
- A line under it says what is deleted and that typed notes stay.

## Related

- [Recording](../recording/README.md)
- [Recorder card and live transcript](./recorder.md)
