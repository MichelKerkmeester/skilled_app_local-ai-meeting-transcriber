---
title: "Goal: Build the approved page layouts"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "layout upgrades goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades"
    last_updated_at: "2026-12-28T10:30:00Z"
    last_updated_by: "papa-paperwork"
    recent_action: "Named the workers since 28 December and added phases 037 to 043"
    next_safe_action: "Read the decision records and the phase goals"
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
# Goal: Build the approved page layouts

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** Every page matches its approved drawing on shared parts.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The go for all 43 phases stands since 2026-12-26. Installs, pushes and deletions follow their own rules |
| D2 | Loop: graph. Round cap: at most 5 rounds per phase. No-progress exit: two rounds on one open difference go to the operator |
| D3 | Each phase runs the drawing loop in `spec.md`. The builder never judges |
| D4 | The size ladder and tokens of the app win over a drawn number |
| D5 | A phase updates the design system and code skill in its own commits |
| D6 | A function leaves only when the operator named it |
| D7 | Sonnet 5.6 medium does all design work, one at a time. DeepSeek v1214 flash high builds the logic in own worktrees. The main session joins one at a time. Changed on 2026-12-28 by the owner: "Put all design work on sonnet 56 medium, use muse max for deprecation of cotypist and other one use deepseek flash high on logic work" |
| D8 | A phase has two stages. `build` is joined, tested and judged. `close` adds the operator's answer |
| D9 | A phase may start on the branch of the phase it waits for, and is joined after it |
| D10 | At most eight page builds at once, two while the operator works. Speed tests run alone |
| D11 | Every change keeps its documents current in the same round: root README with its screenshots, design system, code skill, CLI skill, commands, feature catalog and changelog. Commands follow `sk-create-command` |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:binding -->
## 2. BINDING

**Read the child goal first.** Each binds here.

| Phase | Goal document |
|-------|---------------|
| 001 | 001-shared-page-parts/goal.md |
| 002 | 002-meetings-day-timeline/goal.md |
| 003 | 003-meetings-timeline-view/goal.md |
| 004 | 004-meeting-notes-outline/goal.md |
| 005 | 005-meeting-transcript-player/goal.md |
| 006 | 006-calendar-day-view/goal.md |
| 007 | 007-calendar-week-and-month/goal.md |
| 008 | 008-folders-in-one-list/goal.md |
| 009 | 009-folders-drag-target/goal.md |
| 010 | 010-search-panel/goal.md |
| 011 | 011-people-table-and-panel/goal.md |
| 012 | 012-people-personal-details/goal.md |
| 013 | 013-dictionary-words/goal.md |
| 014 | 014-dictionary-review/goal.md |
| 015 | 015-templates-block-editor/goal.md |
| 016 | 016-templates-resizable-panels/goal.md |
| 017 | 017-dictations-feed/goal.md |
| 018 | 018-insights-story-and-ranking/goal.md |
| 019 | 019-insights-fluid-layout/goal.md |
| 020 | 020-chat-page/goal.md |
| 021 | 021-chat-beside-a-meeting/goal.md |
| 022 | 022-terminal-meeting-files/goal.md |
| 023 | 023-settings-grouped-cards/goal.md |
| 024 | 024-models-jobs/goal.md |
| 025 | 025-models-compare/goal.md |
| 026 | 026-shortcuts-in-row/goal.md |
| 027 | 027-first-start-checklist/goal.md |
| 028 | 028-first-start-voice-test/goal.md |
| 029 | 029-floating-recorder/goal.md |
| 030 | 030-meetings-desk-and-cards/goal.md |
| 031 | 031-audio-cleanup-and-automatic-summary/goal.md |
| 032 | 032-token-system/goal.md |
| 033 | 033-component-pages/goal.md |
| 034 | 034-designer-quick-steps/goal.md |
| 035 | 035-design-panel/goal.md |
| 036 | 036-design-system-library/goal.md |
| 037 | 037-meetings-one-view/goal.md |
| 038 | 038-calendar-full-height/goal.md |
| 039 | 039-people-and-dictionary-panels/goal.md |
| 040 | 040-insights-cards-and-terminal/goal.md |
| 041 | 041-chat-start-page/goal.md |
| 042 | 042-settings-without-cards/goal.md |
| 043 | 043-templates-list-and-command-line/goal.md |

