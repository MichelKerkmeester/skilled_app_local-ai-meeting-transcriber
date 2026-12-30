---
title: "Implementation Plan: Phase 3: person-input"
description: "[2-3 sentences: what this implements and the technical approach]"
trigger_phrases:
  - "person input plan"
importance_tier: "normal"
contextType: "general"
---

<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Person input
<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

Swift 6, SwiftUI and AppKit sources under `app/native/`; the bot mode is a Debug-only mode of the app itself, started by `transcriber-cli` on a throwaway home; macOS with the app's own minimum.

### Overview

Every input a person gives, posted inside the session process: hover, double click, right click, drag, scroll, type, keys, press, focus and wait, with hiddenness re-proved after each batch.

### Owner in person

- Try the input commands on the scratch build and record the try

### Worker

- Write the input layer, the transparent order-in and the commands
- Rehearse the three research UNKNOWNs and record the results
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready

Phase 002 is complete: the session, tree, click and snapshot exist.

### Definition of Done

A bot script hovers, double clicks, right clicks, drags, scrolls, types and presses keys with exit 0 throughout and the hiddenness proof holding.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern

In-process event posting (window.sendEvent / NSApp.postEvent) with a transparent order-in (alpha 0, ignores mouse events) only while a gesture command runs.

### Key Components

bot-mode.swift input layer, bot-command.swift input commands, bot-session.swift input types, bot-input-tests.swift.

### Data Flow

The CLI sends an input request with the session token; the session posts events into its own queue, settles, re-proves hiddenness and replies with the diff.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: none visible. The transparent order-in is invisible (alpha 0) and pointer-transparent.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Write the input tests first
2. Write the input layer and commands
3. Rehearse the UNKNOWNs, run the suites, record results
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

BotInputTests through the shared pool; the three rehearsal tests record hover, drag and focus-ring truth before any claim.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Phase 002 (session, tree, click, snapshot).
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Remove the input commands and the input layer; phase 002's commands remain and keep passing.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map). This phase is 3 of 8; its predecessor and successor are named in `spec.md` section 1.
<!-- /ANCHOR:phase-deps -->
