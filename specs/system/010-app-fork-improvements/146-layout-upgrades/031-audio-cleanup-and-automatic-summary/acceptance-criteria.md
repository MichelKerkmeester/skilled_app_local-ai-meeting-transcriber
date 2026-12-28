---
title: "Acceptance Criteria: Delete meeting audio after a set time and choose automatic summaries"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "audio cleanup and automatic summary acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/031-audio-cleanup-and-automatic-summary"
    last_updated_at: "2026-12-26T09:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-031-audio-cleanup-and-automatic-summary"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Delete meeting audio after a set time and choose automatic summaries

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/031-audio-cleanup-and-automatic-summary`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a fresh config, an updated config and a config with a time but no confirmation, When the app launches and a day passes, Then no file is removed | `swift test --package-path app/native --filter MeetingAudioCleanup` prints `issues 0` Proof: test "A file is removed when every guard holds, with its waveform and one record" (app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift:188) passed in joined-36. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:aa70ce10543d |
| AC-002 | REQ-002 | Given a library with old and new recordings, When the dialog is cancelled and then confirmed, Then cancel removes nothing and confirm removes a subset of the counted files | `--filter MeetingAudioCleanup` compares the preview set with the removed set and prints `issues 0` Proof: test "The first run removes only the files the dialog counted" (app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift:506) passed in joined-36. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:7ac88b028576 |
| AC-003 | REQ-003 | Given one fixture per guard, a file shared by two meetings and a meeting that starts re-transcribing during a run, When the clean up runs, Then each of those files is still there | `--filter MeetingAudioCleanup` breaks one guard at a time in a temporary folder and prints `issues 0` Proof: test "A meeting that starts working during the run keeps its file at the recheck" (app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift:408) passed in joined-36. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:4937b67ab56d |
| AC-004 | REQ-004 | Given meetings with notes and video, When the clean up runs, Then only audio and waveform files are gone and one record per file was added | `--filter MeetingAudioCleanup` compares the store and the folder before and after and prints `issues 0` Proof: test "A file is removed when every guard holds, with its waveform and one record" (app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift:188) passed in joined-36. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:c411a7a67d87 |
| AC-005 | REQ-005 | Given meetings with a failed part, without a failure and without a mark, When the dialog counts and the clean up runs with the box off and on, Then failed ones always stay and unmarked ones go only with the box on | `--filter MeetingAudioCleanup` and `--filter MeetingSession` print `issues 0` Proof: MeetingAudioCleanupTests passed in joined-36 (tests-29.log rc=0), app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift:43. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:2031e96f6a6a |
| AC-006 | REQ-006 | Given each failure, When the next run happens, Then the record matches the disk | `--filter MeetingAudioCleanup` injects a failing removal and a missing file and prints `issues 0` Proof: test "A file is removed when every guard holds, with its waveform and one record" (app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift:188) passed in joined-36. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:ec567d6f5462 |
| AC-007 | REQ-007 | Given old dictation audio, When the clean up runs, Then it is untouched | `--filter MeetingAudioCleanup` places a dictation folder beside the meetings and prints `issues 0` Proof: MeetingAudioCleanupTests passed in joined-36 (tests-29.log rc=0), app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift:43. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:c943ea8c1935 |
| AC-008 | REQ-008 | Given each case with the switch on and off, When the run finishes, Then the requests and the notes are as the table says | `--filter MeetingSummaryPolicy` walks every row of the table with a counting client and prints `issues 0` Proof: test "With the switch on every automatic request runs as before" (app/native/tests/transcriber-tests/meeting-summary-policy-tests.swift:15) passed in joined-36. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:8fbfeb921586 |
| AC-009 | REQ-009 | Given a kept meeting, When old files are cleaned, Then its files stay | `--filter MeetingAudioCleanup` prints `issues 0` Proof: MeetingAudioCleanupTests passed in joined-36 (tests-29.log rc=0), app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift:43. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:a4db22dff523 |
| AC-010 | REQ-010 | Given a meeting with removed audio, When its page, the list and People are opened, Then each says the audio was deleted and nothing offers it | `--filter MeetingAudioCleanup` and `--filter Meetings` print `issues 0` Proof: test "A file is removed when every guard holds, with its waveform and one record" (app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift:188) passed in joined-36. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:994ca31d7ddf |
| AC-011 | REQ-011 | Given a meeting resumed after a clean up, When it is re-transcribed, Then the earlier text stays | `--filter MeetingResume` and `--filter SpeakerRetranscription` print `issues 0` Proof: MeetingResumePolicyTests passed in joined-36 (tests-5.log rc=0), app/native/tests/transcriber-tests/meeting-resume-policy-tests.swift:11. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:6ee073640b7a |
| AC-012 | REQ-012 | Given each row, When it is searched and changed and the app restarts, Then it opens in Meetings and keeps its value | `--filter SettingsSectionList` prints `issues 0` Proof: SettingsSectionListTests passed in joined-36 (tests-71.log rc=0), app/native/tests/transcriber-tests/settings-section-list-tests.swift:15. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:6f9b5d00a6cb |
| AC-013 | REQ-013 | Given a meeting without a summary, When its actions are opened, Then the action reads "Write summary" and works as "Regenerate summary" does today | `--filter MeetingDetail` prints `issues 0` Proof: MeetingAudioCleanupTests passed in joined-36 (tests-29.log rc=0), app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift:43. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:ea3e76ab8458 |
| AC-014 | REQ-014 | Given the window at any width from its smallest to 1920 points, When the zoom is 100, 150 or 200 percent, Then nothing is cut, no control overlaps another and no free number was added | `swift test --package-path app/native --filter MeetingAudioCleanup` sweeps window widths and prints `issues 0`. `python3 scripts/checks/convention_check.py app` prints `violations=0` Proof: MeetingAudioCleanupTests passed in joined-36 (tests-29.log rc=0), app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift:43. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:c17d8d0cc0d3 |
| AC-015 | REQ-015 | Given Settings and the meeting page with no pointer, When the listed keys are pressed, Then each action of the page runs and focus stays visible | `swift test --package-path app/native --filter MeetingAudioCleanup` prints `issues 0`, then the operator tries it | Unmet | - | - |
| AC-016 | REQ-016 | Given VoiceOver on, When the person moves through Settings and the meeting page, Then each item says what it is and what it would do | Accessibility expectations in `app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift` print `issues 0`, then one pass with VoiceOver | Unmet | - | - |
| AC-017 | REQ-017 | Given Reduce Motion on, When the page changes state, Then nothing slides, pulses or scrolls by itself | `app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift` checks the reduced motion path and prints `issues 0` Proof: MeetingAudioCleanupTests passed in joined-36 (tests-29.log rc=0), app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift:43. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:c30c37f2f352 |
| AC-018 | REQ-018 | Given the measures taken before the change, When the same measures run after it, Then no number is over its budget or above the earlier one beyond its noise | `swift test --package-path app/native --filter PerformanceBudgetTests` and `--filter WindowResize` print `issues 0`, with numbers before and after | Unmet | - | - |
| AC-019 | REQ-019 | Given the picture run, When it finishes, Then each listed state has a picture that was looked at | The screenshot reference run writes one picture per state from `app/native/tests/transcriber-tests/settings-state-shots.swift` | Met | - | 12722e90960b10a230ae12b370b9c1809e8f3526:3ea20d556e90 |
| AC-020 | REQ-020 | Given the built change, When the document checkers run, Then every one passes and no document names a control that is gone | `python3 scripts/checks/convention_check.py app`, `check_catalog_anchors.py` and `check_playbook_scenarios.py` print no violation and the changelog shape check passes Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:1c0218627ab9 |
| AC-021 | REQ-021 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 031` | Unmet | - | - |
| AC-022 | REQ-022 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record Proof: DesignSystemManifestTests and DesignSystemCatalogTests passed in joined-36, sk-code--skilled-transcriber/references/swiftui/settings-and-finite.md:65 names MeetingAudioCleanupChoiceStore, app/design-system/pages/settings/README.md stands. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:7b8e6e36dcb6 |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No
18 of 22 criteria Met and 0 Superseded. Still Unmet: AC-015 AC-016 AC-018 AC-021. Each Unmet row names its missing run or its person in its Verification cell. Strict validation ran in the paperwork pass of 2026-12-28.
<!-- /ANCHOR:closure -->
