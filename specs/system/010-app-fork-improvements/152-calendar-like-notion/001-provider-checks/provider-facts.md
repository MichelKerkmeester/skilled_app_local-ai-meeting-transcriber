---
title: "Provider facts: Calendar"
description: "What the published documents of Google Calendar, Microsoft Graph and EventKit say about each calendar function."
trigger_phrases:
  - "calendar provider facts"
importance_tier: "important"
contextType: "implementation"
---

# Provider facts: Calendar

All pages were read on 29 December 2026. Nothing was sent to a provider and no account was used. Code was read at `4b155fec1`, under `app/native/sources/native-app/`.

**Status.** Yes: a first party page says so. No: a page says it cannot be done. Not documented: no page read here settles it, so the row stays open and its safe behaviour applies until an owner trial (O1 to O12 at the end). Page codes such as G3 are listed under Pages.

## 1. Where the code and the documents disagree

| # | The documents say | The code does | Phase |
|---|---|---|---|
| D1 | Google's calendar list accepts only `calendar.readonly`, `calendar`, `calendar.calendarlist` or `calendar.calendarlist.readonly` (G1). | Sign-in asks only for `calendar.events.readonly` and `calendar.events` (`google-calendar-auth-manager.swift:42`, `:43`, `:49`) and then reads the list (`google-calendar-client.swift:461`, `controller.swift:19147`, `:19235`, `:19378`). By the page the read is refused. Repaired on 30 December 2026: both sign-ins also ask for `calendar.calendarlist.readonly`, approved by the owner. Owner trial O1. | 005, 008 |
| D2 | Deleting a meeting on the organizer's Outlook calendar sends a cancellation to the attendees (M3). | The popover deletes with `notify` false (`calendar-event-editing.swift:502`), which sends `DELETE` (`microsoft-calendar-client.swift:174`). The question only asks whether to delete. Guests get mail. | 008, 010 |
| D3 | Removing the online meeting part of an Outlook body turns the online meeting off. Keep it when the body is changed (M2). | Reads the body as plain text (`microsoft-calendar-client.swift:237`) and writes that text back when notes changed (`:155`). Formatting and the meeting part are lost. | 008 |
| D4 | An update of `location` replaces all locations of an Outlook event (M2). | Every update sends `location` (`microsoft-calendar-client.swift:496`), also when it did not change. | 008 |
| D5 | Google `sendUpdates=none` carries a warning: events may not sync to other calendars or may be lost for some users (G2). | Every Google edit sends `none` (`google-calendar-client.swift:757`, `:853`). | 008, 010 |
| D6 | A Google patch replaces whole arrays. `attendeesOmitted` can change only the own answer (G3, G4). | An answer sends the guest list rebuilt from what was read (`google-calendar-client.swift:782`). Fields not read, such as a guest's comment, are dropped, and a hidden guest list is incomplete. | 008 |
| D7 | A calendar names the conference types it allows. A new conference is made later and may still be `pending` in the answer (G5, G6). | Offers Google Meet for every Google calendar (`calendar-event-editing.swift:563`) and reads the answer once (`google-calendar-client.swift:736`). | 008, 009 |
| D8 | A create can carry an id so that a retry makes no copy: `id` on Google, `transactionId` on Microsoft (G4, M4). | Neither is sent (`google-calendar-client.swift:728`, `microsoft-calendar-client.swift:119`). Try again after a lost answer can make a second event and mail twice. | 008, 010 |
| D9 | For a repeating Google event the time zone says where the series repeats (G4). | Every timed write sends the Mac's zone (`calendar-client.swift:291`). Harmless for one occurrence, wrong for a change to the whole series. | 008 |
| D10 | EventKit reports all day events and can save events (A1, A3). | All day events are dropped (`calendar-monitor.swift:306`, `calendar-range-query.swift:26`) and no Mac event is ever marked as changeable (`calendar-monitor.swift:304` sets no `canModify`). Branch `layout-callogic` already reads all day events for the page's range. It does not set `canModify`, and it settles none of D1 to D9. | 004, 008 |
| D11 | A Google guest may change an event when `guestsCanModify` is on (G4). | Only the organizer can change one (`google-calendar-client.swift:701`). Stricter than needed, so no harm. Kept. | none |

## 2. Facts per function

Each row: status, page, then what it means for the later phases.

