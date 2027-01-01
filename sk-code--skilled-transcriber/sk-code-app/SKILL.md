---
name: sk-code-app
description: "sk-code TRANSCRIBER surface: Skilled Transcriber Swift, SwiftUI, testing, build, privacy and docs rules."
allowed-tools: [Read, Bash, Grep, Glob]
version: 0.1.11.0
metadata:
  family: sk-code
  packetKind: surface
---

<!-- Keywords: Skilled Transcriber, sk-code-skilled-transcriber, sk-code, TRANSCRIBER, Swift, SwiftUI, TranscriberTheme, transcriber-cli, transcriber-cli folders, GATE_SPEED_SUITES, LocalVQE, app.sh, privacy, docs alignment -->

# Skilled Transcriber Surface - App Evidence

Read-only evidence for the Skilled Transcriber app fork in this repository. This surface owns the app-specific Swift, SwiftUI, testing, build, privacy, docs and script rules that the shared `sk-code` hub does not cover.

---

## 1. WHEN THE HUB BUNDLES THIS

The `sk-code-skilled-transcriber` hub bundles this surface when a request names app work on the Skilled Transcriber app fork. `sk-code-app` is the default mode, so a request that scores no mode still lands here. This packet writes nothing. The acting agent applies the guidance it loads and makes the change.
This surface covers `app/`, the packages under `app/native/` and `scripts/app.sh`.
The operator-facing skill lives in `sk-cli--skilled-transcriber/` at the repository root.

- A task touches the Skilled Transcriber app fork, its packages, its input method sources or its build wrapper.
- The change touches `TranscriberTheme`, `transcriberSettingDefinitions`, `transcriber-cli` or `scripts/gate-config.sh`.
- The change touches `transcriber-cli folders`, its checked folder store, `folder_order` writer or open-app relay.
- The task needs Skilled Transcriber build, install, privacy, docs alignment or verification rules.

### When NOT to Use

- Meeting-library operations (recaps, filing, templates and vocabulary): use the `sk-cli-skilled-transcriber` skill.
- Generic Swift style, concurrency or quality standards: use the shared `sk-code-skilled` Swift surface from packet 075 Track A when present, reached through `sk-code`.
- Review findings or author-side quality gates: use `sk-code-review` or `sk-code-quality` from the hub.

---

## 2. REFERENCE MAP

- [`references/swift/skilled-transcriber-swift.md`](./references/swift/skilled-transcriber-swift.md) holds the Swift rules of this app.
- The SwiftUI references under `references/swiftui/` hold the design system, the components, the settings and the design-system folder rules: [`design-system.md`](./references/swiftui/design-system.md), [`components.md`](./references/swiftui/components.md), [`settings-and-finite.md`](./references/swiftui/settings-and-finite.md) and [`design-system-folder.md`](./references/swiftui/design-system-folder.md).
- The testing references under `references/testing/` hold Swift testing, the gate and screenshot rendering: [`swift-testing.md`](./references/testing/swift-testing.md), [`gate.md`](./references/testing/gate.md) and [`screenshots.md`](./references/testing/screenshots.md).
- [`references/debugging.md`](./references/debugging.md) and [`references/verification.md`](./references/verification.md) hold debugging and verification.
- The remaining references cover build and land, app internals, privacy, docs alignment and speed, plus Python and shell: [`build-and-land.md`](./references/build-and-land.md), [`app-internals.md`](./references/app-internals.md), [`privacy.md`](./references/privacy.md), [`docs-alignment.md`](./references/docs-alignment.md), [`python-and-shell.md`](./references/python-and-shell.md) and [`speed.md`](./references/speed.md).
- The shared workflow doctrine stands in [`workflow-implement.md`](./references/workflow-implement.md), [`workflow-debug.md`](./references/workflow-debug.md) and [`workflow-verify.md`](./references/workflow-verify.md).
- A design request loads one recipe from [`assets/recipes/`](./assets/recipes/): [`change-a-token.md`](./assets/recipes/change-a-token.md), [`change-words.md`](./assets/recipes/change-words.md), [`change-a-picture.md`](./assets/recipes/change-a-picture.md), [`change-a-card.md`](./assets/recipes/change-a-card.md), [`add-a-state.md`](./assets/recipes/add-a-state.md) and [`add-a-part.md`](./assets/recipes/add-a-part.md). The designer's front door is [`app/design-system/START.md`](../../app/design-system/START.md). A designer's agent loads this file, one recipe and the one component page or token table the recipe names.
- [`assets/checklists/`](./assets/checklists/) holds the debugging and verification checklists. `assets/templates/` holds the page and suite templates.

---

## 3. SMART ROUTING

The hub routes a request to this packet when the request names app work.
The `sk-code` hub routes a request here when the `TRANSCRIBER` surface detection matches, through the path markers or content markers in `../graph-metadata.json`.
Read [`ROUTER.md`](./ROUTER.md) before selecting resources and open only the matched files.
`ROUTER.md` holds the `DEFAULT_RESOURCE`, `INTENT_SIGNALS` and `RESOURCE_MAP` block and the guarded router pseudocode for all intents.
Implementation and quality requests start at `references/swift/skilled-transcriber-swift.md` and the SwiftUI references under `references/swiftui/`.
Testing, debugging and verification requests start at `references/testing/`, `references/debugging.md` and `references/verification.md`.
Build, app internals, privacy and docs alignment live in the remaining files under `references/`.
A design request loads one recipe from `assets/recipes/` before the implementation files, named in the reference map above.
Look at a change with `bash scripts/app.sh look <page>` and check it with `bash scripts/app.sh check-design`.
A request that matches no intent returns `UNKNOWN_FALLBACK` with the router checklist, never a silent default.

