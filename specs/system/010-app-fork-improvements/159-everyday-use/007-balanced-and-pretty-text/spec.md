---
title: "Feature Specification: Balanced headings and pretty longer text"
description: "Headings and short texts have lines of about the same length, and longer texts never end with one lonely word."
trigger_phrases:
  - "balanced headings and pretty longer text spec"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Balanced headings and pretty longer text

<!-- SPECKIT_LEVEL: 1 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 1 |
| **Priority** | P1, operator request of 30 December 2026 |
| **Status** | In Progress |
| **Created** | 2026-12-30 |
| **Branch** | `layout-wrap` |
| **Parent** | `159-everyday-use` |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### The operator's words
> Can we add text-wrap:balance and text-wrap:pretty to our app?
> And use text wrap balance for headings an ddialogs like this etc, and pretty for longer text
> But shouldnt affect meetings notes, text editor etc

### Problem Statement
SwiftUI fills each line and lets the rest fall on the next. A heading or a dialog text often ends with one lonely word. The web has text-wrap balance and pretty for this, SwiftUI has nothing with that name.

### Purpose
Headings and short texts have lines of about the same length, and longer texts never end with one lonely word.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: nothing was timed for this spec. The operator saw the behaviour in the installed app (commit `0fbd20919`) on 2026-12-30, and the code was read on the same day.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Add two shared text modes to the design system, balance and pretty
- Use balance on headings, dialog texts, empty states and notices that can wrap
- Use pretty on longer explaining texts, such as Settings descriptions and help

### Out of Scope
- Meeting notes, the transcript, the text editor, chat messages, the terminal, input fields and anything a person writes
- Text on one line, cut text, tables and lists

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/native/sources/native-app/design-system/atoms/text-wrap.swift` | Create | The two modes and their measuring |
| `app/native/sources/native-app/design-system/organisms/dialog.swift` | Modify | Balance on the title and the text |
| `app/design-system/README.md` | Modify | The part and when to use which mode |
| `app/native/tests/transcriber-tests/text-wrap-tests.swift` | Create | The rule, the widths and the places without it |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | Balance keeps the number of lines and makes the lines as even as the words allow | A test over real app texts at three widths, in English, German and Portuguese |
| REQ-002 | Pretty leaves no last line of one short word when the text has room for a better break, and adds no line | A test over the longer Settings texts |
| REQ-003 | Notes, transcript, editor, chat messages and input fields are drawn exactly as before | A guard test over the sources and equal pictures |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-004 | A text is measured once per text, width and zoom, and a page opens as fast as before | Counts of the measuring and the instruction budget of the pages |
| REQ-005 | VoiceOver, copying of text, bold parts and links work as before | Tests on a text with a link and a bold part |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: No dialog heading or text in the picture sheet ends with one lonely word
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Risk | Measuring costs time on each layout pass | Slower resizing | Keep the result per text, width and zoom, and measure only text that wraps |
| Dependency | The shared dialog of phase 006 | Work done twice | This lane starts from the dialog lane |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:questions -->
## 7. OPEN QUESTIONS

- None.
<!-- /ANCHOR:questions -->