### Create, move, resize, delete
- **Google: yes** (G2, G3, G7). Scope `calendar.events` is enough. Matches `google-calendar-client.swift:728` to `:769`.
- **Microsoft: yes** (M1 to M4). `Calendars.ReadWrite`. Matches `microsoft-calendar-client.swift:119` to `:176`. A moved occurrence may not cross the day of the one before or after it, else error `ErrorOccurrenceCrossingBoundary` (M2): 006 and 010 show that reason and put the block back.
- **Mac: yes** with full access (A1, A2). Apple asks that nothing is changed without a clear instruction, which the gate of 010 gives. Not written yet.

### All day and several days
- **Google: yes** (G4). **Microsoft: yes**, start and end at midnight in one zone (M5). **Mac: yes** (A3). Only the Mac reading must change (D10).

### Guests
- **Google: yes** (G2). **Microsoft: yes** (M4, M5).
- **Mac: no.** Guests are read only and EventKit cannot add one (A4, A5). The guest field is hidden.

### Save without mail (create, change, delete)
- **Google: yes** with `sendUpdates=none` (G2, G3, G7). The default is `externalOnly`, so a write that names nothing can mail guests outside Google. The older flag says some mail may still go out. The create page warns as in D5. So the card says that guests outside Google may not get the change.
- **Microsoft create with guests: no.** Invitations always go and this cannot be configured (M4).
- **Microsoft delete by the organizer with guests: no.** `DELETE` sends a cancellation (M3), as does `cancel` (M6).
- **Microsoft change with guests: no** for a change of guests or of a series: updates are mailed, and only to the changed guests when the update holds only `attendees` (M2). **Not documented** for a change of one's own fields such as reminder or showing as free. Safe: the card says mail may go out (O2).
- **Mac: not documented.** No save or remove takes a mail choice (A2, A6, A7) and the account's server may mail. Safe: for a Mac event with guests the card says mail may go out, with no quiet button (O3).

### Answer an invitation, with or without mail
- **Google: yes** (G3, G4). The answer is a patch of the own attendee entry, with `sendUpdates` choosing the mail. The code sends `all` (`google-calendar-client.swift:791`).
- **Microsoft: yes**, `sendResponse` true or false (M7). The code sends true (`microsoft-calendar-client.swift:199`).
- **Mac: no.** EventKit cannot change a participant (A5). No answer buttons.

### Meeting link
- **Google: yes**, Meet through `createRequest` with `conferenceDataVersion` 1, filled in later (G5). Only where the calendar allows the type (G6).
- **Microsoft: yes**, Teams or Skype where the calendar lists it (M8). Once on, it cannot be turned off or changed (M5): the switch is shown as fixed on an existing event.
- **Mac: no.** Apple offers only an extension for an app's own conference service (A8). No switch.

### Repeating: this event
- **Google: yes**, change the instance (G8). **Microsoft: yes**, by the occurrence id (M6, M9). **Mac: yes**, span `thisEvent` (A9).

### Repeating: this and following
- **Google: not documented.** The guide names it only to warn against changing instances one by one, and gives no single call (G8). Safe: off until O4. 008 may build the two writes (end the old series with `UNTIL`, create a new one) from documented parts behind the capability flag.
- **Microsoft: not documented.** No single call found (M2, M5). A range end date and a new series are documented parts (M10). Safe: off until O5.
- **Mac: yes**, span `futureEvents` (A2, A10).

### Repeating: all events
- **Google: yes**, change the series event (G8), mind D9. **Microsoft: yes**, change the series master. If occurrences were changed by themselves, one mail goes per changed one as well as for the master (M2): the card says so.
- **Mac: yes**, the first occurrence with `futureEvents`: looking an event up by id gives the first occurrence (A10, A11). Only one repeat rule per event, and a rule cannot be edited, only replaced (A12, A13).

### Busy, private, reminders
- **Busy or free.** Google yes, `transparency` (G4). Microsoft yes, `showAs` also tentative, away and working elsewhere (M5). Mac yes, unless the calendar says it is not supported (A14).
- **Private.** Google yes, `visibility` (G4). Making one occurrence more private changes the whole series (G9): the card says so. Microsoft yes, `sensitivity` (M5). Mac **not documented**: no such property (A15). Hidden.
- **Reminders.** Google yes, at most 5 (G4). Microsoft: **one**, `isReminderOn` and one `reminderMinutesBeforeStart` (M5). Mac yes, a list of alarms (A16).

### Choose a calendar, move to another calendar
- **Choose.** Google yes (G2), subject to D1. Microsoft yes (M4). Mac yes (A17).
- **Move, Google: yes**, default events only, not focus time, out of office or birthday. Its mail default is `externalOnly`, so it goes through the mail card (G10).
- **Move, Microsoft: not documented.** The event resource lists no move (M5). Safe: the calendar field is fixed on an existing event. No copy and delete.
- **Move, Mac: yes**, set the event's calendar. Its id then most likely changes (A17, A18). Limits between account sources are not documented (O6).

