// ───────────────────────────────────────────────────────────────
// MODULE: Interface Fact
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// A Debug-only reporting layer for the interface finder. Shared parts report what they are and
// what room they got; pointer, cut text and the hosted accessibility tree report what is really
// drawn. Release compiles every record and its store out.

import AppKit
import SwiftUI

/// The named text steps a fact may report instead of a plain point number.
enum TranscriberTextStep: String, Codable, CaseIterable, Sendable {
    case text11, text13, text16, text20

    var points: CGFloat {
        switch self {
        case .text11: return TranscriberStep.text11
        case .text13: return TranscriberStep.text13
        case .text16: return TranscriberStep.text16
        case .text20: return TranscriberStep.text20
        }
    }

    /// The step with this point size, or nil for a size that is not on the ladder.
    static func named(points: CGFloat) -> TranscriberTextStep? {
        allCases.first { abs($0.points - points) < 0.05 }
    }
}

#if DEBUG

enum InterfaceFactRole: String, Codable, Sendable {
    case text, button, iconButton, field, row, tab, menuRow, icon, segment, container, focusRing
}

struct InterfaceFactRecord: Codable, Hashable, Sendable {
    var page: String
    var role: String
    var element: String
    var text: String?
    var neededWidth: Double
    var givenWidth: Double
    var x: Double
    var y: Double
    var width: Double
    var height: Double
    var textStep: TranscriberTextStep?
    var semantic: String
    var row: String
    var container: String?
    var clipped: Bool
    var focused: Bool
    var enabled: Bool
    var detail: String?
}

/// One place the pointer modifier actually set a cursor, with the frame it covers.
struct InterfacePointerRecord: Codable, Hashable, Sendable {
    var x: Double
    var y: Double
    var width: Double
    var height: Double
    var kind: String
    var enabled: Bool
}

/// One text drawn through the shared cut modifier. The reporter gives the frame, the whole words
/// and the sizes it measured, so a cut text never has to be guessed from a call site.
struct InterfaceCutRecord: Codable, Hashable, Sendable {
    var x: Double
    var y: Double
    var width: Double
    var height: Double
    var full: String
    var lines: Int
    var shownWidth: Double
    var shownHeight: Double
    var wholeWidth: Double
    var wholeHeight: Double
    var isCut: Bool
    var help: String
}

/// The facts one page reports while the finder holds its gate open. Records live in memory only
/// and are keyed by the modifier instance that made them, so a view that moves or redraws replaces
/// its earlier record and a view that leaves drops its old one.
@MainActor
final class InterfaceFactCenter {
    static let shared = InterfaceFactCenter()

    private(set) var isActive = false
    var page = ""
    private var factRecords: [UUID: InterfaceFactRecord] = [:]
    private var pointerRecords: [UUID: InterfacePointerRecord] = [:]
    private var cutRecords: [UUID: InterfaceCutRecord] = [:]

    func begin(page: String) {
        self.page = page
        clear()
        isActive = true
    }

    func end() {
        isActive = false
        clear()
    }

    private func clear() {
        factRecords.removeAll()
        pointerRecords.removeAll()
        cutRecords.removeAll()
    }

    func record(_ fact: InterfaceFactRecord, id: UUID) {
        guard isActive else { return }
        factRecords[id] = fact
    }

    func recordPointer(_ record: InterfacePointerRecord, id: UUID) {
        guard isActive else { return }
        pointerRecords[id] = record
    }

    func recordCut(_ record: InterfaceCutRecord, id: UUID) {
        guard isActive else { return }
        cutRecords[id] = record
    }

    func removeFact(id: UUID) {
        guard isActive else { return }
        factRecords.removeValue(forKey: id)
    }

    func removePointer(id: UUID) {
        guard isActive else { return }
        pointerRecords.removeValue(forKey: id)
    }

    func removeCut(id: UUID) {
        guard isActive else { return }
        cutRecords.removeValue(forKey: id)
    }

    var facts: [InterfaceFactRecord] {
        factRecords.values.sorted {
            if $0.y != $1.y { return $0.y < $1.y }
            if $0.x != $1.x { return $0.x < $1.x }
            if $0.role != $1.role { return $0.role < $1.role }
            return $0.element < $1.element
        }
    }

    var pointers: [InterfacePointerRecord] {
        pointerRecords.values.sorted {
            if $0.y != $1.y { return $0.y < $1.y }
            if $0.x != $1.x { return $0.x < $1.x }
            return $0.kind < $1.kind
        }
    }

