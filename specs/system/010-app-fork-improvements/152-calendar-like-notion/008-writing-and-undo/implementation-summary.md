---
title: "Implementation Summary"
description: "The new Calendar page has one write layer with undo. Nothing calls it until the gate is built."
trigger_phrases:
  - "calendar writing and undo implementation summary"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/152-calendar-like-notion/008-writing-and-undo"
    last_updated_at: "2026-12-29T12:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Built the write layer and ran its suites against fakes"
    next_safe_action: "Build phase 010 on CalendarWriter"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-008-writing-and-undo"
      parent_session_id: null
    completion_pct: 100
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
# Implementation Summary

<!-- SPECKIT_LEVEL: 2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

---

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|---|---|
| **Spec Folder** | 008-writing-and-undo |
| **Completed** | 2026-12-29 |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

`CalendarWriter` makes, changes, moves, deletes and answers events on Google, Outlook and the Mac, and takes the last write back. `TranscriberController.makeCalendarWriter()` builds it. No view calls it yet.

| File | Change |
|---|---|
| `calendar-writer.swift`, `calendar-write-types`, `-capabilities`, `-journal`, `-http`, `-copy` | Created. The layer, its values, the capability table and the words |
| `calendar-write-google.swift`, `-microsoft`, `calendar-mac-writer.swift` | Created. One side per provider |
| `calendar-client.swift` | The draft names guests, repeat, show-as, privacy and reminders |
| `google-calendar-client.swift`, `controller.swift` | A calendar says whether it makes Meet links. `controller.swift` is not in the file list of the spec |
| `calendar-monitor.swift` | The page's range read marks Mac events that can be changed |
| `build_native_app.sh` | The usage sentence says the app also changes events |
| `gate-config.sh`, `run_ci_test_shard.sh` | Four new suites |
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Code and tests together, then a build and the named suites, then a rebuild and the write suites after one wrong test expectation.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| The layer builds its own requests | The Settings event popover keeps its requests and behaviour |
| Undo sends back the raw values read before the write | The parsed event does not hold zones, defaults or guest comments |
| A retry reads first and writes only when the change did not land | Nobody is mailed twice |
| A formatted or Teams description only takes text added at either end | No other edit keeps the formatting and the join block |
| Undo refuses when the event changed since | It would write over that change |
| Changeable Mac events are marked only in the page's range read | Settings would offer an Edit button it cannot serve |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Suites matching `CalendarEdit`, `CalendarWrite`, `CalendarProvider`, `Calendar`, `CalendarScreen`, `Convention`, `DesignSystem` | 31 suites, run `runs/joined/joined-calwrite-b1`. Two failures: the `GMT` expectation, fixed, and a part missing from `components.json` that this phase did not touch |
| `CalendarWrite` suites at `39f19cfb3` | 30 tests passed, run `runs/joined/joined-calwrite-b2` |
| New tests on the old code | They cannot compile there, since the layer did not exist. No red run was made |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. No real account or calendar was tried. The provider trials O1 to O12 are open.
2. The real EventKit store and `makeCalendarWriter()` have no test.
3. The full test suite and `PerformanceBudgetTests` did not run. The app was not installed.
4. The journal lives in memory. Undo of a split series loses nothing of the old series but drops exceptions made in the new one.
5. The popover still has the provider faults D2, D3, D4, D6 and D8 of the provider facts.
<!-- /ANCHOR:limitations -->
