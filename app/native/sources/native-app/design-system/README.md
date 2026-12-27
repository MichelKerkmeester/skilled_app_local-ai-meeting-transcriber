# Design system root

One Swift file stands at the root today. Everything else lives in a tier folder: [atoms](atoms/README.md) for the smallest parts, [molecules](molecules/README.md) for parts made of atoms, [organisms](organisms/README.md) for the parts a page places whole, and [tokens](tokens/README.md) for every value they draw with.

The system reference for the whole design system stands at [`app/design-system/README.md`](../../../../design-system/README.md). Each component page stands beside its Swift file in its tier folder and is listed by that folder README.

## Helpers without a page

- `components-screen.swift`: `ComponentsScreen`, the gallery screen that lists every part, shown from the app delegate. No page of its own: it is the screen that shows the parts, not a part a designer places.
