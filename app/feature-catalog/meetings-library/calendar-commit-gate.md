---
title: "Calendar commit gate"
description: "Every calendar write passes one commit gate. Automatic saves without guests write without a mail question; guest changes and series scopes ask only what the choice needs, and Command Z takes the last write back."
trigger_phrases:
  - "calendar question before write"
  - "calendar send mail guests"
  - "calendar undo"
  - "commit gate"
version: 1.0.0.0
---

# Calendar commit gate

## 1. OVERVIEW

The commit gate is the one way from a proposal of the Calendar page to a write. An area calls `submit` with what was asked for and does nothing else. While the gate holds a proposal it stands in the model's pending list, so the grid draws the block where it was asked to go and puts it back when the proposal is dropped.

Without guests a finished form edit needs no mail question and writes once. With guests nothing is saved or sent by itself: Send invite or Send update at the foot is the yes, so the mail question does not come a second time. A click away or leaving asks with the shared dialog: Send invite or Send update, Save without mail, Keep editing (the default; Return and Escape take it) and Discard, with no Save without mail where the provider refuses a quiet save. In a stack every button takes the full width of the card; at a width where all four fit they stand in one row. A repeating event still asks which events are meant before any write: This event, This and following events, or All events, and its main button says Send invite or Send update rather than Continue. A choice that a provider cannot take stands off with its reason under its name. Other changes that concern guests ask whether they get mail, and name them. The choices are Cancel, Save without mail where the provider allows a quiet write, and Send invite, Send update, Send answer or Delete and send mail. A delete with guests says there is no quiet way back. A delete without guests asks one question whose Return keeps the event. No answer is remembered.

The question stands as a card over the whole page, so no line above the grid moves the hours under a pointer that has just let go of a block. A press beside the card does nothing. Escape cancels. Return takes the named choice, never one that is off, and never starts a delete. Up and Down walk the scope rows.

After a write the page says what became of it: Event added, Event saved, Event deleted, Answer saved, with the provider's own note where it has one. The notice offers Undo while the write can be taken back, and folds away after eight seconds. A click-away choice opens only after its write has landed. A refusal says The change was not saved with the reason, keeps the form and its text, and offers Try again where a retry can land once; the key printed on the button, Command-Return, retries the same proposal with the same mail answer, with guests too. An unchanged draft after a failed write is tried again under the same id. A changed draft after a lost create becomes an edit of the event the first try made, found under the old id, so the next proposal writes the difference under a new id and no second event is made; the edit keeps its version check, and a save refused because the event changed says This event changed in your calendar, so nothing was saved.

Undo takes back the last write of this run of the app. Command Z answers while the caret is in no text, because the Edit menu owns the key, and the notice's Undo button does the same. A write that mailed guests is taken back only after a new question, since the undo mails them again. After an undo on Google, the new ETag goes only to older records whose version chain is unbroken, so consecutive undos work and a change made by someone else still stops the older one. A deleted event comes back only where the provider restores it. Google restores the event with its guests. Outlook and the Mac get a new event with a new id, and the page asks before it makes one. An answer that Microsoft never took cannot be undone, and the page says so. An event that came back under a new id keeps its folder.

If the event changed elsewhere while a question stood open, the gate drops the question and says that nothing was saved.

## 2. HOW IT WORKS

`CalendarScreenCommit` holds the question, the failure, the notice and the queue of proposals. `trigger` receives the one save rule's decision and the standing draft; a running write makes every trigger wait, including Escape. `advance` takes the next proposal once nothing is asked or written. `submit` replaces a waiting drag of the same event, so a second drag takes the place of the first. `CalendarEditProposal.mailChoice` suppresses only the second form mail question after Send invite or Send update; the series scope question still stands.

`makePlan` turns a proposal into a plan: the account, the calendar, the fields that changed, whether guests are concerned and whether the guest list changes. A plan that writes nothing and names no folder choice opens the form instead. A folder choice alone files the folder and writes no provider.

`scopeQuestion`, `mailQuestion` and `deleteQuestion` build the cards. `CalendarWriteCapabilities.mailRule` says whether a provider takes the mail choice, always mails, or may mail. Google takes the choice. A Mac calendar may mail. Microsoft always mails on a create, on a delete of the organizer and on a change of guests or of a whole series.

