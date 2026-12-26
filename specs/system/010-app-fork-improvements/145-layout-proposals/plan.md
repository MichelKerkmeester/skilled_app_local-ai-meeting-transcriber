---
title: "Implementation Plan: Propose new layouts for every page of the app"
description: "Research first, then mock-ups on one live page, then picks and packets."
trigger_phrases:
  - "layout proposals plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Propose new layouts for every page of the app

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | HTML, CSS and plain script for the live page |
| **Framework** | None |
| **Storage** | The picks on the live page, private to the operator |
| **Testing** | Every mock-up is looked at |

### Overview
The research names the references and the proposal set. One private page draws every proposal. The picks of the operator become packets.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] Success criteria measurable
- [ ] The operator said that work goes on

### Definition of Done
- [ ] All acceptance criteria met
- [ ] Every mock-up was looked at on the live page
- [ ] The picks of the operator are written in this packet
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Research, mock-up, pick, packet

### Key Components
- **`research/research.md`**: references with links, what was seen and the proposal set
- **Live page**: 18 pages with three mock-ups each and a pick

### Data Flow
A reference gives an idea. The idea becomes a layout with the measures of the app. The operator picks, and the pick becomes a packet.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| The app | Present layouts | unchanged | No file under `app/` changes |
| Live page | New | Create | Every mock-up looked at |

Required inventories:
- Every page of the app, with the settled rules that bind its layout.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup gathers references and writes the proposal set. Implementation draws the mock-ups on the live page. Verification looks at each of them, asks the operator and turns picks into packets. The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Visual | Every mock-up in a wide and a narrow window | The live page in a browser |
| Content | Names, links and claims | Read against `research/research.md` |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Mobbin and Refero | External | Answered read only on 2026-12-25 | Research is finished |
| Picks of the operator | Internal | Open | No layout is worked out |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: the operator wants none of the proposals.
- **Procedure**: the live page is kept or deleted as the operator says, and the app is untouched.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | The request of the operator | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---
