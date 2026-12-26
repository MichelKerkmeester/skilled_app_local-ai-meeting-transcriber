---
title: "Feature Specification: Show the meeting recorder on one line with more on hover"
description: "The meeting recorder is one line with time, sound, Pause and Stop, and hovering shows the title, Open, Mark and Note."
trigger_phrases:
  - "floating recorder"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Show the meeting recorder on one line with more on hover

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 29 of 33 |
| **Predecessor** | 028-first-start-voice-test |
| **Successor** | None |
| **Handoff Criteria** | Last phase, nothing follows |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 29** of the Build the approved page layouts specification.

**Scope Boundary**: The floating recorder of a meeting. Dictation, instruction and Computer Use indicators are not touched.

**Dependencies**:
- Phase 001-shared-page-parts has nothing this surface needs beyond the shared buttons

**Deliverables**:
- A one line meeting recorder under the notch or where it was dragged
- A hover card with title, state, Open, sound, Mark, Note, Pause and Stop
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator chose the one line design for the floating cards on 2026-12-25 and added no note. The drawing was not changed by a later answer. On 2026-12-26 the operator answered a question about the Notch place: "Line, wings optional" ("The line becomes the standard. You can still choose the wings in Settings.").

### Problem Statement
The floating pill of a meeting is 76 by 22 points with discard, sound and stop. It shows no time, no Pause and no title. Pause sits in the hover transcript panel or the menu bar.

### Purpose
A person sees how long the meeting runs and pauses or stops it in one press, and hovers to mark or note a moment without opening the app.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root.

```text
$ git log -1 --format=%h
52b693e8a

$ grep -n 'case .recording:' -A2 app/native/sources/native-app/floating-indicator-controller.swift | grep 'size = NSSize(width: cursorInsertionStopped'
2901-            size = NSSize(width: cursorInsertionStopped ? ceil(textWidth) + 54 : 76, height: 22)

$ grep -n 'meetingDiscardButton = configure\|meetingStopButton = configure\|meetingPauseButton' app/native/sources/native-app/floating-indicator-controller.swift
1906:        meetingDiscardButton = configure(meetingDiscardButton, symbol: hasDictationOverlap ? "xmark" : MeetingDiscardCopy.symbol,
1909:        meetingStopButton = configure(meetingStopButton, symbol: "stop.fill",

$ grep -n 'var showFloatingIndicator\|var indicatorAnchor\|var showMeetingTranscriptOnIndicatorHover' app/native/sources/native-app/models.swift
2231:    var showFloatingIndicator: Bool = false
2234:    var indicatorAnchor: IndicatorAnchor = .midTrailing
2355:    var showMeetingTranscriptOnIndicatorHover: Bool = true

$ sed -n '/enum IndicatorAnchor/,/var label/p' app/native/sources/native-app/models.swift | grep -c 'case '
10

$ grep -n -A2 'Surfaces at actual size do not follow' app/design-system/README.md
200:- Surfaces at actual size do not follow: the notch, the floating notices, the
201-  menu bar and the share card. Sheets, panels, menus and the other zoomed windows
202-  do.
```

There is no pause button on the pill. A person can pick one of ten places, Notch among them, and dragging the pill stores a custom place.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Draw the meeting recorder as one line: recording dot, time, sound, "Pause" and "Stop".
- Draw the hover card: dot, meeting title, "Recording" with the time, "Open", sound, "Mark", "Note", "Pause" and "Stop", with Pause and Stop in the same place in both views.
- Keep the line under the notch or at the chosen or dragged place.
- Let Mark add the time to My notes and Note add one typed line with its time.

### Out of Scope
- Dictation, preparing, transcribing, Quill and Computer Use indicators.
- New places. The ten places and the custom drag stay. The one new setting is the Notch style.
- Following zoom or window width. The recorder stays at actual size.
- A change to how audio is captured, paused or stopped.

### What changes for the person
- The meeting pill grows from a small capsule to a line with time and named Pause and Stop.
- Discard moves from the pill to the context menu of the recorder, Option-click and the menu bar.
- With the Notch place chosen, a meeting shows by default as a line under the notch. The two wings beside the camera stay as a style the person can choose.
- Hovering shows the card. The live transcript opens under the card under the same setting as today.
- A press on the line outside Pause and Stop opens the app. A drag still moves it.
- The title, Mark and Note stay hidden until the pointer is on the recorder.

### Where every function of today lives

| Function today | Place in the new layout |
|---|---|
| Stop on the pill and island | "Stop" on the line and card |
| Pause in the transcript panel, island and menu bar | "Pause" on the line and card, also where it is today |
| Discard on the pill and island | Context menu, Option-click and menu bar, with the same confirmation |
| Live transcript panel, copy, hide, capture mode, model row, warnings | Under the hover card when the transcript setting is on |
| Capture mode and recording source when the transcript setting is off | Context menu of the recorder |
| Open meeting notes | "Open" on the card |
| Island press that opens the app home | A press on the line, outside its buttons |
| Two wings beside the camera | Notch style "Wings", a choice in settings |
| Meeting notices and warnings on the pill | Shown on the line as today |
| Dictation during a meeting with Finish and Cancel | Unchanged overlap form |
| Drag to move, ten places, custom place | Unchanged |

