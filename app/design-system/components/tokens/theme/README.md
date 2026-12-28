# Colours and type of the theme

The semantic colour, type and layout roles every screen and part reads.

![Theme colours and type](./tokens-theme.png)

| Fact | Value |
|---|---|
| Layer | Tokens |
| Swift type | `TranscriberTheme` |
| Code | [`theme.swift`](../../../../native/sources/native-app/design-system/tokens/theme.swift) |

## When to use it

- Pick a colour, space, corner, glyph or font for a screen or part. Start at the [Pick a token table](../../../DESIGN.md).
- Read a semantic role instead of a raw value. The primitives stand in [Primitive colours](../palette/README.md).
- Use the plain steps of [Step values](../step/README.md) through these roles or a component metric.
- Use `TranscriberTheme.fixed` on a surface that keeps actual size, such as the notch or an exported image.

## What it holds

### Surface and text colours

| Name | Use it for |
|---|---|
| `backgroundDeep` | The window behind the columns and the recessed wells set into a page. |
| `backgroundBase` | The page and the sidebar column beside it behind the list hairline. |
| `backgroundRaised` | The action bar, panels, floating cards and input wells. |
| `backgroundHover` | A row or control under the pointer. |
| `surfacePrimary` | The chip, badge and secondary button fill. |
| `surfaceSelected` | The plate of a selected row and the fill of a primary button. |
| `surfaceBorder` | The hairline edge of a card or divider. Increase Contrast draws it as `borderStrong`. |
| `borderStrong` | The edge of a field or check box that must read at 3 to 1. |
| `listHairline` | The rule under a search bar, between columns and above a list action bar. |
| `listBorder` | The edge of a disabled control and the track of a part that is not a control. |
| `textPrimary` | Main text on every surface. |
| `textSecondary` | Secondary text beside primary text. |
| `textTertiary` | Metadata, placeholder words and quiet text. |
| `textPlaceholder` | The prompt inside an empty field. It is `textTertiary`, so there is no fourth gray. |
| `textReading` | Long text a person reads, such as notes and answers. |
| `textRow` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `textSelection` | The plate behind selected text. A fill, never an ink. |

### Accent and state colours

| Name | Use it for |
|---|---|
| `defaultAccent` | The neutral Mist step behind selection marks, tints and links. |
| `accent` | Fills for selection marks, check boxes, progress and played bars. Never the resting face of a button. |
| `onAccent` | Text and glyphs on an accent mark: Iron or white when white contrasts more. |
| `accentText` | Link, sort, selected-item text and meaningful icons. Never a fill. |
| `accentSubtle` | An accent tint at rest behind controls and selection. |
| `toggleAccent` | The track of a switch that is on. Only the switch style draws it. |
| `searchHighlight` | The tint behind a search match in result text. |
| `scrim` | The dimming behind a sheet or panel that covers part of a page. |
| `topHighlight` | The light line along the top edge of a raised surface. |

### Status and chart colours

| Name | Use it for |
|---|---|
| `recording` | Live state, recording dots, waveforms and badges. Never decoration. |
| `transcribing` | The amber of transcribing and processing. |
| `success` | A finished, connected or installed state and a switch that is on. |
| `info` | Agent activity on screen and an available update. |
| `upcoming` | A meeting that is still to come. Never a button or link. |
| `warningText` | Warning labels on cards and amber tints. |
| `successText` | Success status labels on cards and success tints. |
| `destructiveText` | Destructive labels, trash glyphs and error text. |
| `recordingFill` | Labelled stop and record buttons. |
| `onRecordingFill` | The dark ink on a recording fill. |
| `statusFill` | The tint strength of every status surface. |
| `statusBorder` | The edge strength of every status surface. |
| `warningBorder` | The amber edge of a warning surface. |
| `claudeBrand` | The Claude brand mark of the sign-in button. |
| `storageDatabase` | The database category of the storage usage bar. |
| `storageWaveformCache` | The waveform cache category of the storage usage bar. |
| `storageOther` | The other-data category of the storage usage bar. |
| `chartGrid` | The chart grid line. |
| `chartAxisLabel` | The chart axis label. |
| `chartCrosshair` | The chart crosshair. |
| `chartSeries` | A neutral chart series. |
| `chartTrack` | The empty length of a meter or bar. |
| `chartSequential1` to `chartSequential5` | The five-step heat ramp from an empty graphite step to lime. |
| `chartCategory1` to `chartCategory7` | The categorical series in order. Rose is the seventh. |
| `chartCategoryRest` | The folded rest of a chart breakdown. |

### Type roles

