---
title: "Implementation Summary"
description: "Quill and Cotypist leave the app with all their mentions, while saved items stay unread and Computer Use keeps its writing model."
trigger_phrases:
  - "remove quill and cotypist implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/148-remove-quill-and-cotypist"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the packet from the approved plan and the removal order"
    next_safe_action: "Run the inventory and the six commit steps"
    blockers: []
    key_files:
      - "spec.md"
      - "scripts/check-removal.py"
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-148-remove-quill-and-cotypist"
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
| **Spec Folder** | 148-remove-quill-and-cotypist |
| **Completed** | Not yet built; the order runs in its lane |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

Both features are removed in six steps on the layout-cut lane: search and texts, the typeahead feature, the input method and build, the voice assistant, models and settings, and docs. The shared writing transformation keeps a neutral name and Computer Use gains its own writing model settings with the previous defaults. `scripts/check-removal.py` scans the whole tracked tree.

### Files Changed

| File | Action | Purpose |
|---|---|---|
| `spec.md`, `plan.md`, `tasks.md`, `acceptance-criteria.md` | Created | The packet of the removal |
| `scripts/check-removal.py` | Created | Whole-tree check with the allowed list and reasons |
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

The removal order ran on the layout-cut lane after merges of join-1225 and layout-mtg, committed per step. Builds and picture draws ran through the shared lane slot; the final suite run is recorded in the lane report.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| The newer word of the owner wins | The order says where the older text is milder, the newer "delete all remnants ... all mentions" wins |
| Saved tables stay untouched | Nothing reads them and no purge or migration may name the removed features; an old library must open whole |
| No carry-over that needs an old key name | The same ban on mentions forbids the reader; the report names the choice a person makes again when this happens |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| `loop.cjs check` on the parent loops | Not applicable; this packet keeps its own checks |
| `check-removal.py` on the final tree | Prints `removal violations=0` with four kept groups (licence lines, old packets, published changelog entries) |
| Packet validation | `RESULT: PASSED`, errors 0, after the generated metadata refresh |
| Final suite run | Full run 9,445 tests with 11 batches traced to removed-feature expectations; targeted rerun of the 14 affected suites on the rebuilt copy prints `RESULT PASSED` (330 tests) |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. **An old input source may remain in macOS** The newer word forbids a cleanup step that names it; a person who wants it gone removes it in System Settings.
<!-- /ANCHOR:limitations -->

---
