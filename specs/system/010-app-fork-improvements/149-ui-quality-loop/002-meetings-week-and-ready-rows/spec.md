---
title: "Feature Specification: Repair the Meetings findings, hide empty days and keep ready rows and week"
description: "Fifteen review findings on Meetings and folders, hide empty days in the week, the ordered week head, the notice inside the list, the speaker icon and the first speed step with ready rows and week."
trigger_phrases:
  - "meetings week ready rows"
  - "meetings findings and week head"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop/002-meetings-week-and-ready-rows"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the child packet from the approved plan and the lane order of 28 December"
    next_safe_action: "The main session records the order in the parent loop"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149-002"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Repair the Meetings findings, hide empty days and keep ready rows and week

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, operator feedback of 2026-12-28 |
| **Status** | In Progress |
| **Created** | 2026-12-28 |
| **Branch** | `join-1225` |
| **Parent Spec** | ../spec.md |
| **Phase** | 2 of 10 |
| **Predecessor** | 001-menus-pointer-tooltip |
| **Successor** | 003-people-and-dictionary-feedback |
| **Handoff Criteria** | The Meetings findings, the week head, the hide-empty-days choice, the notice in the list and ready rows stand |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

**Scope Boundary**: Meetings, folders and the week timeline, including the prepared week and rows as plain value types for the new Calendar.

**Dependencies**:
- none for the Meetings repairs. The `ready-rows` item under the parent graph waits for `speed-marks`

**Deliverables**:
- The fifteen review findings repaired with failing-first tests
- Hide empty days button and setting
- Ordered week head and Timeline eye button
- Notice inside the scrolling list and speaker icon removed
- First speed step and plain `ReadyWeek`/`ReadyRow` values
- Pictures, docs and speed numbers
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The owner asked for the fifteen findings of `live/papa/report-review.md`; added: "we want option a button or something that in timeline it hides the days that dont have meetings ... so this week would only show monday, tuesday and wednesday". On the week head: "this button should be pinned to right also decrease gap between calendar button and the chevron. as for the chevron its missing context. maybe change it to {icon} Timeline {eye icon} or {eye closed} icon for hidden state". On the notice: "this notice should also be hidden takes up too much space. Maybe place it above top folder but within list so its part of the scroll". On the speaker icon: "this audio icon has no use here. or doesnt make sense i also see it in list items, what is it for?". On speed: "the app in general is sluggish, slowish".

### Problem Statement
The fifteen findings trap stale lists, double rows, live rendering, conflicting selections, stale facts, lost functions and a wrong VoiceOver order. The week head is misplaced, the fixed notice takes room, the speaker icon is unclear, and every width step rebuilds the whole Meetings page while `meetings-week` puts every meeting in its list twice.

