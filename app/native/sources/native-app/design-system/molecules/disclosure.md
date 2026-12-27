# Disclosure

Progressive disclosure for tool activity, provider summaries or sources. Tier 1, a single molecule. It does not invent reasoning or infer execution state.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `title` | `String` | - | The title shown. | init |
| `icon` | `TranscriberPhosphorName?` | `nil` | The glyph the part draws. | init |
| `initiallyExpanded` | `Bool` | `false` | Whether the part starts expanded. | init |
| `metric` | `((CGFloat) -> CGFloat)?` | `nil` | A page passes its own scale, such as `{ rem($0) }`, and gets the 28 point page row. Nil keeps the chat theme's lengths and the row of a chat disclosure. | init |
| `content` | `() -> Content` | - | The content the caller supplies. | init |
<!-- component-pages:properties:end -->

**Anatomy.** A `trigger` slot with an optional 14 point Phosphor icon and a 12 point medium title in muted ink, a trailing caret that rotates 180 degrees when open, and a `content` slot drawn below with 8 points of top padding. A chat disclosure's row is at least 24 points high.

**Variants and sizes.** Two row heights. A chat row is 24 points high when `metric` is nil. A page row is 28 points high when a page passes a metric such as `{ rem($0) }`, the regular control size height. `initiallyExpanded` sets the starting state and the icon is optional.

**States.** Collapsed and expanded. Hover brightens the title and caret to `textPrimary`. Keyboard focus draws the shared inside ring. The caret rotates and the content appears. The trigger announces `Expanded` or `Collapsed` as its accessibility value.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The trigger is a plain button with the shared focus ring, operable with Space and Return, and carries the expanded value for VoiceOver.

**Usage.**

- Use `TranscriberDisclosure` for host-supplied progressive disclosure with no execution state of its own.
- Use `TranscriberTool` or `TranscriberReasoning` when the disclosure carries a tool invocation or a provider summary.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/meeting-chat-citation-view.swift`: Meeting chat citation screen, 1 mention.
- `app/native/sources/native-app/meeting-chat-view.swift`: Meeting chat screen, 3 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Disclosure gallery](../../../../../assets/screenshots/components/dark/disclosure.png)

Swift: `TranscriberDisclosure(title:icon:initiallyExpanded:metric:content:)` in `design-system/molecules/disclosure.swift`.

## Source

- [`disclosure.swift`](disclosure.swift)