---

## 4. SURFACE STANDARDS

### ALWAYS

- Read the target source and its folder `README.md` before changing it.
- Use the design-system tokens and the shared settings definitions.
- Update `app/design-system/` in the same commit as every change a person can see, and with every new, renamed or removed part or page: README, picture and lists. Follow [`design-system-folder.md`](./references/swiftui/design-system-folder.md).
- A new test suite needs no list: the gate runs every suite but the speed group of `GATE_SPEED_SUITES` in `scripts/gate-config.sh`.
- Keep fixtures synthetic and never commit meeting content, names or email addresses.
- Verify against the commit and app lane that actually ran.
- The words of a page stand in one `<page>-copy.swift` file beside the page. Shared words stand in the `Shared` list of a page copy file where they mean the same everywhere.
- Three limits hold for a designer. A designer alone finishes a word, a component page and a token value inside its catalog range, after look and check pass and the before and after picture is kept. A new shared value waits for the panel phase. A card layout change goes through an agent with pictures as the judge. A red lane change stops the designer's agent.
- Run the interface finder for a UI rule check: `InterfaceFinderTests` walks the pages
  only on request, until the pages are clean. Set `TRANSCRIBER_FINDER=1` and run it through
  the shared pool with `TRANSCRIBER_FINDER_PAGE` for one surface or without it for the full walk.
  Read `findings.json` and `findings.md` in the folder of `TRANSCRIBER_FINDER_OUT`. Weight
  P0 is a function out of reach, P1 a broken rule and P2 taste. Open every P1 picture and mark
  it true or false. A reasoned exception stands in `app/native/tests/transcriber-tests/finder-exceptions.json`
  and a stale exception fails. The seven rules, the ink roles per kind and the fact layer live in
  `app/design-system/guides/interface-finder.md`. Facts stay Debug-only: `interfaceFact` compiles
  to the view itself in Release.

### NEVER

- Never add a native `Menu`, menu-style `Picker`, `NSPopUpButton`, `NSMenu`, `.contextMenu` or `.popover` for a dropdown or choice list. Use `TranscriberActionPanel` for a menu. Native popovers remain for cards and editors, such as the meeting-chat citation, not for choice lists.
- Never answer a question or show a message with a native alert or a new popover. Every question and message uses the one shared dialog, `TranscriberConfirmationCard` in `app/native/sources/native-app/design-system/organisms/dialog.swift`, reached through `transcriberDialog` or `transcriberDeleteDialog`.
- Never hardcode colours or sizes outside the design-system tokens.
- Never read `meeting-notes/`, `local-settings.json`, `config.json` or `~/Library/Application Support/Skilled Transcriber` while working on app code.
- Never install or relaunch the app without the operator's yes.

### ESCALATE IF

- A rule needs a machine-global write such as a Skilled symlink or a trusted-root change.
- A change touches the database schema or user data without a backup plan.
- A gate fails three fixes in a row for the same symptom.

---

## 5. HOW IT WORKS

1. The advisor or the `sk-code` hub detects the `TRANSCRIBER` surface from the activation markers in `../graph-metadata.json`, filed as `surface_detection` with label `TRANSCRIBER`. A bare `.swift` marker is never used. The path markers name this repository's own folders and scripts, so a workspace matches only when it holds one of those paths or sits inside one.
2. The intent in the request selects references from the resource map above.
3. The shared `sk-code` implement, debug and verify doctrine applies through `references/workflow-*.md`.
4. The acting agent makes the change. This surface stays read-only evidence.
5. Verification runs the build, the filtered gate and the checkers named in `references/verification.md`.

### Read-only contract

The frontmatter allows `Read`, `Bash`, `Grep` and `Glob` only. The surface never edits files, never runs an install and never writes the meeting library.

---

## 6. SUCCESS CRITERIA

- The changed behaviour has tests and the gate passes twice.
- The build prints its `ok` line and the checkers stay at baseline.
- `app/design-system/` shows the change, and its two checks print `issues 0`.
- The feature catalog, playbook and changelog match the changed behaviour.
- No private data, colleague name or email address enters a tracked file.

---

## 7. INTEGRATION POINTS

- Shared hub: `sk-code` reaches this surface through its `surface_detection` block and `family: sk-code`.
- Shared workflow doctrine: `references/workflow-implement.md`, `references/workflow-debug.md` and `references/workflow-verify.md` point at the single shared source under `.skilled/skills/sk-code/shared/references/`.
- Repository docs: `app/AGENTS.md`, `app/maintenance/README.md`, `sk-cli--skilled-transcriber/references/system-map.md` and `sk-cli--skilled-transcriber/references/history-and-open-items.md` point here.

---

## 8. REFERENCES AND RELATED RESOURCES

- Entry: `README.md`.
- Machine router: `ROUTER.md`.
- Detection and graph identity: `../graph-metadata.json`.
- Checklists: `assets/checklists/`.
- Templates: `assets/templates/`.
- Changelog: `changelog/v0.1.11.0.md` (earlier entries in `../changelog/`).
- Playbook: `../manual-testing-playbook/manual-testing-playbook.md`.
- Speed measurement: `references/speed.md`.
- Benchmark layout: `../manual-testing-playbook/z_benchmark/README.md`.
