---
title: "Skilled Transcriber Changelogs"
description: "One place for every changelog of this repository. Each entry is a link to the folder that owns it."
trigger_phrases:
  - "all changelogs"
  - "skilled transcriber changelogs"
---

# Changelogs

> Every changelog of this repository in one place.

Each folder here is a link. The files stay with the app or the skill they belong to, so write a new entry there.

| Folder | What it holds |
| --- | --- |
| [`app/`](./app/README.md) | Release notes of the app |
| [`sk-cli--skilled-transcriber/`](./sk-cli--skilled-transcriber/README.md) | The skill that works with your meetings |
| [`sk-code--skilled-transcriber/`](./sk-code--skilled-transcriber/README.md) | The skill for work on the code |
| [`sk-setup--skilled-transcriber/`](./sk-setup--skilled-transcriber/README.md) | The skill that builds your private local skill |

Your own local skill gets a link here too, `sk-local--skilled-transcriber`. Git ignores it, because that skill names your people and meetings and never enters this repository. Make the link from the root of this repository:

```bash
ln -s ../sk-local--skilled-transcriber/changelog changelog/sk-local--skilled-transcriber
```
