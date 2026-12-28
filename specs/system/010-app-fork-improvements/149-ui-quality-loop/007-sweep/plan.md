---
title: "Implementation Plan: Sweep the whole app area by area until one round is clean"
description: "The plan for sweep: what changes, in which order, and how it is proved."
trigger_phrases:
  - "sweep plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Sweep the whole app area by area until one round is clean

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later, AppKit where the present parts use it |
| **Framework** | The design system of the app |
| **Storage** | None changed; no user data touched |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` and the order filter |

### Overview
Setup pins the child loop and its proof. Implementation runs each area find, refute, repair and check. Verification repeats full rotations until one is clean, runs full test and speed test, and closes.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] The lane worktree is based on `join-1225` and the earlier orders it needs are merged
- [ ] The order and its files are read and the failing tests are written

### Definition of Done
- [ ] All acceptance criteria met
- [ ] The order suites print `issues 0` and `verify_item.py None` prints PASS
- [ ] Pictures at 100 and 150 percent are drawn and looked at
- [ ] `validate.sh --strict --quiet` prints `RESULT: PASSED`
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Rotation loop: find, refute, repair, check per area

### Key Components
- **Rotation contract**: `goal.md` and `loop.md` with the four items repeated over nine areas and cap four rotations, covering the seven rules including rule 7 gray inks and stored Markdown marks.
- **`sweep-proof.py`**: reads the open started row to know the area, then raw finder output, commit footers and test receipts.
- **Evidence store**: `evidence/<area>/find.json`, `refute.json`, `refind.json`.
- **Repairs**: shared parts with failing-first tests and `Fixes: <id>` commit footers.

### Data Flow
The finder measures the area on invented data; Sonnet refutes and joins findings; the builder repairs in the shared part; the main session joins and tests; the finder re-measures the area and a receipt records the neighbour and speed tests.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| | Finder suite | Measures rules | called per area | `find.json` and `refind.json` |
| | Shared parts and pages | Broken rules | repair with failing tests | repair commits and receipts |
| | Loop state and character | Tracks rotation per area | `loop.cjs start`, `record --run` | `sweep-proof.py` |
| | Protected scripts and held-out list | Root of truth | not edited | `loop.cjs check` |
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Follow the ordered tasks in `tasks.md`. It owns the Setup, Implementation and Verification phase checkboxes and task state. Setup pins the child loop and its proof. Implementation runs each area find, refute, repair and check. Verification repeats full rotations until one is clean, runs full test and speed test, and closes.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| | Unit | Area repairs and neighbours, including rule 7 gray ink moves to `textPrimary`, `textRow`, `textTertiary` or `textLabel` by kind and stored Markdown marks removed from visible text | per-area test receipts and finder |
| | Finder | No P0 or P1 left in area, including gray ink and stored Markdown marks | `sweep-proof.py check` |
| | Speed | Limits kept | present speed suites per check |
| | Full | Every suite green and finder stays in full test | full test at close |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| | `006-finder` | Internal | Waits for nothing | Sweep starts after it |
| | Packet 150 `parts-build` | Internal | In the parent graph | Sweep after parts |
| | Shared build slot | External | One line at low priority | Runs wait |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a repair breaks an area or its neighbour, speed leaves its limits, or a state trial loses freshness.
- **Procedure**: roll back the verified unit in the loop log with `rollback`; revert its commit; the evidence stays for the next rotation.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► find ──► refute ──► repair ──► check ──► next area or next rotation ──► close
```
| Phase | Depends On | Blocks |
|---|---|---|
| Setup | 006-finder and parts-build | First rotation |
| Find | Setup | Refute |
| Refute | Find | Repair |
| Repair | Refute | Check |
| Check | Repair | Next area or close |
<!-- /ANCHOR:phase-deps -->

---
