---
title: "Feature Specification: Phase 17: Dictations feed"
description: "The Dictations page lists full texts in one grid of time, app, text, words, play and copy, keeps the sound of new dictations for a set time and offers Improve and Into a note."
trigger_phrases:
  - "dictations feed"
  - "phase 17 dictations feed"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Phase 17: Dictations feed

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, approved drawing of the operator |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 17 of 33 |
| **Predecessor** | 016-templates-resizable-panels |
| **Successor** | 018-insights-story-and-ranking |
| **Handoff Criteria** | Every present function of the page works and no action writes without a press |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 17** of the Build the approved page layouts specification.

**Scope Boundary**: The Dictations page, the keeping of dictation sound and its setting. The activity feed of Meetings, the Insights page and how a dictation is recorded and recognized do not change.

**Dependencies**:
- Phase `001-shared-page-parts` is built
- A model on this Mac, or a hosted text model the person chose, for Improve

**Deliverables**:
- A feed with the whole text of every dictation
- Day headings with their counts
- Improve and Into a note on the chosen entry
- Play for new dictations, with a setting for how long the sound is kept
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

Round 1 chose proposal A for dictations. Round 4 noted "Improve design make more consistent and balanced, details etc Check sk code frontend and apply good design principles". Round 5 approved Dictations without a note on 2026-12-26. Asked on 2026-12-26 what to build for Play, the operator answered "Keep the sound" ("The sound stays on this Mac for a time you set, and Play works for new dictations. It takes disk space.").

### Problem Statement
A dictation is one cut line and the whole text shows only after Command Y. The page offers no way to improve a text or to make a note from it. The drawing also shows a Play button, but the app keeps no audio of a successful dictation.

### Purpose
A person reads every dictation in full, copies it from its row and turns the chosen one into better words or into a note.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root at `89cbdfb1f`.

```text
$ grep -rn 'Into a note\|improveDictation' app/native/sources | wc -l | tr -d ' '
0

$ sed -n '/CREATE TABLE IF NOT EXISTS dictations (/,/);/p' app/native/sources/transcriber-core/dictation-store.swift | grep -ci audio
0

$ grep -n 'dictations never create a recovery directory' app/native/sources/native-app/dictation-recovery-store.swift
18:/// dictations never create a recovery directory, copy audio, or write metadata.

$ grep -rn 'DictationDetailView(record' app/native/sources/native-app
app/native/sources/native-app/activity-list-components.swift:330:            DictationDetailView(record: record)

$ grep -n 'var dictationPageSize' app/native/sources/native-app/app-state.swift
436:    var dictationPageSize: Int = 50

$ grep -n 'limit: 200' app/native/sources/native-app/dictations-view.swift
328:            let found = try await controller.searchDictations(text: search, limit: 200)

$ grep -n 'var meetingSummaryBackend: String' app/native/sources/native-app/models.swift
2167:    var meetingSummaryBackend: String = MeetingSummaryBackendOption.chatGPT.backend

$ grep -n 'static let sampleRate\|static let channels\|static let bitsPerSample' app/native/sources/native-app/wav-writer.swift
8:    static let sampleRate: UInt32 = 16_000
9:    static let channels: UInt16 = 1
10:    static let bitsPerSample: UInt16 = 16

$ grep -n 'removeItem(at: wavURL)' app/native/sources/native-app/dictation-recording-cleanup.swift
14:        if !preserveOriginal { try? FileManager.default.removeItem(at: wavURL) }

$ grep -n 'removeItem(at: take.wavURL)' app/native/sources/native-app/streaming-dictation-controller.swift
309:            try? FileManager.default.removeItem(at: take.wavURL)

$ grep -n 'settingsSection("Local storage")' app/native/sources/native-app/settings-view.swift
816:            settingsSection("Local storage") {
```

