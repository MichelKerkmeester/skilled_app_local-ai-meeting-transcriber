---
title: "Skilled Transcriber Surface Router"
description: "Sibling router for sk-code-skilled-transcriber: the default resources, intent signals, resource map and no-match checklist a reader parses first."
trigger_phrases:
  - "sk-code-skilled-transcriber router"
  - "skilled transcriber surface routing"
importance_tier: normal
contextType: general
version: 1.0.0.0
router_state: active
skill_pointer: SKILL.md
---

# Skilled Transcriber Surface Router

The machine router for [`SKILL.md`](./SKILL.md). `SKILL.md` keeps the short routing prose and the link that points here. This file holds the declaration a reader parses to decide what loads.

---

## 1. OVERVIEW

### Purpose

Route requests for the Skilled Transcriber app fork to the surface references: design change recipes, implementation, code quality, debugging, verification, testing, build and land, UI design system, settings, privacy, docs alignment and language standards.

The router answers one question: given a request, which skill-local resources load, in what order, and what happens when nothing matches. Every path below stays inside this skill folder, and no resource other than `DEFAULT_RESOURCE` loads before an intent selects it.

### Usage

- Selecting the surface references for an app request that matched the `TRANSCRIBER` marker.
- Checking which files an intent loads before reading them.
- Returning `UNKNOWN_FALLBACK` when no intent matches.

---

## 2. INTENT MODEL

- **`DESIGN_CHANGE`** fires on the plain design words colour, color, spacing, copy, words, word, button, card, icon, picture, preview, badge, token, corner, state, loading, background, lighter, part, layout, font, padding and label, matched as whole words. It loads one recipe from `assets/recipes/`. A word inside another word matches nothing, so department is not part and password is not word. One whole word of `DEBUGGING`, `TESTING`, `VERIFICATION`, `BUILD_AND_LAND`, `SETTINGS` and `PRIVACY` wins over a design word. The words done, recording, permission and store also name things on a page, such as the recording badge or the Done button, so beside a design word they do not count. With no such word, this intent still stands before `IMPLEMENTATION`, so build in a design request does not load the implementation files.
- **`IMPLEMENTATION`** fires on implement, build, add feature, change the app, swift view and app source. It loads the Swift reference, the three SwiftUI references, the app internals reference and the implement workflow.
- **`CODE_QUALITY`** fires on quality gate, code quality, comment rules, kebab case, header comment and convention. It loads the Swift reference and the Python and shell reference.
- **`DEBUGGING`** fires on debug, broken, crash, bug, fix, failing, failing test, slow, gate failure, flake and build error. It loads the debugging reference, the debugging checklist and the debug workflow.
- **`VERIFICATION`** fires on verify, done, completion claim, gate twice, checker and proof. It loads the verification reference, the verification checklist and the verify workflow.
- **`TESTING`** fires on swift testing, test, tests, unit test, test suite, GATE_SPEED_SUITES, screenshot render and fixture. It loads the Swift testing, gate and screenshot references.
- **`BUILD_AND_LAND`** fires on app.sh, build the app, install the app, store, LocalVQE, xcodebuild and land the change. It loads the build and land reference and the Python and shell reference.
- **`UI_DESIGN_SYSTEM`** fires on TranscriberTheme, design system, rem token, dark only, component, SettingsRow and action panel. It loads the design-system, components and design-system-folder references.
- **`SETTINGS`** fires on Skilled Transcriber setting, settings definition, TranscriberSettingControl, SettingsPresentationCatalog, voice restriction and Finite Settings. It loads the settings reference and the components reference.
- **`PRIVACY`** fires on privacy, recording, permission, fixture only, meeting-notes, local-settings.json, config.json, public repo and telemetry. It loads the privacy reference.
- **`DOCS_ALIGNMENT`** fires on feature catalog, playbook scenario, changelog, checker, DOCS line and screenshot index. It loads the docs alignment reference.
- **`LANGUAGE_STANDARDS`** fires on swift, objective-c, shell script, python script, shellcheck and convention check. It loads the Swift reference and the Python and shell reference.

A request that fires no intent returns `UNKNOWN_FALLBACK` with the checklist below.

---

## 3. MACHINE ROUTER

The one machine-readable projection of the intent model above, written as `## MACHINE ROUTER` so every reader finds it. This section is the last in the file, and it holds the only pseudocode.

