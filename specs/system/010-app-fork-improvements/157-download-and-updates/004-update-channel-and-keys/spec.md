---
title: "Feature Specification: Update channel and keys"
description: "The EdDSA key that serves both stages, the signed appcast, preprod and production feeds, and the bad-release withdrawal rehearsal"
trigger_phrases:
  - "download and updates update channel and keys spec"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Update channel and keys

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
| **Phase** | 4 of 10 |
| **Predecessor** | 003-first-launch-clean-machine
| **Successor** | 005-updates-in-the-app
| **Handoff Criteria** | A preprod build updates through the served free-signed feed with the EdDSA signature verified, the production feed address and committed copy agree byte for byte, full-only deltas are decided, and a withdrawn bad release is rehearsed. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** Phase 001's key decision and phase 002's free-signed test builds. The production feed is published only by phase 006's release command. See the [wait map](../spec.md#phase-documentation-map) and the [shared gates](../spec.md#shared-gates).

**Owner in person:** Confirm or generate the EdDSA key pair in person (or confirm the present pair), choose where the private key's backup lives, and approve the GitHub release assets that carry the feeds. Key material never passes through a worker, a chat or a tracked file.

**Worker:** Wire the preprod and production feeds for free-signed builds, verify signatures with the phase 006 verifier in free mode, and rehearse withdrawal on preprod. The same key pair and feed shape serve Stage B unchanged.
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement

Automatic updates are only as trustworthy as their signing key and feed. Sparkle 2.9.5 accepts an update through the EdDSA check against the old bundle's public key, refuses removal of that key, and the scripts strip delta enclosures because the verifier refuses them. Stage A must fix one EdDSA pair for both stages now, because keeping it unchanged is what lets phase 010 change the Apple signature later without a reinstall.

### Purpose

Fix the update key home and backup, prove a free-signed preprod update through the served feed, publish nothing yet on production, and rehearse taking a bad release back.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: planning only, so no runtime behaviour was timed. The facts below are reads, quoted wherever this packet states a number about today.

Read-only reads on 2026-12-30 at `89b71205e` (code) and on the pinned Sparkle 2.9.5 sources (`79bc9e8` in `app/native/Package.resolved`); nothing built, signed, installed or launched for this packet. The installed app is bundle `com.skilled.transcriber`, version `0.1.1.0`, one `arm64` slice, 556 MB, signed by an `Apple Development` certificate, signature flags `0x0` with no hardened runtime, `SUFeedURL` empty, `SUPublicEDKey` present. `scripts/app.sh:246` defaults local builds to the first Apple Development identity and `:267` to :272 builds them `TRANSCRIBER_SKIP_SIGN=1` with that identity and an empty feed. `app/scripts/build_native_app.sh:29` to :30 defaults the feed to this fork's GitHub Releases appcast and carries the public EdDSA key; `:36` to :39 resolves a Developer ID identity for a scripted team; the `SKIP_SIGN` branch (`:617` to :676) signs ad hoc by default, or with any `TRANSCRIBER_SIGN_IDENTITY`, with no hardened runtime, and its own comment (`:624` to :628) says ad-hoc signatures have no stable designated requirement so privacy grants must be re-approved after each rebuild, while a self-signed certificate keeps grants across rebuilds. `app/scripts/create_dmg.sh:185` to :189 requires a Developer ID identity and signs the DMG with runtime and timestamp; `app/scripts/verify_update_flow.sh:378` to :383 hard-requires the runtime flag. Pinned Sparkle 2.9.5: `SUUpdateValidator.m` accepts a bundle update when the EdDSA check against the old public key passes OR the new bundle satisfies the old designated requirement, and its basic policy refuses removal of an EdDSA key or of code signing, with the message that ad hoc signing can be used at minimum; `SUCodeSigningVerifier.m` returns no-requirement success for XPC connections when the host has no team identifier, and its tests note that ad-hoc matching does not succeed; `SUPlainInstaller.m:48` releases the new bundle from quarantine and runs a Gatekeeper scan on macOS 14.4 and later; `SPUBasicUpdateDriver.m:71` aborts updates on a read-only volume, naming translocation. `credential-vault.swift:121` to :143 trusts only the app and CLI paths by `SecTrustedApplicationCreateFromPath`, and background reads fail without a prompt (`:96` to :100). `post-install-checker.swift:74` to :93 offers the Applications copy only for a `/Volumes/` read-only mount. Whether a self-signed signature passes Sparkle's valid-alone check, and the exact first-open words on the current macOS, are UNKNOWN until phases 002 and 003 rehearse them; each phase names that rehearsal. 
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope

- Record the key decision: confirm-or-generate in person, home, backup location (no contents), who may sign, loss consequence, and the both-stages rule that the public key in the bundle never changes between Stage A and Stage B.
- Serve a preprod feed for free-signed builds and update a preprod build to a newer preprod build through it, with EdDSA verification against the bundle's `SUPublicEDKey` before install.
- Fix the production feed address both stages use and prove the committed `app/docs/appcast.xml` copy is byte-identical to the served asset at publication time (phase 006 performs the act).
- Decide delta hosting in writing: full updates only until the merge helper and verifier change together.
- Rehearse bad-release withdrawal on preprod: a withdrawn version is offered to no client and the previous version keeps working.
- Carry release notes in the appcast item so the update dialog and the release page say the same thing.

### Out of Scope

No key rotation between stages, no delta hosting, no production publication (phase 006), and no in-app behaviour beyond what the preprod channel proves (phase 005).

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `specs/system/010-app-fork-improvements/157-download-and-updates/spec.md` | Modify (parent) | Open questions and phase map mirror the settled answers |
| `app/docs/appcast.xml` | Modify | Committed feed copy, byte-identical to the served asset at publication |
| `app/scripts/merge_appcast_item.py` | Modify | Only if the delta decision changes; otherwise unchanged and cited |
| `004-update-channel-and-keys/channel-record.md` | Create | Key home and backup location, feed addresses, verification and withdrawal record |

**Shared parts changed:** None.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | The key decision is recorded with the pair's home, the backup's location (no contents), who may sign, the loss consequence for installs pinning the public key, and the rule that the same public key ships in Stage A and Stage B; a new pair's fresh public key is the only key material in any tracked file. |
| REQ-002 | A free-signed preprod build updates to a newer preprod build through the served feed, with the EdDSA signature verified against the bundle's `SUPublicEDKey` before the test install. |
| REQ-003 | The production feed address is the `releases/latest/download/appcast.xml` the scripts already default to for both stages, and the committed `app/docs/appcast.xml` copy is byte-identical to the asset served on the release, proved by the gate's read-back at publication. |
| REQ-004 | Delta hosting is decided in writing: full updates only until the merge helper and verifier change together, and `generate_appcast` output is never published with unhosted delta enclosures. |
| REQ-005 | A bad release withdrawal is rehearsed on the preprod channel: after withdrawal, a client on the previous version is offered no broken update and keeps working. |
| REQ-006 | Release notes ride inside the appcast item via `update_appcast_release_notes.py`, so the update dialog and the release page say the same thing in plain words. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-007 | The channel record names each UNKNOWN it carries with its settling check and owner, so no later phase inherits a silent assumption. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. The preprod update record shows signature verification before install and the updated version running afterwards.
SC-002. The withdrawal record shows a client on the previous version offered nothing broken.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | Generating a new key pair when the present pair exists would strand the tracked public key's installs | High | Phase 001's owner check decides keep-or-generate before any generation; today's empty-feed installs need one manual reinstall either way, stated in phase 008. |
| Risk | A successor rotates the EdDSA key casually in Stage B and breaks the cheap identity move | High | The both-stages rule is recorded here and quoted as a requirement in phase 010; rotation is only through Sparkle's code-signing fallback path with its own rehearsal. |
| Risk | Delta enclosures reach the feed unhosted and clients reject or mishandle them | Medium | Full-only is the written decision and the verifier already refuses deltas; the merge helper stays the single feed writer. |

Owner: key confirmation in person. Worker: feed wiring and rehearsals. Risk: high, because this key is the trust root for every update in both stages. See the [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS
<!-- /ANCHOR:nfr -->

### Performance

Full updates only: download size is the DMG size already measured in phase 002; no delta saving is claimed.

### Security

The private key stays in the owner's keychain and named backup only. Tracked files hold at most the fresh public key by script default, never key material.

### Reliability

Keep the [shared gates](../spec.md#shared-gates).

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty case: the present key is absent and a new pair is generated. The record states the one manual reinstall today's installs need.
- Maximum case: the served feed and the committed copy diverge. Publication stops at the read-back until they match byte for byte.
- Failure path: a withdrawn preprod version is still offered from a cached appcast. The record quotes the client's behaviour and names the cache window honestly.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

Owner: key act in person. Worker: feed wiring and two rehearsals. Risk: high, because the key decision binds both stages.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- UNKNOWN until phase 001's check: whether the matching private key is on this Mac. Settled there, executed here.
- Owner decision if a new pair is generated: where the backup lives and who may sign. Recommendation: encrypted offline backup held by the owner, signing only through the release command on this Mac.
<!-- /ANCHOR:questions -->
