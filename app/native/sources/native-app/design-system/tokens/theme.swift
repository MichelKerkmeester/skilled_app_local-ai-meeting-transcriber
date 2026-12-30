// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Theme
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
//
// Section Index:
// 1. COLORS            2. SURFACES          3. TEXT HIERARCHY
// 4. ACCENT            5. SEMANTIC          6. TYPOGRAPHY
// 7. SPACING           8. CORNER RADII      9. CHART MOTION
// 10. CHART METRICS    11. MOTION AND ARTWORK 12. NOTE TEXT COLORS
// ───────────────────────────────────────────────────────────────

import SwiftUI
import TranscriberCore
import Observation

/// The size scale of one surface. `live` follows the main window zoom; `fixed` is the unzoomed
/// scale for the menu bar, notch, floating indicators and exported images.
struct TranscriberMetrics: Equatable {
    let factor: CGFloat

    static let fixed = TranscriberMetrics(factor: 1)
    static var live: TranscriberMetrics { TranscriberMetrics(factor: TranscriberTheme.zoom.factor) }

    /// Scales a length. Not for hairlines (0.5 and 1 point), opacities, durations, counts,
    /// weights or any other number that is not a length.
    func rem(_ points: CGFloat) -> CGFloat { points * factor }
    func rem(_ size: CGSize) -> CGSize { CGSize(width: rem(size.width), height: rem(size.height)) }

    // TYPOGRAPHY  ───────────────────────────────────────────────
    func font(size: CGFloat, weight: Font.Weight = .regular, design: Font.Design = .default) -> Font {
        TranscriberTheme.unscaledFont(size: TranscriberTheme.textSize(size, factor: factor), weight: weight, design: design)
    }
    // Four sizes only: 20 names a page, 16 names a panel or card and carries long reading,
    // 13 is everything a person reads or presses, and 11 is a badge or key cap. Weight and ink
    // tell the roles of one size apart, and nothing is heavier than 600.
    func title1() -> Font { font(size: TranscriberStep.text20, weight: .medium) }
    func title2() -> Font { font(size: TranscriberStep.text20, weight: .medium) }
    func title2Semibold() -> Font { font(size: TranscriberStep.text20, weight: .semibold) }
    func title3() -> Font { font(size: TranscriberStep.text16, weight: .medium) }
    func headline() -> Font { font(size: TranscriberStep.text13, weight: .semibold) }
    func reading() -> Font { font(size: TranscriberStep.text16) }
    func body() -> Font { font(size: TranscriberStep.text13) }
    func bodyMedium() -> Font { font(size: TranscriberStep.text13, weight: .medium) }
    func callout() -> Font { font(size: TranscriberStep.text13) }
    func calloutMedium() -> Font { font(size: TranscriberStep.text13, weight: .medium) }
    func calloutSemibold() -> Font { font(size: TranscriberStep.text13, weight: .semibold) }
    func caption() -> Font { font(size: TranscriberStep.text13) }
    func captionMedium() -> Font { font(size: TranscriberStep.text13, weight: .medium) }
    func captionSemibold() -> Font { font(size: TranscriberStep.text13, weight: .semibold) }
    func sectionHeading() -> Font { font(size: TranscriberStep.text13, weight: .semibold) }
    func metadata() -> Font { font(size: TranscriberStep.text11, weight: .medium) }
    /// Monospaced metadata for a badge that reads a short identifier as a token.
    func metadataMonospaced() -> Font { font(size: TranscriberStep.text11, weight: .medium, design: .monospaced) }
    /// A pane header's title: 15 point semibold at actual size, above its subtitle.
    func paneTitle() -> Font { font(size: TranscriberStep.text16, weight: .semibold) }
    /// Inline code in a rendered answer: 14 point monospaced, so a command or identifier reads
    /// apart from the reading text and follows the zoom with it.
    func inlineCode() -> Font { font(size: TranscriberStep.text13, design: .monospaced) }

    /// System text styles. At actual size this returns the very style value the call site used,
    /// so a `.caption` stays a `.caption`. Other sizes use the style's own AppKit font, resized.
    func textStyle(_ style: Font.TextStyle) -> Font {
        guard factor != 1 else { return Self.styleFont(style) }
        let base = NSFont.preferredFont(forTextStyle: style.appKitStyle)
        return Font(base.withSize(TranscriberTheme.textSize(base.pointSize, factor: factor)) as CTFont)
    }

    /// Native controls cannot scale continuously, so they step through the control sizes. They
    /// follow the operator's step alone: a window resize never swaps a control for another size,
    /// and never shrinks a label under the text floor.
    func controlSize(_ base: ControlSize) -> ControlSize {
        guard factor != 1 else { return base }
        let step = TranscriberTheme.stepFactor(for: factor)
        let ladder: [ControlSize] = [.mini, .small, .regular, .large, .extraLarge]
        let shift = step >= 1.75 ? 2 : step >= 1.25 ? 1 : step <= 0.75 ? -1 : 0
        let index = ladder.firstIndex(of: base) ?? 2
        return ladder[min(max(index + shift, 0), ladder.count - 1)]
    }

    /// A glyph for the label of a menu that AppKit draws (`.menuStyle(.borderlessButton)`).
    /// AppKit ignores a SwiftUI font on that image and draws it at its control's system font
    /// size, which stops growing at the regular control size. The name is translated on read to
    /// its Phosphor glyph as a template image at the menu's scaled size. A name with no
    /// Phosphor counterpart keeps the system symbol and the old scaling rule. The menu button
    /// tints a system symbol but draws any other image with its own ink, and it ignores a SwiftUI
    /// foreground style on the label, so a template glyph came out black and all but vanished on
    /// the dark surfaces. The glyph is inked here instead. `ink` is the colour role of the label
    /// it sits in, secondary text by default, so a glyph on an accent fill can take `onAccent`
    /// and a glyph beside accent text can match it.
    func menuLabelSymbol(_ name: String, ink: Color = TranscriberTheme.textRow) -> Image {
        if let glyph = menuLabelGlyph(name, ink: ink) {
            return Image(nsImage: glyph)
        }
        guard factor != 1,
              let symbol = NSImage(systemSymbolName: name, accessibilityDescription: nil),
              let sized = symbol.withSymbolConfiguration(
                  NSImage.SymbolConfiguration(pointSize: NSFont.systemFontSize * factor, weight: .regular))
        else { return Image(systemName: name) }
        return Image(nsImage: sized)
    }

    /// The inked Phosphor image behind `menuLabelSymbol`, or nil for a name with no Phosphor
    /// counterpart.
    func menuLabelGlyph(_ name: String, ink: Color = TranscriberTheme.textRow) -> NSImage? {
        guard let glyph = TranscriberGlyphImage.image(forSFSymbol: name, size: glyphSmall) else { return nil }
        return TranscriberGlyphImage.inked(glyph, NSColor(ink))
    }

