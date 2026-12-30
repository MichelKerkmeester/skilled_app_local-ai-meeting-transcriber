---
title: "Implementation Summary"
description: "The head of the new Calendar page offers a visible New event button, proven from the button to a saved event with the stand-in client."
trigger_phrases:
  - "a visible way to make a new event implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/152-calendar-like-notion/013-visible-new-event"
    last_updated_at: "2026-12-30T13:01:23Z"
    last_updated_by: "layout-calnew"
    recent_action: "Ticked the phase with the proof of run joined-calnew-8"
    next_safe_action: "The operator tries the New event button in the installed app"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-calnew-013"
      parent_session_id: null
    completion_pct: 100
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
# Implementation Summary

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|---|---|
| **Spec Folder** | 013-visible-new-event |
| **Completed** | 2026-12-30 |
| **Level** | 1 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

The head of the new Calendar page shows a visible New event button as the page's main action, before Join, Ask and Actions. A wide head shows the word with the key C; a narrower head gives the word up and keeps the notePencil mark with its tooltip. It calls the same `actions.newEvent()` as the key C and the Actions panel. Beside a join button at the narrowest widths the main action gives way with Today, so the view menu and the arrows stay; it stands in Actions and on key C there. At the narrowest width without a join, Today keeps its letter beside the button while the view and the arrows stand in Actions.

| File | Change |
|---|---|
| `calendar-screen-head.swift`, `calendar-screen.swift` | The button at each form of the head, wired to `actions.newEvent()` |
| `calendar-screen-frame-tests.swift` | Button presence, press, narrow tooltip, one row at 1440/1024/760/520 |
| `calendar-screen-new-event-walkthrough-tests.swift` | The whole way with the stand-in client: button, form, title, time, calendar, guests, link, save, error keeps typed, Escape, no write before the yes, no-consent, read-only and no-account states |
| `calendar-screen-new-event-shots.swift`, `state-shot-catalog.swift` | Four pictures: wide, narrow, open form, form without write access |
| `calendar-screen-panel-view.swift` | A draft with no account and no writable calendar shows the way to connect one instead of a form that saves nowhere (repair of this round) |
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Built in the previous round and never built then (the build line was closed). This round merged `join-1225`, built through `lane.sh` and repaired what the first builds and the first test run caught: a main-actor call in the shared remove word, mismatched view branches in the head button, static helpers without `Self` in the walkthrough tests, a String passed as an expect comment, the head falling one form tighter at the narrowest widths (view menu, arrows and Today dropped), and the no-account draft showing an empty form. Each repair is a separate commit.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| The button gives way in `tightJoin` only | The pre-existing test pins the view menu and arrows beside a join button at 452 points; the main action stays on key C and in Actions there, as Today already does |
| Today keeps its letter in `tightest` without a join | The order-1 test pins button and Today together at the narrowest width; the view and the arrows are what move to Actions there |
| The word form appears only when the full form fits | The head gives up words before it cuts one; at 1372 points with column and panel open the folded form shows the mark with its tooltip |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Build through `lane.sh`, run `calnew/8-build` at `815bff61d` | `build 1 exit 0`, `RESULT PASSED`, four pictures drawn |
| Named calendar suites plus the merge-touched store suites, run `joined-calnew-8` | 47 suites, `RESULT PASSED`, no speed groups |
| Month Return case of 004 AC-003 (repair `95ae5e44d`, never run before) | Passed in `joined-calnew-8` |
| Pictures `calendar-screen-newevent-wide/narrow/form/no-write` | Opened and judged: button present with tooltip, one row, nothing cut; whole form with the draft block on the grid; plain no-write words with the way to consent |
| Design-system checks | `issues 0` (the new page stays out of the design-system folder while the preference is off, as its README states) |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. No real account, calendar or network was used; every walk went through the stand-in client.
2. The speed groups did not run in this lane; the joined version runs them.
3. At 1372 points with column and panel open the head is in its folded form, so the button shows as the mark with its tooltip, not the word; the word shows when the full form fits.
4. Beside a join button at the narrowest widths the button leaves the head for Actions and key C, so the view menu and arrows stay.
<!-- /ANCHOR:limitations -->
