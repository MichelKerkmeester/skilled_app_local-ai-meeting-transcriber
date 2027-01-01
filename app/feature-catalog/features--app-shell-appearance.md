---
title: "Skilled Transcriber app: APP SHELL"
description: "Feature catalog for the APP SHELL category of the app skill."
version: 1.1.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "theme and appearance"
  - "dark only"
  - "raycast style"
  - "neutral accent"
  - "inter font"
  - "dark mode"
  - "keyboard focus ring"
  - "focus ring after mouse click"
  - "focus modality"
  - "stuck focus ring"
  - "sound effects"
  - "dictation sounds"
  - "model ready sound"
  - "overlay sounds"
  - "music pause"
  - "phosphor icons"
  - "app icons"
  - "icon system"
  - "glyph tokens"
  - "composed badge"
---

# Skilled Transcriber app: APP SHELL

## Theme and appearance

TranscriberTheme holds the colors, fonts and spacing the screens draw from: one achromatic Dark palette, a neutral Mist accent and Inter, all taken from the Raycast Style Reference. The Appearance pane adds the overlay theme picker, whose themes resolve every chrome colour through the same roles and may use their own palette only inside overlay artwork.

TranscriberTheme holds the colors, fonts and spacing that the screens draw from, in one Dark palette taken from the Raycast Style Reference. Controls are neutral: primary buttons rest on `surfaceSelected` with `textPrimary` labels and a `borderStrong` edge, and selection marks, links and focus are white or gray. A switch that is on turns green, because on is a state. Color marks meaning only, such as recording, a status or a destructive action. Text is set in the bundled Inter.

A user meets it on every screen. The "Appearance" pane of the "Settings" screen offers the overlay theme picker in its Themes section, with designed, minimal and imported themes drawn behind a per-theme artwork flag, while the chrome keeps the design roles and no accent or light theme choice exists.

### How It Works

`TranscriberTheme` declares named roles instead of raw colors. Every background, surface, text, semantic and radius role is one fixed Dark value, taken from the Raycast Style Reference in `design-system/styles/raycast/`. The surfaces are Raycast's ladder tinted warm, from the window `#0B0908` and the page `#0F0D0B`, which the sidebar shares, to the selected row `#26221F`, and sheets, floating cards, panels and the floating composer paint the same steps; `design-system/styles/mapping.md` maps each token to its role and records the contrast.

`TranscriberAccentPalette` derives `accent`, `onAccent` and `accentText` once from Mist `#E6E6E6`, with Iron `#454647` labels on the marks; every switch draws through `TranscriberSwitchStyle` (`.toggleStyle(.transcriberSwitch)`), whose on track is `toggleAccent`, Success Green `#59D499`, while an off switch keeps its gray track. The Timeline statline uses its compact size. Coral `#FF6363` marks recording, live state and destructive actions, and amber, green and blue mark status only; `mapping.md` lists every color with its role. `AppFonts` registers the six bundled Inter faces with tabular figures, and `TranscriberTheme` builds every text font from them. `applyAppThemeAppearance` sets `NSApp.appearance` to `TranscriberTheme.appKitAppearanceName`, which is `.darkAqua`, so windows, panels, native controls and AppKit chrome stay dark whatever macOS draws.

The theme is split into three tiers: `TranscriberPalette` holds the raw values, `TranscriberTheme` names what each one means, and a component's own metrics enum holds its local sizes. A screen reads the semantic roles only, and a raw hex value is written once, in the palette. The semantic tier also names the pane title, the regular and compact control heights, a hairline and three icon sizes, all carrying the values the screens already draw.