### Restore a deleted event
- **Google: yes.** A cancelled event on the organizer's calendar keeps its details so that it can be restored (G4). The call is not named. Safe: 008 sets `status` to confirmed with the mail choice, trial O7. Mail on restore is not documented.
- **Microsoft: not documented.** `cancel` moves the event to Deleted Items (M6). No restore is described. Safe: undo makes a new event from the kept copy, with no guests.
- **Mac: not documented** as a restore. Saving an event that was deleted makes it again as a new event (A6). Safe: the same as Microsoft.

### Focus time, out of office, birthday
- **Google: yes** for focus time and out of office, but only on the primary calendar and only for some users. The type cannot change later, and neither can be all day (G11, G12). Which accounts qualify is **not documented**. Safe: Event only, no type switch, until O8.
- **Microsoft: yes** for away (`showAs` `oof`). Focus time: **not documented** as a type (M5).
- **Mac: not documented** (A15). **Birthday:** Google documents it (G12). The page does not offer it, as decided.

### Another person's free time, guest suggestions
- **Google: no** with the present scopes (G13). Suggestions from contacts need a contacts scope (G14).
- **Microsoft:** free time needs its own call, covered by `Calendars.Read` for work accounts and not for personal ones (M11). Suggestions need `People.Read` (M12).
- **Mac:** not documented. All stay out. Suggestions come from People in the app.

## 3. What the page says when a function is missing

| Missing or open | Sentence on the page |
|---|---|
| Google calendar list refused (D1) | Google did not allow reading your calendar list. |
| Guests on a Mac calendar | Guests of a Mac calendar event can only be changed in Calendar. |
| Answer on a Mac calendar | Answer this invitation in Calendar. |
| Meeting link on a Mac calendar | This calendar cannot make a meeting link. |
| Meeting link already on, Outlook | Outlook keeps the meeting link once it is added. |
| Mail on Outlook create, delete or guest change | Outlook always mails your guests. |
| Mail on an own-field change on Outlook, or any Mac change with guests | Your guests may get mail. |
| Google save without mail | Guests outside Google may not get this change. |
| This and following, Google and Outlook until tried | This and following is not available for this calendar yet. |
| Move on Outlook | Outlook cannot move an event to another calendar. |
| Private on a Mac calendar | The control is not shown. |
| Private on one occurrence, Google | This changes every event of the series. |
| Focus time and out of office until tried | The type switch is not shown. |
| Restore on Outlook or Mac | Undo makes a new event without guests. |
| Occurrence moved past its neighbour, Outlook | Outlook does not let one event of a series pass the one before or after it. |

## 4. Invented requests and answers

For tests of 008. Every name, id and address is made up. `…` stands for the calendar id and `BASE` for the provider's version root.

| Call | Request | Answer |
|---|---|---|
| Google create | `POST /calendars/…/events?conferenceDataVersion=1&sendUpdates=all` `{"id":"a1b2c3d4e5","summary":"Sample review","start":{"dateTime":"2027-01-11T10:00:00Z","timeZone":"UTC"},"end":{"dateTime":"2027-01-11T10:30:00Z","timeZone":"UTC"},"attendees":[{"email":"guest@example.com"}]}` | `200 {"id":"a1b2c3d4e5","status":"confirmed","conferenceData":{"createRequest":{"status":{"statusCode":"pending"}}}}` |
| Google change | `PATCH /calendars/…/events/a1b2c3d4e5?sendUpdates=none` `{"start":{"dateTime":"2027-01-11T11:00:00Z"},"end":{"dateTime":"2027-01-11T11:30:00Z"}}` | `200` with the event |
| Google delete | `DELETE /calendars/…/events/a1b2c3d4e5?sendUpdates=all` | `204`, empty |
| Google answer | `PATCH …/a1b2c3d4e5?sendUpdates=none` `{"attendeesOmitted":true,"attendees":[{"email":"me@example.com","responseStatus":"accepted"}]}` | `200` with the event |
| Google move | `POST …/events/a1b2c3d4e5/move?destination=other@example.com&sendUpdates=all` | `200` with the event |
| Google restore | `PATCH …/a1b2c3d4e5?sendUpdates=none` `{"status":"confirmed"}` (not documented as a call) | `200` with the event |
| Google end a series | `PATCH …/series1?sendUpdates=all` `{"recurrence":["RRULE:FREQ=WEEKLY;UNTIL=20270110T235959Z"]}` then a create | `200` |
| Microsoft create | `POST /me/calendars/…/events` `{"subject":"Sample review","transactionId":"00000000-0000-0000-0000-000000000001","start":{"dateTime":"2027-01-11T10:00:00","timeZone":"UTC"},"end":{"dateTime":"2027-01-11T10:30:00","timeZone":"UTC"},"attendees":[{"emailAddress":{"address":"guest@example.com"},"type":"required"}]}` | `201 {"id":"evt-1","type":"singleInstance"}` |
| Microsoft change | `PATCH /me/events/evt-1` with only the changed fields | `200` with the event |
| Microsoft delete | `DELETE /me/events/evt-1`, or `POST /me/events/evt-1/cancel` `{"comment":""}` | `204`, or `202` |
| Microsoft answer | `POST /me/events/evt-1/accept` `{"sendResponse":false}` | `202`, empty |
| Mac | Fake store: `save(event, span: .thisEvent)`, `save(event, span: .futureEvents)`, `remove(event, span: …)` | returns, or throws with a reason |

