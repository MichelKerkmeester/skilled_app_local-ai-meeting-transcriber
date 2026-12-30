---
title: "Feature Specification: Phase 6: pictures and the page audit"
description: "Pictures of a window, an element and before/after pairs, and the audit walk that lists every control without a name, without a hand pointer, or cut off."
trigger_phrases:
  - "pictures page audit"
  - "phase 6 pictures page audit"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Phase 6: pictures and the page audit

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | Planned |
| **Created** | 2026-12-30 |
| **Branch** | `layout-drive` |
| **Parent Spec** | ../spec.md |
| **Phase** | 6 of 8 |
| **Predecessor** | 005-ids-tree-diffs |
| **Successor** | 007-safety-stand-ins |
| **Handoff Criteria** | A bot takes pictures of any window or element and runs the audit walk over every page, listing each control without a name, hand pointer or cut text |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** 005 (stable ids, uniform tree). **Owner:** looks at the audit findings on the
invented library. **Worker:** writes the picture commands and the audit walk.
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
A bot that cannot see cannot judge a layout. The app already draws its own windows into PNGs
(`UIInspector.snapshot`), and the interface finder (packet 149) already measures the seven rules
with the Debug facts — but neither is reachable by a bot command.

### Purpose
`bot snapshot` gains `--element <id>` and before/after pairs; `bot audit [--page <name>|--all]`
walks every page and lists each control without a name (no word and no tooltip), without a hand
pointer (clickable or draggable whose pointer fact is not the hand), or cut off (the cut modifier
reports cut beside free room) — the three checks of the order's third example, productizing the
finder's measurements.

### Measured Behavior

N/A: planning only. Precedents read on 2026-12-30: `UIInspector.snapshot` via `cacheDisplay`
(`ui-inspection-server.swift:320`), private-file writes (`ui-inspection-server.swift`
`writePrivately`), pointer records (`interface-fact.swift:59`), cut records
(`interface-fact.swift:70`), the finder's walk and findings weights
(`app/design-system/guides/interface-finder.md`, packet 149 phase 006).
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- `bot snapshot --out <path.png> [--window <name>] [--element <id>] [--force]` — window or single
  element pictures, mode 0600, existing-file refusal without `--force` (phase 002 rules kept).
- Before/after pairs: `bot snapshot --out <path.png> --pair <before.png>` writes the after picture
  beside the before one so a bot can compare what an action changed visually.
- `bot audit [--page <name> | --all] [--json]` — walks the pages of the coverage list on the
  invented library and lists findings as `page, #id, role, place, fault` with fault one of
  `no-name`, `no-hand`, `cut`; exit 1 when any finding stands, 0 when clean; `--json` prints
  finding objects and the checked count.
- The audit reads the Debug fact layer (pointer records, cut records, interface facts) plus the
  hosted accessibility tree — the finder's own measurements, not new heuristics.
- Findings name the rule they break (the seven interface rules) so a repair can be filed against
  packet 149's loop; this packet repairs nothing.

### Out of Scope
- Repairing findings (packet 149's finder loop owns repairs; parent open question 5).
- The refusal matrix and stand-ins (phase 007); docs, catalog entries, rehearsal (phase 008).
- Picture comparison against committed references (the screenshot render suite keeps that job).

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/bot-mode.swift` | Modify | Element pictures, pairs, the audit walk |
| `app/native/sources/transcriber-cli/bot-command.swift` | Modify | `snapshot --element/--pair`, `audit` |
| `app/native/sources/transcriber-core/bot-session.swift` | Modify | Picture and finding types |
| `app/native/tests/transcriber-tests/bot-audit-tests.swift` | Create | Planted faults of each kind are found; a clean page exits 0 |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | `bot snapshot --element <id>` draws one control; `--pair` writes a before/after pair | AC-001: the element picture shows only that control; the pair writes both files mode 0600 |
| REQ-002 | `bot audit` walks every page and lists each control without a name, without a hand pointer, or cut off | AC-002: three planted faults (one of each kind) on the invented library are all listed with page, id, role, place and fault; exit 1 |
| REQ-003 | A clean page exits 0 and says how many controls were checked | AC-003: a page with no faults exits 0 with the checked count |
| REQ-004 | The audit uses the finder's own measurements (Debug facts + hosted tree), not new heuristics | AC-004: the audit code calls the same fact records the finder reads; a test asserts a fact the finder would report is reported |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-005 | `--json` prints findings as objects with the checked count | AC-005: a JSON audit test parses findings and count |
| REQ-006 | Each finding names the interface rule it breaks | AC-006: finding objects carry the rule name from the seven rules |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- SC-001: `BotAuditTests` passes in the gate; planted faults of all three kinds are found.
- SC-002: The third example of `001-research-and-way/commands.md` runs against the real session
  with the shape the mock printed.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Risk | The Debug facts compile out of Release | The audit cannot run on a Release build | The bot mode is Debug-only by design (parent gate 4); the audit refuses with a clear message on a non-Debug session |
| Risk | Audit findings duplicate the finder's | Two lists disagree | The audit reads the same records; packet 149's loop stays the repair owner |
| Dependency | 005's stable ids | Findings need ids | Phase order |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:not-covered -->
## 7. WHAT IS NOT COVERED

- Repairing findings — packet 149. Refusal matrix — phase 007. Docs and rehearsal — phase 008.
- Picture diffing against committed references — the screenshot render suite keeps that job.
<!-- /ANCHOR:not-covered -->

---

<!-- ANCHOR:questions -->
## 8. OPEN QUESTIONS

- None beyond the parent's.
<!-- /ANCHOR:questions -->
