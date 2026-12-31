---
title: "Feature Specification: Calendar like Notion"
description: "Rebuild the Calendar page close to Notion Calendar with our parts, in phases builders can take side by side."
trigger_phrases:
  - "calendar like notion spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: phase-parent-spec | v2.3 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Calendar like Notion

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | Planned |
| **Created** | 2026-12-29 |
| **Branch** | `layout-calspec` |
| **Parent Spec** | `../spec.md` |
| **Parent Packet** | system/010-app-fork-improvements |
| **Phase** | 152 |
| **Predecessor** | 146-layout-upgrades for the value code it reads |
| **Successor** | None |
| **Handoff Criteria** | Every function of the present page has its place, shown by the list below. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
The Calendar page shows meetings but cannot make or move them, shows no all day events and keeps event details in a popover elsewhere. The owner asked for a page close to Notion Calendar.

### Purpose
Build proposal A with the idle right panel of proposal B (next meeting, last time, open tasks), with our own fonts, icons, parts and colours, and lose no function.

**Owner's choice, 29 December 2026.** A with B's idle panel. Meet with is left out. No new permission is asked. A new event has a Folder field and its recording lands there. The drawings are `live/ncal/pictures/A-*` and `B-05`, and the measured notes are `live/ncal/notion-notes.md`. The side nav changed after the drawings: the present one is the one to use.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
The new page with the side nav rail, calendar column, day, week and month, all day strip, drag, right panel, new and edited events with guests, repeat and Folder, the questions before mail, provider limits, narrow windows and zoom, keys and VoiceOver, writing with undo, tests and docs.

### Out of Scope
Meet with and another person's free time, any new permission or scope, scheduling links, a rooms list, the Birthday type, per event colour, simple formatting in descriptions, a second time zone column. No test against a real account or calendar. The event list in Settings, Meetings.

### Files to Change
Each phase lists its new files, changed files, shared parts, what it waits for and its proof.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:phase-map -->
## PHASE DOCUMENTATION MAP

| Phase | Folder | Focus | Status |
|---|---|---|---|
| 1 | 001-provider-checks/ | Settle what Google, Microsoft and the Mac can do before code promises it. The result is [provider facts](001-provider-checks/provider-facts.md) | Complete |
| 2 | 002-page-frame/ | The new page shell, the rail, the head row, the columns, the tokens and the contracts the other phases fill | Planned |
| 3 | 003-day-week-grid/ | Hours, blocks, overlaps, the line of now and the block states | Planned |
| 4 | 004-all-day-and-month/ | Bars over several days and the month view | Planned |
| 5 | 005-calendar-column/ | Search, new event, small month and the calendar list | Planned |
| 6 | 006-drag/ | Drag layer for new, moved, resized and copied blocks, 8.3 ms per step | Planned |
| 7 | 007-right-panel/ | Next meeting when nothing is chosen, meeting and event details when something is | Planned |
| 8 | 008-writing-and-undo/ | Draft fields, Mac writing, what each provider can do, and the way back | Planned |
| 9 | 009-new-event-and-folder/ | The form in the panel and filing the recording in advance | Planned |
| 10 | 010-questions-and-states/ | The commit gate: ask before mail, ask which occurrences, say what a provider cannot do | Planned |
| 11 | 011-narrow-zoom-keys/ | Folding, 150 percent, every key and every spoken label | Planned |
| 12 | 012-switch-over/ | Make the new page the page, remove the old one, prove nothing was lost | Planned |
| 13 | 013-visible-new-event/ | A New event button in the head and the way from it to a saved Google event | In Progress |
| 14 | 014-edit-and-cancel-google-meetings/ | Change and cancel existing Google meetings, proven with a real test event beside the operator | Planned |
| 15 | 015-notion-like-create-and-edit/ | Close the felt gaps of creating and editing against Notion Calendar, per the lane's `live/ncalgap/gaps.md` | In Progress — proven in `joined-ncalui-9`; the gaps.md marks are the ncalgap lane's to write |
| 16 | 016-every-calendar/ | Every calendar listed and showable on this page under the page's own choices, and one switch for events without a meeting, per the operator's request of 30 December 2026 | Complete |

