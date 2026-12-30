---
title: "Implementation Plan: Phase 7: safety-stand-ins"
description: "[2-3 sentences: what this implements and the technical approach]"
trigger_phrases:
  - "safety stand ins plan"
importance_tier: "normal"
contextType: "general"
---

<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Safety and stand-ins
<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

Swift 6, SwiftUI and AppKit sources under `app/native/`; the bot mode is a Debug-only mode of the app itself, started by `transcriber-cli` on a throwaway home; macOS with the app's own minimum.

### Overview

The safety design proven, not asserted: one test per rule, each with a mutant that fails when the guard is removed, and a build check that what ships contains no bot mode.

### Owner in person

- Read the refusal matrix and answer the real-library question (parent open question 2)

### Worker

- Write the stand-ins, gates and build check
- Write BotSafetyTests with a mutant per guard
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready

Phases 002-006 are complete: the commands whose refusals are tested exist.

### Definition of Done

BotSafetyTests passes with every mutant caught; the Release build check passes; the shipped app contains no bot mode.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern

Refuse by default, answer with a stand-in, and prove each refusal with a test plus a mutant; the bot mode compiles out of Release.

### Key Components

bot-mode.swift stand-ins and gates, bot-command.swift exit-13 paths, the app/scripts build check, bot-safety-tests.swift.

### Data Flow

Every risky request hits a gate before any side effect; the gate answers exit 13 with the stand-in named in the fix.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: none visible. No Settings toggle is added (parent open question 4).
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Owner answers the real-library question
2. Write the stand-ins and gates
3. Write the matrix tests with mutants and the build check
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

BotSafetyTests through the shared pool with another app frontmost; every guard has a mutant that fails; the Release build check runs in the gate.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Phases 002-006 (the commands whose refusals are tested) and the owner's real-library answer.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Remove the stand-ins and gates; the earlier phases keep their per-phase guards, which remain tested.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map). This phase is 7 of 8; its predecessor and successor are named in `spec.md` section 1.
<!-- /ANCHOR:phase-deps -->