    // LAYOUT  ───────────────────────────────────────────────────
    var pageTop: CGFloat { rem(TranscriberStep.space8) }
    /// The one side margin of cards and forms. A meeting page and a list page keep their own.
    var pageInset: CGFloat { rem(TranscriberPageGrid.gutter) }
    var readingWidth: CGFloat { rem(720) }
    /// The widest an editing column grows beside a list, so a long field line stays readable
    /// on a wide window while the page itself sits against the sidebar.
    var editorColumnMaxWidth: CGFloat { rem(760) }
    var pageMaxWidth: CGFloat { rem(960) }
    var pageWideMaxWidth: CGFloat { rem(TranscriberPageGrid.wideColumn) }
    /// The least height of the editable answer draft editor. It follows the zoom once.
    var draftEditorMinimumHeight: CGFloat { rem(320) }
    /// The width of the answer draft sheet content. It follows the zoom once.
    var draftSheetWidth: CGFloat { rem(650) }
    /// The onboarding setup surface lengths beyond the shared spacing, radius and glyph scales.
    var setupContentWidth: CGFloat { rem(604) }
    var setupContentTopPadding: CGFloat { rem(40) }
    var setupCardVerticalPadding: CGFloat { rem(TranscriberStep.space14) }
    var setupCheckboxSize: CGFloat { rem(15) }
    var setupCheckboxCheckSize: CGFloat { rem(13) }
    var setupCheckboxCorner: CGFloat { rem(5) }
    var setupRadioSize: CGFloat { rem(16) }
    var setupRadioDotSize: CGFloat { rem(6) }
    var setupDownloadGlyphSize: CGFloat { rem(18) }
    var setupLiveDotSize: CGFloat { rem(7) }
    var setupChipRowGap: CGFloat { rem(TranscriberStep.space10) }
    var setupWaveformHeight: CGFloat { rem(64) }
    var setupWaveformBarWidth: CGFloat { rem(3) }
    var setupWaveformPitch: CGFloat { rem(5) }
    var setupWaveformCorner: CGFloat { rem(1.5) }
    var setupWaveformMinHeight: CGFloat { rem(3) }
    /// Off-scale steps the shared components draw: the 3, 5, 9, 10 and 14 point insets and gaps
    /// of key caps, notices, list rows and the action panel.
    var spacing2: CGFloat { rem(TranscriberStep.space2) }
    var spacing3: CGFloat { rem(TranscriberStep.space3) }
    var spacing4: CGFloat { rem(TranscriberStep.space4) }
    var spacing5: CGFloat { rem(TranscriberStep.space5) }
    var spacing6: CGFloat { rem(TranscriberStep.space6) }
    var spacing8: CGFloat { rem(TranscriberStep.space8) }
    var spacing9: CGFloat { rem(TranscriberStep.space9) }
    var spacing10: CGFloat { rem(TranscriberStep.space10) }
    var spacing12: CGFloat { rem(TranscriberStep.space12) }
    var spacing14: CGFloat { rem(TranscriberStep.space14) }
    var spacing16: CGFloat { rem(TranscriberStep.space16) }
    var spacing20: CGFloat { rem(TranscriberStep.space20) }
    var spacing24: CGFloat { rem(TranscriberStep.space24) }
    var spacing32: CGFloat { rem(TranscriberStep.space32) }
    /// The smaller and mid-step corners of the shared components: the mixed mark dash, the
    /// inline key cap and row swatch, the list row focus ring and selection plate, and the
    /// floating action panel.
    /// The corner of a control or a row. Past half of the compact height the drawn edge breaks
    /// into stubs, so a larger step stops there.
    private func controlCorner(_ step: CGFloat) -> CGFloat {
        rem(min(step, TranscriberControlSize.compact.height / 2))
    }
    var cornerMicro: CGFloat { rem(TranscriberStep.corner1) }
    var cornerTiny: CGFloat { rem(TranscriberStep.corner4) }
    var cornerSmall: CGFloat { controlCorner(TranscriberStep.corner6) }
    var cornerSelection: CGFloat { controlCorner(TranscriberStep.corner8) }
    var cornerMedium: CGFloat { controlCorner(TranscriberStep.corner8) }
    var cornerPanel: CGFloat { rem(TranscriberStep.corner12) }
    var cornerLarge: CGFloat { rem(TranscriberStep.corner16) }
    var cornerXL: CGFloat { rem(TranscriberStep.corner20) }

    // Corners by part. A part names its own corner, so two parts that happen to share a length
    // can part ways without a search through every file.
    /// The corner of a button and a button with an icon.
    var cornerButton: CGFloat { controlCorner(TranscriberStep.corner8) }
    /// The corner of a text button and a time link.
    var cornerLink: CGFloat { controlCorner(TranscriberStep.corner4) }
    /// The corner of a tool icon that stands alone.
    var cornerUtility: CGFloat { controlCorner(TranscriberStep.corner6) }
    /// The corner of a field and a text area.
    var cornerField: CGFloat { controlCorner(TranscriberStep.corner8) }
    /// The corner of a close button.
    var cornerClose: CGFloat { controlCorner(TranscriberStep.corner8) }
    /// The corner of the outer corners of a button group.
    var cornerGroup: CGFloat { controlCorner(TranscriberStep.corner8) }
    /// The corner of a closed pop-up, menu trigger or chip that opens a list.
    var cornerTrigger: CGFloat { controlCorner(TranscriberStep.corner8) }
    /// The corner of a menu and the command panel.
    var cornerMenu: CGFloat { controlCorner(TranscriberStep.corner8) }
    /// The corner of a row of a menu.
    var cornerMenuRow: CGFloat { controlCorner(TranscriberStep.corner6) }
    /// The corner of the date field panel.
    var cornerDatePanel: CGFloat { rem(TranscriberStep.corner16) }
    /// The corner of a tag and a filter chip.
    var cornerTag: CGFloat { controlCorner(TranscriberStep.corner6) }
    /// The corner of the count inside a chip.
    var cornerTagCount: CGFloat { rem(TranscriberStep.corner3) }
    /// The corner of a badge and the count in a tab.
    var cornerBadge: CGFloat { controlCorner(TranscriberStep.corner6) }
    /// The corner of a key cap.
    var cornerKeyCap: CGFloat { controlCorner(TranscriberStep.corner4) }
    /// The corner of a card and a group of settings.
    var cornerCard: CGFloat { rem(TranscriberStep.corner12) }
    /// The corner of a card inside another card.
    var cornerCardNested: CGFloat { rem(TranscriberStep.corner8) }
    /// The corner of a table or list container.
    var cornerTable: CGFloat { rem(TranscriberStep.corner12) }
    /// The corner of the plate of a selected row.
    var cornerSelectedRow: CGFloat { rem(TranscriberStep.corner6) }
    /// The corner of an own dialog and the search window.
    var cornerDialog: CGFloat { rem(TranscriberStep.corner16) }
    /// The corner of a floating panel.
    var cornerFloatingPanel: CGFloat { rem(TranscriberStep.corner16) }
    /// The corner of a meeting block of a week or calendar.
    var cornerEventBlock: CGFloat { rem(TranscriberStep.corner6) }
    /// The corner of a chat bubble.
    var cornerBubble: CGFloat { rem(TranscriberStep.corner12) }
    /// The corner of the fill and focus ring of a tab.
    var cornerTab: CGFloat { rem(TranscriberStep.corner6) }
    /// The corner of a side navigation row.
    var cornerNavRow: CGFloat { rem(TranscriberStep.corner6) }

    // CONTROL AND GLYPH LENGTHS  ────────────────────────────────
    // Control and glyph lengths, so a field, a switch, a pane header and an icon square name
    // their height and size instead of repeating the number.
    var controlHeight: CGFloat { rem(TranscriberControlSize.regular.height) }
    var compactControlHeight: CGFloat { rem(TranscriberControlSize.compact.height) }
    var largeControlHeight: CGFloat { rem(TranscriberControlSize.large.height) }
    /// A one point rule. Hairlines stay one point at every zoom.
    var hairline: CGFloat { TranscriberStep.strokeHairline }
    /// The shared keyboard focus ring: a two point `accentText` stroke outside a two point
    /// gap, so the ring clears pale primary fills and selected plates on every surface.
    var focusRingWidth: CGFloat { rem(TranscriberStep.strokeStrong) }
    var focusRingGap: CGFloat { rem(TranscriberStep.space2) }
    /// Phosphor glyph frames are 1.2 times the SF point size they replace, so these five
    /// roles carry the optical size directly: 10 inside a chip or a metadata mark, 14 for menus
    /// and rows, 16 for the sidebar and fields, 20 for headers and sheet titles and 32 for empty
    /// states.
    var glyphMicro: CGFloat { rem(TranscriberStep.glyph10) }
    var glyphSmall: CGFloat { rem(TranscriberStep.glyph14) }
    var glyphMedium: CGFloat { rem(TranscriberStep.glyph16) }
    var glyphLarge: CGFloat { rem(TranscriberStep.glyph20) }
    var glyphDisplay: CGFloat { rem(TranscriberStep.glyph32) }
    /// The application icon of a dictation in a search result row, between the medium and
    /// large glyph steps. It follows the zoom once.
    var glyphAppIcon: CGFloat { rem(TranscriberStep.glyph18) }
    /// Phosphor stroke weights: Bold for line glyphs, Fill for state glyphs and Regular for
    /// display sizes of 24 points and up.
    var glyphWeightLine: TranscriberPhosphorWeight { .bold }
    var glyphWeightState: TranscriberPhosphorWeight { .fill }
    var glyphWeightDisplay: TranscriberPhosphorWeight { .regular }
    /// Markdown answer rhythm. A parent heading takes more room than a child so the outline
    /// reads before the type shrinks, block spacing sits between blocks and blankHeight is the
    /// empty line a loose list item keeps.
    var markdownBlockSpacing: CGFloat { rem(TranscriberStep.space6) }
    var markdownBlankHeight: CGFloat { rem(4) }
    var markdownHeadingTop1: CGFloat { rem(16) }
    var markdownHeadingTop2: CGFloat { rem(14) }
    var markdownHeadingTop3: CGFloat { rem(12) }
    var markdownHeadingTop4: CGFloat { rem(10) }
    var markdownHeadingTop5: CGFloat { rem(8) }
    var markdownHeadingTop6: CGFloat { rem(6) }
    /// The space above a Markdown heading of `level`, clamped to levels one through six.
    func markdownHeadingTop(level: Int) -> CGFloat {
        switch min(max(level, 1), 6) {
        case 1: return markdownHeadingTop1
        case 2: return markdownHeadingTop2
        case 3: return markdownHeadingTop3
        case 4: return markdownHeadingTop4
        case 5: return markdownHeadingTop5
        default: return markdownHeadingTop6
        }
    }

    private static func styleFont(_ style: Font.TextStyle) -> Font {
        switch style {
        case .largeTitle: return .largeTitle
        case .title: return .title
        case .title2: return .title2
        case .title3: return .title3
        case .headline: return .headline
        case .subheadline: return .subheadline
        case .callout: return .callout
        case .footnote: return .footnote
        case .caption: return .caption
        case .caption2: return .caption2
        default: return .body
        }
    }
}

