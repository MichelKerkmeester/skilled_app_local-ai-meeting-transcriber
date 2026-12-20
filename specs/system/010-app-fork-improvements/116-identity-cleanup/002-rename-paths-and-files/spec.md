---
title: "Feature Specification: Phase 002: rename paths and files"
description: "Rename the package tree, modules folders, Xcode spec, 118 file basenames, design-system and app assets, the design-system HTML, the SPM cache script and entitlements off transcriber and fork with one deterministic collision-checked map, intermediate git moves and parity proof, and update every path reference."
trigger_phrases:
  - "rename paths and files"
  - "transcriber prefix removal"
  - "path rename map"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Phase 002: rename paths and files

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 2 |
| **Priority** | P1, operator amendment A2 "get rid of the transcriber- prefix on every file asset, code, etc" and A7 path scope |
| **Status** | Planned: child planned in the identity lane on 2026-12-19, build not started |
| **Created** | 2026-12-19 |
| **Branch** | `identity-002` |
| **Parent Spec** | `../spec.md` |
| **Parent Packet** | `system/010-app-fork-improvements/116-identity-cleanup` |
| **Phase** | 002 of 008, builds after 001-relocate-fork-layer |
| **Predecessor** | 001-relocate-fork-layer |
| **Successor** | 003-rename-code-identifiers |
| **Handoff Criteria** | All 9 directory names and 118 file basenames with `transcriber` or `fork` outside `specs/` are renamed with a deterministic map and parity proof, 0 tracked paths outside `specs/` match `transcriber` or `fork` case-insensitively, no collision exists after Unicode NFC and case folding, and every path reference in code, manifests, scripts, docs and catalogs resolves. Build and both gates pass and strict validation prints `RESULT: PASSED` |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement

At head `fb963158`, 1119 tracked paths outside `specs/` contain `transcriber` or `fork`, 1104 with `transcriber`, 17 with `fork` and 2 both. 118 files have an old token in the basename. Nine directory names carry the old tokens: `fork`, `transcriber-native`, `transcriber-native-app`, `transcriber-native-app-shell`, `transcriber-core`, `transcriber-cli`, `transcriber-llm`, `transcriber-tests` and `transcriber-xcode`. Assets and files add `transcriber.icns`, `transcriber_app_icon.png`, `transcriber-export-logo.png`, `transcriber-github-ss.png`, `transcriber-readme-og.jpg`, 10 brand assets, `transcriber-design-system.html`, `transcriber_spm_cache.sh`, `Transcriber.entitlements`, `TranscriberLocalOnly.entitlements`, two fork test files and 96 Swift files. The `land-116` loop check fails any tracked path outside `specs/` that still carries either token, with no exception list.

### Purpose