### Phase Transition Rules
1. Packet 146's calendar value code and read fields must be in the branch first. Then 001 and 002 start together.
2. After 002: 003, 004, 005 and 007 run side by side. They own separate files.
3. 008 starts after 001 and runs beside them. 010 starts after 002 and 008.
4. 006 waits for 003 and 004. 009 waits for 007 and 008.
5. 011 waits for 002 to 010 and runs alone. 012 runs last and alone.
6. Phase 002 makes one stub file per area. The phase that owns the area replaces its stub and leaves the page shell alone.
7. The two test lists `scripts/gate-config.sh` and `app/scripts/run_ci_test_shard.sh` get one line per new suite. Keep every line when two branches meet. Words go into one copy file per phase or the frame's copy file of that area.
8. Until 012 the present page is the page people see. The new one is behind a preference that is off.

### Shared gates
1. Write the named check first and see it fail. Build, then run only the named suites once. The full run belongs to 012 and the joined version. Name what did not run.
2. Invented data, fake transports and a fake event store only. Never a real account, calendar, library or network. A provider fact marked Open is checked in 001 before anything relies on it.
3. No new permission, scope or sign-in change.
4. No visible window, real pointer or keyboard in automated checks. Use hosted or hidden windows.
5. Every part a person can see that changes gets its README, picture and list entry under `app/design-system/` in the same commit. The page's own design folder, catalog and playbook change at the switch in 012.
6. Hold the seven interface rules: content sets the size, one edge and one height, one click and you see it, nothing without a meaning, show what is used, one row one text size, gray is for what may be skipped. Buttons without fill line up on their content.
7. Comments say why, never which packet or task.

### Phase Handoff Criteria
Each phase ends with its requirements Met or a recorded gap, an implementation summary and a strict validation that passes.

### Function list
Every function of the present page and its popover, its new place and the phase that builds it.

| Today | New place | Phase |
|---|---|---|
| Title Calendar in the action bar | Gone, the side nav marks the page | 002 |
| Primary action Join or Open meeting | Right panel, Command-T and Return | 007, 011 |
| Move by week or day hint | Arrows, shortcut list, Actions | 011 |
| Back to today | Today button and T | 002, 011 |
| Ask and Actions | Head row | 002, 011 |
| Actions rows: previous, next, choose a day, today, join next, open chosen, open day, side nav rows | Actions, plus New event | 011 |
| Date title that opens the month picker | Small month; title opens the picker when the column is folded | 005, 011 |
| Picker week numbers, recorded and coming dots | Small month | 005 |
| Facts line: week, range, recorded, total, live, to come | This week in the idle panel, week number in the head | 007, 002 |
| Meeting count under each week day | Day head hover text and VoiceOver | 003 |
| Day, Week, Month switch and D W M | View menu in the head | 002, 011 |
| Previous and next arrows | Head row | 002 |
| Click a block for the pane | Right panel | 003, 007 |
| Join or add from a coming block in Day view | Join on the block, Add to meetings in the panel | 003, 007 |
| Join and transcribe, Join only, Record only | Split button in the panel | 007 |
| Add to meetings | Panel | 007 |
| Open tasks, tick them | Panel; Day blocks show the count | 007, 003 |
| Summary and Last time | Panel and Day blocks | 007, 003 |
| Play or stop, only with a file on disk | Panel | 007 |
| Open meeting, open a day | Panel button, Return, Open day in Month | 007, 004, 011 |
| Tall week block shows people and folder | Panel and Day view | 007, 003 |
| Folder colour line | Replaced by calendar colour; folder name in panel and Day view | 003, 007 |
| Live block says Now | Record mark, Recording in Day view | 003 |
| Side by side overlaps | Close starts share the width, a later start lies over the right part | 003 |
| Seven days stretched, hours grow with the window | Fixed hour of 51, scroll, today in view | 003 |
| Past days show recorded meetings only | Past events also show, dimmed; a stored event shows once | 003 |
| Month entries, counts, N more, press, double press, Return, press a line | Month view, day list in the panel | 004, 007 |
| Month counts only under 600, count under 56 per cell | Unchanged | 004, 011 |
| Keys Command-8, arrows, up, down, T, D W M, Return, Command-T, Escape | All kept, plus C, J, K, 1 to 9, question mark, Delete, Command-Z | 011 |
| Pane resizable, remembered, cross and Escape | Right panel with a hide button | 007 |
| Calendar access notice with Allow access or Open System Settings | Notice under the head | 010 |
| Recorded meetings still show failure line | Same place | 010 |
| Loading, Nothing on this day, Nothing recorded | In the grid | 003 |
| VoiceOver labels for title, day heads, blocks, month cells, picker | Kept | 011 |
| Popover: guests with Show all, organizer and optional marks | Right panel | 007 |
| Popover: Yes, Maybe, No | Right panel, through the gate | 007, 010 |
| Popover: Join, Open in Google or Outlook | Right panel | 007 |
| Popover: edit, delete with confirm | Right panel, question card | 007, 009, 010 |
| Popover: view-only sentence | Right panel | 007, 010 |
| Popover: save and create failures with Try again | Form and gate | 009, 010 |
| Popover: errors for unreadable time and end before start | Form | 009 |
| Popover: Changes only this occurrence | Replaced by the repeat question | 010 |
<!-- /ANCHOR:phase-map -->

