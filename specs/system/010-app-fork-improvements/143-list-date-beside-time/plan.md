---
title: "Implementation Plan: Show the date beside the time in every meeting row"
description: "One column holds day and time, and every meeting row uses it."
trigger_phrases:
  - "list date beside time plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Show the date beside the time in every meeting row

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | None |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The list row gets a column kind for date and time with samples of its own. The one function that builds the details of a meeting row fills it, so every list follows. The folder view stops replacing the time by the day.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [x] Problem statement clear and scope documented
- [x] Success criteria measurable
- [x] The operator said that work goes on

### Definition of Done
- [ ] All acceptance criteria met
- [ ] The suites of the changed files print `issues 0`
- [ ] All checkers print `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One value from one function, drawn in a measured column

### Key Components
- **`TranscriberListColumn`**: gets the kind for date and time and its samples
- **`MeetingsListLogic.accessories`**: fills it for every meeting row it builds
- **`TranscriberDateFormatting.listDateTime`**: the written form, already there
- **Desk rows**: carry the value under the title from `MeetingsReadingSource`
- **Folders page**: one Date and time column in place of Date and Time
- **Global search and the person panel**: meeting stamps from the same function

### Data Flow
The start time of the record becomes one text. The row draws it in the shared column, and a list too narrow for it puts it under the title.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Meetings lists | Clock time in a column or a day word under the title | Day and time in one value | List layout tests, pictures |
| Folder rows | Day alone in the old browser and separate Date and Time columns on the Folders page | Day and time in one value and one column | Folder tests, pictures |
| Activity list | Clock time for meeting rows | Day and time for meeting rows | Activity tests |
| Search results and a person's meetings | Day alone in global search and a Today stamp in the person panel | Day and time | Their tests, pictures |
| Cards and Timeline blocks and the Today band | Start time on a block and in the band | unchanged | Their tests, pictures |
| Dictation rows | Clock time | unchanged | Their tests |

Required inventories:
- Every caller of `accessories(for:` and every other place that draws a meeting as a row.
- Every test that pins a time or a day in a row.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup lists every place that draws a meeting row. Implementation adds the column and moves these places to it. Verification runs the suites and looks at the pictures at 100 and 150 percent. The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Text and width of the column, region, midnight | List row and list layout suites |
| Regression | Folder browser, activity, search and resize | Their suites |
| Visual | Wide, opening and narrowest window at 100 and 150 percent | Reference pictures |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Go-ahead of the operator | Internal | Given on 27 December 2026 with the words "You can start" | Nothing starts |
| Layout wave of packet 146 | Internal | Built. Desk and Cards and Timeline and the Folders page stand in the code of today | A new layout could move the column, so every place was listed again in setup |
| Shared heavy build slot | External | Lane builds run in the shared line | Compile waits |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a present test fails for a reason of this packet.
- **Procedure**: revert its commits. The rows show the time or the day again.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | `8ce6f269f` or later and the go-ahead of the operator | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---
