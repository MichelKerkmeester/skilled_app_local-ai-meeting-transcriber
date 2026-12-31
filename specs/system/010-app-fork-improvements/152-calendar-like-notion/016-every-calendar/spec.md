---
title: "Feature Specification: Every calendar"
description: "The column lists every calendar, a page switch shows events without a meeting, and such an event looks like what it is."
trigger_phrases:
  - "every calendar spec"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Every calendar

<!-- SPECKIT_LEVEL: 1 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 1 |
| **Priority** | P1, operator request of 30 December 2026 |
| **Status** | Complete |
| **Created** | 2026-12-30 |
| **Branch** | `layout-allcal` |
| **Parent** | `152-calendar-like-notion` |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### The operator's words
> "Can we add full calendar support? Also seeing your own apple calendar or other calendars? Even when no live meeting is attached, toggleable? So non live meeting attached hidden by default type thing?"

### Problem Statement
The Calendar page lists only the calendars that are on in Settings, Meetings, and `calendar_meeting_links_only` (on by default) takes every timed event without a meeting link away from the page as well. A person cannot see a calendar they turned off in Settings, nor an event without a meeting, anywhere on the page.

### Purpose
Every calendar the Mac and the connected accounts hold can be listed and shown on this page, under the page's own stored choices, while reminders, automatic recording, join prompts, the week strip, notifications and Settings keep reading the Settings choice alone. One page switch, off by default, also shows timed events without a meeting, and such an event looks like what it is: no Join button, no Add to meetings as the main action, no meeting counts.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: nothing was timed for this spec. The present behaviour was read in the code at the worktree HEAD on 2026-12-30: `CalendarScreenColumnModel.groups` filters `disabledIDs` out of the list, and `calendarPageEvents` merges the page range with `linksOnly: appState.config.calendarMeetingLinksOnly`.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- The column lists every calendar of the Mac and of the connected accounts, grouped by account as now. One that is off in Settings stands hidden with the same eye and can be shown on this page.
- Two stored page lists: hidden on the page (the present eye list) and shown on the page although off in Settings. A calendar on in Settings stays shown, one off stays hidden, until the person says otherwise, so nobody's page changes by the update.
- The page reads a calendar only while it is shown on the page; nothing of a hidden calendar is read or kept.
- One switch on the page, off by default: the last row under the calendar list in the column with the shared switch part, its row saying "Other events" on one line while its help and spoken name say "Events without a meeting", and the same row in the Actions menu as "Show events without a meeting", with no key. The page keeps its own stored choice and no longer follows `calendar_meeting_links_only`; a person who turned that setting off before starts with the switch on.
- What always shows, also with the switch off: recorded meetings, events with a link, events already added to meetings, and an event made or changed in this app, remembered by stable id in a small local list that forgets entries older than 90 days, in the store as well as in memory. All day events keep today's behaviour for calendars on in Settings, and an all day event of a calendar only shown on this page shows as well.
- With the switch off and the shown range holding hidden ones, the row says how many, quietly ("3 events hidden"); with none it says nothing.
- An event without a meeting: no Join button, no Add to meetings as the main action (it stays in the event's menu), no transcribe prompt, no "to come" count as a meeting in the week facts, no next meeting in the idle panel, also beyond the shown range. Its block and its month line keep its calendar's colour a step quieter than a meeting's, with present tokens, and its panel names its calendar with colour and name as every other event does. Birthdays and subscribed calendars stay read only and say so.
- Without calendar access the group "On this Mac" says it with the present words and the present button. A calendar that cannot be read names itself once.
- Search finds only what is shown. Copies of one event in two calendars show once, and the copy of a calendar on in Settings wins, so its reminder and link stay.
- A month with 10 calendars and 600 events draws within the present budgets; no read on the main thread.

### Out of Scope
- The Google, Microsoft and write code, which stay as they are.
- The event form, the commit gate and the drop of a draft (`calendar-screen-event-form`, `calendar-commit-gate`, `calendar-screen-guest-field`), which another lane changes.
- Any change to what reminders, automatic recording, join prompts, the week strip, notifications or Settings read.
- Any new permission, scope or sign-in. Any test against a real account, calendar or the real EventKit store.

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/native/sources/native-app/calendar-screen-visibility.swift` | New | The page's calendar and event visibility rules and the kept-events store |
| `app/native/sources/native-app/calendar-screen-seams.swift` | Modify | The model's shown list, switch, kept ids and page-hidden set; the data's hidden count |
| `app/native/sources/native-app/calendar-screen-column-model.swift` | Modify | Every calendar listed, hidden by the page rule, off-in-Settings mark |
| `app/native/sources/native-app/calendar-screen-column-view.swift` | Modify | The eye shows a Settings-off calendar here, the switch row, the no-access group |
| `app/native/sources/native-app/calendar-screen-column-copy.swift` | Modify | The new words |
| `app/native/sources/native-app/calendar-range-query.swift` | Modify | The merge's always-shown keys, hidden count and Settings-on copy preference |
| `app/native/sources/native-app/controller.swift` | Modify | `calendarPageEvents` takes the page's choices; a saved event is remembered |
| `app/native/sources/native-app/calendar-screen.swift` | Modify | The load passes the page choices; the Actions menu row |
| `app/native/sources/native-app/calendar-page-model.swift` | Modify | `CalendarPageInputs` carries the plain-event keys |
| `app/native/sources/native-app/calendar-page-view.swift` | Modify | The render input carries the plain-event keys and the hidden count |
| `app/native/sources/native-app/calendar-screen-grid-model.swift` | Modify | A plain event block is marked |
| `app/native/sources/native-app/calendar-screen-grid-view.swift` | Modify | A plain block draws a step quieter |
| `app/native/sources/native-app/calendar-screen-panel-model.swift` | Modify | No Add to meetings as main action, no plain next meeting, week facts count meetings |
| `app/native/sources/native-app/calendar-screen-actions.swift` | Modify | Join and open act on meetings only |
| `app/native/sources/native-app/calendar-screen-commit.swift` | Modify | Add to meetings stays in the event's menu; a failure named in the column is not repeated under the head |
| `app/native/tests/transcriber-tests/calendar-screen-visibility-tests.swift` | New | The rules and the readers that keep the Settings choice |
| `app/native/tests/transcriber-tests/calendar-screen-visibility-shots.swift` | New | The pictures of this phase |
| `app/native/tests/transcriber-tests/calendar-screen-column-tests.swift` | Modify | The list now holds every calendar |
| `app/native/tests/transcriber-tests/state-shot-catalog.swift` | Modify | The new pictures are registered |
| `app/design-system/` (README, pictures, lists of each changed part) | Modify | In the same commit, per the shared gates |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | The column lists every calendar of the Mac and the accounts; one off in Settings stands hidden with the same eye and can be shown on this page | A test over `CalendarScreenColumnModel.groups` fails on the old code and passes after |
| REQ-002 | Showing a calendar on this page never turns on its reminders, automatic recording, join prompts, the week strip, notifications or Settings; those keep reading the Settings choice alone | A test over each reader (`CalendarMeetings.decide`, the Today band's visible list, `MeetingNowLogic`, the notification policy, the Settings read) with the calendar off in Settings and shown on the page |
| REQ-003 | The page reads a calendar only while it is shown on the page; nothing of a hidden calendar is read or kept | A test over the page-hidden set the shell passes to the read |
| REQ-004 | The switch "Events without a meeting" is off by default, stored on the page, and no longer follows `calendar_meeting_links_only`; a person who turned that setting off starts with it on | A test per stored state and per migration |
| REQ-005 | With the switch off the page shows what it shows now; with it on, timed events without a meeting link of the shown calendars show too | A test over the merge guard per state |
| REQ-006 | Recorded meetings, events with a link, events already added to meetings and events made or changed in this app always show; the kept list forgets entries older than 90 days | A test per always-show rule and per pruning |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-007 | The switch row stands last under the calendar list with the shared switch part, and the same row in the Actions menu, with no key; with the switch off it says "N hidden" quietly when the range holds hidden ones | A hosted test over the row and the Actions section |
| REQ-008 | An event without a meeting has no Join button, no Add to meetings as main action (it stays in the menu), no transcribe prompt, no "to come" count in the week facts, no next meeting in the idle panel; its block keeps its calendar's colour a step quieter with present tokens | A test per rule and a looked-at picture |
| REQ-009 | Without calendar access the group "On this Mac" says it with the present words and the present button; a calendar that cannot be read names itself once | A test over the group and the notice dedupe |
| REQ-010 | Search finds only what is shown; copies of one event in two calendars show once and the Settings-on copy wins | A test over the merge preference and the search marks |
| REQ-011 | A month with 10 calendars and 600 events draws within the present budgets; no read on the main thread | The calendar speed suites once, with the load beside each time |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: The named calendar suites, the settings suites, the reminder and automatic recording suites and the calendar speed suites pass once, and `bash L/check.sh <worktree> 1` prints 0 everywhere.
- **SC-002**: Every picture of this phase was drawn, opened and judged; copies stand in `live/allcal/shots/`.
- **SC-003**: The catalog, playbook, settings words, user guide, README and changelog match the changed behaviour, and the design-system checks print `issues 0`.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Risk | The eye now re-reads the range, where it once only filtered what was read | A press on the eye reads again | The read is the page's own and off the main thread; the speed suites judge it |
| Risk | Another lane changes the event form, the commit gate and the guest field | Merge conflicts in those files | This phase does not edit them; the kept-list recall hooks `calendarEventChanged` in the controller |
| Dependency | The readers keep the Settings choice alone | REQ-002 is the phase's core promise | Tests over each reader, named in tasks.md |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:questions -->
## 7. OPEN QUESTIONS

None. The order of 30 December 2026 decides the shape; where a look is unclear the quietest form is taken and written in `live/allcal/ready.md`.
<!-- /ANCHOR:questions -->
