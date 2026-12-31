---
title: "Implementation Summary"
description: "Phase 007 delivered: every way the app reaches outside its throwaway home has one choke point in bot mode, answering with a recorded stand-in or a plain refusal, proven by 27 tests, a real session and a clean release search."
trigger_phrases:
  - "safety stand ins implementation summary"
importance_tier: "normal"
contextType: "general"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/158-cli-app-usage/007-safety-stand-ins"
    last_updated_at: "2026-12-30T19:20:54Z"
    last_updated_by: "worker"
    recent_action: "Phase 007 delivered and ticked with measured proof"
    next_safe_action: "Owner closes the phase; phase 003 starts"
    blockers: []
    key_files:
      - "app/native/sources/native-app/bot-safety.swift"
      - "app/native/sources/native-app/controller-external-services.swift"
      - "app/native/tests/transcriber-tests/bot-safety-tests.swift"
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "lane-drive-007-safety-stand-ins"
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
| **Spec Folder** | 007-safety-stand-ins |
| **Completed** | 2026-12-30 (brought forward before phases 003-006, parent transition rule 5) |
| **Level** | 2 |
| **Implementation commits** | `e8dc8a61c` .. `28caf6c72` on `layout-drive` (final build `runs/drive/bot19`, COMMIT `28caf6c72…`) |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

Every way the app can reach outside its throwaway home now has one choke point in bot mode, and
each answers with a recorded stand-in (`would open https://…`) or a plain refusal, proven by
tests that never touch the real microphone, clipboard, Keychain, network or a visible window.

- **Controller service factory** (`controller-external-services.swift`): before any stored
  controller property initializes, Debug's active session selects stand-ins for calendars
  (one invented event with an invented meeting URL, dated against the session clock), accounts,
  HTTP transport, hooks, auto-export, login items, audio routing and ducking, recorders, model
  options, the indicator, meeting links and Microsoft providers; controller start, meeting
  starts, screen capture and dictation starts refuse with a recorded reason.
- **Process-wide backstops** (`bot-safety.swift`): workspace opens (URL, file, Finder reveal,
  select, open-application), the pasteboard (eight selectors), save panels, alerts and the
  network (URLProtocol) are swizzled before `NSApplication.shared` exists; every selector was
  probed on this macOS to exist and to intercept Swift callers. `Process` is deliberately not
  swizzled — `run()` is a Swift overlay no swizzle reaches — so the shell kind refuses at its
  call sites instead (hook runner, music control, browser automation, sensor monitor, terminal).
- **Click classifier** (`bot-safety.swift`): every click is classified by identifier, label and
  value before any press route is looked for; surveyed kinds get their stand-in or refusal,
  local invented controls stay clickable, and a control with no catalog entry is refused.
- **Keychain** (`credential-vault.swift`): read, write and remove refuse before any `SecItem`
  call while the session is active; the in-memory vault answers instead.
- **Calendar reads** (`calendar-monitor.swift`): every direct EventKit read refuses inside
  `#if DEBUG`; the stand-in reader answers invented calendars and events.
- **Navigation gate** (`bot-mode.swift`): the chat, models and shortcuts destinations refuse
  before they open; local pages stay reachable.
- **Call-site inventory** (`bot-safety-tests.swift`): 230 external call sites catalogued by
  file and line content; the test fails when a new one appears or one disappears.

### Files Changed

