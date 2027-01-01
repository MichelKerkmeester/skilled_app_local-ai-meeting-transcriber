---
name: sk-code-skilled-transcriber
description: "Unified skill that routes sk-code-app and sk-code-frontend packets through mode-registry.json and holds no packet-local logic."
allowed-tools: [Read, Bash, Grep, Glob]
version: 0.2.0.0
metadata:
  family: sk-code
---

<!-- Keywords: sk-code-skilled-transcriber, mode-registry, hub-router, workflowMode, packetKind, sk-code-app, sk-code-frontend, Skilled Transcriber, Swift, SwiftUI, design, visual review -->

# Skilled Transcriber Code Hub

One public skill identity, zero workflow packets and two read-only surface packets. This hub holds no packet-local logic. It routes by `workflowMode` through `mode-registry.json` and uses `hub-router.json` for router policy, signals and bundle outcomes.

---

## 1. WHEN TO USE

Use this skill when the request is code work on the Skilled Transcriber app in this repository and should route to one of these packets:

| Packet | Kind | Use it for | Tool posture |
|--------|------|------------|--------------|
| `sk-code-app` | surface | All app work: Swift, SwiftUI, testing, build, privacy, docs and an ordinary change to one card, colour or word | read-only evidence-base |
| `sk-code-frontend` | surface | Improve, redesign or judge the look of an existing screen or page | read-only evidence-base |

`sk-code-app` is the default mode. When both modes apply, the rules of the project in `sk-code-app` win over the general guidance in `sk-code-frontend`, and an agent that loads `sk-code-frontend` for a screen of this app also reads the design rules of `sk-code-app`. `sk-code-frontend/` is a pinned copy of the shared frontend packet. Another script writes it. A hand edit is refused.

### When NOT to Use

- Meeting-library work such as recaps, filing, templates and vocabulary: use the `sk-cli-skilled-transcriber` skill.
- Requests outside the Skilled Transcriber app and its code.
- Mutating work inside a surface packet, because surfaces are read-only evidence bases.

---

## 2. SMART ROUTING

`hub-router.json` scores the request and selects a `workflowMode`, which `mode-registry.json` maps to its packet.
The root [`ROUTER.md`](./ROUTER.md) selects the first resources the packet loads.
`packetKind` identifies each packet as `workflow`, `surface` or `transport`.
`routerPolicy` defines the available outcomes.
It returns `single` when one mode wins.
It returns `orderedBundle` when several modes match.
It returns `surfaceBundle` for one mode with read-only surfaces.
It returns `defer` when modes tie or conflict.
Ask which mode the reader means when the router returns `defer`.
When no mode matches, the request falls back to `sk-code-app`, the default mode.
A packet that matches no intent returns `UNKNOWN_FALLBACK` with its router checklist.
You run the compiled-routing directive in [`ROUTER.md`](./ROUTER.md) first.

---

## 3. HOW IT WORKS

### Layout

| Path | Purpose |
|---|---|
| `sk-code--skilled-transcriber/SKILL.md` | Hub instructions |
| `sk-code--skilled-transcriber/README.md` | Hub overview |
| `sk-code--skilled-transcriber/mode-registry.json` | Packet registry |
| `sk-code--skilled-transcriber/hub-router.json` | Routing policy |
| `sk-code--skilled-transcriber/ROUTER.md` | Stage-two control document and the hub's routing prose |
| `sk-code--skilled-transcriber/description.json` | Hub-doctor metadata |
| `sk-code--skilled-transcriber/graph-metadata.json` | Hub identity |
| `sk-code--skilled-transcriber/leaf-manifest.json` | Generated leaf inventory |
| `sk-code--skilled-transcriber/changelog/` | Hub changelogs |
| `sk-code--skilled-transcriber/manual-testing-playbook/` | Manual test cases |
| `sk-code--skilled-transcriber/manual-testing-playbook/z_benchmark/` | Benchmark baseline |
| `sk-code--skilled-transcriber/scripts/` | Read-only routing probes and `repin-frontend.sh`, which renews the pinned `sk-code-frontend/` copy |
| `sk-code--skilled-transcriber/sk-code-app/SKILL.md` | Surface packet instructions |
| `sk-code--skilled-transcriber/sk-code-app/ROUTER.md` | Surface packet router |
| `sk-code--skilled-transcriber/sk-code-app/README.md` | Surface overview |
| `sk-code--skilled-transcriber/sk-code-app/references/` | Surface evidence |
| `sk-code--skilled-transcriber/sk-code-app/assets/` | Surface assets |
| `sk-code--skilled-transcriber/sk-code-app/changelog/` | Surface changelogs |
| `sk-code--skilled-transcriber/sk-code-frontend/SKILL.md` | Surface packet instructions |
| `sk-code--skilled-transcriber/sk-code-frontend/ROUTER.md` | Surface packet router |
| `sk-code--skilled-transcriber/sk-code-frontend/README.md` | Surface overview |
| `sk-code--skilled-transcriber/sk-code-frontend/references/` | Surface evidence |
| `sk-code--skilled-transcriber/sk-code-frontend/assets/` | Surface assets |
| `sk-code--skilled-transcriber/sk-code-frontend/changelog/` | Surface changelogs |

