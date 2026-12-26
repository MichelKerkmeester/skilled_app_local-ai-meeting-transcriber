---
title: "Feature Specification: A voice test that shows words live"
description: "Step 3 of setup records a test sentence, shows the words while the person speaks and says when it is good enough."
trigger_phrases:
  - "first start voice test"
  - "phase 28 first start voice test"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: A voice test that shows words live

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, approved layout |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 28 of 33 |
| **Predecessor** | 027-first-start-checklist |
| **Successor** | 029-floating-recorder |
| **Handoff Criteria** | A spoken sentence is marked as good enough and nothing of the recording is kept |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 28** of the Build the approved page layouts specification.

**Scope Boundary**: The card of step 3 and its capture. The list around it belongs to phase 027.

**Dependencies**:
- Phase `027-first-start-checklist`
- A downloaded model. Live words need Parakeet, Whisper or Bodhan

**Deliverables**:
- A test card with sentence, microphone choice, waveform and live words
- A clear judgement: loud enough and matching
- Skip, Again and "That works"
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

Round 1: "I want all 3 features somehow but based on A". Approved without a note in round 4, with the voice test drawn.

### Problem Statement
The present test needs the dictation key and its permissions, shows nothing while the person speaks and only shows the text after the key is let go. It does not say whether the microphone is loud enough.

### Purpose
A person says one sentence right after allowing the microphone and sees that the app hears them.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root.

```text
$ grep -n 'practicePartial' app/native/sources/native-app/onboarding-view.swift
86:    @State private var practicePartial = ""
204:            _practicePartial = State(initialValue: fixture.practiceTranscript)
1875:        let provisional = isFixture ? (fixture?.practiceTranscript ?? "") : (practicePartial.isEmpty ? practiceTranscript : practicePartial)
2133:            practicePartial = ""
2246:        practicePartial = ""

$ grep -n -A2 'var supportsBufferedLiveTranscription' app/native/sources/native-app/models.swift
371:    var supportsBufferedLiveTranscription: Bool {
372-        Self.parakeetFamily.contains(self) || Self.whisperFamily.contains(self) || Self.bodhanFamily.contains(self)
373-    }

$ grep -n 'nonisolated func makeBufferedTranscriptionSession' -B2 app/native/sources/native-app/transcription-runtime.swift
240-    /// Constructs a preview session over already-loaded models. No microphone,
241-    /// download, cleanup, or durable transcript ownership belongs to this layer.
242:    nonisolated func makeBufferedTranscriptionSession(

$ grep -n -A3 'static func normalizedPowerLevel' app/native/sources/native-app/onboarding-setup-state.swift
929:    static func normalizedPowerLevel(_ power: Float) -> Double {
930-        guard power.isFinite else { return 0 }
931-        return min(max((Double(power) + 60) / 60, 0), 1)
932-    }
```

`practicePartial` is only ever set to empty outside test fixtures, so no words show while a person speaks. A live session exists for Parakeet, Whisper and Bodhan models. It does not cover Apple Speech, which is why its words appear after speaking.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Record from the chosen microphone when the card opens and the permission is given, with no key to hold
- Show the words while the person speaks, with the unfinished end dimmed, and with Apple Speech after speaking
- Show a sentence in the language the model is set to
- Show recording time and a waveform
- Say "Loud enough" and whether the words match the sentence
- Offer a microphone menu, "Skip", "Again" and "That works"

### Out of Scope
- Saving the recording or the text
- Live words with Apple Speech at first, and any test with a hosted model
- Changing the dictation key or the practice test with it, which stays in step 5
- Judging pronunciation or names

### What changes for the person
- Nothing is taken away. The hold the key practice stays and moves to step 5 by phase 027.

### The card, as drawn

"Try saying" with the sentence "“Avery sends the notes to Jordan on Friday.”" and the microphone menu at the right. Then "Recording" with a microphone glyph, the time and the waveform in the recording colour. Then the words, large, with the unfinished end dimmed. Then the checks "Loud enough" and "Checking for a match…". Below a line stand "Pause after speaking. Wait for a match to continue.", "Skip", "Again" and "That works", which is disabled until there is a match. A passed step reads "Voice test passed". The test starts when the step opens and the microphone is allowed, with the recording mark visible. With Apple Speech the card records the same way and shows the words after the pause. A model set to another language shows a sentence in that language and the recognition match uses that sentence.

