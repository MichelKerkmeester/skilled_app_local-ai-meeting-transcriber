---
title: "Feature Specification: Remove Quill and Cotypist from the app"
description: "Quill and Cotypist leave the app completely, with every mention and every line of their code, while saved items, an old library and an old config still open whole."
trigger_phrases:
  - "remove quill and cotypist"
  - "quill and cotypist leave"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Remove Quill and Cotypist from the app

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, operator decision of 2026-12-28 |
| **Status** | In Progress |
| **Created** | 2026-12-28 |
| **Branch** | `join-1225` |
| **Parent** | `specs/system/010-app-fork-improvements` |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator was asked and chose "Remove both completely", with this meaning: "Quill and Cotypist leave the app: settings, shortcuts, models and code. Saved items stay in your library until you say otherwise. This cannot be switched back on in Settings." On 28 December the operator added: "also still deprecate quill and cotypist, delete all remnants of its code completely and all mentions". The approved plan records: "delete all remnants of its code completely and all mentions. Saved items stay in the library, nothing reads them any more."

### Problem Statement
The app carries two features the operator no longer wants, with settings, shortcuts, model rows, sounds, icons, an input method target, search kinds, Insights figures, tests, pictures, catalog entries, playbook scenarios and skill lines. They touch about 60 app files and still show in the running app.

### Purpose
Quill and Cotypist are gone with every mention and every line of their code, while saved items stay unread in an existing library and Computer Use, Dictation and the rest of the app work as before.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ git grep -il -e quill -e quil -e cotypist | wc -l
565
$ git grep -il -e quill -e quil -e cotypist -- 'app/native/*' | wc -l
218
$ git grep -il -e quill -e quil -e cotypist -- 'app/native/sources/*' | wc -l
106
$ git grep -il -e quill -e quil -e cotypist -- 'app/native/tests/*' | wc -l
111
```
The two input method files stand under `app/native/sources/cotypist-input-method/`, the engine and Quill files under `app/native/sources/native-app/`, and the catalog, playbook, design system and screenshots name them too.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Remove both features: settings, shortcut rows, permission texts, sounds, icons, search buttons and kinds, Insights figures and words (including "Cotypist is paused" in the privacy notice), the setup guide, the input method target with its build, signing and packaging steps, their tests, component pages, samples, pictures, catalog and playbook entries, README lines and both skills.
- Remove shared code that only these two used, with no dead code, no empty settings group and no comment about what stood there before. Shared code whose name comes from one of the two gets a neutral name.
- Keep saved items: no table is dropped, no row deleted, no file of the library or a downloaded model removed. They stay unread: Search, Insights, chat history tools and the CLI no longer show them, and a library that holds them opens without an error. Backup and full export keep them.
- Keep an old config loading and saving without losing any other key; unknown tables and unknown config keys survive in a general way that names nothing.
- Keep Computer Use with its settings and its writing model, Dictation with its cleanup and presets, the shared text model code, the notch and floating panels, meetings and chat.
- Follow the commit steps of the order: search and texts, Cotypist, input method and build, Quill, models and settings, docs. Suites run once at the end, everything except the speed tests. Pictures are drawn for every page that showed one of them, before beside after.

### Out of Scope
- Deleting saved items, downloaded models or any library file. A later decision of the operator is needed for that.
- A new computer-use model or writing-model feature, or a change to Dictation behaviour.
- Rewriting published changelog entries or old packets under `specs/`; history stays.
- Any migration, old-key reader, purge or clean-up step on first start: the newer word of the owner on 28 December forbids it.
- Any install, push or change to the operator's real library, settings or input sources.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/cotypist-input-method/` | Delete | Input method target and its README |
| `app/native/sources/native-app/cotypist-*.swift`, `quill-*.swift`, `quil-*.swift` | Delete | Feature sources and helpers |
| `app/native/sources/native-app/settings-definitions.swift`, `settings-copy.swift`, `controller.swift`, `app-state.swift`, `models.swift` | Modify | Settings, shortcuts, model rows and wiring lose the features |
| `app/native/sources/native-app/design-system/organisms/quill-answer-panel.swift` and its component page | Delete | Panel, picture and component page |
| `app/native/sources/transcriber-core/`, `app/native/Package.swift`, build/sign/packaging scripts | Modify | Shared names neutral, input method target out |
| `app/native/tests/transcriber-tests/` | Delete/Modify | Feature tests out; `legacy-data-preservation-tests.swift` and `computer-use-settings-tests.swift` updated |
| `app/assets/`, `app/feature-catalog/`, `app/manual-testing-playbook/`, `app/design-system/`, `README.md`, skills | Modify | Pictures, catalog, playbook, docs and skill lines |
| `specs/system/010-app-fork-improvements/148-remove-quill-and-cotypist/scripts/check-removal.py` | Create | The end check of the removal |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/settings-definitions.swift
app/native/sources/native-app/computer-use-settings.swift
app/native/tests/transcriber-tests/legacy-data-preservation-tests.swift
specs/system/010-app-fork-improvements/148-remove-quill-and-cotypist/scripts/check-removal.py
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | No source file, setting key, table name, migration, test, comment, asset, script, picture, component page, catalog or playbook entry, README line or skill names either feature or keeps code for it. |
| REQ-002 | Saved items are not deleted: an old library opens, migrates, backs up and restores whole with equal row counts, and a new library never gets the old tables. Unknown tables and config keys survive in a general way that names nothing. |
| REQ-003 | Computer Use keeps its settings and writing model. Shared code gets a neutral name. An existing writing-model choice is carried over only when that needs no old key name; when it would, it is left out and the report names what a person chooses again. |
| REQ-004 | Everything the order lists under what goes is gone, including the input method target and its build, signing and packaging steps, the setup guide, search kinds and the privacy notice words. No dead code, no empty settings group, no comment about what stood before. |
| REQ-005 | Dictation, its transcript cleanup and presets, the shared text model code, the notch, floating panels, meetings, chat and Computer Use work as before, and an old config loads and saves without losing any other key. |
| REQ-006 | No reader, purge, cleanup step, migration or compatibility case runs on first start. The app touches neither the operator's library nor the system input sources. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-007 | Published changelog entries, old packets under `specs/` and the licence lines the law asks for are the only remaining hits, each listed with its reason. |
| REQ-008 | The check prints every remaining allowed hit with its reason and reports zero violations on the rest. |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: `python3 specs/system/010-app-fork-improvements/148-remove-quill-and-cotypist/scripts/check-removal.py` prints `removal violations=0` and lists each kept group with its reason.
- **SC-002**: `LegacyDataPreservationTests` passes on an old-library fixture and on a new library, and `ComputerUseSettingsTests` passes on a saved Computer Use model.
- **SC-003**: The suites of the changed files pass once at the end with `issues 0`, and the convention, catalog and playbook checkers print `violations=0`.
- **SC-004**: The lane report names what a person no longer has, what stayed and why, and every kept hit with its reason.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Dependency | The lane worktree is based on `join-1225`, on top of the other 28 December orders | A clash in settings and controller files | Small commits per step and join after the earlier orders |
| Dependency | `Computer Use` shares the local writing model | Its settings could lose the chosen model | Test that Computer Use keeps its model; omit a carry-over that needs an old key name and report it |
| Risk | A deleted table or row would lose saved items | High | No schema drop, no row delete; old-library test proves equal row counts and backup/restore |
| Risk | A leftover mention in docs or assets | Low | `check-removal.py` scans the whole tracked tree and prints each allowed hit with reason |
| Risk | Input method target still in the project | Medium | Remove target, build, signing and packaging steps together and check `Package.swift` and build scripts |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
- **NFR-P01**: The app starts no cleanup or migration work on first start, so start time adds nothing.
- **NFR-P02**: The removal deletes code and assets, so the installed app does not grow.

