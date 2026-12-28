---
title: "Feature Specification: The floating recording window can be hidden during a meeting"
description: "The floating recording window gets three forms (dot, line, card), a hide button and a remembered setting, and keeps warnings and controls reachable while hidden."
trigger_phrases:
  - "hide recording window"
  - "floating recorder dot"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop/009-hide-recording-window"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the child packet from the approved plan and the lane order of 28 December"
    next_safe_action: "The main session records the order in the parent loop"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149-009"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: The floating recording window can be hidden during a meeting

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, operator feedback of 2026-12-28 |
| **Status** | In Progress |
| **Created** | 2026-12-28 |
| **Branch** | `join-1225` |
| **Parent Spec** | ../spec.md |
| **Phase** | 9 of 10 |
| **Predecessor** | 008-rules-and-docs |
| **Successor** | 010-veil-every-monitor |
| **Handoff Criteria** | The recorder hides to a small dot during a meeting from a hide button and a setting, with warnings still shown |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

**Scope Boundary**: The floating meeting recorder window, its dot form, its hide command and setting, the menu bar command and Command-K entry. Dictation and Computer Use indicators do not change.

**Dependencies**:
- The order reads ds-common and ui-rules first; the shared hand pointer comes with 001 in the parent graph

**Deliverables**:
- Three forms dot, line and card with hide and show
- Setting During a meeting (Show window / Small dot), menu bar and Command-K command
- Warnings and automatic stop countdown show while hidden
- Tests, pictures sheet for the owner, docs
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The owner, with a picture of the open recorder card and live transcript over a browser page: "we also need ability to hide status bar thing". Answers of the owner on 28 December: "Button and setting" (a hide button on the window hides it for this meeting, a setting says what every meeting starts with) and "Small red dot" (the window shrinks to a small dot in the same place, moving over it opens the window again).

### Problem Statement
Nothing hides the floating recorder during a meeting: `show_floating_indicator` (Keep visible when idle) only counts at rest and `floating-indicator-controller.swift` shows the recorder for every meeting. The card and live transcript cover the app in front.

