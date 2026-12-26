---
title: "Feature Specification: Transcript with rows, speaker choice and a player with lanes"
description: "The transcript tab gets one row per line, a find field with a speaker choice and a player at the foot with a lane per speaker, skip silence and speed."
trigger_phrases:
  - "meeting transcript player"
  - "speaker lanes player"
  - "skip silence playback"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Transcript with rows, speaker choice and a player with lanes

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | Planned |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 5 of 33 |
| **Predecessor** | 004-meeting-notes-outline |
| **Successor** | 006-calendar-day-view |
| **Handoff Criteria** | The transcript rows and the foot player pass the transcript and playback suites |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 5** of the Build the approved page layouts specification.

**Scope Boundary**: The transcript tab of a finished meeting page and the player at its foot. The live transcript does not change.

**Dependencies**:
- 001-shared-page-parts comes first
- 004 gives the shared title row and tab line and moves the recording off the top of the page

**Deliverables**:
- Rows, find line with speaker choice and player with lanes
- Lane and silence rules with tests
- Pictures and documents
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator picked the transcript layout on 2026-12-25: "Combine a with c". The redrawn page was approved without a note on 2026-12-26.

### Problem Statement
The recording player stands above the tabs and scrolls away from the words. A person cannot see who speaks when, cannot jump to a voice on a timeline and cannot play over silence. The app stores only a start time per line and no end time.

### Purpose
A person reads the lines, chooses a speaker and moves through the recording from a player at the foot that shows who speaks when.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root on 2026-12-26.

```text
$ grep -n 'static let rates' app/native/sources/native-app/meeting-playback-model.swift
15:    static let rates: [Float] = [1, 1.25, 1.5, 2]

$ grep -rn 'Skip silence\|skipSilence\|Show lanes' app/native/sources/native-app | wc -l
       0

$ grep -n 'var minimumSilence\|var silenceThreshold' app/native/sources/native-app/meeting-silence-scanner.swift
29:    var minimumSilence: TimeInterval = 90
31:    var silenceThreshold: Float = 0.01

$ grep -n 'let timestamp: String?\|let speaker: String?\|let text: String' app/native/sources/native-app/meeting-transcript-view.swift | head -3
15:    let timestamp: String?
16:    let speaker: String?
17:    let text: String

$ grep -n 'onSkipBack\|onSkipForward' app/native/sources/native-app/meeting-recording-player-view.swift
488:            onSkipBack: { playback.skip(by: -15) },
489:            onSkipForward: { playback.skip(by: 15) }
```

The speeds, the find field, the speaker menu, playing from a line and following playback exist. Lanes, skip silence and playing one speaker do not. A line holds a start stamp, a speaker label and text. Diarization segments are not kept after transcription, so a lane can only be drawn from line starts: a turn runs until the next line starts. The silence scanner finds quiet runs in an audio file, with a 90 second floor that suits splitting a meeting and is far too long for playback.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- One row per turn with play button, time, face, name and words. The playing row is chosen and shows pause.
- One line with the "Find in transcript" field and the speaker choice "All speakers". A chosen speaker shows as a button with its name and a remove mark.
- A player at the foot: play or pause, current time, lanes or waveform, length, speed, "Skip silence" and "Show lanes" or "Hide lanes".
- Lanes, closed at first and then as the person left them: one per speaker with face, name, talk time and a bar per turn on one clock with a playhead. The page calls the bars turns. A press on a lane jumps there. A press on a name hears only that person.
- With one speaker chosen: only their rows and their lane and playback passes over other turns.

### Out of Scope
- Storing diarization segments from now on. It needs a schema change and leaves old meetings without them.
- Word level highlight. The app stores no word times. The marked words in the drawing are the find match.
- The "Later in the meeting" divider of the drawing, which only marks cut mock text.
- The live transcript and the floating transcript panel.

