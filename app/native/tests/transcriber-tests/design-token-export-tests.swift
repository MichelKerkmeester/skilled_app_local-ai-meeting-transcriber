// ───────────────────────────────────────────────────────────────
// MODULE: Design Token Export Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import HeadlessPresentationTestSupport
import SwiftUI
import Testing
@testable import TranscriberApp

/// Swift stays the source of the tokens, and `TranscriberTokenCatalog` is the one list. The
/// design system publishes a copy in the W3C design tokens format, laid out as Figma variable
/// collections, so a designer can import it and the HTML catalogue can read it. The copy, the
/// token tables in DESIGN.md and the HTML swatches are built here from the catalog and compared
/// byte for byte with the committed files, so a token change and its publications land in one
/// commit.
@MainActor
@Suite("Design token export", .serialized)
struct DesignTokenExportTests {
    /// The regenerate command a failing comparison prints.
    static let regenerate = "TRANSCRIBER_WRITE_TOKENS=1 swift test --package-path app/native --filter DesignTokenExportTests"

    // MARK: - Ordered JSON

    /// A JSON value that keeps its keys in the order they were written, so the file reads in the
    /// theme's own order and the comparison is byte for byte.
    indirect enum Node: Equatable {
        case object([(String, Node)])
        case string(String)
        case number(Double)
        case array([Node])

        static func == (lhs: Node, rhs: Node) -> Bool { lhs.json() == rhs.json() }

        func json(indent: Int = 0) -> String {
            let pad = String(repeating: "  ", count: indent)
            switch self {
            case .string(let text): return Self.quoted(text)
            case .number(let value): return Self.format(value)
            case .array(let items): return "[" + items.map { $0.json() }.joined(separator: ", ") + "]"
            case .object(let pairs):
                guard !pairs.isEmpty else { return "{}" }
                let inner = String(repeating: "  ", count: indent + 1)
                let body = pairs.map { "\(inner)\(Self.quoted($0.0)): \($0.1.json(indent: indent + 1))" }
                return "{\n" + body.joined(separator: ",\n") + "\n\(pad)}"
            }
        }

        /// Four decimals at most and no trailing zeros, so a value never reads 0.18999999.
        static func format(_ value: Double) -> String {
            if value == value.rounded() { return String(Int(value)) }
            var text = String(format: "%.4f", value)
            while text.hasSuffix("0") { text.removeLast() }
            if text.hasSuffix(".") { text.removeLast() }
            return text
        }

        static func quoted(_ text: String) -> String {
            var out = "\""
            for scalar in text.unicodeScalars {
                switch scalar {
                case "\"": out += "\\\""
                case "\\": out += "\\\\"
                case "\n": out += "\\n"
                default: out.unicodeScalars.append(scalar)
                }
            }
            return out + "\""
        }
    }

    // MARK: - What the theme exports

    /// The primitive tier, by its Swift name without the `Hex` suffix.
    static let primitives: [(name: String, hex: Int)] = [
        ("paperGray", TranscriberPalette.paperGrayHex),
        ("paperAmber", TranscriberPalette.paperAmberHex),
        ("paperCoral", TranscriberPalette.paperCoralHex),
        ("paperGreen", TranscriberPalette.paperGreenHex),
        ("paperBlue", TranscriberPalette.paperBlueHex),
        ("paperViolet", TranscriberPalette.paperVioletHex),
        ("warmVoid", TranscriberPalette.warmVoidHex), ("warmInk", TranscriberPalette.warmInkHex),
        ("warmObsidian", TranscriberPalette.warmObsidianHex), ("warmHover", TranscriberPalette.warmHoverHex),
        ("warmGraphite", TranscriberPalette.warmGraphiteHex), ("warmSelected", TranscriberPalette.warmSelectedHex),
        ("warmListHairline", TranscriberPalette.warmListHairlineHex), ("slate", TranscriberPalette.slateHex),
        ("iron", TranscriberPalette.ironHex), ("ash", TranscriberPalette.ashHex), ("smoke", TranscriberPalette.smokeHex),
        ("liftedSmoke", TranscriberPalette.liftedSmokeHex), ("white", TranscriberPalette.whiteHex),
        ("mist", TranscriberPalette.mistHex),
        ("coral", TranscriberPalette.coralHex),
        ("amber", TranscriberPalette.amberHex), ("successGreen", TranscriberPalette.successGreenHex),
        ("infoBlue", TranscriberPalette.infoBlueHex), ("sand", TranscriberPalette.sandHex),
        ("claudeBrand", TranscriberPalette.claudeBrandHex),
        ("voidBlack", TranscriberPalette.voidBlackHex),
        ("warmDarkInk", TranscriberPalette.warmDarkInkHex), ("gripGray", TranscriberPalette.gripGrayHex),
        ("deepTeal", TranscriberPalette.deepTealHex), ("midTeal", TranscriberPalette.midTealHex),
        ("meadow", TranscriberPalette.meadowHex), ("teal", TranscriberPalette.tealHex),
        ("lime", TranscriberPalette.limeHex), ("violet", TranscriberPalette.violetHex),
        ("rose", TranscriberPalette.roseHex),
    ]

    /// Every color role a screen reads, in the theme's order. Each one is resolved the way the
    /// app draws it, so a derived role such as `accentText` exports the value on screen.
    static var colorRoles: [(name: String, color: Color)] {
        [
            ("backgroundDeep", TranscriberTheme.backgroundDeep), ("backgroundBase", TranscriberTheme.backgroundBase),
            ("backgroundRaised", TranscriberTheme.backgroundRaised), ("backgroundHover", TranscriberTheme.backgroundHover),
            ("surfacePrimary", TranscriberTheme.surfacePrimary), ("surfaceSelected", TranscriberTheme.surfaceSelected),
            ("surfaceBorder", TranscriberTheme.surfaceBorder), ("borderStrong", TranscriberTheme.borderStrong),
            ("listHairline", TranscriberTheme.listHairline), ("listBorder", TranscriberTheme.listBorder),
            ("listIron", TranscriberTheme.listIron),
            ("textPrimary", TranscriberTheme.textPrimary),
            ("textTertiary", TranscriberTheme.textTertiary), ("textPlaceholder", TranscriberTheme.textPlaceholder),
            ("textRow", TranscriberTheme.textRow),
            ("textSelection", TranscriberTheme.textSelection),
            ("defaultAccent", TranscriberTheme.defaultAccent), ("accent", TranscriberTheme.accent),
            ("toggleAccent", TranscriberTheme.toggleAccent), ("onAccent", TranscriberTheme.onAccent),
            ("accentText", TranscriberTheme.accentText), ("infoText", TranscriberTheme.infoText),
            ("violetText", TranscriberTheme.violetText),
            ("accentSubtle", TranscriberTheme.accentSubtle), ("searchHighlight", TranscriberTheme.searchHighlight),
            ("scrim", TranscriberTheme.scrim),
            ("topHighlight", TranscriberTheme.topHighlight),
            ("chartGrid", TranscriberTheme.chartGrid), ("chartAxisLabel", TranscriberTheme.chartAxisLabel),
            ("chartCrosshair", TranscriberTheme.chartCrosshair), ("chartSeries", TranscriberTheme.chartSeries),
            ("chartTrack", TranscriberTheme.chartTrack),
            ("chartSequential1", TranscriberTheme.chartSequential1), ("chartSequential2", TranscriberTheme.chartSequential2),
            ("chartSequential3", TranscriberTheme.chartSequential3), ("chartSequential4", TranscriberTheme.chartSequential4),
            ("chartSequential5", TranscriberTheme.chartSequential5),
            ("chartCategory1", TranscriberTheme.chartCategory1), ("chartCategory2", TranscriberTheme.chartCategory2),
            ("chartCategory3", TranscriberTheme.chartCategory3), ("chartCategory4", TranscriberTheme.chartCategory4),
            ("chartCategory5", TranscriberTheme.chartCategory5), ("chartCategory6", TranscriberTheme.chartCategory6),
            ("chartCategory7", TranscriberTheme.chartCategory7),
            ("chartCategoryRest", TranscriberTheme.chartCategoryRest),
            ("recording", TranscriberTheme.recording), ("transcribing", TranscriberTheme.transcribing),
            ("success", TranscriberTheme.success), ("info", TranscriberTheme.info),
            ("upcoming", TranscriberTheme.upcoming),
            ("claudeBrand", TranscriberTheme.claudeBrand),
            ("storageDatabase", TranscriberTheme.storageDatabase), ("storageWaveformCache", TranscriberTheme.storageWaveformCache),
            ("storageOther", TranscriberTheme.storageOther),
            ("recordingFill", TranscriberTheme.recordingFill), ("onRecordingFill", TranscriberTheme.onRecordingFill),

            ("destructiveText", TranscriberTheme.destructiveText), ("successText", TranscriberTheme.successText),
            ("warningText", TranscriberTheme.warningText), ("warningBorder", TranscriberTheme.warningBorder),
            ("shadow", TranscriberTheme.shadow), ("hardwareBlack", TranscriberTheme.hardwareBlack),
            ("printFooterInk", TranscriberTheme.printFooterInk), ("dictationDivider", TranscriberTheme.dictationDivider),
        ]
    }