### Purpose
During a meeting the recorder can hide to a small dot in the same place, from a button and a remembered setting, while pause, stop, warnings and the transcript stay reachable.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ grep -n "Keep visible when idle\|show_floating_indicator" app/native/sources/native-app/settings-definitions.swift app/native/sources/native-app/floating-indicator-controller.swift | head -3
app/native/sources/native-app/settings-definitions.swift:283:        toggle("show_floating_indicator", "Always show floating indicator", \.showFloatingIndicator) { enabled in
```
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- **Three forms** of the meeting recorder: dot, line, card. The dot is a small round plate in the dark of the recorder with the red mark in it, amber while paused, as the line does. At least 24 points to hit, visible mark smaller; no text, wave or motion beyond the line.
- **Hide:** one quiet icon button with tooltip "Hide recording window" on the card, in the heading row beside Open, and on the line under the pointer. The line keeps Pause and Stop where they are. A right-click on line, card and dot offers "Hide recording window" or "Show recording window". The present arrow of the transcript keeps its meaning.
- **The dot** stands where the window stood: same screen, same anchor, under the notch in the middle of its bottom edge, else on the dragged place. It can be dragged; the place is the window's.
- **Moving over the dot** opens the card as moving over the line does, with the same short delay in and out. Leaving goes back to the dot. The card then shows "Keep shown" with an icon in the place of the hide button: that brings the line back for this meeting. A click on the dot opens the card at once; a pointer that only passes over it does not open it.
- **The live transcript** does not open by itself from the dot. Inside the card one button "Show transcript" opens it; when it was open before hiding it comes back only through that button.
- **While hidden:** a warning (no sound, disk full, lost microphone), a question before a stop and the automatic stop countdown open the card or notice as today and go back to the dot after. Say in the report which were found and tested.
- **Setting:** in Appearance, group Recording indicator: "During a meeting" with "Show window" (default, as today) and "Small dot". It says what a new meeting starts with and changing it during a meeting acts at once. Config key, settings CLI, search words and Actions entry follow the present pattern. The menu bar menu gets "Hide recording window" / "Show recording window" while a meeting records, and Command-K the same.
- **Wings style** beside the camera: with hide on, the wings go and the dot stands under the notch. Dictation, Computer Use and other indicators do not change.
- **VoiceOver and pointer:** the dot is a button "Recording window, hidden" with the time as its value; the keyboard reaches everything through the menu bar and Command-K; Reduce motion has no shrinking animation. Hand pointer over dot and buttons, arrow elsewhere. The panel never takes the focus of the app in front, and the free area round the dot lets clicks through to the app below.
- **Tests that fail on present code:** hiding lasts for this meeting and the next starts from the setting; pause and stop from the hidden state; hover opens and leaving goes back to the dot; the area outside the dot takes no click; a warning shows while hidden; the config key loads and saves.
- **Pictures, opened by you:** dot recording and paused, line with hide button, card with Hide and with Keep shown, on a light and a dark page behind it, under the notch, top right and bottom, Settings row, 100 and 150 percent. Put them side by side in `live/hide/sheet.png` for the owner.
- **Docs:** feature catalog, playbook, settings CLI, component pages, app changelog lines in the report under "Changelog". Suites `Float|Notch|Indicator|Recorder|LiveTranscript|Settings|StatusBar|Menu|DesignSystem|Convention`.

### Out of Scope
- Changing Dictation, Computer Use or other indicators.
- Changing the meaning of the transcript arrow or line Pause and Stop positions.
- A new permanent window or a menu bar-only recorder.
- Look changes outside the recorder, its dot and its setting row.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| | `app/native/sources/native-app/floating-indicator-controller.swift` | Modify | Three forms, dot placement, hover and click, warnings |
| | `app/native/sources/native-app/meeting-recorder-view.swift` | Modify | Hide and Keep shown button, card heading row, layout |
| | `app/native/sources/native-app/notch-indicator-controller.swift` | Modify | Wings and dot under the notch |
| | `app/native/sources/native-app/floating-meeting-transcript-panel.swift` | Modify | Show transcript button; no auto open from dot |
| | `app/native/sources/native-app/settings-definitions.swift`, `settings-section-list.swift` | Modify | During a meeting setting and config key |
| | `app/native/sources/native-app/status-bar-controller.swift`, menu bar and Command-K | Modify | Hide and Show recording window commands |
| | `app/native/sources/transcriber-cli/` settings catalog | Modify | Setting in CLI |
| | `app/native/tests/transcriber-tests/` | Modify | Failing-first tests for hiding, hover, click-through, warnings, config |
| | `app/design-system/`, `app/feature-catalog/`, `app/manual-testing-playbook/`, `app/changelog/` | Modify | Component pages, catalog, playbook, changelog |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/floating-indicator-controller.swift
app/native/sources/native-app/meeting-recorder-view.swift
app/native/sources/native-app/settings-definitions.swift
app/native/sources/native-app/floating-meeting-transcript-panel.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | The meeting recorder has three forms: dot, line and card. The dot is a small round plate in the dark of the recorder with the red mark, amber while paused like the line, at least 24 points to hit with a smaller visible mark, no text, no wave, no motion beyond the line. |
| REQ-002 | One quiet icon button with tooltip Hide recording window sits on the card in the heading row beside Open and on the line under the pointer. The line keeps Pause and Stop where they are. Right-click on line, card and dot offers Hide recording window or Show recording window. The transcript arrow keeps its own meaning. |
| REQ-003 | The dot stands where the window stood: same screen, same anchor, under the notch in the middle of its bottom edge, else on the dragged place. It can be dragged and uses the window's place. |
| REQ-004 | Moving over the dot opens the card as moving over the line does, with the same short delay in and out; leaving returns to the dot. The card then shows Keep shown with an icon in the place of the hide button, bringing the line back for this meeting. A click opens the card at once; a pointer that only passes over does not. |
| REQ-005 | The live transcript does not open by itself from the dot; inside the card one Show transcript button opens it; when open before hiding it returns only through that button. |
| REQ-006 | While hidden, a warning (no sound, disk full, lost microphone), a question before a stop and the automatic stop countdown open the card or notice as today and return to the dot after; the report names which were found and tested. |
| REQ-007 | Appearance, group Recording indicator, has During a meeting with Show window (default, as today) and Small dot; it sets what a new meeting starts with and changing it during a meeting acts at once; config key, settings CLI, search words and Actions entry follow the pattern. The menu bar menu and Command-K get Hide recording window or Show recording window while a meeting records. |
| REQ-008 | With hide on in the wings style beside the camera, the wings go and the dot stands under the notch. Dictation, Computer Use and other indicators do not change. |
| REQ-009 | VoiceOver: the dot is a button Recording window, hidden with the time as value; the keyboard reaches everything through menu bar and Command-K; Reduce motion has no shrinking animation. Hand over dot and buttons, arrow elsewhere; the panel never takes focus from the app in front; the free area round the dot lets clicks through to the app below. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-010 | Tests that fail on present code cover: hiding lasts for this meeting and the next starts from the setting, pause and stop from hidden, hover opens and leave returns to dot, the area outside the dot takes no click, a warning shows while hidden, the config key loads and saves. |
| REQ-011 | Pictures of dot recording and paused, line with hide button, card with Hide and Keep shown, on light and dark pages, under notch, top right and bottom, Settings row at 100 and 150 percent are put side by side in `live/hide/sheet.png` and opened. |
| REQ-012 | Feature catalog, playbook, settings CLI, component pages and app changelog lines in the report under Changelog follow. |
| REQ-013 | The suites `Float|Notch|Indicator|Recorder|LiveTranscript|Settings|StatusBar|Menu|DesignSystem|Convention` print `issues 0`. |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: During a meeting the recorder hides to the dot from the card or line button, the setting, menu bar and Command-K; the next meeting starts from the setting.
- **SC-002**: Moving over the dot opens the card and leaving returns to the dot; a click opens at once; the area outside the dot takes no click.
- **SC-003**: Pause and stop work from hidden state; warnings, a stop question and the automatic countdown show and return to the dot; the live transcript opens only through its button.
- **SC-004**: `verify_item.py hide` prints PASS, suites print `issues 0`, `live/hide/sheet.png` is read, and docs check.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Dependency | Shared hand pointer of 001 | Dot and buttons lack the hand | Parent graph puts hide after menus |
| Dependency | The recorder touches notch, status bar, settings and transcript | A clash in shared windows | Small edits in named files and join one at a time |
| Risk | A hidden warning never appears | High | Tests for no sound, disk full, lost microphone, stop question and countdown |
| Risk | Clicks on a transparent area reach the app or block it | High | Hit-test test outside the dot takes no click and free area passes through |
| Risk | The dot takes focus from the app in front | Medium | Panel never becomes key; test focus |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
- **NFR-P01**: The dot has no wave and no motion beyond the line; Reduce motion has no shrinking animation.
- **NFR-P02**: Hover in and out keeps the same short delay as the line.

### Security
- **NFR-S01**: Dictation, Computer Use and other indicators do not change.
- **NFR-S02**: A hidden live transcript does not open by itself; private content stays hidden.

### Reliability
- **NFR-R01**: Pause and stop work from the hidden state and the next meeting starts from the setting.
- **NFR-R02**: Changing the setting during a meeting acts at once; config key loads and saves.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty input: a meeting with no warning and no transcript stays on the dot.
- Maximum input: the dot sits under the notch, top right or bottom and drags to a new place; at 150 percent it still hits at least 24 points.
- Failure path: a warning, a stop question or the automatic countdown shows while hidden and returns to the dot; a click outside the dot passes through.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 18/25 | Recorder three forms, hide command, setting, warnings and docs |
| Risk | 15/25 | Window level, focus, hit testing, warnings |
| Research | 7/20 | Owner answers and seven files named in the order |
| **Total** | **40/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- **Not decided:** which warnings were found and tested; the report names each of the three and the stop question and countdown.
- **Not decided:** whether the pointer passing over the dot opens the card at once is handled by the hover delay only; a moving pointer does not open by a click rule, tested.
- **Not decided:** the changelog wording for a person; lines stand in the report under Changelog for the main session to file.
<!-- /ANCHOR:questions -->

---