### Sizes

The drawing is a 1120 point frame. The build uses these roles and steps, never the drawn number.

| Part | Role or step |
|---|---|
| Line and card width, drawn 416 | One named constant of the recorder in points |
| Line height, drawn 48, and card | From control height regular 28 and its insets |
| Pause, Stop, Open, Mark, Note | Control height regular, 28, through `TranscriberTheme.fixed` |
| Title, time, state line | Headline 14, headline 14, caption 12 |
| Card padding, gap between controls | `spacing16`, `spacing8` |
| Card corner, line shape | Panel 12, capsule |
| Sound bars | The present waveform drawing |

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/meeting-recorder-view.swift` | Create | The line and the card |
| `app/native/sources/native-app/floating-indicator-controller.swift` | Modify | Frame, hover, drag and places of the meeting recorder |
| `app/native/sources/native-app/notch-indicator-controller.swift` | Modify | A meeting uses the line under the notch |
| `app/native/sources/native-app/floating-meeting-transcript-panel.swift` | Modify | Opens under the card |
| `app/native/sources/native-app/controller.swift` | Modify | Title and time providers, Mark and Note |
| `app/native/sources/native-app/models.swift` | Modify | The stored Notch style |
| `app/native/sources/native-app/settings-definitions.swift` | Modify | The Notch style choice |
| `app/native/sources/native-app/meeting-detail-view.swift` | Modify | Mark and Note go through the open notes editor |
| `app/native/tests/transcriber-tests/floating-recorder-tests.swift` | Create | Frames, hover, actions and notes writes |
| `app/native/tests/transcriber-tests/notch-indicator-tests.swift` | Modify | Meeting island expectations |
| `app/native/tests/transcriber-tests/floating-state-shots.swift` | Modify | Pictures of the states |
| `app/native/tests/transcriber-tests/performance-budget-tests.swift` | Modify | Cost of drawing while recording |
| `app/design-system/README.md` | Modify | The recorder and its actual size |
| `app/changelog/v0.1.1.0.md` | Modify | Release note |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/floating-indicator-controller.swift
app/native/sources/native-app/notch-indicator-controller.swift
app/native/sources/native-app/floating-meeting-transcript-panel.swift
app/native/sources/native-app/controller.swift
app/native/sources/native-app/models.swift
app/native/sources/native-app/settings-definitions.swift
app/native/sources/native-app/meeting-detail-view.swift
app/native/tests/transcriber-tests/notch-indicator-tests.swift
app/native/tests/transcriber-tests/floating-state-shots.swift
app/native/tests/transcriber-tests/performance-budget-tests.swift
app/design-system/README.md
app/changelog/v0.1.1.0.md
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables. A check that names a suite this phase creates runs once that suite exists.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | During a meeting the recorder is one line in this order: red dot, time as minutes and seconds with hours when needed, sound bars, "Pause", "Stop". The time counts without pauses. | swift test --package-path app/native --filter FloatingRecorderTests passes the line cases |
| REQ-002 | "Pause" pauses and reads "Resume". While paused the time stands still, the bars rest and the card reads "Paused". "Stop" stops through the same request as today. One press each. | swift test --package-path app/native --filter FloatingRecorderTests passes the pause and stop cases |
| REQ-003 | With the pointer on the line the card shows: dot, title, "Recording" or "Paused" with the time, "Open", sound bars, "Mark", "Note", "Pause" and "Stop". Pause and Stop stay under the pointer at the same screen place as on the line. The card closes after the pointer leaves, with the present exit delay. | swift test --package-path app/native --filter FloatingRecorderTests passes the hover cases |
| REQ-004 | With the Notch place the line stands under the notch or menu bar by default and a "Notch style" setting with "Line" and "Wings" brings the two wings back. The line stands at the chosen place for every other choice and where it was dragged after a drag, also after a restart and on another screen. | swift test --package-path app/native --filter FloatingRecorderTests passes the placement cases |
| REQ-005 | "Mark" adds the line that Mark this moment adds today to My notes of the running meeting. "Note" opens one field in the card. Return adds its text with the same time prefix. Escape closes the field. An empty field adds nothing. Text typed in an open notes editor is never lost or repeated. | swift test --package-path app/native --filter FloatingRecorderTests and swift test --package-path app/native --filter MeetingMarkMomentTests pass |
| REQ-006 | "Open" on the card opens the notes of the running meeting. A press on the line outside its buttons opens the app and a drag does not. Only these and the note field take keyboard focus from another app. | swift test --package-path app/native --filter FloatingRecorderTests passes the focus cases |
| REQ-007 | The recorder stays at actual size. It does not follow zoom or the fluid scale, which replaces the fluid requirement for this surface. The rule stands in `app/design-system/README.md`: "Surfaces at actual size do not follow: the notch, the floating notices, the menu bar and the share card." and "The menu bar menu, the notch, the floating indicators, the floating transcript panel and the permission guides stay at 100 percent." Its host sets `transcriberZoomExempt` and it reads `TranscriberTheme.fixed`. | swift test --package-path app/native --filter FloatingRecorderTests passes the zoom cases |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-008 | A long title ends in an ellipsis on one line with the full title as a tooltip. A meeting with no title shows the name the app gives it. While starting the line says so without moving bars. | swift test --package-path app/native --filter FloatingRecorderTests passes the title and starting cases |
| REQ-009 | On a screen narrower than the recorder plus its margins, the sound bars shrink first. Dot, time, Pause and Stop never leave. | swift test --package-path app/native --filter FloatingRecorderTests passes the narrow screen case |
| REQ-010 | Every row of "Where every function of today lives" works. | swift test --package-path app/native --filter FloatingRecorderTests and swift test --package-path app/native --filter NotchIndicatorTests pass |
| REQ-011 | Keyboard: The recorder takes no key until its field or the Open button is used. In the card Tab walks Open, Mark, Note, Pause and Stop, Return acts and Escape closes. Every action stays in the menu bar and in Command-Shift-M on the meeting page. | swift test --package-path app/native --filter FloatingRecorderTests passes the keyboard cases |
| REQ-012 | VoiceOver: The line reads "Meeting recording" with the time. Buttons read "Pause meeting" or "Resume meeting", "Stop meeting recording", "Mark this moment" and "Add note". The dot is not read. | swift test --package-path app/native --filter FloatingRecorderTests passes the accessibility cases |
| REQ-013 | Reduce Motion: the card opens without growing and the bars step without sliding. | swift test --package-path app/native --filter FloatingRecorderTests passes the Reduce Motion case |
| REQ-014 | No search, scroll or resize step on the recorder is slower than before. The numbers before and after stand in `implementation-summary.md`. | swift test --package-path app/native --filter PerformanceBudgetTests passes and prints the numbers |
| REQ-015 | The picture run draws these states: line, card, paused, note field, notice on the line, under the notch. | TRANSCRIBER_SCREENSHOT_RENDER=1 TRANSCRIBER_SCREENSHOT_ROOT=<folder outside the tree> swift test --package-path app/native --filter ScreenshotReferenceRenderTests writes one picture per state |
| REQ-016 | Documents and changelog describe the recorder as built: the design system README, the meeting recording feature catalog, its playbook and the changelog. | python3 scripts/checks/convention_check.py app prints `violations=0` and every named document is read against the app |
| REQ-017 | Blocks the phase: the built page matches its approved drawings `floating-1` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 029` prints `RESULT: PASSED` |
| REQ-018 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Time, Pause and Stop are visible without hovering.
- **SC-002**: A moment can be marked or noted without leaving the app in front.
- **SC-003**: No other indicator changes its look.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | Mark or Note overwrite text the person is typing in the notes | High | One write path: the open editor when there is one, the stored notes otherwise, with a test for each |
| Risk | The one controller serves dictation and meetings and a change leaks | High | The meeting view is its own file and the notch and floating suites run |
| Risk | A wider pill covers what a person works on | Medium | It can be dragged and keeps its place |
| Risk | Drawing time and bars each second costs more while recording | Medium | Only the time and bars redraw and the budget is measured |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: Each second only the time redraws. The bars draw as today.
- **NFR-P02**: No window resize happens while the time changes.

