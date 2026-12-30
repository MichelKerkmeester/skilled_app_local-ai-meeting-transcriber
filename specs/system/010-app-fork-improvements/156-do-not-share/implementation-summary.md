---
title: "Implementation Summary"
description: "A meeting marked Do not share is refused or asked about on the ways out of the app, and AIs get the rule with its text. Built and tested in its lane, not joined."
trigger_phrases:
  - "do not share implementation summary"
importance_tier: "normal"
contextType: "general"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/156-do-not-share"
    last_updated_at: "2026-12-30T12:00:00Z"
    last_updated_by: "layout-nosh"
    recent_action: "Passed the suites and committed the lane"
    next_safe_action: "Join the lane, then run the manual scenario MUE-278"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-nosh-156"
      parent_session_id: null
    completion_pct: 85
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
| **Spec Folder** | 156-do-not-share |
| **Completed** | 2026-12-30 in the lane. Not joined or installed |
| **Level** | 2 |
| **Status** | In Progress |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

A meeting can be marked Do not share in the Export menu, the Actions panel, the row menu or with `transcriber-cli meetings do-not-share`. Export, the automatic export, the hook, chat answer export and UI inspection refuse. Copies and Show recording ask. The command line, chat, the terminal, the scripts, commands and skills carry the rule.

### Files Changed

| File | Action | Purpose |
|------|--------|---------|
| `app/native/sources/transcriber-core/meeting-sharing.swift` | Created | The mark, the rule and the deciding function |
| `app/native/sources/transcriber-cli/sharing-command.swift` | Created | The mark in answers and the set command |
| `app/native/sources/native-app/meeting-sharing-actions.swift` | Created | Questions, notices, menu item, set and remove |
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

The ways out were mapped first, then the core and the command line, then the app gates and the interface, each in its own commit. The operator judged pictures of the interface twice.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|----------|-----|
| An AI may read a marked meeting | The operator's answer |
| An unreadable mark counts as marked | Nothing leaves when in doubt |
| No action on several meetings in the app | The list has no multiple selection |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|-------|--------|
| Run `joined-nosh-2`, 222 suites | PASS, 3,564 tests |
| Python suites of the skill | PASS |
| Manual scenario MUE-278 | Not run |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. A copy of text selected by hand is not asked about.
2. A program that opens the database file sees everything.
3. The two CloudKit fields are not yet deployed, so sync of the mark between Macs is unproven outside tests.
<!-- /ANCHOR:limitations -->
