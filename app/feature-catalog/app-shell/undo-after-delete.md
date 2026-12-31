---
title: "Undo after a delete"
description: "A delete waits about eight seconds before it runs, the item leaves the pages at once, and a notice with Undo or Command Z takes it back while it waits."
trigger_phrases:
  - "undo delete"
  - "pending delete"
  - "take back a delete"
  - "deleted by mistake"
version: 1.0.0.0
---

# Undo after a delete

## 1. OVERVIEW

A delete in the app is not final at once. The item leaves the pages immediately, and the real delete runs when about eight seconds are over. While it waits, a notice at the foot of the window says what was deleted and offers Undo. Command Z answers through the window's undo history, so typing in a field keeps its own undo.

The kinds that wait are the meeting, the folder, the dictation, the dictionary word, the meeting template, the cleanup prompt, the style template, the app formatting rule, the theme, the chat, the voice sample and the failed recording. A second delete within the seconds joins the first: one notice, one undo, a fresh count. Clearing a whole history, discarding a recording, calendar events, models and keys are not part of this. They say that they are final.

The wait is held in memory only. The library, the settings and the files stay as they are until the seconds are over. A crash brings the item back, because nothing was written. Undo has nothing to rebuild. No list of deleted things is kept, and iCloud hears of nothing early.

The pages leave the item out while it waits. The lists, the counts, the search results and the settings rows hide it. The reads that decide something still see it: the calendar and a person's timeline leave a waiting meeting out of what they show, but a meeting made again during the wait gives no second meeting. A meeting that records or is processing is never deleted, and the delete asks again at the end of the wait.

Undo takes back everything that has not run yet and puts the selection and the place back where the person stood. The seconds do not run while the pointer or VoiceOver rests on the notice, and the clock stands still while the Mac sleeps, so no delete runs out unseen. When the app quits, the waiting deletes run first. Another writer, such as the command line or iCloud, may remove a waiting item, and then no Undo is offered for it. A delete that failed is in the library still and shows again.

## 2. HOW IT WORKS

`PendingDeletes` holds the batch of waiting deletes. `add` joins a second delete of the same kind into the running batch and restarts the seconds. `undo()` takes back every delete that has not run, and `undo(kind:id:)` takes back the one delete that holds an item. `commit()` runs the waiting deletes one at a time, when the seconds are over and before the app quits. The timer uses a suspending clock, and `hold` stops the seconds while the pointer or VoiceOver is on the notice.

`PendingDelete` carries the kind, the stored ids that leave, the count the notice says, the real delete as `commit` and the way back as `restore`.

`PendingDeleteBar` draws the notice: the message from `PendingDeleteCopy.message`, an Undo button, and a hold on the seconds while it is hovered or focused. `pendingDeleteNotice(_:)` floats it over the foot of a window's content, so nothing under it moves.

`TranscriberController` in `controller+pending-delete.swift` asks for each kind: `requestDeleteMeeting`, `requestDeleteFolder`, `requestDeleteDictation`, `requestRemoveCustomWords`, `requestDeleteMeetingTemplate`, `requestDeleteCleanupPrompt`, `requestRemoveDictationFormattingTemplate`, `requestRemoveDictationFormattingApp`, `requestDeleteChat`, `requestDeleteVoiceSample` and `requestDiscardFailedDictation`. Each keeps the real delete where it was and hands over a restore that puts the place back. `hidePendingDeletes` takes what waits out of the rows a read just published, and `forgetVanishedPendingDeletes` lets go of what another writer already removed.

`registerUndo` answers Command Z through the window's undo manager under the action name Delete.

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/pending-delete.swift` | Shared | line 35: PendingDeletes holds the waiting deletes, the seconds and the undo |
| `native/sources/native-app/pending-delete.swift` | Shared | line 14: PendingDeleteKind names every kind that waits |
| `native/sources/native-app/pending-delete.swift` | Handler | line 185: PendingDeleteBar draws the notice with its Undo button |
| `native/sources/native-app/pending-delete-copy.swift` | Shared | PendingDeleteCopy message names what was deleted and how many |
| `native/sources/native-app/controller+pending-delete.swift` | Handler | line 36: requestDeleteMeeting asks for a meeting and keeps its place for the undo |
| `native/sources/native-app/controller+pending-delete.swift` | Handler | line 180: makePendingDeletes wires the batch to the window's undo manager |
| `native/sources/native-app/appearance-view.swift` | Handler | line 192: pendingDeletes.add lets a theme delete wait the same seconds |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/pending-delete-tests.swift` | Automated test | Checks every kind, the join of two deletes, the undo, the quit, the crash and the end of the wait |

---

## 4. SOURCE METADATA

- Group: App shell
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `app-shell/undo-after-delete.md`
- Origin: fork-added (undo-after-delete)

Related references:
- [do-not-share.md](../meetings-library/do-not-share.md) - The mark stays after a delete and its undo
- [shared-dialog.md](shared-dialog.md) - The questions that ask before a final delete
