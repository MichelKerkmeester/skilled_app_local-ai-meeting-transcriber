---
title: "Implementation Plan: A browsable design system with scannable READMEs"
description: "A foundation by one hand, eleven writing lanes side by side on DeepSeek flash high, then the join with the suites."
trigger_phrases:
  - "design system library plan"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/036-design-system-library"
    last_updated_at: "2026-12-27T06:20:00Z"
    last_updated_by: "main-session"
    recent_action: "Planned eleven lanes"
    next_safe_action: "Start the lanes"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-upgrades"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: A browsable design system with scannable READMEs

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Markdown, Python 3.9 scripts, two Swift Testing suites |
| **Framework** | The generated page blocks of phase 033 and the gallery pictures |
| **Storage** | No data change |
| **Testing** | Three Python test files, `ComponentPagesTests`, `DesignSystemCatalogTests` |

### Overview
The main session builds the foundation: links, template, check and model page. Eleven lanes then write documents side by side, each on its own files. One lane adapts the suites after the join.

### Sizes from the drawing

There is no drawing of this phase, so no size is taken from one.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [x] Problem statement clear and scope documented
- [x] Success criteria measurable
- [x] The template, the check and the model page stand before a lane starts

### Definition of Done
- [ ] All acceptance criteria met
- [ ] `check-readme-shape.py` and `component-pages.py --check` print `issues 0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One source, many views: links for what exists, real files only for text that has no other home

### Key Components
- **Links**: `component-links.py`, run by `component-pages.py`
- **Shape**: the template in the code skill and `check-readme-shape.py`
- **Blocks**: `component-pages.py` groups callers into screens, parts and other files and folds a table over 12 rows

### Data Flow
`components.json` and `pages.json` name the files. The links follow them. The blocks follow the Swift code. The hand-written text follows the template.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Part pages | Long paragraphs with bold labels | Rewritten in the part form | `check-readme-shape.py` |
| `design-system-catalog-tests.swift` | Asks for the bold labels | Asks for the sections | The suite |
| `convention_check.py` | Follows a linked file | Skips a link | Its test |
| Readers of `README.md` anchors | Link to old headings | Point at the guide or page | A search for each old anchor |
| Phase 035 | Reads the pages of the parts | Reads the new form | Its step 0 inventory |

Required inventories:
- The fact list of every rewritten document, in the lane report.
- One row per old README section with its new place.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup is the foundation by the main session. Implementation is eleven writing lanes side by side on DeepSeek v1214 flash at high effort. Verification is the join, the suites, the review and the answer of the operator.

### The lanes

| Lane | Kind | Files |
|---|---|---|
| `036atm` | atoms | 20 atom pages and the atoms README |
| `036mla` | molecules a to l | Molecule pages from `action-item-row` to `list-row`, and the molecules README |
| `036mlb` | molecules m to s | Molecule pages from `menu-label` to `search-bar` |
| `036ora` | organisms a to d | Organism pages from `achievement-badge` to `donut-chart`, and the organisms README |
| `036orb` | organisms e to p | Organism pages from `editable-table` to `panel-button` |
| `036mlc` | molecules s to z | Molecule pages from `search-field` to `underline-tabs` |
| `036orc` | organisms p to z | Organism pages from `path-bar` to `sort-chip` |
| `036tok` | tokens and helpers | 17 token READMEs, the helper READMEs and the token pictures |
| `036pga` | app pages, first part | `meetings`, `meeting`, `calendar`, `people`, `folders`, `dictionary`, `templates`, `dictations`, `insights` |
| `036pgb` | app pages, second part | `chat`, `search`, `terminal`, `models`, `settings`, `shortcuts`, `about`, `onboarding`, `recording`, `sidebar` |
| `036gde` | front page and guides | `app/design-system/README.md` and `app/design-system/guides/` |

- A lane edits only its own files, so no two lanes meet.
- The lanes write text and run Python checks. Only `036tok` needs builds, for the token pictures.
- The model page, the template and the scripts belong to the main session. A lane reports a fault in them.
- After the join one more lane, `036tst`, adapts the two suites.

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Links, blocks and shape on invented trees | The three `test_*.py` files beside the scripts |
| Regression | Pages, manifest and catalog | `ComponentPagesTests`, `DesignSystemCatalogTests`, `DesignSystemManifestTests` |
| Truth | Facts against the code | The fact lists, samples by the main session, two documents of each lane by the reviewer |
| Manual | Easy to scan | Three folders by the operator |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| `033-component-pages` | Internal | Joined | Its pages are the source text |
| `032-token-system` last lanes | Internal | In Progress | Token names in a page may change once more |
| `034-designer-quick-steps` copy files | Internal | In Progress | `pages.json` patterns pick them up |

### Order against the other phases

Side by side with the last lanes of 032 and 034, before 035 and before the one full test.
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a lane loses facts or writes untrue ones.
- **Procedure**: revert the merge of that lane. The old page returns, and the links keep working because they name the same file.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | `033-component-pages` | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | The full test |
<!-- /ANCHOR:phase-deps -->

---