private extension Font.TextStyle {
    var appKitStyle: NSFont.TextStyle {
        switch self {
        case .largeTitle: return .largeTitle
        case .title: return .title1
        case .title2: return .title2
        case .title3: return .title3
        case .headline: return .headline
        case .subheadline: return .subheadline
        case .callout: return .callout
        case .footnote: return .footnote
        case .caption: return .caption1
        case .caption2: return .caption2
        default: return .body
        }
    }
}

/// A named type role in both faces the app draws: the SwiftUI font for chrome and text, and the
/// AppKit face for a native field editing inside that chrome. One role keeps resting and editing
/// text the same point size at every zoom.
struct TranscriberTextFont: Equatable {
    let size: CGFloat
    var weight: Font.Weight = .regular
    var design: Font.Design = .default

    static let body = TranscriberTextFont(size: TranscriberStep.text13)
    static let callout = TranscriberTextFont(size: TranscriberStep.text13)

    var font: Font {
        TranscriberTheme.metrics.font(size: size, weight: weight, design: design)
    }

    func nativeFont(scale: CGFloat) -> NSFont {
        TranscriberTheme.nativeFont(size: size, weight: weight, design: design, scale: scale)
    }
}

/// Scales a point literal by the main window zoom, the operator's step times the fluid scale. Not
/// for hairlines (0.5 and 1 point), opacities, durations, counts, weights or any other number that
/// is not a length. One rule tells which length needs it: a `static let` metric is in plain points
/// and needs `rem`, a `static var` is already scaled. Never wrap a theme token or a `TranscriberTheme.font(size:)` size, and never
/// hand that font a size that already holds `rem`. scripts/checks/check_design_source.py finds both.
func rem(_ points: CGFloat) -> CGFloat { points * TranscriberTheme.zoom.factor }

private struct TranscriberZoomExemptKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// True under the notch, floating panels and other surfaces that stay at actual size. Types
    /// shared with zoomed pages read it and use `TranscriberMetrics.fixed` instead of the live scale.
    var transcriberZoomExempt: Bool {
        get { self[TranscriberZoomExemptKey.self] }
        set { self[TranscriberZoomExemptKey.self] = newValue }
    }
}

enum TranscriberTheme {
    /// The one appearance Transcriber draws in. Windows, panels and the app take it, so native
    /// controls and AppKit chrome match the theme's dark values.
    static let appKitAppearanceName: NSAppearance.Name = .darkAqua
    /// Observable like the accent: a zoom change re-runs only the bodies that read a size, and
    /// keeps view identity, focus, drafts, sheets and scroll offsets.
    static let zoom = TranscriberZoom()
    /// Observable for the same reason: the quiet edges read it, so they redraw when the macOS
    /// Increase Contrast setting changes.
    static let contrast = TranscriberContrastSetting()
    static var increasesContrast: Bool { contrast.isIncreased }
    static var metrics: TranscriberMetrics { .live }
    /// The unzoomed scale, for surfaces that must stay at actual size.
    static let fixed = TranscriberMetrics.fixed

    /// The part of `factor` that the operator's zoom step gives. Only the live factor holds a
    /// fluid scale, so any other factor, such as the fixed one, is its own answer.
    static func stepFactor(for factor: CGFloat) -> CGFloat {
        factor == zoom.factor ? zoom.step.factor : factor
    }

    /// The point size on screen of text that is `points` at actual size, held at the fluid
    /// scale's text floor. Only text under the floor asks for the step, so a fixed surface with
    /// larger text never comes to observe the zoom.
    static func textSize(_ points: CGFloat, factor: CGFloat = TranscriberTheme.zoom.factor) -> CGFloat {
        let size = points * factor
        guard size < TranscriberFluidScale.textFloor else { return size }
        return TranscriberFluidScale.textSize(points, factor: factor, stepFactor: stepFactor(for: factor))
    }
    // ═══════════════════════════════════════════════════════════
    // MARK: - 1. COLORS - The layered background steps, tinted warm
    // ═══════════════════════════════════════════════════════════

    // SURFACE LADDER  ───────────────────────────────────────────
    // Raycast's ladder, tinted warm: the surfaces keep Raycast's steps but sit on a warm
    // off-black instead of its near-black blue, because the deeper void read as too dark. The
    // sidebar sits on the page step, not the deep one, because on the deepest step the warmth
    // fell below what the eye can see and the column read as the old cold black. The
    // ladder is recorded in the Transcriber extension of design-system/styles/raycast/DESIGN.md.
    // Change a value there and here together; `TranscriberModeStyleTests` reads the role map in
    // design-system/styles/mapping.md and fails when the two differ.
    /// The window behind the columns, and the recessed wells set into a page.
    static let backgroundDeepHex = TranscriberPalette.warmVoidHex
    static let backgroundDeep = Color(hex: backgroundDeepHex)

    /// AppKit counterpart of `backgroundDeep`, for window chrome that cannot use SwiftUI colors.
    static let backgroundDeepNSColor = NSColor.transcriberHex(backgroundDeepHex)
    /// The page, and the sidebar column beside it behind the list hairline.
    static let backgroundBaseHex = TranscriberPalette.warmInkHex
    static let backgroundBase = Color(hex: backgroundBaseHex)
    /// Raised surfaces: the action bar, panels, floating cards and the composer's input well. The
    /// floating composer's body and sheets paint the page step; popovers keep the system popover
    /// material.
    static let backgroundRaisedHex = TranscriberPalette.warmObsidianHex
    static let backgroundRaised = Color(hex: backgroundRaisedHex)
    /// AppKit counterpart of `backgroundRaised`, for windows and panels drawn without SwiftUI.
    static let backgroundRaisedNSColor = NSColor.transcriberHex(backgroundRaisedHex)
    static let backgroundHoverHex = TranscriberPalette.warmHoverHex
    static let backgroundHover = Color(hex: backgroundHoverHex)

    // ═══════════════════════════════════════════════════════════
    // MARK: - 2. SURFACES - Chip, badge, button fill and edge steps
    // ═══════════════════════════════════════════════════════════

    /// The chip, badge and secondary button fill.
    static let surfacePrimaryHex = TranscriberPalette.warmGraphiteHex
    static let surfacePrimary = Color(hex: surfacePrimaryHex)
    static let surfaceSelectedHex = TranscriberPalette.warmSelectedHex
    static let surfaceSelected = Color(hex: surfaceSelectedHex)
    /// Raycast's hairline border, white at this alpha: over the page it gives a warm 3D3B39 gray.
    static let surfaceBorderAlpha: CGFloat = 0.19
    /// With Increase Contrast it draws as `borderStrong`.
    static var surfaceBorder: Color { increasesContrast ? borderStrong : Color.white.opacity(surfaceBorderAlpha) }
    /// The edge of a field or checkbox, which must read at 3:1 on page and card surfaces. `surfaceBorder` is for dividers and cards.
    static let borderStrongAlpha: CGFloat = 0.36
    static let borderStrong = Color.white.opacity(borderStrongAlpha)
    /// Raycast's list hairline, one step above the chip fill: the rule under a search bar,
    /// between columns and under the page header of a keyboard list screen.
    static let listHairlineHex = TranscriberTokenTrial.hairline(TranscriberPalette.warmListHairlineHex)
    /// With Increase Contrast it draws as `surfaceBorder` does, so it steps up with that edge.
    static var listHairline: Color { increasesContrast ? surfaceBorder : Color(hex: listHairlineHex) }
    /// Raycast's Slate: the edge of a disabled control and the track of a part that is not a
    /// control. An enabled edge takes `surfaceBorder`, and a field or check box `borderStrong`.
    static let listBorderHex = TranscriberPalette.slateHex
    /// With Increase Contrast it draws as `borderStrong`.
    static var listBorder: Color { increasesContrast ? borderStrong : Color(hex: listBorderHex) }
    /// The fill of a person's initials and of a meeting's icon square in a list.
    @available(*, deprecated, renamed: "surfaceMark")
    static let listIron: Color = surfaceMark

    // ═══════════════════════════════════════════════════════════
    // MARK: - 3. TEXT HIERARCHY - Primary, secondary, tertiary and reading ink steps
    // ═══════════════════════════════════════════════════════════

