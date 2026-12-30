---
title: "Feature Specification: Updates in the app"
description: "Automatic checks behind the person's switch, never install during a recording, plain status words, library backup on update, and help to leave a translocated copy"
trigger_phrases:
  - "download and updates updates in the app spec"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Updates in the app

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
| **Phase** | 5 of 10 |
| **Predecessor** | 004-update-channel-and-keys
| **Successor** | 006-release-command-and-ci
| **Handoff Criteria** | Every update state renders a plain sentence, no update installs or relaunches during recording or processing, the first launch after update backs up then migrates, and a copy outside Applications is told once how to move. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

**Waits for:** Phase 004's working preprod channel, so every behaviour here is testable without a production release. See the [wait map](../spec.md#phase-documentation-map) and the [shared gates](../spec.md#shared-gates).

**Owner in person:** Test the real behaviours only a person in a real meeting can judge: start a recording, trigger checks, and confirm nothing interrupts, restarts or loses the meeting. Approve the update copy in plain words.

**Worker:** Finish the Sparkle behaviour in the delegate and About card, extend the post-install detection to translocated and Downloads launches, and prove each state on preprod. Visible changes carry their design-system records in the same commit.
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement

The Sparkle interface is built but inert while the feed is empty, and it has no recording guard: nothing today stops an install, relaunch or quit from landing mid-meeting. A free build adds one more case the notified build never met face to face: a person who rescued the app from Downloads or the DMG mount is running a translocated or read-only copy, which pinned Sparkle refuses to update, and today's install offer only detects `/Volumes/` mounts.

### Purpose

Make automatic updates safe to leave on: the person's switch governs background checks, a meeting in progress always wins over an install, every state reads in plain words, the library is backed up before migration, and a stranded copy is helped into Applications once, never force-moved.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

N/A: planning only, so no runtime behaviour was timed. The facts below are reads, quoted wherever this packet states a number about today.

Read-only reads on 2026-12-30 at `89b71205e` (code) and on the pinned Sparkle 2.9.5 sources (`79bc9e8` in `app/native/Package.resolved`); nothing built, signed, installed or launched for this packet. The installed app is bundle `com.skilled.transcriber`, version `0.1.1.0`, one `arm64` slice, 556 MB, signed by an `Apple Development` certificate, signature flags `0x0` with no hardened runtime, `SUFeedURL` empty, `SUPublicEDKey` present. `scripts/app.sh:246` defaults local builds to the first Apple Development identity and `:267` to :272 builds them `TRANSCRIBER_SKIP_SIGN=1` with that identity and an empty feed. `app/scripts/build_native_app.sh:29` to :30 defaults the feed to this fork's GitHub Releases appcast and carries the public EdDSA key; `:36` to :39 resolves a Developer ID identity for a scripted team; the `SKIP_SIGN` branch (`:617` to :676) signs ad hoc by default, or with any `TRANSCRIBER_SIGN_IDENTITY`, with no hardened runtime, and its own comment (`:624` to :628) says ad-hoc signatures have no stable designated requirement so privacy grants must be re-approved after each rebuild, while a self-signed certificate keeps grants across rebuilds. `app/scripts/create_dmg.sh:185` to :189 requires a Developer ID identity and signs the DMG with runtime and timestamp; `app/scripts/verify_update_flow.sh:378` to :383 hard-requires the runtime flag. Pinned Sparkle 2.9.5: `SUUpdateValidator.m` accepts a bundle update when the EdDSA check against the old public key passes OR the new bundle satisfies the old designated requirement, and its basic policy refuses removal of an EdDSA key or of code signing, with the message that ad hoc signing can be used at minimum; `SUCodeSigningVerifier.m` returns no-requirement success for XPC connections when the host has no team identifier, and its tests note that ad-hoc matching does not succeed; `SUPlainInstaller.m:48` releases the new bundle from quarantine and runs a Gatekeeper scan on macOS 14.4 and later; `SPUBasicUpdateDriver.m:71` aborts updates on a read-only volume, naming translocation. `credential-vault.swift:121` to :143 trusts only the app and CLI paths by `SecTrustedApplicationCreateFromPath`, and background reads fail without a prompt (`:96` to :100). `post-install-checker.swift:74` to :93 offers the Applications copy only for a `/Volumes/` read-only mount. Whether a self-signed signature passes Sparkle's valid-alone check, and the exact first-open words on the current macOS, are UNKNOWN until phases 002 and 003 rehearse them; each phase names that rehearsal. 
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope

- Automatic checking behind the person's persisted switch (Sparkle's own preference keys from the 2.9.5 headers), with the About card saying plainly when checks are off.
- The recording and processing guard: no install, relaunch or quit while meeting work is live; a downloaded update waits as Ready with install-on-quit offered in plain words, including after a manual mid-meeting check.
- Every `SparkleUpdateStatus` state rendered as a plain sentence on the About card, matching what Sparkle's own dialog says.
- First-launch-after-update library safety: dated database backup before migration, migration, applied-version log, and a tested older-build compatibility verdict.
- The stranded-copy path: extend `post-install-checker.swift` detection from `/Volumes/` mounts to `/AppTranslocation/` and other read-only bundle paths, offer the Applications copy and relaunch the installed copy, never force-move, and keep the app's words consistent with Sparkle's read-only/translocated refusal.
- Manual Check for Updates remaining available mid-meeting as a check only, with the result sentence naming the meeting as the reason nothing installs yet.

### Out of Scope

No production publication (phase 006), no signature or feed changes (phases 002 and 004), and no meeting-content behaviour change. Force-moving a person's app is out of scope at any point.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `specs/system/010-app-fork-improvements/157-download-and-updates/spec.md` | Modify (parent) | Open questions and phase map mirror the settled answers |
| `app/native/sources/native-app/sparkle-update-presentation.swift` | Modify | Recording guard and plain status presentation |
| `app/native/sources/native-app/about-view.swift` | Modify | Update switch and status sentences |
| `app/native/sources/native-app/post-install-checker.swift` | Modify | Translocated and read-only launch detection for the Applications offer |
| `app/design-system/` | Modify | README, picture and list entries for every visible change |

**Shared parts changed:** The About version card and update badge atoms are shared parts; change the shared part once and update its design-system record in the same commit.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | Automatic checking follows the person's switch, persisted through Sparkle's own preference keys recorded from the 2.9.5 headers; turning it off stops background checks and says so in the About card, and turning on resumes them. |
| REQ-002 | While a meeting is recording or processing, no update installs, relaunches or quits the app; a downloaded update waits as Ready and the person is offered install-on-quit in plain words, specially when a manual check ran mid-meeting. |
| REQ-003 | Every `SparkleUpdateStatus` state renders a plain sentence on the About card, including disabled (empty feed builds), failed with its fallback, and available with its version, matching what Sparkle's own dialog will say. |
| REQ-004 | The first launch after an update backs up the library database with a dated name before migration, migrates, and logs the applied version; the older-build compatibility verdict is recorded from a test, not assumed. |
| REQ-005 | A copy running outside Applications, from a DMG mount, a translocated path or Downloads, is told once, plainly, that updates need the app in Applications, is offered the copy-and-relaunch move, and is never force-moved; detection covers `/AppTranslocation/` and read-only volumes, not only `/Volumes/`. |
| REQ-006 | Manual Check for Updates stays available in the menus and About card even mid-meeting (check only), and the mid-meeting result sentence names the meeting as the reason nothing installs yet. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-007 | The update path runs no meeting hook and writes no meeting content; after an update, `transcriber-cli` reads the same library unchanged. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. A recording survives a downloaded update untouched, and the About card states the waiting update in plain words.
SC-002. A translocated launch is offered the Applications move on its first run and Sparkle's refusal never contradicts the app's own words.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | Sparkle installs silently under automatic checking while a meeting records | High | Updates download in the background but installation waits for the guard; install-on-quit is the only path while work is live, proved with a real recording by the owner. |
| Risk | Copying a translocated bundle fails or copies the wrapper without its quarantine rescue | Medium | The offer is tested from each launch path in phase 007; failure words are quoted and the manual drag stays taught on the page. |
| Risk | Every status sentence drifts from Sparkle's own dialog | Medium | Sentences are recorded beside the dialog they accompany in the preprod rehearsal. |

Owner: the live-meeting proof and copy approval. Worker: delegate, About card and checker changes. Risk: high, because a mistimed relaunch loses a meeting. See the [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS
<!-- /ANCHOR:nfr -->

### Performance

Background checking adds no user-visible work; the guard reads existing recording and processing state only.

### Security

The update path writes no meeting content and runs no meeting hook; the library backup before migration is dated and kept beside the library it protects.

### Reliability

Keep the [shared gates](../spec.md#shared-gates).

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty case: automatic checking off and an update waiting. Nothing downloads in the background and the card says how to check by hand.
- Maximum case: a manual check mid-meeting finds a critical update. It still waits as Ready; criticality changes the words, not the guard.
- Failure path: the stranded-copy move is declined. The app runs, updates refuse with Sparkle's own sentence, and the offer is not repeated every launch.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

Owner: live-meeting proof in person. Worker: three app files plus design-system records. Risk: high, because the guard protects live meetings.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- UNKNOWN until the preprod rehearsal: the exact switch persistence keys Sparkle 2.9.5 writes for this host. Settled from the pinned headers and read back after toggling.
- UNKNOWN until phase 007: whether the translocated-copy offer can copy and relaunch from every launch path. Settled on the VM and host rows there.
<!-- /ANCHOR:questions -->