Apply one deterministic, collision-checked rename across the frozen tree, move every old path to its new path with `git mv` using intermediate commits for case-only moves, update every reference in code, configs, scripts, docs and catalogs, and prove set parity, zero collisions and zero old tracked paths.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
# At planning head fb963158
$ git ls-files | grep -v '^specs/' | grep -icE 'transcriber|fork'
1119
$ git ls-files | grep -v '^specs/' | grep -ic transcriber
1104
$ git ls-files | grep -v '^specs/' | grep -ic fork
17
$ git ls-files | grep -v '^specs/' | awk -F/ '{for(i=1;i<NF;i++){s[$i]=1}} END{for(k in s) if(tolower(k) ~ /transcriber|fork/) print k}' | sort
fork
transcriber-cli
transcriber-core
transcriber-llm
transcriber-native
transcriber-native-app
transcriber-native-app-shell
transcriber-tests
transcriber-xcode
$ git ls-files | grep -v '^specs/' | awk -F/ '{b=$NF} tolower(b) ~ /transcriber|fork/ {print}' | wc -l
118
$ git ls-files 'app/**/*.swift' | awk -F/ '{if (tolower($NF) ~ /transcriber/) print}' | wc -l
96
```
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope

- Rename directories with `git mv` on the frozen tree: `app/transcriber-native` to `app/native`, `app/native/sources/transcriber-native-app` to `app/native/sources/native-app`, `transcriber-native-app-shell` to `native-app-shell`, `transcriber-core` to `transcriber-core`, `transcriber-cli` to `transcriber-cli`, `transcriber-llm` to `transcriber-llm`, `app/native/tests/transcriber-tests` to `app/native/tests/transcriber-tests`, and `app/transcriber-xcode` to `app/xcode`.
- Rename the 118 basenames with a deterministic map: 96 Swift files strip `transcriber-` or `transcriber` where safe (`transcriber-theme.swift` to `theme.swift`, `transcriber-controller.swift` to `controller.swift`, `transcriber-cli.swift` to `cli.swift`, `transcriber-zoom-tests.swift` to `zoom-tests.swift`), 2 fork tests (`fork-branding-tests.swift` to `branding-tests.swift`, `fork-query-plan-tests.swift` to `query-plan-tests.swift`), assets (`transcriber.icns` to `app.icns`, `transcriber_app_icon.png` to `app_icon.png`, `transcriber-export-logo.png` to `export-logo.png`, `transcriber-github-ss.png` to `github-ss.png`, `transcriber-readme-og.jpg` to `readme-og.jpg`, brand `transcriber-*.svg` and `transcriber-icon.png` stripped of `transcriber-`), `transcriber-design-system.html` to `design-system.html`, `scripts/transcriber_spm_cache.sh` to `scripts/spm_cache.sh`, `Transcriber.entitlements` to `App.entitlements`, and `TranscriberLocalOnly.entitlements` to `LocalOnly.entitlements`.
- Write the generated path map to `scratch/path-rename-map.tsv` and the parity report to `scratch/path-rename-parity.md`.
- Update all path references in `app/native/Package.swift`, `app/xcode/project.yml`, `app/scripts/*.sh`, `scripts/app.sh`, `scripts/gate-config.sh`, `scripts/check_licenses.sh`, `scripts/checks/exclusions.txt`, `scripts/checks/test_*.py`, `.gitignore`, `.github/workflows/`, docs, references, feature catalog entries and playbook scenarios.
- Move the files tracked under `app/fork/conversion` to `scripts/checks` only where child 001's paths land, and ensure no other `app/fork` path remains.

**Ordering:** This child builds before child 006. At this child's head the agent skill still lives at the repository root (`SKILL.md`, `ROUTER.md`, `references/`, `feature-catalog/`, `manual-testing-playbook/`) and the code skill at `local-skills/local-skilled-transcriber/`. The root skill paths in this child name those pre-006 locations. Child 006 moves the agent skill to `sk-skilled-transcriber/` and the code skill to `sk-code-skilled-transcriber/` at the repository root and carries these references to the new paths.

### Out of Scope

- Changing Swift symbol, module, product or type names. Child 003 owns those, including imports and target names. This child changes `path:` entries and file paths only.
- Changing on-disk bundle identifiers, defaults keys, database name or Keychain strings. Child 007 owns those.
- Changing file content beyond path references and physical file names. No file body may change semantics.
- Deleting `app/ai-elements-swift/` or moving `app/cotypist-input-method/`. Children 004 and 005 own those folders.
- Editing specs. The path scan excludes `specs/`.

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/transcriber-native/**` to `app/native/**` | Move | Directory move plus target source and test directory moves |
| `app/transcriber-xcode/project.yml` to `app/xcode/project.yml` | Move | Paths updated to `../native` and `../native/sources/native-app-shell` |
| `app/scripts/transcriber_spm_cache.sh` to `app/scripts/spm_cache.sh` | Move and modify | Script name and internal path references |
| `app/scripts/Transcriber.entitlements` to `App.entitlements`, `TranscriberLocalOnly.entitlements` to `LocalOnly.entitlements` | Move | Entitlement file names and all build script references |
| `app/assets/transcriber*`, `app/design-system/assets/brand/transcriber*`, `app/design-system/transcriber-design-system.html` | Move | Asset and HTML renames |
| `app/native/sources/**/transcriber-*.swift`, `app/native/tests/transcriber-tests/transcriber-*.swift`, `fork-*-tests.swift` | Move | 98 Swift source and test basenames |
| `app/native/sources/native-app/resources/transcriber-export-logo.png` | Move | Resource renamed and `Package.swift` resource copy list updated |
| `app/native/Package.swift`, `app/scripts/build_native_app.sh`, `app/scripts/*.sh`, `scripts/app.sh`, `scripts/check_licenses.sh` | Modify | Path references |
| `app/feature-catalog/**/*.md`, `app/manual-testing-playbook/**/*.md`, `references/**/*.md`, `app/ARCHITECTURE.md`, `app/README.md`, `README.md`, `.github/**` | Modify | Path references updated mechanically |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

| ID | Requirement | Verification | Priority |
|----|-------------|--------------|----------|
| R-001 | Rename the 9 directory names with `git mv` and intermediate moves where a move is case-only or needs two steps: `app/transcriber-native` to `app/native` with `sources/native-app`, `sources/native-app-shell`, `sources/transcriber-core`, `sources/transcriber-cli`, `sources/transcriber-llm`, `tests/transcriber-tests`, and `app/transcriber-xcode` to `app/xcode`. Update every `path:` in `Package.swift`, `project.yml`, `scripts/build_native_app.sh`, `scripts/app.sh`, `scripts/check_licenses.sh`, `.gitignore`, `checkers` and docs. | `test -d app/native/sources/native-app && test -d app/native/sources/native-app-shell && test -d app/native/sources/transcriber-core && test -d app/native/sources/transcriber-cli && test -d app/native/sources/transcriber-llm && test -d app/native/tests/transcriber-tests && test -d app/xcode` exits 0 and `rg 'transcriber-native\|transcriber-xcode'` in live code and manifests returns no unresolved path | P0 |
| R-002 | Rename all 118 tracked file basenames containing `transcriber` or `fork` outside `specs/` with the deterministic prefix-strip and explicit exception map. The 96 Swift files strip `transcriber-`, the two fork tests become `branding-tests.swift` and `query-plan-tests.swift`, `transcriber.icns` to `app.icns`, `transcriber_app_icon.png` to `app_icon.png`, `transcriber-export-logo.png` to `export-logo.png`, `transcriber-github-ss.png` to `github-ss.png`, `transcriber-readme-og.jpg` to `readme-og.jpg`, `transcriber-design-system.html` to `design-system.html`, `transcriber_spm_cache.sh` to `spm_cache.sh`, `Transcriber.entitlements` to `App.entitlements`, `TranscriberLocalOnly.entitlements` to `LocalOnly.entitlements`, and the 10 brand assets lose `transcriber-` or `transcriber-`. Verify with the generated map that 118 old basenames map to 118 new basenames. | `git ls-files \| grep -v '^specs/' \| awk -F/ '{b=$NF} tolower(b) ~ /transcriber\|fork/' \| wc -l` prints 0 and `wc -l scratch/path-rename-map.tsv` prints at least 118 plus directory rows | P0 |
| R-003 | Run one deterministic rename generator over the frozen pre-116 tree. Record every old path and new path in `scratch/path-rename-map.tsv`, check collisions on the target basenames inside each directory after Unicode NFC normalization and case folding, including unprefixed names, and write set parity (`old set minus new set` and `new set minus old set` both empty) and collision proof to `scratch/path-rename-parity.md`. Use intermediate `git mv` commits for case-only changes and never rewrite file bodies inside the rename commit. | Generator exits 0, parity sets are empty, collision report has 0 rows, and `git diff --summary` on the move commit shows only rename entries | P0 |
| R-004 | Update every path reference outside `specs/`: `Package.swift` resource names and target paths, `project.yml` package and source paths, `scripts/build_native_app.sh` (package dir, local-vqe, icons, CLI binary, entitlements, app bundle), `scripts/app.sh`, `scripts/check_licenses.sh`, `scripts/checks/exclusions.txt`, `scripts/checks/test_*.py` fixtures, `scripts/spm_cache.sh`, `.gitignore`, `.github/workflows/`, `README.md`, `ROUTER.md`, `AGENTS.md`, `app/README.md`, `app/ARCHITECTURE.md`, `app/docs/`, `app/design-system/README.md`, `app/design-system/DESIGN.md`, `references/`, `app/feature-catalog/` and `app/manual-testing-playbook/`. Keep historical changelog and history entries as reviewed evidence. | `rg -n 'app/transcriber-native\|app/transcriber-xcode\|transcriber-native/\|transcriber-xcode/\|transcriber-.*\\.swift\|transcriber\\.icns\|transcriber-design-system\|transcriber_spm_cache\|TranscriberLocalOnly\|Transcriber\\.entitlements'` outside `specs/` returns only the reviewed compatibility and historical exception rows | P0 |
| R-005 | Check every rename target against case-insensitive and Unicode-normalized namespace collisions and against Swift file name uniqueness in its target folder. The prefix-strip rule has 0 collisions on the measured tree. Record that result and fail the build if a later file introduces one. The two fork tests and all assets get explicit mapping rows so no fallback guess is needed. | The collision check script exits 0 over all 2919 tracked paths outside specs and prints `collisions=0` | P1 |
| R-006 | Keep the build green after the moves. `app/native/Package.swift` compiles, `app/xcode/project.yml` generates the Xcode project if `xcodegen` is present, `scripts/build_native_app.sh` builds, previews build, and the four checkers run over the new paths at or below the recorded baselines (catalog anchors 40 or fewer, playbook 0, convention 0, README images clean after index Head alignment). Update `exclusions.txt` to the renamed paths (`native/sources/transcriber-core/qwen3-asr/`, `native/sources/transcriber-llm/`, `native/sources/gemma-audio-evaluation/`, `native/sources/native-app/whisper-preview-segment-seeker.swift`). | Build prints its `ok` line, both gates pass at equal counts, and the four checker outputs are recorded in scratch | P0 |
| R-007 | Verify the final tracked path scan, symlink destination scan and stale path scan. Run the loop `land-116` path expression locally: `git ls-files \| grep -v '^specs/' \| grep -i -E 'transcriber\|fork' \| wc -l` prints 0. Run a NUL-safe scan over every symlink target and prove every link resolves to a real file. Update `scripts/check_licenses.sh` expected paths for renamed directories, keeping its Lucide cleanup for child 004 or closing it here if it is the only caller. | Path scan prints 0, symlink scan prints `broken=0`, and `bash scripts/check_licenses.sh` reports no missing renamed path | P0 |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: 9 directory names and 118 file basenames are renamed with a recorded deterministic map and parity proof.
- **SC-002**: `git ls-files` outside `specs/` shows 0 paths matching `transcriber` or `fork` case-insensitively.
- **SC-003**: 0 collisions exist after Unicode NFC and case folding, including unprefixed files.
- **SC-004**: Every path reference in code, manifests, scripts, docs and catalogs resolves and the build, both gates and the four checkers pass at or below baseline.
- **SC-005**: Symlink destinations resolve and no old path remains outside reviewed history and the compatibility map.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Risk | Prefix stripping collides with an existing file in the same folder | High | Run the collision check over the whole tree before moving. Abort and choose a reviewed explicit name on any collision |
| Risk | Moving 1085 files under `app/transcriber-native` while 003 renames symbols on top | High | Land 002 as pure moves plus path reference updates, no symbol changes, and build from that frozen clean commit before 003 |
| Risk | `scripts/checks/test_*.py` fixtures hardcode old `transcriber-native` sample paths | Medium | Update all fixtures in this child and run the 119 tests |
| Risk | Historical changelog and `references/history-and-open-items.md` mention old paths | Medium | Keep historical text as evidence, list it in the reviewed exception list, never rewrite history text |
| Dependency | Child 001 moves `scripts/fork.sh` and `app/fork` data first | Green | Build after 001 and use `scripts/app.sh` and `scripts/checks` in path updates |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:design -->
## 7. DESIGN

### Path map targets

| Old | New |
|-----|-----|
| `app/transcriber-native/` | `app/native/` |
| `app/native/sources/transcriber-native-app/` | `app/native/sources/native-app/` |
| `app/native/sources/transcriber-native-app-shell/` | `app/native/sources/native-app-shell/` |
| `app/native/sources/transcriber-core/` | `app/native/sources/transcriber-core/` |
| `app/native/sources/transcriber-cli/` | `app/native/sources/transcriber-cli/` |
| `app/native/sources/transcriber-llm/` | `app/native/sources/transcriber-llm/` |
| `app/native/tests/transcriber-tests/` | `app/native/tests/transcriber-tests/` |
| `app/transcriber-xcode/` | `app/xcode/` |
| `scripts/transcriber_spm_cache.sh` | `scripts/spm_cache.sh` |
| `app/assets/transcriber.icns` | `app/assets/app.icns` |
| `app/assets/transcriber_app_icon.png` | `app/assets/app_icon.png` |
| `app/design-system/transcriber-design-system.html` | `app/design-system/design-system.html` |
| `app/scripts/Transcriber.entitlements` | `app/scripts/App.entitlements` |
| `app/scripts/TranscriberLocalOnly.entitlements` | `app/scripts/LocalOnly.entitlements` |

Every other old basename follows prefix stripping with an explicit exception row in the map. Product names, module names, Swift symbols, bundle identifiers and on-disk data names are deliberately left for children 003 and 007 so each commit has one reviewable purpose.
<!-- /ANCHOR:design -->

---

<!-- ANCHOR:questions -->
## 8. OPEN QUESTIONS AND DEFAULTS

Defaults taken pending the operator in this non-interactive planning run:

1. Target directory names follow the advisor suggestion `native/` and `sources/native-app/`, with the matching module names in child 003.
2. Files strip `transcriber-` or `transcriber_` from the basename without a replacement prefix where the stripped name is collision-free, which holds for all 118 measured files.
3. Exception file names are `app.icns`, `app_icon.png`, `LocalOnly.entitlements`, `App.entitlements`, `design-system.html` and `spm_cache.sh`.
4. Historical records stay unchanged as evidence. All live docs and current catalog entries update to the new paths.
5. `app/cotypist-input-method` and `app/ai-elements-swift` stay at their old paths until children 004 and 005 move or delete them.

Open questions for the operator: none blocking.
<!-- /ANCHOR:questions -->
