---
title: "Tasks: transcriber-cli reads and changes app settings"
description: "Ordered work for the shared settings table, the relay, the four commands, their tests and their documents."
trigger_phrases:
  - "cli settings tasks"
importance_tier: "normal"
contextType: "general"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: transcriber-cli reads and changes app settings

<!-- SPECKIT_LEVEL: 1 -->

---

<!-- ANCHOR:notation -->
## Task Notation
| Prefix | Meaning |
|--------|---------|
| `[ ]` | Pending |
| `[x]` | Completed |
| `[P]` | Parallelizable |
| `[B]` | Blocked |

**Task Format**: `T### [P?] Description (file path). Verify: <command> prints <expected output>`.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup
- [x] T001 Fill this Level 1 packet (`specs/system/010-app-fork-improvements/147-cli-settings/spec.md`). Verify: the folder lists `spec.md`, `plan.md` and `tasks.md`. [VERIFIED_AT:03bc18c5a90aa955b046af2cad7575bc21fc1dff:0770ce9eab6a]
- [x] T002 Read the definitions, the config store and the dictionary and folders relays (`app/native/sources/native-app/settings-definitions.swift`). Verify: the read gives each setting id, label, key and choice list. [VERIFIED_AT:03bc18c5a90aa955b046af2cad7575bc21fc1dff:920762e5d2f9]
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation
- [x] T003 Add the shared table and the relay contract (`app/native/sources/transcriber-core/settings-catalog.swift`). [VERIFIED_AT:03bc18c5a90aa955b046af2cad7575bc21fc1dff:c38c0be91b84]
- [x] T004 Read shared labels and choices from the table (`app/native/sources/native-app/settings-definitions.swift`). [VERIFIED_AT:03bc18c5a90aa955b046af2cad7575bc21fc1dff:82490d80f562]
- [x] T005 Add the running-app relay (`app/native/sources/native-app/settings-apply-relay.swift`) and start it in the controller. [VERIFIED_AT:03bc18c5a90aa955b046af2cad7575bc21fc1dff:31e09e15bcbf]
- [x] T006 Add `list`, `get`, `set` and `reset` (`app/native/sources/transcriber-cli/settings-command.swift`) and register them (`app/native/sources/transcriber-cli/cli.swift`). [VERIFIED_AT:03bc18c5a90aa955b046af2cad7575bc21fc1dff:642411b0a172]
- [x] T007 Add the parity and command suites and register both in the gate and one shard. [VERIFIED_AT:03bc18c5a90aa955b046af2cad7575bc21fc1dff:cb733e936f25]
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification
- [x] T008 Build once through the lane with both new suites and the settings, config, folders and CLI suites named. [VERIFIED_AT:03bc18c5a90aa955b046af2cad7575bc21fc1dff:e23e2b4ac6b3]
- [x] T009 Run the four commands on an invented folder and record what each prints. [VERIFIED_AT:03bc18c5a90aa955b046af2cad7575bc21fc1dff:fb86fa62fbe5]
- [x] T010 Bring the documents along (CLI README, skill reference and changelog, feature catalog, playbook, README list, app changelog line). [VERIFIED_AT:03bc18c5a90aa955b046af2cad7575bc21fc1dff:0ad4dea3f309]
- [x] T011 Run the lane checker. Verify: it prints no FAIL and violations 0. [VERIFIED_AT:03bc18c5a90aa955b046af2cad7575bc21fc1dff:5ef44e2089aa]
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria
- [x] All tasks marked `[x]` [VERIFIED_AT:03bc18c5a90aa955b046af2cad7575bc21fc1dff:48f199ca2b41]
- [x] No `[B]` blocked tasks remaining [VERIFIED_AT:03bc18c5a90aa955b046af2cad7575bc21fc1dff:dfdf9422c311]
- [x] Manual verification passed on an invented folder [VERIFIED_AT:03bc18c5a90aa955b046af2cad7575bc21fc1dff:c6cbfdbd1210]
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:cross-refs -->
## Cross-References
- **Specification**: See `spec.md`
- **Plan**: See `plan.md`
<!-- /ANCHOR:cross-refs -->
