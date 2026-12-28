---
title: "Acceptance Criteria: Transcript with rows, speaker choice and a player with lanes"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived or superseded by a decision record."
trigger_phrases:
  - "meeting transcript player acceptance criteria"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/005-meeting-transcript-player"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Open rows stay Unmet for the reasons in the closure"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-005-meeting-transcript-player"
      parent_session_id: null
    completion_pct: 80
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Transcript with rows, speaker choice and a player with lanes

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/005-meeting-transcript-player`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a meeting with times, When a row is played, Then playback starts at its place and the row is chosen | Transcript and play from line tests print `issues 0` | Met | - | TranscriptPlayFromLineTests passed in joined-36 tests-99.log, transcript-play-from-line-tests.swift:11 |
| AC-002 | REQ-002 | Given a chosen speaker, When the page draws, Then only their rows and lane show and the mark restores all | Find tests print `issues 0` | Met | - | TranscriptFindTests passed in joined-36 tests-97.log, transcript-find-tests.swift:10 |
| AC-003 | REQ-003 | Given a scrolled transcript, When the reader is at the end, Then the player still stands at the foot | Layout tests print `issues 0` | Met | - | MeetingPageScrollTests passed in joined-36 tests-112.log, meeting-page-scroll-tests.swift:15 |
| AC-004 | REQ-004 | Given three speakers, When a lane is pressed at its middle, Then playback stands at the middle of the recording | Lane tests print `issues 0` | Met | - | MeetingSpeakerLanesTests passed in joined-36 tests-14.log, meeting-speaker-lanes-tests.swift:10 |
| AC-005 | REQ-005 | Given one chosen speaker, When playback reaches another turn, Then it jumps to the next turn of the chosen one | Lane and playback tests print `issues 0` | Met | - | MeetingSpeakerLanesTests passed in joined-36 tests-14.log and MeetingPlaybackModelTests in tests-117.log |
| AC-006 | REQ-006 | Given the new page, When each line of the loss list is tried, Then the feature is where the spec says | The page and action suites print `issues 0` and the list is walked by hand | Unmet | - | - |
| AC-007 | REQ-007 | Given any window from 520 to 1920 points at 100, 150 or 200 percent, When the page draws, Then nothing is cut, overlaps or leaves the window | A layout sweep test over window widths 520 to 1920 at the three zoom steps prints `issues 0` and `convention_check.py app` prints `violations=0` | Met | - | WindowResizeMeetingPageTests passed in joined-36-speed, convention_check.py prints violations=0 (run 2026-12-28) |
| AC-008 | REQ-008 | Given a file with a 5 second quiet run, When Skip silence is on, Then about 4.5 seconds are passed over | Skip tests print `issues 0` on a made audio file | Met | - | test A quiet run of five seconds passes over four and a half at meeting-speaker-lanes-tests.swift:101 passed in joined-36 tests-14.log |
| AC-009 | REQ-009 | Given 1.25 chosen, When another meeting opens, Then it plays at 1.25 | `meeting-playback-model-tests.swift` prints `issues 0` | Met | - | MeetingPlaybackModelTests passed in joined-36 tests-117.log, meeting-playback-model-tests.swift:13 |
| AC-010 | REQ-010 | Given each case of the edge list, When the page draws, Then it shows the stated form | Tests of each case print `issues 0` | Met | - | meeting-speaker-lanes-tests.swift:66 one speaker and :74 three hour meeting passed in joined-36 tests-14.log, app/design-system/pages/meeting/screenshots/05-transcript-no-recording.png stands |
| AC-011 | REQ-011 | Given the keyboard or VoiceOver alone, When a person uses the page, Then every control is reached, named and worked | Accessibility and key routing tests print `issues 0`, then one pass with VoiceOver by hand | Unmet | - | - |
| AC-012 | REQ-012 | Given Reduce Motion is on, When the page changes, Then nothing slides or animates | A test of the motion choice prints `issues 0` | Met | - | test Reduce Motion turns following scrolls into jumps at meeting-page-tests.swift:954 passed in joined-36 tests-114.log |
| AC-013 | REQ-013 | Given the numbers measured before the change, When the same steps run after it, Then none costs more | `performance-budget-tests.swift` and the window resize suite of the meeting page print `issues 0`, with the numbers before and after in the summary | Unmet | - | - |
| AC-014 | REQ-014 | Given the invented fixtures, When the picture run finishes, Then every listed state has a picture that was looked at | The picture run with `TRANSCRIBER_SCREENSHOT_RENDER` writes one picture per state from `meeting-page-state-shots.swift` | Met | - | f5e9ee2e797a64af11e8a70b7f64e769786831ca |
| AC-015 | REQ-015 | Given the built page, When the checkers run, Then they print zero violations | `check_catalog_anchors.py` and `check_playbook_scenarios.py` print `violations=0` and `check_changelog_shape.py` passes | Unmet | - | - |
| AC-016 | REQ-016 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 005` | Unmet | - | - |
| AC-017 | REQ-017 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Met | - | DesignSystemManifestTests passed in joined-36 tests-4.log, DesignSystemCatalogTests passed in joined-36 tests-1.log |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Paperwork pass, 2026-12-28: the joined run carried the suites. TranscriptPlayFromLineTests, TranscriptFindTests, MeetingSpeakerLanesTests, MeetingPageTests, MeetingPlaybackModelTests and MeetingPageScrollTests passed in joined-36. WindowResizeMeetingPageTests passed in joined-36-speed. AC-006 stays Unmet (the loss list is walked by hand), AC-011 stays Unmet (VoiceOver by hand), AC-013 stays Unmet (PerformanceBudgetTests failed in joined-36-speed), AC-015 stays Unmet (check_changelog_shape.py is not in this tree) and AC-016 stays Unmet (`drawing-check.py check 005` printed no check yet, RESULT: FAILED, and the operator has not answered).
<!-- /ANCHOR:closure -->
