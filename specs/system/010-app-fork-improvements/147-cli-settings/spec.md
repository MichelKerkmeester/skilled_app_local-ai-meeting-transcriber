---
title: "Feature Specification: transcriber-cli reads and changes app settings"
description: "transcriber-cli lists, reads, changes and resets the settings that Settings shows, through one shared table in TranscriberCore, the running app when it runs and one key of config.json when it is closed."
trigger_phrases:
  - "cli settings"
  - "transcriber-cli settings"
  - "change app settings from the command line"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: transcriber-cli reads and changes app settings

<!-- SPECKIT_LEVEL: 1 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA
| Field | Value |
|-------|-------|
| **Level** | 1 |
| **Priority** | P1, operator request of 2026-12-27 |
| **Status** | In Progress |
| **Created** | 2026-12-27 |
| **Branch** | `layout-cfg` |
| **Parent** | `specs/system/010-app-fork-improvements` |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE
### Problem Statement
A session can read meetings and folders but cannot read or change a setting. Every setting change needs a hand in Settings.

### Purpose
The command line lists and changes plain settings, refuses the ones that need Settings, and proves each change by reading it back.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior
```text
$ grep -n "struct AppConfig" app/native/sources/native-app/models.swift
2249:struct AppConfig: Codable, Equatable {
```
The setting definitions stand in the app target. The command line target cannot read them. Config keys and defaults stand in `models.swift`.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE
### In Scope
- Add `transcriber-cli settings list`, `get`, `set` and `reset` with `--changed` and `--json` on `list` and the shared JSON envelope.
- Move the pure data of a setting (id, label, section, config key, kind, choices and default) to one table in TranscriberCore. The app keeps its appliers and reads labels and choices for shared entries from the table.
- Hand a change to the running app through a request and reply relay when the app runs. Write one key of `config.json` through the shared config file code when the app is closed.
- Refuse secrets, paths, deletion settings, permission settings and download settings with the place in Settings. Refuse recording-sensitive settings while a meeting records.
- Bring the documents along. The CLI README, the skill, the feature catalog, a playbook scenario, the README command list and one changelog line change in the same branch.

### Out of Scope
- Writing `config.json` beside a running app. The app runs, so the relay applies the change or the command refuses.
- Setting a model, a shortcut key, a microphone, a calendar row or a language. Those rows stay in Settings and Models.
- Printing a key, a token, a sign-in or a path. They show as set or not set.
- Changing `settings-view.swift`. The settings pages lane owns that file.

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/native/sources/transcriber-core/settings-catalog.swift` | Create | The one table and the apply relay contract |
| `app/native/sources/native-app/settings-definitions.swift` | Modify | Shared labels and choices come from the table |
| `app/native/sources/native-app/settings-apply-relay.swift` | Create | The running app applies a relayed change |
| `app/native/sources/native-app/controller.swift` | Modify | Starts and stops the relay |
| `app/native/sources/transcriber-cli/settings-command.swift` | Create | The four commands |
| `app/native/sources/transcriber-cli/cli.swift` | Modify | Registers the group and its spec entries |
| `app/native/tests/transcriber-tests/settings-command-tests.swift` | Create | Command tests on an invented folder |
| `app/native/tests/transcriber-tests/settings-catalog-tests.swift` | Create | Parity tests for the table and the definitions |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set
```text
app/native/sources/transcriber-core/settings-catalog.swift
app/native/sources/transcriber-cli/settings-command.swift
app/native/sources/native-app/settings-definitions.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS
REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | `settings list` prints every setting Settings shows by section with id, label, value now, default and choices, and `--changed` prints only values that differ from the default. | An invented-folder run shows a changed and an unchanged row |
| REQ-002 | `settings get`, `set` and `reset` act on one setting. `set` and `reset` change nothing without `--yes`, print the old and the new value and read the change back. | Tests on an invented folder prove each write and each refusal |
| REQ-003 | One table in TranscriberCore serves the app and the command line. A test fails when a setting stands in one and not in the other, when a shared label or choice differs and when a shared default differs. | The parity suite passes and names a removed row in a scratch check |
| REQ-004 | The app runs, so the relay applies the change with the same effects as a click in Settings and answers. The app is closed, so the command writes one key through the shared config file code, keeps every other key, the file mode and a dated backup and writes in one step. It never writes beside a running app. | Relay tests stand in a fake, closed writes keep an unknown key and the mode |
| REQ-005 | Keys, tokens, sign-ins and paths show as set or not set and are not settable. A deletion, permission or download setting is listed and `set` refuses it with the place in Settings. | Tests prove no secret value stands in any output |
| REQ-006 | While a meeting records, `set` refuses a setting that changes a running recording and says so. | The relay refuses a recording-sensitive setting in a test. The closed path runs no recording |
| REQ-007 | The default of `call_end_countdown_seconds` is 30 and stored values stay. | The parity suite reads the default from an empty config |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-008 | A wrong id names the nearest ids and a wrong value names the choices. | Refusal tests pass |
| REQ-009 | The documents follow in the same branch. | The lane checker prints no FAIL and violations 0 |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA
- **SC-001**: On an invented folder, `settings list` shows sections and `settings list --changed` shows only the invented changed value.
- **SC-002**: `settings set call_end_countdown_seconds 15 --yes` prints the old and the new value and a later `get` reads 15 back.
- **SC-003**: A secret in the invented config shows only as set in `list`, `get` and every error.
- **SC-004**: The lane build compiles the app, the command line and both new suites.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES
| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Dependency | `settings-view.swift` belongs to the settings pages lane | A shared edit would clash at the join | This packet does not touch that file |
| Risk | A closed write beside a running app loses the change on its next save | High | The command asks the relay first and refuses when the app does not answer |
| Risk | A settings definition gains a row the table lacks | Medium | The parity suite compares both lists |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:questions -->
## 7. OPEN QUESTIONS
- None. Dynamic rows (calendars, microphones, per-app formatting, quiet apps and model choices) list as one group row each and stay settable only in Settings.
<!-- /ANCHOR:questions -->

---
