---
title: "Goal: First start as one checklist of seven steps"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "first start checklist goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/027-first-start-checklist"
    last_updated_at: "2026-12-26T08:00:00Z"
    last_updated_by: "main-session"
    recent_action: "Authored the durable directive"
    next_safe_action: "Build after the items the loop names"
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
# Goal: First start as one checklist of seven steps

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person sees all of setup at once, skips what they do not want yet and comes back to any step.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `onboarding-1`, `onboarding-3` are the model. A difference stands only with a reason and its source |
| D2 | Every permission is asked as today and no new one is added |
| D3 | Opening setup again never writes all settings again |
| D4 | The default speech model stays |
| D5 | The voice test belongs to phase 028. Until then step 3 holds the practice dictation |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [x] Seven steps stand on one page and each can be done, skipped and opened again, and the `SetupChecklist` suite reports 0 issues Proof: SetupChecklistTests passed in joined-36 (tests-75.log rc=0), app/native/tests/transcriber-tests/setup-checklist-tests.swift:11.
- [x] Opening, browsing and closing setup leaves the config as it was, in a comparing test with 0 issues Proof: SetupChecklistTests passed in joined-36 (tests-75.log rc=0), app/native/tests/transcriber-tests/setup-checklist-tests.swift:11.
- [x] A setup interrupted in the present version resumes with its steps, and the `OnboardingProgress` suite reports 0 issues Proof: OnboardingProgressTests passed in joined-36 (tests-107.log rc=0), app/native/tests/transcriber-tests/onboarding-progress-tests.swift:10.
- [x] The permission flow works as today, and the `Onboarding` and `AccessibilityPermissionGuide` suites report 0 issues Proof: SetupChecklistTests passed in joined-36 (tests-75.log rc=0), app/native/tests/transcriber-tests/setup-checklist-tests.swift:11.
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 027` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 027` from the packet folder prints `RESULT: PASSED`
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:log -->
## 4. LOG

Everything below is VOLATILE. It is not part of the directive, it is not copied
into the objective, and it is expected to grow. Progress, evidence, deviations
and findings belong here.

### Progress

| Item | State | Evidence |
|------|-------|----------|
| Build | In Progress | Muse Ember max builds in branch `layout-027` since 2026-12-26 |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