    /// The opacity roles, so a tint in Figma carries the strength the app draws.
    static let opacities: [(name: String, value: Double)] = [
        ("surfaceBorderAlpha", Double(TranscriberTheme.surfaceBorderAlpha)),
        ("borderStrongAlpha", Double(TranscriberTheme.borderStrongAlpha)),
        ("accentTintRest", TranscriberTheme.accentTintRest), ("accentTintHover", TranscriberTheme.accentTintHover),
        ("accentTintPressed", TranscriberTheme.accentTintPressed),
        ("stateOverlayHover", TranscriberTheme.stateOverlayHover),
        ("stateOverlayPressed", TranscriberTheme.stateOverlayPressed),
        ("disabledGraphic", TranscriberTheme.disabledGraphic),
        ("searchHighlightOpacity", TranscriberTheme.searchHighlightOpacity),
        ("scrimOpacity", TranscriberTheme.scrimOpacity), ("topHighlightOpacity", TranscriberTheme.topHighlightOpacity),
        ("floatingPausedMarkAlpha", TranscriberTheme.floatingPausedMarkAlpha),
        ("floatingPillStrokeAlpha", TranscriberTheme.floatingPillStrokeAlpha),
        ("floatingBarFillAlpha", TranscriberTheme.floatingBarFillAlpha),
        ("liveBorderAlpha", TranscriberTheme.liveBorderAlpha),
        ("floatingShortcutPillAlpha", TranscriberTheme.floatingShortcutPillAlpha),
        ("floatingSolidPillFillAlpha", TranscriberTheme.floatingSolidPillFillAlpha),
        ("floatingCursorEdgeAlpha", TranscriberTheme.floatingCursorEdgeAlpha),
        ("floatingNoticeEdgeAlpha", TranscriberTheme.floatingNoticeEdgeAlpha),
        ("floatingNoticeInkAlpha", TranscriberTheme.floatingNoticeInkAlpha),
        ("floatingGlassTintHoverAlpha", TranscriberTheme.floatingGlassTintHoverAlpha),
        ("floatingGlassTintRestAlpha", TranscriberTheme.floatingGlassTintRestAlpha),
        ("floatingPillTextAlpha", TranscriberTheme.floatingPillTextAlpha),
        ("floatingGripAlpha", TranscriberTheme.floatingGripAlpha),
        ("floatingIdleMarkAlpha", TranscriberTheme.floatingIdleMarkAlpha),
        ("agentWashAlpha", TranscriberTheme.agentWashAlpha),
        ("notchEdgeAlpha", TranscriberTheme.notchEdgeAlpha),
        ("raisedOverMaterialAlpha", TranscriberTheme.raisedOverMaterialAlpha),
        ("unplayedBarAlpha", TranscriberTheme.unplayedBarAlpha),
        ("previewBarAlpha", TranscriberTheme.previewBarAlpha),
        ("hoverLineAlpha", TranscriberTheme.hoverLineAlpha),
        ("inactiveBarAlpha", TranscriberTheme.inactiveBarAlpha),
        ("promptPreviewWellAlpha", TranscriberTheme.promptPreviewWellAlpha),
        ("mutedAccentEdgeAlpha", TranscriberTheme.mutedAccentEdgeAlpha),
        ("dismissGlyphAlpha", TranscriberTheme.dismissGlyphAlpha),
        ("dismissFillAlpha", TranscriberTheme.dismissFillAlpha),
        ("dismissEdgeAlpha", TranscriberTheme.dismissEdgeAlpha),
        ("loadingShimmerBandAlpha", TranscriberTheme.loadingShimmerBandAlpha),
        ("expiredCodeCoverAlpha", TranscriberTheme.expiredCodeCoverAlpha),
        ("todayRowWash", TranscriberTheme.todayRowWash),
        ("statusFill", TranscriberTheme.statusFill), ("statusBorder", TranscriberTheme.statusBorder),
        ("warningTintRest", TranscriberTheme.warningTintRest),
        ("destructiveTintRest", TranscriberTheme.destructiveTintRest), ("destructiveTintHover", TranscriberTheme.destructiveTintHover),
        ("destructiveTintPressed", TranscriberTheme.destructiveTintPressed),
        ("opacityFaint", TranscriberTheme.opacityFaint), ("opacitySubtle", TranscriberTheme.opacitySubtle),
        ("opacityLight", TranscriberTheme.opacityLight), ("opacityMedium", TranscriberTheme.opacityMedium),
        ("opacityStrong", TranscriberTheme.opacityStrong), ("opacityHeavy", TranscriberTheme.opacityHeavy),
        ("eventTint", TranscriberTheme.eventTint), ("eventTintPast", TranscriberTheme.eventTintPast),
        ("eventTintActive", TranscriberTheme.eventTintActive), ("eventTintPending", TranscriberTheme.eventTintPending),
        ("eventBarPast", TranscriberTheme.eventBarPast),
    ]

    /// Lengths at actual size. Figma has no zoom, so the export is the 100 percent scale.
    static var lengths: [(group: String, name: String, value: CGFloat)] {
        let m = TranscriberMetrics.fixed
        let theme: [(group: String, name: String, value: CGFloat)] = [
            ("spacing", "spacing2", m.spacing2), ("spacing", "spacing3", m.spacing3),
            ("spacing", "spacing4", m.spacing4), ("spacing", "spacing5", m.spacing5),
            ("spacing", "spacing6", m.spacing6),
            ("spacing", "spacing8", m.spacing8), ("spacing", "spacing9", m.spacing9),
            ("spacing", "spacing10", m.spacing10), ("spacing", "spacing12", m.spacing12),
            ("spacing", "spacing14", m.spacing14),
            ("spacing", "spacing16", m.spacing16), ("spacing", "spacing20", m.spacing20),
            ("spacing", "spacing24", m.spacing24), ("spacing", "spacing32", m.spacing32),
            ("radius", "cornerMicro", m.cornerMicro), ("radius", "cornerTiny", m.cornerTiny),
            ("radius", "cornerSmall", m.cornerSmall),
            ("radius", "cornerSelection", m.cornerSelection),
            ("radius", "cornerMedium", m.cornerMedium), ("radius", "cornerPanel", m.cornerPanel),
            ("radius", "cornerLarge", m.cornerLarge), ("radius", "cornerXL", m.cornerXL),
            ("radius", "cornerButton", m.cornerButton),
            ("radius", "cornerLink", m.cornerLink),
            ("radius", "cornerUtility", m.cornerUtility),
            ("radius", "cornerField", m.cornerField),
            ("radius", "cornerClose", m.cornerClose),
            ("radius", "cornerGroup", m.cornerGroup),
            ("radius", "cornerTrigger", m.cornerTrigger),
            ("radius", "cornerMenu", m.cornerMenu),
            ("radius", "cornerMenuRow", m.cornerMenuRow),
            ("radius", "cornerDatePanel", m.cornerDatePanel),
            ("radius", "cornerTag", m.cornerTag),
            ("radius", "cornerTagCount", m.cornerTagCount),
            ("radius", "cornerBadge", m.cornerBadge),
            ("radius", "cornerKeyCap", m.cornerKeyCap),
            ("radius", "cornerCard", m.cornerCard),
            ("radius", "cornerCardNested", m.cornerCardNested),
            ("radius", "cornerTable", m.cornerTable),
            ("radius", "cornerSelectedRow", m.cornerSelectedRow),
            ("radius", "cornerDialog", m.cornerDialog),
            ("radius", "cornerFloatingPanel", m.cornerFloatingPanel),
            ("radius", "cornerEventBlock", m.cornerEventBlock),
            ("radius", "cornerBubble", m.cornerBubble),
            ("radius", "cornerTab", m.cornerTab),
            ("radius", "cornerNavRow", m.cornerNavRow),
            ("size", "controlHeight", m.controlHeight), ("size", "compactControlHeight", m.compactControlHeight),
            ("size", "largeControlHeight", m.largeControlHeight),
            ("size", "hairline", m.hairline), ("size", "focusRingWidth", m.focusRingWidth),
            ("size", "focusRingGap", m.focusRingGap), ("size", "glyphMicro", m.glyphMicro),
            ("size", "glyphSmall", m.glyphSmall),
            ("size", "glyphMedium", m.glyphMedium), ("size", "glyphLarge", m.glyphLarge),
            ("size", "glyphDisplay", m.glyphDisplay), ("size", "glyphAppIcon", m.glyphAppIcon),
            ("layout", "pageTop", m.pageTop), ("layout", "pageInset", m.pageInset),
            ("layout", "readingWidth", m.readingWidth), ("layout", "editorColumnMaxWidth", m.editorColumnMaxWidth),
            ("layout", "pageMaxWidth", m.pageMaxWidth), ("layout", "pageWideMaxWidth", m.pageWideMaxWidth),
            ("layout", "draftEditorMinimumHeight", m.draftEditorMinimumHeight),
            ("layout", "draftSheetWidth", m.draftSheetWidth),
            ("setup", "setupContentWidth", m.setupContentWidth),
            ("setup", "setupContentTopPadding", m.setupContentTopPadding),
            ("setup", "setupCardVerticalPadding", m.setupCardVerticalPadding),
            ("setup", "setupCheckboxSize", m.setupCheckboxSize),
            ("setup", "setupCheckboxCheckSize", m.setupCheckboxCheckSize),
            ("setup", "setupCheckboxCorner", m.setupCheckboxCorner),
            ("setup", "setupRadioSize", m.setupRadioSize),
            ("setup", "setupRadioDotSize", m.setupRadioDotSize),
            ("setup", "setupDownloadGlyphSize", m.setupDownloadGlyphSize),
            ("setup", "setupLiveDotSize", m.setupLiveDotSize),
            ("setup", "setupChipRowGap", m.setupChipRowGap),
            ("setup", "setupWaveformHeight", m.setupWaveformHeight),
            ("setup", "setupWaveformBarWidth", m.setupWaveformBarWidth),
            ("setup", "setupWaveformPitch", m.setupWaveformPitch),
            ("setup", "setupWaveformCorner", m.setupWaveformCorner),
            ("setup", "setupWaveformMinHeight", m.setupWaveformMinHeight),
            ("chat", "chatSidebarWidth", TranscriberChatLayout.sidebarWidth),
            ("chat", "chatConversationMinimumWidth", TranscriberChatLayout.conversationMinimumWidth),
            ("chat", "chatInspectorWidth", TranscriberChatLayout.inspectorWidth),
            ("chat", "chatDockMinimumWidth", TranscriberChatLayout.dockMinimumWidth),
            ("chat", "chatHistorySearchHeight", TranscriberChatLayout.historySearchHeight),
            ("chat", "chatHistoryFooterHeight", TranscriberChatLayout.historyFooterHeight),
            ("chat", "chatComposerMinimumHeight", TranscriberChatLayout.composerMinimumHeight),
            ("chat", "chatHeaderHeight", TranscriberChatLayout.headerHeight),
            ("markdown", "markdownBlockSpacing", m.markdownBlockSpacing),
            ("markdown", "markdownBlankHeight", m.markdownBlankHeight),
            ("markdown", "markdownHeadingTop1", m.markdownHeadingTop1),
            ("markdown", "markdownHeadingTop2", m.markdownHeadingTop2),
            ("markdown", "markdownHeadingTop3", m.markdownHeadingTop3),
            ("markdown", "markdownHeadingTop4", m.markdownHeadingTop4),
            ("markdown", "markdownHeadingTop5", m.markdownHeadingTop5),
            ("markdown", "markdownHeadingTop6", m.markdownHeadingTop6),
        ]
        let rows: [(group: String, name: String, value: CGFloat)] = TranscriberRowHeight.allCases.map {
            (group: "ladder", name: "rowHeight\(named($0))", value: $0.height)
        }
        let faces: [(group: String, name: String, value: CGFloat)] = TranscriberAvatarSize.allCases.map {
            (group: "ladder", name: "avatar\(named($0))", value: $0.side)
        }
        return theme + rows + faces
    }

