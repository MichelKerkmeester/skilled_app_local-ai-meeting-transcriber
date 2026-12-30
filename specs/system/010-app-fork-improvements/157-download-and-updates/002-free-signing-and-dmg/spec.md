---
title: "Feature Specification: Free signing and the DMG"
description: "Build and DMG the app with the free self-signed identity, no hardened runtime, and rehearse the first open and the Sparkle update"
trigger_phrases:
  - "download and updates free signing and dmg spec"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Free signing and the DMG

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
| **Phase** | 2 of 10 |
| **Predecessor** | 001-decisions-and-free-signature
| **Successor** | 003-first-launch-clean-machine
| **Handoff Criteria** | A free-signed DMG exists whose signature identity is proved stable across two builds, whose first-open rescue on the current macOS is quoted, whose translocation behaviour is recorded, and which a preprod Sparkle update replaces without a second rescue; or the recorded ad-hoc fallback is taken openly. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** Phase 001's signed decisions, above all the signature recommendation and its fallback. See the [wait map](../spec.md#phase-documentation-map) and the [shared gates](../spec.md#shared-gates).

**Owner in person:** Create the self-signed code-signing certificate in person (neutral role name, code-signing type, ten-year validity) and keep its private key in the login keychain with an encrypted backup whose location is named but never opened by a worker; approve test-account and VM rehearsals. No Apple account, payment or notary profile is involved.

**Worker:** Add a free signing mode to the build and DMG scripts, run the two-build designated-requirement readback, build the DMG, and record the first-open, translocation and A-to-A update rehearsals verbatim. Never print the certificate subject beyond the neutral name the owner chose, and never handle key material.
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement

Stage A has no Developer ID certificate and no notarization, so macOS will block the first open of a downloaded copy and will translocate it or run it from the DMG mount. The current scripts only know two shapes: Developer ID with hardened runtime and timestamp, or the local-dev branch that signs ad hoc (or with a named identity) with no runtime. A public free build needs the second shape made coherent and deliberate: one stable identity on the app, every nested helper, framework, library, the CLI and the DMG, no hardened runtime, and honest rehearsals of what strangers will see.

### Purpose

Prove the free identity end to end before anyone promises it: the designated requirement is the same on two successive builds, permissions and keychain items survive a Sparkle update, Sparkle accepts the update, and the first-open rescue a stranger must perform is written down from observation on the current macOS.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: planning only, so no runtime behaviour was timed. The facts below are reads, quoted wherever this packet states a number about today.

Read-only reads on 2026-12-30 at `89b71205e` (code) and on the pinned Sparkle 2.9.5 sources (`79bc9e8` in `app/native/Package.resolved`); nothing built, signed, installed or launched for this packet. The installed app is bundle `com.skilled.transcriber`, version `0.1.1.0`, one `arm64` slice, 556 MB, signed by an `Apple Development` certificate, signature flags `0x0` with no hardened runtime, `SUFeedURL` empty, `SUPublicEDKey` present. `scripts/app.sh:246` defaults local builds to the first Apple Development identity and `:267` to :272 builds them `TRANSCRIBER_SKIP_SIGN=1` with that identity and an empty feed. `app/scripts/build_native_app.sh:29` to :30 defaults the feed to this fork's GitHub Releases appcast and carries the public EdDSA key; `:36` to :39 resolves a Developer ID identity for a scripted team; the `SKIP_SIGN` branch (`:617` to :676) signs ad hoc by default, or with any `TRANSCRIBER_SIGN_IDENTITY`, with no hardened runtime, and its own comment (`:624` to :628) says ad-hoc signatures have no stable designated requirement so privacy grants must be re-approved after each rebuild, while a self-signed certificate keeps grants across rebuilds. `app/scripts/create_dmg.sh:185` to :189 requires a Developer ID identity and signs the DMG with runtime and timestamp; `app/scripts/verify_update_flow.sh:378` to :383 hard-requires the runtime flag. Pinned Sparkle 2.9.5: `SUUpdateValidator.m` accepts a bundle update when the EdDSA check against the old public key passes OR the new bundle satisfies the old designated requirement, and its basic policy refuses removal of an EdDSA key or of code signing, with the message that ad hoc signing can be used at minimum; `SUCodeSigningVerifier.m` returns no-requirement success for XPC connections when the host has no team identifier, and its tests note that ad-hoc matching does not succeed; `SUPlainInstaller.m:48` releases the new bundle from quarantine and runs a Gatekeeper scan on macOS 14.4 and later; `SPUBasicUpdateDriver.m:71` aborts updates on a read-only volume, naming translocation. `credential-vault.swift:121` to :143 trusts only the app and CLI paths by `SecTrustedApplicationCreateFromPath`, and background reads fail without a prompt (`:96` to :100). `post-install-checker.swift:74` to :93 offers the Applications copy only for a `/Volumes/` read-only mount. Whether a self-signed signature passes Sparkle's valid-alone check, and the exact first-open words on the current macOS, are UNKNOWN until phases 002 and 003 rehearse them; each phase names that rehearsal. 
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope

