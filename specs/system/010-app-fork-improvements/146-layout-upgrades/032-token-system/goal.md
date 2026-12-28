---
title: "Goal: Close the holes in the token system and finish the raw values file by file"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "token system goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/032-token-system"
    last_updated_at: "2026-12-26T21:30:00Z"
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
# Goal: Close the holes in the token system and finish the raw values file by file

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** Every value that draws comes from one named token with one meaning, and no picture changes except the corrections the operator can see and approve.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | Pictures stay identical. An exception stands only with a written reason: the decided countdown meanings and an answered odd-size snap |
| D2 | Swift stays the source. One catalog writes the export, the `DESIGN.md` tables and the HTML swatches; the prose stays hand-written |
| D3 | `TranscriberStep` is plain points and is never scaled. The theme scales a step once; a component metric reads the step, never the palette |
| D4 | The checker reads every drawing file in one scope. Only a `token-exempt` marker with a reason of five words or more excuses a raw value, and zero means zero unexplained |
| D5 | Lanes: one owner per file, two commits per lane, no lane adds a role, and a large shared file is never split |
| D6 | The call countdown strip is amber `warningText` throughout, its title still amber in the final second. The dictionary suggestion strip is the neutral accent. The blue `#3D8FFF` and its roles go |
| D7 | Blue `#56C2FF` stays for agent activity, an available update and charts. The storage group and the note text colour are judged here and written in the ledger |
| D8 | Warm Sand stays `#E8C9A0`, and hue never carries a message alone. No ring replaces a filled dot in this phase: that question was not asked |
| D9 | Odd sizes (corners 5, 7 and 10, icon 15, times 0.16 and 0.18) show first: before and after pictures and a yes of the operator before a snap stays |
| D10 | The hand-written role table in `styles/mapping.md` stays unchanged as the independent check on colour values |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] Step 0 stands: the rows are corrected on the joined head, the lane list assigns every file once and the start pictures are drawn twice, with `DesignSystemConventionTests` at 0 issues
- [x] The catalog writes the export, the `DESIGN.md` tables and the HTML swatches, twice with no difference, and `DesignTokenExportTests` reports 0 issues Proof: DesignTokenExportTests passed in joined-36 (tests-7.log rc=0), app/native/tests/transcriber-tests/design-token-export-tests.swift:20.
- [ ] Every checker rule stands at zero unexplained raw values, the baseline file is gone and the suite reports 0 issues
- [ ] The picture compare shows 0 differing pixels outside step 6, at 100 and 150 percent and with Increase Contrast
- [x] Both countdown strips carry their decided colours, the blue `#3D8FFF` roles are gone and the strip suites report 0 issues Proof: grep for 3D8FFF, progressBlueHex and suggestionProgress in app/native/sources/native-app prints no match (run 2026-12-28), MeetingNotificationControllerTests passed in joined-36.
- [ ] Every odd-size snap that stands has its before and after pictures and the operator's quoted yes
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new part, rule and test or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 032` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the phase and the operator's answer on the odd sizes
- [ ] `bash scripts/verify.sh 032` from the packet folder prints `RESULT: PASSED`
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
| Build | Pending | Starts when every page phase `001` to `031` has a passing `build` item in `../loop.md` |

### Deviations and findings

| Item | Note |
|------|------|
| Ratchet at `1cdc578bc` | The plan's copy found 38 plain buttons and one duration; the suite itself fails on the joined head with 11 issues and 31 baseline findings: 44 plain buttons, 2 unlisted durations and unlisted sites under `prefixedRem`, `focusRing`, `controlHeight`, `cornerConstant`, `spacing`, `scaledTwice`, `freeRem`, `freeFont` and `barePoints` (see `spec.md` Measured Behavior). Step 0 corrects the rows before any lane starts |
| Corners 5 and 10 | No site stands outside the tokens folder on `1cdc578bc`; corner 7 stands once (`menu-panel.swift:1387`). The odd-size task covers the sites step 0 finds on the joined head |
<!-- /ANCHOR:log -->
