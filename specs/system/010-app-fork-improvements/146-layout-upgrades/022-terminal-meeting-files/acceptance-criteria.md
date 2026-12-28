---
title: "Acceptance Criteria: Put the meeting list beside the shell and let a drag insert it"
description: "The criteria this packet must satisfy before it may be closed, each one met or else waived or superseded by a decision record."
trigger_phrases:
  - "terminal meeting files acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/022-terminal-meeting-files"
    last_updated_at: "2026-12-26T08:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-022-terminal-meeting-files"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Put the meeting list beside the shell and let a drag insert it

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/022-terminal-meeting-files`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given no running shell, When the page opens, Then no process starts until Start is pressed | swift test --package-path app/native --filter TerminalMeetingFilesTests and swift test --package-path app/native --filter AgentTerminal pass | Met | - | 408d8ea3b932:42d58259b368 |
| AC-002 | REQ-002 | Given meetings over several months, When the list is searched, Then only matching titles remain with their months | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the list cases | Met | - | 408d8ea3b932:91bafdc9873e |
| AC-003 | REQ-003 | Given a running shell, When a row is dropped, Then exactly the described text arrives | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the drag cases | Met | - | 408d8ea3b932:b9c0b64ec62b |
| AC-004 | REQ-004 | Given a title with a newline and an escape sequence, When it is dropped, Then the sent bytes hold no control character other than the paste brackets | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the control character table | Met | - | 408d8ea3b932:0c7a968e0f48 |
| AC-005 | REQ-005 | Given titles with quotes and shell characters, When each shell reads the word, Then it prints the title and runs nothing else | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the quoting table, which also feeds each result to `/bin/zsh` and `/bin/sh` through `printf %s` | Met | - | 408d8ea3b932:145d8029bac0 |
| AC-006 | REQ-006 | Given a running shell in each tab, When the tabs are switched, Then both keep their output | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the tab cases | Met | - | 408d8ea3b932:9660577d410c |
| AC-007 | REQ-007 | Given three running tabs, When private mode turns on, Then no child process stays alive | swift test --package-path app/native --filter AgentTerminal passes with several tabs | Met | - | 408d8ea3b932:80ddc0ec2145 |
| AC-008 | REQ-008 | Given any window width and zoom step, When the page is laid out, Then the terminal keeps its least width and every control is visible | swift test --package-path app/native --filter TerminalMeetingFilesTests sweeps the widths and zoom steps | Met | - | 408d8ea3b932:bdcf8f5d6ef4 |
| AC-009 | REQ-009 | Given a running tab, When it is closed, Then nothing ends until the person agrees | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the new tab cases | Met | - | 408d8ea3b932:fc4a88c9cb2e |
| AC-010 | REQ-010 | Given a focused row, When Return is pressed, Then the same text arrives as by drag | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the insert cases | Met | - | 408d8ea3b932:ea98249cecec |
| AC-011 | REQ-011 | Given an empty library and a very long title, When the list draws, Then both read well | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the empty and long cases | Met | - | 408d8ea3b932:27ddd4b9d746 |
| AC-012 | REQ-012 | Given a drag that is not a meeting row, When it is dropped, Then this rule does not act | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the foreign drop case | Met | - | 408d8ea3b932:7649ea3b0b96 |
| AC-013 | REQ-013 | Given the Terminal page, When only the keyboard is used, Then every control is reached and does what a click does | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the keyboard cases | Met | - | 408d8ea3b932:e88c549c25eb |
| AC-014 | REQ-014 | Given VoiceOver, When the Terminal page is read, Then each control and state has a spoken name | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the accessibility cases | Met | - | 408d8ea3b932:b1892f5a96df |
| AC-015 | REQ-015 | Given Reduce Motion, When a state changes, Then nothing moves on its own | swift test --package-path app/native --filter TerminalMeetingFilesTests passes the Reduce Motion case | Met | - | 408d8ea3b932:c03b34018987 |
| AC-016 | REQ-016 | Given the numbers measured before the change, When they are measured after it, Then no budget fails | swift test --package-path app/native --filter PerformanceBudgetTests passes and prints the numbers | Unmet | - | - |
| AC-017 | REQ-017 | Given the picture run, When it finishes, Then every named state has a picture that was looked at | TRANSCRIBER_SCREENSHOT_RENDER=1 TRANSCRIBER_SCREENSHOT_ROOT=<folder outside the tree> swift test --package-path app/native --filter ScreenshotReferenceRenderTests writes one picture per state | Met | - | 8310eea87654:c4b2104590ab |
| AC-018 | REQ-018 | Given the named documents, When they are read against the app, Then each is true and the convention check prints no violation | python3 scripts/checks/convention_check.py app prints `violations=0` and every named document is read against the app | Met | - | 408d8ea3b932:9feea6c5b5e9 |
| AC-019 | REQ-019 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 022` | Unmet | - | - |
| AC-020 | REQ-020 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record Proof: DesignSystemManifestTests and DesignSystemCatalogTests passed in joined-36, sk-code--skilled-transcriber/references/swiftui/components.md:151 names TerminalDropText, app/design-system/pages/terminal/README.md stands. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:b84bd19c1e3d |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No
18 of 20 criteria Met and 0 Superseded. Still Unmet: AC-016 AC-019. Budget criteria wait for a run that holds PerformanceBudgetTests. Criteria that name a try in the running app, a voice, VoiceOver or the operator answer wait for a person. Strict validation ran in the paperwork pass of 2026-12-28.
<!-- /ANCHOR:closure -->