    // TEXT INKS  ────────────────────────────────────────────────
    // Opaque inks, so a text step reads the same on every surface it sits on, at 4.5:1 or more.
    // White names a thing and what a person acts with. Off white, `textRow`, is what is read
    // under or beside that name and an icon that does something. Gray is for what may be skipped.
    static let textPrimaryHex = TranscriberPalette.whiteHex
    static let textPrimary = Color(hex: textPrimaryHex)
    static let textTertiaryHex = TranscriberPalette.liftedSmokeHex
    static let textTertiary = Color(hex: textTertiaryHex)
    /// The prompt inside an empty field. It is the tertiary step, so an empty field reads clearly
    /// dimmer than a typed value, and it keeps 4.5:1 on the field fill because a placeholder is
    /// often the only label a field shows. It adds no further gray.
    static var textPlaceholder: Color { textTertiary }
    /// The words of a dense row that stand under its title.
    static let textRowHex = TranscriberPalette.mistHex
    static let textRow = Color(hex: textRowHex)
    /// The plate behind selected text. A fill, never an ink.
    static let textSelectionHex = TranscriberPalette.ironHex
    static let textSelection = Color(hex: textSelectionHex)

    // ═══════════════════════════════════════════════════════════
    // MARK: - 4. ACCENT - Mist fill, accent text and tint steps
    // ═══════════════════════════════════════════════════════════

    /// Raycast's Mist. Transcriber has no chromatic accent: selection marks, tints, links, focus
    /// and sort controls are all drawn from this neutral. A button face rests dark, so no button
    /// takes this step as its fill.
    static let defaultAccentHex = TranscriberTokenTrial.accent(TranscriberPalette.mistHex)
    static var defaultAccent: Color { Color(hex: defaultAccentHex) }
    /// Raycast's Iron, the label on a Mist mark.
    static let onAccentHex = TranscriberPalette.ironHex
    /// Success Green, the track of a switch that is on: an enabled setting reads as a state, the
    /// way a switch does in Raycast and macOS, and the system's white knob stays on top of it.
    static let toggleAccentHex = successHex
    /// The accent roles, derived once, so rendering never parses hex or computes contrast.
    static let accentPalette = TranscriberAccentPalette(fill: defaultAccentHex)

    /// Fills for selection marks, check boxes, progress and played bars.
    static var accent: Color { accentPalette.fill }
    /// The track of a switch that is on. Only `TranscriberSwitchStyle` draws it.
    static let toggleAccent = Color(hex: toggleAccentHex)
    /// Text and glyphs drawn on an `accent` mark: Iron, or white when white contrasts more.
    static var onAccent: Color { accentPalette.onFill }
    /// Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent
    /// tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill.
    static var accentText: Color { accentPalette.text }
    static var accentSubtle: Color { accent.opacity(accentTintRest) }
    /// Tinted control fills (accent at these opacities); `accentText` stays legible on each.
    static let accentTintRest: Double = 0.15
    static let accentTintHover: Double = 0.21
    static let accentTintPressed: Double = 0.27
    /// Shared neutral hover and pressed feedback steps for button fills, so every kind moves
    /// by the same two amounts.
    static let stateOverlayHover: Double = 0.06
    static let stateOverlayPressed: Double = 0.11
    /// The strength of a disabled shape that has no gray of its own, such as a switch track or a
    /// drawn mark. Disabled text takes `textTertiary` once and never this dimming as well.
    static let disabledGraphic: Double = 0.45
    /// The strength of the edge of a meeting, day or week block that is live now.
    static let liveBorderAlpha: Double = 0.45
    /// The tint behind a search match in a result's text: Mist at the hover tint, so a match
    /// still stands out on a selected row's `surfaceSelected` plate, where a gray step would
    /// vanish. The match itself is drawn in `textPrimary` at medium weight by
    /// `TranscriberSearchHighlight`, the one search highlight treatment of the app.
    static let searchHighlightOpacity = accentTintHover
    static var searchHighlight: Color { accent.opacity(searchHighlightOpacity) }
    /// The one dimming behind a sheet or panel that covers part of a page. Global search and the
    /// feature tour keep a stronger one of their own, because they hold the whole window.
    static let scrimOpacity: Double = 0.30
    static var scrim: Color { shadow.opacity(scrimOpacity) }
    /// The white line along the top edge of a raised surface.
    static let topHighlightOpacity: Double = 0.07
    static var topHighlight: Color { textPrimary.opacity(topHighlightOpacity) }

    // ═══════════════════════════════════════════════════════════
    // MARK: - 5. SEMANTIC - State, recording, success and chart ink roles
    // ═══════════════════════════════════════════════════════════

    // MEANING  ──────────────────────────────────────────────────
    // Color marks meaning only: live and recording state, status, destructive actions and a few
    // category tags. Plain controls never carry a hue; a switch that is on takes the success
    // green, because on is a state. The values are Raycast's coral and its
    // supporting washes, plus the Transcriber extension amber, all recorded in
    // design-system/styles/raycast/DESIGN.md and design-system/styles/mapping.md.

    /// Raycast's Coral Pulse: recording and live dots, waveforms and badges.
    static let recordingHex = TranscriberPalette.coralHex
    static let recording        = Color(hex: recordingHex)
    /// Transcriber extension amber: transcribing and processing.
    static let transcribing     = Color(hex: TranscriberPalette.amberHex)
    /// Raycast's Success Green: a finished, connected or installed state, and a switch that is on.
    static let successHex = TranscriberPalette.successGreenHex
    static let success          = Color(hex: successHex)
    /// Raycast's Info Blue: on-screen agent activity, the computer-use cursor and status.
    static let infoHex = TranscriberPalette.infoBlueHex
    static let info             = Color(hex: infoHex)
    /// Warm Sand: a meeting that is still to come, on its time, edge, wash and calendar ring. It stays
    /// apart from the amber of work in progress and from the green of a finished state.
    static let upcomingHex = TranscriberPalette.sandHex
    static let upcoming         = Color(hex: upcomingHex)
    /// The Claude brand coral of the Claude Code sign-in mark.
    static let claudeBrandHex = TranscriberPalette.claudeBrandHex
    static let claudeBrand = Color(hex: claudeBrandHex)

    /// The storage usage bar's three gray category tags: the database, the waveform cache and
    /// everything else, drawn in Raycast's Mist, Ash and Smoke so the bar stays mostly gray.
    static let storageDatabaseHex = TranscriberPalette.mistHex
    static let storageDatabase = Color(hex: storageDatabaseHex)
    static let storageWaveformCacheHex = TranscriberPalette.ashHex
    static let storageWaveformCache = Color(hex: storageWaveformCacheHex)
    static let storageOtherHex = TranscriberPalette.smokeHex
    static let storageOther = Color(hex: storageOtherHex)
    /// The warm dark ink of the words and glyph on an amber or green notice fill.
    static let noticeInkHex = TranscriberPalette.warmDarkInkHex
    /// The resting grip gray of the shortcut pill mic capsule.
    static let floatingGripHex = TranscriberPalette.gripGrayHex
    /// The grey ink of the exported-with label printed in the foot of a branded PDF page.
    static let printFooterInk = Color(white: 0.45, opacity: 1)
    /// The rule between a dictation text and its computer use trace in an open row: the
    /// system divider colour at the medium plain strength.
    static var dictationDivider: Color { Color(nsColor: .separatorColor).opacity(opacityMedium) }

    static let darkInkHex = TranscriberPalette.voidBlackHex
    /// The camera housing's hardware black, which the notch indicator and the recording island
    /// continue on every display. A surface role, never an ink: no text draws on it.
    static let hardwareBlackHex = TranscriberPalette.voidBlackHex
    static let hardwareBlack = Color(hex: hardwareBlackHex)
    static let recordingFillHex = TranscriberPalette.coralHex
    /// Labelled stop/record buttons: coral, the one live color, with dark ink so the label reads.
    static let recordingFill = Color(hex: recordingFillHex)
    static let onRecordingFill = Color(hex: darkInkHex)
    static let destructiveTextHex = TranscriberPalette.coralHex
    /// Destructive labels, trash glyphs and error text on neutral surfaces and red tints.
    static let destructiveText = Color(hex: destructiveTextHex)
    static let successTextHex = successHex
    /// Success status labels, legible on cards and success tints.
    static let successText = Color(hex: successTextHex)
    static let warningTextHex = TranscriberPalette.amberHex
    static let warningText = Color(hex: warningTextHex)
    static let infoTextHex = infoHex
    /// Blue words, such as a text color in a note.
    static let infoText = Color(hex: infoTextHex)
    static let violetTextHex = TranscriberPalette.violetHex
    /// Violet words, such as a text color in a note. The accent is near white and would not show.
    static let violetText = Color(hex: violetTextHex)
    /// The tint and the edge of every status surface: a badge, a notice or a status note. One
    /// strength for all of them, so the hue alone says how much a message matters.
    /// `TranscriberStatusTone` pairs them with the hue and its ink.
    static let statusFill: Double = 0.12
    static let statusBorder: Double = 0.30
    /// The amber pair by its older names.
    static let warningTintRest: Double = statusFill
    static var warningBorder: Color { warningText.opacity(statusBorder) }

    // ═══════════════════════════════════════════════════════════
    // MARK: - 5.1. CHART ROLES - Chart grid, axis, series and heat ink roles
    // ═══════════════════════════════════════════════════════════

