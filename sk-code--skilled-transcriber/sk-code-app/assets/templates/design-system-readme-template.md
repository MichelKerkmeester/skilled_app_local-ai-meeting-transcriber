---
title: "Design System README Template"
description: "The scannable form of every design system README: parts, tokens and helpers, app pages, layers and guides, with the sections, the limits and the check."
trigger_phrases:
  - "design system readme template"
  - "component readme template"
  - "atom molecule organism description"
  - "token readme template"
  - "app page readme template"
importance_tier: normal
contextType: implementation
version: 1.0.0.0
---

# Design System README Template

Five forms for the documents of the design system. Every rule below serves one goal: a designer finds one fact in a few seconds, without reading the page from top to bottom.

---

## 1. OVERVIEW

### Purpose

- Give every part, token file, app page, layer and guide the same shape.
- Put the picture and the use first, and the long generated lists last.
- Replace long paragraphs by headings, short lists and small tables.

### Usage

1. Pick the form in section 2.
2. Copy its block and fill each bracketed line from the code.
3. Delete an optional section that has nothing to say. Never leave a placeholder.
4. Run the commands in section 9.

### Model page

Read `app/native/sources/native-app/design-system/atoms/badge.md` first. It is a filled page in this form. When it and this template disagree, this template wins.

---

## 2. PICK THE FORM

| You describe | Form | Where the file stands |
|---|---|---|
| An atom, molecule or organism | Part (section 3) | `app/design-system/components/<layer>/<part>/README.md` |
| A token file or a helper without a page | Token or helper (section 4) | `app/design-system/components/<layer>/<file>/README.md` |
| A page of the app | App page (section 5) | `app/design-system/pages/<page>/README.md` |
| A layer, such as all atoms | Layer (section 6) | `app/design-system/components/<layer>/README.md` |
| A rule for the whole system | Guide (section 7) | `app/design-system/guides/<topic>.md` |

Every README and picture stands under `app/design-system/` as a real file. The page beside a Swift file is a link to it, made by the script. GitHub shows no picture through a link, so name the real file in every link and picture.

---

## 3. PART

Use the same headings in the same order. **Required** sections are always there. The others appear only when they say something.

```markdown
# [Name, as in components.json]

[One sentence: what it is for. At most 22 words.]

![[Name] gallery](./[gallery].png)

| Fact | Value |
|---|---|
| Layer | [Atom, Molecule or Organism] |
| Kind | [Single part, or Behaviour model with slots] |
| Swift type | `[TranscriberBadge]` |
| Code | [`[badge.swift]`]([badge.swift]) |
| Follows | [The reference it takes its anatomy from, or "Own design"] |

## When to use it

### Use it for

- [One situation per bullet.]

### Use something else

- [The need]: [the other part, linked when it has a page].

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| [Leading icon] | [A 14 point glyph] | [Yes] |

- [One layout fact per bullet: a size, a corner, what gives way first.]

## Variants

### [Axis, such as Tone]

| Value | Looks like | Use it for |
|---|---|---|
| `[success]` | [`successText` on `success`] | [A finished job] |

## Sizes

- [`regular`: 28 points high.]

## States

| State | What changes |
|---|---|
| [Hover] | [`backgroundHover` fills the plate] |

- [One bullet that names the states it never takes.]

## Behaviour

### [Topic, such as Long titles]

- [One rule per bullet: what happens, then why when it is not plain.]

## Keyboard and VoiceOver

### Keyboard

- [`Return`: opens the row.]

### VoiceOver

- [What is read, in order.]
- [What is never read.]

## Properties

<!-- component-pages:properties:start -->
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
<!-- component-pages:where-used:end -->

## Notes for engineers

- [A type that wraps this part, a reason a look-alike stays apart, a call that is easy to get wrong.]
```

### Section guide

| Section | Required | Its job | Not its job |
|---|---|---|---|
| Fact table | Yes | Where the part stands | Rules of use |
| When to use it | Yes | The choice between parts | How it looks |
| Anatomy | Yes | Slots and layout | Colours per state |
| Variants | When it has an axis | One table per axis | Property types |
| Sizes | When it has more than one | Points per size | Anatomy again |
| States | Yes | What each state changes | Keys |
| Behaviour | When it moves, folds or cuts | Rules over time and room | Slots |
| Keyboard and VoiceOver | Yes | Keys and speech | Pointer states |
| Properties, Tokens, Where it is used | Yes | Generated facts | Anything written by hand |
| Notes for engineers | When needed | Swift facts a designer skips | Rules a designer needs |

A part without an axis has no Variants section. A part that never changes has one States bullet, such as "Rest only. It is not a control."

