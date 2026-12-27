# Design system root

One Swift file stands at the root today. Everything else lives in a tier folder.

- [Atoms](atoms/README.md): the smallest parts.
- [Molecules](molecules/README.md): parts made of atoms.
- [Organisms](organisms/README.md): the parts a page places whole.
- [Tokens](tokens/README.md): every value they draw with.

The system reference for the whole design system stands at [`app/design-system/README.md`](../../../../design-system/README.md). Each component page stands beside its Swift file in its tier folder and is listed by that folder README.

## Helpers without a page

- `components-screen.swift`: `ComponentsScreen`, the gallery screen that lists every part, shown from the app delegate. No page of its own: it is the screen that shows the parts, not a part a designer places.
