---
title: "Feature Specification: Names from the call app"
description: "Skilled Transcriber reads from the call window who is speaking and uses it to name voices better, without ever writing a wrong name over a right one."
trigger_phrases:
  - "names from the call app"
  - "speaker names from Google Meet, Zoom and Teams"
importance_tier: "normal"
contextType: "general"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Names from the call app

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
| **Phase** | 170 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE
### Problem Statement
The app names voices by comparing them with voices it knows. A person it has never heard stays "Speaker 2", although Google Meet, Zoom and Teams show the name of whoever speaks.

### Purpose
A voice the app does not know gets the right name from the call, as a suggestion that a person accepts.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE
### In Scope
- **Part 1, see what a call shows.** A command that saves the structure of a call window without names or sentences.
- **Part 2, Google Meet in Chrome.** Read who speaks from the captions, join it with the separated voices after the meeting and suggest names.
- **Part 3, Teams and Zoom apps.** The same with their own small reading rule.

### Out of Scope
- Turning captions on, opening a panel, clicking or scrolling in the call - the app only reads what already shows.
- Naming a voice from the call alone without a person's yes - a late caption would write a wrong name.
- Teaching a voice from the call - only a person's own confirmation does that.
- Faces, a bot in the call, a browser extension - not needed for this.
- Meet in a Safari tab, and Zoom or Teams in a browser - nobody has shown that it works.

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/native/sources/native-app/call-name-reader.swift` | Create | Reads the call window through Accessibility, one rule for each app |
| `app/native/sources/transcriber-core/call-name-matching.swift` | Create | Joins names and voices, a pure function |
| `app/native/sources/native-app/speaker-stop-naming.swift` | Modify | Uses the joined names after the meeting |
| `app/native/sources/transcriber-core/dictation-store.swift` | Modify | One small table with the suggested names |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS
### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | A name from the call never replaces a name that a person gave or that the voice gave. | The decision test covers every combination. |
| REQ-002 | Reading names is off until a person turns it on, and never changes anything in the call. | A new config has it off, and the reader has no call that presses, scrolls or activates. |
| REQ-003 | When the call window looks different from what the rule knows, nothing is read. | Changed, cut off and foreign trees give no names in the test. |
| REQ-004 | Caption sentences are never stored, and the names go with the meeting when it is deleted. | The store tests find names only, and zero rows after deletion. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-005 | A clear match gives a suggestion for an unknown voice. | The join test names two invented voices, with late captions and with people speaking at once. |
| REQ-006 | When voice and call suggest the same person, the name is applied if automatic naming is on. | The decision test applies it only then. |
| REQ-007 | Reading costs little. | At most 3 percent of one core in our app during a call, and the cost in the browser is measured and written down. |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA
- **SC-001**: In one real Google Meet call with captions on, every remote voice that spoke for more than 30 seconds gets the right suggestion, and none gets a wrong one.
- **SC-002**: The full test run and the speed group pass.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES
| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Dependency | Captions must be on in the call | No names | The switch says so. Without captions the voice matching works as today |
| Dependency | One real Meet call with the owner | Part 2 cannot be finished | Part 1 makes this one command |
| Risk | The call app changes its window | No names until the rule is repaired | The rule gives nothing instead of guessing, and part 1 shows the new structure |
| Risk | Chrome builds its full accessibility tree while it is read | Med | Only during a recorded call with the switch on, and measured in part 1 |
| Risk | Other people do not know their names are read | Med | Off at first, names stay on this Mac and the text beside the switch says what it does |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:questions -->
## 7. OPEN QUESTIONS
- Does the Meet window show who speaks without captions? Granola says it reads this, but its method is not public. Part 1 answers it with a real call.
<!-- /ANCHOR:questions -->

---
