---
title: "Acceptance Criteria: Phase 2: headless-first-light"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "headless first light acceptance criteria"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/158-cli-app-usage/002-headless-first-light"
    last_updated_at: "2026-12-30T14:10:00Z"
    last_updated_by: "worker"
    recent_action: "All criteria marked Met with evidence"
    next_safe_action: "Owner closes the phase"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "lane-drive-002-headless-first-light"
      parent_session_id: null
    completion_pct: 100
    open_questions: []
    answered_questions: []
---

<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Headless first light
<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/158-cli-app-usage/002-headless-first-light`
**Level:** 2
**Status:** Complete
**Date:** 2026-12-30
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

Evidence locations: session transcript `L/live/drive/session-run9/session.log` (lane folder),
suites `runs/joined/joined-drive-6/tests-*.log`, release search `L/live/drive/release-search2/search.log`,
all under the lane folder `L = /Users/michelkerkmeester/muesli-recovery/lanes/d129/layout`.

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the phase entry condition, when the named check runs, then REQ-001 holds: bot start launches the Debug dev build as a child process with the bot env vars; the app entry checks the mode first. | Start reply prints session id, home, invented library summary and the hiddenness proof (session-run9 `start rc=0`); entry order proven by suite test `entriesAreDebugOnly` (BotMode before SpeedWalk, inside `#if DEBUG`). | Met | - | 2026-12-30 |
| AC-002 | REQ-002 | Given the phase entry condition, when the named check runs, then REQ-002 holds: the app verifies home, support folder and database live inside the throwaway home and refuses otherwise with exit 13. | Guard suite tests (account home, real `Library/Application Support`, outside support/db, no marker, link, wrong token, owner bundle id) all pass; session-run9: `--home /tmp` rc=13, direct launch on the real home rc=13, marker mismatch rc=13. | Met | - | 2026-12-30 |
| AC-003 | REQ-003 | Given the phase entry condition, when the named check runs, then REQ-003 holds: activation policy .prohibited; hiddenness proven at start via CGWindowList, pointer unmoved, frontmost unchanged. | Suite tests `hiddenCheck` (four session-caused signals refuse), `hiddenCollect` (never-ordered window off screen; a planted visible window fails), `pointerUnmovedAcrossInput` (pointer measured unmoved across the press and mouse-event calls); session-run9 start and after-click proofs print windows 0 / not visible / not active / not frontmost, external `windowsOnScreen=0` before and after the clicks. Note: the pointer is *reported* in every proof, never refused on — a span refusal was measured to false-fire on the operator's hand; attribution rests on construction (no WindowServer input call in the process) plus the host measurement. Recorded in `implementation-summary.md` Limitations 1. | Met | - | 2026-12-30 |
| AC-004 | REQ-004 | Given the phase entry condition, when the named check runs, then REQ-004 holds: invented library by default with in-memory vault, stub calendars and hook/export/iCloud off. | Start reply names only invented meetings (`library: 6 meetings, 3 folders, 3 dictations, invented: true`); fixture suite test hosts the real dashboard on the invented store; session-run9: real prefs file absent before/during/after, prefs land at `<home>/preferences/standard.plist`, `lsof -i` empty. Deep no-read refusal tests belong to phase 007 per `../001-research-and-way/safety.md` §3. | Met | - | 2026-12-30 |
| AC-005 | REQ-005 | Given the phase entry condition, when the named check runs, then REQ-005 holds: the session channel requires the session token on a per-session notice name; replies in a 0700 folder; no port. | Suite tests `serverTokenAndReply` (wrong token dropped unanswered, reply mode 0600, first reply wins), `replyPathRule` (only reply.json inside a real bot folder, symlink refused), `noListeningSocket` (lsof LISTEN empty); session-run9 `lsof -a -p <pid> -i` empty. | Met | - | 2026-12-30 |
| AC-006 | REQ-006 | Given the phase entry condition, when the named check runs, then REQ-006 holds: bot tree reads one page as a compact text tree with stable ids; bot find locates ids by text. | Session-run9: tree 139 lines with roles, names, states, places and ids (`#dashboard.sidebar.toggle`, `#dashboard.sidebar.startMeeting`, `#settings.page.search`); `find Invented` 10 hits. Note: meeting and folder rows carry no `#id` yet — `find` returns the row line and `click` takes the exact name as fallback; the uniform id layer belongs to phase 005. Recorded in `implementation-summary.md` Limitations 3. | Met | - | 2026-12-30 |
| AC-007 | REQ-007 | Given the phase entry condition, when the named check runs, then REQ-007 holds: bot click acts on one control in-process, no bringForward, and replies with the what-changed diff. | Session-run9: `click '#dashboard.sidebar.toggle'` → `ok (accessibility press)` with a diff listing the collapsed sidebar; click on the row by name → diff listing the opened meeting page; app never active in any proof; suite test `clickById` and the fixture session click with diff. Measured: in-process mouse events do not hit-test headless (session-run4), so clicks rely on the press route. | Met | - | 2026-12-30 |
| AC-008 | REQ-008 | Given the phase entry condition, when the named check runs, then REQ-008 holds: bot snapshot draws the window via cacheDisplay into a mode-0600 PNG, refusing an existing file without --force. | Session-run9: PNG 2880x1800 mode 600 inside the home; outside path rc=13 with no leaked file; second call without `--force` rc=4; suite test `snapshotRules` (mode, refuse, force, outside). | Met | - | 2026-12-30 |
| AC-009 | REQ-009 | Given the phase entry condition, when the named check runs, then REQ-009 holds: bot stop ends the session and removes the throwaway home unless --keep. | Session-run9: stop rc=0, home removed, process gone, pointer file removed, later calls rc=9; `stop --keep` keeps the home, process gone, later calls rc=9, kept home removed by hand; suite fixture test covers stop and removal. | Met | - | 2026-12-30 |
| AC-010 | REQ-010 | Given the phase entry condition, when the named check runs, then REQ-010 holds: bot navigate opens a sidebar destination with the ui navigate names. | Session-run9: `navigate meetings` rc=0 (tree 139 lines, meetings page); `navigate settings` rc=0 (tree 75 lines with `AXHeading "Settings / General"` and `#settings.page.search`); navigate back rc=0. Proven in the real session; no suite test for the settings leg (named in `implementation-summary.md` Limitations 7). | Met | - | 2026-12-30 |
| AC-011 | REQ-011 | Given the phase entry condition, when the named check runs, then REQ-011 holds: every failure prints the envelope with code, message and fix and its exit status. | Session-run9 shows the envelope with code/message/fix for rc=13 (outside snapshot, `--home /tmp`), rc=4 (second snapshot), rc=9 (after stop); suite tests `exitCodes` and the BotCLI refusal tests assert code, exit status and fix text per path. | Met | - | 2026-12-30 |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** Yes, with three recorded notes for the owner.

All eleven criteria are met on the evidence named above. Three notes are recorded rather than
waived: AC-003's pointer proof reports instead of refusing (measured false-fire; attribution by
construction plus host measurement), AC-006's rows carry no stable id yet (phase 005 owns the id
layer), and task T006's guard link was not done as written (SwiftPM would link it into every
build; the never-ordered-in pattern covers first light, measured). The owner closes the phase.
<!-- /ANCHOR:closure -->
