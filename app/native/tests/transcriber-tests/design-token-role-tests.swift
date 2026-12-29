// ───────────────────────────────────────────────────────────────
// MODULE: Design Token Role Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import Testing
@testable import TranscriberApp

/// The Veil port maps onto the design system through `design-system/styles/mapping.md`. These
/// checks read the published Veil rows and the motion and artwork token table and resolve them
/// against the Swift theme, so a documented value that drifts, a token with no row, or a row
/// that names no shared token fails the gate. The catalog checks prove the published export
/// carries every catalog entry with its meaning and replacement note, and that the DESIGN.md
/// prose names only tokens that stand in the catalog or in the code beside them.
@MainActor
@Suite("Design token roles", .serialized)
struct DesignTokenRoleTests {
    struct TokenRow: Equatable {
        let token: String
        let values: [Double]
        let role: String
    }

    // MARK: - Mapping readers

    /// Rows of a markdown table between two marker comments, skipping the header and its rule.
    /// A missing marker returns nil, and callers reject rows of unexpected width.
    static func tableRows(startMarker: String, endMarker: String, in text: String) -> [[String]]? {
        let lines = text.components(separatedBy: "\n")
        guard
            let start = lines.firstIndex(where: { $0.contains(startMarker) }),
            let end = lines.firstIndex(where: { $0.contains(endMarker) }),
            start < end
        else { return nil }

        var rows: [[String]] = []
        var headerSeen = false
        for line in lines[(start + 1)..<end] {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty { continue }
            let cells = tableCells(trimmed)
            if cells.allSatisfy({ !$0.isEmpty && $0.allSatisfy { $0 == "-" || $0 == ":" } }) { continue }
            if !headerSeen {
                headerSeen = true
                continue
            }
            rows.append(cells)
        }
        return rows
    }

    static func veilRows(in text: String) -> [[String]]? {
        guard let rows = tableRows(
            startMarker: "<!-- veil-map:start -->",
            endMarker: "<!-- veil-map:end -->",
            in: text
        ), rows.allSatisfy({ $0.count == 4 }) else { return nil }
        return rows
    }

    static func tokenRows(from text: String) -> [TokenRow]? {
        guard let rows = tableRows(
            startMarker: "<!-- veil-tokens:start -->",
            endMarker: "<!-- veil-tokens:end -->",
            in: text
        ), rows.allSatisfy({ $0.count == 3 }) else { return nil }
        var result: [TokenRow] = []
        for row in rows {
            let token = clean(row[0])
            let values = row[1]
                .replacingOccurrences(of: ",", with: " ")
                .split(whereSeparator: { $0 == " " || $0 == "\t" })
                .compactMap { Double($0) }
            guard token.hasPrefix("TranscriberTheme."), !values.isEmpty, !row[2].isEmpty else { return nil }
            result.append(TokenRow(token: token, values: values, role: row[2]))
        }
        return result
    }

    static func block(between startMarker: String, and endMarker: String, in text: String) -> String? {
        guard let start = text.range(of: startMarker), let end = text.range(of: endMarker), start.upperBound <= end.lowerBound else {
            return nil
        }
        return String(text[start.upperBound..<end.lowerBound])
    }

    // MARK: - Resolved Swift values