### Security

- **NFR-S01**: Titles and typed notes stay on this Mac.
- **NFR-S02**: Private mode and screen sharing behave as today.

### Reliability

- **NFR-R01**: A lost screen moves the recorder to a visible place, as today.
- **NFR-R02**: A failed note save keeps the typed text in the field and says so.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- A meeting longer than ten hours shows hours, minutes and seconds.
- The recorder is dragged while the card is open: the card closes and the line follows.
- Near the bottom or right edge the card opens upward or leftward and stays on screen.
- Dictation starts during a meeting: the present overlap form shows and the card closes.
- The meeting stops while the note field holds text: the text is added before the recorder leaves.
- With "show floating indicator" off the recorder appears during a meeting as the pill does today.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 17/25 | A new view in a large controller and the notch |
| Risk | 18/25 | Recording controls and notes writes |
| Research | 9/20 | Focus and hover in a panel that does not activate |
| **Total** | **44/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None.

### Decisions of the planner

- The line is the standard with the Notch place and the wings stay a choice in Settings. Reason: the operator answered on 2026-12-26: "Line, wings optional" ("The line becomes the standard. You can still choose the wings in Settings.").
- Discard in the context menu, Option-click and the menu bar is enough. Reason: a button that throws a recording away does not belong beside Stop.
- Note is a field in the card. Reason: a note can be typed without leaving the app in front.
- The card has Open and a press on the line still opens the app. Reason: opening stays one press away, as on the island today.
- The transcript under the card keeps the setting of today. Reason: a person who turned it on or off keeps that choice.
<!-- /ANCHOR:questions -->

---