    /// The chart roles every chart reads. The frame roles stay neutral so a chart belongs to
    /// the same Dark appearance as the rest of the window, and the data roles carry distinct
    /// hues so neighbouring bars, heat steps and slices never read as one colour.
    static let chartGrid = Color(hex: TranscriberPalette.warmListHairlineHex)
    static let chartAxisLabel = Color(hex: TranscriberPalette.ashHex)
    static let chartCrosshair = Color(hex: TranscriberPalette.ashHex)
    static let chartSeries = Color(hex: TranscriberPalette.mistHex)
    /// The empty length of a meter or a bar. Neutral, so it never reads as a heat step.
    static let chartTrack = Color(hex: TranscriberPalette.ironHex)
    /// The five-step heat ramp, low to high: an empty graphite step, then deep teal, mid teal,
    /// meadow green and lime. Each step is at least 1.6 times as light as the one before, so the
    /// steps stay apart in gray too.
    static let chartSequential1 = Color(hex: TranscriberPalette.warmGraphiteHex)
    static let chartSequential2 = Color(hex: TranscriberPalette.deepTealHex)
    static let chartSequential3 = Color(hex: TranscriberPalette.midTealHex)
    static let chartSequential4 = Color(hex: TranscriberPalette.meadowHex)
    static let chartSequential5 = Color(hex: TranscriberPalette.limeHex)
    /// The categorical series, in the order a breakdown assigns them: blue, green, amber,
    /// coral, violet and teal, with rose as the seventh achievement hue and smoke for the folded rest.
    static let chartCategory1 = Color(hex: TranscriberPalette.infoBlueHex)
    static let chartCategory2 = Color(hex: TranscriberPalette.successGreenHex)
    static let chartCategory3 = Color(hex: TranscriberPalette.amberHex)
    static let chartCategory4 = Color(hex: TranscriberPalette.coralHex)
    static let chartCategory5 = Color(hex: TranscriberPalette.violetHex)
    static let chartCategory6 = Color(hex: TranscriberPalette.tealHex)
    static let chartCategory7 = Color(hex: TranscriberPalette.roseHex)
    static let chartCategoryRest = Color(hex: TranscriberPalette.smokeHex)
    static let chartCategories = [chartCategory1, chartCategory2, chartCategory3, chartCategory4, chartCategory5, chartCategory6]

    /// The categorical colour for a series index, wrapping after the sixth.
    static func chartCategory(_ index: Int) -> Color {
        chartCategories[((index % chartCategories.count) + chartCategories.count) % chartCategories.count]
    }

    /// Red-tint opacities for destructive control rest, hover and pressed states.
    static let destructiveTintRest: Double = 0.10
    static let destructiveTintHover: Double = 0.13
    static let destructiveTintPressed: Double = 0.16

    /// Opaque surfaces that carry accent text, for contrast derivation and tests.
    static func textSurfaceHexes() -> [Int] {
        [backgroundDeepHex, backgroundBaseHex, backgroundRaisedHex, backgroundHoverHex, surfacePrimaryHex, surfaceSelectedHex]
    }

    /// Surfaces under accent or red tints: deep, base and raised.
    static func tintBaseHexes() -> [Int] {
        Array(textSurfaceHexes().prefix(3))
    }

    // ═══════════════════════════════════════════════════════════
    // MARK: - 6. TYPOGRAPHY - Inter sizes, weights and named text roles
    // ═══════════════════════════════════════════════════════════

    /// Text only, scaled by the main window zoom. SF Symbols retain system fonts; code retains
    /// its monospaced design.
    static func font(size: CGFloat, weight: Font.Weight = .regular, design: Font.Design = .default) -> Font {
        metrics.font(size: size, weight: weight, design: design)
    }

    /// The only place that builds a theme font. `size` is already final: never pass a size here
    /// that should follow the zoom.
    static func unscaledFont(size: CGFloat, weight: Font.Weight, design: Font.Design) -> Font {
        if design == .monospaced { return .system(size: size, weight: weight, design: .monospaced) }
        // The AppKit face carries the tabular figures, so SwiftUI and AppKit text match.
        return Font(AppFonts.font(size: size, weight: nsWeight(weight)) as CTFont)
    }

    /// The AppKit face matching a theme font's SwiftUI face, so a native field inside shared
    /// chrome rests and edits at one point size.
    static func nativeFont(size: CGFloat, weight: Font.Weight = .regular, design: Font.Design = .default,
                           scale: CGFloat = TranscriberTheme.zoom.factor) -> NSFont {
        let pointSize = textSize(size, factor: scale)
        if design == .monospaced {
            return .monospacedSystemFont(ofSize: pointSize, weight: nsWeight(weight))
        }
        return AppFonts.font(size: pointSize, weight: nsWeight(weight))
    }

    /// The AppKit faces of `callout()` and `captionMedium()`, for measuring a text drawn in them.
    static var nativeCallout: NSFont { nativeFont(size: TranscriberStep.text13) }
    static var nativeCaptionMedium: NSFont { nativeFont(size: TranscriberStep.text13, weight: .medium) }

    /// A system text style that follows the zoom. Keep chained modifiers such as `.weight`.
    static func textStyle(_ style: Font.TextStyle) -> Font { metrics.textStyle(style) }
    /// A native control size that steps with the zoom.
    static func controlSize(_ base: ControlSize) -> ControlSize { metrics.controlSize(base) }
    /// An SF Symbol for an AppKit-drawn menu label that follows the zoom.
    static func menuLabelSymbol(_ name: String, ink: Color = TranscriberTheme.textRow) -> Image {
        metrics.menuLabelSymbol(name, ink: ink)
    }

    static func font(_ style: Font.TextStyle) -> Font {
        switch style {
        case .largeTitle: return font(size: TranscriberStep.text20, weight: .semibold)
        case .title: return title1()
        case .title2: return title2()
        case .title3: return title3()
        case .headline: return headline()
        case .subheadline, .callout: return callout()
        case .footnote, .caption: return caption()
        case .caption2: return metadata()
        default: return body()
        }
    }

    private static func nsWeight(_ weight: Font.Weight) -> NSFont.Weight {
        switch weight {
        case .ultraLight: return .ultraLight
        case .thin: return .thin
        case .light: return .light
        case .medium: return .medium
        // Raycast never sets text heavier than 600, so a bold request draws semibold.
        case .semibold, .bold, .heavy, .black: return .semibold
        default: return .regular
        }
    }

    // ZOOMED TOKENS  ────────────────────────────────────────────
    // Type, spacing and corner tokens are computed so they follow the observable zoom; the
    // sizes themselves live once, in `TranscriberMetrics`.
    static func title1() -> Font { metrics.title1() }
    static func title2() -> Font { metrics.title2() }
    static func title2Semibold() -> Font { metrics.title2Semibold() }
    static func title3() -> Font { metrics.title3() }
    static func headline() -> Font { metrics.headline() }
    /// Comfortable long-form text, separate from compact control labels.
    static func reading() -> Font { metrics.reading() }
    static var readingWidth: CGFloat { metrics.readingWidth }
    static var editorColumnMaxWidth: CGFloat { metrics.editorColumnMaxWidth }
    static var pageMaxWidth: CGFloat { metrics.pageMaxWidth }
    static var pageWideMaxWidth: CGFloat { metrics.pageWideMaxWidth }
    /// The least height of the editable answer draft editor.
    static var draftEditorMinimumHeight: CGFloat { metrics.draftEditorMinimumHeight }
    /// The width of the answer draft sheet content.
    static var draftSheetWidth: CGFloat { metrics.draftSheetWidth }
    static var pageInset: CGFloat { metrics.pageInset }
    static var setupContentWidth: CGFloat { metrics.setupContentWidth }
    static var setupContentTopPadding: CGFloat { metrics.setupContentTopPadding }
    static var setupCardVerticalPadding: CGFloat { metrics.setupCardVerticalPadding }
    static var setupCheckboxSize: CGFloat { metrics.setupCheckboxSize }
    static var setupCheckboxCheckSize: CGFloat { metrics.setupCheckboxCheckSize }
    static var setupCheckboxCorner: CGFloat { metrics.setupCheckboxCorner }
    static var setupRadioSize: CGFloat { metrics.setupRadioSize }
    static var setupRadioDotSize: CGFloat { metrics.setupRadioDotSize }
    static var setupDownloadGlyphSize: CGFloat { metrics.setupDownloadGlyphSize }
    static var setupLiveDotSize: CGFloat { metrics.setupLiveDotSize }
    static var setupChipRowGap: CGFloat { metrics.setupChipRowGap }
    static var setupWaveformHeight: CGFloat { metrics.setupWaveformHeight }
    static var setupWaveformBarWidth: CGFloat { metrics.setupWaveformBarWidth }
    static var setupWaveformPitch: CGFloat { metrics.setupWaveformPitch }
    static var setupWaveformCorner: CGFloat { metrics.setupWaveformCorner }
    static var setupWaveformMinHeight: CGFloat { metrics.setupWaveformMinHeight }