`answer` applies the choice: a scope sets the span and asks on, a mail choice writes with or without mail, a cancel drops the proposal. `eventsChanged` drops an open question whose event changed elsewhere.

`CalendarWriter` performs the change through the provider's backend and records it in `CalendarWriteJournal`, which keeps the last twenty writes of the run, each with the event as it stood and the steps of the way back. `undoNeed` says what the person must hear first: nothing, a reason there is no way back, a question about mail, or a question about making a new event. `undo` runs the steps and leaves a succeeded step out of the record, so a retry goes on where the last try stopped.

`CalendarUndoKey` monitors Command Z at the window, so the Edit menu keeps the key and a text field keeps its own undo.

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/calendar-commit-gate.swift` | Handler | line 72: CalendarScreenCommit holds the question, the queue and the write |
| `native/sources/native-app/calendar-commit-gate.swift` | Handler | line 145: trigger executes the save rule and holds the destination until the write lands |
| `native/sources/native-app/calendar-commit-gate.swift` | Handler | line 327: submit queues a proposal and replaces a waiting drag of the same event |
| `native/sources/native-app/calendar-commit-gate.swift` | Handler | line 934: scopeQuestion asks which events of a series are meant |
| `native/sources/native-app/calendar-commit-gate.swift` | Handler | line 1033: mailQuestion asks whether guests get mail and names them |
| `native/sources/native-app/calendar-commit-gate.swift` | Handler | line 1004: deleteQuestion asks before a remove, with Return keeping the event |
| `native/sources/native-app/calendar-commit-gate.swift` | Handler | line 698: undo answers Command Z and the notice's Undo |
| `native/sources/native-app/calendar-screen-question-card.swift` | Handler | line 9: CalendarScreenQuestionCard draws the question on the shared dialog anatomy |
| `native/sources/native-app/calendar-screen-commit.swift` | Handler | line 65: CalendarScreenQuestionView draws the card, the refusal and the notice over the page |
| `native/sources/native-app/calendar-screen-commit.swift` | Handler | line 211: CalendarUndoKey monitors Command Z at the window |
| `native/sources/native-app/calendar-writer.swift` | Service | line 635: undoNeed says what the person must hear before the last write is taken back |
| `native/sources/native-app/calendar-writer.swift` | Service | line 647: undo runs the steps of the way back |
| `native/sources/native-app/calendar-write-journal.swift` | Shared | line 77: CalendarWriteJournal keeps the last twenty writes with their way back |
| `native/sources/native-app/calendar-write-journal.swift` | Shared | line 103: passVersion hands a new ETag only along an unbroken older chain |
| `native/sources/native-app/calendar-write-journal.swift` | Shared | line 116: CalendarUndoNeed names the four answers to an undo |
| `native/sources/native-app/calendar-write-capabilities.swift` | Shared | line 23: CalendarWriteCapabilities and its mailRule say what each provider does with mail |
| `native/sources/native-app/calendar-screen-seams.swift` | Shared | line 278: CalendarCommitGate is the one way from a proposal to a write |
| `native/sources/native-app/calendar-screen-seams.swift` | Shared | line 234: CalendarEditProposal carries what was asked for, unwritten |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/calendar-screen-commit-tests.swift` | Automated test | Checks the mail questions, the provider limits, the scopes and the undo answers with a stand-in client |
| `native/tests/transcriber-tests/calendar-screen-drag-write-tests.swift` | Automated test | Checks a drag through the gate to the write and back |
| `native/tests/transcriber-tests/calendar-screen-form-tests.swift` | Automated test | Checks the gate proposals a form sends |
| `native/tests/transcriber-tests/calendar-screen-notion-tests.swift` | Automated test | Checks send, leave, failure and destination behaviour through the real page |
| `native/tests/transcriber-tests/calendar-write-tests.swift` | Automated test | Checks the broken and unbroken Google ETag undo chains with a stand-in client |

---

## 4. SOURCE METADATA

- Group: Meetings library
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `meetings-library/calendar-commit-gate.md`
- Origin: fork-added (calendar-like-notion)

Related references:
- [calendar-event-writing.md](calendar-event-writing.md) - The writes that wait at this gate
- [calendar-day.md](calendar-day.md) - The page the gate stands on
- [calendar-invitation.md](calendar-invitation.md) - An answer goes through the same gate