### What changes for the person
- The player moves from above the tabs to the foot of the transcript page and stays in view while the rows scroll.
- Add to notes leaves the tab line. It stays in the menu of each row and gets a row in the Actions panel.
- Export stays in the title row and in the Actions panel.
- The back and forward 15 second buttons are not drawn. They stay beside play.
- The Space key cap leaves the player. Space still plays and pauses and the play button help names it.
- The match arrows and the "2 of 4" count stay and appear while a search is typed.
- Following playback shows no words in the find line while it follows. Resume following stands at the end of the find line only after the reader scrolls away, and turning following on or off stands in the Actions panel. Corrected 26 December 2026: the approved drawing shows the page without them.
- The context rail stays at the right of the transcript page. Corrected 26 December 2026: the approved drawing shows the page without them.
- Edit transcript, split recording, speaker naming from a row and the part chooser of a resumed meeting stay.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/meeting-transcript-view.swift` | Modify | Find line, speaker button, only one speaker, rows |
| `app/native/sources/native-app/design-system/molecules/transcript-turn.swift` | Modify | Row with play button, face, name and words |
| `app/native/sources/native-app/meeting-recording-player-view.swift` | Modify | Foot player with waveform and toggles |
| `app/native/sources/native-app/design-system/organisms/player-controls.swift` | Modify | Play and skip buttons of the foot player |
| `app/native/sources/native-app/meeting-playback-model.swift` | Modify | Skip silence and play only one speaker |
| `app/native/sources/native-app/meeting-silence-scanner.swift` | Modify | A short floor for playback beside the split floor |
| `app/native/sources/native-app/meeting-detail-view.swift` | Modify | Player at the foot and Add to notes in the Actions panel |
| `app/native/sources/native-app/meeting-speaker-lanes.swift` | Create | Lane spans from turns and the lanes view |
| `app/native/tests/transcriber-tests/meeting-speaker-lanes-tests.swift` | Create | Lane, skip and one speaker rules |
| `app/native/tests/transcriber-tests/meeting-page-state-shots.swift` | Modify | Pictures of the states |
| `app/feature-catalog/meetings-library/transcript-view.md` | Modify | Page description |
| `app/feature-catalog/meetings-library/recording-player.md` | Modify | Player description |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/meeting-transcript-view.swift
app/native/sources/native-app/design-system/molecules/transcript-turn.swift
app/native/sources/native-app/meeting-recording-player-view.swift
app/native/sources/native-app/design-system/organisms/player-controls.swift
app/native/sources/native-app/meeting-playback-model.swift
app/native/sources/native-app/meeting-silence-scanner.swift
app/native/sources/native-app/meeting-detail-view.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | Each turn is one row with a play button, time, face, name and words in that order. The playing row is chosen and shows pause. A press on the button or time plays from there. | Transcript and play from line tests print `issues 0` |
| REQ-002 | One line holds the "Find in transcript" field and the speaker button. "All speakers" lists speakers in order of first speech. A chosen speaker shows its name with a remove mark, and only its rows and lane show. | Find tests print `issues 0` |
| REQ-003 | The player stands at the foot with play or pause, current time, waveform or lanes, length, speed, "Skip silence" and "Show lanes" or "Hide lanes", and stays while rows scroll. | Layout tests print `issues 0` |
| REQ-004 | Lanes are closed at first and the app remembers the choice. Open, each speaker has a lane with face, name, talk time and a bar per turn on one clock. The hint, help text and VoiceOver call the bars turns. A press on a lane seeks there, a press on a name chooses that speaker. | Lane tests print `issues 0` |
| REQ-005 | With a speaker chosen, playback passes over turns of others and the player says "Playing only" the name. | Lane and playback tests print `issues 0` |
| REQ-006 | Every feature of today stays reachable as the loss list says, also edit transcript, split recording, speaker naming, Add to notes and skip back and forward. | The page and action suites print `issues 0` and the list is walked by hand |
| REQ-007 | Fluid scale: the page follows the window width, takes rem tokens, size ladder steps and `TranscriberFluidLength` for page lengths, and holds from the smallest window of 520 by 600 to 1920 points at 100, 150 and 200 percent. Below 480 unzoomed points of column the row takes the compact time and name column, below 288 the name stands above the words, as today. Below 760 the lane labels show the face only and the player wraps its controls onto a second line. | A layout sweep test over window widths 520 to 1920 at the three zoom steps prints `issues 0` and `convention_check.py app` prints `violations=0` |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-008 | Skip silence starts off and the choice is remembered. On, it passes over quiet runs of 2 seconds or more and keeps a quarter second at each end. | Skip tests print `issues 0` on a made audio file |
| REQ-009 | Speed offers 1, 1.25, 1.5 and 2 and the choice survives the next meeting. | `meeting-playback-model-tests.swift` prints `issues 0` |
| REQ-010 | Empty, long and many look as the edge cases say. | Tests of each case print `issues 0` |
| REQ-011 | Keyboard and VoiceOver: Space plays and pauses, Command F reaches the find field, arrows move between lanes, every lane reads the speaker, its turns and the talk time. Each button has a name. | Accessibility and key routing tests print `issues 0`, then one pass with VoiceOver by hand |
| REQ-012 | Reduce Motion: Following playback and seeks from a lane jump without animated scrolling. | A test of the motion choice prints `issues 0` |
| REQ-013 | No search and no scroll is slower than before, and no resize step costs more. | `performance-budget-tests.swift` and the window resize suite of the meeting page print `issues 0`, with the numbers before and after in the summary |
| REQ-014 | The picture run holds these states: lanes open, lanes closed, one speaker chosen, a search with matches, no recording, a narrow window and 200 percent. | The picture run with `TRANSCRIBER_SCREENSHOT_RENDER` writes one picture per state from `meeting-page-state-shots.swift` |
| REQ-015 | Documents and changelog are true: feature catalog, manual testing playbook, design system and the pending entry in `app/changelog/`. | `check_catalog_anchors.py` and `check_playbook_scenarios.py` print `violations=0` and `check_changelog_shape.py` passes |
| REQ-016 | Blocks the phase: the built page matches its approved drawings `transcript-1`, `transcript-2`, `transcript-3` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 005` prints `RESULT: PASSED` |
| REQ-017 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: With lanes open a press on any lane moves playback to that place.
- **SC-002**: With a speaker chosen playback reaches only that speaker turns.
- **SC-003**: The operator plays a real meeting in the next installed version and finds jumps and skipped silence right.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | Lanes built from line starts include pauses and overlaps, so bars are longer than speech | High | The talk time shown beside a lane stays the stored speech time and the page calls the bars turns |
| Risk | Skip silence cuts quiet speech | Medium | Floor of 2 seconds, a quarter second kept at each end and off until the person turns it on |
| Risk | Lanes redraw on every playback tick and slow scrolling | High | Only the playhead observes the clock |
| Dependency | Phase 001 and 004 | High | Built first |
| Dependency | A saved recording | Medium | Without it no player, lanes or skip |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: The silence scan runs off the main thread once per recording and is cached like the waveform.

