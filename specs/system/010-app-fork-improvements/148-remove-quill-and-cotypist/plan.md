---
title: "Implementation Plan: Remove Quill and Cotypist from the app"
description: "Delete the two features in six small commits, keep saved items and shared code whole under neutral names, and prove the end state with a whole-tree check."
trigger_phrases:
  - "remove quill and cotypist plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Remove Quill and Cotypist from the app

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later, AppKit panels and one small Objective-C input method target |
| **Framework** | The design system of the app and the Swift package manifests |
| **Storage** | No schema change; saved tables stay and unknown config keys survive |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests`, plus `check-removal.py` |

### Overview
The removal goes in the order the lane order names: inventory first, then search and texts, Cotypist, input method and build, Quill, models and settings, and docs. Nothing is migrated, purged or read; the old tables stay where they are and shared code gets a neutral name where the old name came from one of the two features.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] The lane worktree is based on `join-1225` and the earlier 28 December orders
- [ ] The inventory names every file, setting, shortcut, menu item, notice, model, table, search kind, chat tool, CLI command, build step, onboarding page, picture, catalog entry, playbook entry and test

### Definition of Done
- [ ] `python3 specs/system/010-app-fork-improvements/148-remove-quill-and-cotypist/scripts/check-removal.py` prints `removal violations=0`
- [ ] `LegacyDataPreservationTests` and `ComputerUseSettingsTests` pass, and the other touched suites print `issues 0`
- [ ] Convention, catalog and playbook checkers print `violations=0`
- [ ] `validate.sh --recursive --strict` prints `RESULT: PASSED`
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Delete in six steps, then a whole-tree check

### Key Components
- **Feature folders and files**: removed together so the compiler names every remaining reader. A file named after one feature cannot stay.
- **Shared writing-model code**: gets a neutral name, since Computer Use keeps it. Without the rename Computer Use would keep a forbidden word in its source.
- **Saved tables and config keys**: untouched. No schema version bump, no reader, no purge. An unknown key or table passes through the general config and library code.
- **`check-removal.py`**: scans every tracked text file, prints the allowed history and licence hits with their reasons and fails on any other hit.

### Data Flow
The compiler drives step one: delete files and symbols, read every error and either delete the caller or give shared code a neutral name. Docs, pictures and skills follow the same commit as their code. No data moves.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| `app/native/sources/cotypist-input-method/` | Input method target | delete, with manifest and packaging steps | `Package.swift` and build scripts name no target |
| `app/native/sources/native-app/cotypist-*.swift`, `quill-*.swift`, `quil-*.swift` | Feature code | delete | compiler and `check-removal.py` |
| `settings-definitions.swift`, `models.swift`, `controller.swift` | Settings, shortcuts, model rows and wiring | remove entries and callers; no empty group | settings suites and pictures |
| `computer-use-settings.swift` | Shares the writing model | keep; neutral shared name; keep a chosen model if no old key name is needed | `ComputerUseSettingsTests` |
| `app/native/tests/transcriber-tests/` | Feature suites and fixtures | delete feature suites; add neutral `LegacyDataPreservationTests` | test run logs |
| `app/feature-catalog/`, `app/manual-testing-playbook/`, `app/design-system/`, `README.md`, skills | Name the features | remove entries and pictures; keep published changelog and old packets | convention, catalog, playbook and anchor checkers |

Required inventories:
- All tracked hits: `git grep -il -e quill -e quil -e cotypist`.
- Old data names: the inventory lists the saved tables and config keys once, outside tracked files, so the neutral test never needs them.
- Shared symbols whose name comes from either feature: `git grep -n -i -e quill -e quil -e cotypist -- app/native/sources`.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Follow the ordered tasks in `tasks.md`. It owns the Setup, Implementation and Verification phase checkboxes and task state. The six commit steps are search and texts, Cotypist, input method and build, Quill, models and settings, and docs.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Old library preservation, new library, old config keys, Computer Use writing model | `LegacyDataPreservationTests`, `ComputerUseSettingsTests` |
| Unit | Shared model cleanup, dictation presets, notch and floating panels | present suites of those parts |
| Visual | Every page that showed either feature, before beside after | `ScreenshotReferenceRenderTests` and the lane pictures |
| Whole tree | No forbidden mention outside the allowed history and licence list | `python3 specs/system/010-app-fork-improvements/148-remove-quill-and-cotypist/scripts/check-removal.py` |
| Documents | Catalog, playbook, design system and skills | convention, catalog and playbook checkers |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| `join-1225` and earlier 28 December orders | Internal | Runs beside it | A shared file joins by hand |
| Shared heavy build slot | External | One line at low priority | Builds wait |
| Inventory of the lane | Internal | First task | No code starts before it stands |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a suite of Computer Use, Dictation, meetings or chat fails for a reason of this packet, or an old library fails to open, back up or restore whole.
- **Procedure**: revert the commits of the failing step. Saved items never changed, so no data is lost or needs restoring. A feature whose tables were untouched returns with its code.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► search and texts ──► Cotypist ──► input method and build ──► Quill ──► models and settings ──► docs ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | The earlier orders and the lane inventory | Every commit step |
| Search and texts | Setup | Cotypist and Quill steps |
| Cotypist | Search and texts | Input method and build |
| Input method and build | Cotypist | Quill |
| Quill | Input method and build | Models and settings |
| Models and settings | Quill | Docs |
| Docs | Models and settings | Verification |
| Verification | Docs | Close and the report |
<!-- /ANCHOR:phase-deps -->

---
