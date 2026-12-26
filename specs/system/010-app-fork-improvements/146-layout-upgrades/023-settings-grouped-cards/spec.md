---
title: "Feature Specification: Settings in cards grouped by when they apply"
description: "Settings stand in cards named after the moment they apply, dependent rows sit under their switch and the menus of a card share one width."
trigger_phrases:
  - "settings grouped cards"
  - "phase 23 settings grouped cards"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Settings in cards grouped by when they apply

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, approved layout |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 23 of 33 |
| **Predecessor** | 022-terminal-meeting-files |
| **Successor** | 024-models-jobs |
| **Handoff Criteria** | Every setting of the table in scope is found in its new place by the settings search |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 23** of the Build the approved page layouts specification.

**Scope Boundary**: The Settings page and its panes. The insides of Models and Shortcuts belong to phases 024 to 026.

**Dependencies**:
- Phase `001-shared-page-parts` for the shared card, heading and row parts

**Deliverables**:
- Panes with groups named after when they apply
- Indented dependent rows and one menu width per card
- Three new sections: Notifications, Calendar and Privacy
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

"A" for the settings drawing in round 1, with no note. In round 4, for all pages: "Improve design make more consistent and balanced, details etc Check sk code frontend and apply good design principles". Approved without a note in round 5.

### Problem Statement
The Meetings pane is one long list of eight headings named after features. A setting that only counts while a switch is on stands level with that switch. Menus and fields share a 275 point column, so a switch and a menu end far from their words. Permissions, notifications and calendars are buried inside General and Meetings.

### Purpose
A person finds a setting by the moment it works and sees at once which switch it depends on.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root.

```text
$ grep -n '^    case general, dictation' app/native/sources/native-app/settings-page.swift
18:    case general, dictation, meetings, appearance, experimental, models, shortcuts, about

$ grep -c 'SettingsGroup(\|settingsSection(' app/native/sources/native-app/settings-view.swift
28

$ grep -n 'static var controlWidth' app/native/sources/native-app/design-system/organisms/setting-row.swift
12:    static var controlWidth: CGFloat { rem(275) }

$ grep -rniE 'audioRetention|delete audio after' app/native/sources || echo 'no match'
no match
```

There are eight sections and one 275 point control column. The app has no setting that deletes audio after a time.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Regroup the panes by when a setting applies, as the table below says
- Indent dependent rows under their switch or choice and show them disabled while the switch is off
- Give the menus of each card one width that fits the longest name, from 160 up to 240 points
- Add the Notifications, Calendar and Privacy sections and keep Appearance, Experimental and About
- Move the search field to the top of the section list
- Move the search index, the jump list and the links that open a section with the rows

### Out of Scope
- Deleting audio after a time and the switch for automatic summaries. Both rows and their functions belong to phase `031-audio-cleanup-and-automatic-summary`, which is built after this one
- A template per folder, because folders hold no template
- The inside of Models and Shortcuts, which phases 024 to 026 plan

### What changes for the person
- Meetings stands above Dictation in the section list.
- The section list grows from eight entries to eleven.
- Permissions and the two clear history rows move from General to Privacy.
- Calendars move from Meetings to the new Calendar section.
- Scheduled meetings, auto-detected meetings and the default action move from Meetings to Notifications.
- The full-screen notice and its lead time stay in Meetings under "Before a meeting".
- Dependent rows that are hidden today stay visible and disabled while their switch is off.
- Menus are narrower than today. A name longer than 240 points is cut in the middle and shown whole on hover.
- Group headings change, so the jump list and search results name new places.

### How each setting moves over

Today the page has eight sections: General, Dictation, Meetings, Appearance, Experimental, Models, Shortcuts and About. The new order is General, Meetings, Dictation, Models, Shortcuts, Notifications, Calendar, Privacy, Appearance, Experimental and About. No setting is removed. Two drawn rows are new functions of phase 031 and this phase shows neither. A name after "under" means the row is indented under that switch or choice.

