---
title: "Skilled Transcriber Code Hub Router"
description: "Stage declaration for the sk-code-skilled-transcriber hub. Stage one lives in hub-router.json and mode-registry.json. This document declares no stage-two maps of its own."
trigger_phrases:
  - "sk-code-skilled-transcriber router"
  - "transcriber code hub routing"
importance_tier: normal
contextType: general
version: 0.2.0.0
router_state: stage1-only
skill_pointer: SKILL.md
---

# Skilled Transcriber Code Hub Router

The stage declaration for [`SKILL.md`](./SKILL.md). Stage one selects the mode packet through `hub-router.json` and `mode-registry.json`. Each packet owns its stage-two router beside its own `SKILL.md`: `sk-code-app/ROUTER.md` for app work and `sk-code-frontend/ROUTER.md` for look work on an existing screen.

---

## 1. OVERVIEW

This hub owns no leaf selection of its own. A request scores against the mode vocabulary in `hub-router.json`. The winning mode loads its packet. The packet's own router selects the files inside that packet. `sk-code-app` is the default mode. A request that scores no mode falls back to `sk-code-app`, the default mode. Routing is two-stage in form: `hub-router.json` picks the mode and this document would pick the leaves inside it, but this hub declares no leaf map, so stage one owns the whole decision.

---

## 2. INTENT MODEL

This hub authors no intent of its own, because the `INTENT_SIGNALS` and `RESOURCE_MAP` collections in section 3 stay empty. Stage one owns the intent model. `hub-router.json` scores the request against its vocabulary classes: `sk-code-app` fires on app work words and `sk-code-frontend` fires on improve, redesign and look-review words. One dominant mode routes to that mode's packet. Two near-tied modes route to both packets, deduped by canonical pair. A request that scores no mode falls back to `sk-code-app`, the default mode. A packet that matches no intent returns `UNKNOWN_FALLBACK` with its own checklist.

---

## 3. MACHINE-READABLE ROUTER (replay / benchmark source)

The single machine-readable projection of the intent model above. This hub stays `stage1-only`: all four collections remain empty and the prose delegates routing to stage one.

```python
DEFAULT_RESOURCE = []

SHARED_CONTROL_RESOURCES = []

INTENT_SIGNALS = {}

RESOURCE_MAP = {}
```

Promote to `active` only when the maps carry concrete, resolvable leaf paths, never placeholder intents.

---

## 4. HOW TO READ THIS

- One dominant mode routes to one packet. That packet's own router selects its leaf set.
- Two near-tied modes, within the router's ambiguity delta, route to both packets. The union is deduped by canonical pair.
- No keyword match is `UNKNOWN_FALLBACK` inside a packet. Confirm the target artifact and intent before loading anything.
- A request that scores no mode falls back to `sk-code-app`, the default mode.

---

## 5. RELATED RESOURCES

- [`SKILL.md`](./SKILL.md) - the hub instructions this router declares for.
- `hub-router.json` - the stage-one mode vocabulary and router policy.
- `mode-registry.json` - the packet contracts stage one resolves.
- `sk-code-app/ROUTER.md` - the stage-two router of the app packet.
- `sk-code-frontend/ROUTER.md` - the stage-two router of the frontend packet.

---

## 6. MACHINE ROUTER

The hub's routing prose, moved here from `SKILL.md` so the skill body keeps only the pointer. It sits last, after the stage-two map above, and it declares no map of its own: the `INTENT_SIGNALS` and `RESOURCE_MAP` block in section 3 stays the only replay source.

> **Compiled routing (default-on, flag-gated, additive).** Resolve the mode via the compiled router contract first:
> ```bash
> node .skilled/bin/compiled-route.cjs --hub sk-code-skilled-transcriber --prompt-file <task-file>
> ```
> Write the task to `<task-file>` with your file-write tool first. Never pass it through a heredoc, because a task line that matches the delimiter ends it and runs the lines after it as shell.
> Follow the returned decision: `route` (use its `targets`), `clarify`/`defer` (disambiguate), `reject` (refuse). On a `{"servingAuthority":"legacy"}` sentinel or any error, use the registry routing in SMART ROUTING. The front door self-gates on serving-authority. Compiled routing is now the default for `sk-code-skilled-transcriber`. Set `SPECKIT_COMPILED_ROUTING=0` to force legacy routing fleet-wide. That variable is the explicit kill-switch.

A fresh `sk-code-skilled-transcriber` ships without a compiled activation manifest, so the directive above returns the legacy sentinel until the hub is activated.

The compiled router reads the fallback checklist below. Stage-two leaf routing is the map in section 3, so no second map belongs in this section.

```python
UNKNOWN_FALLBACK_CHECKLIST = [
    "Name the requested outcome: app work such as Swift, SwiftUI, testing, build, privacy or docs or look work on an existing screen",
    "Name the target component, page or document",
    "Confirm whether the request may mutate workspace files, because both packets are read-only evidence",
]
UNKNOWN_FALLBACK = {
    "load_level": "UNKNOWN_FALLBACK",
    "needs_disambiguation": True,
    "resources": [],
    "checklist": UNKNOWN_FALLBACK_CHECKLIST,
}
```
