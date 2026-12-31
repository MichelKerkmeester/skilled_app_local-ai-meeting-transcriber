---
title: "Calendar event writing"
description: "The Calendar page makes, changes, copies, moves and removes events. Without guests a finished edit saves through the commit gate; with guests the person chooses Send invite or Send update, Save without mail, Keep editing or Discard."
trigger_phrases:
  - "calendar new event"
  - "calendar edit event"
  - "calendar delete event"
  - "drag calendar event"
  - "copy calendar event"
version: 1.0.0.0
---

# Calendar event writing

## 1. OVERVIEW

The Calendar page writes to the calendars it reads. Every write passes through the commit gate, the only door to a provider. Without guests, Return in a one-line field, Command-Return, a click outside the form, another event or day, or leaving the page saves one finished edit, and the foot says quietly Saves when you leave. While a write runs the fields are off, for as long as it lasts. With guests nothing saves or sends by itself: the foot button is the yes, and leaving asks with the shared dialog, whose buttons take the full width of the card when they stack. The behaviours of the gate and of Undo stand in their own entry.

A new event starts four ways. The New event button in the head, the key C and the Actions row open the form in the panel for the next half hour of the chosen day. A click or a double click on free time in the grid starts one there at the shortest usual length. A drag over free time draws one of the dragged length. Each of these opens the form as a draft, and nothing is written while the draft stands. An empty new draft goes away without a word. Escape on a draft that holds typed or chosen work asks once with the shared question, Discard this event?, and its Keep editing and Discard; when a first create may already have landed, the question adds the line It may already be in your calendar. Escape on a changed stored event puts its stored values back without a write. A click outside the form, another event or day, or leaving the page saves a changed draft without guests, and asks Send invite or Send update, Save without mail, Keep editing or Discard with guests, without the Save without mail choice where the provider refuses a quiet save. An unchanged event closes silently with or without guests.

The form takes a title, a start and an end or an all-day choice, a repeat, guests, a meeting link where the calendar offers one, a place, a description, the calendar, the folder the recording is filed in, a show-as choice and reminders. The length beside the times is a field of its own: it takes typed words like 45m, 1h, 90, 1:30 or 1h 30m and moves the end when the field is left or Return is pressed, and a text that is not a length goes back to the old length without an error. The fields follow what the chosen calendar can hold. A Mac calendar takes no guests. Google takes at most five reminders and Microsoft one. A calendar that may not be written says what is needed and offers the way there. Return in Guests adds the guest who stands in the field: a row chosen with an arrow key or the pointer wins, and otherwise a full typed address wins over a suggestion never chosen; an address not added yet blocks sending. Return in any other one-line field and Command-Return go through the one save rule. No title keeps the form and puts the caret in the field that needs work; a date or time that cannot be read stays in its field, marked, and says so. Without guests a valid changed draft saves once. With guests the foot shows Cancel beside Send invite for a new event or Send update for a changed one, with Save without mail in the More ways to save menu, and no arrow at all where the provider refuses a quiet save; Send is off until the draft can be written. An error keeps everything the person typed and offers Try again, whose printed key, Command-Return, retries the same proposal with the same mail answer, with guests too; an unchanged draft after a failed write is tried again under the same id, and a changed draft after a lost create becomes an edit of the event found under the old id, so the change is saved and no second event is made.