## 5. Facts only a real account can show

One step each, with the owner's own account, on an event made for the trial.

1. **O1.** Connect a Google account and see whether its calendars appear in Settings.
2. **O2.** In Outlook, as organizer, change only the reminder of a meeting with a second own address and see whether mail arrives.
3. **O3.** In Calendar on the Mac, move a meeting that has a second own address as guest and see whether mail arrives.
4. **O4.** Google: change "this and following" on a weekly series through the two writes and check both series and the mail.
5. **O5.** The same on Microsoft.
6. **O6.** Move a Mac event to a calendar of another account and see whether it saves.
7. **O7.** Delete a Google meeting with a guest, restore it and see the event and the mail.
8. **O8.** See whether your Google account lets you make a focus time or out of office event.
9. **O9.** Google: save a change with "without mail" to a meeting with a guest outside Google and see whether the guest's calendar follows.
10. **O10.** Outlook: change the notes of a Teams meeting and see whether the join link stays.
11. **O11.** Google: answer a meeting whose guest list is hidden and see that the list is unchanged.
12. **O12.** Make a new Google event with Meet and see how long the link takes to show.

## Pages

Google, all under `https://developers.google.com/`:
- G1 `workspace/calendar/api/v3/reference/calendarList/list`
- G2 `workspace/calendar/api/v3/reference/events/insert`
- G3 `workspace/calendar/api/v3/reference/events/patch`
- G4 `workspace/calendar/api/v3/reference/events`
- G5 `workspace/calendar/api/guides/create-events`
- G6 `workspace/calendar/api/v3/reference/calendarList`
- G7 `workspace/calendar/api/v3/reference/events/delete`
- G8 `workspace/calendar/api/guides/recurringevents`
- G9 `workspace/calendar/api/concepts/sharing`
- G10 `workspace/calendar/api/v3/reference/events/move`
- G11 `workspace/calendar/api/guides/calendar-status`
- G12 `workspace/calendar/api/guides/event-types`
- G13 `workspace/calendar/api/v3/reference/freebusy/query`
- G14 `people/api/rest/v1/people/searchContacts`

Microsoft, all under `https://learn.microsoft.com/en-us/graph/`, API pages with `?view=graph-rest-1.0`:
- M1 `api/event-get` · M2 `api/event-update` · M3 `api/event-delete` · M4 `api/user-post-events` · M5 `api/resources/event` · M6 `api/event-cancel`
- M7 `api/event-accept` · M8 `api/resources/calendar` · M9 `api/event-list-instances` · M10 `api/resources/recurrencerange` · M11 `api/calendar-getschedule` · M12 `api/user-list-people`

Apple, all under `https://developer.apple.com/documentation/eventkit/`:
- A1 `accessing-the-event-store` · A2 `creating-events-and-reminders` · A3 `ekevent/isallday` · A4 `ekcalendaritem/attendees` · A5 `ekparticipant`
- A6 `ekeventstore/save(_:span:commit:)` · A7 `ekeventstore/remove(_:span:)` · A8 `ekvirtualconferenceprovider` · A9 `ekspan/thisevent` · A10 `ekspan/futureevents`
- A11 `ekeventstore/event(withidentifier:)` · A12 `ekcalendaritem/recurrencerules` · A13 `ekrecurrencerule` · A14 `ekevent/availability`
- A15 `ekevent` and `ekcalendaritem` · A16 `ekcalendaritem/alarms` · A17 `ekcalendaritem/calendar` · A18 `ekevent/eventidentifier`