Neither action exists. The dictation table has no audio column and a successful dictation copies no audio. The full text is drawn in one place, the fold out under a row, so the app has no separate reading pane. The list loads 50 rows at a time and a search returns at most 200. The text model setting starts at a hosted provider, so the setting alone does not show that a person chose it. The sound of a dictation is a temporary WAV file that the standard and the streaming path delete when they are done. At 16000 samples a second, one channel and 16 bits it takes 1920000 bytes a minute, about 1.9 MB. That figure is computed from the format of the recorder and was not measured on a file.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Draw every dictation with its whole text in one grid: time, app, text, words, length and Copy
- Group by day with a heading that counts the dictations and words of the day
- Offer Improve and Into a note on the chosen entry
- Keep the sound of each new dictation on this Mac for a set time and play it from the row and the chosen entry
- Add the setting Keep dictation sound with its size on disk and a button that deletes the kept sound
- Keep every present filter, action, notice and state

### What changes for the person
- A row is as high as its text, so fewer dictations fit on one screen.
- The fold out with Command Y is no longer needed for the text. It stays for entries with a computer use trace.
- The newest entry is chosen when the page opens. Today no row is chosen at rest.
- The figures line with day range, words and average pace leaves the page. Each day heading carries dictations and words, and pace stays in Insights.
- Accept on a suggestion changes the stored text. The original stays behind Undo and Show original.
- Enter still copies the chosen entry. The bar shows Copy text with Command C, which also copies.
- The app starts to keep the sound of each dictation for 7 days, where it keeps none today. It takes about 1.9 MB of disk per minute spoken. The page says so once and the setting can turn it off.
- Dictations made before this version, or whose time is over, show their length without Play.

### Where every present feature lives

| Feature today | Place in the new layout |
|---|---|
| Search with match count and highlight | Search field across the width, count on the field as today |
| App filter All apps | Chip beside the field |
| Date range chip | Chip beside All apps. The drawing does not show it. |
| Origin filter for another device | Beside the chips, only when it applies |
| Record voice note and Stop voice note | Beside the chips, only for voice note users |
| Open insights | Actions, and the day heading figures open the word section |
| Recordings to recover with Retry and Discard and playback | Block above the feed, unchanged |
| Copy, Paste into the front app, Delete with its confirmation | Row Copy button, Command Return, Actions and right click |
| Paste offer in the action bar | Stays in the bar beside Copy text |
| Show details, computer use trace and Copy CUA trace | Command Y and Actions, for entries that have a trace |
| Tags for app, device, voice note, Quill and computer use state | Under the app name in the app column |
| Ask about dictations, Date range and Setup in Actions | Unchanged |
| App formatting invite and iCloud notices in the bar | Unchanged |
| First use, no match, no filter match, no microphone, no shortcut states | Unchanged |
| Loading more rows while scrolling | Unchanged |
| Private mode keeps nothing | Unchanged |
| Note in a folder | Into a note in folder, in the row menu and Actions |
| Play and stop | Row button with the length, the chosen entry, the Command Y detail and Actions |
| How long the sound is kept, size on disk, delete the kept sound | Settings, section Local storage |