---

## 4. TOKEN OR HELPER

```markdown
# [Name in plain words, such as Colours of the theme]

[One sentence: what these values decide in the app.]

![[Name]](./[picture].png)

| Fact | Value |
|---|---|
| Layer | [Tokens, or the layer of the helper] |
| Swift type | `[TranscriberTheme]` |
| Code | [`[theme.swift]`](./[theme.swift]) |

## When to use it

- [One situation per bullet.]

## What it holds

### [Group, such as Text colours]

| Name | Use it for |
|---|---|
| `[textPrimary]` | [The main text on every surface] |

## Rules

- [One rule per bullet.]

## Change it safely

1. [The step, with its file or command.]
```

- Name each token and its use. Never copy its value: the value table stands in `DESIGN.md` and is generated.
- A helper without a drawn face has no picture. A token file has one when its values can be seen.

---

## 5. APP PAGE

```markdown
# [Page name, as in the sidebar]

[One sentence: what a person does here.]

![[Page name]](./screenshots/[main picture].png)

| Fact | Value |
|---|---|
| Opens from | [Sidebar, Command-3] |
| Main code | [`[people-view.swift]`](./code/[people-view.swift]) |
| Words | [`[people-copy.swift]`](./code/[people-copy.swift]) |

## What you can do

- [One action per bullet, in the words of the page.]

## Layout

| Area | Holds | Built from |
|---|---|---|
| [Page bar] | [Title, search and actions] | [[Page bar](../../components/molecules/page-bar/README.md)] |

## Window width

| Width | What changes |
|---|---|
| [Under 760 points] | [The pane covers the list] |

## States

| State | What shows | Picture |
|---|---|---|
| [Empty] | [One line and one button] | [[View](./screenshots/[name].png)] |

## Rules

### [Topic]

- [One rule per bullet.]

## Keyboard and VoiceOver

- [`Command-F`: moves to the search field.]

## Change this page

- [Words]: [`change-words.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-words.md)
```

A page with much detail gets more documents beside its README, one topic each, such as `composer.md`. The README links them under a last heading, `## More about this page`.

---

## 6. LAYER

```markdown
# [Atoms]

[One sentence: what belongs in this layer.]

## What belongs here

- [One rule per bullet.]

## Parts

<!-- component-pages:folder-list:start -->
<!-- component-pages:folder-list:end -->

## Helpers without a page

- `[file.swift]`: [what it does, in one sentence].
```

---

## 7. GUIDE

```markdown
# [Topic, such as Zoom and sizes]

[One sentence: the question this guide answers.]

## In short

- [The three to five rules most readers need.]

## [Topic heading]

### [Subtopic]

- [One fact per bullet.]

## Related

- [One link per bullet.]
```

---

## 8. WRITING RULES

### Structure

- Open with one sentence, then the picture, then the facts.
- Start every section with its list or table. Add one short paragraph before it only when the list needs it.
- Split a list of more than 8 bullets by `###` headings.
- Use a table when every row answers the same questions. Use bullets for rules.
- Never start a paragraph with a bold label. Write a heading.
- Leave out headings below `###`.

### Sentences

- Write short sentences with one idea each.
- Use the everyday word. Keep a Swift name only where the reader needs it, in code.
- Name the size and the token role in the same bullet, such as "`cornerSmall`, 6 points".
- Use no em dash, no semicolon and no comma before the last "and" of a list.

### Limits

| Element | Usually | Ceiling |
|---|---|---|
| Opening sentence | 12 words | 22 words |
| Paragraph | 1 sentence | 2 sentences and 40 words |
| Sentence | 10 words | 22 words |
| Bullet | 1 sentence | 2 sentences and 35 words |
| Table cell | A phrase | 25 words |
| Bullets under one heading | 3 to 6 | 8 |

### Keep

- Every rule that changes what a designer or an engineer does.
- Every size, role, key and spoken word that the code still has.
- The reason behind a rule that looks odd.

### Leave out

- History, packets, dates and names of people.
- A fact that a generated table on the same page already shows.
- The same fact twice. Give it to the section whose job it is.
- Colours or sizes of another part. Link that part.

---

## 9. CHECK

Run these from the repository root.

```bash
python3 app/design-system/scripts/component-pages.py --apply
python3 app/design-system/scripts/component-pages.py --check
python3 app/design-system/scripts/check-readme-shape.py
```

- The first command fills the generated blocks and makes the links.
- The second prints `issues 0` twice, once for links and once for blocks.
- The third names each file, line and rule. Give it a path to check one file.

Then read the page once as a designer. The check cannot judge if a fact is true or clear.