The overlay theme engine adds designed, minimal and user themes on our dark-only role map. `OverlayThemeCatalog` and `OverlayThemeLibrary` store the selected theme id and the user's `.veiltheme` imports locally under UserDefaults, with no network call. `OverlayThemeChrome` resolves every theme colour role to one of the `TranscriberTheme` roles documented in the theme role table of `mapping.md`, while `OverlayThemeArtwork` may paint the theme's own colours only behind the theme's `artworkUsesThemeColours` flag. `ThemeSharing` reads and writes `.veiltheme` files and `veil://theme` links, clamps hostile values and refuses light themes. An unknown enum value in an imported style, such as an unported font or entrance, falls back to its default instead of making the whole file unreadable, and the importer checks the 4 MB limit before reading the file into memory. The Appearance page lists the tiers with artwork thumbnails, applies a theme and names each theme in its delete button's accessibility label. The Themes section also offers an Overlay artwork quality choice that stores the full, reduced or static tier. `ThemeFonts` registers the six bundled Veil display faces beside their OFL texts. The Meeting now overlay reads the selected theme to draw its animated or Metal shader background, its composition layout and its urgency motion behind the card, cleanly across every display and on the design roles for every control, with the moving artwork only on the key panel. The stored quality tier reaches the background, the urgency layer, the urgency glow and the shader scale controller, so the static tier holds every artwork layer still.

`design-system/tokens/tokens.json` publishes these tokens for design tools in the W3C design tokens format, as the three Figma variable collections Primitives, Roles and Metrics at actual size. Swift stays the source, and `DesignTokenExportTests` fails when the file and the theme differ. `design-system/components.json` lists every shared component with its tier, its Swift type, the enum axes a designer sees as variant properties, its component page beside its Swift file and its dedicated gallery, and `DesignSystemManifestTests` fails where the code or the docs drift from it or a shared view is missing from it.

The theme also carries the one search highlight background role `searchHighlight`, replacing the earlier private search match pair, the chart roles `chartGrid`, `chartAxisLabel`, `chartCrosshair`, `chartSeries` and the five-step sequential scale `chartSequential1` to `chartSequential5`, the warning notice roles `warningTintRest` and `warningBorder`, and the shared focus ring metrics `focusRingWidth` 2 and `focusRingGap` 2. `TranscriberSearchHighlight` in `native/sources/native-app/design-system/molecules/search-highlight.swift` is the one search highlight, with term extraction, merged ranges, explicit range and attributed content input, and `TranscriberMatchCount` owns the only `1 match` and `N matches` wording. `design-system/DESIGN.md` is the canonical app style reference, reachable from the app root through `app/DESIGN.md`. Each component has one slug page beside its Swift file in its design-system tier folder, with its dedicated gallery PNG, and the extended `DesignSystemCatalogTests` enforces the pages, links, image decode, headings and rejection fixtures, while `ComponentPagesTests` enforces the generated blocks.

A configuration that still holds `dark_mode`, `follow_system_appearance` or `ultra_dark_appearance` loads without error, keeps every other setting and is written back without those keys. A configuration that still names one of the removed accent presets under `recording_color_hex` loads the same way and is written back without that key.

### Implementation

