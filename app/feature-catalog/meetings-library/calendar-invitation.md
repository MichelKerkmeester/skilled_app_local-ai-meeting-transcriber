---
title: "Calendar invitation answer"
description: "An invitation on the Calendar page is answered Yes, Maybe or No in the right panel or the row menu, through the same gate that asks whether the organizer gets mail."
trigger_phrases:
  - "answer invitation"
  - "calendar yes maybe no"
  - "rsvp calendar"
  - "decline meeting"
version: 1.0.0.0
---

# Calendar invitation answer

## 1. OVERVIEW

An event that someone else organized and that waits for an answer shows as an invitation on the Calendar page. Its block carries the pending strength of its calendar's colour, and the panel names who invited and that the person has not answered.

The answer stands two places. The panel shows an answer card at the top of a coming invitation, with the question Going and the buttons Yes, Maybe and No. The current answer stands filled, and a press on another submits it. The row menu of the event offers the same three answers under Going, with a checkmark on the current one, for an event that has not ended.

The answer goes through the commit gate like every other write. The gate asks whether the organizer gets mail: Send answer, Answer without mail where the provider allows a quiet answer, or Cancel. A repeating event asks first which events are meant, This event or All events. No answer is remembered, so every answer is asked again.

After the answer the page says Answer saved. A declined event stays on the page with its block struck through and the panel says You declined. The block stays struck through. A Mac calendar takes no answer, because it cannot change a participant. An account that may not change events shows the invitation read only.

Undo takes an answer back to the answer before it, and asks about mail again where the first answer mailed the organizer. An answer that Microsoft never took cannot be undone, and the page says so.

## 2. HOW IT WORKS

`CalendarScreenPanelModel.allow` sets `canAnswer` for a consented account whose event carries the person's own response, and `viewOnly` where the account may not change events. `CalendarPanelDetail.answerSentence` names the organizer and the open answer, or the decline.

`CalendarScreenPanelView.answerCard` draws the card and its three buttons. A press on the current answer does nothing. Any other submits a proposal of kind answer with the chosen response.

`CalendarScreenBlockMenu.sections` offers the same three answers in the row menu, each as a proposal of kind answer, with a checkmark on the current one.

`CalendarScreenCommit` treats an answer as a write that always concerns guests. `scopeQuestion` offers This event and All events for a repeating event. `mailQuestion` offers Send answer and Answer without mail. The writer records the previous answer in the journal, so `undo` can put it back, and names the case where Microsoft took no answer and there is nothing to undo.

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/calendar-screen-panel-view.swift` | Handler | line 13: CalendarScreenPanelView draws the answer card and its three buttons |
| `native/sources/native-app/calendar-screen-panel-model.swift` | Shared | line 137: CalendarScreenPanelModel sets canAnswer and the answer sentence |
| `native/sources/native-app/calendar-screen-commit.swift` | Handler | line 259: CalendarScreenBlockMenu offers the answers in the row menu |
| `native/sources/native-app/calendar-commit-gate.swift` | Handler | line 1033: mailQuestion asks whether the organizer gets mail |
| `native/sources/native-app/calendar-writer.swift` | Service | line 647: undo puts the previous answer back |
| `native/sources/native-app/calendar-write-capabilities.swift` | Shared | line 23: CalendarWriteCapabilities takesAnswers says which providers answer |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/calendar-screen-commit-tests.swift` | Automated test | Checks the answer questions and the undo of an answer with a stand-in client |
| `native/tests/transcriber-tests/calendar-screen-panel-tests.swift` | Automated test | Checks the answer card states of the panel |
| `native/tests/transcriber-tests/calendar-screen-reach-tests.swift` | Automated test | Checks the answer proposals the keys and rows send |

---

## 4. SOURCE METADATA

- Group: Meetings library
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `meetings-library/calendar-invitation.md`
- Origin: fork-added (calendar-like-notion)

Related references:
- [calendar-commit-gate.md](calendar-commit-gate.md) - The gate an answer goes through
- [calendar-day.md](calendar-day.md) - The page the invitation stands on
- [calendar-event-writing.md](calendar-event-writing.md) - The other writes of the same page