    /// Every motion, easing and artwork token with the value the theme resolves to.
    static var resolvedTokens: [String: [Double]] {
        let motion = TranscriberTheme.MotionTokens.self
        let easing = TranscriberTheme.EasingTokens.self
        let artwork = TranscriberTheme.ArtworkTokens.self
        return [
            "TranscriberTheme.MotionTokens.popIn": [motion.popIn],
            "TranscriberTheme.MotionTokens.popScale": [motion.popScale],
            "TranscriberTheme.MotionTokens.riseDuration": [motion.riseDuration],
            "TranscriberTheme.MotionTokens.bloomDuration": [motion.bloomDuration],
            "TranscriberTheme.MotionTokens.driftDuration": [motion.driftDuration],
            "TranscriberTheme.MotionTokens.dropDuration": [motion.dropDuration],
            "TranscriberTheme.MotionTokens.typewriterDuration": [motion.typewriterDuration],
            "TranscriberTheme.MotionTokens.entranceDelay": [motion.entranceDelay],
            "TranscriberTheme.MotionTokens.driftDelay": [motion.driftDelay],
            "TranscriberTheme.MotionTokens.riseBounce": [motion.riseBounce],
            "TranscriberTheme.MotionTokens.bloomBounce": [motion.bloomBounce],
            "TranscriberTheme.MotionTokens.dropBounce": [motion.dropBounce],
            "TranscriberTheme.MotionTokens.urgencyWindow": [motion.urgencyWindow],
            "TranscriberTheme.MotionTokens.goMoment": [motion.goMoment],
            "TranscriberTheme.MotionTokens.urgencySweep": [motion.urgencySweep],
            "TranscriberTheme.MotionTokens.settleAfterStart": [motion.settleAfterStart],
            "TranscriberTheme.EasingTokens.standard": curveValues(easing.standard),
            "TranscriberTheme.EasingTokens.soft": curveValues(easing.soft),
            "TranscriberTheme.EasingTokens.linear": curveValues(easing.linear),
            "TranscriberTheme.ArtworkTokens.glassTintOpacity": [artwork.glassTintOpacity],
            "TranscriberTheme.ArtworkTokens.glassFillOpacity": [artwork.glassFillOpacity],
            "TranscriberTheme.ArtworkTokens.glassBorderOpacity": [artwork.glassBorderOpacity],
            "TranscriberTheme.ArtworkTokens.desktopDimFloor": [artwork.desktopDimFloor],
            "TranscriberTheme.ArtworkTokens.desktopDimReducedTransparency": [artwork.desktopDimReducedTransparency],
            "TranscriberTheme.ArtworkTokens.glowRestOpacity": [artwork.glowRestOpacity],
            "TranscriberTheme.ArtworkTokens.glowBoost": [artwork.glowBoost],
            "TranscriberTheme.ArtworkTokens.glowRadius": [Double(artwork.glowRadius)],
            "TranscriberTheme.ArtworkTokens.glowRadiusGrowth": [artwork.glowRadiusGrowth],
            "TranscriberTheme.ArtworkTokens.sunGlowRadius": [Double(artwork.sunGlowRadius)],
            "TranscriberTheme.ArtworkTokens.sunGlowBuildUpGrowth": [Double(artwork.sunGlowBuildUpGrowth)],
            "TranscriberTheme.ArtworkTokens.sunGlowFlareGrowth": [Double(artwork.sunGlowFlareGrowth)],
            "TranscriberTheme.ArtworkTokens.gridGlowRadius": [Double(artwork.gridGlowRadius)],
            "TranscriberTheme.ArtworkTokens.shaderScaleFloor": [artwork.shaderScaleFloor],
            "TranscriberTheme.ArtworkTokens.shaderScaleStandard": [artwork.shaderScaleStandard],
            "TranscriberTheme.ArtworkTokens.shaderScaleFull": [artwork.shaderScaleFull],
            "TranscriberTheme.ArtworkTokens.shaderSlowFrameMs": [artwork.shaderSlowFrameMs],
            "TranscriberTheme.ArtworkTokens.shaderCheapFrameMs": [artwork.shaderCheapFrameMs],
        ]
    }

    // MARK: - Tests

    @Test("the Veil rows sit outside the colour role map and cover every mapped concept")
    func veilRowsCoverTheMapping() throws {
        let text = try Self.mappingText()
        let roleMap = try #require(Self.block(between: "<!-- role-map:start -->", and: "<!-- role-map:end -->", in: text))
        #expect(roleMap.contains("| backgroundDeep |"))
        #expect(!roleMap.contains("Veil") && !roleMap.contains("MotionTokens") && !roleMap.contains("ArtworkTokens"),
                "the Veil rows must stay outside the colour role map")

