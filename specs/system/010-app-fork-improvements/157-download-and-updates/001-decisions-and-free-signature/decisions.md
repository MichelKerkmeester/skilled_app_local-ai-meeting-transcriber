---
title: "Decisions: download and updates"
description: "The owner decision record for packet 157 in free-first order, one recommendation per question, answers pending phase 001"
trigger_phrases:
  - "download and updates decisions"
importance_tier: "important"
contextType: "implementation"
---
# Decisions: download and updates

Phase 001 fills the Answer column in person. Until then every row is open, and phases 002 to 008 read the recommendation as advice, never as consent. No row may hold a secret; the present certificate is recorded only as categories (expiry year, whether its subject carries a name or mail address), never as a subject, and any future company fee is read on Apple's enrolment pages in phase 009 and only its existence recorded here.

| # | Question | Recommendation | Answer | Settled by |
|---|---|---|---|---|
| 1 | Paid Apple membership now? | No. Stage A is free and buys nothing; a later membership is the company's and is planned only in phase 009 | Owner fact, 2026-12-30 | Owner, recorded here |
| 2 | Free signature for Stage A: ad hoc, the present Apple Development certificate, or a self-signed certificate kept by the owner? | Self-signed, neutral role name, ten-year validity, kept by the owner; ad hoc is the recorded fallback; the development certificate is not recommended | Pending, evidence in `signature-choice.md` | Owner, phase 001; proof gate in phase 002 |
| 3 | Hardened runtime in Stage A? | Off in Stage A (no team identity, library-validation risk, and it only serves notarization); on in Stage B phase 010 | Pending | Owner, phase 001 |
| 4 | Keep bundle ID `com.skilled.transcriber`? | Keep; the library identity assumes it and bundle continuity is what makes the Stage B move cheap | Pending | Owner, phase 001 |
| 5 | Keep the name Skilled Transcriber? Trademark result UNKNOWN. | Keep, after the owner's own search, recorded with its date | Pending | Owner search, phase 001 |
| 6 | Licence layers for redistribution: root Apache-2.0, app MIT text, bundled notices, model weights inside the bundle. | Ship nothing until the inventory in `script-disposition.md` lists each weight's terms; download-at-first-launch for any weight that refuses redistribution | Pending | Worker inventory, owner decision, phase 001 |
| 7 | Minimum macOS and architectures. | Keep macOS 14.2; Apple silicon only for the first release | Pending | Owner, phase 001 |
| 8 | Version scheme. | Three-part `x.y.z`, build number equal to short version; every script agrees before phase 006 | Pending | Owner, phase 001 |
| 9 | Sparkle EdDSA key: present or absent, home, backup, keeper, loss consequence, and the both-stages rule. UNKNOWN until checked. | Owner checks in person; keep if present, generate if absent; encrypted offline backup; the same key pair serves Stage A and the Stage B move, and loss means installs pinning the public key need a manual reinstall | Pending | Owner check, phases 001 and 004 |
| 10 | Who may publish? | The owner only until phase 007 passes | Pending | Owner, phase 001 |
| 11 | DMG or `.pkg`? | DMG, for the reasons phase 002 records | Pending here, recorded in `../002-free-signing-and-dmg/format-choice.md` | Owner confirms in phase 002 |
| 12 | Homebrew tap: now, later or never? | Later; the official cask tracks upstream and cannot be this fork's | Pending | Owner, phases 001 and 008 |
| 13 | Send the company question, and does the app fit under the company's name, notices and model terms? | Send the three sentences in `../009-company-account/company-account.md` when the owner judges the moment right; confirm fit in writing before phase 010 signs anything; Stage A does not wait | Pending | Owner, then company, phase 009 |

When an answer lands, replace Pending with the owner's words (never credentials), date the row, and mirror the decision into the parent spec's open questions.
