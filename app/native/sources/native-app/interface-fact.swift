// ───────────────────────────────────────────────────────────────
// MODULE: Interface Fact
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// A Debug-only reporting layer for the interface finder. Shared parts wear one small modifier
// that records the room a label needs, the room it got, its text size, frame, pointer kind,
// reactive area, role and ink. Release builds compile the record and its store out.

import AppKit
import SwiftUI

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
    var textSize: Double
    var pointer: String
    var reactive: [Double]
    var hasWord: Bool
    var hasTooltip: Bool
    var hasAccessibleLabel: Bool
    var ink: String
    var semantic: String
    var row: String
    var container: String?
    var clipped: Bool
    var focused: Bool
    var enabled: Bool
    var detail: String?
}

/// The facts one page reports while the finder holds its gate open. Records live in memory only
/// and replace an earlier record of the same element in the same place, so layout passes never
/// multiply a finding.
@MainActor
final class InterfaceFactCenter {
    static let shared = InterfaceFactCenter()

    private(set) var isActive = false
    var page = ""
    private var records: [String: InterfaceFactRecord] = [:]

    func begin(page: String) {
        self.page = page
        records.removeAll()
        isActive = true
    }

    func end() {
        isActive = false
        records.removeAll()
    }

    func record(_ fact: InterfaceFactRecord) {
        guard isActive else { return }
        let key = [
            fact.role, fact.element, fact.row, fact.container ?? "",
            String(Int((fact.x * 2).rounded())), String(Int((fact.y * 2).rounded())),
            String(Int((fact.width * 2).rounded())), String(Int((fact.height * 2).rounded()))
        ].joined(separator: "|")
        records[key] = fact
    }

    var facts: [InterfaceFactRecord] {
        records.values.sorted {
            if $0.y != $1.y { return $0.y < $1.y }
            if $0.x != $1.x { return $0.x < $1.x }
            if $0.role != $1.role { return $0.role < $1.role }
            return $0.element < $1.element
        }
    }
}

/// Maps a theme ink colour back to its role name, so a grey name or value is seen for what it is
/// rather than trusted from the call site that asked for the colour.
enum InterfaceInkRole {
    static func name(of color: Color) -> String {
        let resolved = NSColor(color).usingColorSpace(.sRGB) ?? NSColor(color)
        let rgb = [resolved.redComponent, resolved.greenComponent, resolved.blueComponent]
            .map { Int(($0 * 255).rounded()) }
        let tokens: [(String, Int)] = [
            ("primary", TranscriberTheme.textPrimaryHex),
            ("row", TranscriberTheme.textRowHex),
            ("tertiary", TranscriberTheme.textTertiaryHex),
            ("label", TranscriberTheme.textLabelHex)
        ]
        for (role, hex) in tokens {
            let target = [(hex >> 16) & 0xFF, (hex >> 8) & 0xFF, hex & 0xFF]
            if zip(rgb, target).allSatisfy({ abs($0 - $1) <= 4 }) { return role }
        }
        return "other"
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
    let textSize: () -> Double
    let ink: String
    let inkColor: Color?
    let semantic: String
    let pointer: String
    let hasWord: Bool
    let hasTooltip: Bool
    let hasAccessibleLabel: Bool
    let row: String
    let container: String?
    let clipped: Bool?
    let reactiveInset: Double
    let focused: Bool
    let enabled: Bool
    let detail: String?

    @ViewBuilder
    func body(content: Content) -> some View {
        if InterfaceFactCenter.shared.isActive {
            content.background {
                GeometryReader { proxy in
                    let frame = proxy.frame(in: .global)
                    Color.clear
                        .onAppear { record(frame) }
                        .onChange(of: frame) { _, next in record(next) }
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
        let resolvedFont = font()
        var needed = 0.0
        if let resolvedFont, let text {
            needed = Double((text as NSString).size(withAttributes: [.font: resolvedFont]).width)
        }
        let isCut: Bool
        if let clipped {
            isCut = clipped
        } else if let resolvedFont, let text {
            isCut = SidebarNameTip.isCut(text, room: CGFloat(width), font: resolvedFont)
        } else {
            isCut = false
        }
        let resolvedInk = ink == "auto" ? (inkColor.map(InterfaceInkRole.name(of:)) ?? "other") : ink
        let inset = reactiveInset
        let reactive = [
            Double(frame.minX) - inset, Double(frame.minY) - inset,
            width + inset * 2, height + inset * 2
        ]
        let fact = InterfaceFactRecord(
            page: center.page, role: role, element: element, text: text,
            neededWidth: needed, givenWidth: width,
            x: Double(frame.minX), y: Double(frame.minY), width: width, height: height,
            textSize: textSize(), pointer: pointer, reactive: reactive,
            hasWord: hasWord, hasTooltip: hasTooltip, hasAccessibleLabel: hasAccessibleLabel,
            ink: resolvedInk, semantic: semantic, row: row, container: container,
            clipped: isCut, focused: focused, enabled: enabled, detail: detail)
        center.record(fact)
    }
}

extension View {
    /// Reports what a shared part needs and what it got while the finder holds the gate open.
    /// The fonts and the size are asked for only while the gate is open, so a closed finder pays
    /// nothing for a value it never records.
    @ViewBuilder
    func interfaceFact(
        _ role: String,
        element: String,
        text: String? = nil,
        font: @autoclosure @escaping () -> NSFont? = nil,
        textSize: @autoclosure @escaping () -> Double = 0,
        ink: String = "auto",
        inkColor: Color? = nil,
        semantic: String = "text",
        pointer: String = "arrow",
        hasWord: Bool = true,
        hasTooltip: Bool = false,
        hasAccessibleLabel: Bool = true,
        row: String = "",
        container: String? = nil,
        clipped: Bool? = nil,
        reactiveInset: Double = 0,
        focused: Bool = false,
        enabled: Bool = true,
        detail: String? = nil
    ) -> some View {
        modifier(InterfaceFactModifier(
            role: role, element: element, text: text, font: font, textSize: textSize,
            ink: ink, inkColor: inkColor, semantic: semantic, pointer: pointer,
            hasWord: hasWord, hasTooltip: hasTooltip, hasAccessibleLabel: hasAccessibleLabel,
            row: row, container: container, clipped: clipped, reactiveInset: reactiveInset,
            focused: focused, enabled: enabled, detail: detail))
    }
}

#else

extension View {
    /// Release holds no fact record or store; the shared parts compile to themselves.
    @inline(__always)
    func interfaceFact(
        _ role: String, element: String, text: String? = nil, font: NSFont? = nil,
        textSize: Double = 0, ink: String = "auto", inkColor: Color? = nil,
        semantic: String = "text", pointer: String = "arrow", hasWord: Bool = true,
        hasTooltip: Bool = false, hasAccessibleLabel: Bool = true, row: String = "",
        container: String? = nil, clipped: Bool? = nil, reactiveInset: Double = 0,
        focused: Bool = false, enabled: Bool = true, detail: String? = nil
    ) -> some View {
        self
    }
}

#endif
