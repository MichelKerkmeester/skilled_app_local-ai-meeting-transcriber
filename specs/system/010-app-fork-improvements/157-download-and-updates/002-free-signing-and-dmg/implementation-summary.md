---
title: "Implementation Summary"
description: "What free signing and the dmg will change and how it will be checked, once it runs."
trigger_phrases:
  - "download and updates free signing and dmg implementation summary"
importance_tier: "normal"
contextType: "general"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/157-download-and-updates/002-free-signing-and-dmg"
    last_updated_at: "2026-12-30T00:00:00Z"
    last_updated_by: "ship-lane"
    recent_action: "Worker rehearsal with throwaway identity recorded in rehearsal.md"
    next_safe_action: "Owner creates kept certificate; run with-the-owner.md; phase 003 follows"
    blockers: ["REQ-003/004/005 running-app rehearsals need the owner in person", "scripts/app.sh build stops at the stale screenshot-index Head (pre-existing)"]
    key_files: ["rehearsal.md", "app/scripts/test_free_signing_mode.sh"]
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "packet-157-planning"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
# Implementation Summary

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|---|---|
| **Spec Folder** | 002-free-signing-and-dmg |
| **Completed** | Worker rehearsal 2026-12-30; owner items T001 and REQ-003 to REQ-006 remain open (see Known Limitations) |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

Free signing mode added off by default to `app/scripts/build_native_app.sh`,
`app/scripts/create_dmg.sh` and the `scripts/app.sh` build wrapper: one named
self-signed identity signs frameworks, helpers, libraries, the CLI, the app
and the DMG inside out, with no team lookup, no hardened runtime and no
timestamp; default local builds are unchanged. The mode was proved with a
throwaway certificate in its own new keychain file (removed afterwards): the
designated requirement is identical across two versions and cross-verifies,
while ad hoc requirements differ; keychain search list and default keychain
never changed.

### Files Changed

| File | Action | Purpose |
|------|--------|---------|
| `app/scripts/build_native_app.sh` | Modified | Free signing branch, pre-build identity refusal, inside-out signing |
| `app/scripts/create_dmg.sh` | Modified | Free mode: plain no-Finder image signed with the same identity |
| `scripts/app.sh` | Modified | Build wrapper passes the free variables through, no lookup in free mode |
| `app/scripts/test_free_signing_mode.sh` | Created | Refusals, default-mode demand, throwaway-keychain DMG signature, keychain equality |
| `specs/system/010-app-fork-improvements/157-download-and-updates/002-free-signing-and-dmg/rehearsal.md` | Created | Real outputs: keychain isolation, DR proof, sizes, Gatekeeper, Sparkle, provenance |
| `specs/system/010-app-fork-improvements/157-download-and-updates/002-free-signing-and-dmg/tasks.md` | Modified | T002/T004/T008 checked with evidence pointers |
| `specs/system/010-app-fork-improvements/157-download-and-updates/002-free-signing-and-dmg/acceptance-criteria.md` | Modified | AC-001/002/007 met; AC-003 to AC-006 waived to owner/phase 003 |
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Delivered as a worker rehearsal, not a release: pool run `free/test-free`
(script tests pass), `free/rehearsal` (stopped by the pre-existing stale
screenshot-index gate in `scripts/app.sh build` before building), and
`free/rehearsal2` (one real free build plus two rehearsal versions, plain DMG,
Gatekeeper reads and Sparkle tool checks, all outputs in `rehearsal.md`).
Nothing was launched, installed, registered or published. The throwaway
keychain and every throwaway key were removed; the rehearsal apps remain in
the worker cache until the owner finishes `L/live/free/with-the-owner.md`.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|----------|-----|
| No hardened runtime and no timestamp in Stage A | Runtime is a notarization prerequisite Stage A cannot use, the build script already warns library validation would block bundled libraries without a team identity, and a ten-year certificate is the duration control; stage B turns both on |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|-------|--------|
| `bash app/scripts/test_free_signing_mode.sh` (pool `free/test-free`) | PASS, all cases: free refusals before build work, default DMG refusal, free DMG signed from its own keychain with no runtime flag, search list and default keychain unchanged |
| Free build deep verification (`codesign --verify --deep --strict`, local-only entitlements) | PASS on staged build and both rehearsal versions (`rehearsal.md` §2–§3) |
| Designated-requirement stability (`codesign -d -r-` readback, `codesign --verify -R=`) | PASS: identical for the certificate pair, cross-verifies both ways; ad hoc pair differs and fails rc=3 (`rehearsal.md` §3) |
| DMG (`create_dmg.sh` free mode, `hdiutil verify`, `-nobrowse -readonly` mount) | PASS: 194M plain image, checksum VALID, mounted app verifies deep-strict with the same requirement (`rehearsal.md` §5) |
| Gatekeeper without launching (`spctl -a -vv`, `syspolicy_check distribution`) | Reads recorded: rejected as unnotarized, origin names the throwaway identity; DMG fails only the notarization ticket check (`rehearsal.md` §6) |
| Pinned Sparkle 2.9.5 tools (`sign_update`, `generate_appcast`, file seed) | PASS: archive signed, verified by the tool and by openssl; file-URL appcast written; feed signed and verified (`rehearsal.md` §7) |
| Personal-data counts on the signed copy | PASS: no owner home path, no team identifier, no mail-shaped authority; only upstream CI-runner paths in a vendored library (`rehearsal.md` §4) |
| Strict validation of this folder (`bash .skilled/skills/system-spec-kit/runtime/cli/spec/validate.sh specs/system/010-app-fork-improvements/157-download-and-updates/002-free-signing-and-dmg --strict --quiet`) | PASSED (errors=0 warnings=0) |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. **Throwaway identity only.** T001 (the owner's ten-year certificate and its backup) is still the owner's in-person step; every proof here used a 365-day rehearsal certificate that has been deleted.
2. **No running app.** REQ-003 (update installs, permission and vault survival), REQ-004 (verbatim first-open words) and REQ-005 (translocation launches) need the owner in person and are scripted in `L/live/free/with-the-owner.md`; this run recorded the no-launch Gatekeeper reads and the pinned-source refusal wording instead.
3. **Plain DMG only.** The free image carries no Finder layout and no screenshot, because this run may not open a window; measured sizes and the mounted-app verification are recorded, and phase 003 owns the layout proof.
4. **`scripts/app.sh build` currently stops before building** at the stale screenshot-index `Head:` (`app/assets/screenshots/screens/index.md`), a pre-existing gate unrelated to signing; the rehearsal built through `build_native_app.sh` with the same environment. Updating that one line restores the wrapper path.
5. **CLI toolchain rpaths.** `transcriber-cli` carries build-machine Xcode/Metal-toolchain rpaths that `syspolicy_check` flags (also true of the installed app today); phase 006 should strip them at link time (`rehearsal.md` §6).
<!-- /ANCHOR:limitations -->
