---
title: "Skilled Transcriber app: Meetings library, calendar writing"
description: "Feature catalog for the meetings library category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "calendar new event"
  - "calendar edit event"
  - "calendar delete event"
  - "drag calendar event"
  - "copy calendar event"
  - "calendar question before write"
  - "calendar send mail guests"
  - "calendar undo"
  - "commit gate"
---

# Skilled Transcriber app: Meetings library, calendar writing

[All features](feature-catalog.md) · [Calendar event writing](#calendar-event-writing) · [Calendar commit gate](#calendar-commit-gate)

---

## Calendar event writing

Use the Calendar page to make, change, copy, move and remove events. The page writes to the calendars it reads, and every write passes through the commit gate, the only door to a provider. The behaviours of the gate and of Undo stand in their own entry.

### How it works

#### Saving a finished edit

- Without guests, Return in a one-line field, Command-Return, a click outside the form, another event or day, or leaving the page saves one finished edit.
- The foot says quietly Saves when you leave.
- While a write runs the fields are off, for as long as it lasts.
- With guests nothing saves or sends by itself. The foot button is the yes.
- Leaving with guests asks with the shared dialog, whose buttons take the full width of the card when they stack.

#### Starting a new event

- A new event starts four ways.
- The New event button in the head, the key C and the Actions row open the form in the panel for the next half hour of the chosen day.
- A click or a double click on free time in the grid starts one there at the shortest usual length.
- A drag over free time draws one of the dragged length.
- Each of these opens the form as a draft, and nothing is written while the draft stands.
- An empty new draft goes away without a word.

#### Leaving a draft

- Escape on a draft that holds typed or chosen work asks once with the shared question, Discard this event?, and its Keep editing and Discard.
- When a first create may already have landed, the question adds the line It may already be in your calendar.
- Escape on a changed stored event puts its stored values back without a write.
- A click outside the form, another event or day, or leaving the page saves a changed draft without guests.
- With guests it asks Send invite or Send update, Save without mail, Keep editing or Discard, without the Save without mail choice where the provider refuses a quiet save.
- An unchanged event closes silently with or without guests.

#### The form fields

- The form takes a title, a start and an end or an all-day choice, a repeat, guests, a meeting link where the calendar offers one, a place, a description, the calendar, the folder the recording is filed in, a show-as choice and reminders.
- The length beside the times is a field of its own. It takes typed words like 45m, 1h, 90, 1:30 or 1h 30m and moves the end when the field is left or Return is pressed.
- A text that is not a length goes back to the old length without an error.
- The fields follow what the chosen calendar can hold.
- Return in Guests adds the guest who stands in the field. A row chosen with an arrow key or the pointer wins, and otherwise a full typed address wins over a suggestion never chosen.
- Return in any other one-line field and Command-Return go through the one save rule.
- No title keeps the form and puts the caret in the field that needs work.
- A date or time that cannot be read stays in its field, marked, and says so.
- Without guests a valid changed draft saves once.
- With guests the foot shows Cancel beside Send invite for a new event or Send update for a changed one, with Save without mail in the More ways to save menu.
- There is no arrow at all where the provider refuses a quiet save.

#### Errors and retries

- An error keeps everything the person typed and offers Try again.
- The printed key on the button, Command-Return, retries the same proposal with the same mail answer, with guests too.
- An unchanged draft after a failed write is tried again under the same id.
- A changed draft after a lost create becomes an edit of the event found under the old id, so the change is saved and no second event is made.

#### The time zone

- The zone word beside All day names the zone of the draft, this Mac's zone at first.
- It wears the quiet trigger face, a caret, a hover edge and the hand, at the same size, so the row does not grow.
- Its menu offers this Mac's zone, the recent zones the page model remembers in its own store and then every zone with a search field.
- The rows are built only when the menu opens, not at every drawing of the form.
- The form shows and reads its dates and typed times in the zone of the draft.
- The length beside the times stays the wall clock length, so a zone choice keeps the clock time on screen and moves the moment.
- The grid stays in this Mac's zone.
- A clock time the change to summer time skips does not exist in the chosen zone. The moment lands on the next real time, never back on the old one.
- A stored event opens with its own clock times and its own zone word.
- An event whose zone name this Mac cannot read, such as an Outlook Windows name, shows no word, and a time edit of it is written in UTC, so the moment stays right.
- An ordinary edit of a title or a time never clears or changes the event's zone, on an all day event, a new event and Undo alike.
- A choice back to this Mac's zone writes that zone on all three providers, where leaving the zone untouched writes nothing.
- Undo of a zone change puts the zone and both moments back, and a series keeps its rule in the chosen zone over a daylight saving change.

#### The event type on Google

- A new timed draft on a primary Google calendar offers a type row beside the calendar: none, focus time or out of office.
- The choice writes Google's eventType with its focusTimeProperties or outOfOfficeProperties and shows the event as busy.
- Only timed events carry a type, so an all day draft offers none.
- An event of such a type offers no guests and no Meet, and a stored event shows its type.

#### Changing an existing event

- An existing event changes five ways.
- Edit event in the panel, in the row menu and in Actions opens the same form filled with the event's own values.
- A drag on a block moves it, and its lower edge changes its length.
- Command with an arrow key moves the chosen event by 15 minutes or by a day, and Command Shift with Up or Down changes where it ends.
- The row menu moves an event to another calendar of the same account, and Outlook moves none.
- A second drag of an event still waiting takes the place of the first.

#### Copying an event

- A copy starts two ways.
- The Option key during a drag leaves the event where it was and lands a copy in the new slot.
- Duplicate event in the panel and in the row menu copies it in place.
- A copy is a new event and goes to the calendar the form or the default names.

#### Removing an event

- A remove starts from the panel foot, the row menu, Actions or the Delete key.
- The word follows the guests: Cancel meeting for an event with guests, Delete event for one without.
- The gate asks first, and Return keeps the event.

#### How the code fits together

- `CalendarScreenActions` turns the keys and the Actions panel into proposals: `newEvent`, `move`, `lengthen`, `delete` and the chosen event's rows.
- A move or a resize starts from where an earlier proposal asked the event to go, so a second press continues the first.
- `CalendarDragPageReceiver.take` is the one place a finished drag goes. A create becomes the draft the panel fills, so nothing is written before it has been seen. Anything else goes to the gate.
- `CalendarScreenDragRule.canDrag` allows a drag only for an event of one's own that its calendar lets be changed, with the account's consent. It never allows a declined invitation.
- `CalendarScreenDragSession` holds the drag in hand. Only its drawing layer follows the pointer.
- The Option key switches a move to a copy while the drag stands, and Escape puts the block back.
- `CalendarScreenModel.saveState(for:)` is the one gathering of the draft's save state, including text still in a field.
- Every trigger goes through `CalendarScreenSaveRule.decide`, the one pure rule, and `CalendarScreenCommit` remains the only door to a write.
- A click-away destination waits until that write has landed. A failure keeps the form, its text and the reason.
- `CalendarScreenEventForm` draws the form from the draft the panel holds, so the grid draws the block as it is typed.
- `CalendarScreenFormModel` reads the typed dates and length and drops what the calendar cannot hold.
- `CalendarFormFields.make` reads the capability table for the chosen calendar.
- `CalendarScreenGuestModel` keeps the guest list and hides the person's own and the organizer's addresses. It suggests people with an address.
- The suggestions float under the field in `TranscriberActionPanel`, with arrows, Return and hover. They push nothing down.
- `CalendarScreenBlockMenu.sections` builds the row menu of one event: the answer, the move to another calendar, edit, duplicate and remove, each only where the account allows it.
- `CalendarScreenCommit.makePlan` refuses a write that has no calendar, no consent, no write access or no right to change the event, and says why.
- A folder choice alone writes nothing to a provider.

### Limits

- A Mac calendar takes no guests. Google takes at most five reminders and Microsoft one.
- A calendar that may not be written says what is needed and offers the way there.
- An address not added yet blocks sending.
- Send is off until the draft can be written.
- Only an event of one's own that its calendar lets be changed can be dragged or changed. An account must also have been allowed to change events.
- An invitation that was declined stays where it is. An event of someone else offers what is possible: answer or decline.
- Editing Google events is not yet proven with a real account. Every write so far was proven with a stand-in client, and a real test event without guests waits for the operator.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/calendar-screen-actions.swift` | Code | line 11: CalendarScreenActions turns keys and Actions rows into proposals |
| `native/sources/native-app/calendar-screen-actions.swift` | Code | line 53: newEvent opens the form for the next half hour of the chosen day |
| `native/sources/native-app/calendar-screen-drag-proposal.swift` | Code | line 20: take sends a create to the form and every other proposal to the gate |
| `native/sources/native-app/calendar-screen-drag.swift` | Code | line 60: CalendarScreenDragRule says who may be dragged and resized |
| `native/sources/native-app/calendar-screen-drag.swift` | Code | line 86: CalendarScreenDragSession holds the drag in hand and the Option copy |
| `native/sources/native-app/calendar-screen-event-form.swift` | Code | line 19: CalendarScreenEventForm draws the form from the draft the panel holds |
| `native/sources/native-app/calendar-screen-seams.swift` | Code | line 455: saveState gathers the draft and its unread field text for the one rule |
| `native/sources/native-app/calendar-screen-save-rule.swift` | Code | line 91: decide answers every save trigger from the gathered state alone |
| `native/sources/native-app/calendar-screen-guest-field.swift` | Code | line 10: CalendarScreenGuestField floats suggestions under the guest text |
| `native/sources/native-app/calendar-screen-form-model.swift` | Code | line 75: CalendarScreenFormModel reads typed dates and builds the repeat and folder choices |
| `native/sources/native-app/calendar-screen-form-model.swift` | Code | line 17: CalendarFormFields reads what the chosen calendar can hold |
| `native/sources/native-app/calendar-screen-form-model.swift` | Code | line 420: CalendarScreenGuestModel keeps and suggests the guest list |
| `native/sources/native-app/calendar-screen-commit.swift` | Code | line 259: CalendarScreenBlockMenu builds the row menu of one event |
| `native/sources/native-app/calendar-commit-gate.swift` | Code | line 327: submit queues a proposal and refuses what cannot be written |
| `native/sources/native-app/calendar-write-capabilities.swift` | Code | line 23: CalendarWriteCapabilities names what each provider can do on one calendar |
| `native/sources/native-app/calendar-event-folder.swift` | Code | line 28: choose keeps the folder of an event, by occurrence or by series |
| `native/tests/transcriber-tests/calendar-screen-form-tests.swift` | Test | Checks the form fields, the guests and the gate proposals of a form |
| `native/tests/transcriber-tests/calendar-screen-save-rule-tests.swift` | Test | Walks every state combination and checks the safety rules that must always hold |
| `native/tests/transcriber-tests/calendar-screen-notion-tests.swift` | Test | Checks the eight hosted saving behaviours through the real page |
| `native/tests/transcriber-tests/calendar-screen-drag-tests.swift` | Test | Checks the drag tracks, the previews and the proposals |
| `native/tests/transcriber-tests/calendar-screen-drag-write-tests.swift` | Test | Checks a drag from the page to the write with a stand-in client |
| `native/tests/transcriber-tests/calendar-screen-new-event-walkthrough-tests.swift` | Test | Walks a new event from the button to the saved event with a stand-in client |
| `native/tests/transcriber-tests/calendar-screen-reach-drag-tests.swift` | Test | Checks the reach of the drag and its keys |
| `native/tests/transcriber-tests/calendar-screen-reach-tests.swift` | Test | Checks the keys, the widths and the proposals of the page |

Origin: fork-added (calendar-like-notion)

### Related

- [Calendar day](features--meetings-library-calendar-page.md#calendar-day) - The page these writes stand on
- [Calendar commit gate](#calendar-commit-gate) - The question before a write and Undo
- [Calendar invitation answer](features--meetings-library-calendar-page.md#calendar-invitation-answer) - Answering an invitation on this page

---

## Calendar commit gate

Every calendar write passes one commit gate. Guest changes and series scopes ask only what the choice needs. Command Z takes the last write back.

### How it works

#### What the gate does

- The commit gate is the one way from a proposal of the Calendar page to a write.
- An area calls `submit` with what was asked for and does nothing else.
- While the gate holds a proposal it stands in the model's pending list, so the grid draws the block where it was asked to go and puts it back when the proposal is dropped.

#### Asking about mail and scope

- Without guests a finished form edit saves automatically, needs no mail question and writes once.
- With guests nothing is saved or sent by itself. Send invite or Send update at the foot is the yes, so the mail question does not come a second time.
- A click away or leaving asks with the shared dialog: Send invite or Send update, Save without mail, Keep editing and Discard.
- Keep editing is the default, and Return and Escape take it.
- There is no Save without mail where the provider refuses a quiet save.
- In a stack every button takes the full width of the card. At a width where all four fit they stand in one row.
- A repeating event still asks which events are meant before any write: This event, This and following events, or All events.
- Its main button says Send invite or Send update rather than Continue.
- A choice that a provider cannot take stands off with its reason under its name.
- Other changes that concern guests ask whether they get mail, and name them.
- The choices are Cancel, Save without mail where the provider allows a quiet write, Send invite, Send update, Send answer or Delete and send mail.
- A delete with guests says there is no quiet way back.
- A delete without guests asks one question whose Return keeps the event.

#### The question card

- The question stands as a card over the whole page, so no line above the grid moves the hours under a pointer that has just let go of a block.
- A press beside the card does nothing. Escape cancels.
- Return takes the named choice, never one that is off, and never starts a delete.
- Up and Down walk the scope rows.

#### After a write

- After a write the page says what became of it: Event added, Event saved, Event deleted, Answer saved, with the provider's own note where it has one.
- The notice offers Undo while the write can be taken back, and folds away after eight seconds.
- A click-away choice opens only after its write has landed.
- A refusal says The change was not saved with the reason, keeps the form and its text and offers Try again where a retry can land once.
- The key printed on the button, Command-Return, retries the same proposal with the same mail answer, with guests too.
- An unchanged draft after a failed write is tried again under the same id.
- A changed draft after a lost create becomes an edit of the event the first try made, found under the old id, so the next proposal writes the difference under a new id and no second event is made.
- The edit keeps its version check, and a save refused because the event changed says This event changed in your calendar, so nothing was saved.

#### Undo

- Undo takes back the last write of this run of the app.
- Command Z answers while the caret is in no text, because the Edit menu owns the key, and the notice's Undo button does the same.
- A write that mailed guests is taken back only after a new question, since the undo mails them again.
- After an undo on Google, the new ETag goes only to older records whose version chain is unbroken, so consecutive undos work and a change made by someone else still stops the older one.
- A deleted event comes back only where the provider restores it. Google restores the event with its guests.
- Outlook and the Mac get a new event with a new id, and the page asks before it makes one.
- An event that came back under a new id keeps its folder.

#### How the code fits together

- `CalendarScreenCommit` holds the question, the failure, the notice and the queue of proposals.
- `trigger` receives the one save rule's decision and the standing draft. A running write makes every trigger wait, including Escape.
- `advance` takes the next proposal once nothing is asked or written.
- `submit` replaces a waiting drag of the same event, so a second drag takes the place of the first.
- `CalendarEditProposal.mailChoice` suppresses only the second form mail question after Send invite or Send update. The series scope question still stands.
- `makePlan` turns a proposal into a plan: the account, the calendar, the fields that changed, whether guests are concerned and whether the guest list changes.
- A plan that writes nothing and names no folder choice opens the form instead.
- A folder choice alone files the folder and writes no provider.
- `scopeQuestion`, `mailQuestion` and `deleteQuestion` build the cards.
- `CalendarWriteCapabilities.mailRule` says whether a provider takes the mail choice, always mails, or may mail.
- Google takes the choice. A Mac calendar may mail. Microsoft always mails on a create, on a delete of the organizer and on a change of guests or of a whole series.
- `answer` applies the choice: a scope sets the span and asks on, a mail choice writes with or without mail, a cancel drops the proposal.
- `eventsChanged` drops an open question whose event changed elsewhere.
- `CalendarWriter` performs the change through the provider's backend and records it in `CalendarWriteJournal`, which keeps the last twenty writes of the run, each with the event as it stood and the steps of the way back.
- `CalendarWriter.undoNeed` says what the person must hear first: nothing, a reason there is no way back, a question about mail, or a question about making a new event.
- `undo` runs the steps and leaves a succeeded step out of the record, so a retry goes on where the last try stopped.
- `CalendarUndoKey` monitors Command Z at the window, so the Edit menu keeps the key and a text field keeps its own undo.

### Limits

- No answer is remembered.
- If the event changed elsewhere while a question stood open, the gate drops the question and says that nothing was saved.
- An answer that Microsoft never took cannot be undone, and the page says so.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/calendar-commit-gate.swift` | Code | line 72: CalendarScreenCommit holds the question, the queue and the write |
| `native/sources/native-app/calendar-commit-gate.swift` | Code | line 145: trigger executes the save rule and holds the destination until the write lands |
| `native/sources/native-app/calendar-commit-gate.swift` | Code | line 327: submit queues a proposal and replaces a waiting drag of the same event |
| `native/sources/native-app/calendar-commit-gate.swift` | Code | line 934: scopeQuestion asks which events of a series are meant |
| `native/sources/native-app/calendar-commit-gate.swift` | Code | line 1033: mailQuestion asks whether guests get mail and names them |
| `native/sources/native-app/calendar-commit-gate.swift` | Code | line 1004: deleteQuestion asks before a remove, with Return keeping the event |
| `native/sources/native-app/calendar-commit-gate.swift` | Code | line 698: undo answers Command Z and the notice's Undo |
| `native/sources/native-app/calendar-screen-question-card.swift` | Code | line 9: CalendarScreenQuestionCard draws the question on the shared dialog anatomy |
| `native/sources/native-app/calendar-screen-commit.swift` | Code | line 65: CalendarScreenQuestionView draws the card, the refusal and the notice over the page |
| `native/sources/native-app/calendar-screen-commit.swift` | Code | line 211: CalendarUndoKey monitors Command Z at the window |
| `native/sources/native-app/calendar-writer.swift` | Code | line 635: undoNeed says what the person must hear before the last write is taken back |
| `native/sources/native-app/calendar-writer.swift` | Code | line 647: undo runs the steps of the way back |
| `native/sources/native-app/calendar-write-journal.swift` | Code | line 77: CalendarWriteJournal keeps the last twenty writes with their way back |
| `native/sources/native-app/calendar-write-journal.swift` | Code | line 103: passVersion hands a new ETag only along an unbroken older chain |
| `native/sources/native-app/calendar-write-journal.swift` | Code | line 116: CalendarUndoNeed names the four answers to an undo |
| `native/sources/native-app/calendar-write-capabilities.swift` | Code | line 23: CalendarWriteCapabilities and its mailRule say what each provider does with mail |
| `native/sources/native-app/calendar-screen-seams.swift` | Code | line 278: CalendarCommitGate is the one way from a proposal to a write |
| `native/sources/native-app/calendar-screen-seams.swift` | Code | line 234: CalendarEditProposal carries what was asked for, unwritten |
| `native/tests/transcriber-tests/calendar-screen-commit-tests.swift` | Test | Checks the mail questions, the provider limits, the scopes and the undo answers with a stand-in client |
| `native/tests/transcriber-tests/calendar-screen-drag-write-tests.swift` | Test | Checks a drag through the gate to the write and back |
| `native/tests/transcriber-tests/calendar-screen-form-tests.swift` | Test | Checks the gate proposals a form sends |
| `native/tests/transcriber-tests/calendar-screen-notion-tests.swift` | Test | Checks send, leave, failure and destination behaviour through the real page |
| `native/tests/transcriber-tests/calendar-write-tests.swift` | Test | Checks the broken and unbroken Google ETag undo chains with a stand-in client |

Origin: fork-added (calendar-like-notion)

### Related

- [Calendar event writing](#calendar-event-writing) - The writes that wait at this gate
- [Calendar day](features--meetings-library-calendar-page.md#calendar-day) - The page the gate stands on
- [Calendar invitation answer](features--meetings-library-calendar-page.md#calendar-invitation-answer) - An answer goes through the same gate
