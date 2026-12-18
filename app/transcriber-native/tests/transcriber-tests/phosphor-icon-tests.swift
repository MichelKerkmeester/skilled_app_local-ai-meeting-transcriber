// ───────────────────────────────────────────────────────────────
// MODULE: Phosphor Icon Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: MIT
import AIElementsSwift
import Foundation
import Testing
@testable import TranscriberNativeApp

@Suite("Phosphor icon system")
struct PhosphorIconTests {
    static var appURL: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
    }

    static func descriptor(_ symbol: String) -> TranscriberGlyphDescriptor? {
        TranscriberGlyphTranslation.descriptor(for: symbol)
    }

    @Test("Glyph tokens carry the four Phosphor frame sizes and weights")
    func glyphTokens() {
        let fixed = TranscriberMetrics.fixed
        #expect(fixed.glyphSmall == 14)
        #expect(fixed.glyphMedium == 16)
        #expect(fixed.glyphLarge == 20)
        #expect(fixed.glyphDisplay == 32)
        #expect(fixed.glyphWeightLine == .bold)
        #expect(fixed.glyphWeightState == .fill)
        #expect(fixed.glyphWeightDisplay == .regular)
        #expect(TranscriberGlyphWeight.line.iconWeight == .bold)
        #expect(TranscriberGlyphWeight.state.iconWeight == .fill)
        #expect(TranscriberGlyphWeight.display.iconWeight == .regular)
        #expect(TranscriberGlyphWeight.allCases.map(\.rawValue) == ["line", "state", "display"])
        #expect(TranscriberIconBadge.allCases.contains(.none))
        #expect(TranscriberIconBadge.plus.iconBadge == .plus)
        #expect(TranscriberIconBadge.none.iconBadge == nil)
    }

    @Test("The translation table holds one entry for every changeable SF symbol")
    func translationTableCoversMapping() throws {
        #expect(TranscriberGlyphTranslation.table.count == 255)
        for (symbol, glyph) in TranscriberGlyphTranslation.table {
            #expect(!symbol.isEmpty)
            #expect(AIIconName.allCases.contains(glyph.name), "\(symbol) has no AIIconName")
            #expect([.line, .state, .display].contains(glyph.weight))
        }
        // System-owned names stay on the system symbol.
        #expect(Self.descriptor("apple.logo") == nil)
        #expect(Self.descriptor("not.a.real.symbol") == nil)
    }

    @Test("The weak matches compose the nearest glyph with a meaning-keeping badge")
    func weakMatchesComposeBadges() {
        let badged = TranscriberGlyphTranslation.table.filter { $0.value.badge != nil }
        #expect(badged.count == 17)
        #expect(Self.descriptor("clock.badge.questionmark") == TranscriberGlyphDescriptor(name: .clock, weight: .line, badge: .questionMark))
        #expect(Self.descriptor("doc.badge.gearshape") == TranscriberGlyphDescriptor(name: .fileText, weight: .line, badge: .gear))
        #expect(Self.descriptor("folder.badge.gearshape") == TranscriberGlyphDescriptor(name: .folderSimple, weight: .line, badge: .gear))
        #expect(Self.descriptor("exclamationmark.bubble") == TranscriberGlyphDescriptor(name: .chatCircleDots, weight: .line, badge: .warning))
        #expect(Self.descriptor("exclamationmark.bubble.fill") == TranscriberGlyphDescriptor(name: .chatCircleDots, weight: .state, badge: .warning))
        #expect(Self.descriptor("exclamationmark.lock") == TranscriberGlyphDescriptor(name: .lockKey, weight: .line, badge: .warning))
        #expect(Self.descriptor("iphone.and.arrow.forward") == TranscriberGlyphDescriptor(name: .deviceMobile, weight: .line, badge: .arrowRight))
        #expect(Self.descriptor("mic.badge.plus") == TranscriberGlyphDescriptor(name: .microphone, weight: .line, badge: .plus))
        #expect(Self.descriptor("person.2.wave.2") == TranscriberGlyphDescriptor(name: .usersThree, weight: .line, badge: .waveform))
        #expect(Self.descriptor("questionmark.bubble") == TranscriberGlyphDescriptor(name: .question, weight: .line, badge: .chat))
        #expect(Self.descriptor("rectangle.dashed.badge.record") == TranscriberGlyphDescriptor(name: .selectionBackground, weight: .line, badge: .record))
        #expect(Self.descriptor("text.badge.checkmark") == TranscriberGlyphDescriptor(name: .listChecks, weight: .line, badge: .check))
        #expect(Self.descriptor("text.badge.plus") == TranscriberGlyphDescriptor(name: .textAlignLeft, weight: .line, badge: .plus))
        #expect(Self.descriptor("text.viewfinder") == TranscriberGlyphDescriptor(name: .scan, weight: .line, badge: .text))
        #expect(Self.descriptor("waveform.badge.exclamationmark") == TranscriberGlyphDescriptor(name: .waveform, weight: .line, badge: .warning))
        #expect(Self.descriptor("waveform.badge.magnifyingglass") == TranscriberGlyphDescriptor(name: .waveform, weight: .line, badge: .magnifyingGlass))
        #expect(Self.descriptor("waveform.badge.microphone") == TranscriberGlyphDescriptor(name: .waveform, weight: .line, badge: .microphone))
    }

    @Test("State symbols keep Fill and line symbols keep Bold")
    func weightsFollowTheSymbolMeaning() {
        #expect(Self.descriptor("play.fill") == TranscriberGlyphDescriptor(name: .play, weight: .state))
        #expect(Self.descriptor("pause.fill") == TranscriberGlyphDescriptor(name: .pause, weight: .state))
        #expect(Self.descriptor("stop.fill") == TranscriberGlyphDescriptor(name: .stop, weight: .state))
        #expect(Self.descriptor("checkmark.circle.fill") == TranscriberGlyphDescriptor(name: .checkCircle, weight: .state))
        #expect(Self.descriptor("folder.fill") == TranscriberGlyphDescriptor(name: .folderSimple, weight: .state))
        #expect(Self.descriptor("play") == nil)
        #expect(Self.descriptor("checkmark") == TranscriberGlyphDescriptor(name: .check, weight: .line))
        #expect(Self.descriptor("folder") == TranscriberGlyphDescriptor(name: .folderSimple, weight: .line))
        #expect(Self.descriptor("square.and.pencil") == TranscriberGlyphDescriptor(name: .notePencil, weight: .line))
        #expect(Self.descriptor("sparkles") == TranscriberGlyphDescriptor(name: .sparkle, weight: .line))
        #expect(Self.descriptor("trash") == TranscriberGlyphDescriptor(name: .trash, weight: .line))
        #expect(Self.descriptor("person.2") == TranscriberGlyphDescriptor(name: .users, weight: .line))
        #expect(Self.descriptor("person.2.fill") == TranscriberGlyphDescriptor(name: .users, weight: .state))
        #expect(Self.descriptor("mic") == TranscriberGlyphDescriptor(name: .microphone, weight: .line))
        #expect(Self.descriptor("record.circle") == TranscriberGlyphDescriptor(name: .record, weight: .line))
    }

    @Test("Every menu bar choice translates to an 18 point template image")
    func menuBarChoicesTranslate() {
        let choices = ["mic.fill", "waveform", "bubble.left.fill", "text.bubble", "pencil.line", "brain.head.profile",
                       "sparkles", "headphones", "person.wave.2", "character.bubble", "doc.text"]
        for choice in choices {
            #expect(Self.descriptor(choice) != nil, "\(choice)")
            let image = TranscriberGlyphImage.image(forSFSymbol: choice, size: 18)
            #expect(image != nil, "\(choice)")
            #expect(image?.isTemplate == true, "\(choice)")
            #expect(image?.size == NSSize(width: 18, height: 18), "\(choice)")
        }
        #expect(TranscriberGlyphImage.image(forSFSymbol: "not.a.real.symbol", size: 18) == nil)
        // The custom marks stay custom, and the logo choice keeps its own renderer.
        #expect(TranscriberGlyphTranslation.descriptor(for: "transcriber") == nil)
        let glyph = TranscriberGlyphImage.image(.check, weight: .state, size: 16)
        #expect(glyph.isTemplate)
        #expect(glyph.size == NSSize(width: 16, height: 16))
    }

    @Test("Every generated Phosphor name resolves and matches the pinned manifest")
    func everyPhosphorNameResolves() throws {
        let root = Self.appURL
        let manifestURL = root.appendingPathComponent("ai-elements-swift/upstream/phosphor/manifest.json")
        let data = try Data(contentsOf: manifestURL)
        struct Manifest: Decodable {
            let package: String
            let version: String
            let license: String
            let files: [String: String]
        }
        let manifest = try JSONDecoder().decode(Manifest.self, from: data)
        #expect(manifest.package == "@phosphor-icons/core")
        #expect(manifest.version == "2.1.1")
        #expect(manifest.license == "MIT")
        let bold = manifest.files.keys.filter { $0.hasPrefix("bold/") }
        #expect(bold.count == 200)
        #expect(AIIconName.allCases.count == 200)
        let cases = Set(AIIconName.allCases.map(\.rawValue))
        for path in bold {
            let file = URL(fileURLWithPath: path).deletingPathExtension().lastPathComponent
            let stem = file.hasSuffix("-bold") ? String(file.dropLast(5)) : file
            let camel = stem.split(separator: "-").enumerated().map { index, part in
                index == 0 ? String(part) : part.prefix(1).uppercased() + part.dropFirst()
            }.joined()
            #expect(cases.contains(camel), "\(stem) has no AIIconName case")
        }
    }

    @Test("Every phosphor name in the approved mapping resolves")
    func mappingRowsResolve() throws {
        let mapping = Self.appURL.deletingLastPathComponent()
            .appendingPathComponent("specs/system/010-app-fork-improvements/095-phosphor-icons/mapping.tsv")
        guard FileManager.default.fileExists(atPath: mapping.path) else { return }
        let text = try String(contentsOf: mapping, encoding: .utf8)
        let rows = text.split(separator: "\n").dropFirst().map { $0.split(separator: "\t", omittingEmptySubsequences: false).map(String.init) }
        func camel(_ name: String) -> String {
            let parts = name.split(separator: "-")
            return String(parts[0]) + parts.dropFirst().map { $0.prefix(1).uppercased() + $0.dropFirst() }.joined()
        }
        for row in rows where row.count >= 7 {
            let source = row[0], current = row[1], phosphor = row[3], changeable = row[5]
            if source == "sf-symbol", changeable != "no" {
                #expect(Self.descriptor(current) != nil, "SF symbol \(current) has no translation")
                #expect(AIIconName(rawValue: camel(phosphor)) != nil, "\(phosphor) does not resolve")
            }
            if source == "lucide-aiicon" {
                #expect(AIIconName(rawValue: camel(phosphor)) != nil, "\(phosphor) does not resolve")
            }
        }
    }
}
