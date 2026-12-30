---
title: "Implementation Plan: Phase 4: windows-menus-dialogs"
description: "[2-3 sentences: what this implements and the technical approach]"
trigger_phrases:
  - "windows menus dialogs plan"
importance_tier: "normal"
contextType: "general"
---

<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Windows, menus and dialogs
<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

Swift 6, SwiftUI and AppKit sources under `app/native/`; the bot mode is a Debug-only mode of the app itself, started by `transcriber-cli` on a throwaway home; macOS with the app's own minimum.

### Overview

Every surface a person meets — windows, menus, sheets, panels, floating windows and dialogs — opens, reads and answers through the session, with alerts answered as session dialogs so the main thread never blocks.

### Owner in person

- Try menus and dialogs on the scratch build and record the try

### Worker

- Write the surface commands and the dialog answer path
- Write one test per coverage surface
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready

Phase 003 is complete: person input works on the session.

### Definition of Done

A bot script opens a menu, chooses a row, resizes, zooms and answers a dialog with exit 0 throughout and the hiddenness proof holding.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern

The app hosts every surface in-process; the registries open the same trigger a click does; alerts become session dialogs instead of blocking modals.

### Key Components

bot-mode.swift surface handling, bot-command.swift surface commands, bot-session.swift window and dialog types, bot-surfaces-tests.swift.

### Data Flow

The CLI sends a surface request; the session opens or reads the surface in-process and replies with its tree or the dialog's buttons.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: none visible. Floating panels stay off screen under the off-screen guard.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Write the surface tests per coverage row
2. Write the surface commands and dialog path
3. Run the suites and record results
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

BotSurfacesTests through the shared pool, one test per coverage row marked phase 004, plus a planted-alert dialog test.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Phase 003 (person input).
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Remove the surface commands and handling; phases 002-003 keep passing.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map). This phase is 4 of 8; its predecessor and successor are named in `spec.md` section 1.
<!-- /ANCHOR:phase-deps -->
