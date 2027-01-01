# AGENTS.md

This app folder is the source of Skilled Transcriber. The app engineering rules now live in the sk-code surface at [`../sk-code--skilled-transcriber/sk-code-app/SKILL.md`](../sk-code--skilled-transcriber/sk-code-app/SKILL.md).

## App Rules Pointer

Read the local mode before changing anything under `app/` or `scripts/`. Its reference map:

| Topic | Reference |
| --- | --- |
| Swift, Objective-C, C, shell and Python conventions | [`sk-code--skilled-transcriber/sk-code-app/references/swift/skilled-transcriber-swift.md`](../sk-code--skilled-transcriber/sk-code-app/references/swift/skilled-transcriber-swift.md) |
| Design system and tokens | [`sk-code--skilled-transcriber/sk-code-app/references/swiftui/design-system.md`](../sk-code--skilled-transcriber/sk-code-app/references/swiftui/design-system.md) |
| Keeping `design-system/` current | [`sk-code--skilled-transcriber/sk-code-app/references/swiftui/design-system-folder.md`](../sk-code--skilled-transcriber/sk-code-app/references/swiftui/design-system-folder.md) |
| Components and native UI | [`sk-code--skilled-transcriber/sk-code-app/references/swiftui/components.md`](../sk-code--skilled-transcriber/sk-code-app/references/swiftui/components.md) |
| Settings and Finite Settings | [`sk-code--skilled-transcriber/sk-code-app/references/swiftui/settings-and-finite.md`](../sk-code--skilled-transcriber/sk-code-app/references/swiftui/settings-and-finite.md) |
| Testing, gate and screenshots | [`sk-code--skilled-transcriber/sk-code-app/references/testing/gate.md`](../sk-code--skilled-transcriber/sk-code-app/references/testing/gate.md) |
| Build, install and land | [`sk-code--skilled-transcriber/sk-code-app/references/build-and-land.md`](../sk-code--skilled-transcriber/sk-code-app/references/build-and-land.md) |
| Privacy and public repo boundaries | [`sk-code--skilled-transcriber/sk-code-app/references/privacy.md`](../sk-code--skilled-transcriber/sk-code-app/references/privacy.md) |
| Docs alignment | [`sk-code--skilled-transcriber/sk-code-app/references/docs-alignment.md`](../sk-code--skilled-transcriber/sk-code-app/references/docs-alignment.md) |
| App internals | [`sk-code--skilled-transcriber/sk-code-app/references/app-internals.md`](../sk-code--skilled-transcriber/sk-code-app/references/app-internals.md) |
| Debugging and verification | [`sk-code--skilled-transcriber/sk-code-app/references/debugging.md`](../sk-code--skilled-transcriber/sk-code-app/references/debugging.md) and [`verification.md`](../sk-code--skilled-transcriber/sk-code-app/references/verification.md) |

## Design System Folder

[`design-system/`](design-system/README.md) shows every part and page with its README, code and picture. It must show the app as it is now.

- A change to a part, page, colour, word, icon or logo updates that folder in the same commit: the README, the picture and the lists `components.json` or `pages/pages.json`.
- Every folder in it has a `README.md`.
- Run `python3 design-system/scripts/component-pages.py --apply`, then the same with `--check`, then `python3 design-system/scripts/check-readme-shape.py`. Both checks print `issues 0`.
- What each kind of change owes stands in the reference above.

## App Identity and Pointers

- Skilled Transcriber is a fork of upstream `v0.8.6`. Upstream is an ideas reference only and is never merged or repinned.
- `app/` is the source of the app. The maintenance records live in `app/maintenance/`, described in [`maintenance/README.md`](maintenance/README.md), and the checkers live in `scripts/checks/`.
- Architecture and packages: [`ARCHITECTURE.md`](ARCHITECTURE.md).
- Database schema and persistence: [`database-schema.md`](database-schema.md).
- Visual reference: [`design-system/README.md`](design-system/README.md) and [`design-system/styles/mapping.md`](design-system/styles/mapping.md).
- Designer start page: [`design-system/START.md`](design-system/START.md). It names the token table, the copy file, the recipe and the component page for each design change.
- Contributor contract: [`CONTRIBUTING.md`](CONTRIBUTING.md).
- App front page: [`README.md`](README.md).

## Legal Notices

Keep the legal notices byte-identical. They are `LICENSE`, `NOTICE`, the root [`../LICENSE`](../LICENSE), [`../NOTICE`](../NOTICE), [`../THIRD-PARTY-NOTICES`](../THIRD-PARTY-NOTICES) and [`DCO`](DCO). Upstream's MIT terms and the Apache-2.0 notice for the vendored FluidAudio code stay in `app/LICENSE` and `app/NOTICE`.
