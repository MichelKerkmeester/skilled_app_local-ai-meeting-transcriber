---
title: "Implementation Plan: transcriber-cli reads and changes app settings"
description: "One shared settings table in TranscriberCore, a relay to the running app and a one-key config write when the app is closed, with parity and command tests on invented folders."
trigger_phrases:
  - "cli settings plan"
importance_tier: "normal"
contextType: "general"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: transcriber-cli reads and changes app settings

<!-- SPECKIT_LEVEL: 1 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY
### Technical Context

| Aspect | Value |
|--------|-------|
| **Language/Stack** | Swift 6, SwiftPM |
| **Framework** | ArgumentParser in the CLI target |
| **Storage** | `config.json` in the support folder |
| **Testing** | Swift Testing suites in the gate |

### Overview
The table in TranscriberCore holds pure data only. The app keeps each applier in `settings-definitions.swift` and reads shared labels and choices from the table. The command line applies through the settings relay when the app runs and through the shared one-key config writer when it is closed.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES
### Definition of Ready
- [x] Problem statement clear and scope documented
- [x] Success criteria measurable
- [x] Dependencies identified

### Definition of Done
- [ ] The lane check prints no FAIL and violations 0
- [ ] One lane build compiles app, command line and both new suites
- [ ] Docs updated (CLI README, skill, catalog, playbook, README list, changelog line)
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE
### Pattern
Shared table with two appliers.

### Key Components
- **SettingsCatalog in TranscriberCore**: id, label, section, config key, kind, choices, default, access and recording flag for every setting row.
- **SettingsApplyRelay in the app**: hears the relay notice, applies through the shared setting executor and writes the reply file.
- **SettingsCLI in the command line**: reads config values, refuses unsafe settings, relays or writes one key and reads back.

### Data Flow
Closed app: read the config snapshot, refuse unsafe access, render one key, swap it in with a dated backup and read it back. Running app: post one relay request with a reply path, wait for the reply, then read config back. No write beside a running app.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES
Follow the ordered tasks in `tasks.md`. Setup reads the current definitions and config code. Implementation adds the table, the relay and the commands. Verification builds through the lane and runs the commands on an invented folder.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY
Two new suites use invented support folders only. The parity suite builds the app definitions and compares them with the table. The command suite covers list, get, set, reset, refusals, secrets, the backup, the mode and a fake relay. The lane build compiles them. Under the code-first rule the suites run on the joined version, so no criterion that rests on a suite is called Met from this branch.
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES
ArgumentParser and the existing config file code in TranscriberCore. No new package.
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN
Revert the branch commits. A written setting returns through its dated config backup or `settings reset <id> --yes`.
<!-- /ANCHOR:rollback -->