    /// The chart motion and chart geometry roles, exported as one Motion collection so a designer
    /// can read the exact values the charts animate and draw with.
    static var motion: [(name: String, value: Double)] {
        [
            ("reveal", TranscriberChartMotion.reveal),
            ("barStaggerWindow", TranscriberChartMotion.barStaggerWindow),
            ("heatmapSweep", TranscriberChartMotion.heatmapSweep),
            ("cellSettle", TranscriberChartMotion.cellSettle),
            ("sparklineDraw", TranscriberChartMotion.sparklineDraw),
            ("pieTick", TranscriberChartMotion.pieTick),
            ("morph", TranscriberChartMotion.morph),
            ("tooltipFadeOutDelay", TranscriberChartMotion.tooltipFadeOutDelay),
            ("tooltipFadeIn", TranscriberChartMotion.tooltipFadeIn),
            ("tooltipFadeOut", TranscriberChartMotion.tooltipFadeOut),
            ("reducedMotionFade", TranscriberChartMotion.reducedMotionFade),
            ("shimmerSweep", TranscriberChartMotion.shimmerSweep),
            ("curveX1", TranscriberChartMotion.curveX1),
            ("curveY1", TranscriberChartMotion.curveY1),
            ("curveX2", TranscriberChartMotion.curveX2),
            ("curveY2", TranscriberChartMotion.curveY2),
            ("crosshairStiffness", TranscriberChartMotion.crosshairStiffness),
            ("crosshairDamping", TranscriberChartMotion.crosshairDamping),
            ("tooltipStiffness", TranscriberChartMotion.tooltipStiffness),
            ("tooltipDamping", TranscriberChartMotion.tooltipDamping),
            ("chartPlotMargin", Double(TranscriberChartMetrics.plotMargin)),
            ("chartPreferredAspect", TranscriberChartMetrics.preferredAspect),
            ("chartGridDashOn", Double(TranscriberChartMetrics.gridDashOn)),
            ("chartGridDashOff", Double(TranscriberChartMetrics.gridDashOff)),
            ("chartGridRowCount", Double(TranscriberChartMetrics.gridRowCount)),
            ("chartBarCornerRadius", Double(TranscriberChartMetrics.barCornerRadius)),
            ("chartBarSlotInset", TranscriberChartMetrics.barSlotInset),
            ("chartPeakWash", TranscriberChartMetrics.peakWash),
            ("chartPastStreakOpacity", TranscriberChartMetrics.pastStreakOpacity),
            ("chartZeroBarHeight", Double(TranscriberChartMetrics.zeroBarHeight)),
            ("chartDimmedOpacity", TranscriberChartMetrics.dimmedOpacity),
            ("chartPlotHeight", Double(TranscriberChartMetrics.plotHeight)),
            ("chartPlotHeightNarrow", Double(TranscriberChartMetrics.plotHeightNarrow)),
            ("chartPlotHeightStory", Double(TranscriberChartMetrics.plotHeightStory)),
            ("chartPlotLeadingMargin", Double(TranscriberChartMetrics.plotLeadingMargin)),
            ("chartPlotTrailingMargin", Double(TranscriberChartMetrics.plotTrailingMargin)),
            ("chartPlotTopMargin", Double(TranscriberChartMetrics.plotTopMargin)),
            ("chartAxisLabelGap", Double(TranscriberChartMetrics.axisLabelGap)),
            ("chartAxisLabelSize", Double(TranscriberChartMetrics.axisLabelSize)),
            ("chartCardHeight", Double(TranscriberChartMetrics.chartCardHeight)),
            ("chartCardHeightNarrow", Double(TranscriberChartMetrics.chartCardHeightNarrow)),
            ("chartCardPadding", Double(TranscriberChartMetrics.chartCardPadding)),
            ("chartTooltipCornerRadius", Double(TranscriberChartMetrics.tooltipCornerRadius)),
            ("chartCellHeight", Double(TranscriberChartMetrics.cellHeight)),
            ("chartCellHeightNarrow", Double(TranscriberChartMetrics.cellHeightNarrow)),
            ("chartCellGap", Double(TranscriberChartMetrics.cellGap)),
            ("chartCellCornerRadius", Double(TranscriberChartMetrics.cellCornerRadius)),
            ("chartCellEntranceScale", TranscriberChartMetrics.cellEntranceScale),
            ("chartHeatmapWidth", Double(TranscriberChartMetrics.heatmapWidth)),
            ("chartHeatmapWidthNarrow", Double(TranscriberChartMetrics.heatmapWidthNarrow)),
            ("chartHeatmapCardWidth", Double(TranscriberChartMetrics.heatmapCardWidth)),
            ("chartHeatmapCardHeight", Double(TranscriberChartMetrics.heatmapCardHeight)),
            ("chartHeatmapCardHeightNarrow", Double(TranscriberChartMetrics.heatmapCardHeightNarrow)),
            ("chartLegendSwatchSize", Double(TranscriberChartMetrics.legendSwatchSize)),
            ("chartLegendSwatchRadius", Double(TranscriberChartMetrics.legendSwatchRadius)),
            ("chartLegendGap", Double(TranscriberChartMetrics.legendGap)),
            ("chartBarGradientFloor", TranscriberChartMetrics.barGradientFloor),
            ("chartSparklineWidth", Double(TranscriberChartMetrics.sparklineWidth)),
            ("chartSparklineWidthNarrow", Double(TranscriberChartMetrics.sparklineWidthNarrow)),
            ("chartSparklineHeight", Double(TranscriberChartMetrics.sparklineHeight)),
            ("chartSparklineLineWidth", Double(TranscriberChartMetrics.sparklineLineWidth)),
            ("chartSparklineFillOpacity", TranscriberChartMetrics.sparklineFillOpacity),
            ("chartSparklineFloor", TranscriberChartMetrics.sparklineFloor),
            ("chartSparklineDotSize", Double(TranscriberChartMetrics.sparklineDotSize)),
            ("chartDonutSize", Double(TranscriberChartMetrics.donutSize)),
            ("chartDonutSizeNarrow", Double(TranscriberChartMetrics.donutSizeNarrow)),
            ("chartDonutThickness", Double(TranscriberChartMetrics.donutThickness)),
            ("chartDonutSliceGap", TranscriberChartMetrics.donutSliceGap),
            ("chartDonutHoverGrowth", Double(TranscriberChartMetrics.donutHoverGrowth)),
            ("chartLegendDotSize", Double(TranscriberChartMetrics.legendDotSize)),
            ("chartBadgeSize", Double(TranscriberChartMetrics.badgeSize)),
            ("chartBadgeSizeLarge", Double(TranscriberChartMetrics.badgeSizeLarge)),
            ("chartBadgeRingWidth", Double(TranscriberChartMetrics.badgeRingWidth)),
            ("chartAchievementCardWidth", Double(TranscriberChartMetrics.achievementCardWidth)),
            ("chartAchievementTileMinWidth", Double(TranscriberChartMetrics.achievementTileMinWidth)),
            ("chartTierPipSize", Double(TranscriberChartMetrics.tierPipSize)),
        ]
    }

    /// The fluid page lengths: the two limits and the share of the container width.
    static var fluid: [(name: String, value: Double)] {
        let roles: [(String, TranscriberFluidLength)] = [
            ("pageGutter", .pageGutter), ("fluidCardGap", .fluidCardGap), ("columnGap", .columnGap),
            ("sideColumn", .sideColumn), ("sidePanel", .sidePanel),
        ]
        return roles.flatMap { role, length -> [(name: String, value: Double)] in
            [(name: "\(role)Minimum", value: Double(length.minimum)),
             (name: "\(role)Share", value: Double(length.share)),
             (name: "\(role)Maximum", value: Double(length.maximum))]
        }
    }

    /// A case name with its first letter raised, to follow the group word of a token name.
    private static func named(_ value: Any) -> String {
        let name = String(describing: value)
        return name.prefix(1).uppercased() + name.dropFirst()
    }

