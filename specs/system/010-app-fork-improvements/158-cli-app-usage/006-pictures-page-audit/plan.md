---
title: "Implementation Plan: Phase 6: pictures-page-audit"
description: "[2-3 sentences: what this implements and the technical approach]"
trigger_phrases:
  - "pictures page audit plan"
importance_tier: "normal"
contextType: "general"
---

<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Pictures and the page audit
<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

Swift 6, SwiftUI and AppKit sources under `app/native/`; the bot mode is a Debug-only mode of the app itself, started by `transcriber-cli` on a throwaway home; macOS with the app's own minimum.

### Overview

A bot that can see and judge: pictures of any window or element, before/after pairs, and the audit walk that lists every control without a name, hand pointer or cut text — the finder's measurements as a command.

### Owner in person

- Look at the audit findings on the invented library and record the look

### Worker

- Write the picture commands and the audit walk on the finder's measurements
- Write BotAuditTests with planted faults of each kind
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready

Phase 005 is complete: stable ids and the uniform tree exist.

### Definition of Done

The third commands.md example runs against the real session with the shape the mock printed; planted faults of all three kinds are found.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern

Pictures via cacheDisplay with private-file rules; the audit reads the same Debug fact records (pointer, cut, interface facts) the interface finder reads.

### Key Components

bot-mode.swift pictures and audit, bot-command.swift snapshot and audit commands, bot-session.swift finding types, bot-audit-tests.swift.

### Data Flow

The CLI sends a picture or audit request; the session draws or measures in-process and replies with the PNG path or the finding list.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Shared parts: none visible. Pictures stay in the throwaway home or the path given, mode 0600.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Write the audit tests with planted faults
2. Write the picture commands and audit walk
3. Run the example and the suites
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

BotAuditTests through the shared pool; planted faults of all three kinds must be found; a clean page exits 0.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Phase 005 (stable ids and uniform tree).
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Remove the audit and element-picture commands; phase 002's window snapshot remains.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

Follow the [phase map](../spec.md#phase-documentation-map). This phase is 6 of 8; its predecessor and successor are named in `spec.md` section 1.
<!-- /ANCHOR:phase-deps -->
