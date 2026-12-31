---
title: "Hide past days"
description: "The week strip of the Meetings and Folders pages can hide the days before today, so the days that count keep their width, and the choice is remembered."
trigger_phrases:
  - "hide past days"
  - "week strip past days"
  - "show past days"
version: 1.0.0.0
---

# Hide past days

## 1. OVERVIEW

The week strip at the top of the Meetings page and of a folder on the Folders page shows the days of one week as columns. Late in the week most of the strip shows days that are over. Hide past days gives the whole strip to today and the days ahead.

The choice stands as a button in the week header, beside Hide empty days, with a clock turned back as its mark and the words Hide past days or Show past days as its help and its spoken label. The same choice stands in Actions. It starts off and is remembered under the key `meetings.week.hidePastDays`.

The days before today leave the strip, but only in the week that holds today. A week wholly past or wholly ahead keeps its days, so the strip is never empty. Today always stays. The days that stay share the width as before. When Hide past days and Hide empty days together leave nothing, the strip shows today. The button says how many days it hid, as its spoken value: N days before today hidden.

## 2. HOW IT WORKS

`MeetingsWeekLogic.shownDays` is the one pure rule. It drops the days before today when the week holds today, keeps a week wholly past or ahead whole, keeps today in every case, and falls back to today when both choices together leave nothing. `hiddenDayCount` counts what the choice hid.

`MeetingsView` keeps the choice in `@AppStorage("meetings.week.hidePastDays")`, off by default. The week header of `MeetingsWeekView` draws the button beside Hide empty days and hands the toggled value to the strip. The Folders page reads the same stored choice for its own week strip and offers the same action in its Actions panel.

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meetings-week.swift` | Shared | line 185: shownDays drops the days before today only in the week that holds today |
| `native/sources/native-app/meetings-week.swift` | Shared | line 89: MeetingsWeekLogic holds the pure rules of the week strip |
| `native/sources/native-app/meetings-week-view.swift` | Handler | line 52: hidePastDays carries the choice into the week header and its button |
| `native/sources/native-app/meetings-view.swift` | Handler | line 562: hidePastDays stores the choice under meetings.week.hidePastDays, off by default |
| `native/sources/native-app/folders-page.swift` | Handler | line 2490: weekHidePastDaysAction offers the same choice in Actions |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meetings-week-tests.swift` | Automated test | Checks this week, last week, next week, midnight, both choices together and a week that starts on Sunday |

---

## 4. SOURCE METADATA

- Group: Meetings library
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `meetings-library/hide-past-days.md`
- Origin: fork-added (hide-past-days)

Related references:
- [meetings-screen.md](meetings-screen.md) - The Meetings screen whose week strip carries the choice
- [today-overview.md](today-overview.md) - The Today band above the same page