    /// The motion of the app's chrome, in seconds, and the scale of a pressed control.
    static let chromeMotion: [(name: String, value: Double)] = [
        ("feedbackDuration", TranscriberMotion.feedbackDuration),
        ("navigationDuration", TranscriberMotion.navigationDuration),
        ("revealDuration", TranscriberMotion.revealDuration),
        ("pressInDuration", TranscriberMotion.pressInDuration),
        ("pressReleaseDuration", TranscriberMotion.pressReleaseDuration),
        ("hoverDuration", TranscriberMotion.hoverDuration),
        ("completionSweepDuration", TranscriberMotion.completionSweepDuration),
        ("edgeGlowDuration", TranscriberMotion.edgeGlowDuration),
        ("pressedScale", Double(TranscriberMotion.pressedScale)),
    ]

    /// The black shadow of each elevation: its opacity, radius and downward offset.
    static let elevations: [(name: String, level: TranscriberElevation)] = [
        ("drag", .drag), ("floating", .floating), ("overlay", .overlay), ("spotlight", .spotlight),
    ]

    /// The page grid in plain points.
    static let grid: [(name: String, value: Double)] = [
        ("barHeight", Double(TranscriberPageGrid.barHeight)),
        ("barTitleInset", Double(TranscriberPageGrid.barTitleInset)),
        ("pathRowHeight", Double(TranscriberPageGrid.pathRowHeight)),
        ("actionsRowHeight", Double(TranscriberPageGrid.actionsRowHeight)),
        ("searchRowHeight", Double(TranscriberPageGrid.searchRowHeight)),
        ("pageBarInset", Double(TranscriberPageGrid.pageBarInset)),
        ("pageBarHeight", Double(TranscriberPageGrid.pageBarHeight)),
        ("gutter", Double(TranscriberPageGrid.gutter)),
        ("listPlateInset", Double(TranscriberPageGrid.listPlateInset)),
        ("listTextInset", Double(TranscriberPageGrid.listTextInset)),
        ("sideListInset", Double(TranscriberPageGrid.sideListInset)),
        ("contentTop", Double(TranscriberPageGrid.contentTop)),
        ("cardGap", Double(TranscriberPageGrid.cardGap)),
        ("readingColumn", Double(TranscriberPageGrid.readingColumn)),
        ("readingText", Double(TranscriberPageGrid.readingText)),
        ("formColumn", Double(TranscriberPageGrid.formColumn)),
        ("wideColumn", Double(TranscriberPageGrid.wideColumn)),
        ("mainListMinimum", Double(TranscriberPageGrid.mainListMinimum)),
        ("previewCompact", Double(TranscriberPageGrid.previewCompact)),
        ("preview", Double(TranscriberPageGrid.preview)),
        ("previewMaximum", Double(TranscriberPageGrid.previewMaximum)),
        ("previewGrowthStart", Double(TranscriberPageGrid.previewGrowthStart)),
        ("previewGrowth", Double(TranscriberPageGrid.previewGrowth)),
        ("narrowBreakpoint", Double(TranscriberPageGrid.narrowBreakpoint)),
        ("twoColumnBreakpoint", Double(TranscriberPageGrid.twoColumnBreakpoint)),
    ]

    /// The exported key of a chart metric role: its Swift name with the `chart` prefix.
    static func metricExportName(_ name: String) -> String {
        name.hasPrefix("chart") ? name : "chart" + name.prefix(1).uppercased() + String(name.dropFirst())
    }

    /// Motion tokens for the ported overlay artwork, in seconds or unitless. Every static let in
    /// the theme's motion and artwork section must appear in one of these three lists.
    static let motionTokens: [(name: String, value: Double)] = [
        ("popIn", TranscriberTheme.MotionTokens.popIn),
        ("popScale", TranscriberTheme.MotionTokens.popScale),
        ("riseDuration", TranscriberTheme.MotionTokens.riseDuration), ("bloomDuration", TranscriberTheme.MotionTokens.bloomDuration),
        ("driftDuration", TranscriberTheme.MotionTokens.driftDuration), ("dropDuration", TranscriberTheme.MotionTokens.dropDuration),
        ("typewriterDuration", TranscriberTheme.MotionTokens.typewriterDuration), ("entranceDelay", TranscriberTheme.MotionTokens.entranceDelay),
        ("driftDelay", TranscriberTheme.MotionTokens.driftDelay), ("riseBounce", TranscriberTheme.MotionTokens.riseBounce),
        ("bloomBounce", TranscriberTheme.MotionTokens.bloomBounce), ("dropBounce", TranscriberTheme.MotionTokens.dropBounce),
        ("urgencyWindow", TranscriberTheme.MotionTokens.urgencyWindow), ("goMoment", TranscriberTheme.MotionTokens.goMoment),
        ("urgencySweep", TranscriberTheme.MotionTokens.urgencySweep), ("settleAfterStart", TranscriberTheme.MotionTokens.settleAfterStart),
    ]

    /// The easing curves, as cubic bezier control points.
    static let easingTokens: [(name: String, curve: [Double])] = [
        ("standard", curveValues(TranscriberTheme.EasingTokens.standard)),
        ("soft", curveValues(TranscriberTheme.EasingTokens.soft)),
        ("linear", curveValues(TranscriberTheme.EasingTokens.linear)),
    ]

    /// Glow, glass and shader quality tokens for the ported overlay artwork.
    static let artworkTokens: [(name: String, value: Double)] = [
        ("glassTintOpacity", TranscriberTheme.ArtworkTokens.glassTintOpacity),
        ("glassFillOpacity", TranscriberTheme.ArtworkTokens.glassFillOpacity),
        ("glassBorderOpacity", TranscriberTheme.ArtworkTokens.glassBorderOpacity),
        ("desktopDimFloor", TranscriberTheme.ArtworkTokens.desktopDimFloor),
        ("desktopDimReducedTransparency", TranscriberTheme.ArtworkTokens.desktopDimReducedTransparency),
        ("glowRestOpacity", TranscriberTheme.ArtworkTokens.glowRestOpacity),
        ("glowBoost", TranscriberTheme.ArtworkTokens.glowBoost),
        ("glowRadius", Double(TranscriberTheme.ArtworkTokens.glowRadius)),
        ("glowRadiusGrowth", TranscriberTheme.ArtworkTokens.glowRadiusGrowth),
        ("sunGlowRadius", Double(TranscriberTheme.ArtworkTokens.sunGlowRadius)),
        ("sunGlowBuildUpGrowth", Double(TranscriberTheme.ArtworkTokens.sunGlowBuildUpGrowth)),
        ("sunGlowFlareGrowth", Double(TranscriberTheme.ArtworkTokens.sunGlowFlareGrowth)),
        ("gridGlowRadius", Double(TranscriberTheme.ArtworkTokens.gridGlowRadius)),
        ("shaderScaleFloor", TranscriberTheme.ArtworkTokens.shaderScaleFloor),
        ("shaderScaleStandard", TranscriberTheme.ArtworkTokens.shaderScaleStandard),
        ("shaderScaleFull", TranscriberTheme.ArtworkTokens.shaderScaleFull),
        ("shaderSlowFrameMs", TranscriberTheme.ArtworkTokens.shaderSlowFrameMs),
        ("shaderCheapFrameMs", TranscriberTheme.ArtworkTokens.shaderCheapFrameMs),
    ]

    /// Overlay motion names that hold times, so the export marks them as durations. The bounces
    /// and the pop scale stay plain numbers.
    static let overlayDurationNames: Set<String> = [
        "popIn", "riseDuration", "bloomDuration", "driftDuration", "dropDuration",
        "typewriterDuration", "entranceDelay", "driftDelay", "urgencyWindow", "goMoment",
        "urgencySweep", "settleAfterStart",
    ]

    /// Chart names that hold times, so the export marks them as durations.
    static let chartDurationNames: Set<String> = [
        "reveal", "barStaggerWindow", "heatmapSweep", "cellSettle", "sparklineDraw", "pieTick",
        "morph", "tooltipFadeOutDelay", "tooltipFadeIn", "tooltipFadeOut", "reducedMotionFade",
        "shimmerSweep",
    ]

    /// Chart names that hold counts, shares, opacities, scales or spring and curve values, so
    /// the export keeps them as plain numbers. The remaining chart measurements are lengths.
    static let chartNumberNames: Set<String> = [
        "curveX1", "curveY1", "curveX2", "curveY2", "crosshairStiffness", "crosshairDamping",
        "tooltipStiffness", "tooltipDamping", "preferredAspect", "gridRowCount", "peakWash",
        "pastStreakOpacity", "dimmedOpacity", "cellEntranceScale", "barGradientFloor",
        "sparklineFillOpacity", "sparklineFloor",
    ]

    /// The colour roles of each swatch group in the HTML catalogue, in drawing order.
    static let swatchBackgrounds = ["backgroundDeep", "backgroundBase", "backgroundRaised", "backgroundHover"]
    static let swatchSurfaces = ["surfacePrimary", "surfaceSelected", "surfaceBorder"]
    static let swatchAccent = ["accent", "recording", "transcribing", "success", "info", "upcoming"]

    private static func curveValues(_ curve: TranscriberTheme.EasingTokens.Curve) -> [Double] {
        [curve.x1, curve.y1, curve.x2, curve.y2]
    }

    /// Colors that resolve through the app but stay outside the export, with the reason.
    static let skippedColors: [String: String] = [:]

    // MARK: - Source reading

    /// One text style of the type scale, read from the theme source because a `Font` does not
    /// give its size back.
    struct TextStyle: Equatable {
        let name: String
        let size: Int
        let weight: Int
        let design: String

