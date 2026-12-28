---
title: "Feature Specification: A test tool that finds interface faults like a person would"
description: "A Debug-only fact layer and a suite that opens every page hidden with invented data, measures the seven rules and stored Markdown marks, and finds today's and planted faults with few false finds."
trigger_phrases:
  - "interface finder"
  - "finder of interface faults"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop/006-finder"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the child packet from the approved plan and the lane order of 28 December"
    next_safe_action: "The main session records the order in the parent loop"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149-006"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: A test tool that finds interface faults like a person would

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, operator feedback of 2026-12-28 |
| **Status** | In Progress |
| **Created** | 2026-12-28 |
| **Branch** | `join-1225` |
| **Parent Spec** | ../spec.md |
| **Phase** | 6 of 10 |
| **Predecessor** | 005-notes-bubble-and-colours |
| **Successor** | 007-sweep |
| **Handoff Criteria** | The finder suite finds today's ten known faults and the planted faults, checks rule 7 gray inks and stored Markdown marks, and holds no facts in a release build |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

**Scope Boundary**: The finder probe, its fact modifier, its suite, findings output, exceptions file and docs. The sweep uses the finder; repairs belong to 007.

**Dependencies**:
- none; it waits for nothing in the parent graph and boots the sweep

**Deliverables**:
- Debug-only fact modifier on shared parts
- Finder suite with twelve checks and real-use data matrix
- findings.json and findings.md output, exceptions file
- Proof on commit 29f7f2350, planted faults and hidden list run by the main session; report
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The approved plan: "The finder opens every page in a hidden window with invented data and measures the rules. It builds on `rendered-view-probe.swift`, `meeting-page-probe.swift` and `state-shot-catalog.swift`." The owner asked for a loop that finds the same kind of UI faults over the whole app and improves them. The plan proof says: "it must find today's faults on the version before their repair, plus planted faults. Half of these stay unknown to its builder and protected."

### Problem Statement
Our checks compare pictures of single parts with short invented names. A picture shows no pointer, click, focus or tooltip, and nobody judged a row as a whole, so the seven rules went unmeasured.

### Purpose
One finder suite opens every page hidden with invented data, measures the seven rules and stored Markdown marks from Debug-only facts and reports weighted findings with pictures, with few false finds and in under ten minutes.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ git ls-files app/native/tests/transcriber-tests | grep -E "rendered-view-probe|meeting-page-probe|state-shot-catalog"
app/native/tests/transcriber-tests/meeting-page-probe.swift
app/native/tests/transcriber-tests/rendered-view-probe.swift
app/native/tests/transcriber-tests/state-shot-catalog.swift
```
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- **Facts, Debug only:** shared text, buttons, fields, rows, tabs, menu rows and icons report what they need and what they got (width), text size, frame, kind of pointer, area that reacts, role, ink role and the row they stand in. One small modifier, switched on by the finder alone. A release build holds none of it: prove it.
- **Checks:** the ten base checks: text cut beside free room; left and right edges that differ within a page; neighbours in one row with another height or centre line; a clickable thing without hand or whose area is smaller than its row; more than one click until typing works (press it, then ask the window who gets the keys); a focus ring round more than the input; an icon button or bare icon without word and tooltip; cut text without its full text on hover; more than one text size among the controls of one row; fixed height above a list in points. Two more checks make twelve: rule 7 gray ink on a value, a name, a task, running text or the label of something that works, with the inks per kind; and stored Markdown marks shown to a person, where no visible text holds `**`, `__`, backticks or a leading `#` outside a code block or a source editor.
- **Rule 7 inks per kind:** `textPrimary` (white) for a name, task, value, a row someone opens, button or link label, chosen tab or choice and a big figure; `textRow` (off white) for running text (notes, transcript, summary, excerpt, chat answer), description, message, empty state, error, consent text and an icon that does something; `textTertiary` (gray) only for section captions, column heads, form labels, facts beside a thing (date, time, count, size, source, state word), hints in empty fields, disabled controls and marks beside words; `textLabel` only for a tab or choice that is not chosen; `textSecondary` and `textReading` go.
- **Stored Markdown marks check:** flags any visible text with `**`, `__`, backticks or a leading `#` outside a code block or a source editor, in a title, list, menu, tooltip, notification, search row, export name or VoiceOver label.
- **Data like real use:** names of 60 letters, 300 meetings, 40 folders four deep, people without a name, an empty week and a full one, Privacy on and off, features off, panel open and closed. Sizes 1024, 1440, 1920 and 2560 points, 100 and 150 percent. Not every combination: say how you chose so that each pair of values meets at least once.
- **Reach:** every page in `app/design-system/pages`, every menu, sheet and Settings page, the notch, notices, recording pill, menu bar and onboarding. A list of what it cannot open stands in the report, no silent gap.
- **Output:** `findings.json` and `findings.md` with page, element, rule (1 to 7), measured values, state, picture and weight. P0 function out of reach, P1 a rule broken, P2 taste. The same cause in many places is one finding with a list. Exceptions stand in a short file with a reason each, and a stale exception fails.
- **Proof:** on commit `29f7f2350` it finds the ten known faults of 28 December: Day cut to "D…" in the calendar bar, Stop lower than the meeting beside it, dropdowns far wider than their content, a meeting name cut in the week beside free room, Add in People needing two clicks, the ring round Job title, the search row in People ending before its table, the text size of the search field beside New folder, the bare fold arrow and the speaker icon without words. Also plant six faults of your own and find them. The main session holds a hidden list of eight planted faults and runs it itself; the repository file `scripts/finder-heldout.json` carries the ten known faults and only the hidden list's count 8 and sha256, never its entries. `verify_item.py finder` reads the hidden list from the path in `FINDER_HIDDEN`, checks its sha256 against that file, and exits 1 with a clear line when it is missing. The builder never searches for or reads the hidden list, and the main session tells the builder only the count found.
- **False finds:** false finds cost more than misses; open the picture of every P1 before reporting and mark each true or false. Under one in ten false, or the check is not done.
- **Time and suite:** a full run takes under ten minutes on one build line, a run on one page under one. It becomes a suite `InterfaceFinderTests` in `app/native/tests/transcriber-tests/ui-finder-tests.swift` with a filter of its own, outside the normal run until the pages are clean.
- Built on `rendered-view-probe.swift`, `meeting-page-probe.swift`, `state-shot-catalog.swift` and the cut check of `SidebarNameTip`. No second probe beside them.
- Docs: code skill and design system guide how to run and read it. Report `live/finder/report.md`.

