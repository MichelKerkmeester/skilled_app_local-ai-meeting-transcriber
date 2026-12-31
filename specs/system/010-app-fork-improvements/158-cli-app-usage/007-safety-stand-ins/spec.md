---
title: "Feature Specification: Phase 7: safety and stand-ins"
description: "The refusal matrix proven with tests: throwaway default, the real library word per call, Do not share, no recording/mic/calendar/mail/ClickUp/Notion/network/keys, stand-ins, no foreign driver, nothing ships switched on."
trigger_phrases:
  - "safety stand-ins"
  - "phase 7 safety stand-ins"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Phase 7: safety and stand-ins

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | Complete (implemented 2026-12-30, brought forward before phases 003-006) |
| **Created** | 2026-12-30 |
| **Branch** | `layout-drive` |
| **Parent Spec** | ../spec.md |
| **Phase** | 7 of 8 |
| **Predecessor** | 006-pictures-page-audit |
| **Successor** | 008-coverage-docs-rehearsal |
| **Handoff Criteria** | Every rule of `001-research-and-way/safety.md` has a test that proves the refusal or the stand-in, and the Release build contains no bot code |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** 002-006 (the commands whose refusals are tested). **Owner:** reads the refusal
matrix and decides the real-library question (parent open question 2). **Worker:** writes the
stand-ins and the refusal tests.
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
Phases 002-006 each carried safety requirements, but no phase proved the negative cases: that the
real library is unreachable, that a foreign program cannot drive the session, that recording,
network and keys are refused, and that what ships contains no bot mode.

### Purpose
Prove the safety design of `001-research-and-way/safety.md` with tests, and build the stand-ins
that answer instead of each refused action.

<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Implemented and measured on 2026-12-30, lane drive, final build `runs/drive/bot19` (COMMIT
`28caf6c72…`), suites `runs/joined/joined-drive-10`, transcript
`L/live/drive/session-run12/session.log`, release search `L/live/drive/release-search3`:

```text
suites   26 suites, 507 tests, tests-0..3 all rc=0 issues=0, RESULT PASSED
click    Start meeting -> safety_refused exit 13:
         "Starting a meeting or recording is refused in bot mode; no recorder or microphone was started."
click    Join (invented calendar event) -> ok: would open https://invented.invalid/meeting;
         no browser or workspace call was made
click    Terminal -> ok: would start the terminal or shell for Terminal; no process was started
external windowsOnScreen=0 during and after; no child process; no listening socket;
         pointer byte-identical before and after; frontmost unchanged (Figma)
stop     rc=0, home removed through the guarded remover, process gone, status after rc=9
release  19 marker searches 0 matches in both binaries; controls 2/0/0; rigorous source gate clean
```

One choke point per kind: the controller service factory (`controller-external-services.swift`)
selects recorded stand-ins before any stored controller property initializes; process-wide
backstops swizzle workspace opens, the pasteboard, save panels, alerts and the network
(`bot-safety.swift`, every selector probed on this macOS to exist and to intercept Swift
callers); a click classifier refuses or answers every control before any press; call-site
guards cover what no swizzle can reach (`Process.run` is a Swift overlay, so the hook, music,
browser-automation, sensor and terminal entries refuse at their own call sites); the Keychain
refuses before any `SecItem` call (`credential-vault.swift`). The call-site inventory test
(`BotSafetyTests`) lists 230 external call sites and fails when a new one appears.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- The refusal matrix, one test per row of `safety.md`:
  - real home, real support folder or real database pointed at by `bot start` or `--home`:
    refused with exit 13 before any read, including a `com.skilled.transcriber.*` bundle copy;
  - the real library with the explicit word absent on the same call: refused with exit 13
    (the word itself is only wired if the operator answers parent open question 2 yes);
  - a marked meeting in the library (planted into a throwaway home): tree, snapshot and input
    refused with exit 12; no command removes the mark;
  - microphone, system audio, screen capture: refused with exit 13; a test asserts no capture
    session is ever created;
  - calendar write: the stand-in refuses; calendar reads return invented events;
  - network of any kind: the gate fails every request with exit 13; summary backends answer from
    an on-device stand-in; model downloads and update checks refused;
  - Keychain: the in-memory vault answers; a test asserts no Keychain call occurs;
  - meeting hook, auto-export, iCloud sync, iPhone bridge, launch at login, update install:
    refused with exit 13;
  - mail, ClickUp, Notion, exports outside the home: refused with exit 13.