**Precedence.** Decisions above outrank child detail.
<!-- /ANCHOR:binding -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] Every phase prints `RESULT: PASSED` from `scripts/verify.sh <number>`, and `loop.cjs status` prints `"stop":"done"`
- [ ] Every phase with a drawing has a last round without an open difference, judged by someone who did not build it, and an answer of the operator
- [ ] The design system lists every shared part, its tests print 0 issues and no page keeps a copy of a shared part
- [ ] The root README shows the features of the final head in short paragraphs and bullets with current screenshots, and every command follows `sk-create-command`
- [ ] The code skill `sk-code--skilled-transcriber` names every new part, rule and test, with a changelog entry for each version
- [ ] One full test of the final head prints 0 issues, and `validate.sh --recursive --strict` prints no failure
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
| Drawings | Done | 18 pages approved on 2026-12-26, 51 pictures in `mockups/approved/` |
| 001 | In Progress | Joined in join-1225, the full test on the joined version and the try with keyboard and VoiceOver are open |
| 011 | In Progress | Joined in c5aad973f, its tests on the joined version, review and answer are open |
| 010 | In Progress | Joined, pictures fit both drawings in run repair2-a. Its tests on the joined version, review and answer are open |
| 023 | In Progress | Joined in af4811a04, pictures fit in run repair3. Its tests on the joined version, review and answer are open |
| 013, 029, 017, 018, 022, 027, 006, 002, 015 | In Progress | Joined on 2026-12-26 up to 9f5ca2b58, pictures fit their drawings. The width test of 018 passed on 495384929, its first valid pass: the runs before it failed or did not run it. The full test on the joined version, review and answer are open |
| 004 | In Progress | Joined on 2026-12-26 as 9aeb5c0db, pictures fit after the third repair. The full test, review and answer are open |
| 026 | In Progress | Joined on 2026-12-26 as 6cf706363, pictures fit. The full test, review and answer are open |
| 012, 014, 019, 020, 024, 030 | In Progress | Joined on 2026-12-26 up to 1cdc578bc, each built and compared by itself and then built together in run joins/all2. The full test, review and answer are open |
| 028 | In Progress | Joined on 2026-12-26 after run 028/stack1, pictures fit and the code was read. The full test, review, a try with a real voice and the answer are open |
| 031 | In Progress | Joined on 2026-12-26 after run 031/stack1. The deletion code was read against five points and the pictures fit. The clean up is off at first. The full test, review and answer are open |
| 007 | In Progress | Joined on 2026-12-26 after run 007/stack1, pictures fit. Its player holds the recording it plays. The full test, review and answer are open |
| 005, 008 | In Progress | Joined on 2026-12-26 after runs 005/stack1 and 008/stack2, pictures fit. 008 removes Icons, List and Columns as the operator approved. The full test, review and answer are open |
| 009 | In Progress | Joined on 2026-12-26 after run 009/stack1, pictures fit and the drag code was read. The full test, review, a try with a real pointer and the answer are open |
| 025 | In Progress | Joined on 2026-12-26 as bc2719f25 after its repair, pictures fit. The full test, review and answer are open |
| 021 | In Progress | Joined on 2026-12-26 as b1b4e9f46 after run 021/stack1. A waiting card no longer lies over the last tasks of a note, pictures fit. The full test, review and answer are open |
| 003 | In Progress | Joined on 2026-12-27 as fb823101b. The axis ends one hour after the last meeting, every card stands whole and 16 tests pass. The full test, review and answer are open |
| 016 | In Progress | Joined with packet 144 on 2026-12-27 as 92afbb4f0. The pull edges of Desk, Timeline and Folders followed in d699183fc. The full test, review and answer are open |
| Joined repairs | In Progress | Repairs a to q are joined. Chat and Terminal speed (fix-l) came in with c09e8b2e8. On the joined version every measured step passes but opening the Terminal page, 554 of 340, which fix-t repairs. A part takes the keyboard only from a person since 36aadcc61 (fix-r). The find field height after a zoom step (fix-s) is being finished. Every suite runs again after them |
| 032 | In Progress | The start line is joined (b74c74202). All value lanes of step 4 are joined. The missing roles are joined (08a9c0858), and the floating surfaces prove their colours under Increase Contrast (5cedcdc11). The old colour names and both blue countdown strips are gone (5b6c2b168). The eight last files are being built (032j) |
| 033 | In Progress | All pages stand beside their Swift files, joined in e3cec99cd. The full test, review and a try of three pages by the operator are open |
| 034 | In Progress | The commands, the start page, six recipes and the design route are joined (fe1f5f680). Steps 0 to 3 stand and steps 4 and 5 stay open by order. The full test, review and operator answer are open |
| 035 | In Progress | On branch layout-035 the try store, live panel, Save, Type and Words tabs and part samples stand. The branch is not joined; the V7 trial, review and operator answer are open |
| 036 | In Progress | The design system library is built and joined: components, 19 page folders, token files, guides and scannable READMEs stand. The suites passed in joined-36. The independent reviewer and operator read stay open |
| 037 | In Progress | Built and joined. The one Meetings page, week timeline, side panel, shared transparent close button and removal of Desk, Cards and Timeline stand. The suites passed in joined-36; the drawing review and operator answer stay open |
| 038 | In Progress | Built and joined. Full-height day and week, equal columns, folder colour line blocks, number-only month today and closed pane stand. The suites passed in joined-36; the keyboard pass, drawing review and operator try stay open |
| 039 | In Progress | Built and joined. The pulled People and Dictionary panels, own fields per person, week Timeline and speed repair stand. The suites passed in joined-36; the operator tries stay open |
| 040 | In Progress | Built and joined. The Cards right panel and the Terminal row with its Privacy face stand, and the speed limits are raised to 600 and 320. The suites passed in joined-36; the panel pictures, drawing review and operator try stay open |
| 041 | In Progress | Built and joined. The Chat start page and in-window scope chooser stand. The suites passed in joined-36; the operator try stays open |
| 042 | In Progress | Built and joined. Every settings page draws as one flat form with gray capital headings and hover plates. The suites passed in joined-36; the VoiceOver criterion, operator answer and try stay open |
| 043 | In Progress | Built and joined. The standing Templates list, note blocks and templates command line with Made with AI stand. The suites passed in joined-36; the operator try stays open |