| Setting | Today | New place |
|---|---|---|
| Launch at login, with its approval prompt | General, Startup | General, "When the app starts" |
| Open dashboard on launch | General, Startup | General, "When the app starts" |
| Sync with iPhone or iPad, linked device, reset sync | General, iCloud sync | General, "Sync and storage" |
| App data and downloaded models | General, Local storage | General, "Sync and storage" |
| Microphone, Accessibility, Input Monitoring, Screen Recording, System Audio and Calendars permissions, Restart app | General, Permissions | Privacy, "Permissions" |
| Clear dictation history, clear meeting history | General, Data | Privacy, "Your history" |
| Stop recording when a meeting ends (drawn as "Stop recording automatically") | Meetings, Recording | Meetings, "Recording" |
| Countdown before stopping, Silence safety net | Meetings, Recording | under Stop recording |
| Wait before stopping, Merge short gaps, Start a new meeting after a gap | Meetings, Recording, Advanced call-end timing | under Stop recording, same fold |
| Save meeting recording (drawn as "Keep meeting audio"), three choices: Never, Ask every time, Always | Meetings, Recording | Meetings, "Recording" |
| Recording format, Re-transcribe after each meeting | Meetings, Recording | under Keep meeting audio |
| Auto-record calendar meetings, Capture mode | Meetings, Recording | Meetings, "Recording" |
| Meeting overlay (drawn as "Show a full-screen notice") | Meetings, Meeting notifications | Meetings, "Before a meeting" |
| Overlay lead time (drawn as "Reminder time") | Meetings, Meeting notifications | under the full-screen notice |
| Meeting microphone, Live transcript model, Show transcript on hover | Meetings, Transcription | Meetings, "During a meeting" |
| Cohere, Bodhan, Whisper and Nemotron language, Bodhan output | Meetings, Transcription | under the model they belong to |
| Identify in-room speakers, Remember voices, Name speakers automatically, Show live speaker names | Meetings, Transcription | Meetings, "During a meeting" |
| Filter speaker bleed from microphone lines | Meetings, Transcription | Meetings, "During a meeting" |
| Microphone bleed overlap threshold | Meetings, Transcription | under the bleed filter |
| Screen context | Meetings, Meeting context | Meetings, "During a meeting" |
| Final transcript and its consent row | Meetings, Transcription | Meetings, "After a meeting" |
| Default template | Meetings, Meeting notes | Meetings, "After a meeting" |
| Manage templates, Summary retries | Meetings, Meeting notes | Meetings, "After a meeting" |
| Summary data notice, Summary provider, Locate existing Claude Code, Chat default model | Meetings, Meeting summaries | Meetings, "Summaries" |
| Account, API key, Model, Thinking, Custom model ID, Workspace ID, Ollama URL, LM Studio URL, custom executable path, Output token limit | Meetings, Meeting summaries | under Summary provider |
| Custom endpoint: API format, Endpoint, HTTPS setup, API key, API key command, setup note, Headers, Model | Meetings, Meeting summaries | under Summary provider |
| Auto-export meetings | Meetings, Auto export | Meetings, "After a meeting" |
| Destination folder, Content, File format | Meetings, Auto export | under Auto-export |
| Delete audio after (drawn under "Keep meeting audio") | Not in the app | Meetings, "Recording", added by phase 031 |
| Write a summary automatically | Not in the app | Meetings, "After a meeting", added by phase 031 |
| Enable post-meeting hook, Hook details | Meetings, Advanced | Meetings, "After a meeting" |
| Hook script, Timeout | Meetings, Advanced | under the hook switch |
| Scheduled meetings, Auto-detected meetings | Meetings, Meeting notifications | Notifications, "When a meeting starts" |
| Reminder timing | Meetings, Meeting notifications | under Scheduled meetings |
| Muted apps list | Meetings, Meeting notifications | under Auto-detected meetings |
| Default action | Meetings, Meeting notifications | Notifications, "When a meeting starts" |
| Calendar note and New event button, Calendar reminder on Meetings, Upcoming meetings, Only show events with a meeting link | Meetings, Calendars | Calendar, "Upcoming meetings" |
| Calendar accounts, Mac calendars and their checks, account events, event form | Meetings, Calendars | Calendar, "Your calendars" |
| Provider, OpenAI API key, Model and Connection, Dictation or Fallback model, language rows, Bodhan output | Dictation, Speech recognition | Dictation, "Speech recognition" |
| Mistral API key, Connection, Privacy mode, use switches, Languages you speak | Dictation, Mistral | Dictation, "Mistral" |
| Dictation microphone | Dictation, Transcription | Dictation, "While you speak" |
| Watch text appear during hands-free mode, Pause media, Mute system audio, App context, Screen OCR context | Dictation, Speech recognition and Advanced | Dictation, "While you speak" |
| AI transcript cleanup | Dictation, Dictation cleanup | Dictation, "When you stop" |
| Cleanup preset or prompt, Manage presets, Cleanup source, Cleanup model and the account rows of the chosen source | Dictation, Dictation cleanup | under AI transcript cleanup |
| Paste shortcut, Dictionary suggestions | Dictation, Advanced and Transcription | Dictation, "When you stop" |
| App formatting: app rules, templates and footnote | Dictation, App formatting | Dictation, "When you stop" |
| Menu bar icon, Show hotkey in menu bar, Play sound effects, Show next meeting in menu bar | Appearance | Appearance, unchanged |
| Recording indicator style, Keep visible when idle, Position, Show keyboard shortcut on hover | Appearance | Appearance, unchanged |
| Themes and overlay artwork quality, Marauder’s Map once unlocked | Appearance | Appearance, unchanged |
| Computer Use: Enable planner, provider, account, model, Thinking, Execution timeout | Experimental | Experimental, the rows under Enable planner |
| Quill: Rewrite selected text, sounds, writing model source and model with its account rows | Experimental | Experimental, the rows under Rewrite selected text |
| Cotypist: typeahead switch, model, length, frequency, word completion, pause, on-screen text, quiet apps | Experimental | Experimental, the rows under the typeahead switch |
| Model rows | Models | phases 024 and 025 |
| Shortcut rows and options | Shortcuts | phase 026 |
| Support, problem report, issue prompts, app data, licences, notices, model terms, acknowledgements, sharing, updates | About | About, unchanged |

