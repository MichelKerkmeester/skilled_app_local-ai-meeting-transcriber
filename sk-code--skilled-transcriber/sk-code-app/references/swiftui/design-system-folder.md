---
title: "Keep the Design System Folder Current"
description: "What every change to a part, page, colour, word, icon or logo owes app/design-system: README, picture, lists and the three checks, in the same commit."
trigger_phrases:
  - "keep the design system current"
  - "update app/design-system"
  - "add a page to the design system"
  - "design system README or screenshot"
importance_tier: important
contextType: implementation
version: 1.0.0.0
---

# Keep the Design System Folder Current

## 1. OVERVIEW

Open this with every change a person can see in the app, and with every new, renamed or removed part or page.

---

## 2. THE RULE

`app/design-system/` shows the app as it is today. A change to the app is done when this folder shows it too, in the same commit: the README says it, the picture shows it and the lists name it.

- Every folder has a `README.md`. No exception.
- READMEs and pictures are real files here. Only Swift code is a link. The picture library and the page beside a Swift file link back to this folder.
- Never write a picture, a README or a link by hand where the script does it. Never edit text between `component-pages` markers.

---

## 3. WHAT A CHANGE OWES

| You change | Do this in the same commit |
| --- | --- |
| How a part looks or behaves | Its README under `components/<layer>/<part>/`, and a new picture |
| A new part | An entry in `components.json`, its README from the template, a gallery picture. Follow `assets/recipes/add-a-part.md` |
| A new token file or helper | A `README.md` in its folder under `components/<layer>/`. A token file also gets a row in `tokens/README.md`, its link there comes from `--apply` |
| How a page looks or works | Its README under `pages/<page>/`, and new pictures of each changed state |
| A new page | An entry in `pages/pages.json` with its code, words file and pictures, and its README |
| A feature a person notices, new or gone | Its entry in `app/feature-catalog/feature-catalog.md`, and its line in the fitting section of the root `README.md` |
| A new Swift file or words file of a page | Its name in the `code` list of that page in `pages.json` |
| A new state worth a picture | A shot in the render suite, its name in the `screenshots` list of its page, and an index row |
| A colour, size, space or other token | The token catalog, the export and the table in `DESIGN.md`. Follow `assets/recipes/change-a-token.md` |
| The logo or the app icon | The wave in `scripts/generate_brand.py`, then run it. Never edit one logo file alone |
| A rename or a removal | The entry in `components.json` or `pages.json`. The script moves the README and pictures and removes old links |
| A rule for the whole system | The guide under `guides/` |

A README holds what is true now, in short plain sentences. It never holds history. The form stands in `assets/templates/design-system-readme-template.md`.

---

## 4. PICTURES

1. Draw them with the harness of `references/testing/screenshots.md`, from invented data only.
2. Copy each picture over its name in `app/assets/screenshots/`. The link there leads to the real file, so the copy lands in the design system folder.
3. A new picture needs its name in `pages.json` or as `gallery` in `components.json`.
4. Look at every picture before you commit it. An old picture beside new code is a fault.

`component-links.py --older` lists each part whose code changed after its picture was drawn. A code change that moves no pixel may leave the picture as it is. Say so in the commit.

---

## 5. THE CHECKS

```bash
python3 app/design-system/scripts/component-pages.py --apply
python3 app/design-system/scripts/component-pages.py --check
python3 app/design-system/scripts/check-readme-shape.py
python3 app/design-system/scripts/component-links.py --older
```

- `--apply` files new pictures, repairs links and writes the generated blocks and the READMEs of the `code/` and `screenshots/` folders.
- `--check` and the shape check must print `issues 0`. They fail on a folder without a README, a page without a picture, a picture or words file that no page shows, a link that leads nowhere and a text that is too long to scan.
- The same two checks run on GitHub for every push that touches the app or this folder.
- Token file comments follow section 6 of [`design-system.md`](design-system.md). A standard `component-pages.py` run fails a token file without a head box, a Section Index or boxed numbered sections.