### Deviations and findings

| Item | Note |
|------|------|
| Loop | The 14 running phases began before the loop was pinned, so their untouched state was measured for all phases at once in `loop-baseline.txt` |
| Loop review | Three Sonnet reviews on 2026-12-26 gave no pass. The third found that all 63 checks cover the work and fail on wrong work, and that the agent who runs them could still forge a result on purpose. The operator chose "Start the loop", so it is pinned without a passing review |
| Amendment of D7, new D9 and D10 | 2026-12-26 about 18:00. The builds waited 72 minutes in the line for a turn of 5. The operator chose "Yes, start early", "Go straight for 8" and Sonnet mediums "sparingly" |
| Full run | `joined-speed-1` on c0635b95d failed in two places. The token export is repaired in bd564aa9f, the Insights width test goes to 018 |
| Colour of a coming meeting | 2026-12-26. The operator rejected the drawn blue: "Find better suitable color". The role `upcoming`, a warm sand, stands in e9cace36a. The operator saw it on the Calendar page the same evening and chose "Yes, sand (Recommended)" and "Open ring (Recommended)" for the mark of a coming meeting in the month picker, built in ede550529 |
| Token coverage | 2026-12-26. The operator asked for tokens "literally everwhere", and one research agent wrote a plan. The operator chose "Yes, plan it (Recommended)": it becomes phase 032 after the page joins and before the full test. Countdown bars: "Give proper meaning or picknfitting color", so the bar of a recording that stops itself turns amber and the one of a dictionary suggestion neutral. Odd sizes: "Yes, show me first (Recommended)" |
| Front end for designers | 2026-12-26. One research agent studied how designers can change the app themselves. The operator chose a design panel with "Everything at once", the quick steps "Yes, after the joins (Recommended)", approval "Designer alone, in range (Recommended)" and "English only (Recommended)". Both became phases of their own after 033 and the joins on 2026-12-26 |
| Phase 031 | Added on 2026-12-26, "Build both" for the two drawn settings the app lacks |
| Packet 144 | 2026-12-26. Asked whether the draggable panels may be built, the operator chose "Build all, after joins (Recommended)". The divider goes on every panel in its scope once the other pages are joined, then 016 follows, all before the full test |
| Phases 032 and 033 | Added on 2026-12-26. 032 token system by "Yes, plan it (Recommended)", with the countdown meanings "Give proper meaning or picknfitting color" and the odd sizes "Yes, show me first (Recommended)". 033 component pages by "Add phase where we add md files to all design system subfolders and add a md per component descriving the component its properties, tokens / variables and its uses and where its used", the one text "Next to the Swift code (Recommended)". Their documents stand in `032-token-system/` and `033-component-pages/`; 033 waits for build-032 because the token names settle there |
| Phases 034 and 035 | Added on 2026-12-26. 034 designer quick steps by "Yes, after the joins (Recommended)", with approval "Designer alone, in range (Recommended)" and language "English only (Recommended)". 035 design panel by "Everything at once", V1 to V7 in order with no stop after V3 and the V7 stop rule kept. Their documents stand in `034-designer-quick-steps/` and `035-design-panel/`; 034 waits for build-033, 035 waits for build-034 because its try file and word tabs build on them |
| New D11 | 2026-12-27, the operator: "Add to loop, goal, state that we keepnroot readme, screenshots, design system, skill and related updated. Also commands need to slign with sk create command". The root README is rewritten after the example of the Skilled README |
| Phase 036 | Added on 2026-12-27 by the words of the operator, quoted in its spec. It brings `app/design-system/components/` back as links, so REQ-005 of 033 now asks that no copy stands there |
| Workers since 2026-12-28 | First DeepSeek v1214 flash max and then high, with Sonnet 5.6 medium as reviewer. Later one Sonnet 5.6 medium leads one Muse Ember 1.1 max and DeepSeek v1214 flash high does the clear lanes. Since the afternoon as D7 says |
| Phases 037 to 043 | Opened on 2026-12-27 for every page group after the operator answered "For everything" about drawings. Their decisions stand in the phase records and the parent decision record |
| Feedback of 28 December | The operator's feedback of 28 December and the seven interface rules continue in packet `149-ui-quality-loop`; this packet keeps its pinned loop and closes separately |
<!-- /ANCHOR:log -->
