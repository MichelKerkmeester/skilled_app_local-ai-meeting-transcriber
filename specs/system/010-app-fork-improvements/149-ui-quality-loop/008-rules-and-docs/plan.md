---
title: "Implementation Plan: Move the seven rules into the design system and the code skill"
description: "The plan for rules-and-docs: what changes, in which order, and how it is proved."
trigger_phrases:
  - "rules-and-docs plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Move the seven rules into the design system and the code skill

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
Setup reads the swept result and lists every shared part and document to update. Implementation writes the seven rules, component pages and documents. Verification runs all checkers and strict validation.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] The lane worktree is based on `join-1225` and the earlier orders it needs are merged
- [ ] The order and its files are read and the failing tests are written

### Definition of Done
- [ ] All acceptance criteria met
- [ ] The order suites print `issues 0` and `verify_item.py rules-and-docs` prints PASS
- [ ] Pictures at 100 and 150 percent are drawn and looked at
- [ ] `validate.sh --strict --quiet` prints `RESULT: PASSED`
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One rule home with linked documents

### Key Components
- **`app/design-system/DESIGN.md`**: the seven rules, each with its name, meaning and guarding check.
- **Code skill**: the same seven rules and their shared parts with the v0.1.7.0 entry.
- **Design system pages and component pages**: one page per part with picture, properties, tokens and uses.
- **README, catalog and playbook**: current feature lines and pictures.

### Data Flow
The rules are written once in DESIGN.md; the code skill states them and routes to the design system; pictures come from the final head after the joins.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| | `DESIGN.md` | Lacks the seven rules | add the rules and checks | `verify_item.py rules-and-docs` prints PASS |
| | Code skill | Lacks rules and parts | add rules, parts and changelog | `grep` all seven and skill check |
| | Design system pages | Missing new parts | add component pages and pictures | component page check |
| | README, catalog, playbook | Stale after version 3 | update lines, scenarios and pictures | catalog and playbook checkers |
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Follow the ordered tasks in `tasks.md`. It owns the Setup, Implementation and Verification phase checkboxes and task state. Setup reads the swept result and lists every shared part and document to update. Implementation writes the seven rules, component pages and documents. Verification runs all checkers and strict validation.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| | Docs | Seven rules in DESIGN.md and code skill, component pages, catalog, playbook, README | convention, catalog, playbook, readme image and design system checks |
| | Visual | Every changed picture redrawn and read | picture review |
| | Packet | Strict validation of packet 149 recursively | `validate.sh --recursive --strict` |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| | Packet 151 and 150 results | Internal | Partly done | Documents describe final names |
| | Sweep 007 | Internal | Before this packet | Rules examples come from the sweep |
| | Shared build slot | External | None needed for docs | None |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a checker fails or a document names a part that no longer exists.
- **Procedure**: revert the document commits; no code or data changes.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► rules in DESIGN.md and skill ──► design system pages and pictures ──► README catalog playbook ──► Verification
```
| Phase | Depends On | Blocks |
|---|---|---|
| Setup | 007-sweep | Implementation |
| Rules | Setup | Pages and pictures |
| Pages and pictures | Rules | README and catalog |
| README and catalog | Pages | Verification |
| Verification | All | Close |
<!-- /ANCHOR:phase-deps -->

---
