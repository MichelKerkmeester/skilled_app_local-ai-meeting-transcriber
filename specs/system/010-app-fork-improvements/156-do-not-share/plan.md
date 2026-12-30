---
title: "Implementation Plan: Do not share: a meeting mark that every way out and every AI reads"
description: "One stored mark, one deciding function, gates at each way out and the rule in every answer to an AI."
trigger_phrases:
  - "do not share plan"
importance_tier: "normal"
contextType: "general"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Do not share: a meeting mark that every way out and every AI reads

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|--------|-------|
| **Language/Stack** | Swift 6, SwiftPM, SQLite, Python |
| **Framework** | TranscriberCore, TranscriptionApp, ArgumentParser |
| **Storage** | meetings.do_not_share and do_not_share_at |
| **Testing** | Swift Testing and Python unittest |

### Overview
Map the ways out, add the mark and the rule in TranscriberCore, gate each way, carry the rule to each AI, then draw the sign and the questions.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [x] Problem statement clear and scope documented
- [x] Success criteria measurable
- [x] Dependencies identified

### Definition of Done
- [ ] All acceptance criteria met
- [ ] Lane build compiles and the suites pass
- [ ] Docs updated (spec/plan/tasks)
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One rule in the core, asked by thin gates at each way out.

### Key Components
- **MeetingSharing.decide**: allow, ask or refuse for a way and a state (open, marked, unknown).
- **DictationStore**: reads and writes the mark and merges it by its own time in sync.
- **MeetingSharingGate**: the question or refusal on the confirmation card.
- **SharingCLI**: the mark in front of each answer.

### Data Flow
A way out reads the state from the store at the moment of the action, asks `decide`, then acts, asks the person or refuses.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---------|--------------|--------|--------------|
| Export, hook, automatic export, copies | Send meeting text out | Gate | Guard test and app tests |
| CLI answers | Give text to scripts and AIs | Carry the rule | CLI test |
| Sync and split | Copy a meeting | Keep the mark | Sync test |
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup maps the ways out. Implementation adds the core, the gates, the words for AIs and the interface. Verification runs the suites, draws the pictures and checks the packet.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|-----------|-------|-------|
| Unit | Rule, upgrade, sync | Swift Testing with a temporary library |
| Integration | App gates with a stand-in card, CLI answers | Swift Testing |
| Scripts | Marked meetings left out | Python unittest |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|------------|------|--------|-------------------|
| Confirmation card | Internal | Green | No question before a copy |
| CloudKit schema fields | External | Yellow | Marked meetings may not sync |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: A way out is blocked for an open meeting, or the upgrade harms a library.
- **Procedure**: Revert the lane commits. The added columns are ignored by the old code.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup -> Implementation -> Verification
```

| Phase | Depends On | Blocks |
|-------|------------|--------|
| Setup | None | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---

<!-- ANCHOR:effort -->
## L2: EFFORT ESTIMATION

| Phase | Complexity | Estimated Effort |
|-------|------------|------------------|
| Setup | Med | One lane round |
| Implementation | High | One lane round |
| Verification | Med | Up to three builds |
<!-- /ANCHOR:effort -->

---

<!-- ANCHOR:enhanced-rollback -->
## L2: ENHANCED ROLLBACK

- [ ] Library backup before the first install with the new columns
- [ ] Revert the commits and install the build before them
<!-- /ANCHOR:enhanced-rollback -->
