---
title: "sk-code-skilled-transcriber"
description: "Gives a coding agent the rules of the Skilled Transcriber app, so a change fits the design, passes the tests and leaks nothing private."
trigger_phrases:
  - "sk-code-skilled-transcriber"
  - "skilled transcriber sk-code surface"
  - "transcriber surface mode"
version: 0.1.8.1
---

# sk-code-skilled-transcriber

> Give a coding agent the rules of this app, so its change fits the design, passes the tests and leaks nothing private.

An agent that knows Swift does not know this app. It would pick a native menu, type a color by hand or run the wrong tests. This skill tells it which part to use, where the words stand and what proves that a change is done.

---

## 1. OVERVIEW

### At a Glance

| Aspect | What you get |
|---|---|
| **Use it for** | Any change to the app: code, design, tests, build or docs |
| **Invoke with** | Nothing. The `sk-code` hub of Skilled finds it when you work in this repository |
| **Works on** | `app/`, `scripts/` and the design system |
| **Produces** | The right rules and checks for one task. It changes no file itself |

### What It Does

This is a surface of `sk-code`: a set of local rules on top of the general coding skill. The hub owns how to implement, debug and verify. This skill owns what is special here.

It only reads. The agent that does your task makes the change.

### The App Knowledge Layer

| Area | What the skill knows |
|---|---|
| **Swift and SwiftUI** | File headers, names, comments and the parts to build a screen from |
| **Design system** | Tokens, component pages and pictures plus the files that move with a visible change |
| **Settings** | The one place that defines a setting and draws its control |
| **Tests** | How to write a suite, which suites run in the gate and how a screen is drawn without a window |
| **Build and install** | The steps of `scripts/app.sh` and what must be closed first |
| **Privacy** | What a test, a picture and a tracked file may never hold |

---

## 2. QUICK START

**Step 1: Ask for your change.** Open your agent in this repository. Say it in plain words:

```text
Change the spacing between the cards
```

**Step 2: See which rules it loads.**

```bash
python3 sk-code--skilled-transcriber/scripts/probe-resource-route.py "change the words on a button"
```

It prints JSON with the intent `DESIGN_CHANGE` and the recipe for words.

**Step 3: Look at the result and check it.**

```bash
bash scripts/app.sh look settings
bash scripts/app.sh check-design
```

The first draws one page beside its saved pictures. The second runs the design checks.

---

## 3. HOW IT WORKS

```text
┌──────────────────────────────────┐
│ Your request                     │
└────────────────┬─────────────────┘
                 ▼
┌──────────────────────────────────┐
│ sk-code sees the TRANSCRIBER     │
│ markers of this repository       │
└────────────────┬─────────────────┘
                 ▼
┌──────────────────────────────────┐
│ ROUTER.md picks the intent       │
└──────┬────────────────────┬──────┘
       ▼                    ▼
┌──────────────┐   ┌───────────────┐
│ One design   │   │ References    │
│ recipe       │   │ for code work │
└──────┬───────┘   └────────┬──────┘
       └─────────┬──────────┘
                 ▼
┌──────────────────────────────────┐
│ The change, then the checks of   │
│ verification.md                  │
└──────────────────────────────────┘
```

### Design Recipes

A designer does not need the code guides. Six short recipes cover the common changes:

| You want to change | Recipe |
|---|---|
| A color, size or space | [Change a token](./assets/recipes/change-a-token.md) |
| Words on a page | [Change words](./assets/recipes/change-words.md) |
| An icon or picture | [Change a picture](./assets/recipes/change-a-picture.md) |
| The layout of a card | [Change a card](./assets/recipes/change-a-card.md) |
| A loading or empty state | [Add a state](./assets/recipes/add-a-state.md) |
| A new shared part | [Add a part](./assets/recipes/add-a-part.md) |

Start at the [design start page](../../app/design-system/START.md).

### Rules That Surprise People

- **No native menus.** Each menu and choice list uses the shared action panel
- **One dialog.** Every question and message uses the same card, never a system alert
- **No loose colors or sizes.** They come from the tokens
- **Tests use invented data.** A test never opens your real library, a browser or another app
- **No install without a yes.** The app holds real meetings

---

## 4. WHEN TO USE IT

| You want to | Use |
|---|---|
| Change the app | This skill, through `sk-code` |
| Work with your meetings | [`sk-cli--skilled-transcriber`](../../sk-cli--skilled-transcriber/README.md) |
| Keep your own names private | [`sk-setup--skilled-transcriber`](../../sk-setup--skilled-transcriber/README.md) |

---

## 5. TROUBLESHOOTING

| What you see | Why | Fix |
|---|---|---|
| The agent uses general rules only | The hub does not see this repository | Open the agent in the repository root and check the markers in `graph-metadata.json` |
| The probe prints `"intent": null` | No word in the request names an intent | Say what kind of change it is, such as words, spacing or a test |
| `SKIP: SKILLED_ROOT is not set` | Two checks need the Skilled checkout | Set `SKILLED_ROOT` to its folder |

---

## 6. WHAT IS IN THE PACKAGE

| Path | Holds |
|---|---|
| `references/` | The rules per subject, from SwiftUI to privacy |
| `assets/recipes/` | The six design recipes |
| `assets/checklists/`, `assets/templates/` | The checks before "done" and the page templates |
| [`scripts/`](../scripts/README.md) | Three small checks of the routing |
| `../manual-testing-playbook/` | Scenarios and their saved results under `z_benchmark/` |
| `changelog/` | One file per version |

---

## 7. VERIFICATION

| Check | Result |
|---|---|
| README structure | `python3 .skilled/skills/sk-doc/scripts/validate_document.py sk-code--skilled-transcriber/sk-code-app/README.md --type readme` reports zero issues |
| Route probe | `python3 sk-code--skilled-transcriber/scripts/probe-resource-route.py "change the words on a button"` prints the intent `DESIGN_CHANGE` and the words recipe |
| Design router tests | `python3 scripts/checks/test_design_skill_router.py` from the repository root runs 7 tests and prints `issues 0` |

The manual testing playbook stands in `../manual-testing-playbook/` with its saved results under `z_benchmark/`.

---

## 8. RELATED DOCUMENTS

| Document | What it gives you |
|---|---|
| [`SKILL.md`](./SKILL.md) and [`ROUTER.md`](./ROUTER.md) | The instructions and the routing an agent follows |
| [Verification](./references/verification.md) | What proves that app work is done |
| [Speed](./references/speed.md) | How to measure speed and memory |
| [Design system](../../app/design-system/README.md) | Each part and page, with pictures |
| [App README](../../app/README.md) | The app itself |
