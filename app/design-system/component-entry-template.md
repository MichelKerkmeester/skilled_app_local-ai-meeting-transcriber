# Component entry template

Every shared component in `components.json` gets one page beside its Swift file in `app/native/sources/native-app/design-system/<tier>/`, named by its slug. The Badge page there is the worked example.

The hand written parts are the designer's. They are written without Swift first, so a designer can read and change them, and a change to them is a design change the code then follows. The Properties, Tokens and Where it is used blocks are generated between markers by `scripts/component-pages.py`: never edit inside a marker by hand, and run the script after a change instead. A changed part changes its page in the same commit, with a changelog entry.

Before writing a new page, read the component's counterpart in Untitled UI first, then shadcn/ui, Radix Primitives, React Aria or Base UI where Untitled UI has none. Take its anatomy, states, keyboard and accessibility contract and how its API is split into parts. Never take its colours, type or spacing: those stay the app's own roles from `styles/mapping.md`. Name the reference in the page.

Copy the block below, replace each bracketed line and delete any line that does not apply. The gallery picture link follows the `gallery` field of the manifest, not the slug.

```markdown
# [Component name, as in components.json]

[One sentence: what it is for. Then the tier: "Tier 1, a single component." or "Tier 2, a behaviour model and a Root with named slots." Then the reference it follows, such as "Follows Untitled UI's Badge."]

## Properties

<!-- component-pages:properties:start -->
<!-- component-pages:properties:end -->

**Anatomy.** [The slots in drawing order, with the same names as the `slots` list in components.json, which are also the Figma layer names. For each slot: what it holds, whether it is optional, and the token roles it draws with.]

**Variants and sizes.** [Each axis by its property name with its values, the same values as components.json, which are the Figma variant property values. Say what each value changes, in token roles. Name the sizes, or say there is one size and why.]

**States.** [Each state the component draws: rest, hover, focused, pressed, selected, disabled, open or invalid. Say what changes in each, in token roles, and name the states it never takes.]

## Tokens

<!-- component-pages:tokens:start -->
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** [The WAI-ARIA pattern it maps to, or "none, static content". Each key and what it does. What VoiceOver reads, in order, and what it never reads. Where meaning could rest on a hue alone, what carries it instead.]

**Usage.** [When to use it. When to use another component instead, by name. One rule per line.]

## Where it is used

<!-- component-pages:where-used:start -->
<!-- component-pages:where-used:end -->

## Gallery

![[Component name] gallery](../../../../../assets/screenshots/components/dark/[gallery].png)

Swift: `[SwiftType(arguments:)]` in `[file.swift]`.

## Source

- [file.swift](file.swift)
```

After the blocks stand, run `python3 app/design-system/scripts/component-pages.py --apply` from the repository root, then the same command with `--check` instead of `--apply`. The check prints `issues 0` when every block is current.
