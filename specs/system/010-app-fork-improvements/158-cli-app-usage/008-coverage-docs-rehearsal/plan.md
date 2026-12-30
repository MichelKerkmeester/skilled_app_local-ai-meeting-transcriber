---
title: "Implementation Plan: Phase 8: coverage-docs-rehearsal"
description: "[2-3 sentences: what this implements and the technical approach]"
trigger_phrases:
  - "coverage docs rehearsal plan"
importance_tier: "normal"
contextType: "general"
---

<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Coverage, docs and rehearsal
<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

Swift 6, SwiftUI and AppKit sources under `app/native/`; the bot mode is a Debug-only mode of the app itself, started by `transcriber-cli` on a throwaway home; macOS with the app's own minimum.

### Overview

Close the packet: the coverage list executed row by row, every document naming the commands, a rehearsal script the operator runs alone, and a clean validation.

### Owner in person

- Run the rehearsal script alone and record the run

### Worker

- Execute the coverage list, write the docs and the script, validate the packet
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready

Phases 002-007 are complete: every command and refusal exists and is tested.

### Definition of Done

The operator reads one page, runs one script and has used the whole app through the command line on an invented library; the packet validates clean.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern

Docs land in the same commit as the commands they name; the spec command and the catalog checkers pin the names so docs cannot drift.

### Key Components

coverage.md, catalog and playbook entries, CLI README and spec entries, cli-capabilities.md and user-guide.md, the rehearsal script.

### Data Flow

Commands land, then docs name them in the same commit; the checkers pin names and anchors; validation closes the packet.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: none visible expected; any visible change lands with its design-system entry in the same commit.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Execute the coverage list
2. Write the docs and the rehearsal script
3. Validate the packet and update the phase map
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

The catalog and playbook checkers, both design-system checks, the operator's rehearsal run and validate.sh --strict on the packet and each phase.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Phases 002-007 (everything the docs describe).
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Docs changes revert cleanly; no app code changes in this phase.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map). This phase is 8 of 8; its predecessor and successor are named in `spec.md` section 1.
<!-- /ANCHOR:phase-deps -->
