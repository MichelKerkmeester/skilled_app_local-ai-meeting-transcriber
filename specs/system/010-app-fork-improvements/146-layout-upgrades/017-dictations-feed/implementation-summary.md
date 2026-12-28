---
title: "Implementation Summary"
description: "Planned only. The page still lists one line per dictation."
trigger_phrases:
  - "dictations feed implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/017-dictations-feed"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "VoiceOver try, zoom pictures, budget rerun and drawing review stay open"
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
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
# Implementation Summary

<!-- SPECKIT_LEVEL: 2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

---

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|---|---|
| **Spec Folder** | 017-dictations-feed |
| **Completed** | Built. Open: the VoiceOver try (AC-009), zoom pictures (AC-011), the budget rerun (AC-012), the drawing review and operator answer (AC-022, T022, T023) |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

The Dictations feed. Every dictation stands in full in one grid of time, app, text, words, Play with its length and Copy, grouped by day with headings that count the dictations and words of the day in the store. The newest entry is chosen at first. The chosen entry offers Improve, Into a note, Show original and Undo. Improve asks a model on this Mac by default and asks before a hosted provider, with the proposal in the notes suggestion card. Accept replaces the text and keeps the spoken text in the new original_text column. Into a note makes a note-only meeting and opens it. Command C copies the chosen entry when no words are selected, and the bar names Copy text with Command C.

The sound of each new dictation is kept as one WAV file per dictation in the Dictation Sound folder, private to the account and left out of backups, on the standard path, the streaming path and a recovered retry. Play works from the row, the chosen entry and the detail. The Keep dictation sound setting in Local storage offers Off, 1, 7, 30 and 90 days, starts at 7 days, shows about 1.9 MB a minute and the size kept, and deletes the kept sound. Clean up runs at launch, once a day, after a sync and on a shorter setting, and only ever removes the numeric sound files this feature made. Private mode keeps no sound.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

The packet was written from the sources at `89cbdfb1f`, the approved drawing of the page and the notes of the operator. No code changed.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Keep the sound and offer Play | The answer of the operator on 2026-12-26 |
| 7 days by default | A week to check a dictation at a small size |
| WAV as recorded | No conversion work |
| Improve on this Mac by default | Data stays on this Mac unless the person chose otherwise |
| Accept replaces with undo | The better text is the one kept and nothing is lost |
| Own feed row | The activity feed keeps its lines |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Present behaviour | The commands of the Measured Behavior section of `spec.md`, run at planning time |
| Strict validation of this packet | `RESULT: PASSED` |
| Lane run-4 build | Passed after the alert and URL fixes (build 3 exit 0) |
| Lane run-4 suites | DictationStore, Activity and audio suites ran. Four issues: a miscounted word total in a new test, the feed form at 520 points, the size text locale, and two test compile slips fixed after the run |
| Performance budget (run-4) | Passed, 0 failures. Scroll the dictations feed by 600 points: 317.9 million instructions and 58.1 ms. Stored budget now 360 |
| Base budget (002/base) | Scroll the list by 600 points: 189.0 stored, 192.6 measured in the base log. The feed step is new, so it has no before number |
| Pictures (run-4) | dictations-1 drawn at 1120x660 scale100 beside the approved drawing and looked at. Two repairs followed: the time column was too narrow for its sample and the words hid at the 1120 width, so the time column grew and the regular form starts lower |
| Checkers | Convention violations=0. Catalog anchors violations=0 after the line update. Playbook violations=0 |
| Final committed run | Pending at the time of this commit. Its numbers go into the report beside this packet, not here |
| Drawing loop | Rounds are empty in drawing-check.json. A builder accepts no difference and judges no view. The differences that should stay stand in proposed.json beside the report |
| Operator try in the running app | Open. The operator answer and tries stay open for the next installed version |
<!-- /ANCHOR:verification -->

---

Paperwork pass, 2026-12-28: the activity and dictation suites passed in joined-36. Zoom pictures of the feed do not stand in app/design-system/pages/dictations/screenshots/. PerformanceBudgetTests failed in joined-36-speed on the list scroll and Terminal steps. `drawing-check.py check 017` printed no check yet, RESULT: FAILED.

Strict validation, paperwork pass 2026-12-28: `validate.sh --strict --quiet` prints RESULT: PASSED after repair-derived.

<!-- ANCHOR:limitations -->
## Known Limitations

1. A streaming dictation cancelled mid-take keeps no sound. Its text still saves as before.
2. VoiceOver was not tried with a reader. The labels for Play, Stop, Copy, Improve and Into a note stand in the tests and the row reads as one element.
3. Pulling the page, hovering and the keys were not tried in the running app. A picture proves none of them.
4. The second-note confirmation is remembered for the session only. A restart forgets that a dictation already became a note.
<!-- /ANCHOR:limitations -->

---
