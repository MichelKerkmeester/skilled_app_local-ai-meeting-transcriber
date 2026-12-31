---
title: "Implementation Summary"
description: "Phase 002 delivered: a bot opens the app headless on a throwaway library, reads one page as text, clicks one control by its id, sees what changed, takes a picture and ends the session cleanly."
trigger_phrases:
  - "headless first light implementation summary"
importance_tier: "normal"
contextType: "general"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/158-cli-app-usage/002-headless-first-light"
    last_updated_at: "2026-12-30T14:10:00Z"
    last_updated_by: "worker"
    recent_action: "Phase 002 delivered and ticked with measured proof"
    next_safe_action: "Owner closes the phase; phase 003 starts"
    blockers: []
    key_files:
      - "app/native/sources/native-app/bot-mode.swift"
      - "app/native/sources/transcriber-core/bot-session.swift"
      - "app/native/sources/transcriber-cli/bot-command.swift"
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "lane-drive-002-headless-first-light"
      parent_session_id: null
    completion_pct: 100
    open_questions: []
    answered_questions: []
---

<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Summary
<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|---|---|
| **Spec Folder** | 002-headless-first-light |
| **Completed** | 2026-12-30 |
| **Level** | 2 |
| **Implementation commits** | `4f214d3bb` .. `675e4f3b8` on `layout-drive` (final build `runs/drive/bot16`, COMMIT `675e4f3b8ff0fa54d0a4320b712279041438e77e`) |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

The hidden bot mode of the app itself, Debug builds only, on made-up meetings only. `transcriber-cli bot start` launches the Debug build as a child on a fresh throwaway home with invented meetings; the session never orders a window in, never activates, never takes the front; `bot tree` reads one page as a compact text tree with ids, `bot find` locates text, `bot click` presses one control by its id (or by its name when the row carries no id) and answers with the what-changed diff, `bot snapshot` writes a mode-0600 PNG inside the home only, `bot navigate` opens a sidebar destination, `bot stop` ends the session and removes the home unless `--keep`. When the calling CLI goes away before start or five minutes pass without a command, the session ends itself and removes its folder; no process stays behind.

### Files Changed

| File | Action | Purpose |
|------|--------|---------|
| `app/native/sources/native-app/app-entry.swift` | Modify | Bot mode checked first, inside `#if DEBUG`, before `SpeedWalk` |
| `app/native/sources/native-app/bot-mode.swift` | Create | Guards, invented fixture, never-ordered-in hosting, hiddenness proof, session server, watchdog, click/snapshot/navigate answers |
| `app/native/sources/transcriber-core/bot-session.swift` | Create | Request, reply, tree node, diff and home-guard types |
| `app/native/sources/transcriber-cli/bot-command.swift` | Create | `start`, `status`, `stop`, `tree`, `find`, `click`, `snapshot`, `navigate` |
| `app/native/sources/transcriber-cli/cli.swift` | Modify (extra, reported per CHK-010) | `BotCommand` appended inside `#if DEBUG`; the `bot` group's early return in the library copy refusal, inside `#if DEBUG` |
| `app/native/sources/transcriber-core/meeting-sharing.swift` | Modify (extra, reported per CHK-010) | `case bot` of `MeetingWayOut` and its refuse rule, both inside `#if DEBUG` |
| `app/native/sources/transcriber-core/ui-inspection.swift` | Modify (extra, reported per CHK-010) | `UIRect.number` prints `?` for non-finite or huge values instead of trapping (a degenerate enhanced-tree frame crashed the session once, crash report `TranscriberApp-2026-12-30-135539.ips`) |
| `app/native/sources/native-app/ui-inspection-server.swift` | Modify (extra, reported per CHK-010) | `AXReader.frame` returns nil for non-finite rects, same crash class |
| `app/native/tests/transcriber-tests/bot-mode-tests.swift` | Create | Suite `BotMode`: guards, fixture, hiddenness, channel, tree, click, snapshot, pointer measurement, compile-out |
| `app/native/tests/transcriber-tests/bot-cli-tests.swift` | Create | Suite `BotCLI`: parsing, envelopes, exit codes, home and picture refusals, compile-out gate on the sources |
| `app/native/Package.swift` | **Not changed** | T006 deviation, recorded below |
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

All builds through `lane.sh` (rsync + `swift build --build-tests` in the shared pool), all suites through `pool.py` + `batch.py` with named filters only, the bot copy run only from the lane build folder `~/Library/Caches/transcriber/layout-drive/spm/test/debug/`, headless, each run first checked with the walk's `CGWindowList` check implemented outside the app (`L/live/drive/bot-window-check.js`).