### Security

- **NFR-S01**: Audio and text stay on the Mac.

### Reliability

- **NFR-R01**: A broken or missing recording shows "Recording unavailable" and keeps rows and find.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- A meeting with no recording shows rows and find only.
- A meeting with one speaker shows one lane.
- Lines without a time have no play button and no lane span.
- An imported recording counts from zero, as the present offsets rule does.
- More than five speakers: the lanes scroll inside the player, which takes at most a third of the page height.
- A long name is cut with a tail ellipsis and its full name is the help text.
- A chosen speaker without matches for the search shows "No matches".
- A turn of several lines wraps under the words and never under the face.
- A meeting of three hours draws one bar per turn and never more bars than the lane has points.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 20/25 | Rows, find line, player and two playback rules |
| Risk | 18/25 | Timing from line starts and speed |
| Research | 10/20 | Silence floor needs a trial |
| **Total** | **48/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None.

### Decisions of the planner

- Lanes come from the starts of lines and the page calls them turns. Reason: the app stores no end time and no segments.
- Lanes are closed at first and the choice is remembered. Reason: the words keep the most room until a person asks for lanes.
- Skip silence starts off with a floor of 2 seconds. Reason: playback must not leave anything out unasked.
- The "Later in the meeting" divider is not built. Reason: it only marks cut mock text.
<!-- /ANCHOR:questions -->

---