| File | Action | Purpose |
|------|--------|---------|
| `app/native/sources/native-app/bot-safety.swift` | Create | Click classifier, gate installation, workspace/pasteboard/panel/alert/network backstops |
| `app/native/sources/native-app/controller-external-services.swift` | Create | The one factory that selects stand-ins before stored properties initialize |
| `app/native/sources/native-app/bot-mode.swift` | Modify | Gate installation before the app object, click classification, navigation refusals, guarded home removal, keep/reopen, sidebar store refusal |
| `app/native/sources/native-app/calendar-monitor.swift` | Modify | Optional store, bot-read refusals, all inside `#if DEBUG` |
| `app/native/sources/native-app/controller.swift` | Modify | Factory defaults for stored services; start/meeting/screen/dictation refusals |
| `app/native/sources/native-app/paste-controller.swift` | Modify | Paste, typeText and copySelectedText refuse before any key event or clipboard call |
| `app/native/sources/native-app/agent-terminal-view.swift` | Modify | Terminal start records the stand-in, no process |
| `app/native/sources/native-app/meeting-hook-runner.swift` | Modify | Hook refuses before a process object exists |
| `app/native/sources/native-app/music-control.swift` | Modify | osascript refuses before a process object exists |
| `app/native/sources/native-app/computer-use-browser-automation.swift` | Modify | Browser automation throws before a process object exists |
| `app/native/sources/native-app/control-center-sensor-attribution-monitor.swift` | Modify | Log-stream process never started |
| `app/native/sources/transcriber-core/credential-vault.swift` | Modify | Keychain read/write/remove refuse before any SecItem call |
| `app/native/sources/transcriber-core/bot-session.swift` | Modify | Safety kinds, event recorder, guarded home remover, keep/reopen/marker keys, token notice documented |
| `app/native/sources/transcriber-cli/bot-command.swift` | Modify | `--app` validation (roots, owner bundle, binary marker), guarded removal on every path, keep/reopen/marker environment |
| `app/native/tests/transcriber-tests/bot-safety-tests.swift` | Create | Suite `BotSafety`: 27 tests, one per kind plus the repair proofs and the call-site inventory |
| `app/native/tests/transcriber-tests/bot-mode-tests.swift` | Modify | Marker fixture, guarded-removal home, core reset |
| `app/native/tests/transcriber-tests/meeting-sharing-ways-out-tests.swift` | Modify | The two bot backstops named in the ways-out table with their reasons |
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

All builds through the lane procedure in the shared pool, all suites through `pool.py` +
`batch.py` with named filters only, the bot copy run only from the lane build folder
`~/Library/Caches/transcriber/layout-drive/spm/test/debug/`, headless, each run checked with the
walk's `CGWindowList` check outside the app (`L/live/drive/bot-window-check.js`).

