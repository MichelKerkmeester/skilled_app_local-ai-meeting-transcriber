#### Search field

The bare search field behind a magnifying glass with a clear button and Escape handling. Tier 1, a single component. Follows Raycast's search field.

**Anatomy.** A bare `transcriberField` with a magnifying glass, the query text and a clear button while text is present. Focus shows only the caret.

**Variants and sizes.** No variant axis. `onSubmit`, `onTab` and `onEmptyEscape` customize keys. One height from the list search bar.

**States.** Rest, focused and filled. The clear button appears while the field holds text. Escape clears first and releases the keyboard second.

**Keyboard and accessibility.** Native text field semantics. The placeholder or label names the field. The clear button reads Clear search. Input method composition is respected before Escape and list keys.

**Usage.**

- Use it inside `TranscriberSearchBar` or alone in a floating panel or sheet.
- Use `transcriberField` for a non-search field.

Swift: `TranscriberSearchField(_:text:isFocused:accessibilityLabel:accessibilityIdentifier:onSubmit:onTab:onEmptyEscape:)` in `design-system/molecules/transcriber-search-bar.swift`.

---

## Gallery

![Search field gallery](../../../assets/screenshots/components/dark/search-field.png)

## Source

- [`transcriber-search-bar.swift`](../../../transcriber-native/sources/transcriber-native-app/design-system/molecules/transcriber-search-bar.swift)
