---
title: "Feature Specification: Screen text and word alerts in meetings"
description: "Skilled Transcriber gets an alert when a chosen word is said in a call, and keeps the text of shared slides with its time so it can be found again. Both stay on the Mac."
trigger_phrases:
  - "screen text and word alerts"
  - "screen text and word alerts in meetings"
importance_tier: "normal"
contextType: "general"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Screen text and word alerts in meetings

<!-- SPECKIT_LEVEL: 1 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA
| Field | Value |
|-------|-------|
| **Level** | 1 |
| **Priority** | P1 |
| **Status** | Planned |
| **Created** | 2027-01-01 |
| **Branch** | `main` |
| **Parent Spec** | `../spec.md` |
| **Parent Packet** | system/010-app-fork-improvements |
| **Phase** | 169 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE
### Problem Statement
Nothing in the app tells a person in a call that their name or another chosen word was just said. The app can read the screen during a meeting, but it reads the front window once a minute, in English only, and keeps the first 5,000 characters for the summary. Nobody can see that text, search it or ask about it.

### Purpose
A chosen word gives a silent notice within seconds, and a sentence from a shared slide is found by search with the moment it was shown.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior
```text
$ swift -e 'import Vision; let r=VNRecognizeTextRequest(); print(r.recognitionLanguages, try! r.supportedRecognitionLanguages().contains("nl-NL"))'
["en_US"] true
```
The screen reader sets no language (`screen-context-capture.swift:503-506`), so a Dutch slide is read as English although macOS can read Dutch. The other limits stand in `research/research.md`.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE
### In Scope
- **Part A, word alerts.** Match a short list of chosen words against each fixed live line, show one silent notice and mark the line.
- **Part B, screen text.** Read the meeting window when its picture changes, in Dutch and English, and store each new text once with its time.
- **Part C, use of the screen text.** Show it beside the transcript, find it by search and let chat cite it.

### Out of Scope
- Face detection - it adds little to voice recognition and is sensitive.
- Listening for words in the sound with a second model - 97.5 MB and a second pass for each part. Considered again only when part A misses names.
- Names read from the meeting app, as Granola does - high value, but each call app needs its own study. It gets its own phase.
- Keeping screenshots - only text is stored.

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/native/sources/transcriber-core/live-word-alert.swift` | Create | The rule: words, line and clock in, hits out |
| `app/native/sources/native-app/controller.swift` | Modify | Calls the rule where a fixed live line is shown |
| `app/native/sources/native-app/meeting-notification-controller.swift` | Modify | Shows the silent notice in the existing panel |
| `app/native/sources/native-app/screen-context-capture.swift` | Modify | Reads the meeting window on change instead of the front window on a timer |
| `app/native/sources/transcriber-core/dictation-store.swift` | Modify | One new table for timed screen text, and its deletion |
| `app/native/sources/transcriber-core/global-search-index.swift` | Modify | Adds the screen text to the search text of a meeting |
| `app/native/sources/transcriber-core/meeting-chat-passages.swift` | Modify | Adds screen text as a source that chat can cite |
| `app/native/sources/native-app/meeting-detail-view.swift` | Modify | Lists word hits and screen text in the details pane |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS
### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | A chosen word in a fixed line of the other side gives one hit, also when it was heard with a small mistake. | The tests of `LiveWordAlert` pass for an exact word, a near word, a second spelling and a phrase. |
| REQ-002 | No hit comes from your own speech in a call, from text that still changes or from the rebuild at Stop. | A test for each of the three gives zero hits. |
| REQ-003 | The notice makes no sound and never takes the keyboard. | A test reads the panel style and finds no sound call. |
| REQ-004 | Screen text is off until a person turns it on, and reads only the meeting window. | A new config has it off, and the window rule refuses every other window in its test. |
| REQ-005 | A meeting that is deleted or discarded leaves no screen text and no hit behind. | The delete tests find zero rows and no search result. |
| REQ-006 | Screen text reaches a summary service outside the Mac only after its own yes, and never for a meeting marked Do not share. | The rule test covers off, local, outside, allowed and marked. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-007 | Dutch and English slides are both read. | Two invented slides in the test give their words back. |
| REQ-008 | The same slide shown twice is stored once, with its first and last time. | The store test finds one row. |
| REQ-009 | Search finds a meeting by a sentence from a slide, and a click jumps to that moment. | The search and page tests pass. |
| REQ-010 | Reading the screen costs little. | A 30 minute run in the test app adds at most 5 percent of one core on average and 60 MB. |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA
- **SC-001**: The time from a fixed line to its notice is under 100 ms, and matching 50 words takes under 5 ms for a line.
- **SC-002**: The full test run and the speed group pass with both features on and off.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES
| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Dependency | macOS Screen Recording permission | No screen text | The switch says so and opens the setting. Word alerts do not need it |
| Risk | A second screen stream disturbs the sound recording. Apple documents no rule for it | High | Task T008 measures it first. Part B stops there when a recording loses sound |
| Risk | The notice is visible when the whole screen is shared. macOS offers no way to hide it | Med | The switch says so, and the word itself can be left out of the notice |
| Risk | A short or common word alerts too often | Med | Words under four letters match only exactly, and each word rests for 10 seconds |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:questions -->
## 7. OPEN QUESTIONS
- Does the notice come over other apps by default, or only inside the app? Proposal: over other apps, because a person in a call looks at the call.
- Does the notice show the word? Proposal: yes, with a choice to show only "A word on your list was said".
<!-- /ANCHOR:questions -->

---