```python
import re
from pathlib import Path

# sk-code-skilled-transcriber owns its intent to reference routing. Paths are relative to
# this skill root. It is the only routing map for this skill.
SKILL_ROOT = Path(__file__).resolve().parent
RESOURCE_BASES = (SKILL_ROOT / "references", SKILL_ROOT / "assets")

DEFAULT_RESOURCE = [
    "references/swift/skilled-transcriber-swift.md",
    "references/verification.md",
]

INTENT_SIGNALS = {
    "DESIGN_CHANGE":       {"weight": 1, "keywords": ["colour", "color", "spacing", "copy", "words", "word", "button", "card", "icon", "picture", "preview", "badge", "token", "corner", "state", "loading", "background", "lighter", "part", "layout", "font", "padding", "label"]},
    "IMPLEMENTATION":      {"weight": 1, "keywords": ["implement", "build", "add feature", "change the app", "swift view", "app source"]},
    "CODE_QUALITY":        {"weight": 1, "keywords": ["quality gate", "code quality", "comment rules", "kebab case", "header comment", "convention"]},
    "DEBUGGING":           {"weight": 1, "keywords": ["debug", "broken", "crash", "bug", "fix", "failing", "failing test", "slow", "gate failure", "flake", "build error"]},
    "VERIFICATION":        {"weight": 1, "keywords": ["verify", "done", "completion claim", "gate twice", "checker", "proof"]},
    "TESTING":             {"weight": 1, "keywords": ["swift testing", "test", "tests", "unit test", "test suite", "GATE_SPEED_SUITES", "screenshot render", "fixture"]},
    "BUILD_AND_LAND":      {"weight": 1, "keywords": ["app.sh", "build the app", "install the app", "store", "LocalVQE", "xcodebuild", "land the change"]},
    "UI_DESIGN_SYSTEM":    {"weight": 1, "keywords": ["TranscriberTheme", "design system", "rem token", "dark only", "component", "SettingsRow", "action panel", "design system folder", "app/design-system", "component page", "logo"]},
    "SETTINGS":            {"weight": 1, "keywords": ["Skilled Transcriber setting", "settings definition", "TranscriberSettingControl", "SettingsPresentationCatalog", "voice restriction", "Finite Settings"]},
    "PRIVACY":             {"weight": 1, "keywords": ["privacy", "recording", "permission", "fixture only", "meeting-notes", "local-settings.json", "config.json", "public repo", "telemetry"]},
    "DOCS_ALIGNMENT":      {"weight": 1, "keywords": ["feature catalog", "playbook scenario", "changelog", "checker", "DOCS line", "screenshot index"]},
    "LANGUAGE_STANDARDS":  {"weight": 1, "keywords": ["swift", "objective-c", "shell script", "python script", "shellcheck", "convention check"]},
}

RESOURCE_MAP = {
    "DESIGN_CHANGE": [
        "assets/recipes/change-a-token.md",
        "assets/recipes/change-words.md",
        "assets/recipes/change-a-picture.md",
        "assets/recipes/change-a-card.md",
        "assets/recipes/add-a-state.md",
        "assets/recipes/add-a-part.md",
    ],
    "IMPLEMENTATION": [
        "references/swift/skilled-transcriber-swift.md",
        "references/swiftui/design-system.md",
        "references/swiftui/components.md",
        "references/swiftui/settings-and-finite.md",
        "references/app-internals.md",
        "references/workflow-implement.md",
    ],
    "CODE_QUALITY": [
        "references/swift/skilled-transcriber-swift.md",
        "references/python-and-shell.md",
    ],
    "DEBUGGING": [
        "references/debugging.md",
        "assets/checklists/skilled-transcriber-debugging-checklist.md",
        "references/workflow-debug.md",
    ],
    "VERIFICATION": [
        "references/verification.md",
        "assets/checklists/skilled-transcriber-verification-checklist.md",
        "references/workflow-verify.md",
    ],
    "TESTING": [
        "references/testing/swift-testing.md",
        "references/testing/gate.md",
        "references/testing/screenshots.md",
    ],
    "BUILD_AND_LAND": [
        "references/build-and-land.md",
        "references/python-and-shell.md",
    ],
    "UI_DESIGN_SYSTEM": [
        "references/swiftui/design-system.md",
        "references/swiftui/components.md",
        "references/swiftui/design-system-folder.md",
    ],
    "SETTINGS": [
        "references/swiftui/settings-and-finite.md",
        "references/swiftui/components.md",
    ],
    "PRIVACY": [
        "references/privacy.md",
    ],
    "DOCS_ALIGNMENT": [
        "references/docs-alignment.md",
    ],
    "LANGUAGE_STANDARDS": [
        "references/swift/skilled-transcriber-swift.md",
        "references/python-and-shell.md",
    ],
}

# Selection order. The first intent in this list wins a tie. DESIGN_CHANGE stands
# first, so a design word wins over the build words of IMPLEMENTATION when no
# engineering word stands in the request.
INTENT_ORDER = ["DESIGN_CHANGE", "IMPLEMENTATION", "CODE_QUALITY", "DEBUGGING", "VERIFICATION", "TESTING", "BUILD_AND_LAND", "UI_DESIGN_SYSTEM", "SETTINGS", "PRIVACY", "DOCS_ALIGNMENT", "LANGUAGE_STANDARDS"]

# Engineering intents that win over a design word. One whole word of these
# intents routes to the highest scoring one of them, and the first in this
# list wins a tie among them.
ENGINEERING_FIRST = ["DEBUGGING", "TESTING", "VERIFICATION", "BUILD_AND_LAND", "SETTINGS", "PRIVACY"]

# Engineering words that also name things on a page, such as the recording badge
# or the Done button. Beside a design word they do not count.
PAGE_WORDS = ["done", "recording", "permission", "store"]

# The recipe of a design request. The first entry with a word in the request wins.
# A designer's agent loads the skill, this one recipe and the one component page
# or token table the recipe names.
RECIPE_SIGNALS = [
    ("change-a-token.md", ["token", "spacing", "colour", "color", "corner", "background", "lighter", "tint", "hue", "font", "padding"]),
    ("change-a-picture.md", ["icon", "picture", "glyph"]),
    ("add-a-state.md", ["loading"]),
    ("change-words.md", ["words", "word", "copy"]),
    ("change-a-card.md", ["preview", "card", "layout"]),
    ("add-a-state.md", ["state"]),
    ("add-a-part.md", ["badge", "part"]),
    ("change-words.md", ["button", "label"]),
]

UNKNOWN_FALLBACK_CHECKLIST = [
    "Confirm the app surface or task intent",
    "Provide one concrete input or expected output",
    "Confirm the verification command set before completion",
]

def discover_markdown_resources() -> set[str]:
    docs = []
    for base in RESOURCE_BASES:
        if base.exists():
            docs.extend(path for path in base.rglob("*.md") if path.is_file())
    return {doc.relative_to(SKILL_ROOT).as_posix() for doc in docs}

def _guard_in_skill(relative_path: str) -> str:
    resolved = (SKILL_ROOT / relative_path).resolve()
    resolved.relative_to(SKILL_ROOT)
    if resolved.suffix.lower() != ".md":
        raise ValueError(f"Only skill-local markdown resources are routable: {relative_path}")
    return resolved.relative_to(SKILL_ROOT).as_posix()

def _word_tokens(text):
    return re.findall(r"[a-z0-9]+", str(text).lower())

def _contains_whole_words(tokens, keyword):
    wanted = _word_tokens(keyword)
    if not wanted or len(wanted) > len(tokens):
        return False
    return any(tokens[start:start + len(wanted)] == wanted for start in range(len(tokens) - len(wanted) + 1))

def select_recipe_for_request(request):
    tokens = _word_tokens(request)
    for recipe, keywords in RECIPE_SIGNALS:
        if any(_contains_whole_words(tokens, keyword) for keyword in keywords):
            return "assets/recipes/" + recipe
    return None

def select_resources_for_request(request, inventory):
    tokens = _word_tokens(request)
    is_design = any(_contains_whole_words(tokens, keyword) for keyword in INTENT_SIGNALS["DESIGN_CHANGE"]["keywords"])
    ignored = PAGE_WORDS if is_design else []
    scores = {
        intent: sum(cfg["weight"] for keyword in cfg["keywords"]
                    if keyword not in ignored and _contains_whole_words(tokens, keyword))
        for intent, cfg in INTENT_SIGNALS.items()
    }
    if not scores or max(scores.values() or [0]) == 0:
        return []
    engineering = [candidate for candidate in ENGINEERING_FIRST if scores.get(candidate, 0) > 0]
    if engineering:
        intent = engineering[0]
        for candidate in engineering:
            if scores.get(candidate, 0) > scores.get(intent, 0):
                intent = candidate
    else:
        intent = None
        for candidate in INTENT_ORDER:
            if intent is None or scores.get(candidate, 0) > scores.get(intent, 0):
                intent = candidate
    if intent == "DESIGN_CHANGE":
        recipe = select_recipe_for_request(request)
        return [recipe] if recipe in inventory else []
    return [path for path in RESOURCE_MAP.get(intent, []) if path in inventory]

def route_resources(request):
    inventory = discover_markdown_resources()
    selected = select_resources_for_request(request, inventory)
    if not selected:
        return {"load_level": "UNKNOWN_FALLBACK", "needs_disambiguation": True, "resources": [], "checklist": UNKNOWN_FALLBACK_CHECKLIST}

    loaded = []
    for relative_path in selected:
        guarded = _guard_in_skill(relative_path)
        if guarded in inventory and guarded not in loaded:
            load(guarded)
            loaded.append(guarded)
    return {"resources": loaded}
```

A request that matches no intent returns `UNKNOWN_FALLBACK` with that checklist, never a silent default and never an empty result. Replace `select_resources_for_request` with the domain-specific selection logic, and keep the guarded load: the guard is what keeps a path inside this skill folder.
