---
title: "Feature Specification: The full screen meeting reminder covers every monitor"
description: "The full screen meeting reminder shows one panel per display with the same background and full card, one keyboard owner, shared state and clean monitor changes."
trigger_phrases:
  - "veil every monitor"
  - "full screen reminder all monitors"
  - "meeting reminder every display"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop/010-veil-every-monitor"
    last_updated_at: "2026-12-28T13:55:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the child packet from the lane order of 28 December"
    next_safe_action: "The main session records the order in the parent loop"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149-010"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: The full screen meeting reminder covers every monitor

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
| **Phase** | 10 of 10 |
| **Predecessor** | 009-hide-recording-window |
| **Successor** | None |
| **Handoff Criteria** | One full screen reminder covers every display with working cards, one keyboard owner and clean display changes, proved by tests, a six display sheet and a CPU and drawing measurement |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

**Scope Boundary**: The Meeting now veil, its display set owner, the keyboard rule, dashboard coverage and the display lifecycle. Theme preview in Settings and the connector theme tools do not change. No preview fixture or design tooling work stands here; all such work waits until the end (packet 146 phase 035 and packet 096 hold the record).

**Dependencies**:
- none; it waits for nothing in the parent graph and stands before `version-2`

**Deliverables**:
- One panel per display in the same turn, with the same full card on each
- One owner for the set, with show, hide and covered frames
- Exactly one key panel and one shared state in AppState
- Covered window, outside click and dashboard coverage rules for all veil frames
- Display add, remove, move, resize and no screen recovery
- One sound, one VoiceOver announcement, one timer, moving artwork on the key panel only
- Complete release on hide, tests, sheet and CPU and drawing measurement
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The owner on 28 December, verbatim: "it should overlay all monitors, currently it picks 1 monitor but if you have 6 montiors it should overlay al l6".

### Problem Statement
`MeetingDisplayPanel.activeDisplay` in `design-system/organisms/meeting-now-overlay.swift` picks the display under the pointer and `presentMeetingNowOverlay` in `controller.swift` makes one `meetingNowPanel`. The reminder covers one display only, while the other displays show no veil; keyboard, outside-click, dashboard coverage and the display lifecycle assume one panel and one frame.