### Companion Metadata

- `mode-registry.json` owns `workflowMode`, `packetKind`, `backendKind`, `toolSurface`, packet folder identity, alias phrases and `advisorRouting`.
- `hub-router.json` owns `routerPolicy`, `routerSignals`, `vocabularyClasses` and bundle rules.
- `ROUTER.md` is the stage-two control document.
  - `router_state: stage1-only` keeps all stage-two collections empty and delegates to stage one.
  - Its final `## MACHINE ROUTER` section holds the compiled-routing directive and the fallback checklist, so the hub `SKILL.md` never repeats them.
- `description.json` owns hub-doctor metadata fields and optional hub-specific arrays.
- `graph-metadata.json` owns the one skill-graph identity node.

### Terms

This is the hub's only glossary. Packets link here instead of defining routing terms of their own.

| Term | Meaning |
|------|---------|
| `workflowMode` | The public mode key a request resolves to, `sk-code-app` or `sk-code-frontend`. |
| `packetKind` | The axis a packet sits on. Both packets here are `surface`, read-only evidence. |
| `backendKind` | Which backend runs the mode. Both packets are `evidence-base`. |
| `toolSurface` | The tools a mode may use. Both packets allow `Read`, `Bash`, `Grep` and `Glob` only. |
| `routerPolicy` | The outcomes, the default mode and the tie-breaks in `hub-router.json`. |
| `surfaceBundle` | One mode leads and the other packet rides along as read-only evidence. |
| `UNKNOWN_FALLBACK` | The named no-match outcome, with a disambiguation checklist, never a silent default. |

---

## 4. RULES

### ALWAYS

- Resolve the mode through `mode-registry.json`, never through a hardcoded mapping.
- Keep mode contracts in the packets, so the hub stays routing-only.
- Keep `SKILL.md` thin: routing, invariants and navigation only.
- Keep every packet in `modes[]` and give every packet a `packetKind`.
- Both packets are read-only evidence with `backendKind: "evidence-base"` and `routingClass: "metadata"`. The acting agent applies them and makes the change.
- Keep exactly one `graph-metadata.json`, at the hub root.
- Keep `hub-router.json` signal keys and registry `workflowMode` values bidirectionally aligned.

### NEVER

- Never add a second packet array such as `surfacePackets[]`.
- Never put mutating tools on a surface packet.
- Never add a packet-local `graph-metadata.json`.
- Never hand-edit `sk-code-frontend/`, because it is a pinned copy another script writes. Renew it with `bash sk-code--skilled-transcriber/scripts/repin-frontend.sh` from the repository root.

### ESCALATE IF

- A packet cannot be classified as `workflow` or `surface`.
- A surface needs mutation, so it is no longer a surface evidence base.
- Router signals, vocabulary classes and registry modes cannot be made bidirectionally consistent.

---

## 5. REFERENCES

- Mode packets: `sk-code-app/SKILL.md` and `sk-code-frontend/SKILL.md`.
- Registry: `mode-registry.json`. Hub router: `hub-router.json`. Descriptor: `description.json`.
- Stage declaration and compiled-routing directive: [`ROUTER.md`](./ROUTER.md).
- Skill graph identity: `graph-metadata.json`. Generated leaf inventory: `leaf-manifest.json`.
- Changelog: `changelog/`. Playbook: `manual-testing-playbook/`.
