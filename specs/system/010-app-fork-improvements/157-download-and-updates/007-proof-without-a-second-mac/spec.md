---
title: "Feature Specification: Proof without a second Mac"
description: "A macOS VM guest as the clean machine where it is honest, host second account where it is not, and the full free-install and update matrix"
trigger_phrases:
  - "download and updates proof without a second mac spec"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Proof without a second Mac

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
| **Phase** | 7 of 10 |
| **Predecessor** | 006-release-command-and-ci
| **Successor** | 008-public-page-and-install
| **Handoff Criteria** | Every matrix case runs on a named venue that can honestly carry it, with quoted words, and every case a VM cannot carry is labelled with the host row or the open UNKNOWN that owns it. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** Phase 006's rehearsed command and a published preprod (or first production) artifact set. Owned by the judgement recorded in this phase: a macOS VM guest on this Mac serves as the clean machine for Gatekeeper, install, Sparkle and prompt behaviour, and never for microphone or system-audio capture. See the [wait map](../spec.md#phase-documentation-map) and the [shared gates](../spec.md#shared-gates).

**Owner in person:** Provide and operate the venues: the VM guest (fresh, no developer tools), a host second account for microphone and speech steps, permission prompts, and a live meeting for the recording-guard case. The owner alone speaks test meetings.

**Worker:** Run the matrix against the published artifacts, quote observed words per venue, and send every defect back to its owning phase. A VM result is never presented as a hardware result.
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement

There is no second Mac. A macOS virtual machine guest on this Apple-silicon Mac is a real macOS with its own quarantine, Gatekeeper, TCC database and Sparkle path, which makes it honest evidence for the blocked first open, Open Anyway, drag and translocation, permission prompts and grant persistence, feed and signature refusal, offline and no-disk behaviour. It is not honest evidence for a physical microphone, system-audio capture, speech quality or performance, and some guest capabilities (audio input devices, screen-capture content, which older macOS versions Apple serves as restore images) are UNKNOWN until enumerated.

### Purpose

Prove the free install and update path on the venues that exist, name exactly what each venue proves, and leave an honest short list of what still needs real hardware or stays UNKNOWN.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: planning only, so no runtime behaviour was timed. The facts below are reads, quoted wherever this packet states a number about today.

Read-only reads on 2026-12-30 at `89b71205e` (code) and on the pinned Sparkle 2.9.5 sources (`79bc9e8` in `app/native/Package.resolved`); nothing built, signed, installed or launched for this packet. The installed app is bundle `com.skilled.transcriber`, version `0.1.1.0`, one `arm64` slice, 556 MB, signed by an `Apple Development` certificate, signature flags `0x0` with no hardened runtime, `SUFeedURL` empty, `SUPublicEDKey` present. `scripts/app.sh:246` defaults local builds to the first Apple Development identity and `:267` to :272 builds them `TRANSCRIBER_SKIP_SIGN=1` with that identity and an empty feed. `app/scripts/build_native_app.sh:29` to :30 defaults the feed to this fork's GitHub Releases appcast and carries the public EdDSA key; `:36` to :39 resolves a Developer ID identity for a scripted team; the `SKIP_SIGN` branch (`:617` to :676) signs ad hoc by default, or with any `TRANSCRIBER_SIGN_IDENTITY`, with no hardened runtime, and its own comment (`:624` to :628) says ad-hoc signatures have no stable designated requirement so privacy grants must be re-approved after each rebuild, while a self-signed certificate keeps grants across rebuilds. `app/scripts/create_dmg.sh:185` to :189 requires a Developer ID identity and signs the DMG with runtime and timestamp; `app/scripts/verify_update_flow.sh:378` to :383 hard-requires the runtime flag. Pinned Sparkle 2.9.5: `SUUpdateValidator.m` accepts a bundle update when the EdDSA check against the old public key passes OR the new bundle satisfies the old designated requirement, and its basic policy refuses removal of an EdDSA key or of code signing, with the message that ad hoc signing can be used at minimum; `SUCodeSigningVerifier.m` returns no-requirement success for XPC connections when the host has no team identifier, and its tests note that ad-hoc matching does not succeed; `SUPlainInstaller.m:48` releases the new bundle from quarantine and runs a Gatekeeper scan on macOS 14.4 and later; `SPUBasicUpdateDriver.m:71` aborts updates on a read-only volume, naming translocation. `credential-vault.swift:121` to :143 trusts only the app and CLI paths by `SecTrustedApplicationCreateFromPath`, and background reads fail without a prompt (`:96` to :100). `post-install-checker.swift:74` to :93 offers the Applications copy only for a `/Volumes/` read-only mount. Whether a self-signed signature passes Sparkle's valid-alone check, and the exact first-open words on the current macOS, are UNKNOWN until phases 002 and 003 rehearse them; each phase names that rehearsal. 
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope

- The venue judgement table applied per case: fresh VM guest, host second account, or owner hardware, with the reason each case belongs there.
- Clean install from the hosted DMG including the Open Anyway rescue, quoted, on the named guest macOS version.
- Update from the previous free build through the served feed, with library read-back before and after, and the explicit record of whether any Gatekeeper step repeated.
- Corrupted DMG and wrong-signature feed refusals with the previous version still running and its library intact, quoted.
- No-disk-space behaviour ending intact and succeeding after space is freed, or recorded as a defect for its owning phase.
- Older-macOS availability: which guest versions can be restored is UNKNOWN until enumerated; the version actually tested is named and any gap is an open decision for phase 008's requirements line.
- Microphone, system-audio and speech rows on the host second account; screen-capture content in the guest attempted and recorded as observed, never assumed.

### Out of Scope

No claim of hardware proof from a guest, no performance judgement, and no second physical Mac is required for Stage A to publish. Defects are fixed in their owning phases and re-proved here.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `specs/system/010-app-fork-improvements/157-download-and-updates/spec.md` | Modify (parent) | Open questions and phase map mirror the settled answers |
| `007-proof-without-a-second-mac/matrix.md` | Create | Case matrix: venue per case, quoted words, read-backs, and the UNKNOWN list with settling checks |

**Shared parts changed:** None. Defects are fixed in their owning phases, never by editing expectations here first.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | Every matrix case runs on a named venue without developer tools in its path, or records why that venue is unavailable as an UNKNOWN with its settling check, and its row quotes the observed words, not a paraphrase. |
| REQ-002 | The venue judgement is applied per case: the VM guest carries Gatekeeper rescue, install, translocation, Sparkle update, permission prompts and grant persistence, corruption, wrong-signature and no-disk cases; microphone, system-audio and speech rows run on the host second account and are never claimed from the guest. |
| REQ-003 | The update case read-backs the library (meeting count, a setting, a downloaded model) before and after, states whether any Open Anyway or Gatekeeper step repeated after the Sparkle update, and matches phase 005's backup-and-migrate record. |
| REQ-004 | The corrupted DMG and the wrong-signature feed are both refused with the previous version still running and its library intact, and the refusal sentences are quoted. |
| REQ-005 | The no-disk-space case ends with the app and library intact and the same step succeeding after space is freed, or the block is recorded as a defect for its owning phase. |
| REQ-006 | Guest capabilities are enumerated, not assumed: microphone and audio-input devices, screen-capture content, and restorable older macOS versions are each recorded observed or UNKNOWN with the settling check, and phase 008's requirements line carries any gap. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-007 | The translocated-launch row quotes the app's offer and Sparkle's refusal from the guest, proving phase 005's detection fix on the path that motivated it. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. A reader can tell, per case, which venue proved it and what that venue cannot prove.
SC-002. The public page in phase 008 may copy only sentences with an honest venue row behind them.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | A guest permission grant is mistaken for host hardware proof | Medium | Every row names its venue and the judgement column states what the venue cannot carry; speech and system-audio rows exist only on the host account. |
| Risk | The guest cannot restore the oldest supported macOS, leaving the minimum-version claim unproved | Medium | The gap is recorded as an open decision with the tested version named; phase 008 prints the tested minimum honestly. |
| Risk | Screen capture in the guest shows a virtual display that flatters or breaks the feature unrepresentatively | Medium | Content is recorded as observed with the UNKNOWN stated for real displays; the permission prompt row remains honest either way. |

Owner: the venues and the live meeting. Worker: matrix execution and quoting. Risk: medium, because an overclaimed VM row becomes a false public promise. See the [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS
<!-- /ANCHOR:nfr -->

### Performance

No performance claim is made from a guest; timings, if quoted, name the venue.

### Security

Guests and the throwaway account hold invented meetings only; hosted artifacts are verified by hash before use in any venue.

### Reliability

Keep the [shared gates](../spec.md#shared-gates).

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty case: a case cannot run on any available venue. Its row records UNKNOWN with the exact settling check and owner, and phase 008 may not print it.
- Maximum case: the guest update succeeds but repeats a Gatekeeper step. The row quotes it and the defect returns to phase 002 or 005 before publication.
- Failure path: a refusal case breaks the previous version. The matrix stops, the library read-back proves the damage, and the owning phase fixes and re-proves.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

Owner: venues and live steps. Worker: matrix days. Risk: medium, because the output is a set of promises other people will rely on.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- UNKNOWN until enumerated in the guest: audio-input devices, real screen-capture content, and restorable older macOS versions. Each has its settling check in `matrix.md`; none is assumed in either direction.
- UNKNOWN until the update row runs: whether a Sparkle update on the guest repeats any Gatekeeper step. Pinned Sparkle releases quarantine and pre-scans, so none is expected; the row settles it.
<!-- /ANCHOR:questions -->