| File | Layer | Role |
|---|---|---|
| `design-system/DESIGN.md` | Shared | Canonical app style reference: token tiers, type scale, spacing, radii, motion including the bklit chart motion values, component tiers, the shared search highlight and the review contract |
| `native/sources/native-app/design-system/molecules/search-highlight.swift` | Shared | TranscriberSearchHighlight and TranscriberSearchHighlightLogic: the one shared search highlight with plain query, explicit range and attributed content input |
| `native/sources/native-app/design-system/molecules/search-bar.swift` | Shared | TranscriberMatchCount owns the one match count wording and the bare search field |
| `native/sources/native-app/design-system/tokens/palette.swift` | Shared | TranscriberPalette holds the raw values: the warm surface ladder, the neutral grays, Mist, the join segment, the four status hues and the dark ink |
| `native/sources/native-app/design-system/tokens/theme.swift` | Shared | TranscriberTheme names what each primitive means: the fixed Dark color, type, spacing, radius, control-height and icon roles, the neutral accent and the status colors; `appKitAppearanceName` is `.darkAqua` |
| `native/sources/native-app/page-layout.swift` | Shared | PageTitle, transcriberPage and PageHeader draw the shared page column and its heading |
| `design-system/styles/mapping.md` | Shared | Maps each Raycast Style Reference token to its one Dark theme role and records the contrast |
| `design-system/tokens/tokens.json` | Shared | The theme's primitives, roles and metrics exported in the W3C design tokens format, laid out as Figma variable collections |
| `design-system/components.json` | Shared | The component manifest: every shared component with its tier, Swift type, variant axes, slots and documentation anchors |
| `native/sources/native-app/design-system/atoms/switch-style.swift` | Shared | line 20: TranscriberSwitchStyle draws every switch, the native switch with a Success Green on track and a compact hand-drawn size for the Timeline statline |
| `native/sources/native-app/accent-palette.swift` | Shared | line 46: TranscriberAccentPalette derives the accent fill, label and text from Mist |
| `native/sources/native-app/app-fonts.swift` | Shared | line 20: AppFonts registers the bundled Inter faces and turns on tabular figures |
| `native/sources/native-app/dashboard-root-view.swift` | Shared | line 158: DashboardContentLayout pins the sidebar column to its leading edge behind a hairline |
| `native/sources/native-app/controller.swift` | Handler | line 2658: applyAppThemeAppearance sets `NSApp.appearance` to `TranscriberTheme.appKitAppearanceName` |
| `native/sources/native-app/overlay-theme.swift` | Shared | OverlayThemeCatalog, OverlayThemeLibrary and OverlayTheme define the three theme tiers, the role resolution and the local library |
| `native/sources/native-app/overlay-theme-codec.swift` | Shared | ThemeSharing reads and writes `.veiltheme` files and `veil://theme` links and refuses light themes and hostile values |
| `native/sources/native-app/appearance-view.swift` | Shared | AppearanceThemesView lists the theme tiers with artwork thumbnails and applies, imports and exports themes |
| `native/sources/native-app/settings-view.swift` | Handler | settingsSection draws the Appearance pane with its **Menu bar and sounds**, **Recording indicator** and **Themes** sections |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/color-roles-tests.swift` | Automated test | Checks the contrast of accent text and accent fills over the one Dark set of surfaces and tints |
| `native/tests/transcriber-tests/mode-style-tests.swift` | Automated test | Checks every role against the one-column role map, the field edge and the 1.6 times spacing between text steps |
| `native/tests/transcriber-tests/design-token-export-tests.swift` | Automated test | Builds the token file from the resolved theme, fails when the committed `tokens.json` differs and fails when a palette value or theme role is left out of the export |
| `native/tests/transcriber-tests/design-system-manifest-tests.swift` | Automated test | Checks the manifest is well formed, and fails where a Swift type, enum axis or doc anchor differs from it or a shared view is missing from it |
| `native/tests/transcriber-tests/design-system-catalog-tests.swift` | Automated test | Checks every component page beside its Swift file, its five headings, generated blocks, image decode, embedded gallery and source links, actual tier classification and the rejection fixtures |
| `native/tests/transcriber-tests/component-pages-tests.swift` | Automated test | Runs the page generator check, plants a drift of each block kind on invented parts, and checks every folder README lists each Swift file of its folder |
| `native/tests/transcriber-tests/search-highlight-tests.swift` | Automated test | Pins the search highlight foreground, medium weight, background role, matching rules, explicit ranges, attributed content preservation, route parity and match count wording |
| `native/tests/transcriber-tests/dark-only-appearance-tests.swift` | Automated test | Checks that an old config loads as Dark with its other settings and that no setting, picker or voice choice offers another appearance |
| `native/tests/transcriber-tests/neutral-accent-tests.swift` | Automated test | Checks that a config naming an old accent preset loads and saves without it, that no accent setting exists, that the accent roles are gray, that a switch that is on takes Success Green with readable tracks and knobs, and that every switch in the sources goes through `TranscriberSwitchStyle` |
| `native/tests/transcriber-tests/typography-tests.swift` | Automated test | Checks that every weight resolves to a bundled Inter face and that digits keep one width |
| `native/tests/transcriber-tests/overlay-theme-codec-tests.swift` | Automated test | Checks the `.veiltheme` codec round trip, refusal reasons, hostile value cleaning and the local theme library |
| `native/tests/transcriber-tests/overlay-theme-conformance-tests.swift` | Automated test | Checks every theme colour role resolves through the role map, artwork stays behind the theme flag, the Appearance page lists and renders themes, and every bundled font sits beside its OFL text |

### Related

- Origin: fork-changed (mode-style-references)
- [Settings page and panes](features--app-shell-settings.md#settings-page-and-panes) - The screen that holds the Appearance pane
- [Menu bar icon](features--app-shell-menu-bar.md#menu-bar-icon) - The icon setting in the **Menu bar and sounds** section

## Keyboard focus rings

The shared focus modality shows a focus ring only after keyboard navigation moved focus and clears every stuck ring on a pointer press.

A person meets it on every custom control: buttons, icon buttons, player controls, the floating glass button, switches, sliders, menu triggers, tags, sidebar rows, underline tabs, recording indicator rows and the notch instruction controls.

### How It Works

One app-level local event monitor in `TranscriberFocusModality` records whether the last focus movement came from the pointer or the keyboard. A mouse down sets the pointer modality and a keyboard focus key sets keyboard modality. The focus keys are Tab, Return, Space, keypad Enter, the arrows, Home, End, Page Up and Page Down, so typing letters and Command shortcuts leave the modality alone. A launch starts in pointer modality and typing in a text field or editor keeps it there: the monitor ignores typing keys sent to a field editor or text editor, while Tab leaving either editor still arms keyboard focus for the next control. The observable value lives in `TranscriberFocusModality.shared`, installed by `AppDelegate.applicationDidFinishLaunching` before any window opens.

`TranscriberFocusModalityLogic.showsFocusRing` is the single rule every custom ring reads. Forced gallery focus still draws its ring. A real focus draws the ring only when the modality is keyboard. A pointer press therefore hides the ring on every focused control at once, and focus leaving still clears it. Disabled controls never draw it.

The shared person-given focus gate keeps a focusable part from taking the keyboard by itself. A part takes the keyboard only by Tab, by press, by assistive focus or by a code move marked as meant. Only a Tab or Shift-Tab press counts as a Tab arrival, so typing and shortcut page changes hand a stolen focus back.

The shared button chrome behind `TranscriberButtonStyle` and `TranscriberIconButtonStyle`, the player button, the floating glass button, the switch track, the sidebar row and header styles, the popup trigger, the time link, the removable tag, the recording indicator row, the notch instruction buttons, the slider thumb, the dictionary match cell, the sidebar shortcut hint and the Privacy explanation all read the shared rule. The underline and toolbar tab styles each draw their ring in a per-button chrome, and one row draws one ring: the tab button that holds focus takes it, otherwise the selected tab takes it while the row alone holds focus. The arrow keys leave from the focused tab and carry its focus along. macOS gives single tabs focus only while its Keyboard navigation setting is on. The text fields, search bars, inline text cells and the focusable tab containers keep their system focus effect disabled where their own custom focus chrome owns the look.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/design-system/tokens/focus-modality.swift` | Shared | line 29: TranscriberFocusModalityLogic holds the focus ring rule, the responder roles and the keyboard focus keys |
| `native/sources/native-app/design-system/tokens/focus-modality.swift` | Shared | line 100: TranscriberFocusModality observes the local pointer and keyboard event monitor |
| `native/sources/native-app/design-system/atoms/person-given-focus.swift` | Shared | line 135: transcriberPersonGivenFocus gates a part that takes the keyboard only when a person gives it |
| `native/sources/native-app/design-system/tokens/focus-modality.swift` | Shared | line 202: transcriberTabButtonFocus binds a tab button to its row's focus state |
| `native/sources/native-app/app-delegate.swift` | Handler | line 39: TranscriberFocusModality installs the focus modality monitor at launch |
| `native/sources/native-app/design-system/atoms/button-style.swift` | Shared | line 254: showsFocus gates the shared button ring on keyboard navigation |
| `native/sources/native-app/design-system/molecules/underline-tabs.swift` | Shared | line 501: TranscriberUnderlineTabButtonStyle routes each tab through its own focus chrome |
| `native/sources/native-app/design-system/molecules/underline-tabs.swift` | Shared | line 501: TranscriberUnderlineTabButtonStyle rings the focused tab button or the selected tab while the row holds focus |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/design-system-atom-tests.swift` | Automated test | Checks the focus ring rule, event and responder transitions, typing in a field editor and text editor, rendered button, switch, slider, glass, notch, tag and privacy chrome under pointer and keyboard modality, and real focus walking whole underline and toolbar tab rows |
| `native/tests/transcriber-tests/meetings-area-design-tests.swift` | Automated test | Checks the Privacy explanation wording and pure hover or keyboard focus rule |

### Related

- Origin: fork-changed (mode-style-references)
- [Theme and appearance](#theme-and-appearance) - The theme tokens and the shared focus ring metrics
- [Shortcuts screen](features--app-shell-settings.md#shortcuts-screen) - The keyboard shortcuts of the app

## Sound effects

The app plays cue sounds for dictation and model preparation events, and the meeting overlay plays synthesized chimes, Mac system sounds, custom audio files or a Spotify song with an optional music pause and Spotify start.

The app plays cue sounds for dictation and model preparation events.

The user meets the cues during dictation and onboarding. The "Play sound effects" toggle sits in the **Menu bar and sounds** section of the Appearance pane.

The fork adds Veil's overlay sound system beside the recording cues. Opening the meeting overlay can play a choice from None, the theme's own sound, fourteen synthesized chimes, nine Mac system sounds, a custom audio file or a Spotify song. The setting lives in UserDefaults under `sound`, `soundVolume` (default 0.8), `pauseMusic` (default off), `customSoundPath`, `customSoundName` and `spotifyLink`. Nothing plays at launch.

With pause music on, opening the overlay pauses Spotify and Music only when they are already playing, and closing the overlay resumes the apps the overlay paused. With the flag off nothing pauses. The app calls no Veil service and makes no network request for sounds. Automation permission is requested only on first use, never at launch.

### How It Works

`SoundController` plays the system sounds `Tink` for dictation start, `Purr` for the dictation release cue and `Glass` when a model becomes ready. The app calls `prewarmLifecycleSounds` at launch.

`soundEnabled` defaults to true and controls the "Play sound effects" toggle. The controller skips dictation cues when the default output is headphone-like. Dictation cues also wait until no meeting is recording.

The model-ready cue plays through `playModelReady` when an onboarding model finishes preparing. The call passes `soundEnabled` as the gate.

`ChimeSynth` synthesizes the fourteen choice presets and the theme start sounds from additive sine partials into 16-bit mono 44.1 kHz WAV data. `OverlaySounds` names the choices, the system sounds and the special ids and `OverlaySoundSettings` reads the stored keys with the Veil defaults. `OverlaySoundPlayer` resolves a choice through the theme sound lookup and falls back to Glass for a missing custom file, an invalid Spotify link or a missing Spotify app. It plays through an `OverlaySoundOutput`, caches rendered chime data and copies a picked custom file into app support first, removing the previous file and updating the stored path only after the copy succeeds.

`OverlaySoundSession` hooks the meeting overlay open and close edges. Opening plays the chosen sound and pauses music when `pauseMusic` is on, and closing stops the sound, resumes any paused music and cancels the theme's start sound. A reactive theme schedules its short start sound for the meeting start time.

`MusicControl` controls Spotify and Music through `/usr/bin/osascript` on one serial queue behind the `MusicControlling` seam and the `MusicScriptRunning` seam. Every command returns its result to the main actor, so the overlay never waits on a player. `spotifyURI(from:)` normalizes track, album, playlist, artist, episode and show links. `pauseForOverlay` and `resumeAfterOverlay` track which players the overlay paused, and `playSpotify(_:)` starts the chosen Spotify link. `AppleScriptMusicRunner` is the real runner.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/sound-controller.swift` | Handler | line 48: SoundController plays lifecycle cues and prewarms their sounds |
| `native/sources/native-app/controller.swift` | Handler | line 16007: shouldPlayDictationLifecycleSounds gates dictation cues on meeting state and output device |
| `native/sources/native-app/settings-definitions.swift` | Shared | line 148: settingsDefinitions registers the sound toggles |
| `native/sources/native-app/models.swift` | Shared | line 2390: soundEnabled declares the sound setting and its default |
| `native/sources/native-app/settings-view.swift` | Handler | Renders the sound toggle in the Appearance settings section |
| `native/sources/native-app/chime-synth.swift` | Shared | line 9: ChimeSynth synthesizes the chime presets and theme start sounds into WAV data |
| `native/sources/native-app/overlay-sounds.swift` | Handler | line 77: OverlaySounds names the choices, line 28: OverlaySoundSettings reads and stores them, line 220: OverlaySoundPlayer resolves and plays a choice, line 387: OverlaySoundSession hooks the overlay open and close edges |
| `native/sources/native-app/music-control.swift` | Handler | MusicControl pauses and resumes Spotify and Music and starts the Spotify link chosen for the overlay |
| `native/sources/native-app/overlay-theme.swift` | Shared | line 337: ThemeStyle carries the theme sound name in its sound property |
| `native/sources/native-app/design-system/organisms/meeting-now-overlay.swift` | Handler | line 946: MeetingNowOverlay opens the overlay sound session for a single card and closes it when the card leaves |
| `native/sources/native-app/veil-displays.swift` | Shared | VeilDisplays opens one sound for the whole panel set and closes it when the set hides |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/appearance-effects-tests.swift` | Automated test | Covers disabled cues |
| `native/tests/transcriber-tests/overlay-sounds-tests.swift` | Automated test | Checks every chime preset renders audio, the sound choices and custom file persist and play, the theme sound lookup and the overlay music pause flag |
| `native/tests/transcriber-tests/music-control-tests.swift` | Automated test | Checks the Spotify start and the pause and resume state machine through the controller seam |

### Related

- Origin: fork-changed (veil-sounds)
- [Marauder's Map countdown](features--app-shell-menu-bar.md#marauders-map-countdown) - Uses the same sound controller for the countdown clip
- [Settings page and panes](features--app-shell-settings.md#settings-page-and-panes) - Holds the sound toggles
- [Theme and appearance](#theme-and-appearance) - Themes that name their own start and overlay sound
- [Meeting now overlay](features--meeting-detection-meeting-now.md#meeting-now-overlay) - The overlay whose open and close events play the sound and pause music

## Phosphor icons

Every changeable glyph in the app is a generated Phosphor SwiftUI vector: Bold for line glyphs, Fill for state glyphs, Regular for display sizes of 24 points and up, with composed badges on the sixteen weak matches and a read-time translation for stored SF Symbol names.

Skilled Transcriber draws its UI glyphs as Phosphor Icons (the pinned `@phosphor-icons/core` 2.1.1 subset) in the form of generated SwiftUI vectors in the design system atom `phosphor-icon.swift`. There are 200 names in three weights: Bold is the default line weight, Fill marks a state glyph and Regular is kept for display sizes of 24 points and up. Each icon frame is 1.2 times the SF point size it replaces.

A person meets the icons in every menu, list row, toolbar, sidebar row, meeting page, chat surface, settings form, floating indicator and About notice. A stored SF Symbol name in a meeting template, chat skill or the `menu_icon` setting is translated on read and never rewritten. System-owned art stays on the system: the app icon, status bar mark, App Shortcuts symbols, `apple.logo`, other apps' icons, brand logos and native controls.

### How It Works

`app/design-system/scripts/generate_icons.py` reads the checked-in SVGs under `app/design-system/assets/icons/phosphor/{bold,fill,regular}` and writes `app/native/sources/native-app/design-system/atoms/phosphor-icon.swift`. The generator expands SVG arcs and smooth cubic and quadratic segments into SwiftUI `Path` operations and fails on an unsupported element, view box or command. The generated file declares `TranscriberPhosphorName` (200 cases), `TranscriberPhosphorWeight` (`bold`, `fill`, `regular`), `TranscriberPhosphorBadge` (twelve composed badges), `TranscriberPhosphorIcon` and `TranscriberPhosphorShape`. `app/design-system/assets/icons/phosphor/manifest.json` records the package, version and SHA-256 of the 600 files. `TranscriberPhosphorImage` in `phosphor-icon-image.swift` draws a cached template `NSImage` for AppKit surfaces.

The app reads the five semantic glyph roles from `TranscriberTheme`: `glyphMicro` 10, `glyphSmall` 14, `glyphMedium` 16, `glyphLarge` 20 and `glyphDisplay` 32, all through `rem`, plus the fixed weights `glyphWeightLine` (Bold), `glyphWeightState` (Fill) and `glyphWeightDisplay` (Regular). `TranscriberIcon` wraps `TranscriberPhosphorIcon` with a `TranscriberGlyphWeight` axis (`line`, `state`, `display`) and a `TranscriberIconBadge` axis (`none` plus twelve badges). `TranscriberStoredIcon` translates a stored SF Symbol name through `TranscriberGlyphTranslation` (255 names, built from the icon mapping by `specs/system/010-app-fork-improvements/095-phosphor-icons/scripts/generate_translation.py`). A name with no counterpart falls back to the system symbol. A weak match composes the nearest glyph with a small badge at its lower trailing corner: for example `mic.badge.plus` draws a microphone with a plus, `waveform.badge.exclamationmark` a waveform with a warning, and `folder.badge.gearshape` a folder with a gear. `TranscriberGlyphImage` is the AppKit-template helper for literal and stored names, and `MenuBarIconRenderer` keeps its menu bar choices as 18 point template images.

The shared renderers route symbol strings through the translator: `TranscriberActionRow` (`TranscriberAction.symbol`), `TranscriberEmptyState(symbol:)` at the 32 point display weight, `TranscriberTheme.menuLabelSymbol`, the sidebar row helpers, `TranscriberBadge` and `TranscriberListRow`. The legacy `iconSmall`, `iconMedium` and `iconLarge` tokens are retired. `UIPolishConventionTests` fails on a new `Image(systemName:)` or `NSImage(systemSymbolName:)` outside the allowlist (App Shortcuts, `apple.logo` and the translator fallback). Lucide artwork, its licence file and its notices were removed in the same change.

The licence is MIT, `Copyright (c) 2023 Phosphor Icons`, read from the pinned package. The verbatim text ships at `app/native/sources/native-app/resources/licenses/Phosphor-Icons-MIT.txt`, with entries in `about-acknowledgements.swift`, `THIRD-PARTY-NOTICES` and `app/NOTICE`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/design-system/atoms/phosphor-icon.swift` | Generated | line 13: TranscriberPhosphorName lists the 200 generated Phosphor cases |
| `native/sources/native-app/design-system/atoms/phosphor-icon.swift` | Generated | line 219: TranscriberPhosphorWeight names the Bold, Fill and Regular weights |
| `native/sources/native-app/design-system/atoms/phosphor-icon.swift` | Generated | line 227: TranscriberPhosphorBadge names the twelve composed corner badges |
| `native/sources/native-app/design-system/atoms/phosphor-icon.swift` | Generated | line 263: TranscriberPhosphorIcon draws a Phosphor glyph with a weight and an optional badge |
| `native/sources/native-app/design-system/atoms/phosphor-icon.swift` | Generated | line 391: TranscriberPhosphorShape fills the generated 256 unit path for each name and weight |
| `native/sources/native-app/design-system/atoms/phosphor-icon-image.swift` | Shared | line 11: TranscriberPhosphorImage caches a template NSImage of a Phosphor glyph for AppKit |
| `design-system/scripts/generate_icons.py` | Script | line 8: artwork converts one Phosphor SVG path to SwiftUI path calls |
| `design-system/scripts/generate_icons.py` | Script | line 341: main writes phosphor-icon.swift from the pinned upstream subset |
| `native/sources/native-app/design-system/atoms/icon.swift` | Shared | line 10: TranscriberGlyphWeight names the line, state and display weights |
| `native/sources/native-app/design-system/atoms/icon.swift` | Shared | line 25: TranscriberIconBadge names none plus the twelve composed badges |
| `native/sources/native-app/design-system/atoms/icon.swift` | Shared | line 64: TranscriberIcon draws a literal Phosphor glyph at a glyph token size |
| `native/sources/native-app/design-system/atoms/icon.swift` | Shared | line 112: TranscriberStoredIcon translates a stored SF name on read with an SF fallback |
| `native/sources/native-app/design-system/atoms/icon.swift` | Shared | line 145: TranscriberGlyphImage returns a template NSImage for literal and stored names |
| `native/sources/native-app/glyph-translation.swift` | Shared | line 8: TranscriberGlyphDescriptor holds the translated name, weight and badge |
| `native/sources/native-app/glyph-translation.swift` | Shared | line 24: TranscriberGlyphTranslation maps 255 SF names to their Phosphor descriptors |
| `native/sources/native-app/design-system/tokens/theme.swift` | Shared | line 241: glyphMicro starts the five Phosphor glyph size roles |
| `native/sources/native-app/design-system/tokens/theme.swift` | Shared | line 251: glyphWeightLine starts the three fixed glyph weights |
| `native/sources/native-app/design-system/molecules/empty-state.swift` | Shared | line 8: TranscriberEmptyState draws its symbol at the display glyph through the translator |
| `native/sources/native-app/design-system/organisms/action-panel.swift` | Shared | line 1408: TranscriberActionRow routes TranscriberAction.symbol through TranscriberStoredIcon |
| `native/sources/native-app/menu-bar-icon-renderer.swift` | Shared | line 9: MenuBarIconRenderer.make translates the stored menu bar choice to an 18 point template |
| `native/sources/native-app/about-acknowledgements.swift` | Shared | line 38: AboutAcknowledgement lists Phosphor Icons with its MIT notice |
| `native/sources/native-app/design-system/organisms/sidebar-view.swift` | Handler | line 1498: TranscriberStoredIcon draws the sidebar row glyph for its icon string |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/phosphor-icon-tests.swift` | Automated test | Checks the glyph tokens, the 255-row translation table, the 16 badged weak matches, the weight rules, the menu bar choices, the 200 generated cases and the pinned manifest |
| `native/tests/transcriber-tests/ui-polish-convention-tests.swift` | Automated test | Bans a new Image(systemName:) or NSImage(systemSymbolName:) outside App Shortcuts, apple.logo and the translator fallback |
| `native/tests/transcriber-tests/icon-geometry-tests.swift` | Automated test | Checks geometry of every name in each weight, badge bounds, the manifest hashes and that every Phosphor name resolves |
| `native/tests/transcriber-tests/about-acknowledgements-tests.swift` | Automated test | Checks the Phosphor notice path and the third-party notice parity |
| `native/tests/transcriber-tests/design-token-export-tests.swift` | Automated test | Checks the glyph size tokens in the design token export |

### Related

- Origin: fork-added (phosphor-icons)
- [Theme and appearance](#theme-and-appearance) - Theme tokens and appearance
- [About screen](features--app-shell-about.md#about-screen) - About notices and acknowledgements
- [Settings page and panes](features--app-shell-settings.md#settings-page-and-panes) - Settings page toolbar tab glyphs