- No foreign driver: a request without the session token on the per-session notice is dropped
  unanswered; a test posts one and asserts no reply; a test asserts the bot session cannot be
  aimed at the running app and the running app's `ui` server is untouched.
- Nothing ships switched on: the bot mode compiles out of Release (`#if DEBUG`); a build check
  asserts no bot symbols in the Release binary; the CLI `bot` commands refuse with exit 9 when no
  session exists.
- Hiddenness under load: the proof runs while another app is frontmost and the pointer rests
  elsewhere; a test asserts pointer unmoved and frontmost unchanged across a command batch.
- Stand-ins listed in `../coverage.md` section 5 each get their test.

### Out of Scope
- Docs, catalog entries, the rehearsal script (phase 008).
- Any new visible surface; no Settings toggle (parent open question 4).
- Real-library mode itself (only the refusal is built unless the operator says yes).

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/bot-mode.swift` | Modify | Stand-ins, network gate, token check, compile-out |
| `app/native/sources/transcriber-cli/bot-command.swift` | Modify | Exit 13 paths, real-library word handling |
| `app/native/tests/transcriber-tests/bot-safety-tests.swift` | Create | The refusal matrix, one test per row |
| `app/scripts/` build check | Modify | Release binary contains no bot symbols |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | Every row of the refusal matrix has a test proving the refusal or the stand-in | AC-001: `BotSafetyTests` names one test per `safety.md` row and each passes; each fails when the guard is removed (mutant check) |
| REQ-002 | The real library is unreachable without the explicit word on the same call | AC-002: tests for real home, real support folder, real database and a `com.skilled.transcriber.*` copy all exit 13 before any read |
| REQ-003 | Do not share holds in bot mode | AC-003: a planted marked meeting refuses tree, snapshot and input with exit 12; no command removes the mark |
| REQ-004 | No foreign program can drive the session or the running app | AC-004: a tokenless request gets no reply; the session cannot be aimed at the running app; the running app's `ui` server is untouched |
| REQ-005 | Nothing ships switched on | AC-005: the Release build check finds no bot symbols; the CLI refuses with exit 9 when no session exists |
| REQ-006 | No recording, microphone, calendar write, mail, ClickUp/Notion, network or keys in bot mode | AC-006: each attempt exits 13 with its stand-in named; tests assert no capture session, no network request and no Keychain call occurs |
| REQ-007 | Hiddenness holds while the owner works | AC-007: the proof test runs with another app frontmost and asserts pointer unmoved and frontmost unchanged across a batch |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-008 | Every stand-in names itself in the refusal fix | AC-008: each exit-13 fix names the stand-in that answered instead |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- SC-001: `BotSafetyTests` passes in the gate and every guard has a mutant that fails.
- SC-002: The Release build check passes; the shipped app contains no bot mode.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Risk | A guard is bypassed by a later phase's shortcut | Real data touched | Mutant checks per guard; the safety tests run in every joined round |
| Risk | The network gate misses a path (a framework call that bypasses it) | Data leaves the Mac | The gate sits at the session's URL loading layer; a test plants a request through each known client |
| Dependency | The operator's real-library answer (parent open question 2) | Whether the word is wired | Default: refusal only |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:not-covered -->
## 7. WHAT IS NOT COVERED

- Docs, catalog and playbook entries, the CLI README, the user guide, the rehearsal script,
  packet validation — phase 008.
<!-- /ANCHOR:not-covered -->

---

<!-- ANCHOR:questions -->
## 8. OPEN QUESTIONS

- The real-library word is wired only if the operator answers parent open question 2 yes.
<!-- /ANCHOR:questions -->
