# Limited glass button prototype

The question this guide answers: where the native floating glass button style may be used.

## In short

- `TranscriberFloatingGlassButtonStyle` applies native regular glass on macOS 26 and later.
- No screen uses it today. The sidebar collapse button draws `SidebarRowButtonStyle`.
- The limited style stays a prototype until native validation supports wider use.

## Rules

### Use

- Use it only for the small number of floating navigation affordances the prototype names.
- Use `TranscriberButtonStyle` or `TranscriberIconButtonStyle` everywhere else.
- A navigation control that takes the style keeps its dimensions, label bounds, actions and keyboard focus ring.
- There is no glass on reading surfaces, list rows or the expanded native chat editor.
- Never layer the solid button bevel or a custom blur behind native glass.

### Fallbacks and limits

- Reduced Transparency, Increase Contrast, disabled controls and macOS before 26 use the solid raised style.
- Reduce Motion disables interactive glass reactions while keeping an immediate pressed fill.
- A glass control does not morph into other surfaces. Glass controls near each other share a `GlassEffectContainer`.
- The chat composer still opens with Command-J as a raised floating panel over the action bar with a solid input surface.

## Related

- [Recording](../recording/README.md)
- [Floating glass button](../../components/atoms/floating-glass-button/README.md)