### Purpose
Meetings and folders show the full list with one live meeting, one selection and current facts; the week head, empty-days button, notice and speaker fact have their ordered form; and width changes rebuild no content while ready rows and week stand as plain value types.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ grep -n "stored = meetings\|stored.append" app/native/sources/native-app/meetings-week.swift | head -4
133:        var stored: [MeetingRecord] = meetings
136:            stored.append(meeting)
141:                                       storedLength: max(0, meeting.durationSeconds))
159:            stored.append(record)
```
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- **Findings 1 to 15:** every reader on Meetings that used the limited scoped `appState.meetingRows` reads the full list; one meeting never stands twice on the week; the clock ticks through the shared one-second clock and only the small text redraws; only the recording meeting now is live; one selection over row, week block and panel cleared in one shared place and every action follows it; deleted or changed folder/meeting leaves no stale choice, scope or panel fact and the cache keeps no endless list of keys; Command-T, Date range in Actions and the fold action where the catalog names it return; a sort stored by an older version is kept; VoiceOver opens the older meetings row. Each finding: test first and see it fail, repair, fix the whole class.
- **A. Hide empty days:** one quiet icon button with tooltip in the week head left of Calendar, also in the Actions panel. Name "Hide empty days", on "Show all days". Off at first, remembered; off looks exactly as today. On: only days with blocks stay and share the width evenly; the day head keeps name, date and today mark; today without meetings goes too but Today button stays; a week with no meeting shows all seven days. Arrows, month picker, fold, keyboard and VoiceOver follow shown days and VoiceOver says how many are hidden. Block width follows the new column so names stand longer; changing the choice reads nothing from the library. One day only: blocks do not stretch into a long bar, use the card form of the shared part when wide enough.
- **B. Names cut although room is free:** `TranscriberEventCardLineLayout.rowLayout` always keeps room for a Join button that only shows under the pointer. At rest the title takes the whole row; under the pointer Join lies over the end of the row on the row's plate and title and time do not move. Only a Join standing at rest beside the whole title keeps its room. Adapt the present tests that hold the old rule and say which.
- **C. Week head:** left the title "Week 53", dates and month picker arrow; right in order arrow left, Today, arrow right, hide-empty-days button, Calendar, Timeline, pinned to the content right edge. The arrows no longer move with date length. The bare fold arrow goes; one button like Calendar: an icon fitting a timeline, the word Timeline and an open eye while shown, closed eye while hidden, tooltip "Hide timeline" or "Show timeline", VoiceOver state; shortcut, remembered choice and Actions entry stay. One shared small gap; Calendar and Timeline stand close. The eye's right edge equals the right edge of New folder in all four states (a transparent button's padding and hover fill hang over the edge, one property of the shared button; addition to rule 2). Approved drawing `live/parts/round-2-pictures/meetings-head.png` lower half; corners, text sizes and inks come later with the new parts. Hidden week: head line stays with title left and Calendar and Timeline right; arrows, Today and empty-days button go. Narrow page: Calendar and Timeline lose their word and keep icons (Timeline keeps its eye), then dates take short form; nothing cut or on a second line before that.
- **D. Notice line:** the fixed privacy line goes; same words stand as first quiet line inside the scrolling list, above the top folder and under the table head, on the left edge of names, scrolling away, no box or divider, as low as one line of small text needs. Every other fixed notice in that place (no calendar access, filters, errors) is looked at: a plain statement moves into the list the same way, an error or a notice with a button stays visible; name them in the report. No keyboard stop, VoiceOver reads once, list keeps its scroll place when the line comes or goes. "Cotypist is paused" leaves with packet 148.
- **E. Speaker icon:** it goes from list rows and the side panel with the empty line it leaves, also in other lists using the same accessory builder. People and the copy button of the panel stand as one tidy row under Open meeting with even space to the first heading. The fact stays in the player on the meeting page and one plain word in the panel fact line "Recording saved" only when a recording stands; VoiceOver keeps its words for a row; a filter on it stays. Look for other icons without words or tooltip in rows and panels of Meetings and People and list them in the report with their meaning; remove none of them here.
- **F. First speed step and ready rows:** split `folders-page.swift` content (depends on library, filter, sort, search text, folder state, calendar events, recording, minute) from layout (depends on width); content built once per real change and kept; a width change builds no content. `meetings-week.swift` `events()` adds each meeting once and builds lookups by event key where the match allows, same outcome. Folder names and colours come from one dictionary instead of a search per card. Freshness: new, renamed, moved or deleted meeting/folder, filter, search letter, new calendar event, midnight, started or stopped recording show as fast as today, one test each. Tests fail on present code: content build counter stays at zero over twenty width steps and rises by one per real change; `events()` returns the same cards with 300 meetings while match calls are about half. Keep prepared week and rows as plain value types `ReadyWeek` and `ReadyRow` without views in `ready-week-rows.swift`, tested by `ReadyWeekRowsTests` in `ready-week-rows-tests.swift`. Measure speed tests before and after three runs each: go to Meetings, back to the list, open a folder, drag panel divider, resize meetings page; numbers in report; remove a step without gain; do not bring back packet 133 caches (row hover, header cache).
- **Pictures and docs:** pictures as listed for A to E at 100 and 150 percent; feature catalog, playbook, changelog and event card component page.

### Out of Scope
- The new Calendar page itself; only the prepared week and rows are kept for it (`ready-rows`).
- Removing the speaker icon filter if one exists today; it stays.
- Removing other icons without words or tooltip in Meetings and People; list them in the report only.
- Corner, text size and ink changes from packet 150; only the drawing guides the order.
- Restoring the packet 133 caches (row hover, header cache).

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| | `app/native/sources/native-app/folders-page.swift` | Modify | Split content and layout; dictionary for names and colours; notice in list; speaker icon |
| | `app/native/sources/native-app/meetings-week.swift` | Modify | One entry per meeting, keyed lookups, week head, empty days, Join room |
| | `app/native/sources/native-app/design-system/molecules/event-card.swift` | Modify | Join room at rest, Timeline eye and transparent button edge |
| | `app/native/sources/native-app/design-system/` shared button and notice parts | Modify | Edge property of transparent button, notice in list |
| | `app/native/sources/native-app/ready-week-rows.swift` | Create | Plain `ReadyWeek` and `ReadyRow` value types |
| | `app/native/sources/native-app/meeting-detail-view.swift`, `context-rail.swift` | Modify | Speaker fact in panel and library row |
| | `app/native/tests/transcriber-tests/ready-week-rows-tests.swift` and other tests | Create/Modify | Failing-first tests and `ReadyWeekRowsTests` |
| | `app/feature-catalog/`, `app/manual-testing-playbook/`, `app/changelog/v0.1.1.0.md`, component pages | Modify | Documents follow |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/folders-page.swift
app/native/sources/native-app/meetings-week.swift
app/native/sources/native-app/design-system/molecules/event-card.swift
app/native/sources/native-app/ready-week-rows.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | Findings 1 and 8: every reader on Meetings uses the full meeting list; one meeting never stands twice on the week. Finding 2: the clock ticks through the shared one-second clock and only the small text redraws. Finding 3: only the meeting recording now is live. |
| REQ-002 | Findings 4, 5 and 6: one selection over row, week block and panel, cleared in one shared place, and every action follows it. Findings 7 and 9: no stale choice, scope or panel fact after a deleted or changed folder or meeting; the cache keeps no endless list of keys. |
| REQ-003 | Findings 12 and 14: Command-T, Date range in Actions and the fold action return where the catalog names them. Finding 13: a sort stored by an older version is kept. Finding 15: VoiceOver opens the older meetings row. |
| REQ-004 | Hide empty days: one quiet icon button with tooltip in the week head left of Calendar and in Actions; off at first and remembered; off looks as today. On: only days with at least one block stay and share the width evenly, day head keeps name, date and today mark, today without meetings goes while Today stays, an empty week shows all seven days, navigation and keyboard and VoiceOver follow shown days and VoiceOver says how many are hidden. Changing the choice reads nothing from the library. One day only uses the card form when wide enough. |
| REQ-005 | Names cut although room is free: at rest the title takes the whole row; under the pointer Join lies over the end on the row plate without moving the title or time; only a Join at rest beside the whole title keeps its room; adapted present tests are named. |
| REQ-006 | Week head: left title, dates and month picker arrow; right arrow left, Today, arrow right, hide-empty-days, Calendar, Timeline pinned to content right edge; the fold arrow becomes the Timeline eye button with tooltip and VoiceOver state; shortcut, remembered choice and Actions stay; shared small gap; eye right edge equals New folder right edge in all four states; hidden week and narrow page follow the order. |
| REQ-007 | Notice line: the fixed privacy line moves inside the scrolling list as the first quiet line above the top folder and under the table head, on the left edge of names; no box or divider; no keyboard stop; VoiceOver reads once; scroll place kept. Every other fixed notice is looked at: a plain statement moves in the same way, an error or notice with a button stays visible and is named in the report. |
| REQ-008 | Speaker icon leaves the list rows and side panel with the empty line; people and copy button stand in one tidy row under Open meeting; the fact stays in the player and as the plain word Recording saved in the panel fact line only when a recording stands; VoiceOver keeps its row words; other bare icons in Meetings and People are listed with meanings and not removed. |
| REQ-009 | First speed step: `folders-page.swift` content is built once per real change and no content on width change; `events()` adds each meeting once with keyed lookups and the same cards; folder names and colours come from one dictionary; freshness tests pass for each named change; content-build and match-call tests fail on the present code and pass after. |
| REQ-010 | Ready rows and week stand as plain value types `ReadyWeek` and `ReadyRow` in `ready-week-rows.swift`, carry no SwiftUI view, and are tested by `ReadyWeekRowsTests` in `ready-week-rows-tests.swift`. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-011 | Speed measured before and after with three runs each on go to Meetings, back to list, open folder, drag panel divider and resize Meetings page; numbers stand in the report; a step without gain is taken out; packet 133 caches stay out. |
| REQ-012 | Pictures for A to E at 100 and 150 percent, the week with three busy days, one busy day and none, hidden week, smallest window, with and without side panel, are drawn and looked at. |
| REQ-013 | Feature catalog, playbook, `app/changelog/v0.1.1.0.md` and the event card component page follow in the same change. |
| REQ-014 | The lane report names each adapted test that held the old Join room rule, each fixed notice verdict, each other bare icon with its meaning, and the speed numbers. |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: The new tests fail on the present code for content build counter, match calls, Join room, week head, empty days, notice, speaker icon and every finding.
- **SC-002**: The fifteen findings are repaired or refuted with reason; the week head, empty days, notice and speaker icon match the order.
- **SC-003**: `python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/verify_item.py meetings-week` and `verify_item.py ready-rows` print PASS.
- **SC-004**: The `Folder|Meetings|Calendar|Week|Drag|Shortcut|DesignSystem|Convention` suites print `issues 0`, speed improves on the measured steps, and the docs check.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Dependency | `folders-*` and `meetings-week*` belong to this order; `menu-panel` belongs to 001 | Shared edits with other lanes | Keep edits small and join after 001 where the pointer or tooltip is used |
| Dependency | `ready-rows` waits for `speed-marks` | The item cannot verify until marks stand | Build the plain values behind the child; verify after marks |
| Risk | A stale cache hides freshness | High | One freshness test for each change named in the order |
| Risk | Hiding empty days breaks selection or VoiceOver | Medium | Navigation, keyboard and VoiceOver tests over shown days |
| Risk | Speed step loses freshness | Medium | Freshness tests and speed numbers before and after; remove a step without gain |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
- **NFR-P01**: A width change builds no content and `events()` does half the match calls with the same cards; five measured steps improve or stay inside budget.
- **NFR-P02**: The clock redraws only the small text and no packet 133 cache returns.

### Security
- **NFR-S01**: Private mode content stays hidden in the notice and rows; tests use invented library data.
- **NFR-S02**: The choice of hiding empty days reads nothing from the library.

### Reliability
- **NFR-R01**: A deleted or changed folder or meeting leaves no stale choice, scope or panel fact; freshness tests cover each change.
- **NFR-R02**: A sort stored by an older version is kept and VoiceOver still opens the older meetings row.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty input: a week with no meeting shows all seven days; an empty list keeps the notice line in place with its scroll position.
- Maximum input: 300 meetings with 40 folders and one very long meeting keep one entry per meeting and match calls about half; the cache keeps no endless list of keys.
- Failure path: one day only does not stretch its blocks into a long bar but uses the card form when wide enough; a hidden week keeps the head line with title, Calendar and Timeline only.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 20/25 | Meetings, folders, week, ready rows and docs |
| Risk | 15/25 | Shared layout, selections and performance freshness |
| Research | 8/20 | Fifteen findings and causes already reviewed; code read again |
| **Total** | **43/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- **Not decided:** which of the fifteen findings turn out wrong on the fresh code; a wrong one changes nothing and the reason stands in the report.
- **Not decided:** the byte of the week head corners, text sizes and inks; those come with packet 150, not here.
- **Not decided:** the list of other bare icons in Meetings and People; the order lists them in the report without removing any here.
- **Not decided:** which speed step lacks gain; the three-run measurement decides and a step without gain is taken out.
<!-- /ANCHOR:questions -->

---