The zone word beside All day names the zone of the draft, this Mac's zone at first, and wears the quiet trigger face — a caret, a hover edge and the hand — at the same size, so the row does not grow. Its menu offers this Mac's zone, the recent zones the page model remembers in its own store, and then every zone with a search field; the rows are built only when the menu opens, not at every drawing of the form. The form shows and reads its dates and typed times in the zone of the draft, and the length beside the times stays the wall clock length, so a zone choice keeps the clock time on screen and moves the moment; the grid stays in this Mac's zone. A clock time the change to summer time skips does not exist in the chosen zone: the moment lands on the next real time, never back on the old one. A stored event opens with its own clock times and its own zone word, and an event whose zone name this Mac cannot read, such as an Outlook Windows name, shows no word, and a time edit of it is written in UTC, so the moment stays right. An ordinary edit of a title or a time never clears or changes the event's zone, on an all day event, a new event and Undo alike. A choice back to this Mac's zone writes that zone on all three providers, where leaving the zone untouched writes nothing; Undo of a zone change puts the zone and both moments back, and a series keeps its rule in the chosen zone over a daylight saving change.

A new timed draft on a primary Google calendar offers a type row beside the calendar: none, focus time or out of office. The choice writes Google's eventType with its focusTimeProperties or outOfOfficeProperties and shows the event as busy, and only timed events carry a type, so an all day draft offers none. An event of such a type offers no guests and no Meet, and a stored event shows its type.

An existing event changes five ways. Edit event in the panel, in the row menu and in Actions opens the same form filled with the event's own values. A drag on a block moves it, and its lower edge changes its length. Command with an arrow key moves the chosen event by 15 minutes or by a day, and Command Shift with Up or Down changes where it ends. The row menu moves an event to another calendar of the same account, and Outlook moves none. A second drag of an event still waiting takes the place of the first.

A copy starts two ways. The Option key during a drag leaves the event where it was and lands a copy in the new slot. Duplicate event in the panel and in the row menu copies it in place. A copy is a new event and goes to the calendar the form or the default names.

A remove starts from the panel foot, the row menu, Actions or the Delete key. The word follows the guests: Cancel meeting for an event with guests, Delete event for one without. The gate asks first, and Return keeps the event.

Only an event of one's own that its calendar lets be changed can be dragged or changed. An account must also have been allowed to change events. An invitation that was declined stays where it is. An event of someone else offers what is possible: answer or decline.

Editing Google events is not yet proven with a real account. Every write so far was proven with a stand-in client, and a real test event without guests waits for the operator.

## 2. HOW IT WORKS

`CalendarScreenActions` turns the keys and the Actions panel into proposals: `newEvent`, `move`, `lengthen`, `delete` and the chosen event's rows. A move or a resize starts from where an earlier proposal asked the event to go, so a second press continues the first.

`CalendarDragPageReceiver.take` is the one place a finished drag goes. A create becomes the draft the panel fills, so nothing is written before it has been seen. Anything else goes to the gate.

`CalendarScreenDragRule.canDrag` allows a drag only for an event of one's own that its calendar lets be changed, with the account's consent, and never for a declined invitation. `CalendarScreenDragSession` holds the drag in hand. Only its drawing layer follows the pointer. The Option key switches a move to a copy while the drag stands, and Escape puts the block back.

`CalendarScreenModel.saveState(for:)` is the one gathering of the draft's save state, including text still in a field. Every trigger goes through `CalendarScreenSaveRule.decide`, the one pure rule, and `CalendarScreenCommit` remains the only door to a write. A click-away destination waits until that write has landed; a failure keeps the form, its text and the reason.

`CalendarScreenEventForm` draws the form from the draft the panel holds, so the grid draws the block as it is typed. `CalendarScreenFormModel` reads the typed dates and length and drops what the calendar cannot hold. `CalendarFormFields.make` reads the capability table for the chosen calendar. `CalendarScreenGuestModel` keeps the guest list, hides the person's own and the organizer's addresses, and suggests people with an address. The suggestions float under the field in `TranscriberActionPanel`, with arrows, Return and hover, and push nothing down.

`CalendarScreenBlockMenu.sections` builds the row menu of one event: the answer, the move to another calendar, edit, duplicate and remove, each only where the account allows it.