- Create the owner-kept self-signed code-signing certificate (owner, in person) and a free signing mode in `app/scripts/build_native_app.sh` and `app/scripts/create_dmg.sh`: the chosen identity signs app, nested binaries, frameworks, libraries, `transcriber-cli` and the DMG; no Developer ID team lookup; no `--options runtime`; no timestamp (the ten-year certificate is the duration control); `codesign --verify --deep --strict` passes.
- Rehearse identity stability: build the same version twice differing only where a version differs, read `codesign -dvvv` requirements from both, and record whether the designated requirement is identical; then a Sparkle preprod update from the first build to the second on a test account, recording permission survival (microphone, screen recording, accessibility, input monitoring), keychain readability without a prompt, and whether any Gatekeeper or Open Anyway step repeats.
- Rehearse the first open of the downloaded DMG's app on the current macOS step by step: download marks quarantine, the blocked dialog's exact words, where Open Anyway appears, the authentication and confirmation steps, and the launch that follows; quote every sentence with the macOS version named.
- Rehearse translocation: launching from the DMG mount and launching a quarantined copy from Downloads, recording the bundle path the app sees, the Sparkle refusal wording from the pinned driver, and the exact gap in `post-install-checker.swift` (only `/Volumes/` is offered a move today) for phase 005 to close.
- Produce the free DMG with the existing Finder layout and artwork, measured sizes and a window screenshot, and keep the DMG-versus-package comparison in `format-choice.md`.

### Out of Scope

No notarization, no Developer ID, no hardened runtime, no production feed and no publication; the production release command is phase 006. The in-app move offer for translocated copies is built in phase 005, not here; this phase records the gap with evidence.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `specs/system/010-app-fork-improvements/157-download-and-updates/spec.md` | Modify (parent) | Open questions and phase map mirror the settled answers |
| `app/scripts/build_native_app.sh` | Modify | Free signing mode: chosen identity, no team lookup, no runtime, no timestamp |
| `app/scripts/create_dmg.sh` | Modify | Free mode DMG signing with the same identity and no runtime DMG flag |
| `002-free-signing-and-dmg/format-choice.md` | Modify | DMG against package, reaffirmed for the free build |
| `002-free-signing-and-dmg/rehearsal.md` | Create | Two-build requirement readback, first-open words, translocation paths, A-to-A update record |

