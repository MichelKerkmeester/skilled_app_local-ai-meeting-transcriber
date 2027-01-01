---
title: "sk-code-skilled-transcriber"
description: "The code hub for the Skilled Transcriber app: two read-only mode packets, sk-code-app for app work and sk-code-frontend for look work on an existing screen."
trigger_phrases:
  - "sk-code-skilled-transcriber"
  - "transcriber code hub"
version: 0.2.0.0
---

# sk-code-skilled-transcriber

> Routes code work on this app to the packet of rules that owns it.

---

## 1. OVERVIEW

### At a Glance

| Aspect | What you get |
|---|---|
| **Use it for** | Code work on the Skilled Transcriber app in this repository |
| **Invoke with** | Keyword routing through `mode-registry.json` and `hub-router.json` |
| **Routes to** | Two read-only surface packets: `sk-code-app` and `sk-code-frontend` |
| **Produces** | The packet of rules that owns the request, loaded as read-only evidence |

### What It Does

This hub is one public skill identity for the code rules of this app. It holds no packet-local logic. It scores the request through `hub-router.json`, resolves the mode through `mode-registry.json` and loads that packet. `leaf-manifest.json` inventories the routed leaves and regenerates when packets change.

`sk-code-app` is the default mode. When both modes apply, the rules of the project in `sk-code-app` win over the general guidance in `sk-code-frontend`, and an agent that loads `sk-code-frontend` for a screen of this app also reads the design rules of `sk-code-app`.

Both packets are read-only evidence. The agent that does the task makes the change.

---

## 2. MODES AND PACKETS

The registry is the truth for this table. It lists two modes, both surface packets:

| Packet | Kind | Use it for | Pointer |
|---|---|---|---|
| `sk-code-app/` | surface | All app work: Swift, SwiftUI, testing, build, privacy, docs and an ordinary change to one card, colour or word | [`README.md`](./sk-code-app/README.md) |
| `sk-code-frontend/` | surface | Improve, redesign or judge the look of an existing screen or page | [`README.md`](./sk-code-frontend/README.md) |

`sk-code-frontend/` is a pinned copy of the shared frontend packet. Another script writes it, and a hand edit is refused: change the source and repin instead of editing the copy.

---

## 3. NAVIGATION

| File | What it holds | Why it matters |
|---|---|---|
| [`mode-registry.json`](./mode-registry.json) | The single source of truth for every mode | Resolve which packet owns a request |
| [`leaf-manifest.json`](./leaf-manifest.json) | The generated inventory of routed leaves | Find the reference and asset files a mode loads |
| [`SKILL.md`](./SKILL.md) | The routing contract of the hub | Read the rules the hub follows |
| [`ROUTER.md`](./ROUTER.md) | The stage declaration of the hub and its routing prose | See the compiled-routing directive and the fallback checklist |
| `hub-router.json` | The mode vocabulary and the routing policy | See how a request scores |
| `description.json` | The advisor descriptor of the hub | Read the hub-doctor metadata |
| `graph-metadata.json` | The one advisor identity and the TRANSCRIBER surface detection | See how the hub is found |
| `changelog/` | One file per hub release | Read what changed |
| `manual-testing-playbook/` | The routing and verification scenarios | Run the manual checks |
| `scripts/` | The read-only routing probes and `repin-frontend.sh` | Probe a route or a surface |

The registry and manifest paths are stable relative links from the hub root. The manifest regenerates when packets change, so read it as a snapshot.

---

## 4. CHANGELOG

Releases live in `changelog/` with one file per release, named `v[version].md`. Every entry opens with the release title and the reason in plain words, then a what-changed list grouped by surface.

| Release | Entry |
|---|---|
| 0.2.0.0 | [`changelog/v0.2.0.0.md`](./changelog/v0.2.0.0.md) |

---

## 5. SCRIPTS AND COMMANDS

Run from the repository root. Every command uses the real hub path `sk-code--skilled-transcriber/`.

| Script or command | One-line usage | Expected output |
|---|---|---|
| `scripts/probe-resource-route.py` | `python3 sk-code--skilled-transcriber/scripts/probe-resource-route.py "change the words on a button"` | JSON with the intent `DESIGN_CHANGE` and the words recipe |
| `scripts/detect-workspace-surface.cjs` | `node sk-code--skilled-transcriber/scripts/detect-workspace-surface.cjs "$PWD"` | `TRANSCRIBER` or `null` when no surface matches |
| `scripts/check-file-labels.cjs` | `node sk-code--skilled-transcriber/scripts/check-file-labels.cjs "$PWD"` | A line per file with an empty `missing` list |
| `scripts/repin-frontend.sh` | `bash sk-code--skilled-transcriber/scripts/repin-frontend.sh` | Rebuilds the pinned `sk-code-frontend/` copy and prints the pinned commit |
| `scripts/repin-frontend.sh --check` | `bash sk-code--skilled-transcriber/scripts/repin-frontend.sh --check` | Prints the pinned commit and exits 0 when the copy matches the hash in `scripts/frontend-pin.json`, or exits 1 when the copy differs |

The two Node checks need `SKILLED_ROOT` set to your Skilled checkout. They exit `0` when all is well, `1` on a failure and `3` when they were skipped. A plain run of the repin script pins the newest known origin/main of the linked Skilled checkout. Give a commit as the argument to pin that commit instead. `--force` overwrites a hand edit of the copy.

---

## 6. VERIFICATION

Run the sk-doc readme validator on this file:

```bash
python3 .skilled/skills/sk-doc/scripts/validate_document.py sk-code--skilled-transcriber/README.md --type readme
```

Expected: zero issues. The validator enforces the numbered ALL-CAPS OVERVIEW section.

Run this check. It passes when it finds no em dashes or semicolons:

```bash
! rg -n '\x{2014}|\x{3B}' sk-code--skilled-transcriber/README.md
```

Keep zero Oxford commas, zero banned words and zero setup phrases in the prose as well. Run the parent-skill check to prove the whole hub shape:

```bash
node .skilled/commands/doctor/scripts/parent-skill-check.cjs sk-code--skilled-transcriber
```

Expected: zero invariant failures and zero warnings.
