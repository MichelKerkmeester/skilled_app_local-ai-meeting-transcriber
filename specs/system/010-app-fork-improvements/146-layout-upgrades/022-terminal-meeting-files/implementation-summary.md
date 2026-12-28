---
title: "Implementation Summary"
description: "Planned only. Terminal is still a face of the chat window."
trigger_phrases:
  - "terminal meeting files implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/022-terminal-meeting-files"
    last_updated_at: "2026-12-28T07:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Operator try and drawing review stay open. The budget box waits for a budget run"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-022-terminal-meeting-files"
      parent_session_id: null
    completion_pct: 90
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
# Implementation Summary

<!-- SPECKIT_LEVEL: 2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

---

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|---|---|
| **Spec Folder** | 022-terminal-meeting-files |
| **Completed** | Built and joined. The operator try, the drawing review and the budget box stay open |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

The Terminal page stands in the main window with the recorded meeting list at the left and the shell at the right. The sidebar Terminal row opens the page. The action bar reads Terminal with New tab (Command-T) and Actions (Command-K), at its usual height. The list holds recorded meetings only, meaning meetings that were recorded, shown by their length or by audio still stored, newest first under month headings with the count of shown recordings, under a Find a meeting field in a page-bar high row. The find field folds capitals and accents, once per title when the list loads and once per letter for the query. A drag inserts the meeting number in digits only. An Option-drag, Option-Return or the row menu inserts the title as one quoted word. Nothing inserted ends with a newline, and the bytes go inside bracketed paste when the program in the terminal asked for it.

Shell and Agent are tabs with one session each. Shell is a plain login shell in the home folder. Agent holds the folder setup of today. New tab, Command-T and the plus add a tab of the shown kind and start no process. Closing a running tab asks first. The permanent notice stands above the terminal on both tabs. Private mode ends every tab and shows the disabled face in place of the whole page. Below 704 unzoomed points of content the list folds behind a Meetings button and opens over the shell, which keeps at least 420 points visible.

The chat window keeps its Terminal face. It shows the page Agent session through `terminalTabs.windowAgentSession`, and the session keeps one host surface at a time, so the window says where the shell is instead of taking the one terminal view from a visible page.

Supporting changes: `FolderMeetingRow` carries whether a recording is still stored, so the list reads it beside the length with no second read. A meeting whose audio was not kept, or was deleted later, stands in the list by its length, as it stands on the meeting pages. `AgentTerminalLaunchPlan.makePlainShell` builds the plain shell plan. `TranscriberUnderlineTabs` takes an `accessibilityTitle` for tabs whose spoken name differs from the drawn label.

No new shared design-system part was added. The page reuses the action bar, the section header with facts, the search field, the underline tabs at page-bar height, the empty state and the item context menu, so no new part needs an entry, a page or a picture. The changed shared part is the tabs accessibility title, recorded in the design-system README and the tabs component page. The wanted changelog and code skill text stands in the lane handover file, because the builder brief reserves those edits to the main session.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Built on branch `layout-022` from the approved drawing `terminal-1`. The drop rule was written as a pure type first, then the per-tab sessions, then the list and the page, then the sidebar and window wiring. The terminal library calls the build used are `send(_:)` for the bytes and `terminalStateSnapshot().bracketedPasteMode` for bracketed paste, in SwiftTerm 1.99.6. Pictures were drawn from invented fixture data only, through a render preview, so no picture started a shell. No test in the new suite starts a shell or an agent. The shells that read a quoted title back run `printf` in a temporary home of their own.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Digits by default, quoted title with Option | A number can never carry shell characters |
| No newline is ever sent | Only the person runs a command |
| Control characters become spaces | A newline inside a title would run the line |
| Shell is a plain shell and Agent is the tab with the setup and the chosen agent, with the permanent notice on both | A person who wants a shell needs no agent setup and content can leave this Mac from either one |
| A drag inserts digits and Option inserts the quoted title | Digits can never carry shell characters and "#" starts a comment in some shells |
| The list shows recorded meetings | The drawn heading counts recordings |
| The floating window keeps its Terminal | The drawing does not show its removal |
| The real command is `meetings get <id>` and the drawn `meetings show` is not added | The command line already returns a meeting that way |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

