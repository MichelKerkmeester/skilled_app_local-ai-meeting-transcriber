---
title: "Implementation Plan: A test tool that finds interface faults like a person would"
description: "The plan for finder: what changes, in which order, and how it is proved."
trigger_phrases:
  - "finder plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: A test tool that finds interface faults like a person would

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
Setup reads the three probes and designs facts. Implementation adds the modifier, the suite, the twelve checks including rule 7 gray inks and stored Markdown marks, and output. Verification runs the proof on 29f7f2350 and planted faults, measures false finds and time, and writes docs.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] The lane worktree is based on `join-1225` and the earlier orders it needs are merged
- [ ] The order and its files are read and the failing tests are written

### Definition of Done
- [ ] All acceptance criteria met
- [ ] The order suites print `issues 0` and `verify_item.py finder` prints PASS
- [ ] Pictures at 100 and 150 percent are drawn and looked at
- [ ] `validate.sh --strict --quiet` prints `RESULT: PASSED`
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One Debug-only fact layer and a hidden-window suite

### Key Components
- **Fact modifier**: one small modifier on shared parts reports width needed and given, text size, frame, pointer kind, reactive area, role, ink role and row; compiled out of Release.
- **Finder suite `InterfaceFinderTests`**: opens every reachable page, sheet, menu and surface in a hidden window with invented data, runs the twelve checks (including rule 7 gray ink and stored Markdown marks) and writes findings.
- **Findings and exceptions**: `findings.json` and `findings.md` with weights; one cause joined; reasoned exceptions file with stale detection.
- **Probes**: extends `rendered-view-probe.swift`, `meeting-page-probe.swift`, `state-shot-catalog.swift` and `SidebarNameTip.isCut`.

### Data Flow
The finder starts the app hidden with a generated invented library, asks each view for facts only when its flag is on, measures the rules, collects findings with pictures and writes them. A release build compiles the fact branch out.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| | Three probes and `state-shot-catalog.swift` | Existing page probes | extend for facts and reach | finder suite opens every page |
| | Shared parts | No facts | one Debug-only modifier | release build holds none |
| | Finder suite | None | `InterfaceFinderTests` with twelve checks and output | `verify_item.py finder` prints PASS |
| | Finder file | Protected JSON | ten known faults and only hidden count and sha256; the main session holds and runs the hidden list itself | `verify_item.py finder` checks the hidden list sha256 from `FINDER_HIDDEN`; report names count found |
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Follow the ordered tasks in `tasks.md`. It owns the Setup, Implementation and Verification phase checkboxes and task state. Setup reads the three probes and designs facts. Implementation adds the modifier, the suite, the twelve checks including rule 7 gray inks and stored Markdown marks, and output. Verification runs the proof on 29f7f2350 and planted faults, measures false finds and time, and writes docs.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| | Unit | Fact modifier in Debug vs Release, twelve checks including rule 7 gray ink and stored Markdown marks, output schema, exceptions | `InterfaceFinderTests` |
| | Proof | Ten known faults on 29f7f2350 plus six planted faults; the main session runs the hidden eight fault list itself from `FINDER_HIDDEN` | recorded run and report |
| | Time | Full run under ten minutes, a page under one | timed run |
| | Review | Every P1 picture opened and marked true or false, false under one in ten | report section |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| | Existing probes | Internal | In the tree | Extend only these |
| | Hidden held-out list | Internal | Held by the main session; repository has count and sha256 only | Main session runs it itself; builder never reads or searches for it |
| | Shared build slot | External | One line at low priority | Runs wait |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: the finder cannot meet the false-find or time limit, or Debug facts appear in Release.
- **Procedure**: revert the fact modifier and suite commits; the three probes return to their page-probe use.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► fact modifier ──► checks and output ──► proof and time ──► Verification
```
| Phase | Depends On | Blocks |
|---|---|---|
| Setup | join-1225 | Implementation |
| Fact modifier | Setup | Checks |
| Checks and output | Fact modifier | Proof |
| Proof and time | Checks | Verification |
| Verification | Proof | Close |
<!-- /ANCHOR:phase-deps -->

---