| Name | Use it for |
|---|---|
| `title1` | Page titles. |
| `title2` | Section titles. |
| `title2Semibold` | A section title that needs weight. |
| `title3` | A smaller title and the chat heading. |
| `title3Semibold` | A smaller title that needs weight. |
| `headline` | A headline at semibold. |
| `reading` | Comfortable long-form reading text. |
| `body` | Body text and row labels. |
| `bodyMedium` | Body text that needs medium weight. |
| `callout` | Helper and callout text. |
| `calloutMedium` | Medium callout text, including regular control labels. |
| `calloutSemibold` | A callout that needs semibold. |
| `caption` | Small helper text. |
| `captionMedium` | Medium caption text. |
| `captionSemibold` | Settings group headings and small captions that need weight. |
| `sectionHeading` | List and day heads. |
| `metadata` | Badges, keyboard hints and secondary metadata. Not for warnings. |
| `metadataRegular` | Regular metadata at the same size. |
| `metadataMonospaced` | Monospaced metadata for a badge that reads a token-like identifier. |
| `paneTitle` | A pane header's title, above its subtitle. |
| `inlineCode` | Inline code in a rendered answer, in the system monospaced face. |
| `fontFamily` | The font family every type role draws in. |

### Layout, shape and rhythm roles

| Name | Use it for |
|---|---|
| `spacing2` to `spacing32` | The shared spacing scale for gaps and insets. |
| `cornerMicro`, `cornerTiny`, `cornerSmall`, `cornerSelection`, `cornerMedium`, `cornerPanel`, `cornerLarge`, `cornerXL` | The shared corner scale from the smallest mark to the largest card. |
| `glyphMicro` to `glyphDisplay`, `glyphAppIcon` | Phosphor glyph frames from a chip to an empty state and a dictation app icon. |
| `controlHeight`, `compactControlHeight`, `largeControlHeight` | Control heights from the control size ladder. |
| `hairline`, `strokeMedium`, `strokeStrong`, `strokeCursorRing`, `strokeHairlineHalf` | Rule and stroke widths. |
| `focusRingWidth`, `focusRingGap` | The shared keyboard focus ring stroke and its gap. |
| `pageTop`, `pageInset`, `readingWidth`, `editorColumnMaxWidth`, `pageMaxWidth`, `pageWideMaxWidth` | Page padding, reading width and page widths. |
| `draftEditorMinimumHeight`, `draftSheetWidth` | The answer draft editor and sheet. |
| `setupContentWidth` to `setupWaveformMinHeight` | The onboarding setup surface lengths beyond the shared scales. |
| `markdownBlockSpacing`, `markdownBlankHeight`, `markdownHeadingTop1` to `markdownHeadingTop6` | The rhythm of rendered Markdown blocks and headings. |
| `glyphWeightLine`, `glyphWeightState`, `glyphWeightDisplay` | Phosphor stroke weights for line glyphs, state glyphs and display sizes. |

### Motion, easing and artwork

| Name | Use it for |
|---|---|
| `TranscriberChartMotion` | Chart durations, curve, spring and Reduce Motion branches. |
| `TranscriberChartMetrics` | Chart geometry for plots, bars, heatmaps, sparklines, donuts and achievement cards. |
| `TranscriberTheme.MotionTokens` | Overlay artwork timings, urgency window and spring bounce. |
| `TranscriberTheme.EasingTokens` | The standard, soft and linear curves of overlay artwork. |
| `TranscriberTheme.ArtworkTokens` | Glass tints, desktop dim, glow radii and shader tiers for overlay artwork only. |

## Rules

### Colour

- The app has one appearance, Dark. `appKitAppearanceName` is the appearance windows, panels and the app take.
- A hue needs a state. It never marks a plain control.
- The accent is neutral Mist with Iron labels on its marks for selection, links, focus and sort. A primary button rests on `surfaceSelected` with the strong edge and `textPrimary` words.
- `surfaceBorder` draws as `borderStrong` under Increase Contrast. `listHairline` draws as `surfaceBorder` while `listBorder` draws as `borderStrong`.
- Status surfaces share one fill strength and one border strength, so the hue alone says how much a message matters.
- A chart category wraps after the sixth. Rose is the seventh and smoke is the folded rest.

### Type

- The type scale tops out at semibold. No role goes heavier.
- `inlineCode` uses the system monospaced face and follows the zoom like the text beside it.

### Scaling

- `TranscriberMetrics.live` follows the main window zoom. `TranscriberTheme.fixed` is unzoomed for surfaces at actual size.
- A `static let` metric is in plain points and needs `rem(_:)`. A `static var` role is already scaled.
- Never wrap a theme token or a theme font size in `rem(_:)` twice.
- Hairlines, opacities, durations, counts and weights never scale.
- `TranscriberTheme.textSize` holds the fluid scale's text floor. `controlSize` steps native controls through the native sizes.
- `transcriberZoomExempt` makes shared types read the fixed scale.

### Overlay artwork

- Glass, glow and shader tokens are admitted only inside overlay artwork.
- Chrome motion stays in [Motion](../motion/README.md). Charts read `TranscriberChartMotion`.

## Change it safely

1. Change the value in `theme.swift` or in the [palette](../palette/README.md) when the role reads a primitive.
2. Keep the role map in [`mapping.md`](../../../styles/mapping.md) equal to the theme.
3. Run the token export writer named in [DESIGN.md](../../../DESIGN.md) to rebuild `tokens.json`, the token tables and the swatches.
4. Run `bash scripts/app.sh look <page>` on a page that uses the role and read the sheet.
5. Run `bash scripts/app.sh check-design`.