### Purpose
A due meeting shows the full screen reminder on every display at the same moment, with the same background, a working full card fitted to each display, one shared state and one keyboard owner, and clean recovery when displays come and go.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ grep -n "activeDisplay\|meetingNowPanel\|presentMeetingNowOverlay" app/native/sources/native-app/design-system/organisms/meeting-now-overlay.swift app/native/sources/native-app/controller.swift
app/native/sources/native-app/design-system/organisms/meeting-now-overlay.swift:1590:    static var activeDisplay: NSScreen? {
app/native/sources/native-app/controller.swift:606:    private var meetingNowPanel: MeetingDisplayPanel?
app/native/sources/native-app/controller.swift:5313:    func presentMeetingNowOverlay(_ candidate: MeetingNowCandidate) -> Bool {
app/native/sources/native-app/controller.swift:5316:              let screen = MeetingDisplayPanel.activeDisplay else { return false }
app/native/sources/native-app/controller.swift:5319:        if meetingNowPanel == nil {
app/native/sources/native-app/controller.swift:5323:            meetingNowPanel = veil
app/native/sources/native-app/controller.swift:5326:        if appears { meetingNowPanel?.setFrame(screen.frame, display: true) }
```
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- **One panel per display:** one panel for every display in `NSScreen.screens`, all shown in the same turn. Mirrored displays count once, as macOS lists them. Every display gets the same background AND the same full card with working buttons, so the owner can answer on the monitor he looks at. Each card fits its own display: size, scale, portrait, small.
- **One owner for the set:** a small type, for example `VeilDisplays`, owns the set and is not more fields in `controller.swift`. The controller asks it to show, hide and which frames it covers. The state behind the cards stays the one in `AppState`: a capture mode chosen on one card shows on all, and any action on any card, or Escape, closes all of them at once.
- **One keyboard owner:** exactly one panel holds the keyboard, the one under the pointer at the start, then the one that was clicked. The panels never fight: when one of the set is key, the others do not take the key back. Tab, Escape and the key gate work on the panel that is key, and Escape is handled once.
- **Covered windows and outside clicks:** the rule that a window on another display keeps the keyboard now counts only for a display without a veil. Judge covered windows against ALL veil frames, not one: `covers`, `VeilKeyboardRule.frame` and `tells`, the outside click reading, `meetingNowPresentationBlockedByDialog` and `updateMeetingNowDashboardCoverage`. An app alert and the macOS password prompt keep the keyboard as today.
- **Display changes while shown:** monitors that come, go, move or change size while the veil is up. A new display gets a veil, a gone one loses it, the others get their new frame. When the display with the keyboard goes, another panel of the set takes the keyboard. No veil may stay behind on a gone display. No screens for a moment (lid closed, sleep) must not crash, and the veil comes back with the first screen while the meeting is still due.
- **Cost:** the moving artwork runs only on the panel with the keyboard. The others draw the same artwork standing still and start moving when they become key. The countdown runs on all. One sound, one VoiceOver announcement, one timer for the whole set. Measure CPU and drawing time with 1 and 6 panels and put both in the report.
- **Release on hide:** hiding frees all panels: views, monitors, observers and timers. A test opens and closes a set of six 200 times and counts what stays.
- **Unchanged:** the theme preview in Settings and the connector theme tools do not change.
- **Tests:** give the set its display frames as a value, so six invented displays (side by side, one above, one portrait, one with a negative origin, two scales) need no real monitor. No test shows a window on the visible screen: use the hidden route the present tests use. Each test fails on the present code: six frames give six panels, act on the third closes all six, one key panel, display added and removed while shown, alert keeps the keyboard, dashboard on any covered display counts as covered.
- **Pictures, opened by you:** one sheet with six displays of different size and shape at the same moment, at 100 and 150 percent, in `live/veil/sheet.png`.
- **Docs:** the sentences "covers the active display" and the like in the component page, layer page, feature catalog, playbook and Settings copy. Changelog lines in the report under "Changelog".
- **Suites:** `MeetingNow|Veil|Overlay|MeetingNotification|SettingsWindow|DesignSystem|Convention`.

### Out of Scope
- Changing the theme preview in Settings or the connector theme tools.
- Changing what the reminder card does to a recording or calendar event.
- Any preview fixture, build tooling or design tooling work; all such work is on hold until after Calendar (packet 146 phase 035 and packet 096 hold the record).
- Testing on real monitors: the set receives its display frames as a value in tests.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| | `app/native/sources/native-app/design-system/organisms/meeting-now-overlay.swift` | Modify | One panel per display, shared card, key state and artwork cost |
| | `app/native/sources/native-app/controller.swift` | Modify | Use the set owner for show, hide and covered frames |
| | `app/native/sources/native-app/veil-keyboard.swift` | Modify | Judge covered windows, outside clicks and frames against all veil frames |
| | `app/native/sources/native-app/veil-displays.swift` | Create | One small owner for the display set, frames and display changes |
| | `app/native/sources/native-app/dashboard-root-view.swift` | Modify | Dashboard coverage counts any covered display |
| | `app/native/sources/native-app/` design system and shared notices | Modify | One sound, one VoiceOver announcement and one timer for the set |
| | `app/native/tests/transcriber-tests/meeting-now-overlay-tests.swift` | Modify | Value frames, six display cases, display changes, leakage and keyboard |
| | `app/design-system/components/organisms/meeting-now-overlay/README.md`, `app/design-system/components/tokens/layer/README.md` | Modify | Component and layer pages say every display, not the active display |
| | `app/feature-catalog/meeting-detection/meeting-now-overlay.md`, `app/manual-testing-playbook/meeting-detection/meeting-now-overlay.md` | Modify | Catalog and playbook say every display |
| | `app/native/sources/native-app/settings-copy.swift`, `settings-section-list.swift` | Modify | Settings copy describes the reminder on every display |
| | `app/design-system/`, `app/feature-catalog/`, `app/manual-testing-playbook/` | Modify | Pictures and wording follow |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/design-system/organisms/meeting-now-overlay.swift
app/native/sources/native-app/controller.swift
app/native/sources/native-app/veil-keyboard.swift
app/native/sources/native-app/veil-displays.swift
app/native/tests/transcriber-tests/meeting-now-overlay-tests.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | One panel per display in `NSScreen.screens`, all shown in the same turn; mirrored displays count once as macOS lists them; every display gets the same background AND the same full card with working buttons; each card fits its own display size, scale, portrait and small size. |
| REQ-002 | One owner for the set (a small type, for example `VeilDisplays`, not more fields in `controller.swift`) handles show, hide and covered frames; state stays one in `AppState`; a capture mode chosen on one card shows on all; any action on any card, or Escape, closes all at once. |
| REQ-003 | Exactly one panel holds the keyboard: the one under the pointer at the start, then the one clicked; panels never take the key back from the key panel; Tab, Escape and the key gate work on the key panel and Escape is handled once. |
| REQ-004 | The rule "a window on another display keeps the keyboard" counts only for a display without a veil; covered windows are judged against ALL veil frames in `covers`, `VeilKeyboardRule.frame` and `tells`, the outside click reading, `meetingNowPresentationBlockedByDialog` and `updateMeetingNowDashboardCoverage`; an app alert and the macOS password prompt keep the keyboard as today. |
| REQ-005 | Monitors that come, go, move or change size while the veil is up: a new display gets a veil, a gone one loses it, the others get their new frame; when the display with the keyboard goes another panel takes it; no veil stays behind on a gone display; no screens for a moment (lid closed, sleep) does not crash and the veil comes back with the first screen while the meeting is still due. |
| REQ-006 | Cost: moving artwork runs only on the panel with the keyboard; other panels draw the same artwork standing still and start moving when they become key; the countdown runs on all; one sound, one VoiceOver announcement and one timer serve the whole set; CPU and drawing time are measured with 1 and 6 panels and both stand in the report. |
| REQ-007 | Hiding frees all panels: views, monitors, observers and timers; a test opens and closes a set of six 200 times and counts what stays. |
| REQ-008 | The theme preview in Settings and the connector theme tools do not change. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-009 | Tests pass display frames as a value: six invented displays side by side, one above, one portrait, one with a negative origin and two scales need no real monitor; no test shows a window on the visible screen and all use the hidden route. |
| REQ-010 | Tests fail on the present code: six frames give six panels, act on the third closes all six, one key panel, display added and removed while shown, alert keeps the keyboard, dashboard on any covered display counts as covered. |
| REQ-011 | One sheet with six displays of different size and shape at the same moment, at 100 and 150 percent, stands in `live/veil/sheet.png` and is opened. |
| REQ-012 | The sentences "covers the active display" and the like in the component page, layer page, feature catalog, playbook and Settings copy are updated, with changelog lines in the report under Changelog. |
| REQ-013 | The suites `MeetingNow|Veil|Overlay|MeetingNotification|SettingsWindow|DesignSystem|Convention` print `issues 0`. |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Six displays of different size and shape each show the same full reminder card with working buttons at the same moment.
- **SC-002**: Exactly one panel is key; acting on any card or pressing Escape closes all of them at once and keeps one shared state.
- **SC-003**: Displays added, removed, moved or resized during the veil update cleanly; no veil stays behind and no-screen periods recover without a crash.
- **SC-004**: Hiding frees every view, monitor, observer and timer; the 200 open and close test leaves nothing behind.
- **SC-005**: One sound, one VoiceOver announcement, one timer; moving artwork only on the key panel; 1 and 6 panel CPU and drawing times stand in the report.
- **SC-006**: `verify_item.py veil` prints PASS, the order suites print `issues 0`, `live/veil/sheet.png` is opened and the docs and changelog lines follow.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Dependency | Existing Meeting now overlay, `veil-keyboard.swift` and `meeting-now-overlay-tests.swift` | New panels can duplicate state or keyboard monitors | One owner type and one shared state; read the four files whole first |
| Risk | Panels fight over the keyboard | High | Exactly one key panel test; others never take the key back |
| Risk | A veil stays behind on a gone display | High | Display remove test and cleanup on hide |
| Risk | Artwork and timers on every panel multiply cost | High | Moving artwork only on key panel, one timer, 1 vs 6 measurement |
| Risk | Display list is empty for a moment | Medium | No-screen test and recovery while meeting is due |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
- **NFR-P01**: With six panels, CPU and drawing time stay bounded and measured beside the one panel case; only the key panel animates.
- **NFR-P02**: One timer serves the whole set and countdown runs on all panels.

### Security
- **NFR-S01**: Appearance and Settings copy reflect every display; no private meeting data leaves the invented fixture.
- **NFR-S02**: No real window appears on the visible screen in tests; tests use only the hidden route.

### Reliability
- **NFR-R01**: Display add, remove, move and resize during the veil leave each display with the right frame and no leaked panel.
- **NFR-R02**: Hiding releases views, monitors, observers and timers; 200 open and close cycles leave nothing behind.
- **NFR-R03**: No screens for a moment never crashes and the veil returns with the first screen while the meeting is due.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty input: no screens for a moment during the veil does not crash and restores when a screen returns while the meeting is still due.
- Maximum input: six invented displays including portrait, negative origin and two scales; each card fits its own display and all show at once.
- Failure path: a covered window on a display with a veil no longer keeps the keyboard, while an app alert and the macOS password prompt still do.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 20/25 | Display set, keyboard, coverage, lifecycle, cost and release |
| Risk | 16/25 | Multi panel focus, display changes and resource release |
| Research | 8/20 | Four named files already implement one display |
| **Total** | **44/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- **Not decided:** the exact owner type name; the order suggests for example `VeilDisplays` and the implementation chooses the final name.
- **Not decided:** the measured CPU and drawing numbers with 1 and 6 panels; the report carries both after the build.
- **Not decided:** whether the sheet of six displays is drawn by a test helper or a harness; it stands at `live/veil/sheet.png` and is opened.
<!-- /ANCHOR:questions -->
