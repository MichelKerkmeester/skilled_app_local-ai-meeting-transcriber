---
title: "Feature Specification: Propose new layouts for every page of the app"
description: "Three layout proposals for each of 18 pages, drawn from interface research, mocked up on a live page for the operator to choose from."
trigger_phrases:
  - "layout proposals"
  - "design proposals per page"
  - "layout mockups"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Propose new layouts for every page of the app

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, operator request of 2026-12-25 |
| **Status** | Complete |
| **Created** | 2026-12-25 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent** | `specs/system/010-app-fork-improvements` |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator wrote on 2026-12-25: "Also i want more / new unique design / layout proposals per page and layout based on ui research from mobbin and referro". Then: "Dont implement but create write spec folders for this design proposals should be mocked and presented in live srtifact".

### Problem Statement
The design rounds repair the present layouts and never set another one beside them. The operator has nothing to compare a page with.

### Purpose
The operator sees three real layouts per page, knows which one is recommended and why, and picks what is worked out.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ grep -cE '^- .*(, M |, R )' specs/system/010-app-fork-improvements/145-layout-proposals/research/research.md
64

$ grep -cE '^[0-9]+\. .*\*A ' specs/system/010-app-fork-improvements/145-layout-proposals/research/research.md
18
```

The first number counts the references that carry a proposal, the second the pages that have three proposals with one recommendation.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Research in Mobbin and Refero, read only, with the link of every reference.
- Three proposals for each of 18 pages and one recommendation per page.
- A mock-up of each proposal in the look of the app, with invented names, on a private live page.
- The pick of the operator per page, and a packet of its own for each picked layout that is to be built.

### Out of Scope
- Any change to the app.
- Pictures from Mobbin or Refero in the repository or on the page.
- Board, Widgets and OpenRouter, which were removed for good.
- Removing or shrinking the Today band with its day line.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `specs/system/010-app-fork-improvements/145-layout-proposals/research/research.md` | Create | References and the proposal set |
| `specs/system/010-app-fork-improvements/145-layout-proposals/` | Create | The packet and the picks |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
specs/system/010-app-fork-improvements/145-layout-proposals/research/research.md
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | Every page has three proposals that differ in layout, not in colour. | `research/research.md` and the live page |
| REQ-002 | Every proposal is drawn as a mock-up in the look of the app and names what it changes and what it rests on. | Look at every mock-up on the live page |
| REQ-003 | Each page has one recommendation with its reason. | Live page |
| REQ-004 | No private name, meeting title or foreign picture is shown. | Read the source of the page and this packet |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-005 | The operator can keep a pick per page. | A pick is saved and is there after a reload |
| REQ-006 | Each picked layout gets a packet of its own before anything is built. | The packets stand in the parent map |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: All 18 pages have three mock-ups on the live page.
- **SC-002**: The operator has said for each page which layout is worked out, or that the present one stays.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | A proposal takes something away the operator uses | High | Each mock-up says what it changes, and a loss needs its own yes |
| Risk | A mock-up promises what the app cannot do at 150 percent or in a narrow window | Medium | Each picked layout is checked against the page grid in its own packet |
| Risk | The proposals copy another product | Medium | References give an idea of order and place, and every mock-up is drawn anew in the look of the app |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: The live page draws its mock-ups without loading a picture.

### Security

- **NFR-S01**: The live page is private to the operator.

### Reliability

- **NFR-R01**: The page shows all proposals also when saved picks cannot be read.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- The operator picks no layout for a page. The present one stays.
- The operator mixes two proposals. The note beside the pick says how.
- Two picked layouts contradict each other, such as chat beside the meeting and people at the right. The packets settle it before building.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 12/25 | 18 pages with three mock-ups each |
| Risk | 4/25 | No change to the app |
| Research | 14/20 | 88 screens were looked at |
| **Total** | **30/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None. The operator settled all 18 pages on 2026-12-26.
<!-- /ANCHOR:questions -->

---