**Shared parts changed:** None. If a rehearsal proves a shared defect, phase 005 owns the repair.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | The free-signed bundle carries one chosen identity on the app, Sparkle helpers, frameworks, bundled libraries and `transcriber-cli`; `codesign --verify --deep --strict` passes; no hardened-runtime flag and no timestamp are present; the approved entitlements are unchanged and `verify_local_only_entitlements.sh` passes. |
| REQ-002 | The designated requirement read back from `codesign -dvvv` is byte-identical on two successive free builds differing only in version, or the phase records the ad-hoc fallback from phase 001 with its re-asked-permission consequence stated. |
| REQ-003 | A Sparkle preprod update from the first free build to the second is accepted and installed, and the record states for microphone, screen recording, accessibility and input monitoring whether each grant survived without a new prompt, and for a vault credential whether it stayed readable without a keychain prompt. |
| REQ-004 | The first open of a downloaded free build on the named current macOS is recorded step by step with the blocked dialog, the Open Anyway location, authentication and confirmation quoted verbatim; no step is paraphrased from memory. |
| REQ-005 | Launching from the DMG mount and from a quarantined Downloads copy are both recorded: the bundle path seen, Sparkle's read-only or translocated refusal wording, and the `post-install-checker.swift` detection gap with its file and line for phase 005. |
| REQ-006 | The DMG is built from the free-signed app with the existing background, icon positions and Applications link, with measured app and DMG sizes and a DMG window screenshot recorded. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-007 | The format choice is recorded in `format-choice.md` with the DMG-versus-package comparison and one reason that decides it for Stage A. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. A reader can say which identity the free DMG carries, prove its designated requirement is stable, and quote what a stranger must do to open it the first time.
SC-002. The A-to-A update record states plainly whether permissions and keychain items survived and whether any Gatekeeper step repeated.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | Sparkle's valid-alone check rejects a self-signed update even though its EdDSA check passes, because `SUUpdateValidator` rejects a code-signed update whose signature is not validly signed on its own when the designated requirement also fails | High | The two-build preprod rehearsal settles it before any public promise; the recorded fallback is ad hoc signing (pinned Sparkle tests prove an ad-hoc signature is valid on its own and EdDSA acceptance carries the update), with re-asked permissions stated on the page. |
| Risk | The self-signed designated requirement turns out to key on content rather than the certificate | High | The two-build readback settles it; if it keys on content, Stage A takes the ad-hoc fallback openly instead of discovering it after publication. |
| Risk | Hardened runtime is switched on by a script default and library validation blocks the bundled MLX or LocalVQE libraries | Medium | Free mode carries no runtime flag anywhere; the readback records flags `0x0`-style absence of runtime so phase 006's verifier matches. |
| Dependency | The owner's new certificate and a current macOS for the first-open words | Medium | The owner creates the certificate in person; the VM or second account rehearsal in phase 007 supplies the current-macOS words, each UNKNOWN until then with its settling check named. |

Owner: certificate creation in person. Worker: script modes and rehearsals. Risk: high, because this phase is where the signature recommendation is proved or replaced. See the [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS
<!-- /ANCHOR:nfr -->

### Performance

No runtime behaviour changes; build flags only. The rehearsal builds are measured for size, not speed.

### Security

The certificate's private key never leaves the owner's keychain and backup; no subject beyond the owner's chosen neutral name, no key material and no password enter any tracked file. The DMG signature proves continuity of one identity, nothing more, and the page must not claim Apple verified it.

### Reliability

Keep the [shared gates](../spec.md#shared-gates).

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty case: the owner declines to create a certificate. Stage A falls back to ad hoc signing under the phase 001 decision, and every update re-asks permissions; the page in phase 008 says so.
- Maximum case: the first-open rescue differs between the DMG-mount launch and the Applications launch. Both sequences are recorded separately; the page teaches the Applications sequence.
- Failure path: a Sparkle update is refused. The refusal sentence is quoted, the previous build keeps running, and the fallback decision is taken before phases 004 to 006 proceed.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

Owner: certificate creation and rehearsal approvals in person. Worker: two script modes and three rehearsals. Risk: high, because the whole free stage stands or falls on the two-build evidence here.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- UNKNOWN until the rehearsal: does the self-signed designated requirement stay identical across builds, and does Sparkle's valid-alone check accept it? Settled by the two-build readback and the preprod A-to-A update in `rehearsal.md`.
- UNKNOWN until the rehearsal: the exact blocked-dialog and Open Anyway words on the current macOS. Settled by the first-open rehearsal on the named version; the Terminal quarantine-removal command is recorded only as an observed fallback, never as the taught path.
- UNKNOWN until the rehearsal: whether a Sparkle-installed update ever shows a Gatekeeper step again. Pinned Sparkle releases quarantine in `SUPlainInstaller` and pre-scans with `gktool`, so none is expected; the A-to-A record settles it.
- Owner decision if the rehearsal fails: accept the ad-hoc fallback with re-asked permissions after every update, or accept the Apple Development certificate with its holder name or mail address visible to every downloader? Recommendation: ad hoc.
<!-- /ANCHOR:questions -->
