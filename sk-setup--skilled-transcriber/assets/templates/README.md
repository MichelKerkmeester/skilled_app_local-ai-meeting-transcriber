---
title: "Local Skill Templates"
description: "The files a private local skill starts from, with placeholders for the facts of one meeting library."
trigger_phrases:
  - "local skill templates"
  - "sk-local template files"
version: 1.0.0.0
---

# Local Skill Templates

---

## 1. OVERVIEW

[`init_local_skill.py`](../../scripts/init_local_skill.py) copies each `.tmpl` file here into `sk-local--skilled-transcriber/` and drops the ending. A file without that ending, such as this page, is not copied. `gitignore.tmpl` becomes `.gitignore`.

---

## 2. CONTENTS

```text
templates/
+-- SKILL.md.tmpl                       # What the private skill is for and its rules
+-- ROUTER.md.tmpl                      # Which reference a question loads
+-- README.md.tmpl                      # A short page for you
+-- gitignore.tmpl                      # Keeps recordings and copies out of a private repository
+-- assets/
|   `-- folder-map.json.tmpl            # App folder to shared page
`-- references/
    +-- people.md.tmpl                  # Names, nicknames and roles
    +-- folders-and-names.md.tmpl       # Folders, series and meeting names
    +-- sharing.md.tmpl                 # Where summaries may go
    `-- decisions.md.tmpl               # Exceptions with their date
```

A placeholder reads `{{LIKE_THIS}}`, in capitals. The check fails while one is left in a private skill.

---

## 3. RELATED

- [What belongs in each file](../../references/local-skill-contract.md)
- [Tests](../../tests/README.md)