    var cuts: [InterfaceCutRecord] {
        cutRecords.values.sorted {
            if $0.y != $1.y { return $0.y < $1.y }
            if $0.x != $1.x { return $0.x < $1.x }
            return $0.full < $1.full
        }
    }
}

/// Maps a drawn ink colour back to the theme role it matches, with the distance so a caller can
/// state how sure the match is.
enum InterfaceInkRole {
    struct Match: Sendable {
        let role: String
        let distance: Double
    }

    static let tokens: [(String, Int)] = [
        ("primary", TranscriberTheme.textPrimaryHex),
        ("row", TranscriberTheme.textRowHex),
        ("tertiary", TranscriberTheme.textTertiaryHex),
        ("label", TranscriberTheme.textLabelHex)
    ]

    static func rgb(of hex: Int) -> (Int, Int, Int) {
        ((hex >> 16) & 0xFF, (hex >> 8) & 0xFF, hex & 0xFF)
    }

    static func nearest(r: Int, g: Int, b: Int) -> Match {
        var best = Match(role: "other", distance: Double.greatestFiniteMagnitude)
        for (role, hex) in tokens {
            let target = rgb(of: hex)
            let distance = sqrt(pow(Double(r - target.0), 2) + pow(Double(g - target.1), 2)
                                + pow(Double(b - target.2), 2))
            if distance < best.distance { best = Match(role: role, distance: distance) }
        }
        return best
    }

    static func name(r: Int, g: Int, b: Int) -> String {
        let match = nearest(r: r, g: g, b: b)
        return match.distance <= 24 ? match.role : "other"
    }

    static func name(of color: Color) -> String {
        let resolved = NSColor(color).usingColorSpace(.sRGB) ?? NSColor(color)
        let rgb = [resolved.redComponent, resolved.greenComponent, resolved.blueComponent]
            .map { Int(($0 * 255).rounded()) }
        return name(r: rgb[0], g: rgb[1], b: rgb[2])
    }

    /// Roles whose words a reader reads, does or opens, so rule seven keeps them white or off
    /// white. Captions, hints and disabled words are spared.
    static let strictSemantics: Set<String> = ["name", "task", "value", "running", "buttonLabel", "chosenTab"]
    static let grayRoles: Set<String> = ["tertiary", "label"]
}

struct InterfaceFactModifier: ViewModifier {
    let role: String
    let element: String
    let text: String?
    let font: () -> NSFont?
    let textStep: TranscriberTextStep?
    let semantic: String
    let row: String
    let container: String?
    let clipped: Bool?
    let focused: Bool
    let enabled: Bool
    let detail: String?
    @State private var id = UUID()

