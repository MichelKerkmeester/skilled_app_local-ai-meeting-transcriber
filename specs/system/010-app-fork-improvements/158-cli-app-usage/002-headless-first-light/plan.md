---
title: "Implementation Plan: Phase 2: headless-first-light"
description: "[2-3 sentences: what this implements and the technical approach]"
trigger_phrases:
  - "headless first light plan"
importance_tier: "normal"
contextType: "general"
---

<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Headless first light
<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

Swift 6, SwiftUI and AppKit sources under `app/native/`; the bot mode is a Debug-only mode of the app itself, started by `transcriber-cli` on a throwaway home; macOS with the app's own minimum.

### Overview

First light: one session command set that opens the app without a window on an invented library, reads one page, clicks one control and takes a picture, with the safety guards proven from the first command.

### Owner in person

- Pick the way (parent open question 1) and build the Debug dev build
- Try the first session once it exists and read the hiddenness proof in the start reply

### Worker

- Write the mode, guards, fixture, session channel and the first commands
- Write BotModeTests and BotCLITests, each failing before its code
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready

The operator's way decision is recorded and the Debug dev build exists.

### Definition of Done

A bot script runs start, navigate, tree, click, snapshot, stop with exit 0 throughout and no window on screen at any point.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern

A Debug-only mode of the app itself, started by the CLI as a child process on a throwaway home; the SpeedWalk guards and the ui channel are generalized, not reinvented.

### Key Components

app-entry.swift (mode check), bot-mode.swift (guards, fixture, hosting, server), bot-session.swift (types), bot-command.swift (commands).

### Data Flow

CLI posts one request with the session token on the per-session notice; the session app answers reply.json in a 0700 folder; the CLI prints the tree, diff or envelope.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: none visible. The bot mode is invisible; no design-system change is expected.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Owner picks the way and builds the Debug dev build
2. Worker writes tests first, then the mode and commands
3. Worker runs the suites through the shared pool and records outputs
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

BotModeTests and BotCLITests through the shared pool; the hiddenness proof runs with another app frontmost; each behavior has a test that fails without its code.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

The operator's way decision (parent open question 1) and the Debug dev build.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Delete bot-mode.swift, bot-session.swift, bot-command.swift and the entry check; no other file changes and no home outside the temporary folder is touched.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map). This phase is 2 of 8; its predecessor and successor are named in `spec.md` section 1.
<!-- /ANCHOR:phase-deps -->
