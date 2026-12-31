---
title: "scripts: Build, Install and Checks"
description: "The wrapper that builds and installs the app, the shared test settings, the licence check and the folder of repository checks."
trigger_phrases:
  - "app wrapper script"
  - "build and install the app"
version: 1.0.0.0
---

# scripts: Build, Install and Checks

---

## 1. OVERVIEW

`scripts/` holds the programs for the whole repository. Scripts that belong to the app's own build stand in [`app/scripts/`](../app/scripts/README.md), and those for your meetings in the [meeting skill](../sk-cli--skilled-transcriber/scripts/README.md).

---

## 2. CONTENTS

```text
scripts/
+-- app.sh                 # Build, look, check the design and install
+-- gate-config.sh         # Package path and the suites that run apart
+-- check_licenses.sh      # Licence files and credits
+-- test_app_install.sh    # Tests the install in folders of its own
`-- checks/                # Checks of code comments, docs and pictures
```

---

## 3. ENTRYPOINTS

| Command | What it does | Changes |
|---|---|---|
| `bash scripts/app.sh status` | Shows the installed app and a waiting build | Nothing |
| `bash scripts/app.sh build` | Builds, signs and checks the app | The build cache |
| `bash scripts/app.sh previews` | Builds the debug previews with Xcode | The build cache |
| `bash scripts/app.sh look <page>` | Draws a page beside its saved pictures | The build cache |
| `bash scripts/app.sh check-design` | Runs the design checks | Nothing in the repository |
| `bash scripts/app.sh install --dry-run` | Checks whether an install can start | Nothing |
| `bash scripts/app.sh install` | Backs up, then replaces the app | The app in Applications |
| `bash scripts/check_licenses.sh` | Checks licences and credits | Nothing |

Close Skilled Transcriber before an install. The head of `app.sh` lists the settings it reads from the environment.

---

## 4. VALIDATION

```bash
bash scripts/test_app_install.sh
```

It exits `0` when every case holds. It uses a stand-in app and never touches the real one.

---

## 5. RELATED

- [Repository checks](./checks/README.md)
- [Maintenance](../app/maintenance/README.md)
- [App code skill](../sk-code--skilled-transcriber/README.md)
