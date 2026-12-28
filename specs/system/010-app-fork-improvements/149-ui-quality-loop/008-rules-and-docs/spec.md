---
title: "Feature Specification: Move the seven rules into the design system and the code skill"
description: "The seven interface rules move from the lane notes into app/design-system/DESIGN.md and the code skill, and design system pages, catalog, README and pictures follow."
trigger_phrases:
  - "rules and docs"
  - "seven rules in design system"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop/008-rules-and-docs"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the child packet from the approved plan and the lane order of 28 December"
    next_safe_action: "The main session records the order in the parent loop"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149-008"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Move the seven rules into the design system and the code skill

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, operator feedback of 2026-12-28 |
| **Status** | Planned |
| **Created** | 2026-12-28 |
| **Branch** | `join-1225` |
| **Parent Spec** | ../spec.md |
| **Phase** | 8 of 10 |
| **Predecessor** | 007-sweep |
| **Successor** | 009-hide-recording-window |
| **Handoff Criteria** | The seven rules stand in DESIGN.md and the code skill with catalog, README, playbook and pictures current |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

**Scope Boundary**: Rules and documents: DESIGN.md, the code skill, design system pages, feature catalog, manual playbook, README and pictures. No app code change.

**Dependencies**:
- after the sweep closes in the parent graph

**Deliverables**:
- Seven rules in DESIGN.md and the code skill
- Design system pages and component pages updated for the new parts and rules
- Catalog, playbook, README and pictures current
- Checks green
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The approved plan: "They move from the lane notes (`live/ui-rules.md`) into `app/design-system/DESIGN.md` and the code skill." And at the end of version 3: "Then rules, design system pages, code skill, catalog, README and pictures."

### Problem Statement
The seven rules live only in the lane notes of 28 December. The design system, code skill, catalog, playbook, README and pictures do not name them or the shared parts the repairs added, so the next worker can break them again.

