---
title: "Feature Specification: First launch on a clean machine"
description: "The stranger's first ten minutes with the free DMG: Open Anyway rescue, install to Applications, permissions in context, first model, offline words"
trigger_phrases:
  - "download and updates first launch clean machine spec"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: First launch on a clean machine

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | Planned |
| **Created** | 2026-12-30 |
| **Branch** | `layout-ship` |
| **Parent Spec** | `../spec.md` |
| **Parent Packet** | system/010-app-fork-improvements/157-download-and-updates |
| **Phase** | 3 of 10 |
| **Predecessor** | 002-free-signing-and-dmg
| **Successor** | 004-update-channel-and-keys
| **Handoff Criteria** | The first-launch walkthrough is recorded on a named clean venue with quoted words for install, rescue, each permission, model download and the offline case, including what a declined install costs. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** Phase 002's free DMG and its quoted first-open sequence. The full proof matrix is phase 007; this phase proves the path the page describes. See the [wait map](../spec.md#phase-documentation-map) and the [shared gates](../spec.md#shared-gates).

**Owner in person:** Operate the clean venue (fresh VM guest or a second macOS account with no developer tools in the path) and take the hands-on parts a script cannot: the Open Anyway rescue, permission prompts, choosing a meeting and speaking. In a VM without a microphone the speech step moves to the host second account; it is never faked.

**Worker:** Prepare the walkthrough script and record forms, observe and quote, and list every sentence the app gets wrong for its owning phase. No visible app is driven by a worker in place of the owner.
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement

A stranger meets the free build through a browser-quarantined DMG, a blocked first open and an Open Anyway rescue before the app can explain itself. The existing walkthrough assumed a notarized DMG that opens silently. Stage A must prove the rougher path honestly: rescue, drag or install offer, relaunch from Applications, permissions asked in context, a first model over the network, and plain words when the network or the install is declined.

### Purpose

Prove the stranger's first ten minutes with the free DMG on a clean venue and quote every sentence the public page in phase 008 is allowed to copy.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: planning only, so no runtime behaviour was timed. The facts below are reads, quoted wherever this packet states a number about today.

Read-only reads on 2026-12-30 at `89b71205e` (code) and on the pinned Sparkle 2.9.5 sources (`79bc9e8` in `app/native/Package.resolved`); nothing built, signed, installed or launched for this packet. The installed app is bundle `com.skilled.transcriber`, version `0.1.1.0`, one `arm64` slice, 556 MB, signed by an `Apple Development` certificate, signature flags `0x0` with no hardened runtime, `SUFeedURL` empty, `SUPublicEDKey` present. `scripts/app.sh:246` defaults local builds to the first Apple Development identity and `:267` to :272 builds them `TRANSCRIBER_SKIP_SIGN=1` with that identity and an empty feed. `app/scripts/build_native_app.sh:29` to :30 defaults the feed to this fork's GitHub Releases appcast and carries the public EdDSA key; `:36` to :39 resolves a Developer ID identity for a scripted team; the `SKIP_SIGN` branch (`:617` to :676) signs ad hoc by default, or with any `TRANSCRIBER_SIGN_IDENTITY`, with no hardened runtime, and its own comment (`:624` to :628) says ad-hoc signatures have no stable designated requirement so privacy grants must be re-approved after each rebuild, while a self-signed certificate keeps grants across rebuilds. `app/scripts/create_dmg.sh:185` to :189 requires a Developer ID identity and signs the DMG with runtime and timestamp; `app/scripts/verify_update_flow.sh:378` to :383 hard-requires the runtime flag. Pinned Sparkle 2.9.5: `SUUpdateValidator.m` accepts a bundle update when the EdDSA check against the old public key passes OR the new bundle satisfies the old designated requirement, and its basic policy refuses removal of an EdDSA key or of code signing, with the message that ad hoc signing can be used at minimum; `SUCodeSigningVerifier.m` returns no-requirement success for XPC connections when the host has no team identifier, and its tests note that ad-hoc matching does not succeed; `SUPlainInstaller.m:48` releases the new bundle from quarantine and runs a Gatekeeper scan on macOS 14.4 and later; `SPUBasicUpdateDriver.m:71` aborts updates on a read-only volume, naming translocation. `credential-vault.swift:121` to :143 trusts only the app and CLI paths by `SecTrustedApplicationCreateFromPath`, and background reads fail without a prompt (`:96` to :100). `post-install-checker.swift:74` to :93 offers the Applications copy only for a `/Volumes/` read-only mount. Whether a self-signed signature passes Sparkle's valid-alone check, and the exact first-open words on the current macOS, are UNKNOWN until phases 002 and 003 rehearse them; each phase names that rehearsal. 
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope

