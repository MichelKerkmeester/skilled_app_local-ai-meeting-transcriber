---
title: "Acceptance Criteria: Phase 17: Dictations feed"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived or superseded by a decision record."
trigger_phrases:
  - "dictations feed acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/017-dictations-feed"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Open rows stay Unmet for the reasons in the closure"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-017-dictations-feed"
      parent_session_id: null
    completion_pct: 85
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Phase 17: Dictations feed

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/017-dictations-feed`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given short and very long texts, When drawn, Then every word shows and the columns align | `ActivityRowTests` and the picture run print `issues 0` | Met | - | ActivityRowTests passed in joined-36 tests-11.log, activity-list-layout-tests.swift:86, pictures stand in app/design-system/pages/dictations/screenshots/ |
| AC-002 | REQ-002 | Given each row of the table, When tried, Then it works | The activity and dictation suites print `issues 0` | Met | - | 2026-12-26 lane run-4 |
| AC-003 | REQ-003 | Given 120 dictations over two days, When the first page loads, Then each heading counts the whole day | `DictationStoreTests` prints `issues 0` | Met | - | 2026-12-26 lane run-4 |
| AC-004 | REQ-004 | Given one dictation with sound and one older, When drawn, Then only the first has Play | `ActivityRowTests` and `ActivityActionTests` print `issues 0` | Met | - | ActivityRowTests passed in joined-36 tests-11.log and ActivityActionTests in tests-8.log |
| AC-005 | REQ-005 | Given a hosted text model and no yes yet, When Improve is pressed, Then the provider is named and nothing is sent | `ActivityActionTests` prints `issues 0` with a fake generator | Met | - | 2026-12-26 lane run-4 |
| AC-006 | REQ-006 | Given a dictation, When Into a note is pressed, Then one unfiled note with that text opens and the dictation remains | `ActivityActionTests` and `DictationStoreTests` print `issues 0` with a store of their own | Met | - | 2026-12-26 lane run-4 |
| AC-007 | REQ-007 | Given a selection of words and then none, When Command C is pressed, Then the right text is on the clipboard | `ActivityKeyTests` prints `issues 0` | Met | - | 2026-12-26 lane run-4 |
| AC-008 | REQ-008 | Given a feed, When arrows are used, Then one entry holds the actions | `ActivityKeyTests` prints `issues 0` | Met | - | 2026-12-26 lane run-4 |
| AC-009 | REQ-009 | Given a chosen entry, When read, Then each part is spoken | `ActivityActionTests` prints `issues 0`, tried with VoiceOver | Unmet | - | - |
| AC-010 | REQ-010 | Given Reduce Motion, When a row is chosen, Then no animation runs | `ActivityRowTests` prints `issues 0` | Met | - | ActivityRowTests passed in joined-36 tests-11.log |
| AC-011 | REQ-011 | Given each width and zoom step, When drawn, Then the text keeps its least width | `ActivityRowTests` sweeps the widths and prints `issues 0`, pictures at three zoom steps | Unmet | - | - |
| AC-012 | REQ-012 | Given an invented library, When scrolled, Then no measure is higher | `PerformanceBudgetTests` prints `issues 0` with the numbers before and after | Unmet | - | - |
| AC-013 | REQ-013 | Given each state, When drawn, Then it matches today | `ActivityRowTests` and the picture run print `issues 0` | Met | - | ActivityRowTests passed in joined-36 tests-11.log, ScreenshotPictureHostTests passed in tests-59.log, pictures 15-dictations-feed.png and 16-dictations-empty.png stand |
| AC-014 | REQ-016 | Given each path, When a dictation ends, Then its file exists or the row has no Play | `DictationAudioStoreTests` prints `issues 0` in a temporary folder | Met | - | 2026-12-26 lane run-4 |
| AC-015 | REQ-017 | Given sound of 10 days, When 7 days is chosen and confirmed, Then only newer files stay | `DictationAudioStoreTests` and the settings suites print `issues 0` | Met | - | 2026-12-26 lane run-4 |
| AC-016 | REQ-018 | Given a deleted dictation, When clean up runs, Then no file is left | `DictationAudioStoreTests` prints `issues 0` with a clock of its own | Met | - | DictationAudioStoreTests passed in joined-36 tests-19.log, dictation-audio-store-tests.swift:11 |
| AC-017 | REQ-019 | Given private mode, When a dictation ends, Then the folder is unchanged | `DictationAudioStoreTests` prints `issues 0` | Met | - | 2026-12-26 lane run-4 |
| AC-018 | REQ-020 | Given sync and every export, When run, Then no audio is included | A source test prints `issues 0` | Met | - | 2026-12-26 lane run-4 |
| AC-019 | REQ-021 | Given one minute of invented sound, When kept, Then the file is 1920044 bytes | `DictationAudioStoreTests` prints `issues 0` | Met | - | DictationAudioStoreTests passed in joined-36 tests-19.log, test at dictation-audio-store-tests.swift:39 One minute of kept sound is 1920044 bytes |
| AC-020 | REQ-015 | Given an accepted suggestion, When Undo is pressed, Then the first text is back | `DictationStoreTests` and `ActivityActionTests` print `issues 0` with a store of their own | Met | - | 2026-12-26 lane run-4 |
| AC-021 | REQ-014 | Given the documents, When the checkers run, Then they print zero violations | The picture run writes the new names and the checkers print `violations=0` | Met | - | convention, catalog anchor and playbook checkers print violations=0 (run 2026-12-28), pictures stand in app/design-system/pages/dictations/screenshots/ |
| AC-022 | REQ-022 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 017` | Unmet | - | - |
| AC-023 | REQ-023 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Met | - | DesignSystemManifestTests passed in joined-36 tests-4.log, DesignSystemCatalogTests passed in joined-36 tests-1.log |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Paperwork pass, 2026-12-28: ActivityRowTests, ActivityActionTests, ActivityKeyTests, DictationStoreTests and DictationAudioStoreTests passed in joined-36, so the test criteria are Met. AC-009 stays Unmet (VoiceOver try by the operator). AC-011 stays Unmet: zoom pictures of the feed at 150 and 200 percent do not stand in app/design-system/pages/dictations/screenshots/. AC-012 stays Unmet (PerformanceBudgetTests failed in joined-36-speed, its dictations scroll step at 35.2 against a stored 360.0 stands under the limit there). AC-022 stays Unmet (`drawing-check.py check 017` printed no check yet, RESULT: FAILED, and the operator has not answered).
<!-- /ANCHOR:closure -->

---
