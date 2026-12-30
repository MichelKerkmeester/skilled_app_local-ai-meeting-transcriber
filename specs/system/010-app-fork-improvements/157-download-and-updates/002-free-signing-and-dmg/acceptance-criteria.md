---
title: "Acceptance Criteria: Free signing and the DMG"
description: "Evidence for free signing and the dmg."
trigger_phrases:
  - "download and updates free signing and dmg acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Free signing and the DMG

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/157-download-and-updates/002-free-signing-and-dmg`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-30
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the phase entry condition, when the named check runs, then REQ-001 holds: The free-signed bundle carries one chosen identity on the app, Sparkle helpers, frameworks, bundled libraries and `transcriber-cli`; `codesign --verify --deep --strict` passes; no hardened-runtime flag and no timestamp are present; the approved entitlements are unchanged and `verify_local_only_entitlements.sh` passes. | `codesign -dvvv` readbacks show one identity, no runtime flag, no timestamp on app and DMG, and the local-only entitlements check passes. | Met (throwaway identity, `rehearsal.md` §2) | - | 2026-12-30 |
| AC-002 | REQ-002 | Given the phase entry condition, when the named check runs, then REQ-002 holds: The designated requirement read back from `codesign -dvvv` is byte-identical on two successive free builds differing only in version, or the phase records the ad-hoc fallback from phase 001 with its re-asked-permission consequence stated. | Two quoted requirement strings are compared in `rehearsal.md`; identical, or the ad-hoc fallback is recorded with its consequence. | Met (`rehearsal.md` §3: identical, cross-verified both ways; ad hoc contrast differs) | - | 2026-12-30 |
| AC-003 | REQ-003 | Given the phase entry condition, when the named check runs, then REQ-003 holds: A Sparkle preprod update from the first free build to the second is accepted and installed, and the record states for microphone, screen recording, accessibility and input monitoring whether each grant survived without a new prompt, and for a vault credential whether it stayed readable without a keychain prompt. | The update record names each of the four permissions and one credential as survived without a prompt, or quotes the prompt that appeared. | Waived: running-app step scripted for the owner (`L/live/free/with-the-owner.md`); tool-level and source-level acceptance proved in `rehearsal.md` §7 | Owner-run rehearsal, phase 003 | - |
| AC-004 | REQ-004 | Given the phase entry condition, when the named check runs, then REQ-004 holds: The first open of a downloaded free build on the named current macOS is recorded step by step with the blocked dialog, the Open Anyway location, authentication and confirmation quoted verbatim; no step is paraphrased from memory. | The blocked dialog and every rescue step are quoted verbatim with the macOS version named in `rehearsal.md`. | Waived: no launch was permitted in this run; `spctl` and `syspolicy_check` reads without launching are in `rehearsal.md` §6, verbatim dialog words are the owner's script | Owner-run rehearsal, phase 003 | - |
| AC-005 | REQ-005 | Given the phase entry condition, when the named check runs, then REQ-005 holds: Launching from the DMG mount and from a quarantined Downloads copy are both recorded: the bundle path seen, Sparkle's read-only or translocated refusal wording, and the `post-install-checker.swift` detection gap with its file and line for phase 005. | Both launch paths quote the bundle path seen and Sparkle's refusal wording, and the checker gap cites `post-install-checker.swift` by line. | Waived: launches are the owner's script; refusal wording and checker gap are quoted from the pinned sources in `rehearsal.md` §7 (`post-install-checker.swift:65`) | Owner-run rehearsal, phase 003; repair phase 005 | - |
| AC-006 | REQ-006 | Given the phase entry condition, when the named check runs, then REQ-006 holds: The DMG is built from the free-signed app with the existing background, icon positions and Applications link, with measured app and DMG sizes and a DMG window screenshot recorded. | Measured app and DMG sizes and a DMG window screenshot are recorded in `rehearsal.md`. | Waived: plain free DMG built and measured with no window (`rehearsal.md` §5); Finder layout and screenshot deferred | Phase 003 clean venue | - |
| AC-007 | REQ-007 | Given the phase entry condition, when the named check runs, then REQ-007 holds: The format choice is recorded in `format-choice.md` with the DMG-versus-package comparison and one reason that decides it for Stage A. | `format-choice.md` records the comparison and the deciding reason in a few lines. | Met (`format-choice.md`, decided 2026-12-30) | - | 2026-12-30 |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Worker-run proofs are recorded in `rehearsal.md` (REQ-001, REQ-002, REQ-007 met). REQ-003 to REQ-006 carry recorded waivers: the running-app and Finder-window parts are the owner's scripted rehearsal and phase 003, and T001 (the owner's own certificate) is still the owner's step.
<!-- /ANCHOR:closure -->