### Purpose
The seven rules stand as durable rules in DESIGN.md and the code skill, and every document and picture that describes the pages and parts is true after the sweep.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ grep -c "Content sets the size" app/design-system/DESIGN.md
0
$ git grep -l "Content sets the size" -- sk-code--skilled-transcriber | wc -l
0
```
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Move the seven rules from the lane notes into `app/design-system/DESIGN.md` and `sk-code--skilled-transcriber`, as the plan says, with the seven names: Content sets the size; One edge, one height; One click, and you see it; Nothing without a meaning; Show what is used; One row, one text size; Gray is for what you may skip. Rule 7 says: "Gray is for what you may skip. Names, tasks, values and labels are white or off white." Its inks per kind are `textPrimary` white for names, tasks, values, working labels and chosen choices; `textRow` off white for running text, descriptions, messages, states, errors, consent and working icons; `textTertiary` gray only for captions, column heads, form labels, facts beside a thing, empty hints, disabled controls and pointing marks; `textLabel` only for a tab or choice not chosen; `textSecondary` and `textReading` go.
- Design system pages and component pages for every shared part added or changed by packets 149 and 150: pointer, cut-text tooltip, whole-row disclosure, text colours, ready rows and all rebuilt parts.
- Feature catalog, manual playbook, code skill, README and pictures current with what version 3 changed; the code skill changelog v0.1.7.0 entry; `app/changelog/v0.1.1.0.md` short lines where a person notices. Rule 7 inks per kind and stored Markdown marks are described in both rule homes.
- `THIRD-PARTY-NOTICES` names Untitled UI MIT at commit `1d8cefc` (owned by packet 150, checked here).
- Checks: convention, catalog, playbook, readme images, design system folder checks, strict validation.

### Out of Scope
- Any app behaviour change; this packet is documents and pictures only.
- Rewriting published changelog history or old packets.
- The seven rules being relaxed or renamed; the lane wording of 28 December stands.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| | `app/design-system/DESIGN.md` | Modify | The seven rules with their examples |
| | `app/design-system/` pages and component pages | Modify | Shared parts and rules described and pictured |
| | `sk-code--skilled-transcriber/` | Modify | Rules in the skill, changelog v0.1.7.0 |
| | `app/feature-catalog/`, `app/manual-testing-playbook/`, `README.md` | Modify | Current features, scenarios, README lines and pictures |
| | `specs/system/010-app-fork-improvements/149-ui-quality-loop/008-rules-and-docs/` | Modify | This packet's records |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/design-system/DESIGN.md
sk-code--skilled-transcriber/SKILL.md
README.md
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | The seven rules stand in `app/design-system/DESIGN.md` with their names and concrete tests: Content sets the size; One edge, one height; One click, and you see it; Nothing without a meaning; Show what is used; One row, one text size; Gray is for what you may skip. Rule 7 names the inks per kind: `textPrimary` white, `textRow` off white, `textTertiary` gray for what may be skipped, `textLabel` for an unchosen tab or choice, and `textSecondary` and `textReading` gone. |
| REQ-002 | The same seven rules stand in `sk-code--skilled-transcriber` with the pointers to the shared parts and convention checks that guard them. |
| REQ-003 | Design system pages and component pages describe every shared part added or changed by packets 149 and 150: pointer, cut-text tooltip, whole-row disclosure, text colours, ready week and rows and all rebuilt parts. |
| REQ-004 | Feature catalog, manual playbook, code skill, README and pictures reflect what version 3 changed; a changed promise names its new behaviour. |
| REQ-005 | `THIRD-PARTY-NOTICES` names the Untitled UI open library MIT licence at commit `1d8cefc` and no paid part. |
| REQ-006 | All document and picture checkers pass: convention, catalog, playbook, readme images, design system folder checks, and strict validation of this packet. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-007 | The code skill gets its v0.1.7.0 changelog entry and `app/changelog/v0.1.1.0.md` gets short player-facing lines. |
| REQ-008 | The seven rules leave the lane notes as their only home; the lane notes may point to DESIGN.md. |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: `python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/verify_item.py rules-and-docs` prints PASS.
- **SC-002**: `grep "Content sets the size" app/design-system/DESIGN.md` prints the rule and the code skill names all seven, including "Gray is for what you may skip".
- **SC-003**: Convention, catalog, playbook, readme images and design system checks print `violations=0` or `issues 0`.
- **SC-004**: `validate.sh --recursive --strict` on packet 149 prints `RESULT: PASSED`.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Dependency | The sweep and packet 150 results | Documents describe parts that changed during the work | Write after both close; check links and names |
| Risk | A picture or README line is stale | Medium | Readme images checker and picture review |
| Risk | A rule is paraphrased and loses its test | Medium | Each rule names the convention check or test that guards it |
| Risk | The code skill entry misses v0.1.7.0 | Low | Convention check and skill router test |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
- **NFR-P01**: Documents and pictures only; no runtime cost.
- **NFR-P02**: Every rule names a check that can fail.

### Security
- **NFR-S01**: Public README and catalog use invented sample data; no private meeting or real name.

### Reliability
- **NFR-R01**: Every link and picture path resolves; checkers fail on a stale path.
- **NFR-R02**: The seven rules stay exactly as the lane notes of 28 December state them.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty input: a shared part with no picture gets its component page and a picture before close.
- Maximum input: the README and catalog cover every feature of version 3 without a duplicate or missing entry.
- Failure path: a document checker that prints a violation blocks close.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 14/25 | Documents, rules, pictures and checks only |
| Risk | 8/25 | Stale text or picture, no runtime risk |
| Research | 5/20 | The seven rules and component pages already exist in draft |
| **Total** | **27/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- **Not decided:** the exact examples chosen for each rule in DESIGN.md; the sweep results provide them.
- **Not decided:** which pictures need a new draw after the joins; the readme images checker and a look decide.
- **Not decided:** how much of the lane notes stay as pointers; they may point to DESIGN.md and hold no second rule text.
<!-- /ANCHOR:questions -->

---
