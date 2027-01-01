---
title: "Feature Catalog Entry Template"
description: "Starting shape for a Skilled Transcriber feature catalog entry with origin, source anchors and tests."
trigger_phrases:
  - "feature catalog entry template"
  - "catalog anchor template"
  - "Skilled Transcriber catalog row"
importance_tier: normal
contextType: implementation
version: 1.0.0.0
---

# Feature Catalog Entry Template

Copy this shape for a new entry as a heading inside `app/feature-catalog/features--<category>.md`. Keep the origin line and at least one row with a line and its symbol.

---

## 1. OVERVIEW

### Purpose

Show the parts the catalog checker reads: the Source table with anchors and the origin line.

### Usage

Copy the Markdown block into the category file as a new H2 heading and fill each part from the code. Add the feature to the link line at the top of that file and add one row to its category table in `app/feature-catalog/feature-catalog.md`, with one sentence of at most 160 characters. Add one matching playbook scenario.

---

## 2. TEMPLATE

```markdown
## <Feature Name>

<What someone uses it for, in one to three short sentences. Not the sentence of the index.>

### How it works

- <one fact per bullet>

### Limits

- <what it does not do. Leave this part out when there is nothing to say>

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/<file>.swift` | Code | line <n>: <symbol> <what it does> |
| `native/tests/transcriber-tests/<file>-tests.swift` | Test | <what the test checks> |

Origin: <upstream, fork-added (feature-name) or fork-changed (feature-name)>
```

Write the line "No test." below the table when no test covers the feature. The anchor line must hold the named symbol. Run `check_catalog_anchors.py` after a source change because moved lines break anchors.