| State | What the card says | "That works" |
|---|---|---|
| Listening, nothing heard yet | "Recording" and no words | Disabled |
| Too quiet | "Speak a bit louder or move closer" | Disabled |
| Speaking | Live words, "Loud enough" once true | Disabled |
| Pause after speech | "Checking for a match…" | Disabled |
| Match and loud enough | "That matches" | Enabled |
| No match | "That did not match. Try again." | Disabled |
| 10 seconds of silence | "We hear nothing. Check the microphone." | Disabled |
| 20 seconds | Recording stops and the last result stands | As judged |
| No model ready | The download state of step 1 | Disabled |
| No microphone or permission | The reason and the way to step 2 | Disabled |

### When it is good enough

Loud enough: the input level is at least 0.35 on the present 0 to 1 scale for one second in total. Match: after a pause of about one second, at least 6 of the 8 words of the sentence appear in order. Case and punctuation do not count. Both numbers are starting values and are tried with real voices before they are fixed. "Skip" is always there. For a sentence with another number of words the match is three quarters of them in order.

### Decisions of the planner

- Apple Speech is out of scope for live words at first. Its words appear after speaking. Reason: the live session does not cover it.
- 6 of 8 words and the level of 0.35 are starting values, tried with real voices before they are fixed, and "Skip" is always there. Reason: a strict rule must not stop a person with a good microphone.
- The test starts when the step opens and the microphone is allowed, with the recording mark visible. Reason: the drawing shows it running and a person must see that it records.
- A model set to another language gets a sentence in that language. Reason: an English sentence would fail that model.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/voice-test-session.swift` | Create | Capture, live session, level and match, as one object with plain state |
| `app/native/sources/native-app/voice-test-card.swift` | Create | The card |
| `app/native/sources/native-app/onboarding-view.swift` | Modify | Step 3 shows the card |
| `app/native/sources/native-app/onboarding-setup-state.swift` | Modify | Sentence, states and result text |
| `app/native/sources/native-app/controller.swift` | Modify | Give the capture and model to the test and stop it when a meeting starts |
| `app/native/tests/transcriber-tests/voice-test-tests.swift` | Create | Match, level, states, clean up |
| `app/native/tests/transcriber-tests/onboarding-redesign-tests.swift` | Modify | Pictures |
| `app/design-system/README.md` | Modify | Voice test card |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/onboarding-view.swift
app/native/sources/native-app/transcription-runtime.swift
app/native/sources/native-app/buffered-transcription-session.swift
app/native/sources/native-app/dictation-audio-session-manager.swift
app/native/sources/native-app/controller.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-001 | With a model that writes live, words show while the person speaks, committed words in full colour and the unfinished end dimmed. With Apple Speech they show after the pause. | `swift test --package-path app/native --filter VoiceTest` feeds fixture samples through a test session and prints `issues 0`, then a run with a real microphone |
| REQ-002 | "Loud enough" and "That matches" follow the two rules in scope and "That works" is enabled only when both hold. | `--filter VoiceTest` checks quiet, partial, wrong and right inputs and prints `issues 0` |
| REQ-003 | No audio and no text is kept or pasted. The capture stops when the card closes, the window closes, a meeting starts or after 20 seconds, and its temporary file is removed. | `--filter VoiceTest` lists the temporary folder and the store after each way out and prints `issues 0` |
| REQ-004 | The test needs the microphone permission and a model only. It asks for no other permission. | `--filter VoiceTest` prints `issues 0` |
| REQ-005 | "Skip" leaves the step skipped, "Again" starts over and "That works" marks the step "Voice test passed" and opens the next one. | `--filter VoiceTest` prints `issues 0` |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-006 | The test starts when the step opens and the microphone is allowed. The recording mark is visible for as long as the microphone is on. "Skip" is there in every state. | `--filter VoiceTest` prints `issues 0` |
| REQ-007 | A model set to another language gets a sentence in that language. Every language a supported model can be set to has one and automatic shows the English one. | `--filter VoiceTest` walks each language value and prints `issues 0` |
| REQ-008 | Every state of the table in scope shows its text. A device that disappears or a session that fails says so and offers "Again". | `--filter VoiceTest` prints `issues 0` |
| REQ-009 | The microphone menu lists Automatic and the present input devices and sets the dictation microphone. A long device name is cut in the middle and whole in help and VoiceOver. | `--filter VoiceTest` prints `issues 0` |
| REQ-010 | The page follows the window width. Lengths are rem tokens, size ladder steps or named constants of their component. Page lengths use `TranscriberFluidLength`. It holds from the smallest window to 1920 points at 100, 150 and 200 percent. Below the column width the microphone menu drops under the sentence and the three buttons wrap under the hint. | `swift test --package-path app/native --filter VoiceTest` sweeps window widths and prints `issues 0`. `python3 scripts/checks/convention_check.py app` prints `violations=0` |
| REQ-011 | Every control can be reached and used from the keyboard. Tab reaches the menu and the three buttons, Return is "That works" when enabled and Escape is Skip. | `swift test --package-path app/native --filter VoiceTest` prints `issues 0`, then the operator tries it |
| REQ-012 | VoiceOver reads every control with its name, value and state. VoiceOver hears the state and the final result once, not every changing word. The waveform is hidden from it. | Accessibility expectations in `app/native/tests/transcriber-tests/voice-test-tests.swift` print `issues 0`, then one pass with VoiceOver |
| REQ-013 | With Reduce Motion on, the waveform stands still and the recording state is said in words. | `app/native/tests/transcriber-tests/voice-test-tests.swift` checks the reduced motion path and prints `issues 0` |
| REQ-014 | No search, scroll or resize step is slower than before this phase. | `swift test --package-path app/native --filter PerformanceBudgetTests` and `--filter WindowResize` print `issues 0`, with numbers before and after |
| REQ-015 | The picture run holds these states: listening, speaking with a dim tail, too quiet, match, no match, downloading, no microphone and the narrow card. | The screenshot reference run writes one picture per state from `app/native/tests/transcriber-tests/onboarding-redesign-tests.swift` |
| REQ-016 | Documents and the changelog say what was built and nothing more: `app/design-system/README.md`, `app/feature-catalog/app-shell/onboarding.md`, its playbook file and `app/changelog/`. | `python3 scripts/checks/convention_check.py app`, `check_catalog_anchors.py` and `check_playbook_scenarios.py` print no violation and the changelog shape check passes |
| REQ-017 | Blocks the phase: the built page matches its approved drawings `onboarding-2` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 028` prints `RESULT: PASSED` |
| REQ-018 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: A person sees their own words within a few seconds of the step.
- **SC-002**: The test passes only when the app heard the sentence.
- **SC-003**: No file or row is left behind.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | A name in the sentence is heard wrong and a good microphone fails | Medium | Six of eight words are enough |
| Risk | The live session does not cover Apple Speech | Medium | Show its words after the pause |
| Risk | The capture stays open behind a closed card | High | One owner with stop on every way out, tested |
| Dependency | Phase 027 and a downloaded model | High | The card shows the download |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: The first words show without blocking the window, and level updates cost no more than the present waveform.

### Security

- **NFR-S01**: Samples stay in memory or a temporary file and never leave the Mac.

### Reliability

- **NFR-R01**: A crash leaves at most a temporary file that the next start of the test removes.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Bluetooth headset that needs a moment to start.
- Another app holds the microphone.
- The model finishes downloading while the card is open.
- The person speaks another language than the sentence.
- A model set to automatic language.
- A dictation key press during the test, which is ignored by the test capture.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 13/25 | Two new files and small changes |
| Risk | 17/25 | Microphone ownership beside dictation and meetings |
| Research | 11/20 | Live session outside dictation and good enough numbers |
| **Total** | **41/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

None. Each question is settled under Decisions of the planner.
<!-- /ANCHOR:questions -->

---