- Install the phase 002 DMG to Applications through the app's own offer where it fires, or the documented drag where it does not, and prove the relaunched app is the Applications copy by its bundle path.
- Execute the Open Anyway rescue from a genuinely downloaded copy and quote the blocked dialog, the System Settings location, authentication and confirmation.
- Record each permission with the sentence the app shows, the macOS prompt, the Deny consequence and how to grant it later in System Settings, for microphone, screen recording, accessibility and input monitoring.
- Download a first model through the Models flow and record a short test meeting where the venue honestly has a microphone; record the venue limit where it does not.
- Record the offline case: the model step fails with a plain message naming the retry, leaves no half-downloaded model marked usable, and succeeds on the next online attempt.
- Record the declined-install path: what the app says, what a DMG-resident or translocated copy costs at update time, and the exact correction phase 005 owes.

### Out of Scope

No production update feed yet (phase 004) and no full corruption or wrong-signature matrix (phase 007). No real library, meeting content or host permission database is used.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `specs/system/010-app-fork-improvements/157-download-and-updates/spec.md` | Modify (parent) | Open questions and phase map mirror the settled answers |
| `003-first-launch-clean-machine/walkthrough.md` | Create | Quoted first-launch record: rescue, install, permissions, model, offline, declined paths |

**Shared parts changed:** None. Wrong sentences are listed for their owning phases (004 to 006), never edited to match here.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | The clean walkthrough installs the app to Applications through the app's own offer or the documented drag, and the relaunched app is proved to be the Applications copy by its bundle path. |
| REQ-002 | The Open Anyway rescue is executed from a downloaded copy and every dialog sentence is quoted with the macOS version and venue named. |
| REQ-003 | Each permission is recorded with the sentence the app shows, the macOS prompt, the Deny consequence and the later System Settings path, including microphone, screen recording, accessibility and input monitoring. |
| REQ-004 | A first model downloads through the Models flow and a short test meeting records and transcribes on a venue that honestly has a microphone, or the record names the venue limit and the host-account row that carries the speech step. |
| REQ-005 | With the network off, the model step fails with a plain message naming the retry, leaves no half-downloaded model marked usable, and succeeds on the next online attempt. |
| REQ-006 | The declined-install path records what the app says and what must change in phase 005 so a DMG-resident or translocated copy is never silently stranded without updates. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-007 | First launch never blocks onboarding on an update check: this phase's build carries no production feed yet, and the record states that phase 005 proves the fed build stays calm. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. Every sentence phase 008 may print about first launch traces to a quoted row of `walkthrough.md`.
SC-002. A reader knows exactly which steps a VM guest proved and which steps needed the host account.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | The install offer does not fire from a translocated launch because `post-install-checker.swift` only detects `/Volumes/` mounts | Medium | The walkthrough records the drag path as the taught route and hands phase 005 the detection fix with its line evidence. |
| Risk | The VM guest has no microphone, so a meeting cannot honestly be recorded there | Medium | The speech row runs on the host second account; the VM row records the prompt and denial behaviour only, labelled as such. |
| Risk | The blocked-open words differ by macOS version | Medium | The version and venue are named on every quote; phase 007 re-quotes on the newest venue available. |

Owner: the clean venue and the hands-on steps. Worker: record forms and quoting. Risk: medium, because a misquoted rescue sentence becomes a wrong public page. See the [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS
<!-- /ANCHOR:nfr -->

### Performance

No behaviour changes. First-launch timings are observed in passing and quoted only as observed.

### Security

Invented meetings and a throwaway account or guest only; no real library, credential or host permission state is touched.

### Reliability

Keep the [shared gates](../spec.md#shared-gates).

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty case: the person declines every permission. The app still opens, explains what each feature loses, and shows the later grant path; the record quotes those sentences.
- Maximum case: the network dies mid-model-download. No partial model is marked usable and the retry resumes or restarts cleanly, as observed.
- Failure path: the app is launched from the DMG mount and left there. The record quotes Sparkle's future refusal so phase 005's words can match it.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

Owner: hands on the clean venue. Worker: half a day of recording. Risk: medium, because these quotes become the public page.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- UNKNOWN until the walkthrough: whether the install offer fires from a translocated launch, and the exact blocked-open words on the venue's macOS. Settled here and re-proved in phase 007.
- UNKNOWN until the venue exists: whether the VM guest enumerates any microphone or screen-capture source. Settled by the device check in `walkthrough.md`, never assumed.
<!-- /ANCHOR:questions -->