### Decisions of the planner

- Appearance and Experimental keep a place in the section list, below Privacy. Reason: the drawing leaves them out and their settings must stay reachable.
- Keep meeting audio stays a menu with Never, Ask every time and Always. Reason: a switch would lose "Ask every time".
- No text speaks of a folder’s template. Reason: folders hold no template.
- A menu is at least 160 points and each card has one width that fits its longest name, up to 240. Reason: a fixed 160 cuts long model names.
- "Jump to section" stays beside the Meetings title. Reason: it is in the app today and the drawing does not replace it.
- "Delete audio after" and "Write a summary automatically" are built by phase 031, as the operator answered on 2026-12-26 with "Build both". Reason: no row is shown before it does something.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/settings-view.swift` | Modify | Panes, groups, indented rows |
| `app/native/sources/native-app/controller.swift` | Modify | Links that open Permissions go to Privacy |
| `app/native/sources/native-app/settings-page.swift` | Modify | Sections, order, search field in the list, narrow header |
| `app/native/sources/native-app/settings-section-list.swift` | Modify | Destinations and search index follow the rows |
| `app/native/sources/native-app/settings-section-bar.swift` | Modify | Titles of the new sections |
| `app/native/sources/native-app/app-state.swift` | Modify | Pane cases for Notifications, Calendar and Privacy |
| `app/native/sources/native-app/mistral-connection-settings.swift` | Modify | Its rows use the card and menu width |
| `app/native/sources/native-app/dictation-formatting-settings-view.swift` | Modify | Menu width |
| `app/native/sources/native-app/design-system/organisms/setting-row.swift` | Modify | Indented row and one menu width per card |
| `app/native/sources/native-app/design-system/organisms/setting-control.swift` | Modify | Menus take the one width |
| `app/native/tests/transcriber-tests/settings-grouped-cards-tests.swift` | Create | Mapping, indent, widths, keys |
| `app/native/tests/transcriber-tests/settings-section-list-tests.swift` | Modify | Index follows the panes |
| `app/native/tests/transcriber-tests/settings-state-shots.swift` | Modify | Pictures |
| `app/design-system/README.md` | Modify | Settings rules |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/settings-view.swift
app/native/sources/native-app/settings-page.swift
app/native/sources/native-app/settings-section-list.swift
app/native/sources/native-app/design-system/organisms/setting-row.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-001 | Every row of the table "How each setting moves over" is drawn in its new place with the same setting id, value and action. No stored key changes. | `swift test --package-path app/native --filter SettingsGroupedCards` compares the set of rows per pane with the table and prints `issues 0` |
| REQ-002 | The settings search finds every row and opens the section and heading where it now stands. Links from other pages that open a section still land on their rows, also the permission recovery links that open General today and then open Privacy. | `--filter SettingsSectionList` prints `issues 0` |
| REQ-003 | The Meetings pane shows the title "Meetings" and the cards "Recording", "Before a meeting" and "After a meeting" as drawn. "Recording" holds Stop recording automatically ("Stop when the call ends.") and Keep meeting audio ("Save audio on this Mac for playback on the meeting page."), followed by Auto-record calendar meetings and Capture mode. "Before a meeting" holds Show a full-screen notice with Reminder time under it. "After a meeting" holds Default template. "During a meeting" and "Summaries" are two further cards for the rows the drawing does not show. | `--filter SettingsGroupedCards` reads the headings and row order and prints `issues 0`, with a picture beside the drawing |
| REQ-004 | A dependent row is indented 24 points under its switch or choice. With the switch off it stays in place, is disabled and says so to VoiceOver. | `--filter SettingsGroupedCards` toggles each parent and prints `issues 0` |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-005 | The menus of one card share one width. It fits the longest name in that card, is at least 160 points and at most 240. A name that does not fit is cut in the middle and stands whole in the help tag and VoiceOver. Text fields keep the 275 point column. | `--filter SettingsGroupedCards` measures every menu and prints `issues 0` |
| REQ-006 | The section list reads General, Meetings, Dictation, Models, Shortcuts, Notifications, Calendar, Privacy, Appearance, Experimental and About, with the search field "Search settings…" above it. The last section and the back and forward history work as before. | `--filter SettingsWindow` prints `issues 0` |
| REQ-007 | The page follows the window width. Lengths are rem tokens, size ladder steps or named constants of their component. Page lengths use `TranscriberFluidLength`. It holds from the smallest window to 1920 points at 100, 150 and 200 percent. Below a 1024 point window the section list becomes one menu above the page. A menu or field that no longer fits drops under its label. | `swift test --package-path app/native --filter Settings` sweeps window widths and prints `issues 0`. `python3 scripts/checks/convention_check.py app` prints `violations=0` |
| REQ-008 | Every control can be reached and used from the keyboard. Up and Down move through the sections, Tab moves through rows, Command-F goes to the search, Command-K opens the actions and back and forward step through sections. | `swift test --package-path app/native --filter Settings` prints `issues 0`, then the operator tries it |
| REQ-009 | VoiceOver reads every control with its name, value and state. A child row also says which switch it depends on. | Accessibility expectations in `app/native/tests/transcriber-tests/settings-grouped-cards-tests.swift` print `issues 0`, then one pass with VoiceOver |
| REQ-010 | With Reduce Motion on, folds open and rows change state without movement. | `app/native/tests/transcriber-tests/settings-grouped-cards-tests.swift` checks the reduced motion path and prints `issues 0` |
| REQ-011 | No search, scroll or resize step is slower than before this phase. | `swift test --package-path app/native --filter PerformanceBudgetTests` and `--filter WindowResize` print `issues 0`, with numbers before and after |
| REQ-012 | The picture run holds these states: Meetings as drawn, Meetings with every parent off, General, Notifications, Calendar, Privacy, the narrow window with the section menu and 200 percent at the smallest window. | The screenshot reference run writes one picture per state from `app/native/tests/transcriber-tests/settings-state-shots.swift` |
| REQ-013 | Documents and the changelog say what was built and nothing more: `app/design-system/README.md`, `app/feature-catalog/app-shell/settings-window.md`, its playbook file and `app/changelog/`. | `python3 scripts/checks/convention_check.py app`, `check_catalog_anchors.py` and `check_playbook_scenarios.py` print no violation and the changelog shape check passes |
| REQ-014 | Blocks the phase: the built page matches its approved drawings `settings-1` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 023` prints `RESULT: PASSED` |
| REQ-015 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Every setting of the table is reachable and none has a new stored key.
- **SC-002**: The three drawn cards of Meetings match the drawing in a picture at 1120 points.
- **SC-003**: The operator finds three settings by browsing in the next installed version.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | A row is lost while rows move between panes | High | The inventory test compares the drawn ids with the table |
| Risk | `settings-view.swift` is large and other work edits it | Medium | One pane per commit, rebased before each |
| Risk | Eleven sections do not fit the narrow header tabs | Medium | Below the list threshold the sections are one menu |
| Dependency | Phase `001-shared-page-parts` | High | No card work starts before it |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: A pane builds no more row views per resize step than it does today.

### Security

- **NFR-S01**: No setting value and no key is written to a log.

### Reliability

- **NFR-R01**: A missing or unknown stored section opens General.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Cotypist is not bundled, so its card is absent.
- No calendar access: the Calendar section still shows its rows and the access card.
- A very long custom template or folder path in a menu or field.
- A search while a dependent row is disabled still finds it.
- Privacy mode on, so hosted rows are blocked with their reason.
- A model is not downloaded, so the menu keeps its Download step.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 19/25 | About 113 indexed rows in 31 headings move or restyle |
| Risk | 16/25 | A lost or mislinked setting is the main danger |
| Research | 7/20 | Inventory of rows not in the search index |
| **Total** | **42/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

None. Each question is settled under Decisions of the planner.
<!-- /ANCHOR:questions -->

---
