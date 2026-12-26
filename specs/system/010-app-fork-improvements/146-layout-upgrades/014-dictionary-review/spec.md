---
title: "Feature Specification: Review one suggested word at a time with its sound and fix every match"
description: "To review shows one suggestion at a time with the sentence and sound it came from, a category and the choice to fix all matches."
trigger_phrases:
  - "dictionary review tab"
  - "review suggestions with audio"
  - "fix all matches"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Review one suggested word at a time with its sound and fix every match

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, operator pick of 2026-12-26 |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 14 of 33 |
| **Predecessor** | 013-dictionary-words |
| **Successor** | 015-templates-block-editor |
| **Handoff Criteria** | Every row of `acceptance-criteria.md` is closed and strict validation passes |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 14** of the Build the approved page layouts specification.

**Scope Boundary**: The To review view, the sources of its suggestions and the fix of saved meeting transcripts.

**Dependencies**:
- `013-dictionary-words`
- Saved transcripts and kept recordings

**Deliverables**:
- Review view
- Evidence search and near matches
- Fix all with copies and undo
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator wrote on Dictionary in round 1: "Combines a with c both features".

The round 5 drawing was approved without a note. It shows the review tab with its queue and one suggestion.

### Problem Statement
Suggestions are a short list above the words with what was heard, the correction, a count and an app name. There is no sentence, no sound, no category and no way to fix what is already written.

