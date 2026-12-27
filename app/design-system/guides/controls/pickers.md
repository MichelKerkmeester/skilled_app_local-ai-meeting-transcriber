# Pickers, steps and side panels

The Menu panel used as a picker, with its slider and side panel parts.

## In short

- The shared Menu panel is the app's picker.
- A model picker uses a grouped list with a field and an optional detail page.
- A stepped slider holds named steps and can stay unset.
- A side panel docks beside a wide surface or floats over a narrow one.

## Picker

- The shared Menu panel follows Untitled UI's select with a combobox.
- The chat model picker is its first use.
- The visual reference is the Model Picker and Side Panel entry in [design-system.html](../../design-system.html).

### Trigger

- `TranscriberMenuTrigger` anchors the panel to a `TranscriberMenuChipLabel`, `TranscriberMenuFieldLabel` or `TranscriberMenuIconLabel`.
- The chat uses the 16 point chip, a control-height field and a 24 point plus.
- The registration owns the open callback for pointer and keyboard activation.

### Grouped list with a field

- `TranscriberActionPanel` in [action-panel.swift](../../../native/sources/native-app/design-system/organisms/action-panel.swift) takes a prompt, sections and an optional key footer inside the height limit.
- The picker uses `TranscriberListMetrics.pickerPanelWidth`, 420 points, from [list-row.swift](../../../native/sources/native-app/design-system/molecules/list-row.swift).
- Each `TranscriberAction` can add search terms and up to two neutral badges.
- The model search includes the provider and model ID.

### Second command and detail page

- Command-Return runs the alternate command of the highlighted row.
- With an empty query, Right opens a row's detail page and Left returns to the highlighted row.
- While typing, those arrows move the caret.
- Escape backs out of a page before it closes the menu.
- A page may be a row's detail or a child section list.

## Stepped slider

- `TranscriberSteppedSlider` takes named steps, a selection, an unset title and a disabled reason.
- Its 24 point target holds the shared `TranscriberSliderTrack`.
- The track is 4 points high, with a mark per step, a `textSecondary` fill and a 14 point thumb.
- Provider default is a real unset state with a hollow thumb.
- The chat inspector shows the slider only under Custom.
- Endpoint labels use `textSecondary` ink.
- A disabled slider shows its `disabledReason` under the track.
- Left and Right step, Home and End jump to the ends, and VoiceOver adjusts it.

## Side panel

- `TranscriberSidePanel` takes a title, close label and action, an optional badge such as This chat and an optional Escape key cap. It takes the docking state, the content and the footer.
- The part lives in [side-panel.swift](../../../native/sources/native-app/design-system/organisms/side-panel.swift).
- It takes the width its host offers.
- The chat inspector uses 284 to 344 points, with a 44 point header and footer.
- Only the raised overlay background casts a shadow over the light chat scrim.
- `ChatSettingsInspector` supplies the form and actions.
- Its host docks from 988 points, where 268 points of history, 420 points of reading and a 300 point panel fit.
- It orders Escape after find, so a nested search or menu dismisses first.

### Picker references

- Menu trigger: [Untitled UI Select](https://www.untitledui.com/react/components/select) supplies the icon, value and chevron in the field and chip. [React Aria Menu](https://react-aria.adobe.com/Menu) supplies the named trigger, its open and disabled states and keyboard activation.
- Space or Return opens the list. The icon variant gives the composer plus a full square target and a spoken name.
- Menu panel and picker: [Untitled UI Dropdowns](https://www.untitledui.com/react/components/dropdowns) supplies the filter, groups, rows and selected indicator.
- [React Aria ComboBox](https://react-aria.adobe.com/ComboBox) keeps focus in the named field while Up and Down move the highlight.
- Return chooses and Escape dismisses. VoiceOver gets the current value and capability hints.
- Stepped slider: [Untitled UI Sliders](https://www.untitledui.com/react/components/sliders) supplies the label, value, track, fill and thumb.
- [React Aria Slider](https://react-aria.adobe.com/Slider) gives arrow steps, Home and End, focus and disabled states and a readable adjustable value.

### Panel references

- Side panel: [Untitled UI Drawers](https://www.untitledui.com/react/components/drawers) supplies the heading, close control, scrollable content and action footer.
- [Radix Dialog](https://www.radix-ui.com/primitives/docs/components/dialog) gives the accessible title, named close button and Escape. Both docked and overlay presentations stay non-modal.
- Composer and instructions: [Untitled UI Textareas](https://www.untitledui.com/react/components/textareas) supplies the label, hint, empty prompt and focus border.
- [React Aria TextField](https://react-aria.adobe.com/TextField) keeps a spoken label when the prompt disappears. Native editing keys stay with the editor.
- Command-Return sends. Return chooses a visible suggestion or inserts a new line.

## Related

- [Controls](../controls.md)
- [Action panel page](../../components/organisms/action-panel/README.md)
- [Stepped slider page](../../components/molecules/stepped-slider/README.md)
- [Side panel page](../../components/organisms/side-panel/README.md)
