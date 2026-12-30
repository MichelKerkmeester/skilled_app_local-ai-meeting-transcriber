---
title: "Feature Specification: The page for people"
description: "The public install page for the free build: download, Open Anyway rescue, checksum, uninstall that protects the library, and the one manual reinstall"
trigger_phrases:
  - "download and updates public page and install spec"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: The page for people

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
| **Phase** | 8 of 10 |
| **Predecessor** | 007-proof-without-a-second-mac
| **Successor** | 009-company-account
| **Handoff Criteria** | The page is published by the owner's hand with every behavioural sentence traced to a phase 007 row, the checksum command proved copy-paste true, and the free warnings stated plainly. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** Phase 007's matrix. Nothing publishes on a sentence the matrix did not observe on an honest venue. See the [wait map](../spec.md#phase-documentation-map) and the [shared gates](../spec.md#shared-gates).

**Owner in person:** Say the publish yes, approve the README and release-page texts, and create an own Homebrew tap repository in person only if that option is taken. The owner alone turns the draft release public.

**Worker:** Draft the page from proved sentences only, prove the checksum command against the hosted artifact, and keep the committed appcast copy matching the served feed.
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement

Strangers will meet Stage A through a warning: the app is not notarized, macOS blocks the first open, and the rescue lives in System Settings. A page that hides that, or teaches a Terminal command as the normal path, would strand people. Today's installs also cannot take the first release automatically because their feed is empty, and the page must say so without blaming the reader.

### Purpose

Publish the free download honestly: exact rescue steps from observation, checksum, uninstall that protects the library, the one manual reinstall for today's installs, and the promise that later versions arrive automatically.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: planning only, so no runtime behaviour was timed. The facts below are reads, quoted wherever this packet states a number about today.

Read-only reads on 2026-12-30 at `89b71205e` (code) and on the pinned Sparkle 2.9.5 sources (`79bc9e8` in `app/native/Package.resolved`); nothing built, signed, installed or launched for this packet. The installed app is bundle `com.skilled.transcriber`, version `0.1.1.0`, one `arm64` slice, 556 MB, signed by an `Apple Development` certificate, signature flags `0x0` with no hardened runtime, `SUFeedURL` empty, `SUPublicEDKey` present. `scripts/app.sh:246` defaults local builds to the first Apple Development identity and `:267` to :272 builds them `TRANSCRIBER_SKIP_SIGN=1` with that identity and an empty feed. `app/scripts/build_native_app.sh:29` to :30 defaults the feed to this fork's GitHub Releases appcast and carries the public EdDSA key; `:36` to :39 resolves a Developer ID identity for a scripted team; the `SKIP_SIGN` branch (`:617` to :676) signs ad hoc by default, or with any `TRANSCRIBER_SIGN_IDENTITY`, with no hardened runtime, and its own comment (`:624` to :628) says ad-hoc signatures have no stable designated requirement so privacy grants must be re-approved after each rebuild, while a self-signed certificate keeps grants across rebuilds. `app/scripts/create_dmg.sh:185` to :189 requires a Developer ID identity and signs the DMG with runtime and timestamp; `app/scripts/verify_update_flow.sh:378` to :383 hard-requires the runtime flag. Pinned Sparkle 2.9.5: `SUUpdateValidator.m` accepts a bundle update when the EdDSA check against the old public key passes OR the new bundle satisfies the old designated requirement, and its basic policy refuses removal of an EdDSA key or of code signing, with the message that ad hoc signing can be used at minimum; `SUCodeSigningVerifier.m` returns no-requirement success for XPC connections when the host has no team identifier, and its tests note that ad-hoc matching does not succeed; `SUPlainInstaller.m:48` releases the new bundle from quarantine and runs a Gatekeeper scan on macOS 14.4 and later; `SPUBasicUpdateDriver.m:71` aborts updates on a read-only volume, naming translocation. `credential-vault.swift:121` to :143 trusts only the app and CLI paths by `SecTrustedApplicationCreateFromPath`, and background reads fail without a prompt (`:96` to :100). `post-install-checker.swift:74` to :93 offers the Applications copy only for a `/Volumes/` read-only mount. Whether a self-signed signature passes Sparkle's valid-alone check, and the exact first-open words on the current macOS, are UNKNOWN until phases 002 and 003 rehearse them; each phase names that rehearsal. 
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope

- README download-first install: get the DMG, drag to Applications (or accept the in-app offer), the Open Anyway rescue in the observed steps, launch, and what later updates do by themselves.
- Release page with checksum command proved against the hosted artifact on a clean download.
- Uninstall wording that names app removal and the library folder separately and warns that meetings live in the folder, using paths phase 003 observed.
- The first-release manual-reinstall sentence for today's empty-feed installs, present until a fed install base exists.
- Blocked-app help limited to sentences phase 007 observed; the Terminal quarantine command appears only if the matrix observed Open Anyway absent on a named version, and never as the taught path.
- The Homebrew tap option recorded as later, with no Homebrew claim anywhere unless the tap exists.

### Out of Scope

No company developer name, no notarization claim and no removal of the rescue steps; those arrive only with phase 010's proof. No update promise beyond what phases 004 and 005 proved.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `specs/system/010-app-fork-improvements/157-download-and-updates/spec.md` | Modify (parent) | Open questions and phase map mirror the settled answers |
| `README.md` | Modify | Download-first install with the observed rescue steps |
| `008-public-page-and-install/page-record.md` | Create | Sentence-by-sentence trace from page claims to phase 007 rows, checksum proof |

**Shared parts changed:** None.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | Every behavioural sentence on the page (install offer, update promise, rescue steps, requirements) traces to a row of phase 007's matrix or `page-record.md`, or removes itself. |
| REQ-002 | The checksum command on the page is copy-paste true against the hosted artifact, proved by running it on a clean download. |
| REQ-003 | The rescue steps teach only the observed path: blocked dialog, System Settings Privacy and Security Open Anyway, authentication, confirmation, launch; any Terminal alternative is included only if phase 007 observed Open Anyway absent, and is labelled as an alternative, not the path. |
| REQ-004 | Uninstall names the app removal and the library folder separately, warns that meetings live in the folder, and matches the paths phase 003 observed. |
| REQ-005 | The first-release manual-reinstall sentence for today's empty-feed installs is present until a fed install base exists, worded plainly without blaming the reader. |
| REQ-006 | The publish act is the owner's: the release turns public by the owner's hand after reading the final texts, and the committed appcast copy matches the served feed. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-007 | If phase 001 took the tap, the cask file and install command are documented and the cask's URL and checksum match the hosted DMG; if not, no Homebrew claim appears anywhere. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. A stranger following only the page reaches a running app and a copy-paste-true checksum.
SC-002. Every page sentence traces to a proved row, and the free warnings are stated before the download button, not after it.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | The page teaches rescue steps from memory that differ on the reader's macOS | High | Only phase 007 quoted rows may be printed, with the tested macOS version named; differing versions are labelled as such. |
| Risk | The manual-reinstall sentence confuses today's installs with new downloaders | Medium | The sentence addresses existing installs separately and states that new downloads update automatically from the first version. |
| Risk | An uninstall reader deletes the library with the app | Medium | App and library folder are named separately with the warning before any deletion step. |

Owner: the publish yes and final texts. Worker: page draft and trace record. Risk: medium, because these words are the product for strangers. See the [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS
<!-- /ANCHOR:nfr -->

### Performance

No runtime behaviour changes; documentation only.

### Security

The page claims no Apple verification for the free build and shows the checksum as integrity evidence only, never as identity proof.

### Reliability

Keep the [shared gates](../spec.md#shared-gates).

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty case: a reader on an older macOS than the tested version. The page names the tested version and says steps may differ, instead of promising one sequence.
- Maximum case: the hosted artifact changes after the page proof. The checksum proof is rerun against the new artifact before republication.
- Failure path: the reader declines the install offer and runs from the DMG. The page's stranded-copy words match phase 005's sentences.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

Owner: publish yes in person. Worker: page drafting and tracing. Risk: medium, because wrong words strand real people.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- Owner decision: Homebrew own tap now, later or never? Recommendation: later; the official cask tracks upstream and cannot be this fork's.
- UNKNOWN until phase 007 closes: any sentence whose venue could not carry it. Settled by omission: unproved sentences do not publish.
<!-- /ANCHOR:questions -->
