---
title: "Skilled Transcriber Swift Testing Conventions"
description: "swift-testing conventions for the app: @Suite and @Test naming, #expect and #require, fixture-only tests, headless presentation and shard commands."
trigger_phrases:
  - "skilled transcriber swift testing"
  - "swift-testing suite conventions"
  - "Skilled Transcriber test fixtures and no network"
  - "headless presentation test support"
importance_tier: normal
contextType: implementation
version: 1.0.0.0
---

# Skilled Transcriber Swift Testing Conventions

Open this when adding or changing tests under `app/native/tests/`.

---

## 1. OVERVIEW

### Purpose

Set the app's swift-testing conventions, fixture discipline, headless window rule and the commands that run a single suite, a shard or the full gate.

### When to Use

- Adding a test file or a suite for changed app behaviour.
- Fixing a locally failing suite before the gate.
- Checking that a test uses synthetic fixtures only.

### Source

Distilled from `app/AGENTS.md` lines 3-66 before the app contract became a pointer, `app/CONTRIBUTING.md` lines 109-138 before the slimmed dev setup and `app/native/tests/transcriber-tests/app-release-version-tests.swift` lines 1-20.

---

## 2. SUITES AND ASSERTIONS

- Use swift-testing: `import Testing`, `@Suite("Display name")`, `@Test("behaviour sentence")` and `#expect` or `#require` from the `Testing` module.
- Test files live under `app/native/tests/`, in `transcriber-tests/` and `gemma-audio-evaluation-tests/`. Suite files use kebab-case names, usually ending `-tests.swift`. The shot catalogs live in the `*-state-shots.swift` and `*-render-shots.swift` files as enums such as `MeetingsStateShots` and `MeetingModelShots`, and `app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift` reads them. The rows and forms files also hold a `@Suite` with `@Test` methods beside their catalog.
- A `--filter` or `--skip` pattern matches a suite by its type name, not its display name.
- A new suite needs no list: the gate runs every suite `swift test` finds except the speed group, whose pattern `GATE_SPEED_SUITES` stands in `scripts/gate-config.sh`.
- Suites named after their file or behaviour make the gate log readable. The current suites read `@Suite("App release version")` with a matching `AppReleaseVersionTests` type.
- Use `#require` for unwrapping and preconditions that make the rest of the test meaningless. Use `#expect` for behaviour checks.

---

## 3. FIXTURES AND NO NETWORK

- Use synthetic fixtures only. Never read or copy real meetings, transcripts, notes, settings or API keys.
- Tests use temporary support folders and invented values. References to real user data belong in no test.
- Tests must not call a network provider. A provider or backend test uses a local stub or an explicit fixture flag.
- Reference or model tests need explicit fixture flags. Ordinary CI exercises synthetic, frontend and guard tests.
- Guard suites open source files by name and assert on their text. A comment or file name change can break them.

---

## 4. HEADLESS WINDOWS

- The test-only target `HeadlessPresentationTestSupport` takes over `NSWindow` ordering when the test bundle loads, so the gate runs on a machine in use.
- A test must not depend on a window being on screen or key. `cacheDisplay(in:to:)` renders a laid-out window without ordering it in.
- A view that only answers synthetic clicks in a real window uses `TranscriberHeadlessPresentationOrderInTransparent(window)` and counts only windows with a visible alpha.
- A test never calls `performClick`. It runs an event loop of its own, whose late stop ends the run loop of the test process with exit 0 and no end line. Send the action of the button, or press through `sendEvent` on a window that is ordered in.
- The same target gives the test process a temporary home and seals the real one. A run that ends with signal 9 opened the person's library, models, preferences or Keychain. The README of `app/native/tests/headless-presentation-test-support/` shows how a hand run brings cloned models.
- A test never opens a browser, an application or a settings page. The same target locks every opening call at load (`NSWorkspace` opens, SwiftUI `openURL` and `Link`, the `SMAppService` settings page, `Process` with `/usr/bin/open`), records each ask and prints `REAL OPEN STOPPED <address> via <selector>`; a test that means to join replaces `controller.openMeetingURL` itself, and `open-lock-tests.swift` proves the lock.
- Temporary files go to `FileManager.default.temporaryDirectory`, never to `NSTemporaryDirectory()` or a written `/tmp` path. In a test host that is one folder, removed when the host ends. A bare `NSTemporaryDirectory()` in the test target reaches the same folder through a stand-in in `support-folder-guard-tests.swift`. A file a person has to look at afterwards goes to `TranscriberTestHostKeptFolder()` under a fixed name.

---

## 5. RUN COMMANDS

`bash scripts/app.sh build` builds and verifies the app but runs no tests. The gate runs by hand from the repository root, as `app/maintenance/README.md` section 3 describes:

```bash
source scripts/gate-config.sh
C="${TRANSCRIBER_CACHE:-$HOME/Library/Caches/transcriber/$(basename "$PWD" | tr -cs 'A-Za-z0-9._-' '-')$(printf '%s' "$PWD" | shasum -a 256 | cut -c1-12)}"
M="$C/spm/test/out/Products/Debug/transcriber-test.metallib"
rsync -a --delete --filter='P native/local-vqe/lib/' --exclude=/maintenance/ app/ "$C/src/" \
  && TRANSCRIBER_MLX_EVAL_METALLIB="$M" swift test --package-path "$C/src/${GATE_PACKAGE_PATH#app/}" \
    --scratch-path "$C/spm/test" --skip "$GATE_SPEED_SUITES"
```

From `app/` a single suite or every suite but speed is:

```bash
swift test --package-path native --filter AppReleaseVersionTests
./scripts/run_ci_tests.sh
```

Substitute the desired suite type for `AppReleaseVersionTests`. A run of every suite includes the MLX evaluation suites and needs the metallib that `app/scripts/run_ci_tests.sh` builds and passes through `TRANSCRIBER_MLX_EVAL_METALLIB`.

Pass `--scratch-path "$HOME/Library/Caches/transcriber-spm/test"` or set `TRANSCRIBER_SWIFTPM_SCRATCH_PATH` for a hand run so two builds never share a scratch path. The gate itself is described in `references/testing/gate.md`.
