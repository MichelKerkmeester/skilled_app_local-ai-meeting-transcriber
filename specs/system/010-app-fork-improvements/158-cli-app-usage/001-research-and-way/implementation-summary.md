---
title: "Implementation Summary: Research and the way to use the app headless"
description: "What the research phase of packet 158 delivered on 2026-12-30 and how it was checked."
trigger_phrases:
  - "research and the way implementation summary"
  - "implementation summary research phase 158"
importance_tier: "normal"
contextType: "general"
---

<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
# Implementation Summary

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|---|---|
| **Spec Folder** | 001-research-and-way |
| **Completed** | Research done 2026-12-30 (lane drive); the way decision is the operator's |
| **Level** | 1 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

No app code. The research phase delivered five documents and three proof scripts:
`findings.md` (what exists and whether it works outside the test bundle), `ways-compared.md`
(the four ways judged on the named behaviors, tally A YES=11 PARTIAL=6, B YES=2 PARTIAL=3 NO=1,
C YES=2 PARTIAL=2 NO=8, D YES=1 NO=2 UNKNOWN=1, recommendation way A), `commands.md` (the
`transcriber-cli bot` design with three examples), `safety.md` (the safety design), and
`../coverage.md` plus phases 002-008. The proofs live in `L/live/drive/`:
`proof-inventory.py` (48 checks, 48 PASS), `proof-approaches.py` (the tally above),
`proof-protocol.py` (the three examples end to end, exit 0), outputs beside them.

### Files Changed

| File | Action | Purpose |
|------|--------|---------|
| `001-research-and-way/findings.md` | Created | What exists today, with evidence |
| `001-research-and-way/ways-compared.md` | Created | The four ways and the recommendation |
| `001-research-and-way/commands.md` | Created | The bot commands and three examples |
| `001-research-and-way/safety.md` | Created | The safety design |
| `../coverage.md` | Created | The coverage list per surface and phase |
| `002-headless-first-light/` … `008-coverage-docs-rehearsal/` | Created | The build phases |
| `../spec.md` | Modified | Phase map, gates, open questions |
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

In lane drive on 2026-12-30, read-only against the repository plus scripts in `L/live/drive/`;
no app was launched, no window opened, no pointer moved, no real library read. The parent spec's
phase map and open questions were updated in the same change.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|----------|-----|
| Recommend way A (Debug-only headless mode of the app itself) | The tally in `ways-compared.md`: A keeps every named behavior reachable and reuses proven guards; C fails hover, drag, typing, pointer and pictures; D outside fails focus and safety |
| Mark unsettlable claims UNKNOWN with settling checks | The worker rules forbid launching the app or touching the pointer, so hover, drag and focus-ring truth wait for phase rehearsals |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|-------|--------|
| `python3 L/live/drive/proof-inventory.py` | 48 checks: 48 PASS, 0 FAIL, 0 UNKNOWN |
| `python3 L/live/drive/proof-approaches.py` | tally printed; recommendation A |
| `python3 L/live/drive/proof-protocol.py` | all three examples end to end, exit 0 |
| `validate.sh --strict` on this folder and the packet | see the phase tasks; run after the structural fixes of 2026-12-30 |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. **No app code ran.** Every behavior claim about the real app waits for the build phases; the
   research marks each unsettlable claim UNKNOWN with its settling check.
2. **The way decision is the operator's.** The recommendation is advice, not a settled decision.
<!-- /ANCHOR:limitations -->