### Out of Scope
- Repairs of the faults it finds; the sweep of `007-sweep` repairs them.
- Running the finder inside the normal suite run before the pages are clean.
- A second probe beside the three named probes.
- Measuring private library content; all data is invented.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| | `app/native/tests/transcriber-tests/ui-finder-tests.swift` | Create | `InterfaceFinderTests` suite and checks |
| | `app/native/tests/transcriber-tests/rendered-view-probe.swift`, `meeting-page-probe.swift`, `state-shot-catalog.swift` | Modify | Shared Debug-only fact reporting and page reach |
| | `app/native/sources/native-app/design-system/` shared parts | Modify | One Debug-only fact modifier |
| | `app/native/tests/transcriber-tests/finder-heldout.json` | Reference | The finder file lives at `149-ui-quality-loop/scripts/finder-heldout.json` and holds the ten known faults and only the hidden count and sha256; the main session holds and runs the hidden list itself |
| | `app/design-system/`, `sk-code--skilled-transcriber/` | Modify | How to run and read the finder |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/tests/transcriber-tests/ui-finder-tests.swift
app/native/tests/transcriber-tests/rendered-view-probe.swift
app/native/sources/native-app/design-system/
specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/finder-heldout.json
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | Shared text, buttons, fields, rows, tabs, menu rows and icons report needed and given width, text size, frame, pointer kind, reactive area, role, ink role and row through one Debug-only modifier switched on by the finder alone; a release build holds none of it, proved. |
| REQ-002 | The finder checks the ten base rules: cut text beside free room, differing page edges, row neighbours with different height or centre line, clickable without hand or smaller area than its row, more than one click until typing works, focus ring round more than the input, icon button or bare icon without word and tooltip, cut text without full text on hover, more than one text size among controls of one row, fixed height above a list in points. |
| REQ-003 | Real-use data: 60-letter names, 300 meetings, 40 folders four deep, people without a name, empty and full week, Privacy on and off, features off, panel open and closed; sizes 1024, 1440, 1920, 2560 points at 100 and 150 percent, with each pair of values meeting at least once and the choice stated. |
| REQ-004 | It reaches every page in `app/design-system/pages`, every menu, sheet and Settings page, the notch, notices, recording pill, menu bar and onboarding; the list of what it cannot open stands in the report with no silent gap. |
| REQ-005 | It writes `findings.json` and `findings.md` with page, element, rule, measured values, state, picture and weight P0/P1/P2, joins one cause across places into one finding, and keeps exceptions in a short reasoned file where a stale exception fails. |
| REQ-006 | On commit `29f7f2350` it finds the ten known faults of 28 December and six planted faults of its own; the main session runs the hidden eight fault list itself and reports how many it found. |
| REQ-007 | Every P1 finding's picture is opened before reporting and marked true or false; false finds stay under one in ten. |
| REQ-008 | A full run takes under ten minutes on one build line and a page run under one minute; it becomes the suite `InterfaceFinderTests` in `ui-finder-tests.swift` with its own filter, outside the normal run until pages are clean. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-009 | It builds on `rendered-view-probe.swift`, `meeting-page-probe.swift`, `state-shot-catalog.swift` and `SidebarNameTip.isCut`, with no second probe. |
| REQ-010 | The code skill and design system guide say how to run and read it; the report stands at `live/finder/report.md`. |
| REQ-011 | The finder checks rule 7 gray ink: it flags gray ink on a value, a name, a task, running text or the label of something that works, with the inks per kind: `textPrimary` white for names, tasks, values, row names and labels of working things; `textRow` off white for running text and descriptions and icons that do something; `textTertiary` gray only for captions, facts beside a thing, empty hints, disabled and pointing marks; `textLabel` only for unchosen tab or choice; `textSecondary` and `textReading` gone. |
| REQ-012 | The finder checks stored Markdown marks shown to a person: no visible text holds `**`, `__`, backticks or a leading `#` outside a code block or a source editor, in titles, lists, menus, tooltips, notifications, search rows, export names and VoiceOver labels. |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: `python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/verify_item.py finder` prints PASS, and with `FINDER_HIDDEN` missing it exits 1 with a clear line.
- **SC-002**: On `29f7f2350` the ten named faults plus six planted faults are found; the main session runs the hidden eight fault list itself and reports the count found.
- **SC-003**: False P1 finds stay under one in ten, a release build contains no fact layer, and a full run takes under ten minutes, a page run under one.
- **SC-004**: `InterfaceFinderTests` prints `issues 0`, the twelve checks include rule 7 gray ink and stored Markdown marks, and the report names what it cannot open.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Dependency | The three existing probes | A second probe would duplicate work | Reuse and extend the three named probes only |
| Dependency | Commit `29f7f2350` for the proof | History moves on | The proof names the base commit; fault fixtures are invented |
| Risk | The builder sees the hidden list | Proof loses value | The main session holds the hidden list and runs it itself; the repository carries only its count and sha256 and the builder is told only the count found |
| Risk | Gray inks of rule 7 vary by page | Medium | The finder reads the ink role from the fact modifier and maps each kind to its token as the rule names |
| Risk | Stored Markdown marks hide in labels or menus | Medium | The finder scans visible text of titles, lists, menus, tooltips, notifications, search rows, export names and VoiceOver labels for `**`, `__`, backticks and leading `#` outside code blocks and source editors |
| Risk | False finds flood the sweep | High | Open every P1 picture before reporting; under one in ten false or the check is not done |
| Risk | Debug facts leak into Release | High | One modifier switched on by the finder; test that a release build holds none |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
- **NFR-P01**: A full finder run stays under ten minutes on one build line and a page under one minute.
- **NFR-P02**: The fact modifier is compiled out of a release build and adds no runtime cost there.

