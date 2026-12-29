// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Token Catalog Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import QuartzCore
import SwiftUI
import Testing
@testable import TranscriberApp

/// The catalog is the one list of the tokens. These checks prove every token declared in the
/// token files stands in it with a meaning, that its values are the values the export
/// publishes, and that the plain steps and the thin families carry the values the code
/// already drew with.
@MainActor
@Suite("Transcriber token catalog", .serialized)
struct TranscriberTokenCatalogTests {
    private static var appURL: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
    }

    private static var tokensURL: URL {
        appURL.appendingPathComponent("native/sources/native-app/design-system/tokens")
    }

    private static func source(_ name: String) throws -> String {
        try String(contentsOf: tokensURL.appendingPathComponent(name), encoding: .utf8)
    }

    private static func foundEntry(_ family: TranscriberTokenFamily, _ name: String) -> TranscriberTokenEntry? {
        TranscriberTokenCatalog.entry(family: family, name: name)
    }

    private static func number(of entry: TranscriberTokenEntry) -> Double? {
        switch entry.value {
        case .number(let value): return value
        case .length(let value): return Double(value)
        case .duration(let value): return value
        case .hex(let value): return Double(value)
        default: return nil
        }
    }

    private static func color(of entry: TranscriberTokenEntry) -> Color? {
        guard case .color(let value) = entry.value else { return nil }
        return value
    }

    @Test("every entry has a meaning and one name in its family")
    func meaningsAndNames() {
        var seen: Set<String> = []
        for entry in TranscriberTokenCatalog.entries {
            #expect(!entry.name.isEmpty, "an entry has no name")
            let meaning = entry.meaning.trimmingCharacters(in: .whitespacesAndNewlines)
            #expect(!meaning.isEmpty, "\(entry.family)/\(entry.name) has no meaning")
            let key = "\(entry.family)/\(entry.name)"
            #expect(seen.insert(key).inserted, "the catalog lists \(key) twice")
        }
        #expect(!TranscriberTokenCatalog.entries.isEmpty)
    }

    @Test("every token declared in the token files has a catalog entry")
    func declaredTokensAreCatalogued() throws {
        var missing: [String] = []
        func require(_ family: TranscriberTokenFamily, _ name: String, declaredBy: String) {
            if Self.foundEntry(family, name) == nil {
                missing.append("\(declaredBy) declares \(name), which has no \(family) catalog entry")
            }
        }
        func requireAny(_ name: String, declaredBy: String) {
            let families: [TranscriberTokenFamily] = [.motion, .easing, .artwork]
            if !families.contains(where: { Self.foundEntry($0, name) != nil }) {
                missing.append("\(declaredBy) declares \(name), which has no catalog entry")
            }
        }

        let palette = try Self.source("palette.swift")
        for name in DesignTokenExportTests.declaredNames(#"^\s*static let (\w+)Hex = 0x"#, in: palette) {
            require(.primitive, name, declaredBy: "TranscriberPalette")
        }

        let theme = try Self.source("theme.swift")
        for name in DesignTokenExportTests.declaredNames(#"^\s*static (?:let|var) (\w+)(?:: Color| *= *Color[\.(])"#, in: theme) {
            require(.color, name, declaredBy: "TranscriberTheme")
        }
        for name in DesignTokenExportTests.declaredNames(#"^\s*static let (\w+): (?:Double|CGFloat) = "#, in: theme) {
            require(.opacity, name, declaredBy: "TranscriberTheme")
        }
        for name in DesignTokenExportTests.declaredNames(#"^\s*var (\w+): CGFloat \{"#, in: theme) {
            require(Self.lengthFamily(of: name), name, declaredBy: "TranscriberMetrics")
        }
        let motionBody = try #require(DesignTokenExportTests.enumBody(named: "TranscriberChartMotion", in: theme))
        for name in DesignTokenExportTests.declaredNames(#"^\s*static let (\w+)"#, in: motionBody) {
            require(.chart, name, declaredBy: "TranscriberChartMotion")
        }
        let metricsBody = try #require(DesignTokenExportTests.enumBody(named: "TranscriberChartMetrics", in: theme))
        for name in DesignTokenExportTests.declaredNames(#"^\s*static (?:let|var) (\w+)"#, in: metricsBody) {
            require(.chart, name, declaredBy: "TranscriberChartMetrics")
        }
        let marker = "// MARK: - 11. MOTION AND ARTWORK"
        let tailStart = try #require(theme.range(of: marker))
        for name in DesignTokenExportTests.declaredNames(#"^\s*static let (\w+)(?:: TimeInterval)? = "#, in: String(theme[tailStart.lowerBound...])) {
            requireAny(name, declaredBy: "TranscriberTheme")
        }
        for style in DesignTokenExportTests.textStyles(in: theme) {
            require(.type, style.name, declaredBy: "TranscriberMetrics type roles")
        }
        require(.type, "fontFamily", declaredBy: "the type export")
        require(.color, "textLabel", declaredBy: "TranscriberTheme")
        require(.color, "surfaceMark", declaredBy: "TranscriberTheme")
        require(.opacity, "liveWash", declaredBy: "TranscriberTheme")
        require(.opacity, "upcomingWash", declaredBy: "TranscriberTheme")
        require(.opacity, "searchHighlightOpacity", declaredBy: "TranscriberTheme")
        require(.stroke, "strokeMedium", declaredBy: "TranscriberMetrics")
        require(.stroke, "strokeStrong", declaredBy: "TranscriberMetrics")

        let motion = try Self.source("motion.swift")
        for name in DesignTokenExportTests.declaredNames(#"^\s*static let (\w+): (?:TimeInterval|CGFloat) = "#, in: motion) {
            require(.chromeMotion, name, declaredBy: "TranscriberMotion")
        }
        require(.chromeMotion, "pulse", declaredBy: "TranscriberMotion")
        require(.chromeMotion, "spin", declaredBy: "TranscriberMotion")

        let grid = try Self.source("page-grid.swift")
        for name in DesignTokenExportTests.declaredNames(#"^\s*static let (\w+): CGFloat = "#, in: grid) {
            require(.grid, name, declaredBy: "TranscriberPageGrid")
        }

        let fluid = try Self.source("fluid.swift")
        for name in DesignTokenExportTests.declaredNames(#"^\s*static let (\w+) = TranscriberFluidLength"#, in: fluid) {
            require(.fluid, name, declaredBy: "TranscriberFluidLength")
        }

        let step = try Self.source("step.swift")
        let stepBody = try #require(DesignTokenExportTests.enumBody(named: "TranscriberStep", in: step))
        for name in DesignTokenExportTests.declaredNames(#"^\s*static let (\w+): CGFloat = "#, in: stepBody) {
            require(.step, name, declaredBy: "TranscriberStep")
        }
        for name in DesignTokenExportTests.declaredNames(#"^\s*static let (\w+): Double = "#, in: stepBody) {
            require(.step, name, declaredBy: "TranscriberStep")
        }
        let printBody = try #require(DesignTokenExportTests.enumBody(named: "ExportPageMetrics", in: step))
        for name in DesignTokenExportTests.declaredNames(#"^\s*static let (\w+): CGFloat = "#, in: printBody) {
            require(.print, name, declaredBy: "ExportPageMetrics")
        }

        let layer = try Self.source("layer.swift")
        let layerBody = try #require(DesignTokenExportTests.enumBody(named: "TranscriberLayer", in: layer))
        for name in DesignTokenExportTests.declaredNames(#"^\s*case (\w+) ="#, in: layerBody) {
            require(.layer, name, declaredBy: "TranscriberLayer")
        }
        let levelBody = try #require(DesignTokenExportTests.enumBody(named: "TranscriberWindowLevel", in: layer))
        for name in DesignTokenExportTests.declaredNames(#"^\s*case (\w+)\s*$"#, in: levelBody) {
            require(.windowLevel, name, declaredBy: "TranscriberWindowLevel")
        }

        #expect(missing.isEmpty, "Token catalog is missing entries: \(missing.joined(separator: "; "))")
    }

    private static func lengthFamily(of name: String) -> TranscriberTokenFamily {
        if name.hasPrefix("spacing") { return .spacing }
        if name.hasPrefix("corner") { return .radius }
        if name.hasPrefix("setup") { return .setup }
        if name.hasPrefix("markdown") { return .markdown }
        if name.hasPrefix("glyph") { return .size }
        let sizes: Set<String> = ["controlHeight", "compactControlHeight", "largeControlHeight", "hairline",
                                  "focusRingWidth", "focusRingGap", "glyphMicro", "glyphSmall", "glyphMedium",
                                  "glyphLarge", "glyphDisplay"]
        if sizes.contains(name) { return .size }
        return .layout
    }

    @Test("catalog values match the exported tokens")
    func catalogMatchesExport() throws {
        for primitive in DesignTokenExportTests.primitives {
            let found = try #require(Self.foundEntry(.primitive, primitive.name), "no catalog entry for primitive \(primitive.name)")
            guard case .hex(let hex) = found.value else {
                Issue.record("primitive \(primitive.name) carries no hex value")
                continue
            }
            #expect(hex == primitive.hex, "primitive \(primitive.name) is \(hex), the export says \(primitive.hex)")
        }
        for role in DesignTokenExportTests.colorRoles {
            let found = try #require(Self.foundEntry(.color, role.name), "no catalog entry for color role \(role.name)")
            #expect(Self.color(of: found) == role.color, "color role \(role.name) differs from the export")
        }
        for opacity in DesignTokenExportTests.opacities {
            let found = try #require(Self.foundEntry(.opacity, opacity.name), "no catalog entry for opacity \(opacity.name)")
            #expect(Self.number(of: found) == opacity.value, "opacity \(opacity.name) differs from the export")
        }
        let groups: [String: TranscriberTokenFamily] = [
            "spacing": .spacing, "radius": .radius, "size": .size, "layout": .layout,
            "setup": .setup, "chat": .chat, "markdown": .markdown, "ladder": .ladder,
        ]
        for length in DesignTokenExportTests.lengths {
            let family = try #require(groups[length.group], "export group \(length.group) has no catalog family")
            let found = try #require(Self.foundEntry(family, length.name), "no catalog entry for length \(length.name)")
            #expect(Self.number(of: found) == Double(length.value), "length \(length.name) differs from the export")
        }
        let fluidRoles: [(String, TranscriberFluidLength)] = [
            ("pageGutter", .pageGutter), ("fluidCardGap", .fluidCardGap), ("columnGap", .columnGap),
            ("sideColumn", .sideColumn), ("sidePanel", .sidePanel),
        ]
        for (name, length) in fluidRoles {
            let found = try #require(Self.foundEntry(.fluid, name), "no catalog entry for fluid length \(name)")
            guard case .fluid(let value) = found.value else {
                Issue.record("fluid length \(name) carries no fluid value")
                continue
            }
            #expect(value == length, "fluid length \(name) differs from the export")
        }
        for line in DesignTokenExportTests.grid {
            let found = try #require(Self.foundEntry(.grid, line.name), "no catalog entry for grid line \(line.name)")
            #expect(Self.number(of: found) == line.value, "grid line \(line.name) differs from the export")
        }
        for item in DesignTokenExportTests.elevations {
            let found = try #require(Self.foundEntry(.elevation, item.name), "no catalog entry for elevation \(item.name)")
            guard case .elevation(let level) = found.value else {
                Issue.record("elevation \(item.name) carries no elevation value")
                continue
            }
            #expect(level == item.level, "elevation \(item.name) differs from the export")
        }
        for token in DesignTokenExportTests.motionTokens {
            let found = try #require(Self.foundEntry(.motion, token.name), "no catalog entry for motion token \(token.name)")
            #expect(Self.number(of: found) == token.value, "motion token \(token.name) differs from the export")
        }
        for token in DesignTokenExportTests.artworkTokens {
            let found = try #require(Self.foundEntry(.artwork, token.name), "no catalog entry for artwork token \(token.name)")
            #expect(Self.number(of: found) == token.value, "artwork token \(token.name) differs from the export")
        }
        let curves: [(String, TranscriberTheme.EasingTokens.Curve)] = [
            ("standard", TranscriberTheme.EasingTokens.standard),
            ("soft", TranscriberTheme.EasingTokens.soft),
            ("linear", TranscriberTheme.EasingTokens.linear),
        ]
        for (name, curve) in curves {
            let found = try #require(Self.foundEntry(.easing, name), "no catalog entry for easing curve \(name)")
            guard case .easing(let value) = found.value else {
                Issue.record("easing curve \(name) carries no curve value")
                continue
            }
            #expect(value == curve, "easing curve \(name) differs from the export")
        }
        let theme = try Self.source("theme.swift")
        for style in DesignTokenExportTests.textStyles(in: theme) {
            let found = try #require(Self.foundEntry(.type, style.name), "no catalog entry for type role \(style.name)")
            guard case .textStyle(let size, let weight, let design) = found.value else {
                Issue.record("type role \(style.name) carries no text style value")
                continue
            }
            #expect(size == CGFloat(style.size) && weight == style.weight && design == style.design,
                    "type role \(style.name) differs from the export")
        }
        for chrome in DesignTokenExportTests.chromeMotion {
            let found = try #require(Self.foundEntry(.chromeMotion, chrome.name), "no catalog entry for chrome motion \(chrome.name)")
            #expect(Self.number(of: found) == chrome.value, "chrome motion \(chrome.name) differs from the export")
        }
        for item in DesignTokenExportTests.motion {
            let found = try #require(Self.chartEntry(forExportName: item.name), "no catalog entry for chart token \(item.name)")
            #expect(Self.number(of: found) == item.value, "chart token \(item.name) differs from the export")
        }
    }

    private static func chartEntry(forExportName name: String) -> TranscriberTokenEntry? {
        if let found = Self.foundEntry(.chart, name) { return found }
        guard name.hasPrefix("chart") else { return nil }
        let rest = name.dropFirst("chart".count)
        let swiftName = rest.prefix(1).lowercased() + rest.dropFirst()
        return Self.foundEntry(.chart, String(swiftName))
    }

    private static func appSources() throws -> [(name: String, text: String)] {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app")
        let paths = try #require(FileManager.default.enumerator(atPath: root.path)).allObjects as? [String] ?? []
        return try paths.filter { $0.hasSuffix(".swift") }.map {
            ($0, try String(contentsOf: root.appendingPathComponent($0), encoding: .utf8))
        }
    }

    private static func matches(_ pattern: String, in text: String) throws -> [String] {
        let regex = try NSRegularExpression(pattern: pattern)
        return regex.matches(in: text, range: NSRange(text.startIndex..., in: text)).compactMap {
            Range($0.range(at: 1), in: text).map { String(text[$0]) }
        }
    }

    @Test("text comes in four sizes and no fifth")
    func textComesInFourSizes() throws {
        let allowed: Set<String> = ["11", "13", "16", "20"]
        for file in try Self.appSources() {
            // Printed pages, the shared image and the drawn avatar initials are pictures, not screen text.
            var found = try Self.matches(#"font\(size: *([0-9]+(?:\.[0-9]+)?)[,)]"#, in: file.text)
            found += try Self.matches(#"static let text([0-9]+): CGFloat"#, in: file.text)
            found += try Self.matches(#"TranscriberTextFont\(size: *([0-9]+)"#, in: file.text)
            #expect(found.allSatisfy(allowed.contains), "\(file.name) draws text at \(found)")
        }
    }

    @Test("every corner is named, and each part's corner holds its length")
    func cornersAreNamedByPart() throws {
        for file in try Self.appSources() {
            let raw = try Self.matches(#"(?:cornerRadius|LeadingRadius|TrailingRadius|\.rounded\()(?: *:)? *([1-9][0-9]*(?:\.[0-9]+)?)[,)]"#,
                                       in: file.text)
            // The drawn artwork and the outline of the notch hardware follow their own shapes.
            #expect(raw.isEmpty || file.name.hasPrefix("overlay-artwork/") || file.name == "notch-completion-outline.swift", "\(file.name) draws corners \(raw)")
        }
        let m = TranscriberMetrics.fixed
        #expect([m.cornerButton, m.cornerClose, m.cornerGroup, m.cornerMenu, m.cornerTrigger] == [8, 8, 8, 8, 8])
        #expect([m.cornerTab, m.cornerNavRow, m.cornerTag, m.cornerBadge, m.cornerSelectedRow] == [6, 6, 6, 6, 6])
        #expect([m.cornerCard, m.cornerTable, m.cornerBubble] == [12, 12, 12])
        #expect([m.cornerDialog, m.cornerDatePanel, m.cornerFloatingPanel] == [16, 16, 16])
        #expect([m.cornerLink, m.cornerKeyCap, m.cornerTagCount] == [4, 4, 3])
    }

    @Test("the new families carry the values the code already drew with")
    func newFamiliesHoldStandingValues() {
        #expect(TranscriberStep.space12 == 12)
        #expect(TranscriberStep.corner8 == 8)
        #expect(TranscriberStep.corner2 == 2)
        #expect(TranscriberStep.corner14 == 14)
        #expect(TranscriberStep.text13 == 13)
        #expect(TranscriberStep.glyph12 == 12)
        #expect(TranscriberStep.glyph16 == 16)
        #expect(TranscriberStep.glyph18 == 18)
        #expect(TranscriberStep.strokeHalf == 0.5)
        #expect(TranscriberStep.stroke3 == 3)
        #expect(TranscriberMetrics.fixed.strokeCursorRing == 3)
        #expect(TranscriberMetrics.fixed.strokeHairlineHalf == 0.5)
        #expect(TranscriberMetrics.fixed.glyphAppIcon == 18)
        #expect(TranscriberTheme.liveBorderAlpha == 0.45)
        #expect(TranscriberTheme.todayRowWash == 0.03)
        #expect(TranscriberMotion.hoverDuration == 0.15)
        #expect(TranscriberMotion.completionSweepDuration == 0.65)
        #expect(TranscriberMotion.edgeGlowDuration == 1.2)
        #expect(ExportPageMetrics.bodySize == 13)
        #expect(ExportPageMetrics.heading1Size == 22)
        #expect(ExportPageMetrics.heading2Size == 17)
        #expect(ExportPageMetrics.heading3Size == 14)
        #expect(TranscriberStep.opacityFaint == 0.05)
        #expect(TranscriberMetrics.fixed.strokeMedium == 1.5)
        #expect(TranscriberMetrics.fixed.strokeStrong == 2)
        #expect(TranscriberMetrics.fixed.hairline == 1)
        #expect(TranscriberTheme.liveWash == 0.08)
        #expect(TranscriberTheme.upcomingWash == 0.08)
        #expect(TranscriberLayer.raised.zIndex == 1)
        #expect(TranscriberLayer.cover.zIndex == 2)
        #expect(TranscriberLayer.panel.zIndex == 100)
        #expect(TranscriberLayer.toast.zIndex == 101)
        #expect(TranscriberWindowLevel.floating.level == .floating)
        #expect(TranscriberWindowLevel.guide.level == NSWindow.Level(rawValue: NSWindow.Level.floating.rawValue + 1))
        #expect(TranscriberWindowLevel.status.level == .statusBar)
        #expect(TranscriberWindowLevel.menu.level == .popUpMenu)
        #expect(TranscriberWindowLevel.veil.level == NSWindow.Level(rawValue: NSWindow.Level.mainMenu.rawValue + 1))
        #expect(TranscriberWindowLevel.notice.level == .screenSaver)
        #expect(ExportPageMetrics.pageWidth == 612)
        #expect(ExportPageMetrics.pageHeight == 792)
        #expect(ExportPageMetrics.margin == 72)
        #expect(ExportPageMetrics.ruleGapSize == 4)
    }

    @Test("the old label names forward to their new names at the same value")
    func aliasesForwardAtTheSameValue() throws {
        #expect(TranscriberTheme.textLabelHex == TranscriberPalette.ashHex)
        #expect(TranscriberTheme.listIron == TranscriberTheme.surfaceMark)
        #expect(TranscriberTheme.surfaceMarkHex == TranscriberPalette.ironHex)
        let theme = try Self.source("theme.swift")
        #expect(theme.contains(#"deprecated, renamed: "surfaceMark""#))
    }

    @Test("the AppKit forms read their role and honour Reduce Motion")
    func appKitForms() {
        let plain = NSColor(TranscriberTheme.upcoming).usingColorSpace(.sRGB)
        let roled = NSColor.role(TranscriberTheme.upcoming).usingColorSpace(.sRGB)
        if let plain, let roled {
            #expect(abs(roled.redComponent - plain.redComponent) < 0.001)
            #expect(abs(roled.greenComponent - plain.greenComponent) < 0.001)
            #expect(abs(roled.blueComponent - plain.blueComponent) < 0.001)
        }
        #expect(abs(NSColor.role(TranscriberTheme.upcoming, opacity: 0.4).alphaComponent - 0.4) < 0.001)
        #expect(TranscriberMotion.animation(TranscriberMotion.pulse, reduceMotion: false) != nil)
        #expect(TranscriberMotion.animation(TranscriberMotion.spin, reduceMotion: false) != nil)

        let setting = TranscriberMotion.setting
        let before = setting.forced
        defer { setting.forced = before }
        setting.forced = true
        var reducedDuration: TimeInterval = -1
        TranscriberMotion.run(0.2) { reducedDuration = $0.duration }
        #expect(reducedDuration == 0)
        setting.forced = false
        var fullDuration: TimeInterval = -1
        TranscriberMotion.run(0.2) { fullDuration = $0.duration }
        #expect(fullDuration == 0.2)

        let layer = CALayer()
        layer.transcriberElevation(.floating, metrics: .fixed)
        #expect(abs(layer.shadowOpacity - 0.6) < 0.001)
        #expect(layer.shadowRadius == 18)
        #expect(layer.shadowOffset.height == 10)
    }
}