| Step | Command | Result |
|---|---|---|
| Final build | `bash L/lane.sh start drive bot16 - -` then `wait` | `build 1 exit 0`, `COMMIT 675e4f3b8ff0fa54d0a4320b712279041438e77e`, `RESULT PASSED` (earlier runs bot2-bot6 each fixed one error class; bot7-bot15 passed incrementally) |
| Named suites | `python3 pool.py run drive/5-tests -- python3 batch.py ~/Library/Caches/transcriber/layout-drive runs/joined/joined-drive-6 'BotMode\|BotCLI\|MeetingSharing\|IdentityMigration\|TranscriberCLITests\|UIInspection\|PendingDelete' -` | 10 suites, 210 tests, every group `rc=0 issues=0`, `RESULT PASSED` (log: `runs/joined/joined-drive-6/tests-*.log`) |
| Real session | `bash L/live/drive/bot-session-run.sh L/live/drive/session-run9` | every leg rc as wanted; full transcript `L/live/drive/session-run9/session.log` |
| Release search | `bash L/live/drive/bot-release-search.sh L/live/drive/release-search2` | 16 bot-marker searches 0 matches in both release binaries; controls behave; rigorous source gate clean (log: `L/live/drive/release-search2/search.log`) |

The real session (session-run9), shortened: `start` rc=0 with `hidden: windows on screen 0, window visible false, app active false, frontmost is self false, pointer moved true, frontmost unchanged true` (the pointer line is the operator's own hand, see Limitations); external check during the session `windowsOnScreen=0`; `lsof -a -p <pid> -i` empty (no socket, no connection); real `~/Library/Preferences/TranscriberApp.plist` absent before, during and after; `navigate meetings` rc=0; `tree` 139 lines with `#dashboard.sidebar.toggle`, `#dashboard.sidebar.startMeeting`; `find Invented` 10 hits; `click` on the row by name → `ok: click #Invented meeting 1, … (accessibility press)` with a diff listing the opened meeting page; `click '#dashboard.sidebar.toggle'` → `ok … (accessibility press)` with a diff listing the collapsed sidebar; external check after the clicks `windowsOnScreen=0`; `navigate settings` rc=0, tree 75 lines with `AXHeading "Settings / General"` and `#settings.page.search` (the meetings tree is 139 lines); `snapshot` wrote a 2880x1800 PNG mode 600 inside the home; snapshot outside the home rc=13, no file leaked; second snapshot without `--force` rc=4; `stop` rc=0, home removed, process gone, pointer file removed, later calls rc=9; `--home /tmp` rc=13; direct launch with the real home rc=13; marker token mismatch rc=13; an idle session (8 s) ended itself, process gone, home removed; `stop --keep` kept the home, process gone, later calls rc=9, the kept home removed by hand.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|----------|-----|
| Way A: the hidden bot mode in the app itself, Debug only, invented meetings only, no Settings toggle, audit findings to the existing interface finder | the operator's decision of 2026-12-30, recorded in `../spec.md` section 4 and `../001-research-and-way/spec.md` section 7 (commit `6a22b99d9`) |
| Tree reading sets `AXEnhancedUserInterface` on the app | measured: without it a never-ordered SwiftUI window exposes 0 content elements; with it the full tree (139 lines) reads with `isVisible=false`, on screen 0 |
| Click presses headless SwiftUI nodes through their own `accessibilityPerformPress` selector (`BotSessionRunner.pressHeadlessElement`) after the shared reader's routes fail | measured on a never-ordered hosting window: the node casts to no accessibility protocol and lists no action names, yet answers the selector and the press fires the control's action (probe hits 0 → 1); the shared `AXReader` is left untouched |
| The pointer is reported in every proof, never refused on | measured: a refusal across any span false-fires, because the accessibility runtime can make the span long enough for the operator's hand, and no span can attribute a movement to a process whose input is posted in-process and never through the WindowServer; the guarantee is carried by construction (no pointer-moving call exists in the bot sources), by the host test that measures the input calls themselves, and by the external samples in the session transcript; this matches the speed walk's `hiddenSummary` pattern the spec cites |
| Preferences are swizzled to an absolute-path suite inside the session home; `temporaryDirectory` is swizzled into the home after the identity check | measured: cfprefsd ignores `HOME`/`CFFIXED_USER_HOME` (a probe plist leaked to `~/Library/Preferences/` and was removed), and `FileManager.default.temporaryDirectory` ignores `TMPDIR`; after the swizzle the prefs land at `<home>/preferences/standard.plist` and the real prefs file stays absent (session-run9) |
| T006 not done as written: the off-screen guard (`HeadlessPresentation.m`) is not linked into the app for bot mode | SwiftPM links target dependencies unconditionally, so the guard's load-time constructor would swizzle window ordering in every build including Release; the never-ordered-in SpeedWalk window pattern covers tree, click and snapshot headless (measured in session-run9); the transparent order-in for gesture-driven input belongs to phase 003 |
| The launcher-death rule ends the session only before the start reply is written | after start the calling CLI exits normally while the session must stay open between calls; the idle timer governs afterwards (measured: idle session removed itself and its home) |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| `BotMode` + `BotCLI` and the named neighbouring suites through the shared pool (`runs/joined/joined-drive-6`) | PASSED: 10 suites, 210 tests, `rc=0 issues=0` in all four groups; each bot behavior has its test (guards, fixture, hiddenness incl. a planted visible window failing, channel token and reply path, no listening socket, tree/find/click/snapshot/navigate, exit codes, compile-out gate on the sources) |
| Real first-light session from the build folder (`L/live/drive/session-run9/session.log`) | PASSED: every leg above, with the external no-window check before and after the clicks |
| Compile-out: rigorous source scan (no bot reference outside `#if DEBUG` in any changed file) + suite test `entriesAreDebugOnly` + marker search in the existing release binary (`L/live/drive/release-search2/search.log`) | PASSED with one honesty note: the stage binary at `release-1227/stage` was rebuilt on 2026-12-30 14:25 by another lane from the un-merged main tree, which does not carry this branch; the binary search therefore proves the search tells code apart (controls: `TRANSCRIBER_SPEED_MODE` present, Debug-only `SampleLibrary` and `interfaceFact` absent), and the source gate plus the suite test prove the compile-out. No release build was made, per the order |
| Strict validation of this folder | see `tasks.md` Verification Summary |
| Order-3 repairs (2026-12-30, same lane): fail-closed redirects, one guarded home remover, keep/reopen propagation, `--app` validation, token notice documented | PASSED: fail-first script `L/live/drive/fail-first-order3.py` failed all 9 checks on the old code (`fail-first-before.txt`) and passes all 9 after (`fail-first-after.txt`); suite `BotSafety` 27 tests in `runs/joined/joined-drive-10` (redirect refusal and proof, malicious home removal refused, keep/reopen endings, invented executable validation); real sessions `L/live/drive/session-run10` and `session-run12` (stop removes the home through the guarded remover, process gone, pointer file gone) |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. **Pointer attribution across long spans is not measurable.** The start proof of session-run9 prints `pointer moved true` because the operator moved their own pointer during the start (frontmost stayed their app throughout; external samples show the pointer travelling 2244 → 2932 → 2443 while frontmost remained `com.jinghaoshe.qspace`). What is proven: no pointer-moving call exists in the bot sources (grep over `CGWarpMouseCursorPosition`/`CGEventPost`/`CGPostMouseEvent`: none), the input calls themselves move nothing (host test `pointerUnmovedAcrossInput`), and every proof reports the measurement.
2. **In-process mouse events do not hit-test on a never-ordered window** (measured in session-run4: `mouse events at the element's center`, no visible change). Clicks therefore rely on the accessibility press route; the mouse fallback remains for elements with no press action and is unproven headless.
3. **Meeting and folder rows carry no `#id` yet** (measured: the tree shows ids on controls such as `#dashboard.sidebar.toggle` but not on rows). `find` returns the row line and `click` accepts the exact name as fallback; the uniform id layer belongs to phase 005.
4. **Hover, drag, scroll, type, focus ring: not attempted in this phase** (phase 003 owns them). Nothing was measured about them here.
5. **T006 deviation** (guard link) recorded above; the spec's scope bullet is corrected in the same change (CHK-040).
6. **Deep no-read proofs** (no Keychain, calendar, network read of the real home) are construction + measurement here (in-memory vault, stub calendars, config seeded inside the home, `lsof` empty, real prefs absent); the refusal matrix with its own tests belongs to phase 007 per `../001-research-and-way/safety.md` section 3.
7. **Tests that did not run** (CHK-021): every suite outside the named filter (the order allows named suites only), all performance/speed suites (never pulled), and the full-package gate. The settings leg of `navigate` and `stop --keep` are proven in the real session only, not in a suite test.
<!-- /ANCHOR:limitations -->