### Out of Scope
- Keeping the sound of Quill, computer use, imported files or dictations from another device
- Sync, export, share or drag of the kept sound
- Compressing the kept sound, whose size is unknown because nobody measured it
- Editing a dictation by typing
- The activity feed of the Meetings page, which keeps its one line rows
- Sending text to a hosted model the person did not choose

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/dictations-view.swift` | Modify | The feed, the day headings, the chips, the chosen entry, Play and the bar |
| `app/native/sources/native-app/dictation-audio-store.swift` | Create | Keep, find, delete and clean up the sound of dictations |
| `app/native/sources/native-app/dictation-audio-player.swift` | Create | One player for the page with play and stop |
| `app/native/sources/native-app/dictation-recording-cleanup.swift` | Modify | Hand the temporary file to the store before it is deleted |
| `app/native/sources/native-app/streaming-dictation-controller.swift` | Modify | The same for the streaming path |
| `app/native/sources/native-app/models.swift` | Modify | The stored setting and its default |
| `app/native/sources/native-app/settings-view.swift` | Modify | The setting, the size on disk and the delete button |
| `app/native/sources/native-app/dictation-feed-row.swift` | Create | One entry in the grid with its actions |
| `app/native/sources/native-app/activity-list-layout.swift` | Modify | Day figures and row rules of the feed |
| `app/native/sources/native-app/controller.swift` | Modify | Make a note from a dictation, run Improve and undo a replacement |
| `app/native/sources/transcriber-core/storage-models.swift` | Modify | A dictation carries its original text when it has one |
| `app/native/sources/transcriber-core/dictation-store.swift` | Modify | Count and words per day, the replaced text and its original |
| `app/native/tests/transcriber-tests/activity-list-layout-tests.swift` | Modify | Feed rules, keys and actions |
| `app/native/tests/transcriber-tests/dictation-store-tests.swift` | Modify | Day figures |
| `app/native/tests/transcriber-tests/dictation-audio-store-tests.swift` | Create | Keep, age, delete, clear and private mode |
| `app/feature-catalog/dictation/dictations-history.md` | Modify | Play and how long the sound is kept |
| `app/manual-testing-playbook/dictation/dictations-history.md` | Modify | Steps for Play and the setting |
| `app/native/tests/transcriber-tests/dictations-state-shots.swift` | Modify | Pictures of the states |
| `app/native/tests/transcriber-tests/performance-budget-tests.swift` | Modify | A scroll of the feed |
| `app/design-system/README.md` | Modify | The feed row |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/dictations-view.swift
app/native/sources/native-app/activity-list-layout.swift
app/native/sources/native-app/controller.swift
app/native/sources/native-app/dictation-recording-cleanup.swift
app/native/sources/native-app/streaming-dictation-controller.swift
app/native/sources/native-app/models.swift
app/native/sources/native-app/settings-view.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables. A new requirement takes the highest REQ id plus one. The criteria that decide closing stand in `acceptance-criteria.md`.

### What the Drawing Shows

- A top bar Dictations with Copy text on Command C and Actions on Command K.
- One search field across the width with the chip All apps.
- A day heading such as Today with "5 dictations · 86 words" at the right. A second day Yesterday below.
- One entry per line of the grid: time, app, the whole text, the word count, Play with a length and Copy. A thin rule between entries.
- The chosen entry has a plate, outlined Play and Copy buttons and, under its text, Improve and Into a note.

### P0 - Blockers (MUST complete)

| ID | Requirement | Check |
|---|---|---|
| REQ-001 | Every dictation shows its whole text in one grid with the columns time, app, text, words, Play with the length and Copy, in this order. Columns stand at one x on every entry. The text column wraps and is capped at the reading width. A rule parts two entries. | `ActivityRowTests` and the picture run print `issues 0` |
| REQ-002 | Every present function stands where the table in Scope says. | The activity and dictation suites print `issues 0` |
| REQ-003 | Day headings read Today, Yesterday or the weekday with date and show the number of dictations and words of that day under the present filters and search. The figures count every dictation of the day, also those not loaded yet. A press on the figures opens the word section of Insights. | `DictationStoreTests` prints `issues 0` |
| REQ-004 | Play with the length stands in the row, under the chosen entry and in the Command Y detail when the sound of that dictation is kept. A press plays it and the button reads Stop. One dictation plays at a time. Playing stops when the page is left or a dictation starts. A dictation without sound shows its length only, in the same column. | `ActivityRowTests` and `ActivityActionTests` print `issues 0` |
| REQ-005 | Improve on the chosen entry asks a model and shows the proposed text in the card of the notes editor under the entry, with Accept, Discard and Retry. It uses a model on this Mac by default. It uses the text model the person set only when that is a hosted one they chose, and before the first use the page names the provider and waits for a yes. A no keeps the model on this Mac. With neither model Improve says how to get one. Nothing is sent before the press. | `ActivityActionTests` prints `issues 0` with a fake generator |
| REQ-006 | Into a note makes one meeting of state note only with the dictation text as its notes, a title from its first words and its time, then opens it. It goes to Unfiled and a menu offers a folder. The dictation stays. Private mode disables the button. A second press makes a second note only after a confirmation. | `ActivityActionTests` and `DictationStoreTests` print `issues 0` with a store of their own |
| REQ-016 | The sound of each dictation spoken on this Mac, on the standard and the streaming path and from a recovered recording, is kept as one WAV file per dictation in a folder of the app on this Mac, readable by the user account only and left out of backups. Keeping it delays neither the paste nor the save of the text. A dictation whose sound cannot be kept is saved as today and shows no Play. | `DictationAudioStoreTests` prints `issues 0` in a temporary folder |
| REQ-017 | The setting Keep dictation sound offers Off, 1 day, 7 days, 30 days and 90 days and starts at 7 days. It shows the size of the kept sound and has a button that deletes it. A shorter time or Off deletes the files that fall outside it after a confirmation. | `DictationAudioStoreTests` and the settings suites print `issues 0` |
| REQ-018 | Files older than the set time are deleted at launch, once a day while the app runs and after a sync. Deleting a dictation deletes its sound. Clearing the history deletes the whole folder. A file without a living dictation is deleted by the same clean up, which covers a delete made on another device. | `DictationAudioStoreTests` prints `issues 0` with a clock of its own |
| REQ-019 | In private mode no sound is kept: not a file, not a temporary copy. A dictation that started in private mode keeps none even if the mode is turned off before it ends. | `DictationAudioStoreTests` prints `issues 0` |
| REQ-020 | The kept sound is never synced, exported, shared, dragged out or handed to a model, a hook or the command line tool. Its path is not logged with text. | A source test prints `issues 0` |
| REQ-015 | Accept replaces the text of the dictation and keeps the original on this Mac. The entry then offers Show original and Undo, also after a restart, and Command Z undoes right after Accept. A second Accept keeps the first original. Deleting the dictation or clearing the history removes both texts. The word count of the entry and of its day stays the number that was spoken. | `DictationStoreTests` and `ActivityActionTests` print `issues 0` with a store of their own |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Check |
|---|---|---|
| REQ-007 | Each row has a Copy button that copies that entry. Return and Command C copy the chosen entry. Command C copies selected words when text is selected. The bar names Copy text with Command C. A toast says what was copied. | `ActivityKeyTests` prints `issues 0` |
| REQ-008 | The newest entry is chosen at first. Up and Down move the choice and scroll it into view. A click chooses. Improve and Into a note show under the chosen entry only. Tab reaches the row buttons. | `ActivityKeyTests` prints `issues 0` |
| REQ-009 | VoiceOver reads time, app, text, words and length, names Play, Stop, Copy, Improve and Into a note and announces the improved text and the new note. | `ActivityActionTests` prints `issues 0`, tried with VoiceOver |
| REQ-010 | Opening the actions of an entry and showing a suggestion move nothing with Reduce Motion on, and use the reveal duration otherwise. | `ActivityRowTests` prints `issues 0` |
| REQ-011 | Fluid scale: the page follows the window width with rem tokens, the size ladder and `TranscriberFluidLength`. From 520 by 600 to 1920 points at 100, 150 and 200 percent nothing is cut. In a narrow window words hide first, then app moves above the text, then Play and Copy move under it and the chips take a second line. | `ActivityRowTests` sweeps the widths and prints `issues 0`, pictures at three zoom steps |
| REQ-012 | Typing in the search and scrolling a feed of 2000 dictations cost no more than today at the same step. Rows are built as they come into view. | `PerformanceBudgetTests` prints `issues 0` with the numbers before and after |
| REQ-013 | Empty, search without a match, filter without a match, missing microphone, missing shortcut and search error each keep their present state. | `ActivityRowTests` and the picture run print `issues 0` |
| REQ-021 | The setting says what a minute takes, about 1.9 MB, computed from the recorder format. A file of a known length in a test has that size. | `DictationAudioStoreTests` prints `issues 0` |
| REQ-014 | Pictures, the design system page, the catalog, the playbook and the changelog are true. | The picture run writes the new names and the checkers print `violations=0` |
| REQ-022 | Blocks the phase: the built page matches its approved drawings `dictations-1` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 017` prints `RESULT: PASSED` |
| REQ-023 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: A person reads and copies any dictation without opening it.
- **SC-002**: Improve and Into a note work on a chosen entry and write only after a press.
- **SC-003**: A new dictation plays and its sound is gone after the set time.
- **SC-004**: Every present function of the page passes its suite.
- **SC-005**: The scroll numbers before and after stand in the summary.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | Full text of many rows slows the scroll | High | Lazy rows, measured text once per width and the budget watches it |
| Risk | A day heading counts only the loaded rows | Medium | Count in the store under the filters |
| Risk | Dictated text leaves this Mac through Improve | High | A model on this Mac by default and a yes before the first hosted use |
| Risk | A replaced text is lost | High | The original is stored before the replace in one transaction |
| Risk | Command C is a menu item and cannot be a list key | Medium | Answer the standard copy command and keep Return |
| Risk | Kept speech is more sensitive than text | High | This Mac only, private to the user, a set time, no export and nothing in private mode |
| Risk | Kept sound fills the disk | Medium | A set time, the size in Settings and a delete button |
| Risk | Keeping the file slows the paste | High | The file is moved after delivery, off the main thread, and the budget watches it |
| Dependency | Phase `001-shared-page-parts` | Medium | Use its row and button parts |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: Rows are built lazily and a letter in the search builds only the rows that change. Which rows have sound is read once per load and never per draw.