### Security
- **NFR-S01**: No library row, downloaded model or config key is deleted; unknown keys survive a save.
- **NFR-S02**: The operator's real library, settings and input sources are never touched by tests or by a first start.

### Reliability
- **NFR-R01**: An old library opens, searches, exports, backs up and restores with equal row counts.
- **NFR-R02**: Computer Use and Dictation suites stay green after the shared code is renamed.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty input: a new library has none of the old tables and opens with no error.
- Maximum input: an old library with both old tables and unknown tables in quantity opens, counts unchanged, backs up and restores whole.
- Failure path: a config with old keys loads and saves without losing any other key; a saved Computer Use choice whose carry-over would need an old key name is left for the person to choose again and named in the report.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 20/25 | About 60 app files plus docs, assets, build and packaging |
| Risk | 12/25 | Data preservation and shared writing model |
| Research | 5/20 | Inventory from `git grep` before any code |
| **Total** | **37/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- **Not decided:** whether an existing Computer Use writing-model choice can be carried over without naming an old key name. The inventory settles it; if it cannot, the carry-over is left out and the report says what a person chooses again.
- **Not decided:** whether a person's old input source still stands in macOS Input Sources. The newer owner word forbids a code step on first start that names it; a person may remove it by hand in System Settings.
<!-- /ANCHOR:questions -->

---
