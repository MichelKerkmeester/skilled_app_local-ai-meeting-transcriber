---
title: "Implementation Plan: Updates in the app"
description: "Automatic checks behind the person's switch, never install during a recording, plain status words, library backup on update, and help to leave a translocated copy"
trigger_phrases:
  - "download and updates updates in the app plan"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Updates in the app

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

Swift, SwiftUI and AppKit sources under `app/`; shell and Python release tooling under `app/scripts/` and `scripts/`; macOS 14.2 or later.

### Overview

Finish the in-app update behaviour on the working preprod channel: the person's switch, the recording guard with install-on-quit, plain sentences for every state, backup-before-migrate, and an install offer that also fires from translocated and Downloads launches.

### Owner in person

- Record a real meeting, trigger checks and updates around it, and confirm nothing interrupts or loses it.
- Approve the plain status and stranded-copy sentences.

### Worker

- Wire the switch, guard, Ready state and install-on-quit in the delegate and About card.
- Extend post-install detection to translocated and read-only paths and keep its words beside Sparkle's refusal.
- Update the design-system README, pictures and lists for every visible change in the same commit.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready

The [entry condition](spec.md#phase-context) holds.

### Definition of Done

Preprod proves the switch, the guard during a real recording, every status sentence, the backup-and-migrate launch, and the stranded-copy offer from each launch path.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern

Download freely, install only when safe. The meeting always wins; everything else waits as Ready with words.

### Key Components

See [Files to Change](spec.md#3-scope).

### Data Flow

Phase 004's preprod channel drives the delegate; recording state gates installation; the About card renders the resulting status; phase 006 publishes through the same behaviour.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: The About version card and update badge atoms are shared parts; change the shared part once and update its design-system record in the same commit.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Worker wires switch, guard and status sentences; owner approves the words.
2. Worker extends stranded-copy detection; owner proves the live-meeting cases on preprod.
3. Backup-before-migrate is proved on a copied library and the summary records the older-build verdict.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Named suites for the touched update and post-install files, plus the owner's live-meeting proof on preprod. No full-suite lane run; the main session runs every test on the joined version.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Phase 004's preprod channel. No purchase is involved.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Remove the guard and switch wiring and restore the previous presentation; the preprod feed and copied test libraries are discarded, the real library untouched.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map).
<!-- /ANCHOR:phase-deps -->