<!-- ANCHOR:questions -->
## 4. OPEN QUESTIONS

The first nine are **decided by advice on 29 December 2026 and open to the owner**. The builders follow them.

| Question | Decided by advice | What the [provider facts](001-provider-checks/provider-facts.md) change |
|---|---|---|
| Undo after guests got mail | Ask again, since undo mails them again. Never undo silently. | Nothing. |
| Undo of a delete | Restore from the kept copy when no guests; with guests, the delete question says there is no quiet way back. | Only Google restores the event. Outlook and the Mac get a new event with a new id. |
| Add everyone from last time, drawn but not asked for | Keep it. It is small and reads People only. | Hidden on a Mac calendar, which takes no guests. |
| Focus time and Out of office types | Show them only for accounts able to make them; otherwise only Event, with no switch. | No document says which Google accounts are able, so the switch stays hidden until trial O8. |
| Search glyph in the column | It searches the shown events. Command-F stays global search. | Nothing. |
| Folder choice for an event made elsewhere | The Folder field also shows when editing any event, since it is stored in our library and writes nothing to the provider. | The choice moves along when a restore or a Mac move gives a new id. |
| Calendar access sentence says the app reads events | Change it to say it reads and changes events. The permission is the same. | Confirmed: full access covers both. |
| Default calendar | The provider's primary one until the person picks another. | Depends on the Google calendar list, see below. |
| Does the eye also silence reminders and automatic recording | No. It hides on the page only. Turning a calendar off stays in Settings. | Nothing. |

**Open for the owner, not decided.** By Google's page the calendar list cannot be read with the two permissions the app asks for (D1 in the provider facts). If trial O1 confirms it, listing Google calendars needs one more read permission, `calendar.calendarlist.readonly`. That breaks the rule of no new permission. Advice: run O1 first, and add the permission only if the list is really refused.

The trials O1 to O12 in the provider facts need the owner's own account. Only the owner can also judge how the drag feels on a real display and spoken VoiceOver.

## RELATED DOCUMENTS

[Parent map](../spec.md) · [Layout upgrades](../146-layout-upgrades/spec.md)
<!-- /ANCHOR:questions -->