    static func body() -> Font { metrics.body() }
    static func bodyMedium() -> Font { metrics.bodyMedium() }
    static func callout() -> Font { metrics.callout() }
    static func calloutMedium() -> Font { metrics.calloutMedium() }
    static func calloutSemibold() -> Font { metrics.calloutSemibold() }
    static func caption() -> Font { metrics.caption() }
    static func captionMedium() -> Font { metrics.captionMedium() }
    static func captionSemibold() -> Font { metrics.captionSemibold() }
    /// List and day heads.
    static func sectionHeading() -> Font { metrics.sectionHeading() }
    /// Badges, keyboard hints and secondary metadata. Not for instructions, warnings or errors.
    static func metadata() -> Font { metrics.metadata() }
    /// Monospaced metadata for a badge that reads a short identifier as a token.
    static func metadataMonospaced() -> Font { metrics.metadataMonospaced() }
    /// A pane header's title, above its subtitle.
    static func paneTitle() -> Font { metrics.paneTitle() }
    /// Inline code in a rendered answer: the system monospaced face at 14 points, so code stays
    /// distinct from the reading text and follows the zoom with it.
    static func inlineCode() -> Font { metrics.inlineCode() }

    /// The height of a field, a regular control and the hit target a dense row keeps.
    static var controlHeight: CGFloat { metrics.controlHeight }
    /// The height of a compact control, such as the statline switch.
    static var compactControlHeight: CGFloat { metrics.compactControlHeight }
    /// The height of a prominent control, such as the setup name field.
    static var largeControlHeight: CGFloat { metrics.largeControlHeight }
    /// A one point rule. Hairlines do not follow the zoom.
    static var hairline: CGFloat { metrics.hairline }
    /// A stroke half a step above the hairline, for a rule that must read over a fill.
    static var strokeMedium: CGFloat { metrics.strokeMedium }
    /// A two point stroke, for a rule that must stand apart from every fill.
    static var strokeStrong: CGFloat { metrics.strokeStrong }
    /// The ring stroke of the computer use cursor.
    static var strokeCursorRing: CGFloat { metrics.strokeCursorRing }
    /// Half a hairline, for the edge of a drawn notes table box. It never follows the zoom.
    static var strokeHairlineHalf: CGFloat { metrics.strokeHairlineHalf }
    /// The shared focus ring width and gap: a two point `accentText` stroke outside a two
    /// point gap on every focusable control and selected plate.
    static var focusRingWidth: CGFloat { metrics.focusRingWidth }
    static var focusRingGap: CGFloat { metrics.focusRingGap }
    /// Phosphor glyph sizes and weights.
    static var glyphMicro: CGFloat { metrics.glyphMicro }
    static var glyphSmall: CGFloat { metrics.glyphSmall }
    static var glyphMedium: CGFloat { metrics.glyphMedium }
    static var glyphLarge: CGFloat { metrics.glyphLarge }
    static var glyphDisplay: CGFloat { metrics.glyphDisplay }
    /// The application icon of a dictation in a search result row.
    static var glyphAppIcon: CGFloat { metrics.glyphAppIcon }
    static var glyphWeightLine: TranscriberPhosphorWeight { metrics.glyphWeightLine }
    static var glyphWeightState: TranscriberPhosphorWeight { metrics.glyphWeightState }
    static var glyphWeightDisplay: TranscriberPhosphorWeight { metrics.glyphWeightDisplay }

    // ═══════════════════════════════════════════════════════════
    // MARK: - 7. SPACING - The four point spacing ladder and its roles
    // ═══════════════════════════════════════════════════════════

    /// Top padding for page content and for the sidebar header, so a page's heading lines up
    /// with the app name in the sidebar.
    static var pageTop: CGFloat { metrics.pageTop }

    static var spacing2: CGFloat { metrics.spacing2 }
    static var spacing3: CGFloat { metrics.spacing3 }
    static var spacing4: CGFloat { metrics.spacing4 }
    static var spacing5: CGFloat { metrics.spacing5 }
    static var spacing6: CGFloat { metrics.spacing6 }
    static var spacing8: CGFloat { metrics.spacing8 }
    static var spacing9: CGFloat { metrics.spacing9 }
    static var spacing10: CGFloat { metrics.spacing10 }
    static var spacing12: CGFloat { metrics.spacing12 }
    static var spacing14: CGFloat { metrics.spacing14 }
    static var spacing16: CGFloat { metrics.spacing16 }
    static var spacing20: CGFloat { metrics.spacing20 }
    static var spacing24: CGFloat { metrics.spacing24 }
    static var spacing32: CGFloat { metrics.spacing32 }

    /// One set of opacities for fills, strokes and dimmed content, so two tints that mean the
    /// same thing carry the same strength. The accent tints keep their own roles above.
    static let opacityFaint: Double = TranscriberStep.opacityFaint
    static let opacitySubtle: Double = TranscriberStep.opacitySubtle
    static let opacityLight: Double = TranscriberStep.opacityLight
    static let opacityMedium: Double = TranscriberStep.opacityMedium
    static let opacityStrong: Double = TranscriberStep.opacityStrong
    static let opacityHeavy: Double = TranscriberStep.opacityHeavy

    // Calendar events: the calendar's hue over the page at these strengths.
    static let eventTint: Double = 0.26
    /// A past event keeps half of its tint.
    static let eventTintPast: Double = eventTint / 2
    /// A block that is being made or dragged.
    static let eventTintActive: Double = 0.42
    /// An invitation that is not answered yet.
    static let eventTintPending: Double = 0.08
    /// The strength of the bar at the left of a past block.
    static let eventBarPast: Double = 0.60

    // ═══════════════════════════════════════════════════════════
    // MARK: - 8. CORNER RADII - Corner sizes for controls, fields, panels and cards
    // ═══════════════════════════════════════════════════════════

    static var cornerMicro: CGFloat { metrics.cornerMicro }
    static var cornerTiny: CGFloat { metrics.cornerTiny }
    static var cornerSmall: CGFloat { metrics.cornerSmall }
    static var cornerSelection: CGFloat { metrics.cornerSelection }
    static var cornerMedium: CGFloat { metrics.cornerMedium }
    static var cornerPanel: CGFloat { metrics.cornerPanel }
    static var cornerLarge: CGFloat { metrics.cornerLarge }
    static var cornerXL: CGFloat { metrics.cornerXL }
    static var cornerButton: CGFloat { metrics.cornerButton }
    static var cornerLink: CGFloat { metrics.cornerLink }
    static var cornerUtility: CGFloat { metrics.cornerUtility }
    static var cornerClose: CGFloat { metrics.cornerClose }
    static var cornerField: CGFloat { metrics.cornerField }
    static var cornerGroup: CGFloat { metrics.cornerGroup }
    static var cornerTrigger: CGFloat { metrics.cornerTrigger }
    static var cornerMenu: CGFloat { metrics.cornerMenu }
    static var cornerMenuRow: CGFloat { metrics.cornerMenuRow }
    static var cornerDatePanel: CGFloat { metrics.cornerDatePanel }
    static var cornerTag: CGFloat { metrics.cornerTag }
    static var cornerTagCount: CGFloat { metrics.cornerTagCount }
    static var cornerBadge: CGFloat { metrics.cornerBadge }
    static var cornerKeyCap: CGFloat { metrics.cornerKeyCap }
    static var cornerCard: CGFloat { metrics.cornerCard }
    static var cornerCardNested: CGFloat { metrics.cornerCardNested }
    static var cornerTable: CGFloat { metrics.cornerTable }
    static var cornerSelectedRow: CGFloat { metrics.cornerSelectedRow }
    static var cornerDialog: CGFloat { metrics.cornerDialog }
    static var cornerFloatingPanel: CGFloat { metrics.cornerFloatingPanel }
    static var cornerEventBlock: CGFloat { metrics.cornerEventBlock }
    static var cornerBubble: CGFloat { metrics.cornerBubble }
    static var cornerTab: CGFloat { metrics.cornerTab }
    static var cornerNavRow: CGFloat { metrics.cornerNavRow }
}

extension TranscriberMetrics {
    /// Weight variants of the type scale roles for headings, controls and compact metadata.
    func title3Semibold() -> Font { font(size: TranscriberStep.text16, weight: .semibold) }
    func metadataRegular() -> Font { font(size: TranscriberStep.text11, weight: .regular) }
}

extension TranscriberTheme {
    /// Full-strength black for shadow and scrim fills, drawn with the opacity roles.
    static let shadow = Color(hex: darkInkHex)

    /// The system label ink for AppKit text views, kept dynamic so text follows the appearance
    /// the view is drawn in.
    static var systemLabelNSColor: NSColor { .labelColor }

    /// An AppKit color built from a theme hex constant, for layer and label chrome that cannot
    /// read the SwiftUI role directly.
    static func nsHex(_ hex: Int) -> NSColor { NSColor.transcriberHex(hex) }