### Security
- **NFR-S01**: All data is invented; private pictures never go to a worker and never enter findings.
- **NFR-S02**: The hidden planted list is held by the main session and run by it; the finder file in the repository carries only the ten known faults and the hidden count and sha256, and it is protected from edits.

### Reliability
- **NFR-R01**: The same cause in many places is one finding with a list, and a stale exception fails.
- **NFR-R02**: Findings name page, element, rule, measured values, state, picture and weight.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty input: an area with no fault writes an empty findings list and says the area was opened.
- Maximum input: long invented names, 300 meetings, 40 folders four deep, 2560 wide and 150 percent still run under the time budget.
- Failure path: a page the finder cannot open is listed in the report, never silently skipped; a stale exception fails the run.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 20/25 | Probe facts, twelve checks including rule 7 gray and stored marks, page reach, output and proof |
| Risk | 14/25 | Wide reach, false finds and release leakage |
| Research | 9/20 | Three probes and the known faults already exist |
| **Total** | **43/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- **Not decided:** how many of the hidden eight fault list the finder finds; the main session holds the list and runs it itself, and tells the builder only the count found.
- **Not decided:** the pages it cannot open in a hidden window; the report lists them with the reason, no silent gap.
- **Not decided:** the exact choice of which data pairs meet; the report states how the choice covers every pair at least once.
- **Not decided:** the short reasoned exception list; it is written with the finder and a stale one fails.
<!-- /ANCHOR:questions -->

---