        let rows = try #require(Self.veilRows(in: text))
        #expect(rows.count == 13, "the Veil mapping carries \(rows.count) rows, expected 13")
        let concepts = [
            "Popup row height", "List inset", "Text opacities", "Popup radius", "Menu surface glass",
            "Fourteen overlay layouts", "Theme palettes", "Bundled display fonts", "VeilPicker",
            "Countdown ring", "Urgency glow", "Click ripples", "Menu bar icon",
        ]
        for concept in concepts {
            #expect(rows.contains { $0[0].contains(concept) }, "missing the Veil mapping row for \(concept)")
        }
        for row in rows {
            #expect(!row[1].isEmpty && row[1].contains("Veil/"), "\(row[0]) names no Veil source")
            let namesShared = row[2].contains("Transcriber") || row[2].contains("AppFonts")
                || row[2].contains("MeetingNowOverlayView") || row[2].contains("MenuBarIconRenderer")
            #expect(namesShared, "\(row[0]) names no shared token or component")
            #expect(!row[3].isEmpty, "\(row[0]) has no verdict")
        }
        for token in [
            "TranscriberTheme.MotionTokens.popIn", "TranscriberTheme.MotionTokens.popScale",
            "TranscriberTheme.EasingTokens.standard",
            "TranscriberTheme.ArtworkTokens.glassTintOpacity", "TranscriberTheme.ArtworkTokens.glowRestOpacity",
            "TranscriberTheme.ArtworkTokens.shaderScaleFloor",
        ] {
            #expect(text.contains(token), "mapping.md does not name \(token)")
        }
        #expect(Self.veilRows(in: "no markers") == nil)
    }

    @Test("every motion and artwork token in mapping.md resolves to its Swift value")
    func tokenTableResolvesToSwift() throws {
        let rows = try #require(Self.tokenRows(from: try Self.mappingText()))
        let resolved = Self.resolvedTokens
        #expect(Set(rows.map(\.token)) == Set(resolved.keys))
        for row in rows {
            let expected = try #require(resolved[row.token], "no Swift value for \(row.token)")
            #expect(row.values.count == expected.count, "\(row.token) documents \(row.values.count) values, Swift has \(expected.count)")
            for (documented, actual) in zip(row.values, expected) {
                #expect(abs(documented - actual) < 0.000001, "\(row.token) documents \(documented), Swift resolves \(actual)")
            }
        }
    }

    @Test("no motion or artwork token bypasses the mapping table")
    func everyDeclaredTokenHasARow() throws {
        let source = try String(contentsOf: Self.themeURL, encoding: .utf8)
        let marker = "// MARK: - 11. MOTION AND ARTWORK"
        let range = try #require(source.range(of: marker), "the motion and artwork section is missing from the theme")
        let tail = String(source[range.lowerBound...])
        let declared = Self.declaredNames(#"^\s*static let (\w+)(?:: TimeInterval)? = "#, in: tail)
        let mapped = Self.resolvedTokens.keys.compactMap { $0.split(separator: ".").last.map(String.init) }
        #expect(!declared.isEmpty)
        #expect(Set(declared) == Set(mapped), "declared \(declared.sorted()) against mapped \(mapped.sorted())")
    }

    @Test("the motion, glow and shader tokens keep their bounds and tier order")
    func tokenBoundsHold() {
        let motion = TranscriberTheme.MotionTokens.self
        let artwork = TranscriberTheme.ArtworkTokens.self
        for duration in [
            motion.popIn, motion.riseDuration, motion.bloomDuration,
            motion.driftDuration, motion.dropDuration, motion.typewriterDuration,
            motion.urgencyWindow, motion.goMoment, motion.urgencySweep, motion.settleAfterStart,
        ] {
            #expect(duration > 0, "a motion duration must be positive, got \(duration)")
        }
        #expect(motion.popScale > 0.9 && motion.popScale < 1)
        for bounce in [motion.riseBounce, motion.bloomBounce, motion.dropBounce] {
            #expect(bounce >= 0 && bounce <= 1, "spring bounce \(bounce) is outside 0...1")
        }
        #expect(artwork.shaderScaleFloor < artwork.shaderScaleStandard)
        #expect(artwork.shaderScaleStandard < artwork.shaderScaleFull)
        #expect(artwork.shaderScaleFloor >= 0.25 && artwork.shaderScaleFull <= 1)
        #expect(artwork.shaderCheapFrameMs > 0 && artwork.shaderCheapFrameMs < artwork.shaderSlowFrameMs)
        #expect(artwork.glassTintOpacity <= 1 && artwork.glassTintOpacity > artwork.glassFillOpacity)
        #expect(artwork.glassBorderOpacity > 0 && artwork.glassBorderOpacity <= 1)
        #expect(artwork.glowRestOpacity >= 0 && artwork.glowRestOpacity <= 1)
        #expect(artwork.glowBoost >= 0 && artwork.glowBoost <= 1)
        #expect(artwork.glowRadius > 0 && artwork.glowRadiusGrowth > 0)
        for curve in [TranscriberTheme.EasingTokens.standard, TranscriberTheme.EasingTokens.soft, TranscriberTheme.EasingTokens.linear] {
            for value in [curve.x1, curve.y1, curve.x2, curve.y2] {
                #expect(value >= 0 && value <= 1, "easing control point \(value) is outside 0...1")
            }
        }
    }

    @Test("Increase Contrast keeps the list hairline at the strength of the surface border")
    func listHairlineFollowsSurfaceBorder() {
        let setting = TranscriberTheme.contrast
        let before = setting.forced
        defer { setting.forced = before }

        setting.forced = false
        #expect(TranscriberTheme.listHairline == Color(hex: TranscriberTheme.listHairlineHex))
        setting.forced = true
        #expect(TranscriberTheme.listHairline == TranscriberTheme.surfaceBorder)
    }

    @Test("Reduce Motion removes every animation built from the motion tokens")
    func reduceMotionRemovesTokenAnimations() {
        for curve in [TranscriberTheme.EasingTokens.standard, TranscriberTheme.EasingTokens.soft, TranscriberTheme.EasingTokens.linear] {
            let animation = curve.animation(duration: TranscriberTheme.MotionTokens.popIn)
            #expect(TranscriberMotion.animation(animation, reduceMotion: true) == nil)
            #expect(TranscriberMotion.animation(animation, reduceMotion: false) != nil)
        }
        let springs = [
            Animation.spring(duration: TranscriberTheme.MotionTokens.riseDuration, bounce: TranscriberTheme.MotionTokens.riseBounce),
            Animation.spring(duration: TranscriberTheme.MotionTokens.bloomDuration, bounce: TranscriberTheme.MotionTokens.bloomBounce),
            Animation.spring(duration: TranscriberTheme.MotionTokens.dropDuration, bounce: TranscriberTheme.MotionTokens.dropBounce),
        ]
        for animation in springs {
            #expect(TranscriberMotion.animation(animation, reduceMotion: true) == nil)
            #expect(TranscriberMotion.animation(animation, reduceMotion: false) != nil)
        }
    }

    // MARK: - Catalog publication

    private static func node(atPath path: String, in root: DesignTokenExportTests.Node) -> DesignTokenExportTests.Node? {
        var current = root
        for part in path.split(separator: ".") {
            guard case .object(let pairs) = current,
                  let next = pairs.first(where: { $0.0 == part })?.1 else { return nil }
            current = next
        }
        return current
    }

    private static func pairs(of node: DesignTokenExportTests.Node) -> [(String, DesignTokenExportTests.Node)] {
        if case .object(let pairs) = node { return pairs }
        return []
    }

    private static func stringValue(_ key: String, in pairs: [(String, DesignTokenExportTests.Node)]) -> String? {
        guard let node = pairs.first(where: { $0.0 == key })?.1,
              case .string(let value) = node else { return nil }
        return value
    }

    @Test("every catalog entry is published with its meaning and replacement note")
    func catalogEntriesArePublishedWithTheirNotes() throws {
        let doc = try DesignTokenExportTests.document(themeSource: try String(contentsOf: Self.themeURL, encoding: .utf8))
        for entry in TranscriberTokenCatalog.entries {
            for path in DesignTokenExportTests.exportPaths(for: entry) {
                let node = try #require(Self.node(atPath: path, in: doc), "\(path) is missing from tokens.json")
                let pairs = Self.pairs(of: node)
                #expect(Self.stringValue("$description", in: pairs) == entry.meaning,
                        "\(path) does not carry the catalog meaning")
                if let replacedBy = entry.replacedBy {
                    #expect(Self.stringValue("$deprecated", in: pairs) == "Use `\(replacedBy)` instead.",
                            "\(path) does not name \(replacedBy) as its replacement")
                } else {
                    #expect(!pairs.contains(where: { $0.0 == "$deprecated" }),
                            "\(path) carries a replacement note with no replacement in the catalog")
                }
            }
        }
    }

    /// Code names the DESIGN.md prose uses beside tokens. Placements, scale words and component
    /// parts are not tokens, so they stand here instead of in the catalog.
    static let proseAllowlist: Set<String> = [
        "about", "accessibilityLabel", "accessibilityReduceMotion", "available", "avatarRowHeight",
        "bare", "boxed", "chatTheme", "chip", "chrome", "compact", "compactDetailWidthThreshold",
        "compactHeightThreshold", "countTrigger", "coversDesktop", "destination", "destructive",
        "documentFloorHeight", "doubleScale", "field", "footer", "header",
        "headerWithRule", "indicator", "inline", "inside", "keys", "label", "large", "list",
        "listDate", "listDateTime", "maximumHeight", "models", "neutral", "outside",
        "primaryProminence", "prompt", "quietName", "ready", "regular", "rem", "secondRowHeightThreshold",
        "setup", "setupControlRowHeight", "showMore", "singularUnitName", "size", "state",
        "subtitleLine", "subtitleLineHighlights", "titleWeight", "trailing", "trailingInset",
        "transcriberZoomExempt",
        "unitName", "warning",
    ]

    /// The backticked code names in prose that are no catalog token and no allowed code name.
    /// Generated token tables are skipped, since the writer fills them from the catalog.
    static func tokenNameViolations(in text: String) -> [String] {
        var proseLines: [String] = []
        var inGenerated = false
        for line in text.components(separatedBy: "\n") {
            if line.contains("<!-- tokens:") && line.contains(":start -->") {
                inGenerated = true
                continue
            }
            if inGenerated {
                if line.contains(":end -->") { inGenerated = false }
                continue
            }
            proseLines.append(line)
        }
        let prose = proseLines.joined(separator: "\n")
        guard let regex = try? NSRegularExpression(pattern: "`([a-z][A-Za-z0-9]*)`") else { return [] }
        let range = NSRange(prose.startIndex..., in: prose)
        let names = regex.matches(in: prose, range: range).compactMap { match -> String? in
            Range(match.range(at: 1), in: prose).map { String(prose[$0]) }
        }
        let catalogNames = Set(TranscriberTokenCatalog.entries.map(\.name))
        return Array(Set(names.filter { !catalogNames.contains($0) && !proseAllowlist.contains($0) })).sorted()
    }

    @Test("the DESIGN.md prose names only catalog tokens and allowed code names")
    func designProseNamesOnlyStandingTokens() throws {
        let violations = Self.tokenNameViolations(in: try String(contentsOf: Self.designURL, encoding: .utf8))
        #expect(violations.isEmpty, "DESIGN.md names no such token: \(violations.joined(separator: ", "))")
        #expect(Self.tokenNameViolations(in: "Use `spacing12` here.").isEmpty,
                "a catalog name passes the prose check")
        #expect(Self.tokenNameViolations(in: "Use `notAToken` here.") == ["notAToken"],
                "a planted fake name fails the prose check")
        let generated = """
        Use `spacing12`.
        <!-- tokens:color:start -->
        | `notAToken` |
        <!-- tokens:color:end -->
        """
        #expect(Self.tokenNameViolations(in: generated).isEmpty,
                "a name inside a generated table is out of the prose check")
    }

    // MARK: - Helpers

    /// This file sits four folders deep inside the app folder, so four parents reach `app/`.
    private static var appURL: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
    }

    private static var mappingURL: URL { appURL.appendingPathComponent("design-system/styles/mapping.md") }
    private static var themeURL: URL {
        appURL.appendingPathComponent("native/sources/native-app/design-system/tokens/theme.swift")
    }

    private static var designURL: URL { appURL.appendingPathComponent("design-system/DESIGN.md") }

    private static func mappingText() throws -> String {
        try String(contentsOf: mappingURL, encoding: .utf8)
    }

    private static func curveValues(_ curve: TranscriberTheme.EasingTokens.Curve) -> [Double] {
        [curve.x1, curve.y1, curve.x2, curve.y2]
    }

    private static func tableCells(_ row: String) -> [String] {
        var cells = row.split(separator: "|", omittingEmptySubsequences: false)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        if cells.first?.isEmpty == true { cells.removeFirst() }
        if cells.last?.isEmpty == true { cells.removeLast() }
        return cells
    }

    private static func clean(_ cell: String) -> String {
        var value = cell.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.hasPrefix("`") { value.removeFirst() }
        if value.hasSuffix("`") { value.removeLast() }
        return value.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func declaredNames(_ pattern: String, in source: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.anchorsMatchLines]) else { return [] }
        let range = NSRange(source.startIndex..., in: source)
        return regex.matches(in: source, range: range).compactMap { match in
            Range(match.range(at: 1), in: source).map { String(source[$0]) }
        }
    }
}
