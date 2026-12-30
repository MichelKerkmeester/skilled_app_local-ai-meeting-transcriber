---
title: "Implementation Plan: Phase 5: ids-tree-diffs"
description: "[2-3 sentences: what this implements and the technical approach]"
trigger_phrases:
  - "ids tree diffs plan"
importance_tier: "normal"
contextType: "general"
---

<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Stable ids, tree, diffs and errors
<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

Swift 6, SwiftUI and AppKit sources under `app/native/`; the bot mode is a Debug-only mode of the app itself, started by `transcriber-cli` on a throwaway home; macOS with the app's own minimum.

### Overview

One uniform command surface: a stable id per control, one tree shape, one diff format, one error table, JSON everywhere, and a session that stays open between calls.

### Owner in person

- Read the command reference once written and record the read

### Worker

- Write the id layer, tree shape, diff engine, error table and session file
- Write BotIdsTests including the id walk over every coverage page
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready

Phase 004 is complete: every surface opens and reads.

### Definition of Done

The three commands.md examples run against the real session with the exact shapes the mock printed.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern

Ids derive from the app's own identifiers, registry item ids and store ids, with a documented deterministic fallback; the diff compares the tree before and after each action.

### Key Components

bot-mode.swift id layer and diff engine, bot-session.swift types, bot-command.swift envelopes and session file, bot-ids-tests.swift.

### Data Flow

Every action request carries the session token; the reply carries the tree diff or the structured changes; session.json lets later calls find the session.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: none visible. This phase changes the bot surface only.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Write the id walk test over every coverage page
2. Write the id layer, tree, diff and error table
3. Run the examples and the suites
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

BotIdsTests through the shared pool; the id walk runs in the gate so later page changes fail it; the examples match the mock shapes.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Phase 004 (all surfaces openable).
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Remove the id layer and uniform envelopes; phases 002-004 keep their own replies and keep passing.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map). This phase is 5 of 8; its predecessor and successor are named in `spec.md` section 1.
<!-- /ANCHOR:phase-deps -->
