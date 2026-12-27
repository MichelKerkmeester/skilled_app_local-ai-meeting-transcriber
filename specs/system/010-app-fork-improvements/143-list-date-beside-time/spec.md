---
title: "Feature Specification: Show the date beside the time in every meeting row"
description: "Every meeting row names its day and its clock time together, so the date no longer has to stand in the title."
trigger_phrases:
  - "list date beside time"
  - "meeting row date and time"
  - "date beside time"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Show the date beside the time in every meeting row

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, operator request of 2026-12-25 |
| **Status** | Built. The suites run once on the joined version. |
| **Created** | 2026-12-25 |
| **Branch** | `layout-date` |
| **Parent** | `specs/system/010-app-fork-improvements` |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator wrote on 2026-12-25: "dates are now in meeting names but i wanted it in the list details like the time". The dates in the titles were removed the same evening. On building this the operator chose: "Create needed specs folders but dont inplement".

### Problem Statement
A meeting row shows either its clock time or its day, never both. A list grouped by day shows the time alone and a folder shows the day alone, so a row taken by itself does not say when the meeting was.

### Purpose
A person reads the day and the time of a meeting in its row, in every list, without opening it.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ git show 8ce6f269f:app/native/sources/native-app/meetings-list-layout.swift | grep -n 'includesDay'
166:        includesDay: Bool = false,
191:            guard !includesDay else { return datedStart(start, now: now, locale: locale, timeZone: timeZone) }

$ git show 8ce6f269f:app/native/sources/native-app/meetings-view.swift | grep -n 'return .column(day, .date)'
3551:            shown = shown.map { if case .column(_, .time) = $0 { return .column(day, .date) } else { return $0 } }

$ git show 8ce6f269f:app/native/sources/native-app/design-system/molecules/list-row.swift | grep -n 'case .date: samples\|case .time: samples'
163:        case .date: samples = Self.dateSamples
164:        case .time: samples = Self.timeSamples(locale: locale)
```

The option that names the day exists and no caller turns it on. In a folder the day replaces the time. The date column and the time column each measure samples of their own, and none of them holds a date with a time.

Rechecked on 27 December 2026 against the rebuilt app. No caller turns the option on in the
code of today either. The Desk rows already carry a day word or a date with the time under
the title. Cards and Timeline blocks carry a start on a card. The Folders page carries Date
and Time in separate columns and folds Time away first. Global search meeting results carry
the day alone. The inventory of every place stands in `implementation-summary.md`.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Every row that stands for a meeting: the Meetings page in all its views, folders, the activity list, search results and the meetings of a person.
- A column of its own for date and time, as wide as its longest value, so rows line up down the list.
- The form "13.11.2026 16:45". The clock follows the region of the Mac, as today.

### Out of Scope
- Day headings, week headings and the Today band. They stay as they are.
- Dictations and other rows that are no meetings.
- The titles of meetings. No title is changed.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/meetings-list-layout.swift` | Modify | One value for day and time, the unused option goes |
| `app/native/sources/native-app/design-system/molecules/list-row.swift` | Modify | A column kind for date and time |
| `app/native/sources/native-app/meetings-desk-view.swift` | Modify | Desk rows carry the one value under the title |
| `app/native/sources/native-app/folders-page.swift` and `folders-tree.swift` | Modify | One Date and time column in place of the Date and Time columns |
| `app/native/sources/native-app/design-system/organisms/folder-tree-row.swift` | Modify | The merged column cell |
| `app/native/sources/native-app/global-search-layout.swift` and `global-search-panel.swift` | Modify | Meeting results and recent meetings carry day and time |
| `app/native/sources/native-app/person-card-view.swift` | Modify | A person's meetings carry day and time in the stamp |
| `app/native/sources/native-app/meetings-copy.swift` | Modify | The words this packet adds |
| `app/native/tests/transcriber-tests/` | Modify | Tests and pictures |
| `app/` | Modify | Documents follow |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/meetings-list-layout.swift
app/native/sources/native-app/design-system/molecules/list-row.swift
app/native/sources/native-app/meetings-view.swift
app/native/sources/native-app/activity-list-layout.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | Every meeting row shows its day and its clock time in one column. | `MeetingsListLayoutTests` and the folder browser tests print `issues 0` |
| REQ-002 | The column has one width for all rows of a list and cuts no value. | List row tests at 100 and 150 percent print `issues 0` |
| REQ-003 | The title gives way first and stays readable. | Pictures at 100 and 150 percent in a wide window, the opening size and the narrowest window |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-004 | VoiceOver reads the day and the time of every meeting row. | Row label tests print `issues 0` |
| REQ-005 | Documents and changelog are true. | All checkers print `violations=0` |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Every place that draws a meeting row is on a list with its picture.
- **SC-002**: The operator finds the date beside the time in the next installed version.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | The wider column leaves the title too few letters at 150 percent | High | Below a measured width the date moves under the title, as packet `141-list-dates` does in an earlier browser column |
| Risk | The date in a row repeats the day heading above it | Low | Named as an assumption, the operator asked for the date in the row |
| Risk | Tests pin the present times | Low | They change with the column and are listed in the setup |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: The width of the column is measured once per zoom and region, as the present columns are.

### Security

- **NFR-S01**: Nothing new is stored or logged.

### Reliability

- **NFR-R01**: A meeting without a start time keeps an empty column, so the rows still line up.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- A meeting that runs past midnight names the day it began.
- A region with a 12 hour clock has a longer time, and the column holds it.
- A row in search results shows its match count beside the column.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 8/25 | One column and four places that use it |
| Risk | 8/25 | Rows are narrow at 150 percent |
| Research | 2/20 | Read in the code |
| **Total** | **18/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- Settled in the lane order: the form is "13.11.2026 16:45" in every meeting row. The words
  Today and Yesterday do not stand in these rows. Day headings keep their words.
- Assumption: the day headings stay, although the row now names the day too.
- Open: the operator answer on the rows in the next installed version (task T010).
<!-- /ANCHOR:questions -->

---
