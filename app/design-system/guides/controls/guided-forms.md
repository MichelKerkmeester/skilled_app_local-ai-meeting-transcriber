# Guided forms

One editing column where each block is named for what it does.

## In short

- A guided form edits one item through named blocks in one column.
- Each block says what it does and gives one line of help.
- Untitled UI leads the anatomy and React Aria fills in the keys.
- Every value is a theme role or a `rem` step.

## Guided stack

- A page that edits one item through several blocks of text reads as a guided stack.
- A meeting template's instructions and output layout are one example.
- The rules are stated once where they apply.
- The shared parts live in [form-parts.swift](../../../native/sources/native-app/design-system/molecules/form-parts.swift).
- The menu trigger lives in [item-context-menu.swift](../../../native/sources/native-app/design-system/organisms/item-context-menu.swift).
- The visual reference is the Guided Form entry in [design-system.html](../../design-system.html).
- Anatomy, states and keys translate into theme roles and `rem` steps, never copied web styling.

### Column

- The stack sits against the sidebar like the other library lists.
- Its editing column caps at `editorColumnMaxWidth`, 760 points, rather than centring in the wide cap.
- Beside a list, the detail starts on the line of the list's first section heading.
- That line is `TranscriberListSectionHeader.topInset` plus the list's own inset, so both columns share a top edge.

## Section header

- `TranscriberFormSectionHeader` sets the title in `headline` `textPrimary` and makes it a VoiceOver heading.
- An optional neutral tag sits beside the title, such as "Optional".
- A short caption in the metadata size and `textTertiary` follows the title.
- One help line in `caption` `textSecondary` sits under the title, with an optional trailing control.
- The help line may change with the state it explains, as the layout help does once a layout is set.
- The heading trait lets the VoiceOver rotor walk a long form block by block.
- The neutral tag stands in place of the required asterisk of the reference.
- It has no keys of its own.

## Callout

- `TranscriberCallout` holds a 14 point `glyphSmall` glyph, a message in `caption` `textSecondary` and up to two actions under the message.
- The glyph sits in a 16 point `glyphMedium` frame.
- Lead words may be semibold `textPrimary` through `TranscriberCallout.lead`.
- It sits on `backgroundRaised` with a 1 point `surfaceBorder` edge at `cornerMedium`.
- Two tones, `info` and `suggestion`, change only the glyph.
- A callout explains or offers and never carries a state hue, as a card does not.
- It is read in place as text and never posted as an announcement, as an inline alert is.
- The dismiss button of the reference is left out because a callout explains a lasting rule.

## Insert tag group

- `TranscriberTagGroup` with `TranscriberInsertTag` puts a token at the caret.
- The group title sits in the metadata ink and `textTertiary`.
- A tag is the neutral badge's weight in fixed pitch on `surfacePrimary` with a 1 point `surfaceBorder` edge at `cornerSmall`.
- A tag is 22 points high through `compactControlHeight`. It takes `backgroundHover` under the pointer and may carry a 14 point leading glyph that says who fills it.
- Tags are not removable or selectable.
- Each tag is a button, so Tab reaches it, Space runs it and VoiceOver reads "Insert {{date}}".
- When the editor does not hold the caret, the token goes on its own line at the end.

## Popover title

- `TranscriberPopoverTitle` is the heading of a popover that holds a picker, such as the Templates icon grid.
- It sets the title in `captionMedium` `textPrimary` with an optional detail in `caption` `textTertiary`.
- VoiceOver hears the title as a heading first, so it says what opened.

## Menu button

- `TranscriberMenuButton` is a quiet button with the title in 12 point medium and a 12 point `caretDown` chevron.
- It opens the Menu panel anchored under itself on a click, Return, Space or Down Arrow.
- It is the app's own dropdown where a SwiftUI `Menu` would draw a native pop-up.
- It shares the anchored presenter, filter, keys and VoiceOver of the item context menu.
- `TranscriberMenuTrigger` is the same trigger around any label, such as a value chip, a 24 point icon or a settings row.
- VoiceOver reads the title and "Opens a menu".
- Return or Space opens the panel, the arrows move, Return runs and Escape closes.
Need 7 bullets now okay.

## Text area

- `TranscriberTextAreaChrome`, applied with `transcriberTextArea(isFocused:isInvalid:)`, draws the well of a multi-line editor.
- The same well holds a preview or a read-only copy shown in place of an editor.
- The well takes a `backgroundRaised` fill at `cornerMedium` by default.
- A host whose surface already draws raised passes its own fill.
- It draws the `TranscriberFieldStyle` edge, so it reads as the same kind of box as a one-line field.
- At rest it draws the resting `borderStrong` edge, focused the shared `accentText` ring and invalid the `destructiveText` edge.
- A read-only text keeps the editor's type and well, as a Templates starter does. It reads as the template a duplicate opens.
- The native text view keeps typing, undo, dictation and input methods, because platform behaviour comes first.

## References

- Section header: Untitled UI's [input label and hint text](https://www.untitledui.com/react/components/inputs) and [section headers](https://www.untitledui.com/react/components/section-headers).
- Callout: Untitled UI's [Alert](https://www.untitledui.com/react/components/alerts).
- Insert tag group: Untitled UI's [Tags](https://www.untitledui.com/react/components/tags) and React Aria's [TagGroup](https://react-spectrum.adobe.com/react-aria/TagGroup.html).
- Popover title: React Aria's [Popover](https://react-spectrum.adobe.com/react-aria/Popover.html) and [Dialog](https://react-spectrum.adobe.com/react-aria/Dialog.html).
- Menu button: Untitled UI's [Dropdown](https://www.untitledui.com/react/components/dropdowns) and React Aria's [MenuTrigger](https://react-spectrum.adobe.com/react-aria/Menu.html).
- Text area: Untitled UI's [Textarea](https://www.untitledui.com/react/components/textareas).

## Related

- [Controls](../controls.md)
- [Form section header page](../../components/molecules/form-section-header/README.md)
- [Callout page](../../components/molecules/callout/README.md)
- [Tag group page](../../components/molecules/tag-group/README.md)
- [Text area page](../../components/molecules/text-area/README.md)