    /// AppKit's generic gray white for layer borders, tints and text that were drawn with
    /// `NSColor.white`, so the color space and rendered bytes stay exact.
    static var appKitWhite: NSColor { .white }
    /// AppKit's generic gray black for layer fills, strokes and text that were drawn with
    /// `NSColor.black`, so the color space and rendered bytes stay exact.
    static var appKitBlack: NSColor { .black }

    /// The white alphas of the floating indicator's marks and chrome, each named for the part
    /// that draws it, so the controller reads a token and the rendered bytes stay exact.
    static let floatingPausedMarkAlpha: Double = 0.72
    static let floatingPillStrokeAlpha: Double = 0.16
    static let floatingBarFillAlpha: Double = 0.85
    /// The black fill of the shortcut pill beside the idle indicator.
    static let floatingShortcutPillAlpha: Double = 0.97
    /// The fill strength of a solid floating pill: the cursor pill and the notice pills.
    static let floatingSolidPillFillAlpha: Double = 0.92
    /// The edge of the cursor pill while the agent acts on screen.
    static let floatingCursorEdgeAlpha: Double = 0.7
    /// The white edge of a solid notice pill.
    static let floatingNoticeEdgeAlpha: Double = 0.24
    /// The warm dark ink of the words and glyph on an amber or green notice fill.
    static let floatingNoticeInkAlpha: Double = 0.95
    /// The glass tint of the loading pill, and of the idle pill under the pointer.
    static let floatingGlassTintHoverAlpha: Double = 0.72
    /// The glass tint of the idle pill at rest.
    static let floatingGlassTintRestAlpha: Double = 0.44
    /// The words on the loading pill and on the transcribing pill.
    static let floatingPillTextAlpha: Double = 0.82
    /// The resting grip gray of the shortcut pill mic capsule.
    static let floatingGripAlpha: Double = 0.82
    /// The idle prompt icon and words at rest.
    static let floatingIdleMarkAlpha: Double = 0.75
    /// The wash of agent activity over an info fill, for the computer use cursor.
    static let agentWashAlpha: Double = 0.16
    /// The accent edge of the notch instruction panel under the camera.
    static let notchEdgeAlpha: Double = 0.5
    /// The raised backdrop over the material of the floating transcript panel.
    static let raisedOverMaterialAlpha: Double = 0.94
    /// The bars of the player waveform that have not played yet.
    static let unplayedBarAlpha: Double = 0.36
    /// The bars between the playhead and the pointer in the player waveform.
    static let previewBarAlpha: Double = 0.5
    /// The line at the pointer over the player waveform.
    static let hoverLineAlpha: Double = 0.5
    /// The bars of a speaker who is not the active one.
    static let inactiveBarAlpha: Double = 0.5
    /// The fill behind a code sample in the settings prompt preview.
    static let promptPreviewWellAlpha: Double = 0.7
    /// The accent edge of a muted detection app button while it is muted.
    static let mutedAccentEdgeAlpha: Double = 0.35
    /// The glyph tint of the dismiss button on a floating panel.
    static let dismissGlyphAlpha: Double = 0.86
    /// The dark fill behind the glyph of the dismiss button on a floating panel.
    static let dismissFillAlpha: Double = 0.70
    /// The white edge of the dismiss button on a floating panel.
    static let dismissEdgeAlpha: Double = 0.55
    /// The band of the loading skeleton sweep over the text it stands for.
    static let loadingShimmerBandAlpha: Double = 0.12
    /// The raised cover over an expired pairing code, so it cannot look scannable.
    static let expiredCodeCoverAlpha: Double = 0.9