### Purpose
A person hears the place, decides in one step and the app fixes the saved transcripts they agree to.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ git grep -n -A8 '^struct DictionarySuggestion' 52b693e8a -- app/native/sources/native-app/models.swift
52b693e8a:app/native/sources/native-app/models.swift:1701:struct DictionarySuggestion: Codable, Equatable, Identifiable, Sendable {
52b693e8a:app/native/sources/native-app/models.swift-1702-    let id: UUID
52b693e8a:app/native/sources/native-app/models.swift-1703-    var observed: String
52b693e8a:app/native/sources/native-app/models.swift-1704-    var replacement: String
52b693e8a:app/native/sources/native-app/models.swift-1705-    var appContext: String
52b693e8a:app/native/sources/native-app/models.swift-1706-    var occurrenceCount: Int = 1
52b693e8a:app/native/sources/native-app/models.swift-1707-    var createdAt: String = DictionarySuggestion.timestamp()
52b693e8a:app/native/sources/native-app/models.swift-1708-    var lastSeenAt: String = DictionarySuggestion.timestamp()
52b693e8a:app/native/sources/native-app/models.swift-1709-

$ git grep -n 'maxDictionarySuggestions = \|var enableDictionaryCorrectionPrompts' 52b693e8a -- app/native/sources/native-app/controller.swift app/native/sources/native-app/models.swift
52b693e8a:app/native/sources/native-app/controller.swift:450:    private static let maxDictionarySuggestions = 50
52b693e8a:app/native/sources/native-app/models.swift:2300:    var enableDictionaryCorrectionPrompts: Bool = false

$ git grep -n 'func addDictionarySuggestion\|func dismissDictionarySuggestion(id' 52b693e8a -- app/native/sources/native-app/controller.swift
52b693e8a:app/native/sources/native-app/controller.swift:5823:    func addDictionarySuggestion(_ suggestion: DictionarySuggestion) {
52b693e8a:app/native/sources/native-app/controller.swift:5888:    func dismissDictionarySuggestion(id: UUID) {

$ git grep -n 'public func updateMeetingTranscript' 52b693e8a -- app/native/sources/transcriber-core/dictation-store.swift
52b693e8a:app/native/sources/transcriber-core/dictation-store.swift:4846:    public func updateMeetingTranscript(id: Int64, rawTranscript: String, expected: String? = nil) throws {
52b693e8a:app/native/sources/transcriber-core/dictation-store.swift:6143:    public func updateMeetingTranscriptAndSummary(
52b693e8a:app/native/sources/transcriber-core/dictation-store.swift:6304:    public func updateMeetingTranscriptionModel(id: Int64, model: String) throws {

$ git grep -n 'transcript-backup-' 52b693e8a -- app/native/sources/native-app/meeting-transcript-repair.swift
52b693e8a:app/native/sources/native-app/meeting-transcript-repair.swift:536:        let prefix = "transcript-backup-" + (meetingID.map { "\($0)-" } ?? "")
52b693e8a:app/native/sources/native-app/meeting-transcript-repair.swift:556:            .appendingPathComponent("transcript-backup-\(meetingID)-before-bleed-\(stamp).txt")
52b693e8a:app/native/sources/native-app/meeting-transcript-repair.swift:560:                .appendingPathComponent("transcript-backup-\(meetingID)-before-bleed-\(stamp)-\(suffix).txt")
```

A suggestion holds the heard word, the correction, the app, a count and two dates. It has no meeting, time, sentence or sound. Suggestions come only from edits a person makes to dictated text, need the switch that asks for Accessibility permission and are off by default. The store can replace a transcript when the text is still the expected one and transcript repair keeps a text copy first.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- The To review view with a queue and one open suggestion
- The sentence, meeting, time and sound of a suggestion, found in saved transcripts
- Near matches of known words in saved meetings as new suggestions
- Add word or variant, Not a mistake and Later, with category
- Fix all matches across meetings with a copy and undo

### What changes for the person
- Suggestions move from the top of the word list to the To review view.
- A new source of suggestions appears, near matches of words you already have. It has its own switch, off at first, which needs no Accessibility permission.
- Adding a word can rewrite saved transcripts when the box is ticked. A text copy is kept and Undo is offered.
- Return adds, Delete says Not a mistake and Space plays in this view.
- Later hides a suggestion until the next day.

### What stays and where it lives
- The floating card with Add and Ignore after a dictation edit stays as it is.
- Turn suggestions on or off stays in the Actions panel, beside the new near match switch.
- Dismissed pairs stay dismissed.

### Out of Scope
- Guessing a correction or category with a model.
- Rewriting summaries or notes. They are made again only when you ask.
- Fixing dictation history.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/dictionary-review-view.swift` | Create | Queue and open suggestion |
| `app/native/sources/native-app/dictionary-view.swift` | Modify | View switch, bar and keys |
| `app/native/sources/native-app/models.swift` | Modify | Near match switch, optional source and deferred date on a suggestion |
| `app/native/sources/native-app/controller.swift` | Modify | Accept with category and fix, Later, near match suggestions |
| `app/native/sources/transcriber-core/dictionary-suggestion-evidence.swift` | Create | Find the matches of a heard word in saved meetings and near matches of words |
| `app/native/sources/transcriber-core/dictation-store.swift` | Modify | Replace words in several transcripts with a check of the expected text |
| `app/native/sources/native-app/meeting-transcript-repair.swift` | Modify | Shared copy and removal of transcript backups |
| `app/native/sources/native-app/meeting-recording-player-view.swift` | Modify | Stored sound levels and the waveform view usable by the review |
| `app/native/tests/transcriber-tests` | Modify | Review, evidence, rewrite and view tests and pictures |
| `app/feature-catalog/dictionary/dictionary-suggestions.md` | Modify | Review as built |
| `app/manual-testing-playbook/dictionary/dictionary-suggestions.md` | Modify | Scenario |
| `app/changelog` | Modify | Entry of the version that ships it |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/dictionary-view.swift
app/native/sources/native-app/controller.swift
app/native/sources/native-app/models.swift
app/native/sources/transcriber-core/dictation-store.swift
app/native/sources/transcriber-core/meeting-transcript-dictionary.swift
app/native/sources/native-app/meeting-transcript-repair.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | To review lists the open suggestions, newest first, each as heard word, arrow, written word, a badge New word or Add variant, the meeting or app name and the date. The first is open on entry. The bar counts what was reviewed today. Badge New word means no word has that written form yet. | Review list tests print `issues 0` |
| REQ-002 | The open suggestion shows the meeting title, date and time into the meeting, the sentence with the heard word marked, a play button with the waveform and the length, a field Should be with `Heard n times`, the categories Company, Person, Product and Term, a box `Fix all n matches across m meetings` and the buttons Add word, Not a mistake and Later. No category is chosen at first. For Add variant the word's own category is chosen. | Review view tests print `issues 0` |
| REQ-003 | The sentence and the sound come from the newest saved transcript line that holds the heard word as a whole word. Play starts at the line time of the kept recording and stops at the next line. The waveform is the slice of the stored sound levels of that recording, drawn with `RecordingWaveformView`. Where no sound level is stored a plain bar shows instead. With no kept recording there is no play button and a line says why. With no meeting match the view shows the app name and the count, without sentence, sound or fix box. | Evidence tests with an invented recording print `issues 0` |
| REQ-004 | Add word adds the entry, or the variant under the existing word, with the chosen category, removes the suggestion and counts it as reviewed. Not a mistake records the pair as dismissed as Ignore does today. Later hides it until the next day and changes nothing else. | Review action tests print `issues 0` |
| REQ-005 | With the box ticked the app replaces the whole word in the transcript body of every listed meeting, never in times or speaker names. It writes each meeting only when its text is still the text read, keeps a `transcript-backup-` copy of each first, skips a meeting that is recording or processing and says how many were changed and skipped. Undo restores a meeting only while its text is still the text the fix wrote. Clearing meetings removes the copies as today. | Rewrite tests on copies of invented meetings print `issues 0` |
| REQ-006 | Near matches: after a saved meeting transcript the matcher runs with each word's strength lowered by 0.10 to a floor of 0.70. A match below the real strength becomes a suggestion. It never changes text, never opens the floating card, respects dismissed pairs, the 50 cap and private mode. It runs only while its own switch `Suggest near matches` is on. The switch is off at first, needs no Accessibility permission and is separate from the suggestion switch. | Evidence tests print `issues 0` |
| REQ-007 | Nothing is sent off this Mac and no sentence is stored in the config or a log. | A test with marker words reads config and log lines and prints `issues 0` |
| REQ-008 | The page follows the window width. The queue is `TranscriberFluidLength.sidePanel` for the 300 of the drawing, queue rows are `TranscriberRowHeight.twoLine` (44), buttons and field use `TranscriberControlSize.regular` (28), chips `compact` (22), the sentence uses the 18 type step and gaps are `spacing12`, `spacing16` and `spacing24`. It holds from the smallest window to 1920 points at 100, 150 and 200 percent. When narrow the queue leaves and the open suggestion fills the page with previous and next buttons, and the three buttons wrap. | Layout tests sweep widths and zoom steps and print `issues 0`, `scripts/checks/convention_check.py app` prints `violations=0` |
| REQ-009 | Opening the Dictionary and searching are no slower than before. Evidence is searched off the main thread for the open suggestion alone and near matches run off the main thread. | `PerformanceBudgetTests` prints `issues 0` with numbers before and after |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-010 | Arrows move in the queue, Return adds, Delete says Not a mistake, Space plays or stops. While the field has focus these keys type. Focus goes to the next suggestion after each answer. | Key outcome tests print `issues 0` |
| REQ-011 | VoiceOver reads the pair, the badge, the sentence with the heard word named, the play state and the result of each answer. | Accessibility tests print `issues 0` |
| REQ-012 | No movement plays with Reduce Motion, including the waveform and the plain bar, which show time as text and a still fill. | A render test prints `issues 0` |
| REQ-013 | With nothing to review the view says so. With both switches off it says so and offers Turn suggestions on, which keeps the present permission prompt, and Suggest near matches, which asks for no permission. | Empty state tests print `issues 0` |
| REQ-014 | The picture run holds the queue with both badges, an open suggestion, one without meetings, one without a recording, both empty states, long words and a narrow window. | `screenshot-reference-render-tests.swift` writes the pictures and prints `issues 0` |
| REQ-015 | Catalog, playbook and changelog say what rewrites transcripts. | All checkers print `violations=0` |
| REQ-016 | Blocks the phase: the built page matches its approved drawings `dictionary-2` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 014` prints `RESULT: PASSED` |
| REQ-017 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: A suggestion can be judged by reading and hearing its place.
- **SC-002**: A fix across meetings can be undone.
- **SC-003**: Nothing is rewritten without the ticked box and a button press.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | A wrong fix rewrites many transcripts | High | Whole words only, expected text check, copy per meeting and Undo |
| Risk | Near matches flood the queue | Medium | The 0.70 floor, the 50 cap and dismissal. The floor is measured on invented transcripts before it is fixed |
| Risk | A rewritten transcript is synced to other devices | Medium | It is a normal transcript edit. The changelog says so |
| Dependency | Phase `013-dictionary-words` for categories and the view switch | High | It comes first |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: Evidence search stops at the first 200 matches.

### Security

- **NFR-S01**: Sentences are read from the library when shown and never copied elsewhere.

### Reliability

- **NFR-R01**: A failed write keeps the suggestion and names the meeting.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- No suggestions: empty state.
- A heard word of several words such as two spoken parts: matched as a phrase on one line.
- The heard word is also a real word in other sentences: the box count lets the person untick it.
- A meeting imported without clock times: the time counts from its start.
- A resumed meeting with several recordings: play only where the recording of that session is known.
- The pair was already added by the floating card: it leaves the queue.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 20/25 | A view, evidence search, near matches and a rewrite |
| Risk | 19/25 | Writes to saved transcripts |
| Research | 9/20 | Suggestion data and audio placement read |
| **Total** | **48/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- OPEN: Fix all matches changes saved transcripts, with a copy of each and Undo. The drawing shows the box ticked. Default until the operator says otherwise: ticked as drawn.

### Decided by the planner
- Sentences are found by searching saved transcripts. Reason: a suggestion holds no meeting text and a copy would be a second place to clear.
- Near matches have their own switch that needs no Accessibility permission. Reason: they read saved transcripts and never watch typing. It is off at first, as suggestions are.
- Later lasts until the next day. Reason: it puts a suggestion aside without answering it.
- The review draws the waveform the app already has and a plain bar only where no sound level is stored. Reason: no second kind of waveform is needed.
<!-- /ANCHOR:questions -->

---

