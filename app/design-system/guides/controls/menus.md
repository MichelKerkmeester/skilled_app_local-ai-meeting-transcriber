# Menus

The one Menu panel that draws every menu, pop-up, pull-down, picker list and context menu.

## In short

- One Menu panel family draws every menu in the app.
- Command-K stays in its window.
- Hosted panels float above windows at the pop-up menu level.
- Native dropdowns stay only where the system owns the control.

## Menu panel

- The app's one menu component is the Menu panel.
- It follows Untitled UI's Dropdown and Select parts: Trigger, Content, Item, Group, Label, Separator and Indicator.
- It takes Base UI's menu anatomy, React Aria's Menu keyboard model and Radix Primitives' part vocabulary.
- All of it translates to SwiftUI with the app's tokens.
- Each part has its own page: [Action panel](../../components/organisms/action-panel/README.md), [Pop-up button](../../components/organisms/pop-up-button/README.md), [Pull-down button](../../components/organisms/pull-down-button/README.md), [Menu trigger](../../components/organisms/menu-trigger/README.md), [Context menu](../../components/organisms/context-menu/README.md), [Date field](../../components/organisms/date-field/README.md) and [Calendar](../../components/organisms/calendar/README.md).

### Variants

Four variants share one row model.

| Variant | Shape |
|---|---|
| `commandK` | In its window with a filter |
| `context` | The field opens on the first typed character |
| `list` | Fits its content between 220 and 330 points, with room up to 440 for a long name |
| `listWithField` | 260 points, with a field that also creates |

### Hosting

- A List or Context panel draws in `TranscriberMenuPanelWindow`.
- That is a borderless non-activating panel at the pop-up menu level, so it crosses window edges as a native menu does.
- Command-K stays in its window.
- Every dropdown, picker, chip, pop-up button, pull-down, context menu and status item menu opens one of these variants.
- The macOS menu bar menus stay native. So do the system text editing menu, the save and open panels, `NSAlert` and the share and contact pickers.
- `NativeDropdownGuardTests` holds that boundary and shrinks its allowlist as each conversion lands.

## Related

- [Controls](../controls.md)
- [Action panel](../../components/organisms/action-panel/README.md)
- [Pop-up button](../../components/organisms/pop-up-button/README.md)
- [Date field](../../components/organisms/date-field/README.md)
