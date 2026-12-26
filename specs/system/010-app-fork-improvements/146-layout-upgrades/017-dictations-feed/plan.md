---
title: "Implementation Plan: Phase 17: Dictations feed"
description: "A feed row replaces the one line row on the Dictations page, with day figures from the store and two actions on the chosen entry."
trigger_phrases:
  - "dictations feed plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Phase 17: Dictations feed

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | One new column for the original text of a dictation, one folder of WAV files for kept sound and one setting. Into a note writes one meeting through the present store |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The page keeps its model, filters and keys. Its list draws a feed row that lays out the whole text. The store counts days. Improve reuses the notes suggestion model and card. Into a note uses the present meeting insert. The temporary recording is moved into the audio folder instead of being deleted, and one clean up removes what is too old or has no dictation.

### Steps
1. Measure a scroll and a search letter of the page.
2. Add day figures to the store with tests.
3. Build the audio store with age, delete, clear and private mode, with tests.
4. Hand over the temporary file from both dictation paths and measure the paste.
5. Add the setting and the clean up runs.
6. Build the feed row and its narrow forms.
7. Move the page to the feed with chips, headings and bar.
8. Wire play, copy, keys and the chosen actions.
9. Add the original text column, the replace and the undo.
10. Add Improve with the card, the first use notice and Into a note.
11. Pictures and documents.

### Reused Parts
- `ActivityListModel`, `ActivityListLogic.dayGroups`, the action sections and the delete confirmation
- `TranscriberSearchBar`, `TargetApplicationFilterMenu`, the date chip and `RecordOriginPicker`
- `NotesSuggestionModel` and `NotesSuggestionCard` with `ChatModelCatalog.runsOnThisMac`
- `TranscriberFolderSections` for the folder choice and `GlobalSearchIndex.stepSourceWrite` for the replaced text
- `insertMeeting`, `updateMeetingManualNotes` and `updateMeetingStatus` of the store
- `FailedDictationsView` and the empty states
- The permissions and private mode gate of `DictationRecoveryStore.save`

### Sizes of the Drawing

The drawing is 1120 points wide. Each size takes a ladder step, a token, a fluid length or a named constant.

| In the drawing | In the app |
|---|---|
| Time column of 35 points | Width from the sample "00:00" |
| App column of 80 points | Named constant of the feed row |
| Text up to 512 points | `TranscriberPageGrid.readingText` as the cap, the rest stays free |
| Words column | Width from the sample "9999 words" |
| Play and Copy of 72 points | Buttons at their natural width in the regular control height |
| Gaps of 8 points | `spacing8` |
| Entry inset of 4 points | `spacing4` |
| Day heading | Headline role with `spacing16` above and `spacing8` below |
| Side inset of 12 points | `TranscriberFluidLength.pageGutter` |
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] Success criteria measurable
- [ ] Phase `001-shared-page-parts` is built and the open questions that block a step are answered

### Definition of Done
- [ ] All acceptance criteria met
- [ ] The suites of the changed files print `issues 0`
- [ ] `PerformanceBudgetTests` prints `issues 0` with the numbers before and after
- [ ] `python3 scripts/checks/convention_check.py app` prints `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Present model, new row, two actions

### Key Components
- **Feed row**: The grid and the actions of the chosen entry
- **Day figures**: Count and words per day under the filters
- **Kept sound**: Store, player, setting and clean up
- **Actions**: Improve with the suggestion card, replace with undo, Into a note through the store

### Data Flow
The store gives dictations and day figures. The page groups them and draws feed rows. A press on Improve sends the text to the chosen model and shows the card. Accept stores the original and writes the new text. When a dictation ends its temporary file is staged, then named after the saved row. Play reads that file. Into a note writes a meeting and opens it.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Dictations page | One line rows | Feed | Activity suites, pictures |
| Activity feed of Meetings | Shares `ActivityRowView` | Unchanged, not a consumer | `ActivityRowTests` |
| Fold out detail | Whole text and trace | Trace only on this page | Pictures |
| Store | Pages of rows | Adds day figures, original text, replace and undo | `DictationStoreTests` |
| iCloud sync | Sends changed dictations | Sends the new text, the original stays on this Mac | Sync tests |
| Delete and clear history | Blank the text | Also blank the original and delete the sound | `DictationStoreTests`, `DictationAudioStoreTests` |
| Temporary recording | Deleted after use | Moved into the audio folder first | `DictationAudioStoreTests` |
| Recovery store | Keeps failed recordings | Unchanged, its retry keeps sound too | Recovery suites |
| Settings | Local storage section | Gains the setting | Settings suites |
| Insights | Reads stored word counts | Counts unchanged | Insights tests |
| Notes writing skills | Own prompts | Adds one dictation prompt | Fake generator tests |
| Meetings list | Shows notes | New note appears | Store test |

Required inventories:
- Every user of `ActivityRowView`, `ActivityShortcuts` and `DictationDetailView`.
- Every path that writes a dictation or a note in private mode.
- Every place that deletes a temporary dictation recording.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup measures the present state and settles the questions that block a step. Implementation builds the pure rules and their tests first and then the views. Verification runs the suites, the budget and the pictures. The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Row rules, keys, actions, narrow forms | `activity-list-layout-tests.swift` |
| Store | Day figures, note creation | `dictation-store-tests.swift` |
| Audio | Keep, age, delete, clear, private mode and size | `dictation-audio-store-tests.swift` |
| Performance | Paste time, scroll and search letter | `performance-budget-tests.swift` |
| Visual | Chosen entry, card, long text, empty, narrow, 150 and 200 percent | `dictations-state-shots.swift` |

A suite runs with the gate command of `app/maintenance/README.md` section 3, with the suite name as the filter. Pictures run with `TRANSCRIBER_SCREENSHOT_RENDER=1` and `TRANSCRIBER_SCREENSHOT_ONLY` set to the new names, in the same command with `--filter ScreenshotReferenceRenderTests`. Tests use a store and a settings home of their own.
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Phase `001-shared-page-parts` | Internal | Planned | Local parts |
| A model on this Mac or a chosen hosted one | External | Optional | Improve explains how to get one |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: A present function stops working or a scroll costs more.
- **Procedure**: Turn Keep dictation sound to Off, which deletes the files, then revert the commits of this phase. Notes already made stay as normal meetings and accepted texts stay, with the original kept in the column.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
001 shared parts ──► 017 dictations feed
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | Phase 1 | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---
