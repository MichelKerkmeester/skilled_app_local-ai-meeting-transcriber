---
title: "Implementation Summary"
description: "Planned only. No two models can be compared yet."
trigger_phrases:
  - "models compare implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/025-models-compare"
    last_updated_at: "2026-12-26T09:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Wrote the packet from the approved drawing and the code"
    next_safe_action: "Answer the open questions, then build after phase 001"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-025-models-compare"
      parent_session_id: null
    completion_pct: 0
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
| **Spec Folder** | 025-models-compare |
| **Completed** | Not completed, planned only |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

No app code. This packet alone was written: `spec.md`, `plan.md`, `tasks.md` and `acceptance-criteria.md`.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

The packet was written from the sources at `52b693e8a` and the approved drawing. No code changed.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Call the pass that returns text, never re-transcribe | The stored meeting stays as it is |
| Order the passes in the run itself | The model gates are per backend and do not order two backends |
| No right or wrong names | There is no true text to check against |
| No count of wrong names. The page counts differing words and marks dictionary names that one text has and the other lacks. | the app cannot know which text is right. |
| A menu on the title picks the meeting. | the drawing shows the title and no other picker. |
| The minute starts at the first minute with speech. | a fixed start can be silent or past the end. |
| Only Meetings gets the comparison first. | the drawing shows it for Meetings and dictation and captions work differently. |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Code paths named in the packet | Read at `52b693e8a` |
| Commands under Measured Behavior | Run at `52b693e8a` |
| Strict validation of this packet | `RESULT: PASSED` |
| Build, tests, measurements and pictures | Not run, nothing is built |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. One minute cannot show how a model does on a whole meeting.
<!-- /ANCHOR:limitations -->

---