| Step | Command | Result |
|---|---|---|
| Builds | `pool.py run drive/bot17 -- bash L/lane.sh body drive bot17 - -`, then bot18, bot19 | bot17 passed on try 4 after three repair commits inside the held turns (factory MainActor isolation, init default parameters, one test closure); bot18 and bot19 passed first try; final COMMIT `28caf6c72…` |
| Named suites | `pool.py run drive/joined-drive-10 -- batch.py … 'BotMode\|BotCLI\|BotSafety\|UIInspection\|MeetingSharing\|TranscriberCLITests\|Controller\|CalendarAccount\|CalendarMonitor\|Credential' -` | 26 suites, 507 tests, tests-0..3 all `rc=0 issues=0`, `RESULT PASSED` (also joined-drive-8 and joined-drive-9 on the same code path) |
| Real session | `transcriber-cli bot start --app ./TranscriberApp` from the build folder, then three clicks | `L/live/drive/session-run12/session.log`: Start meeting refused exit 13; Join answered `would open https://invented.invalid/meeting; no browser or workspace call was made`; Terminal answered `would start the terminal or shell for Terminal; no process was started`; external checks 0 windows, no child, no socket, pointer byte-identical, frontmost unchanged; stop removed home, process gone, status rc=9 |
| Release search | `bash L/live/drive/bot-release-search3.sh L/live/drive/release-search3` | 19 marker searches 0 matches in both release binaries; controls behave; rigorous source gate clean over 19 changed files |
| Fail-first evidence | `python3 L/live/drive/fail-first-order3.py` | 9/9 FAIL on the old code (`fail-first-before.txt`), 9/9 PASS after (`fail-first-after.txt`) |
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| One choke point per kind over many small checks | the order's preference; the factory, the swizzle set, the classifier and the call-site guards each cover a whole kind, and the inventory test fails when a new call site bypasses them |
| `Process` is not swizzled | measured on this macOS: `Process.run()` is a Swift overlay that never messages the Objective-C runtime, so the swizzle cannot intercept it (probe: the process really ran); the shell kind refuses at its five call sites instead |
| Every swizzled selector was probed before use | three first-draft selectors (`run`, `open:`, `activateFileViewerSelecting:`) do not exist on this macOS and would have made the gate refuse every session start; the shipped set (`openURL:`, `activateFileViewerSelectingURLs:`, …) was verified to exist and to intercept Swift callers (probe: `NSWorkspace.shared.open` recorded, returned false, nothing opened) |
| Unknown controls refuse by default | the order's rule: until a stand-in exists, the click refuses that control; local invented controls and the sidebar toggle are catalogued as allowed, and `bot navigate` remains the way to change pages |
| The invented calendar event is dated against the session clock | a fixed 2025 date fell outside the day and week the pages show, so no join control was reachable in the real session (measured in session-run11); dated now+1h it appears with its Join control (session-run12) |
| The ways-out table names the two bot backstops | the sharing inventory test flagged `bot-safety.swift` and `controller-external-services.swift`; both matches are Debug-only refusal code, named with their reasons rather than gated |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| `BotSafety` suite (27 tests) inside the named run | PASSED in `runs/joined/joined-drive-10` (and joined-drive-8/9): redirect refusal and proof, guarded remover accepts own home and refuses link/wrong-name/outside-temp/real-library/wrong-token, keep and reopen endings, explicit stop override, `--app` validation with invented files, one choke-point test per kind, workspace/clipboard/panel/alert/network backstops, keychain refusal, factory stand-ins, calendar transport, shell guard, paste guard, call-site guards present, call-site inventory (230 sites) |
| Neighbouring named suites | PASSED: BotMode, BotCLI, UIInspection, all MeetingSharing suites (including the ways-out inventory), TranscriberCLITests, the controller suites, PasteController, CalendarAccountLoop, CalendarMonitorLifecycle, CredentialMigration — 26 suites, 507 tests, rc=0 issues=0 |
| Real session with the three ordered clicks | PASSED: `L/live/drive/session-run12/session.log` (replies quoted above); nothing visible, no process left, no home left |
| Compile-out | PASSED with the same honesty note as phase 002: the stage binary was built by another lane from the un-merged main tree, so the binary search proves the search tells code apart (controls behave) and the rigorous source gate over 19 changed files plus `entriesAreDebugOnly` prove the compile-out; no release build was made |
| Strict validation of this folder | see `tasks.md` Verification Summary |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. **Default-deny classification refuses local controls that carry no catalog entry** (sidebar
   page buttons, breadcrumb links, day cells). This is fail-closed per the order; `bot navigate`
   changes pages, and phases 003-006 catalogue the local controls they need as allowed entries.
2. **The stage release binary predates this branch** (built by another lane from the un-merged
   main tree), so the binary marker search proves the search tells code apart, not that this
   branch's binary is clean; the source gate and the suite test carry the compile-out proof.
3. **Builds**: bot17 needed four tries (three repair commits inside the held turns) and the
   ways-out table fix needed one incremental test-target rebuild outside the lane run; bot18 and
   bot19 passed first try. All builds ran through the shared pool, never two of the same code.
4. **Tests that did not run**: every suite outside the named filter, all performance/speed
   suites, the full-package gate (per the order).
5. **The terminal stand-in is proven at the classifier and the call-site guard**; the terminal
   page itself is not reachable through `bot navigate` (no terminal screen in the inspection
   enum), so the real-session click used the sidebar Terminal button.
<!-- /ANCHOR:limitations -->
