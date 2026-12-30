---
title: "Implementation Plan: One release command and CI"
description: "One command publishes the free DMG and feed from a clean tree, with hosted re-verification; company mode joins in phase 010; CI stays secret-free"
trigger_phrases:
  - "download and updates release command and ci plan"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: One release command and CI

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

Swift, SwiftUI and AppKit sources under `app/`; shell and Python release tooling under `app/scripts/` and `scripts/`; macOS 14.2 or later.

### Overview

Adapt the proven release shape into one command: free mode publishes Stage A now from a clean exact `main` with draft-first hosted verification, and a company mode seam lets phase 010 enable Developer ID signing and notarization later without a second command. CI stays unsigned and secret-free in both modes.

### Owner in person

- Give the yes for the first real tag, push and publication, and be present for the run.
- Confirm the test-gate entry if phase 001 left it open.

### Worker

- Add explicit free and company modes to `release.sh` and mode-gated checks to `verify_update_flow.sh`.
- Write the secret-free CI workflow and rewrite `RELEASE_CHECKLIST.md`, company sections marked Stage B.
- Rehearse a deliberate failure and a resume before any real publication.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready

The [entry condition](spec.md#phase-context) holds.

### Definition of Done

A free-mode rehearsal publishes a re-verified draft, a deliberate failure publishes nothing, a resume completes without duplication, and CI passes secret-free.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern

Same command, same step order, two signing modes. Draft first, hosted proof second, publication last, in both modes.

### Key Components

See [Files to Change](spec.md#3-scope).

### Data Flow

Phases 002, 004 and 005 outputs enter the gated command; the draft and its hosted verification precede the owner's publication yes; phase 007 proves the published artifacts and phase 010 flips the mode seam.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: None.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Worker adds modes to the release command and verifier; owner confirms the test entry.
2. Worker writes secret-free CI and updates the checklist.
3. Worker rehearses failure and resume; owner gives the publication yes for the rehearsal draft.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Command rehearsals only in this phase: a successful draft run, a deliberate-failure run, and a resume run, each with hosted read-backs. CI runs its own unsigned workflow. No real publication.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Phases 004 and 005. Phase 010 later enables company mode in this same command.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Keep the release a draft or withdraw it, restore the previous command and checklist from git, and delete the CI workflow; no feed item was published to production clients.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
