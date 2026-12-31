---
title: "Implementation Plan: Every calendar"
description: "How the page comes to list every calendar and to show events without a meeting under its own stored choices."
trigger_phrases:
  - "every calendar plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Every calendar

<!-- SPECKIT_LEVEL: 1 -->
---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|--------|-------|
| **Language/Stack** | Swift 6, SwiftUI and AppKit |
| **Framework** | TranscriptionApp and its design system |
| **Storage** | UserDefaults under the page's own keys; no config and no database change |
| **Testing** | Swift Testing, pictures drawn by the harness |

### Overview
The rule stands in one pure module, `calendar-screen-visibility.swift`, and the page only uses it. The calendar-level rule decides from three sets — off in Settings, hidden by the eye, shown on the page although off — which calendars the page reads and lists. The event-level rule decides which timed events the merge keeps and which blocks draw quiet. The readers of the upcoming lists are not touched, and tests over each of them prove it.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [x] Problem statement clear and scope documented
- [x] Success criteria measurable
- [x] The files another lane owns are named and left alone

### Definition of Done
- [ ] All requirements met with proof, or a recorded gap
- [ ] Named suites pass and the pictures were looked at
- [ ] The design-system and catalog pages agree with the app
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One pure rule module; the shell passes its choices into the one read the page owns. The page-hidden set is `(off in Settings − shown on page) ∪ (hidden by eye − off in Settings)`: a calendar the page shows although Settings turned it off is read, one the eye hid is not, and one Settings turned off and the page did not show is not. The shown list wins over both other lists, so the two stored lists can never contradict each other.

### Key Components
- **calendar-screen-visibility.swift**: `CalendarScreenPageCalendars` (the calendar rule), `CalendarScreenEventRules` (named keys of stored meetings, the merge guard, plain-event keys) and `CalendarScreenKeptEvents` (the 90-day local list)
- **calendar-screen-seams.swift**: the model's stored lists and switch, `pageHiddenCalendarIDs(settingsOff:)`, the data's `hiddenEventCount`
- **calendar-range-query.swift**: the merge takes `alwaysShownKeys` and `settingsOffCalendarIDs`; the Settings-on copy wins a dedup
- **controller.swift**: `calendarPageEvents` takes the page's choices with defaults that keep the older page's behaviour; `calendarEventChanged` remembers a saved event's key
- **calendar-screen.swift**: the load reads the range's meetings lightly first (off the main thread), names the always-shown keys, and passes everything into the one read
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup writes the failing tests of tasks.md first. Implementation follows the requirements in the order of tasks.md: the calendar rule and its readers, then the event rule and the switch, then the look of a plain event, then the no-access group and the dedupe. Verification runs the named suites once and draws and looks at the pictures.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|-----------|-------|-------|
| Unit | The calendar rule, the merge guard, the kept list, the dedup preference, the week facts and idle rules | Swift Testing |
| Readers | `CalendarMeetings.decide`, the Today band's visible list, `MeetingNowLogic`, the notification policy, the Settings read — each with the calendar off in Settings and shown on the page | Swift Testing |
| Hosted | The eye on a Settings-off calendar, the switch row and its count, the Actions row, the no-access group | Swift Testing with the harness |
| Drawn page | The column with four kinds and hidden ones, the week with the switch off and on, a plain event chosen, 150 percent and narrow | The picture harness with invented calendars |

Invented data, fake transports and a fake event store only. Never a real account, calendar, library or network. No visible window, real pointer or keyboard in automated checks.
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|------------|------|--------|-------------------|
| The files of the other lane (`calendar-screen-event-form`, `calendar-commit-gate`, `calendar-screen-guest-field`) | Internal | Left alone | None; the kept-list recall hooks the controller, not the gate |
| Joined full test round | Internal | Green | No install |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: The change breaks a page or the operator does not want it.
- **Procedure**: Revert the commits of `layout-allcal` that belong to this phase. The stored keys are new, so a revert leaves them unread and nobody's page changes back.
<!-- /ANCHOR:rollback -->