        init(name: String, size: Int, weight: Int, design: String = "default") {
            self.name = name
            self.size = size
            self.weight = weight
            self.design = design
        }
    }

    static func textStyles(in themeSource: String) -> [TextStyle] {
        let pattern = #"func (\w+)\(\) -> Font \{ font\(size: (?:TranscriberStep\.text)?(\d+)(?:, weight: \.(\w+))?(?:, design: \.(\w+))?\) \}"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        let range = NSRange(themeSource.startIndex..., in: themeSource)
        return regex.matches(in: themeSource, range: range).compactMap { match in
            func group(_ i: Int) -> String? {
                guard let r = Range(match.range(at: i), in: themeSource) else { return nil }
                return String(themeSource[r])
            }
            guard let name = group(1), let size = group(2).flatMap(Int.init) else { return nil }
            return TextStyle(name: name, size: size, weight: weightValue(group(3) ?? "regular"),
                             design: group(4) ?? "default")
        }
    }

    static func weightValue(_ name: String) -> Int {
        switch name {
        case "ultraLight": return 200
        case "thin": return 100
        case "light": return 300
        case "medium": return 500
        // The theme draws bold and heavier as semibold, so the export says what is drawn.
        case "semibold", "bold", "heavy", "black": return 600
        default: return 400
        }
    }