### Security

- **NFR-S01**: Text goes to a hosted model only after the person chose it and saw its name. No text is logged.

### Reliability

- **NFR-R01**: A failed suggestion or note creation changes nothing and says so in one sentence.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- No dictation yet: the present first use state.
- A text of 20000 characters is shown in full and only visible parts are laid out.
- An entry without an app shows no app name and keeps the column.
- A dictation deleted while its suggestion is pending drops the card.
- No model on this Mac and no chosen hosted model: Improve says how to get one and Into a note stays.
- A dictation changed by sync while a suggestion is shown is not overwritten.
- Private mode: the page holds no new entries, keeps no sound and Into a note is disabled.
- The disk is full: the dictation is saved without sound.
- The app quits between the recording and the save: the next clean up removes the staged file.
- A file is deleted between the draw and the press: the page says the sound is no longer kept.
- Ten minutes of speech a day take about 134 MB over 7 days and 576 MB over 30 days.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 23/25 | Feed row, day figures, two actions and kept sound |
| Risk | 20/25 | Privacy of speech, speed and data leaving the Mac |
| Research | 8/20 | Audio paths and copy key |
| **Total** | **51/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

None. No question of this phase is open.

### Decisions of the Planner

- The sound of a dictation is kept and Play works for new dictations, the answer of the operator to the structured question of 2026-12-26.
- It is kept for 7 days unless the person sets otherwise, long enough to check what was said within the week and small on disk, about 134 MB at an assumed ten minutes of speech a day.
- The sound stays a WAV file as recorded, so keeping it costs no conversion time.
- No column is added for the sound: a file named after the dictation is enough and nothing about it can sync.
- The kept sound is left out of backups, so no copy outlives the set time.
- Improve uses a model on this Mac by default and the hosted text model only if the person chose it, said before the first use, so no text leaves this Mac unannounced. The setting starts at a hosted provider, so a yes at the first use is what counts as the choice.
- Accept replaces the text and keeps the original behind Undo and Show original, so the improved text is the one a person copies and nothing is lost.
- The figures of a day stay in its heading as dictations and words and pace stays in Insights, as drawn.
- Into a note goes to Unfiled with a folder choice in the menu, so one press is enough.
<!-- /ANCHOR:questions -->

---
