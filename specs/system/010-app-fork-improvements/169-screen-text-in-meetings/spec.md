---
title: "Feature Specification: Screen text in meetings"
description: "Skilled Transcriber keeps the text of shared slides with its time, so a person can see it, find it and ask about it. It stays on the Mac."
trigger_phrases:
  - "screen text in meetings"
  - "text from shared slides"
importance_tier: "normal"
contextType: "general"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Screen text in meetings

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
The app can read the screen during a meeting, but it reads the front window once a minute and keeps the first 5,000 characters for the summary. Nobody can see that text, search it or ask about it.

### Purpose
A sentence from a shared slide is found by search with the moment it was shown.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior
```text
read: cpu 0.039 s, wall 0.052 s per slide, mem 257 MB
compare: cpu 0.03 ms per picture
auto 1600  peak 238; after +2s 59 +10s 58 +20s 58 MB (start 2)
```
Measured on 2027-01-01 with drawn slides of 1600 by 900 points. A Dutch slide gave the same words with the default languages as with Dutch named, so the languages are named for safety and not as a repair. The first read of a new program took 25 to 48 seconds with five programs side by side, because macOS prepares its model, so reading never runs on a thread that something waits for.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE
### In Scope
- **Part 1, screen text.** Read the meeting window when its picture changes, in Dutch and English, and store each new text once with its time.
- **Part 2, use of the screen text.** Show it beside the transcript, find it by search and let chat cite it.

### Out of Scope
- Face detection - it adds little to voice recognition and is sensitive.
- Word alerts - dropped by the owner on 2027-01-01. The research on them stays in `research/research.md`.
- Names read from the call app - phase 170.
- Keeping screenshots - only text is stored.
- The Teams, Slack, Webex and FaceTime apps - their chat windows look like their call windows from outside, so nothing is read there yet. A call in a browser tab and the Zoom app are read.

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/native/sources/native-app/meeting-screen-text-reader.swift` | Create | Finds the call window and reads it when its picture changes |
| `app/native/sources/transcriber-core/meeting-screen-text.swift` | Create | The rules for pictures, texts and sharing |
| `app/native/sources/native-app/screen-context-capture.swift` | Modify | The app context no longer takes a picture of the front window |
| `app/native/sources/transcriber-core/dictation-store.swift` | Modify | One new table for timed screen text, and its deletion |
| `app/native/sources/transcriber-core/global-search-index.swift` | Modify | Adds the screen text to the search text of a meeting |
| `app/native/sources/transcriber-core/meeting-chat-passages.swift` | Modify | Adds screen text as a source that chat can cite |
| `app/native/sources/native-app/meeting-detail-view.swift` | Modify | Lists the screen text in the details pane |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS
### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | Screen text is off until a person turns it on, and reads only the meeting window. | A new config has it off, and the window rule refuses every other window in its test. |
| REQ-002 | A meeting that is deleted or discarded leaves no screen text behind. | The delete tests find zero rows and no search result. |
| REQ-003 | Screen text reaches an AI service outside the Mac, for a summary or in chat, only after its own yes, and never for a meeting marked Do not share. | The rule test covers off, local, outside, allowed and marked. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-004 | Dutch and English slides are both read. | Two invented slides in the test give their words back. |
| REQ-005 | The same slide shown twice is stored once, with its first and last time. | The store test finds one row. |
| REQ-006 | Search finds a meeting by a sentence from a slide, and a click jumps to that moment. | The search and page tests pass. |
| REQ-007 | Reading the screen costs little. | At one read every two seconds at most 5 percent of one core, and at most 60 MB more once a read is over. A read itself may take about 250 MB for a moment. |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA
- **SC-001**: A sentence from a shared slide is found by search, and a click opens the moment it was shown.
- **SC-002**: The full test run and the speed group pass with screen text on and off.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES
| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Dependency | macOS Screen Recording permission | No screen text | The switch says so and opens the setting |
| Risk | Names and buttons of the call window are stored as if they were a slide | Med | A reading needs at least eight words, and a reading that says almost the same as a stored one adds no row |
| Risk | The wrong window is read | High | Only the window of the recorded call is read. Without a clear match nothing is read |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:questions -->
## 7. OPEN QUESTIONS
None
<!-- /ANCHOR:questions -->

---