    /// The system symbol font for a glyph whose size the caller has already scaled, so SF
    /// Symbols keep the system face without the zoom applying a second time.
    static func symbolFont(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight)
    }

    /// A calendar's stored hex color, parsed into the same sRGB channels as the palette; a
    /// malformed value draws black so a missing calendar color never reads as an accent.
    static func calendarColor(hexString: String) -> Color {
        var h = hexString.trimmingCharacters(in: .whitespacesAndNewlines)
        h = h.hasPrefix("#") ? String(h.dropFirst()) : h
        guard h.count == 6, let value = UInt64(h, radix: 16) else { return .black }
        return Color(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }

    static func title3Semibold() -> Font { metrics.title3Semibold() }
    static func metadataRegular() -> Font { metrics.metadataRegular() }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - 9. CHART MOTION - Chart animation durations in seconds
// ═══════════════════════════════════════════════════════════════
/// The chart motion roles ported from the bklit reference. Every chart reads these values instead
/// of numeric literals, and each role has a Reduce Motion branch that snaps or skips the motion.
enum TranscriberChartMotion {
    // Durations in seconds.
    static let reveal: TimeInterval = 1.1
    static let barStaggerWindow: TimeInterval = 1.2
    static let heatmapSweep: TimeInterval = 1.1
    static let cellSettle: TimeInterval = 0.45
    static let sparklineDraw: TimeInterval = 0.9
    static let pieTick: TimeInterval = 1.4
    static let morph: TimeInterval = 0.5
    static let tooltipFadeOutDelay: TimeInterval = 0.12
    static let tooltipFadeIn: TimeInterval = 0.16
    static let tooltipFadeOut: TimeInterval = 0.12
    static let reducedMotionFade: TimeInterval = 0.12
    static let shimmerSweep: TimeInterval = 1.4

    // EASING  ───────────────────────────────────────────────────
    // The cubic-bezier(0.85, 0, 0.15, 1) curve.
    static let curveX1 = 0.85
    static let curveY1 = 0.0
    static let curveX2 = 0.15
    static let curveY2 = 1.0

    // SPRINGS  ──────────────────────────────────────────────────
    // Spring roles: the crosshair and dot spring at stiffness 300 and damping 30, the tooltip
    // follows with damping 20.
    static let crosshairStiffness = 300.0
    static let crosshairDamping = 30.0
    static let tooltipStiffness = 300.0
    static let tooltipDamping = 20.0

    /// The shared cubic-bezier curve used by the reveal, bar stagger, heatmap sweep, sparkline
    /// draw, morph and shimmer roles.
    static func curve(duration: TimeInterval) -> Animation {
        .timingCurve(curveX1, curveY1, curveX2, curveY2, duration: duration)
    }

    /// A reveal animates over 1100 ms, or snaps to its end state under Reduce Motion.
    static func revealAnimation(reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : curve(duration: reveal)
    }

    /// Each bar grows for the reveal duration after its stagger delay, and the whole set ends at
    /// the stagger window. Reduce Motion snaps every bar.
    static func barDelay(index: Int, count: Int) -> TimeInterval {
        guard count > 1, index > 0 else { return 0 }
        let spread = max(0, barStaggerWindow - reveal)
        return (Double(min(index, count - 1)) / Double(count - 1)) * spread
    }

    static func barAnimation(index: Int, count: Int, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : curve(duration: reveal).delay(barDelay(index: index, count: count))
    }

    /// Heatmap columns sweep left to right over the sweep window, each cell fading in over the
    /// cell settle time. Reduce Motion fades cells at once.
    static func cellDelay(column: Int, columns: Int) -> TimeInterval {
        guard columns > 1, column > 0 else { return 0 }
        let spread = max(0, heatmapSweep - cellSettle)
        return (Double(min(column, columns - 1)) / Double(columns - 1)) * spread
    }

    static func cellAnimation(column: Int, columns: Int, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : curve(duration: cellSettle).delay(cellDelay(column: column, columns: columns))
    }

    /// A data or range change morphs values and the y domain over 500 ms without replaying the
    /// reveal. Reduce Motion snaps to the new values.
    static func morphAnimation(reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : curve(duration: morph)
    }

    /// The crosshair and dot spring, skipped under Reduce Motion.
    static func crosshairAnimation(reduceMotion: Bool) -> Animation? {
        guard !reduceMotion else { return nil }
        return .interpolatingSpring(stiffness: crosshairStiffness, damping: crosshairDamping)
    }

    /// The tooltip panel follows the pointer and fades out after a 120 ms delay. Reduce Motion
    /// skips the spring and uses a short fade.
    static func tooltipAnimation(reduceMotion: Bool) -> Animation? {
        reduceMotion ? .easeOut(duration: reducedMotionFade) : .interpolatingSpring(stiffness: tooltipStiffness, damping: tooltipDamping)
    }

    /// The loading skeleton shimmer is a diagonal sweep. Reduce Motion holds it still.
    static func shimmerAnimation(reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .linear(duration: shimmerSweep).repeatForever(autoreverses: false)
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - 10. CHART METRICS - Chart sizes the components place
// ═══════════════════════════════════════════════════════════════
/// The chart geometry every chart component reads, in unzoomed points. One fixed set of
/// proportions keeps plots, cards and gaps aligned across every chart and window width.
enum TranscriberChartMetrics {
    // The fixed plot and grid geometry.
    static var plotMargin: CGFloat { rem(40) }
    static let preferredAspect = 2.0
    static var gridDashOn: CGFloat { rem(4) }
    static var gridDashOff: CGFloat { rem(4) }
    static let gridRowCount = 5

    // BARS  ─────────────────────────────────────────────────────
    static var barCornerRadius: CGFloat { rem(TranscriberStep.corner4) }
    static let barSlotInset = 0.16
    /// The white laid over a series colour for the peak bar and for today in a streak, so the one
    /// that matters reads lighter without a second hue.
    static let peakWash = 0.6
    /// A streak's earlier days draw the series colour this faint, under the current run.
    static let pastStreakOpacity = 0.33
    static var zeroBarHeight: CGFloat { rem(2) }
    static let dimmedOpacity = 0.3
    static var plotHeight: CGFloat { rem(156) }
    static var plotHeightNarrow: CGFloat { rem(132) }
    /// The drawn plot between its axis lines, for a chart that stands over two lines of text.
    static var plotHeightStory: CGFloat { rem(80) }
    static var plotLeadingMargin: CGFloat { rem(36) }
    static var plotTrailingMargin: CGFloat { rem(TranscriberStep.space12) }
    static var plotTopMargin: CGFloat { rem(TranscriberStep.space12) }
    static var axisLabelGap: CGFloat { rem(TranscriberStep.space10) }
    /// The point size of the axis labels' `metadata` role, unscaled: a font applies the zoom itself.
    static var axisLabelSize: CGFloat { 11 }
    static var chartCardHeight: CGFloat { rem(316) }
    static var chartCardHeightNarrow: CGFloat { rem(284) }
    static var chartCardPadding: CGFloat { rem(TranscriberStep.space20) }
    static var tooltipCornerRadius: CGFloat { rem(TranscriberStep.corner8) }

    // HEATMAP CALENDAR  ─────────────────────────────────────────
    static var cellHeight: CGFloat { rem(24) }
    static var cellHeightNarrow: CGFloat { rem(20) }
    static var cellGap: CGFloat { rem(TranscriberStep.space4) }
    static var cellCornerRadius: CGFloat { rem(TranscriberStep.corner4) }
    /// A cell grows from this share of its full size, so the sweep reads as growth beside its neighbours.
    static let cellEntranceScale = 0.6
    static var heatmapWidth: CGFloat { rem(298) }
    static var heatmapWidthNarrow: CGFloat { rem(266) }
    static var heatmapCardWidth: CGFloat { rem(340) }
    static var heatmapCardHeight: CGFloat { rem(316) }
    static var heatmapCardHeightNarrow: CGFloat { rem(176) }
    static var legendSwatchSize: CGFloat { rem(12) }
    static var legendSwatchRadius: CGFloat { rem(TranscriberStep.corner3) }
    static var legendGap: CGFloat { rem(TranscriberStep.space4) }

    // BAR FILL, SPARKLINES AND DONUT  ───────────────────────────
    /// The opacity a bar's gradient fades to at its base, after bklit's filled bars.
    static let barGradientFloor = 0.45
    static var sparklineWidth: CGFloat { rem(92) }
    static var sparklineWidthNarrow: CGFloat { rem(56) }
    static var sparklineHeight: CGFloat { rem(34) }
    static var sparklineLineWidth: CGFloat { rem(1.5) }
    static let sparklineFillOpacity = 0.28
    /// The share of the height kept free under the lowest point of a sparkline.
    static let sparklineFloor = 0.4
    static var sparklineDotSize: CGFloat { rem(6) }
    static var donutSize: CGFloat { rem(168) }
    static var donutSizeNarrow: CGFloat { rem(132) }
    static var donutThickness: CGFloat { rem(18) }
    /// The gap between donut slices as a fraction of the full turn.
    static let donutSliceGap = 0.006
    /// The hovered slice grows outward by this much.
    static var donutHoverGrowth: CGFloat { rem(4) }
    static var legendDotSize: CGFloat { rem(8) }

    // ACHIEVEMENT BADGES  ───────────────────────────────────────
    static var badgeSize: CGFloat { rem(44) }
    static var badgeSizeLarge: CGFloat { rem(72) }
    static var badgeRingWidth: CGFloat { rem(3) }
    static var achievementCardWidth: CGFloat { rem(380) }
    static var achievementTileMinWidth: CGFloat { rem(220) }
    static var tierPipSize: CGFloat { rem(8) }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - 11. MOTION AND ARTWORK - Artwork motion tokens and easing curves
// ═══════════════════════════════════════════════════════════════

extension TranscriberTheme {
    /// Motion tokens for the ported overlay artwork: pop-up timing, entrance durations, urgency
    /// windows and spring bounce. Durations are seconds and, like opacities, never follow the
    /// zoom. `TranscriberMotion.animation(_:reduceMotion:)` removes every one under Reduce Motion.
    /// Chrome motion stays in `TranscriberMotion`.
    enum MotionTokens {
        /// Pop-up entrance duration, and the scale step when a pop-up opens.
        static let popIn: TimeInterval = 0.2
        static let popScale = 0.965

        /// Entrance style durations and delays, with the spring bounce for the three spring styles.
        static let riseDuration: TimeInterval = 0.7
        static let bloomDuration: TimeInterval = 1.1
        static let driftDuration: TimeInterval = 1.6
        static let dropDuration: TimeInterval = 0.8
        static let typewriterDuration: TimeInterval = 0.12
        static let entranceDelay: TimeInterval = 0.05
        static let driftDelay: TimeInterval = 0.1
        static let riseBounce = 0.25
        static let bloomBounce = 0.1
        static let dropBounce = 0.45

        /// The urgency window before a meeting, the go moment, the start sweep and the settle
        /// time after the start.
        static let urgencyWindow: TimeInterval = 60
        static let goMoment: TimeInterval = 1.6
        static let urgencySweep: TimeInterval = 1.6
        static let settleAfterStart: TimeInterval = 8
    }

    /// Named easing curves for the ported overlay artwork, as cubic bezier control points.
    enum EasingTokens {
        struct Curve: Equatable {
            let x1: Double
            let y1: Double
            let x2: Double
            let y2: Double

            /// The SwiftUI timing curve for this bezier at a duration in seconds.
            func animation(duration: TimeInterval) -> Animation {
                .timingCurve(x1, y1, x2, y2, duration: duration)
            }
        }

        /// Standard ease-out, easing in and out, and linear, matching the curves Veil's motion
        /// used.
        static let standard = Curve(x1: 0, y1: 0, x2: 0.58, y2: 1)
        static let soft = Curve(x1: 0.42, y1: 0, x2: 0.58, y2: 1)
        static let linear = Curve(x1: 0, y1: 0, x2: 1, y2: 1)
    }

    /// Glow, glass and shader quality tokens for the ported overlay artwork. Glass and glow are
    /// admitted only inside overlay artwork. Lists, forms, settings and every other chrome
    /// surface keep the opaque colour roles. Shader tiers are fractions of the screen's Retina
    /// pixels: the floor, the usual ceiling and the full-scale ceiling.
    enum ArtworkTokens {
        /// Tint, fill and border opacities of the glass overlay surface.
        static let glassTintOpacity = 0.28
        static let glassFillOpacity = 0.05
        static let glassBorderOpacity = 0.20

        /// The least the veil darkens the blurred desktop behind it.
        static let desktopDimFloor = 0.55
        /// The plain dark layer over the sharp desktop when macOS reduces transparency.
        static let desktopDimReducedTransparency = 0.75

        /// Urgency glow at rest, the build-up boost, the radius and the radius growth.
        static let glowRestOpacity = 0.55
        static let glowBoost = 0.5
        static let glowRadius = CGFloat(22)
        static let glowRadiusGrowth = 0.4

        /// Synthwave sun glow at rest and how far build-up and a flare widen it, and the
        /// softer glow on the horizon grid lines.
        static let sunGlowRadius = CGFloat(60)
        static let sunGlowBuildUpGrowth = CGFloat(50)
        static let sunGlowFlareGrowth = CGFloat(120)
        static let gridGlowRadius = CGFloat(6)

        /// Shader quality tiers and the GPU frame thresholds that move between them, in
        /// milliseconds.
        static let shaderScaleFloor = 0.25
        static let shaderScaleStandard = 0.50
        static let shaderScaleFull = 1.0
        static let shaderSlowFrameMs = 2.2
        static let shaderCheapFrameMs = 0.9
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - 12. NOTE TEXT COLORS - The inks of a colored word on paper
// ═══════════════════════════════════════════════════════════════

extension NotesTextColor {
    /// The same color on white paper, where the screen colors are too pale to read.
    var paperValue: Int {
        switch self {
        case .gray: return TranscriberPalette.paperGrayHex
        case .amber: return TranscriberPalette.paperAmberHex
        case .coral: return TranscriberPalette.paperCoralHex
        case .green: return TranscriberPalette.paperGreenHex
        case .blue: return TranscriberPalette.paperBlueHex
        case .violet: return TranscriberPalette.paperVioletHex
        }
    }

    var paperInk: Color { Color(hex: paperValue) }
    var paperHex: String { String(format: "#%06X", paperValue) }
}
