---
title: "Feature Specification: Research and the way to use the app headless"
description: "The operator can choose the way with facts, and the phases after it are ready to build."
trigger_phrases:
  - "research and the way to use the app headless spec"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Research and the way to use the app headless

<!-- SPECKIT_LEVEL: 1 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 1 |
| **Priority** | P1, operator request of 30 December 2026 |
| **Status** | Complete — research delivered 2026-12-30 in lane drive; the operator settled every open question on 2026-12-30 |
| **Created** | 2026-12-30 |
| **Branch** | `layout-drive` |
| **Parent** | `158-cli-app-usage` |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### The operator's words
> Also we need to upgrade cli so that it has proper APP USAGE, headless possibly so a bot can test all features like a human would with cursor

### Problem Statement
Parts of this exist in the tests: pages drawn without a window, a register of menus, pointer reports. Nobody has written down what they can do, or whether they work outside the tests.

### Purpose
The operator can choose the way with facts, and the phases after it are ready to build.

### Results (2026-12-30, lane drive)

- `findings.md` — what exists today and whether a bot can reach it outside the test bundle:
  the `ui` group drives the running real app and takes its focus; the test bundle holds the
  hidden-window probes, the off-screen guard, the menu and right-click registries, the Debug-only
  pointer and cut facts, the screenshot renders and the budget walks; `SpeedWalk` already runs the
  real app executable headless on an invented home with proven guards; `SampleLibrary` and the
  fact layer are Debug-only in app sources.
- `ways-compared.md` — the four ways judged on hover, drag, menus, dialogs, text, focus and the
  hand pointer, with cost, speed and safety. Tally: A (headless app mode) YES=11 PARTIAL=6;
  B (driver process) YES=2 PARTIAL=3 NO=1; C (accessibility against a copy) YES=2 PARTIAL=2 NO=8;
  D (events into the process) YES=1 NO=2 UNKNOWN=1. Recommendation: way A, Debug-only.
- `commands.md` — the `transcriber-cli bot` command design: session lifecycle, the compact tree
  with stable ids, actions on an id with what-changed diffs, wait, pictures, errors with fixes,
  exit codes 0/3/4/9/10/11/12/13/14, JSON, and the three complete examples, run end to end by the
  mock `L/live/drive/proof-protocol.py`.
- `safety.md` — the safety design: throwaway library by default, the real library never without an
  explicit word per call, stand-ins for recording/mic/calendar/mail/ClickUp/Notion/network/keys,
  no foreign driver, hiddenness proven, Do not share held, nothing ships switched on.
- `../coverage.md` — every page, dialog, menu, panel and floating window with the actions a person
  can do there and the phase that makes it testable; phases 002-008 written from it.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

No app code was built or run for this phase. Three proof scripts ran on 2026-12-30 in
`L/live/drive/` (lane drive); none launches the app, opens a window, moves the pointer or reads
the real library:

```text
$ python3 proof-inventory.py    48 checks: 48 PASS, 0 FAIL, 0 UNKNOWN   (file:line evidence per claim)
$ python3 proof-approaches.py   A: YES=11 PARTIAL=6 | B: YES=2 PARTIAL=3 NO=1
                                C: YES=2 PARTIAL=2 NO=8 | D: YES=1 NO=2 UNKNOWN=1
$ python3 proof-protocol.py     All three examples ran end to end on the designed protocol. (exit 0)
```

Outputs kept beside the scripts (`proof-inventory.out`, `proof-approaches.out`,
`proof-protocol.out`). What the scripts cannot settle is marked UNKNOWN in `ways-compared.md`
with its settling check; phases 002-004 rehearse each on a scratch build.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Write down what exists and what it can do — done, `findings.md`
- Compare the ways with small proofs — done, `ways-compared.md` + `proof-approaches.py`
- Design the few commands a bot needs — done, `commands.md` + `proof-protocol.py`
- Write the phases after this one and the list of what each makes testable — done, phases
  002-008 and `../coverage.md`
- The safety design — done, `safety.md`
- One page in plain English for the operator — done, `L/live/drive/overview.md`

### Out of Scope
- App code

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `specs/system/010-app-fork-improvements/158-cli-app-usage/spec.md` | Modify | The phase map after the choice |
| `001-research-and-way/findings.md` | Create | What exists and whether it works outside the tests |
| `001-research-and-way/ways-compared.md` | Create | The four ways, the tally, the recommendation |
| `001-research-and-way/commands.md` | Create | The bot commands and the three examples |
| `001-research-and-way/safety.md` | Create | The safety design |
| `../coverage.md` | Create | The coverage list per surface and phase |
| `002-headless-first-light/` … `008-coverage-docs-rehearsal/` | Create | The build phases |
| `app/native/sources/transcriber-cli/README.md` | Read | What the command line can do today |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria | Status |
|----|-------------|---------------------|--------|
| REQ-001 | Each way is judged on hover, drag, menus, dialogs, text, focus and pointer, with a proof or the word unknown | The comparison names the proof of each row | Met: `ways-compared.md`, every row carries file:line evidence or UNKNOWN + settling check; `proof-approaches.py` output |
| REQ-002 | The safety rules are part of the design: throwaway library by default, no recording, no outside writes, off in what ships | The design states each and how a test will hold it | Met: `safety.md` sections 1-7; phase 007 named as the refusal-matrix proof |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria | Status |
|----|-------------|---------------------|--------|
| REQ-003 | Three complete examples show the commands at work | Rename and take back, drag into a folder, walk every page for faults | Met: `commands.md` examples 1-3, run end to end by `proof-protocol.py` (exit 0) |
| REQ-004 | One page in plain English for the operator | The overview names the decisions with advice | Met: `L/live/drive/overview.md` |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: The operator can say yes or no after one page of reading — `L/live/drive/overview.md`
  names the way, the phases, the risks and each decision with advice.
- **SC-002**: Every claim in the phase's documents carries a file:line citation from the proof
  runs, or is marked UNKNOWN with its settling check.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Risk | The driver could become a way for another program into the real app | Private meetings leak | No door into the running app, a separate process on its own library, per-session token, Debug-only compile-out (`safety.md` section 4) |
| Risk | A bot copy inside an .app bundle counts as "packaged" and reaches for the real support folder | Real library touched | The home guard redirects explicitly; it must not rely on `isPackagedProcess` (`paths.swift:47`, `safety.md` section 1) |
| Risk | Hover, drag and focus-ring behavior under a never-active app differs from a person's | Tests prove the wrong thing | Each is marked UNKNOWN with its settling check; phases 002-004 rehearse on a scratch build before any claim |
| Dependency | The operator picks the way before 002 writes code | Phases wait | Settled 2026-12-30: way A, Debug-only; see section 7 |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:questions -->
## 7. OPEN QUESTIONS

Settled by the operator on 30 December 2026, in person, before any code of phase 002 was written:

1. **Way A** — the hidden bot mode in the app itself, in Debug builds only (as recommended).
2. **Made-up meetings only** — the bot works on invented meetings; there is no option for the real library.
3. **Debug-only in the app** — the mode compiles out of Release builds (as recommended).
4. **No toggle in Settings** — the env-var launch gate stays; no visible surface is added.
5. **The existing interface finder** (packet 149's loop) receives what the audit finds; this packet only lists.
<!-- /ANCHOR:questions -->
