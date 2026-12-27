---
title: "Implementation Plan: Templates page with a standing list, note blocks and a command line"
description: "The list returns to the page, the blocks lose their plates, and the templates command writes through the settings relay."
trigger_phrases:
  - "templates list and command line plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Templates page with a standing list, note blocks and a command line

<!-- SPECKIT_LEVEL: 2 -->

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|--------|-------|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later, ArgumentParser for the command line |
| **Framework** | The design system of the app |
| **Storage** | The template strings in `config.json` as today, plus the origin and date keys |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` with their own config |

### Overview
The page gains its list column back, with the default open and the kept draft offered. Blocks stand without plates and take their kinds from insert menus. The command line parses, checks and builds one template, then writes it closed or through the relay.

### Parts reused
- `TranscriberPanelWidthDivider` and its store for the list edge, from packet 144 and phase 016
- `TranscriberMenuTrigger` and `TranscriberAction` with subtitles for the insert menus
- `TemplateBlockDocument` range edits for copy, form and insert
- `SettingsCLI` config reading and `DictionaryConfigFile.writeValue` for the closed write
- The settings relay shape for the template relay
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [x] Problem statement clear and scope documented
- [x] Drawing version A approved, states 3 and 4 not chosen
- [x] Phases 015 and 016 built on this base

### Definition of Done
- [ ] All acceptance criteria met or marked with their evidence
- [ ] The suites of the changed files compile in the lane build
- [ ] `bash L/check.sh . 6` shows no FAIL and `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One draft, one relay, checks before writes

### Key Components
- **Library list**: the page column with its divider, the offered draft and the page order
- **Note blocks**: the cards column without plates, with insert rows and the top head
- **Templates command**: parse, check, build and write, closed or relayed

### Data Flow
Stored strings fill the draft. The list selects through the same request the name menu used. A command line input passes check, becomes a stored template marked with its origin and date, and lands in the config closed or through the relay server in the running app. The page reads the config it already observes, so the template stands as blocks at once.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---------|--------------|--------|--------------|
| `meeting-templates-view.swift` | Page without a list | update | Page tests and pictures |
| `meeting-templates-blocks-view.swift` | Boxed cards and a palette | update | Block tests and pictures |
| `CustomMeetingTemplateCodec` | Portable templates | update | Codec tests |
| `SettingsApplyRelayServer` | Settings relay | update | Relay tests and the command tests |
| `transcriber-cli` | Templates by hand only | update | Command tests with their own config |
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup writes the origin, the kind and the relay contract. Implementation builds the list and the note blocks, then the command. Verification runs the checkers, the lane build and the pictures.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|-----------|-------|-------|
| Unit | Order, opening, display words, form | `TemplatesCommandTests`, block suites |
| Unit | Check faults, create, update, refusal, relay | `TemplatesCommandTests` |
| Regression | Save, codec, placeholders | Template suites |
| Visual | The chosen states | `templates-state-shots.swift` |
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|------------|------|--------|-------------------|
| Phase `016-templates-resizable-panels` | Internal | Built | The list edge needs a second divider |
| Approved drawing version A | Internal | Approved | None |
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: A stored template changes bytes outside an edit, a write lands beside a running app, or a present template test fails
- **Procedure**: Revert the commits of this phase. The config keys for origin and date read as none in an older build, so stored templates keep loading
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup --> Implementation --> Verification
```

| Phase | Depends On | Blocks |
|-------|------------|--------|
| Setup | Phase `016-templates-resizable-panels` | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->
