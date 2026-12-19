---
title: "Theme and appearance"
description: "TranscriberTheme holds the colors, fonts and spacing the screens draw from: one achromatic Dark palette, a neutral Mist accent and Inter, all taken from the Raycast Style Reference."
trigger_phrases:
  - "theme and appearance"
  - "dark only"
  - "raycast style"
  - "neutral accent"
  - "inter font"
  - "dark mode"
version: 1.1.0.0
---

# Theme and appearance

## 1. OVERVIEW

TranscriberTheme holds the colors, fonts and spacing that the screens draw from, in one Dark palette taken from the Raycast Style Reference. Controls are neutral: primary buttons are Mist with Iron labels, and selection, links and focus are white or gray. A switch that is on turns green, because on is a state. Color marks meaning only, such as recording, a status or a destructive action. Text is set in the bundled Inter.

A user meets it on every screen. The "Appearance" pane of the "Settings" screen has no theme choice and no accent choice.

---

## 2. HOW IT WORKS

`TranscriberTheme` declares named roles instead of raw colors. Every background, surface, text, semantic and radius role is one fixed Dark value, taken from the Raycast Style Reference in `design-system/styles/raycast/`. The surfaces are Raycast's ladder tinted warm, from the window `#0B0908` and the page `#0F0D0B`, which the sidebar shares, to the selected row `#26221F`, and sheets, floating cards, panels and the floating composer paint the same steps; `design-system/styles/mapping.md` maps each token to its role and records the contrast.

`TranscriberAccentPalette` derives `accent`, `onAccent`, `accentText` and the state shades once from Mist `#E6E6E6`, with Iron `#454647` labels; every switch draws through `TranscriberSwitchStyle` (`.toggleStyle(.transcriberSwitch)`), whose on track is `toggleAccent`, Success Green `#59D499`, while an off switch keeps its gray track. The Timeline statline uses its compact size. Coral `#FF6363` marks recording, live state and destructive actions, and amber, green and blue mark status only; `mapping.md` lists every color with its role. `AppFonts` registers the six bundled Inter faces with tabular figures, and `TranscriberTheme` builds every text font from them. `applyAppThemeAppearance` sets `NSApp.appearance` to `TranscriberTheme.appKitAppearanceName`, which is `.darkAqua`, so windows, panels, native controls and AppKit chrome stay dark whatever macOS draws.

The theme is split into three tiers: `TranscriberPalette` holds the raw values, `TranscriberTheme` names what each one means, and a component's own metrics enum holds its local sizes. A screen reads the semantic roles only, and a raw hex value is written once, in the palette. The semantic tier also names the pane title, the regular and compact control heights, a hairline and three icon sizes, all carrying the values the screens already draw.

`design-system/tokens/tokens.json` publishes these tokens for design tools in the W3C design tokens format, as the three Figma variable collections Primitives, Roles and Metrics at actual size. Swift stays the source, and `DesignTokenExportTests` fails when the file and the theme differ. `design-system/components.json` lists every shared component with its tier, its Swift type, the enum axes a designer sees as variant properties and its README and catalogue entries, and `DesignSystemManifestTests` fails where the code or the docs drift from it or a shared view is missing from it.

A configuration that still holds `dark_mode`, `follow_system_appearance` or `ultra_dark_appearance` loads without error, keeps every other setting and is written back without those keys. A configuration that still names one of the removed accent presets under `recording_color_hex` loads the same way and is written back without that key.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `transcriber-native/sources/transcriber-native-app/design-system/tokens/transcriber-palette.swift` | Shared | TranscriberPalette holds the raw values: the warm surface ladder, the neutral grays, Mist, the join segment, the four status hues and the dark ink |
| `transcriber-native/sources/transcriber-native-app/design-system/tokens/transcriber-theme.swift` | Shared | TranscriberTheme names what each primitive means: the fixed Dark color, type, spacing, radius, control-height and icon roles, the neutral accent and the status colors; `appKitAppearanceName` is `.darkAqua` |
| `transcriber-native/sources/transcriber-native-app/transcriber-page-layout.swift` | Shared | PageTitle, transcriberPage and PageHeader draw the shared page column and its heading |
| `design-system/styles/mapping.md` | Shared | Maps each Raycast Style Reference token to its one Dark theme role and records the contrast |
| `design-system/tokens/tokens.json` | Shared | The theme's primitives, roles and metrics exported in the W3C design tokens format, laid out as Figma variable collections |
| `design-system/components.json` | Shared | The component manifest: every shared component with its tier, Swift type, variant axes, slots and documentation anchors |
| `transcriber-native/sources/transcriber-native-app/design-system/atoms/transcriber-switch-style.swift` | Shared | line 19: TranscriberSwitchStyle draws every switch, the native switch with a Success Green on track and a compact hand-drawn size for the Timeline statline |
| `transcriber-native/sources/transcriber-native-app/transcriber-accent-palette.swift` | Shared | line 46: TranscriberAccentPalette derives the accent fill, label, text and state shades from Mist |
| `transcriber-native/sources/transcriber-native-app/app-fonts.swift` | Shared | line 12: AppFonts registers the bundled Inter faces and turns on tabular figures |
| `transcriber-native/sources/transcriber-native-app/dashboard-root-view.swift` | Shared | line 114: DashboardContentLayout pins the sidebar column to its leading edge behind a hairline |
| `transcriber-native/sources/transcriber-native-app/transcriber-controller.swift` | Handler | line 2446: applyAppThemeAppearance sets `NSApp.appearance` to `TranscriberTheme.appKitAppearanceName` |
| `transcriber-native/sources/transcriber-native-app/settings-view.swift` | Handler | line 3277: settingsSection draws the "Appearance" pane with no theme or accent picker |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `transcriber-native/tests/transcriber-tests/transcriber-color-roles-tests.swift` | Automated test | Checks the contrast of accent text and accent fills over the one Dark set of surfaces and tints |
| `transcriber-native/tests/transcriber-tests/transcriber-mode-style-tests.swift` | Automated test | Checks every role against the one-column role map, the field edge and the 1.6 times spacing between text steps |
| `transcriber-native/tests/transcriber-tests/design-token-export-tests.swift` | Automated test | Builds the token file from the resolved theme, fails when the committed `tokens.json` differs and fails when a palette value or theme role is left out of the export |
| `transcriber-native/tests/transcriber-tests/design-system-manifest-tests.swift` | Automated test | Checks the manifest is well formed, and fails where a Swift type, enum axis or doc anchor differs from it or a shared view is missing from it |
| `transcriber-native/tests/transcriber-tests/transcriber-dark-only-appearance-tests.swift` | Automated test | Checks that an old config loads as Dark with its other settings and that no setting, picker or voice choice offers another appearance |
| `transcriber-native/tests/transcriber-tests/transcriber-neutral-accent-tests.swift` | Automated test | Checks that a config naming an old accent preset loads and saves without it, that no accent setting exists, that the accent roles are gray, that a switch that is on takes Success Green with readable tracks and knobs, and that every switch in the sources goes through `TranscriberSwitchStyle` |
| `transcriber-native/tests/transcriber-tests/transcriber-typography-tests.swift` | Automated test | Checks that every weight resolves to a bundled Inter face and that digits keep one width |

---

## 4. SOURCE METADATA

- Group: App shell
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `app-shell/theme.md`
- Origin: fork-changed (mode-style-references)

Related references:
- [settings-window.md](settings-window.md) - The screen that holds the Appearance pane
- [menu-bar-icon.md](menu-bar-icon.md) - The icon setting in the Appearance section