Run numbers stand in the lane logs under `runs/022/`. Before numbers are the unchanged tree measured once in `runs/002/base/PerformanceBudgetTests.log`.

| Check | Result |
|---|---|
| Convention check | `violations=0` |
| Catalog anchors | `violations=0` after the line shifts of this phase were re-anchored |
| Playbook scenarios | `violations=0` |
| TerminalMeetingFilesTests, AgentTerminal suites, chat window and navigation suites | Passed in run 3 at commit `ec5ed8a13` (200 tests in 14 suites, 0 issues). Run 4 at commit `408d8ea3b` built and drew pictures and the lane refused a further test run on the joined version |
| Performance budget, existing steps | After against before, in instructions: go to Meetings 1051.1 against 1039.3, open a folder 931.6 against 930.2, open a middle meeting 688.6 against 679.4, letter in the list search 91.4 against 90.4, scroll the list 193.1 against 192.6, memory growth 4.1 MB against 2.5 MB |
| Performance budget, new steps | Go to the Terminal page 321.3 stored 340 in run 3. Letter in the terminal list search cost 115.1 with a per-title text search and 416.9 with a Swift byte scan, both over the stored 80. The search folds each loaded title once and scans the folded title bytes with one C byte search per title, the query folded once per letter. That repair compiled and drew in run 4, and its number is still to be measured by the joined full test, so the budget row stays open |
| Repair round 1 | The search folds accents, a meeting whose audio is gone stands in the list by its length, the head is the action bar at 38 points with the tabs and find rows at page-bar height, the list edges share one line and the picture fixture stamps carry no offset so list, shell and meeting page read one time. The new tests compiled in the final build run and did not run, by the code first instruction. No criterion is called Met on them |
| Pictures | 58-terminal at the drawing size, plus agent setup, empty library, folded list and private mode states filed in the screenshot set, and looks at 1000 and 1920 points and at 150 and 200 percent and at 520 points in run 3 and again in the final repair run |

Differences from the drawing `terminal-1`, each with its source:

| Difference | Source |
|---|---|
| The permanent notice stands above the shell, which the drawing does not show | It stood there before this phase above the one shell in every state, and the spec keeps it above the terminal on both tabs |
| The last shell line reads `transcriber-cli meetings get 411` as plain typed words, with no highlight and no caret block | The command line accepts `meetings get <id>` and has no `show` subcommand, a drag inserts digits only without the hash, and a terminal shows the sent bytes as plain text with no chip |
| The list width is the fluid side panel step, not the drawn 310 points | No wider shared step gives 310 at the drawing frame, the fluid share clamps at 284 there and the next step is 344, and the size ladder wins over a drawn number |
| The shell lines stand at the terminal cell pitch, not the drawn 24 points apart | Terminal output rows come from the terminal font and its zoom rule, which the page cannot space further without changing the font |
| Row dates read `10.12.2026 11:03` with a space, not the drawn middle dot | The house date rule `listDateTime` |
| The month heading stands at the shared section header step | The shared part of the design system |
| Sidebar counts and width are the fixture library and the real sidebar, not the mockup chrome | The picture is drawn through the real dashboard |

The operator answer and the tries in the running app are still open. Nobody external has judged the picture pairs yet, so the drawing check does not pass in this phase.

Paperwork pass on 2026-12-28 against the current tree and the joined runs joined-36 (10,046 tests at 24a7e1c93) and joined-34 (at d994873de).

- TerminalMeetingFilesTests passed in joined-36 (tests-60.log rc=0), app/native/tests/transcriber-tests/terminal-meeting-files-tests.swift:16.
- Budget boxes stay open. PerformanceBudgetTests stands in neither joined run.
- Boxes that need a person stay open. They name the operator try, the drawing review, a keyboard try, a VoiceOver pass or a real device, as the row says.
- Strict validation ran in this pass with the strict validate script. Its result stands in the phase commit.

<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. Quoting is exact for zsh, bash and sh only.
2. A program that reads keys one by one may act on typed letters.
<!-- /ANCHOR:limitations -->

---