`CalendarScreenCommit.makePlan` refuses a write that has no calendar, no consent, no write access or no right to change the event, and says why. A folder choice alone writes nothing to a provider.

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/calendar-screen-actions.swift` | Handler | line 11: CalendarScreenActions turns keys and Actions rows into proposals |
| `native/sources/native-app/calendar-screen-actions.swift` | Handler | line 53: newEvent opens the form for the next half hour of the chosen day |
| `native/sources/native-app/calendar-screen-drag-proposal.swift` | Shared | line 20: take sends a create to the form and every other proposal to the gate |
| `native/sources/native-app/calendar-screen-drag.swift` | Handler | line 60: CalendarScreenDragRule says who may be dragged and resized |
| `native/sources/native-app/calendar-screen-drag.swift` | Handler | line 86: CalendarScreenDragSession holds the drag in hand and the Option copy |
| `native/sources/native-app/calendar-screen-event-form.swift` | Handler | line 19: CalendarScreenEventForm draws the form from the draft the panel holds |
| `native/sources/native-app/calendar-screen-seams.swift` | Shared | line 455: saveState gathers the draft and its unread field text for the one rule |
| `native/sources/native-app/calendar-screen-save-rule.swift` | Shared | line 91: decide answers every save trigger from the gathered state alone |
| `native/sources/native-app/calendar-screen-guest-field.swift` | Handler | line 10: CalendarScreenGuestField floats suggestions under the guest text |
| `native/sources/native-app/calendar-screen-form-model.swift` | Shared | line 75: CalendarScreenFormModel reads typed dates and builds the repeat and folder choices |
| `native/sources/native-app/calendar-screen-form-model.swift` | Shared | line 17: CalendarFormFields reads what the chosen calendar can hold |
| `native/sources/native-app/calendar-screen-form-model.swift` | Shared | line 420: CalendarScreenGuestModel keeps and suggests the guest list |
| `native/sources/native-app/calendar-screen-commit.swift` | Handler | line 259: CalendarScreenBlockMenu builds the row menu of one event |
| `native/sources/native-app/calendar-commit-gate.swift` | Handler | line 327: submit queues a proposal and refuses what cannot be written |
| `native/sources/native-app/calendar-write-capabilities.swift` | Shared | line 23: CalendarWriteCapabilities names what each provider can do on one calendar |
| `native/sources/native-app/calendar-event-folder.swift` | Shared | line 28: choose keeps the folder of an event, by occurrence or by series |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/calendar-screen-form-tests.swift` | Automated test | Checks the form fields, the guests and the gate proposals of a form |
| `native/tests/transcriber-tests/calendar-screen-save-rule-tests.swift` | Automated test | Walks every state combination and checks the safety rules that must always hold |
| `native/tests/transcriber-tests/calendar-screen-notion-tests.swift` | Automated test | Checks the eight hosted saving behaviours through the real page |
| `native/tests/transcriber-tests/calendar-screen-drag-tests.swift` | Automated test | Checks the drag tracks, the previews and the proposals |
| `native/tests/transcriber-tests/calendar-screen-drag-write-tests.swift` | Automated test | Checks a drag from the page to the write with a stand-in client |
| `native/tests/transcriber-tests/calendar-screen-new-event-walkthrough-tests.swift` | Automated test | Walks a new event from the button to the saved event with a stand-in client |
| `native/tests/transcriber-tests/calendar-screen-reach-drag-tests.swift` | Automated test | Checks the reach of the drag and its keys |
| `native/tests/transcriber-tests/calendar-screen-reach-tests.swift` | Automated test | Checks the keys, the widths and the proposals of the page |

---

## 4. SOURCE METADATA

- Group: Meetings library
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `meetings-library/calendar-event-writing.md`
- Origin: fork-added (calendar-like-notion)

Related references:
- [calendar-day.md](calendar-day.md) - The page these writes stand on
- [calendar-commit-gate.md](calendar-commit-gate.md) - The question before a write and Undo
- [calendar-invitation.md](calendar-invitation.md) - Answering an invitation on this page
