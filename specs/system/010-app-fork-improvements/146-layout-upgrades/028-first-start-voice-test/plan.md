---
title: "Implementation Plan: A voice test that shows words live"
description: "A small capture object feeds the present live session and judges level and words."
trigger_phrases:
  - "first start voice test plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: A voice test that shows words live

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | No stored result beyond the step state of phase 027 |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The test opens its own capture, sends samples to a buffered transcription session and keeps the text in memory. Level and match are pure functions.

### Sizes from the drawing

The drawing is a 1120 point frame. Each size maps to a step or a named length.

| Drawn | Used in the app |
|---|---|
| Card inset 16 | `spacing16` |
| Card indent 40 | `spacing32` plus `spacing8` |
| Words 17 | The 16 or 18 type step, proposed 18 |
| Recording row 32 | `TranscriberRowHeight.menu` |
| Buttons and menu 28 | `TranscriberControlSize.regular` |
| Waveform | Present setup waveform tokens |

### Reused parts

- `TranscriptionCoordinator.makeBufferedTranscriptionSession`
- `DictationAudioSessionManager` or a streaming recorder with `onAudioBuffer`
- The setup waveform and power level mapping
- The microphone list of the settings definitions
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] Success criteria measurable
- [ ] Phase `001-shared-page-parts` is built
- [ ] The open questions that block a step have an answer

### Definition of Done
- [ ] All acceptance criteria met
- [ ] `swift test --package-path app/native --filter VoiceTest` prints `issues 0`
- [ ] All checkers print `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Capture, session, judge

### Key Components
- **Session**: owns microphone and live session and stops both
- **Judge**: level and word match
- **Card**: states of the table

### Data Flow
Microphone, samples, live session, committed text and tail, card. With Apple Speech the samples go to a temporary file that is transcribed after the pause and then removed. After a pause the judge compares the words with the sentence. Stop removes the capture and its file.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Dictation | Owns the microphone while held | The test yields to it | Session ownership suite |
| Meeting start | Takes the microphone | Stops the test first | Voice test tests |
| Practice dictation in step 5 | Uses the hotkey test mode | Unchanged | Onboarding suite |
| Model idle release | Counts uses | A live session counts as a use | Model idle keeper suite |
| Recording indicator | Shows during dictation | Not shown for the test | Picture |

Required inventories:
- Every owner of the microphone and how it refuses another.
- Every way the setup window or card can go away.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Write the judge with tests.
2. Write the session with stop on every way out.
3. Draw the card and its states.
4. Put it into step 3.
5. Try with real microphones, then pictures and documents.

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Level rule, word match, states | `voice-test-tests.swift` |
| Integration | Fixture samples, clean up, stop on meeting start | `voice-test-tests.swift` |
| Regression | Live session and audio ownership | `buffered-transcription-session-tests.swift`, `interactive-audio-session-ownership-tests.swift` |
| Manual | Built in, wired and Bluetooth microphones | The operator |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| `027-first-start-checklist` | Internal | Planned | No place for the card |
| Downloaded live model | External | Depends on the download | The card shows the download |

### Order against the other phases

After 001 and 027. It is the last of the two setup phases.
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: the microphone stays open or setup cannot continue.
- **Procedure**: Revert the commits of this phase. Step 3 is then skipped.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | `001-shared-page-parts` | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---
