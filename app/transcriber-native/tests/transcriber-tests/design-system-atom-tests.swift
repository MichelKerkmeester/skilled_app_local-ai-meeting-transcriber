// ───────────────────────────────────────────────────────────────
// MODULE: Design System Atom Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import Testing
@testable import TranscriberNativeApp

/// The atom contract: one style or small view per control, sized from the shared ladder, with no
/// button or toggle style declared outside the design-system folder.
@Suite("Design system atoms")
struct DesignSystemAtomTests {
    static var appSourcesURL: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/transcriber-native-app")
    }

    @Test("the button size ladder names the three control heights")
    func buttonSizes() {
        #expect(TranscriberButtonStyle.Size.compact.minHeight == 22)
        #expect(TranscriberButtonStyle.Size.regular.minHeight == 28)
        #expect(TranscriberButtonStyle.Size.large.minHeight == 36)
        #expect(TranscriberButtonStyle.Size.compact.minHeight == TranscriberTheme.fixed.compactControlHeight)
        #expect(TranscriberButtonStyle.Size.regular.minHeight == TranscriberTheme.fixed.controlHeight)
        #expect(TranscriberButtonStyle.Size.allCasesIfKnown == [.compact, .regular, .large])
    }

    @Test("a destructive role takes the destructive kind")
    func buttonRoleMapping() {
        #expect(TranscriberButtonStyle.resolvedKind(.secondary, role: .destructive) == .destructive)
        #expect(TranscriberButtonStyle.resolvedKind(.quiet, role: .destructive) == .destructive)
        #expect(TranscriberButtonStyle.resolvedKind(.destructiveTinted, role: .destructive) == .destructiveTinted)
        #expect(TranscriberButtonStyle.resolvedKind(.primary, role: nil) == .primary)
        #expect(TranscriberButtonStyle.resolvedKind(.primary, role: .cancel) == .primary)
    }

    @Test("the icon button keeps a square target and the glyph ladder")
    func iconButtonSizes() {
        #expect(TranscriberIconButtonStyle.Size.compact.side == 22)
        #expect(TranscriberIconButtonStyle.Size.regular.side == 28)
        #expect(TranscriberIconButtonStyle.Size.large.side == 36)
        #expect(TranscriberIconButtonStyle.Size.compact.glyph == TranscriberTheme.fixed.glyphSmall)
        #expect(TranscriberIconButtonStyle.Size.regular.glyph == TranscriberTheme.fixed.glyphMedium)
        #expect(TranscriberIconButtonStyle.Size.large.glyph == TranscriberTheme.fixed.glyphLarge)
    }

    @Test("no button or toggle style is declared outside the design system")
    func stylesLiveInTheDesignSystem() throws {
        let folder = Self.appSourcesURL
        let paths = try FileManager.default.subpathsOfDirectory(atPath: folder.path)
            .filter { $0.hasSuffix(".swift") && !$0.hasPrefix("design-system/") }
        let pattern = try NSRegularExpression(pattern: #"^\s*(?:private |fileprivate |public |internal )?(?:final )?struct \w+\s*:\s*(?:Primitive)?(?:ButtonStyle|ToggleStyle)"#, options: [.anchorsMatchLines])
        var offenders: [String] = []
        for path in paths {
            let source = try String(contentsOf: folder.appendingPathComponent(path), encoding: .utf8)
            if pattern.firstMatch(in: source, range: NSRange(source.startIndex..., in: source)) != nil {
                offenders.append(path)
            }
        }
        #expect(offenders.isEmpty, "\(offenders)")
    }

    @Test("the switch atom sits in the atoms folder and reads the toggle accent")
    func switchAtomLocation() throws {
        let file = Self.appSourcesURL.appendingPathComponent("design-system/atoms/transcriber-switch-style.swift")
        let source = try String(contentsOf: file, encoding: .utf8)
        #expect(source.contains("trackOnHex = TranscriberTheme.toggleAccentHex"))
        #expect(TranscriberSwitchStyle.trackOnHex == TranscriberTheme.toggleAccentHex)
        #expect(!FileManager.default.fileExists(atPath: Self.appSourcesURL.appendingPathComponent("transcriber-switch-style.swift").path))
    }

    @Test("the field style covers a text editor and the badge carries a status dot")
    func fieldAndBadgeAtoms() throws {
        let field = try String(contentsOf: Self.appSourcesURL.appendingPathComponent("design-system/atoms/transcriber-field-style.swift"), encoding: .utf8)
        #expect(field.contains("func transcriberEditor("))
        #expect(field.contains("func transcriberField("))
        let badge = try String(contentsOf: Self.appSourcesURL.appendingPathComponent("design-system/atoms/transcriber-badge.swift"), encoding: .utf8)
        #expect(badge.contains("var dot: Color? = nil"))
        #expect(badge.contains("var drawsFill = true"))
        let models = try String(contentsOf: Self.appSourcesURL.appendingPathComponent("models-list-layout.swift"), encoding: .utf8)
        #expect(!models.contains("struct ModelsStatusChip"))
    }

    @Test("the player button and the avatar use the atom styles")
    func movedAtoms() throws {
        let icon = try String(contentsOf: Self.appSourcesURL.appendingPathComponent("design-system/atoms/transcriber-icon-button.swift"), encoding: .utf8)
        #expect(icon.contains("struct TranscriberPlayerButtonStyle"))
        let player = try String(contentsOf: Self.appSourcesURL.appendingPathComponent("meeting-recording-player-view.swift"), encoding: .utf8)
        #expect(!player.contains("MeetingPlayButtonStyle"))
        let avatar = try String(contentsOf: Self.appSourcesURL.appendingPathComponent("design-system/atoms/transcriber-avatar.swift"), encoding: .utf8)
        #expect(avatar.contains("struct TranscriberAvatar"))
    }
}

private extension TranscriberButtonStyle.Size {
    /// The three cases in declaration order, for the size ladder check.
    static var allCasesIfKnown: [TranscriberButtonStyle.Size] {
        [.compact, .regular, .large]
    }
}