    @ViewBuilder
    func body(content: Content) -> some View {
        if InterfaceFactCenter.shared.isActive {
            content.background {
                GeometryReader { proxy in
                    let frame = proxy.frame(in: .global)
                    Color.clear
                        .onAppear { record(frame) }
                        .onChange(of: frame) { _, next in record(next) }
                        .onDisappear { InterfaceFactCenter.shared.removeFact(id: id) }
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
        } else {
            content
        }
    }

    private func record(_ frame: CGRect) {
        let center = InterfaceFactCenter.shared
        guard center.isActive else { return }
        let width = max(0, Double(frame.width))
        let height = max(0, Double(frame.height))
        let font = font()
        var needed = 0.0
        if let font, let text {
            needed = Double((text as NSString).size(withAttributes: [.font: font]).width)
        }
        let isCut: Bool
        if let clipped {
            isCut = clipped
        } else if let font, let text {
            isCut = SidebarNameTip.isCut(text, room: CGFloat(width), font: font)
        } else {
            isCut = false
        }
        let fact = InterfaceFactRecord(
            page: center.page, role: role, element: element, text: text,
            neededWidth: needed, givenWidth: width,
            x: Double(frame.minX), y: Double(frame.minY), width: width, height: height,
            textStep: textStep, semantic: semantic, row: row, container: container,
            clipped: isCut, focused: focused, enabled: enabled, detail: detail)
        center.record(fact, id: id)
    }
}

struct InterfacePointerReporter: ViewModifier {
    let kind: String
    let enabled: Bool
    @State private var id = UUID()

    @ViewBuilder
    func body(content: Content) -> some View {
        if InterfaceFactCenter.shared.isActive {
            content.background {
                GeometryReader { proxy in
                    let frame = proxy.frame(in: .global)
                    Color.clear
                        .onAppear { report(frame) }
                        .onChange(of: frame) { _, next in report(next) }
                        .onDisappear { InterfaceFactCenter.shared.removePointer(id: id) }
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
        } else {
            content
        }
    }

    private func report(_ frame: CGRect) {
        let center = InterfaceFactCenter.shared
        guard center.isActive else { return }
        center.recordPointer(InterfacePointerRecord(
            x: Double(frame.minX), y: Double(frame.minY),
            width: max(0, Double(frame.width)), height: max(0, Double(frame.height)),
            kind: kind, enabled: enabled), id: id)
    }
}

struct InterfaceCutReporter: ViewModifier {
    let full: String
    let lines: Int
    let shown: CGSize
    let whole: CGSize
    let isCut: Bool
    let help: String
    @State private var id = UUID()

    @ViewBuilder
    func body(content: Content) -> some View {
        if InterfaceFactCenter.shared.isActive {
            content.background {
                GeometryReader { proxy in
                    let frame = proxy.frame(in: .global)
                    Color.clear
                        .onAppear { report(frame) }
                        .onChange(of: frame) { _, next in report(next) }
                        .onChange(of: shown) { _, _ in report(frame) }
                        .onChange(of: whole) { _, _ in report(frame) }
                        .onChange(of: full) { _, _ in report(frame) }
                        .onChange(of: isCut) { _, _ in report(frame) }
                        .onDisappear { InterfaceFactCenter.shared.removeCut(id: id) }
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
        } else {
            content
        }
    }

    private func report(_ frame: CGRect) {
        let center = InterfaceFactCenter.shared
        guard center.isActive else { return }
        center.recordCut(InterfaceCutRecord(
            x: Double(frame.minX), y: Double(frame.minY),
            width: max(0, Double(frame.width)), height: max(0, Double(frame.height)),
            full: full, lines: lines,
            shownWidth: Double(shown.width), shownHeight: Double(shown.height),
            wholeWidth: Double(whole.width), wholeHeight: Double(whole.height),
            isCut: isCut, help: help), id: id)
    }
}

extension View {
    /// Reports what a shared part needs and what it got while the finder holds the gate open.
    /// The font is asked for only while the gate is open, so a closed finder pays nothing for it.
    @ViewBuilder
    func interfaceFact(
        _ role: String,
        element: String,
        text: String? = nil,
        font: @autoclosure @escaping () -> NSFont? = nil,
        textStep: TranscriberTextStep? = nil,
        semantic: String = "text",
        row: String = "",
        container: String? = nil,
        clipped: Bool? = nil,
        focused: Bool = false,
        enabled: Bool = true,
        detail: String? = nil
    ) -> some View {
        if InterfaceFactCenter.shared.isActive {
            modifier(InterfaceFactModifier(
                role: role, element: element, text: text, font: font, textStep: textStep,
                semantic: semantic, row: row, container: container, clipped: clipped,
                focused: focused, enabled: enabled, detail: detail))
        } else {
            self
        }
    }

    /// Reports the cursor a pointer modifier really sets on the frame it covers.
    @ViewBuilder
    func interfacePointerReport(_ kind: String, enabled: Bool) -> some View {
        if InterfaceFactCenter.shared.isActive {
            modifier(InterfacePointerReporter(kind: kind, enabled: enabled))
        } else {
            self
        }
    }

    /// Reports where a cut text stands and what its whole words need.
    @ViewBuilder
    func interfaceCutReport(full: String, lines: Int, shown: CGSize, whole: CGSize,
                            isCut: Bool, help: String) -> some View {
        modifier(InterfaceCutReporter(full: full, lines: lines, shown: shown, whole: whole,
                                      isCut: isCut, help: help))
    }
}

#else

extension View {
    /// Release holds no fact record or store; the shared parts compile to themselves.
    @inline(__always)
    func interfaceFact(
        _ role: String, element: String, text: String? = nil, font: NSFont? = nil,
        textStep: TranscriberTextStep? = nil, semantic: String = "text", row: String = "",
        container: String? = nil, clipped: Bool? = nil, focused: Bool = false,
        enabled: Bool = true, detail: String? = nil
    ) -> some View {
        self
    }

    @inline(__always)
    func interfacePointerReport(_ kind: String, enabled: Bool) -> some View {
        self
    }

    @inline(__always)
    func interfaceCutReport(full: String, lines: Int, shown: CGSize, whole: CGSize,
                            isCut: Bool, help: String) -> some View {
        self
    }
}

#endif