    /// Names declared in a source by one pattern, so a new role without an export entry fails.
    static func declaredNames(_ pattern: String, in source: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.anchorsMatchLines]) else { return [] }
        let range = NSRange(source.startIndex..., in: source)
        return regex.matches(in: source, range: range).compactMap { match in
            Range(match.range(at: 1), in: source).map { String(source[$0]) }
        }
    }

    /// The body of one enum declaration, so its static roles can be checked without matching
    /// the theme's unrelated declarations.
    static func enumBody(named name: String, in source: String) -> String? {
        var searchFrom = source.startIndex
        while let found = source.range(of: "enum \(name)", range: searchFrom..<source.endIndex) {
            let afterName = found.upperBound
            if afterName < source.endIndex {
                let next = source[afterName]
                if next.isLetter || next.isNumber || next == "_" {
                    searchFrom = afterName
                    continue
                }
            }
            guard let brace = source.range(of: "{", range: afterName..<source.endIndex) else { return nil }
            var depth = 1
            var index = brace.upperBound
            while index < source.endIndex {
                let character = source[index]
                if character == "{" { depth += 1 }
                if character == "}" {
                    depth -= 1
                    if depth == 0 { return String(source[brace.upperBound..<index]) }
                }
                index = source.index(after: index)
            }
            return nil
        }
        return nil
    }

    // MARK: - Building the document

    struct RGBA: Equatable {
        let rgb: Int
        let alpha: Double
    }

    static func resolve(_ color: Color, in appearance: NSAppearance) -> RGBA {
        var result = RGBA(rgb: 0, alpha: 0)
        appearance.performAsCurrentDrawingAppearance {
            guard let c = NSColor(color).usingColorSpace(.sRGB) else { return }
            func channel(_ value: CGFloat) -> Int { Int((min(max(value, 0), 1) * 255).rounded()) }
            result = RGBA(rgb: (channel(c.redComponent) << 16) | (channel(c.greenComponent) << 8) | channel(c.blueComponent),
                          alpha: (Double(c.alphaComponent) * 100).rounded() / 100)
        }
        return result
    }

    static func colorValue(_ rgb: Int, alpha: Double = 1) -> Node {
        let channels = [(rgb >> 16) & 0xFF, (rgb >> 8) & 0xFF, rgb & 0xFF].map { Node.number(Double($0) / 255) }
        return .object([
            ("colorSpace", .string("srgb")),
            ("components", .array(channels)),
            ("alpha", .number(alpha)),
            ("hex", .string(String(format: "#%06X", rgb & 0xFFFFFF))),
        ])
    }

    /// The catalog entries of one family in published order, with any later catalog entry of
    /// the family at the end in catalog order.
    static func orderedEntries(_ family: TranscriberTokenFamily, preferred: [String]) -> [TranscriberTokenEntry] {
        var result = preferred.compactMap { TranscriberTokenCatalog.entry(family: family, name: $0) }
        result += TranscriberTokenCatalog.entries.filter { $0.family == family && !preferred.contains($0.name) }
        return result
    }

    /// The pairs of one published token. The meaning stands beside every value, and a token with
    /// a replacement names it, so a designer who imports the file meets the same guidance.
    static func notedPairs(_ entry: TranscriberTokenEntry, _ pairs: [(String, Node)]) -> [(String, Node)] {
        var result = pairs
        result.append(("$description", .string(entry.meaning)))
        if let replacedBy = entry.replacedBy {
            result.append(("$deprecated", .string("Use `\(replacedBy)` instead.")))
        }
        return result
    }

    static func plainNumber(_ value: Double) -> Node {
        .object([("$type", .string("number")), ("$value", .number(value))])
    }

    static func plainLength(_ value: Double) -> Node {
        .object([("$type", .string("dimension")),
                 ("$value", .object([("value", .number(value)), ("unit", .string("px"))]))])
    }

    static func numberToken(_ entry: TranscriberTokenEntry, _ value: Double) -> Node {
        .object(notedPairs(entry, [("$type", .string("number")), ("$value", .number(value))]))
    }

    static func lengthToken(_ entry: TranscriberTokenEntry, _ value: Double) -> Node {
        .object(notedPairs(entry, [("$type", .string("dimension")),
                                   ("$value", .object([("value", .number(value)), ("unit", .string("px"))]))]))
    }

    static func durationToken(_ entry: TranscriberTokenEntry, _ value: Double) -> Node {
        .object(notedPairs(entry, [("$type", .string("duration")),
                                   ("$value", .object([("value", .number(value)), ("unit", .string("s"))]))]))
    }

    static func stringToken(_ entry: TranscriberTokenEntry, _ value: String) -> Node {
        .object(notedPairs(entry, [("$type", .string("string")), ("$value", .string(value))]))
    }

    /// The plain number a catalog entry resolves to, for the kinds that carry one.
    static func numberValue(of entry: TranscriberTokenEntry) -> Double? {
        switch entry.value {
        case .number(let value): return value
        case .length(let value): return Double(value)
        case .duration(let value): return value
        case .hex(let value): return Double(value)
        default: return nil
        }
    }

    static func colorToken(_ entry: TranscriberTokenEntry, primitiveByHex: [Int: String], in appearance: NSAppearance) -> Node {
        guard case .color(let color) = entry.value else { return numberToken(entry, 0) }
        let resolved = resolve(color, in: appearance)
        if resolved.alpha == 1, let primitive = primitiveByHex[resolved.rgb] {
            return .object(notedPairs(entry, [("$type", .string("color")),
                                              ("$value", .string("{Primitives.color.\(primitive)}"))]))
        }
        return .object(notedPairs(entry, [("$type", .string("color")),
                                          ("$value", colorValue(resolved.rgb, alpha: resolved.alpha))]))
    }

    /// The Swift names of the chart measurements, so the export publishes each under a `chart`
    /// prefix.
    static var chartMetricNames: Set<String> {
        Set(motion.compactMap { item -> String? in
            guard item.name.hasPrefix("chart") else { return nil }
            let rest = item.name.dropFirst("chart".count)
            return rest.prefix(1).lowercased() + rest.dropFirst()
        })
    }

    static func chartExportName(for entry: TranscriberTokenEntry) -> String {
        guard chartMetricNames.contains(entry.name) else { return entry.name }
        return "chart" + entry.name.prefix(1).uppercased() + entry.name.dropFirst()
    }

    static func chartEntry(forExportName name: String) -> TranscriberTokenEntry? {
        if let found = TranscriberTokenCatalog.entry(family: .chart, name: name) { return found }
        guard name.hasPrefix("chart") else { return nil }
        let rest = name.dropFirst("chart".count)
        return TranscriberTokenCatalog.entry(family: .chart, name: rest.prefix(1).lowercased() + rest.dropFirst())
    }

    /// Every export path one catalog entry publishes at, so a check can prove each entry lands
    /// in the file with its meaning. A fluid entry publishes its three limits, and a chart
    /// measurement publishes under its prefixed name.
    static func exportPaths(for entry: TranscriberTokenEntry) -> [String] {
        switch entry.family {
        case .primitive: return ["Primitives.color.\(entry.name)"]
        case .color: return ["Roles.color.\(entry.name)"]
        case .opacity: return ["Roles.opacity.\(entry.name)"]
        case .spacing, .radius, .size, .layout, .setup, .chat, .markdown, .ladder:
            return ["Metrics.\(entry.family).\(entry.name)"]
        case .fluid:
            return ["Metrics.fluid.\(entry.name)Minimum", "Metrics.fluid.\(entry.name)Share",
                    "Metrics.fluid.\(entry.name)Maximum"]
        case .grid: return ["Metrics.grid.\(entry.name)"]
        case .elevation: return ["Metrics.elevation.\(entry.name)"]
        case .motion: return ["Metrics.motion.\(entry.name)"]
        case .easing: return ["Metrics.easing.\(entry.name)"]
        case .artwork: return ["Metrics.artwork.\(entry.name)"]
        case .type: return ["Metrics.type.\(entry.name)"]
        case .chromeMotion: return ["Motion.chrome.\(entry.name)"]
        case .chart: return ["Motion.chart.\(chartExportName(for: entry))"]
        case .stroke: return ["Metrics.stroke.\(entry.name)"]
        case .layer: return ["Metrics.layer.\(entry.name)"]
        case .windowLevel: return ["Metrics.windowLevel.\(entry.name)"]
        case .step: return ["Metrics.step.\(entry.name)"]
        case .print: return ["Metrics.print.\(entry.name)"]
        }
    }

    static func document(themeSource: String) throws -> Node {
        let appearance = try #require(NSAppearance(named: .darkAqua))
        let primitiveEntries = orderedEntries(.primitive, preferred: primitives.map(\.name))
        var primitiveByHex: [Int: String] = [:]
        for entry in primitiveEntries {
            if case .hex(let hex) = entry.value { primitiveByHex[hex] = entry.name }
        }
        let primitiveTokens: [(String, Node)] = primitiveEntries.map { entry in
            guard case .hex(let hex) = entry.value else { return (entry.name, numberToken(entry, 0)) }
            return (entry.name, .object(notedPairs(entry, [("$type", .string("color")), ("$value", colorValue(hex))])))
        }

        let roleTokens: [(String, Node)] = orderedEntries(.color, preferred: colorRoles.map(\.name)).map { entry in
            (entry.name, colorToken(entry, primitiveByHex: primitiveByHex, in: appearance))
        }

        let opacityTokens: [(String, Node)] = orderedEntries(.opacity, preferred: opacities.map(\.name)).map { entry in
            (entry.name, numberToken(entry, numberValue(of: entry) ?? 0))
        }

        var lengthGroups: [(String, Node)] = []
        let lengthFamilies: [(String, TranscriberTokenFamily)] = [
            ("spacing", .spacing), ("radius", .radius), ("size", .size), ("layout", .layout),
            ("setup", .setup), ("chat", .chat), ("markdown", .markdown), ("ladder", .ladder),
        ]
        for (group, family) in lengthFamilies {
            let preferred = lengths.filter { $0.group == group }.map(\.name)
            let items = orderedEntries(family, preferred: preferred).map { entry in
                (entry.name, lengthToken(entry, numberValue(of: entry) ?? 0))
            }
            lengthGroups.append((group, .object(items)))
        }

        let fluidTokens: [(String, Node)] = orderedEntries(.fluid, preferred: ["pageGutter", "fluidCardGap", "columnGap", "sideColumn", "sidePanel"])
            .flatMap { entry -> [(String, Node)] in
                guard case .fluid(let length) = entry.value else { return [] }
                return [
                    ("\(entry.name)Minimum", lengthToken(entry, Double(length.minimum))),
                    ("\(entry.name)Share", numberToken(entry, Double(length.share))),
                    ("\(entry.name)Maximum", lengthToken(entry, Double(length.maximum))),
                ]
            }

        let gridTokens: [(String, Node)] = orderedEntries(.grid, preferred: grid.map(\.name)).map { entry in
            // The preview growth is a share of the pane, so it stays a plain number.
            if entry.name == "previewGrowth" { return (entry.name, numberToken(entry, numberValue(of: entry) ?? 0)) }
            return (entry.name, lengthToken(entry, numberValue(of: entry) ?? 0))
        }

        let elevationTokens: [(String, Node)] = orderedEntries(.elevation, preferred: elevations.map(\.name)).map { entry in
            guard case .elevation(let level) = entry.value else { return (entry.name, numberToken(entry, 0)) }
            var pairs: [(String, Node)] = [("$description", .string(entry.meaning))]
            if let replacedBy = entry.replacedBy {
                pairs.append(("$deprecated", .string("Use `\(replacedBy)` instead.")))
            }
            pairs += [("opacity", plainNumber(level.opacity)),
                      ("radius", plainLength(Double(level.radius))),
                      ("y", plainLength(Double(level.y)))]
            return (entry.name, .object(pairs))
        }

        let motionTokensExported: [(String, Node)] = orderedEntries(.motion, preferred: motionTokens.map(\.name)).map { entry in
            let value = numberValue(of: entry) ?? 0
            if overlayDurationNames.contains(entry.name) { return (entry.name, durationToken(entry, value)) }
            return (entry.name, numberToken(entry, value))
        }
        let easingTokensExported: [(String, Node)] = orderedEntries(.easing, preferred: easingTokens.map(\.name)).map { entry in
            guard case .easing(let curve) = entry.value else { return (entry.name, numberToken(entry, 0)) }
            let points: [Node] = curveValues(curve).map { .number($0) }
            let pairs: [(String, Node)] = [("$type", .string("cubicBezier")), ("$value", .array(points))]
            return (entry.name, .object(notedPairs(entry, pairs)))
        }
        let artworkTokensExported: [(String, Node)] = orderedEntries(.artwork, preferred: artworkTokens.map(\.name)).map { entry in
            (entry.name, numberToken(entry, numberValue(of: entry) ?? 0))
        }

        let styles = textStyles(in: themeSource)
        var typeTokens: [(String, Node)] = []
        if let entry = TranscriberTokenCatalog.entry(family: .type, name: "fontFamily"),
           case .string(let family) = entry.value {
            typeTokens.append(("fontFamily", stringToken(entry, family)))
        }
        var coveredStyles: Set<String> = ["fontFamily"]
        for style in styles {
            guard let entry = TranscriberTokenCatalog.entry(family: .type, name: style.name),
                  case .textStyle(let size, let weight, let design) = entry.value else { continue }
            coveredStyles.insert(style.name)
            var pairs: [(String, Node)] = [("$description", .string(entry.meaning)),
                                           ("fontSize", plainLength(Double(size))),
                                           ("fontWeight", plainNumber(Double(weight)))]
            if design != "default" {
                pairs.append(("fontDesign", .object([("$type", .string("string")), ("$value", .string(design))])))
            }
            typeTokens.append((style.name, .object(pairs)))
        }
        for entry in TranscriberTokenCatalog.entries where entry.family == .type && !coveredStyles.contains(entry.name) {
            typeTokens.append((entry.name, genericToken(entry, primitiveByHex: primitiveByHex, in: appearance)))
        }

        let strokeTokens: [(String, Node)] = orderedEntries(.stroke, preferred: ["strokeMedium", "strokeStrong"]).map { entry in
            (entry.name, lengthToken(entry, numberValue(of: entry) ?? 0))
        }
        let layerTokens: [(String, Node)] = orderedEntries(.layer, preferred: ["raised", "cover", "panel", "toast"]).map { entry in
            guard case .layer(let layer) = entry.value else { return (entry.name, numberToken(entry, 0)) }
            return (entry.name, numberToken(entry, layer.zIndex))
        }
        let levelTokens: [(String, Node)] = orderedEntries(.windowLevel, preferred: ["floating", "guide", "status", "menu", "veil", "notice"]).map { entry in
            guard case .windowLevel(let level) = entry.value else { return (entry.name, numberToken(entry, 0)) }
            return (entry.name, numberToken(entry, Double(level.level.rawValue)))
        }
        let stepTokens: [(String, Node)] = TranscriberTokenCatalog.entries.filter { $0.family == .step }.map { entry in
            if case .number = entry.value { return (entry.name, numberToken(entry, numberValue(of: entry) ?? 0)) }
            return (entry.name, lengthToken(entry, numberValue(of: entry) ?? 0))
        }
        let printTokens: [(String, Node)] = orderedEntries(.print, preferred: ["pageWidth", "pageHeight", "margin", "ruleGapSize"]).map { entry in
            (entry.name, lengthToken(entry, numberValue(of: entry) ?? 0))
        }

        let chromeTokens: [(String, Node)] = orderedEntries(.chromeMotion, preferred: chromeMotion.map(\.name)).map { entry in
            // A repeating animation carries no readable length, so the export names the kind.
            if entry.name == "pulse" || entry.name == "spin" {
                return (entry.name, stringToken(entry, "repeating loop"))
            }
            let value = numberValue(of: entry) ?? 0
            if entry.name == "pressedScale" { return (entry.name, numberToken(entry, value)) }
            return (entry.name, durationToken(entry, value))
        }

        var chartEntries = motion.compactMap { chartEntry(forExportName: $0.name) }
        let chartCovered = Set(chartEntries.map(\.name))
        chartEntries += TranscriberTokenCatalog.entries.filter { $0.family == .chart && !chartCovered.contains($0.name) }
        let chartTokens: [(String, Node)] = chartEntries.map { entry in
            let value = numberValue(of: entry) ?? 0
            if chartDurationNames.contains(entry.name) { return (chartExportName(for: entry), durationToken(entry, value)) }
            if chartNumberNames.contains(entry.name) { return (chartExportName(for: entry), numberToken(entry, value)) }
            return (chartExportName(for: entry), lengthToken(entry, value))
        }

        let metrics: [(String, Node)] = lengthGroups + [
            ("fluid", .object(fluidTokens)),
            ("grid", .object(gridTokens)),
            ("elevation", .object(elevationTokens)),
            ("motion", .object(motionTokensExported)),
            ("easing", .object(easingTokensExported)),
            ("artwork", .object(artworkTokensExported)),
            ("type", .object(typeTokens)),
            ("stroke", .object(strokeTokens)),
            ("layer", .object(layerTokens)),
            ("windowLevel", .object(levelTokens)),
            ("step", .object(stepTokens)),
            ("print", .object(printTokens)),
        ]

        return .object([
            ("$description", .string("Exported from app/native/sources/native-app/design-system/tokens by DesignTokenExportTests from TranscriberTokenCatalog. Do not edit by hand: change the catalog token and run the regenerate command the test prints.")),
            ("Primitives", .object([("color", .object(primitiveTokens))])),
            ("Roles", .object([("color", .object(roleTokens)), ("opacity", .object(opacityTokens))])),
            ("Metrics", .object(metrics)),
            ("Motion", .object([("chrome", .object(chromeTokens)), ("chart", .object(chartTokens))])),
        ])
    }

    /// The token node for a catalog kind the named groups do not publish, so a later entry of
    /// the family still lands in the file instead of vanishing from it.
    static func genericToken(_ entry: TranscriberTokenEntry, primitiveByHex: [Int: String], in appearance: NSAppearance) -> Node {
        switch entry.value {
        case .hex(let hex):
            return .object(notedPairs(entry, [("$type", .string("color")), ("$value", colorValue(hex))]))
        case .color:
            return colorToken(entry, primitiveByHex: primitiveByHex, in: appearance)
        case .number(let value):
            return numberToken(entry, value)
        case .length(let value):
            return lengthToken(entry, Double(value))
        case .duration(let value):
            return durationToken(entry, value)
        case .string(let value):
            return stringToken(entry, value)
        case .fluid(let length):
            return .object(notedPairs(entry, [("$type", .string("dimension")),
                                              ("$value", .object([("value", .number(Double(length.minimum))), ("unit", .string("px"))]))]))
        case .elevation(let level):
            return .object(notedPairs(entry, [("$type", .string("number")), ("$value", .number(level.opacity))]))
        case .easing(let curve):
            let points: [Node] = curveValues(curve).map { .number($0) }
            let pairs: [(String, Node)] = [("$type", .string("cubicBezier")), ("$value", .array(points))]
            return .object(notedPairs(entry, pairs))
        case .textStyle(let size, let weight, let design):
            var pairs: [(String, Node)] = [("$description", .string(entry.meaning)),
                                           ("fontSize", plainLength(Double(size))),
                                           ("fontWeight", plainNumber(Double(weight)))]
            if design != "default" {
                pairs.append(("fontDesign", .object([("$type", .string("string")), ("$value", .string(design))])))
            }
            return .object(pairs)
        case .animation:
            return stringToken(entry, "repeating loop")
        case .layer(let layer):
            return numberToken(entry, layer.zIndex)
        case .windowLevel(let level):
            return numberToken(entry, Double(level.level.rawValue))
        }
    }

    // MARK: - Generated documents

    /// The heading of one family table in DESIGN.md, in words a designer reads first.
    static func familyTitle(_ family: TranscriberTokenFamily) -> String {
        switch family {
        case .primitive: return "Primitives"
        case .color: return "Colour roles"
        case .opacity: return "Opacities"
        case .spacing: return "Spacing"
        case .radius: return "Corner radii"
        case .size: return "Control and glyph sizes"
        case .layout: return "Page layout lengths"
        case .setup: return "Setup lengths"
        case .chat: return "Chat lengths"
        case .markdown: return "Markdown lengths"
        case .ladder: return "Row and avatar ladder"
        case .fluid: return "Fluid lengths"
        case .grid: return "Page grid lines"
        case .elevation: return "Elevation"
        case .motion: return "Overlay motion"
        case .easing: return "Easing curves"
        case .artwork: return "Overlay artwork"
        case .type: return "Type roles"
        case .chromeMotion: return "Chrome motion"
        case .chart: return "Chart values"
        case .stroke: return "Stroke widths"
        case .layer: return "Layers"
        case .windowLevel: return "Window levels"
        case .step: return "Plain steps"
        case .print: return "Printed page"
        }
    }

    static func weightName(_ weight: Int) -> String {
        switch weight {
        case 100: return "thin"
        case 200: return "ultraLight"
        case 300: return "light"
        case 400: return "regular"
        case 500: return "medium"
        case 600: return "semibold"
        default: return "\(weight)"
        }
    }

    /// One table cell in plain text. A pipe would break the table, so it is escaped.
    static func tableCell(_ text: String) -> String {
        text.replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "|", with: "\\|")
    }

    /// The value of one catalog entry as a designer reads it in a table.
    static func proseValue(of entry: TranscriberTokenEntry, in appearance: NSAppearance) -> String {
        switch entry.value {
        case .hex(let hex):
            return String(format: "#%06X", hex & 0xFFFFFF)
        case .color(let color):
            let resolved = resolve(color, in: appearance)
            let hex = String(format: "#%06X", resolved.rgb & 0xFFFFFF)
            return resolved.alpha == 1 ? hex : "\(hex) at \(Node.format(resolved.alpha))"
        case .number(let value):
            return Node.format(value)
        case .length(let value):
            return "\(Node.format(Double(value))) px"
        case .duration(let value):
            return "\(Node.format(value)) s"
        case .string(let value):
            return value
        case .fluid(let length):
            return "\(Node.format(Double(length.minimum))) px to \(Node.format(Double(length.maximum))) px, share \(Node.format(Double(length.share)))"
        case .elevation(let level):
            return "opacity \(Node.format(level.opacity)), radius \(Node.format(Double(level.radius))) px, offset \(Node.format(Double(level.y))) px"
        case .easing(let curve):
            return curveValues(curve).map(Node.format).joined(separator: ", ")
        case .textStyle(let size, let weight, let design):
            let base = "\(Node.format(Double(size))) px, \(weightName(weight))"
            return design == "default" ? base : "\(base), \(design)"
        case .animation:
            return "repeating loop"
        case .layer(let layer):
            return Node.format(layer.zIndex)
        case .windowLevel(let level):
            return Node.format(Double(level.level.rawValue))
        }
    }

    /// The generated table of one family: heading, header and one row per catalog entry.
    static func designTable(for family: TranscriberTokenFamily, in appearance: NSAppearance) -> String {
        var lines = ["### \(familyTitle(family))", "",
                     "| Token | Value | Means | Never for |",
                     "| --- | --- | --- | --- |"]
        for entry in TranscriberTokenCatalog.entries where entry.family == family {
            var means = entry.meaning
            if let replacedBy = entry.replacedBy {
                means += " Deprecated. Use `\(replacedBy)` instead."
            }
            lines.append("| `\(entry.name)` | \(tableCell(proseValue(of: entry, in: appearance))) | \(tableCell(means)) | \(tableCell(entry.neverFor ?? "")) |")
        }
        return lines.joined(separator: "\n")
    }

    /// The text between each marker pair replaced, or nil when a pair is missing or out of
    /// order. The markers themselves stay, so the hand prose around a block is preserved.
    static func replacingBlocks(in text: String, _ blocks: [(start: String, end: String, content: String)]) -> String? {
        var result = text
        for block in blocks {
            guard let start = result.range(of: block.start),
                  let end = result.range(of: block.end, range: start.upperBound..<result.endIndex) else { return nil }
            result.replaceSubrange(start.upperBound..<end.lowerBound, with: block.content)
        }
        return result
    }

    static func designDocument() throws -> String {
        let appearance = try #require(NSAppearance(named: .darkAqua))
        let text = try String(contentsOf: designURL, encoding: .utf8)
        let blocks = TranscriberTokenFamily.allCases.map { family -> (start: String, end: String, content: String) in
            let name = "\(family)"
            return ("<!-- tokens:\(name):start -->", "<!-- tokens:\(name):end -->",
                    "\n" + designTable(for: family, in: appearance) + "\n")
        }
        return try #require(replacingBlocks(in: text, blocks), "a token table marker pair is missing in DESIGN.md")
    }

    /// One swatch line in the form the HTML catalogue draws.
    static func swatchLine(forRole name: String, in appearance: NSAppearance) -> String? {
        guard let entry = TranscriberTokenCatalog.entry(family: .color, name: name),
              case .color(let color) = entry.value else { return nil }
        let resolved = resolve(color, in: appearance)
        let hex = String(format: "#%06X", resolved.rgb & 0xFFFFFF)
        let red = (resolved.rgb >> 16) & 0xFF
        let green = (resolved.rgb >> 8) & 0xFF
        let blue = resolved.rgb & 0xFF
        let background = resolved.alpha == 1 ? hex : "rgba(\(red),\(green),\(blue),\(Node.format(resolved.alpha)))"
        let label = resolved.alpha == 1 ? hex : "\(hex) at \(Node.format(resolved.alpha))"
        return "    <div class=\"swatch\"><div class=\"color-block\" style=\"background:\(background)\"></div><div class=\"info\"><div class=\"name\">\(name)</div><div class=\"hex\">\(label)</div></div></div>"
    }

    static func swatchLines(forRoles names: [String], in appearance: NSAppearance) -> String {
        names.compactMap { swatchLine(forRole: $0, in: appearance) }.joined(separator: "\n")
    }

    static func htmlDocument() throws -> String {
        let appearance = try #require(NSAppearance(named: .darkAqua))
        let text = try String(contentsOf: htmlURL, encoding: .utf8)
        let groups: [(String, [String])] = [
            ("background", swatchBackgrounds), ("surface", swatchSurfaces), ("accent", swatchAccent),
        ]
        let blocks = groups.map { group -> (start: String, end: String, content: String) in
            ("<!-- tokens:swatches-\(group.0):start -->", "<!-- tokens:swatches-\(group.0):end -->",
             "\n" + swatchLines(forRoles: group.1, in: appearance) + "\n")
        }
        return try #require(replacingBlocks(in: text, blocks), "a swatch marker pair is missing in design-system.html")
    }

    // MARK: - Files

    /// This file sits four folders deep inside the app folder.
    static var appURL: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
    }
    static var tokensURL: URL { appURL.appendingPathComponent("design-system/tokens/tokens.json") }
    static var designURL: URL { appURL.appendingPathComponent("design-system/DESIGN.md") }
    static var htmlURL: URL { appURL.appendingPathComponent("design-system/design-system.html") }
    static var themeURL: URL {
        appURL.appendingPathComponent("native/sources/native-app/design-system/tokens/theme.swift")
    }
    static var paletteURL: URL {
        appURL.appendingPathComponent("native/sources/native-app/design-system/tokens/palette.swift")
    }

    // MARK: - Tests

    @Test("the committed publications equal the catalog export")
    func committedFileMatchesTheme() throws {
        let theme = try String(contentsOf: Self.themeURL, encoding: .utf8)
        let expected = try Self.document(themeSource: theme).json() + "\n"
        let expectedDesign = try Self.designDocument()
        let expectedHTML = try Self.htmlDocument()
        if ProcessInfo.processInfo.environment["TRANSCRIBER_WRITE_TOKENS"] == "1" {
            try FileManager.default.createDirectory(at: Self.tokensURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try expected.write(to: Self.tokensURL, atomically: true, encoding: .utf8)
            try expectedDesign.write(to: Self.designURL, atomically: true, encoding: .utf8)
            try expectedHTML.write(to: Self.htmlURL, atomically: true, encoding: .utf8)
        }
        let committed = (try? String(contentsOf: Self.tokensURL, encoding: .utf8)) ?? ""
        if committed != expected {
            let scratch = TranscriberTestHostKeptFolder().appendingPathComponent("transcriber-tokens.expected.json")
            try? expected.write(to: scratch, atomically: true, encoding: .utf8)
            Issue.record("""
            app/design-system/tokens/tokens.json differs from TranscriberTokenCatalog. Regenerate the publications with:
              \(Self.regenerate)
            or copy the expected file written to \(scratch.path).
            """)
        }
        let committedDesign = (try? String(contentsOf: Self.designURL, encoding: .utf8)) ?? ""
        if committedDesign != expectedDesign {
            Issue.record("""
            The token tables in app/design-system/DESIGN.md differ from TranscriberTokenCatalog. Regenerate the publications with:
              \(Self.regenerate)
            """)
        }
        let committedHTML = (try? String(contentsOf: Self.htmlURL, encoding: .utf8)) ?? ""
        if committedHTML != expectedHTML {
            Issue.record("""
            The swatches in app/design-system/design-system.html differ from TranscriberTokenCatalog. Regenerate the publications with:
              \(Self.regenerate)
            """)
        }
    }

    @Test("lengths carry px, times carry s, and notes carry meanings and replacements")
    func unitsNotesAndReplacements() throws {
        let doc = try Self.document(themeSource: try String(contentsOf: Self.themeURL, encoding: .utf8)).json()
        #expect(doc.contains("\"$type\": \"dimension\""), "a length exports as a dimension")
        #expect(doc.contains("\"unit\": \"px\""), "a dimension carries px")
        #expect(doc.contains("\"$type\": \"duration\""), "a time exports as a duration")
        #expect(doc.contains("\"unit\": \"s\""), "a duration carries s")
        #expect(doc.contains("\"$description\": \"Warm Sand: a meeting that is still to come.\""),
                "sand carries its meaning")
        #expect(doc.contains("\"$description\": \"Agent activity on screen and an available update.\""),
                "info carries its meaning")
        #expect(doc.contains("\"$deprecated\": \"Use `surfaceMark` instead.\""), "listIron names its replacement")
        let deprecatedCount = doc.components(separatedBy: "\"$deprecated\"").count - 1
        #expect(deprecatedCount == 1, "the export names 1 deprecated token, found \(deprecatedCount)")
        #expect(doc.contains("\"pulse\": {"), "pulse is exported")
        #expect(doc.contains("\"$value\": \"repeating loop\""), "a repeating animation exports its kind")
        #expect(doc.contains("\"previewGrowth\": {"), "the preview growth is exported")
    }

    @Test("every palette primitive and theme role is exported")
    func everyTokenIsExported() throws {
        let theme = try String(contentsOf: Self.themeURL, encoding: .utf8)
        let palette = try String(contentsOf: Self.paletteURL, encoding: .utf8)

        let primitiveNames = Set(Self.primitives.map(\.name))
        for name in Self.declaredNames(#"^\s*static let (\w+)Hex = 0x"#, in: palette) {
            #expect(primitiveNames.contains(name), "TranscriberPalette.\(name)Hex is not in the export")
        }
        #expect(Self.primitives.count == TranscriberPalette.allHexes.count)

        let roleNames = Set(Self.colorRoles.map(\.name))
        for name in Self.declaredNames(#"^\s*static (?:let|var) (\w+)(?:: Color| *= *Color[.(])"#, in: theme)
        where Self.skippedColors[name] == nil {
            #expect(roleNames.contains(name), "TranscriberTheme.\(name) is a color role missing from the export")
        }

        let opacityNames = Set(Self.opacities.map(\.name))
        for name in Self.declaredNames(#"^\s*static let (\w+): (?:Double|CGFloat) = "#, in: theme) {
            #expect(opacityNames.contains(name), "TranscriberTheme.\(name) is an opacity missing from the export")
        }

        let lengthNames = Set(Self.lengths.map(\.name))
        for name in Self.declaredNames(#"^\s*var (\w+): CGFloat \{"#, in: theme) {
            #expect(lengthNames.contains(name), "TranscriberMetrics.\(name) is a length missing from the export")
        }

        let motionNames = Set(Self.motion.map(\.name))
        let motionBody = try #require(Self.enumBody(named: "TranscriberChartMotion", in: theme), "TranscriberChartMotion is missing from the theme")
        for name in Self.declaredNames(#"^\s*static let (\w+)"#, in: motionBody) {
            #expect(motionNames.contains(name), "TranscriberChartMotion.\(name) is a motion role missing from the export")
        }
        let metricsBody = try #require(Self.enumBody(named: "TranscriberChartMetrics", in: theme), "TranscriberChartMetrics is missing from the theme")
        for name in Self.declaredNames(#"^\s*static (?:let|var) (\w+)"#, in: metricsBody) {
            let exported = Self.metricExportName(name)
            #expect(motionNames.contains(exported), "TranscriberChartMetrics.\(name) is a chart metric missing from the export as \(exported)")
        }

        let styles = Self.textStyles(in: theme)
        let fontFunctions = Self.declaredNames(#"^\s*func (\w+)\(\) -> Font \{ font\("#, in: theme)
        #expect(styles.count == fontFunctions.count && !styles.isEmpty,
                "the type scale reader found \(styles.map(\.name)), the theme declares \(fontFunctions)")
        #expect(styles.first(where: { $0.name == "inlineCode" })?.design == "monospaced",
                "inline code exports its monospaced design beside its size and weight")
    }

    @Test("every motion, easing and artwork token in the theme is exported")
    func everyMotionAndArtworkTokenIsExported() throws {
        let theme = try String(contentsOf: Self.themeURL, encoding: .utf8)
        let marker = "// MARK: - 11. MOTION AND ARTWORK"
        let range = try #require(theme.range(of: marker), "the motion and artwork section is missing from the theme")
        let tail = String(theme[range.lowerBound...])
        let declared = Self.declaredNames(#"^\s*static let (\w+)(?:: TimeInterval)? = "#, in: tail)
        let exported = Set(Self.motionTokens.map(\.name) + Self.easingTokens.map(\.name) + Self.artworkTokens.map(\.name))
        for name in declared {
            #expect(exported.contains(name), "TranscriberTheme.\(name) is a motion or artwork token missing from the export")
        }
        #expect(declared.count == exported.count,
                "the section declares \(declared.count) tokens, the export lists \(exported.count)")
    }

    @Test("every chrome duration, elevation and grid line is exported")
    func everyFoundationTokenIsExported() throws {
        let folder = Self.themeURL.deletingLastPathComponent()
        let motion = try String(contentsOf: folder.appendingPathComponent("motion.swift"), encoding: .utf8)
        let durations = Self.declaredNames(#"^\s*static let (\w+): (?:TimeInterval|CGFloat) = "#, in: motion)
        #expect(!durations.isEmpty && Set(durations) == Set(Self.chromeMotion.map(\.name)))
        let grid = try String(contentsOf: folder.appendingPathComponent("page-grid.swift"), encoding: .utf8)
        let lines = Self.declaredNames(#"^\s*static let (\w+): CGFloat = "#, in: grid)
        #expect(!lines.isEmpty && lines == Self.grid.map(\.name))
        #expect(Self.elevations.map(\.level) == TranscriberElevation.allCases)
    }

    @Test("roles alias their primitive and translucent roles keep their alpha")
    func rolesAliasPrimitives() throws {
        let doc = try Self.document(themeSource: try String(contentsOf: Self.themeURL, encoding: .utf8)).json()
        #expect(doc.contains(#""backgroundDeep": {\#n        "$type": "color",\#n        "$value": "{Primitives.color.warmVoid}""#))
        #expect(doc.contains(#""recordingFill": {\#n        "$type": "color",\#n        "$value": "{Primitives.color.coral}""#))
        #expect(doc.contains(#""alpha": 0.19"#), "surfaceBorder keeps its 0.19 alpha")
        #expect(doc.contains(#""alpha": 0.36"#), "borderStrong keeps its 0.36 alpha")
    }

    @Test("the writer and the readers handle their edge cases")
    func writerAndReaders() {
        #expect(Node.format(0.19) == "0.19")
        #expect(Node.format(28) == "28")
        #expect(Node.format(1.0 / 3.0) == "0.3333")
        #expect(Node.quoted("a\"b") == #""a\"b""#)
        #expect(Node.object([]).json() == "{}")
        #expect(Node.array([.number(0), .number(1)]).json() == "[0, 1]")
        let source = """
            func title1() -> Font { font(size: 24, weight: .medium) }
            func body() -> Font { font(size: 14) }
            func headline() -> Font { font(size: 14, weight: .bold) }
            func inlineCode() -> Font { font(size: 14, design: .monospaced) }
        """
        #expect(Self.textStyles(in: source) == [
            TextStyle(name: "title1", size: 24, weight: 500),
            TextStyle(name: "body", size: 14, weight: 400),
            TextStyle(name: "headline", size: 14, weight: 600),
            TextStyle(name: "inlineCode", size: 14, weight: 400, design: "monospaced"),
        ])
    }
}
