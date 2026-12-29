// ───────────────────────────────────────────────────────────────
// MODULE: Button Rest Fill Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import SwiftUI
import Testing
@testable import TranscriberApp

/// No button rests on a light face. A light resting face reads as a pale block on every dark
/// surface it stands on, so each shared button kind keeps a dark resolved fill at rest, and a
/// pressable part takes no light fill outside the named marks that are not button faces.
@MainActor
@Suite("Button rest fills", .serialized)
struct ButtonRestFillTests {
    static var appSourcesURL: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app")
    }

    /// Relative luminance ceiling for a resting button face, composited on the page.
    /// Mist sits near 0.79 and pure white at 1, while coral recording sits near 0.31.
    private static let restLuminanceCeiling = 0.5

    @Test("every shared button kind rests below the luminance ceiling")
    func restFillsStayDark() throws {
        for kind in TranscriberButtonStyle.Kind.allRestKinds {
            let color = try Self.centerColor(of: kind)
            let luminance = Self.luminance(of: color)
            #expect(luminance < Self.restLuminanceCeiling,
                    "\(kind) rests at luminance \(luminance), over the ceiling")
        }
    }

    @Test("the primary kind rests on the solid mark gray")
    func primaryRestsOnSurfaceSelected() throws {
        let color = try Self.darkestBandColor(of: .primary)
        let expected = try Self.plainColor(TranscriberTheme.surfaceMark)
        #expect(abs(color.red - expected.red) < 0.02, "primary red is \(color.red), mark gray is \(expected.red)")
        #expect(abs(color.green - expected.green) < 0.02, "primary green is \(color.green), mark gray is \(expected.green)")
        #expect(abs(color.blue - expected.blue) < 0.02, "primary blue is \(color.blue), mark gray is \(expected.blue)")
    }

    @Test("the positive kind rests on a soft tint of the success green")
    func positiveRestsOnSuccessTint() throws {
        let color = try Self.centerColor(of: .positive)
        let expected = try Self.plainColor(TranscriberTheme.success.opacity(TranscriberTheme.statusFill))
        #expect(abs(color.red - expected.red) < 0.03 && abs(color.green - expected.green) < 0.03
            && abs(color.blue - expected.blue) < 0.03, "positive is \(color), the tint is \(expected)")
    }

    @Test("hover and press lift the primary face one step at a time")
    func primaryHoverAndPressLift() throws {
        let rest = Self.luminance(of: try Self.centerColor(of: .primary))
        let hover = Self.luminance(of: try Self.centerColor(of: .primary, forced: .hover))
        let pressed = Self.luminance(of: try Self.centerColor(of: .primary, forced: .pressed))
        #expect(hover > rest, "hover \(hover) does not lift over rest \(rest)")
        #expect(pressed > hover, "pressed \(pressed) does not lift over hover \(hover)")
        #expect(pressed < Self.restLuminanceCeiling, "pressed primary \(pressed) reaches a light face")
    }

    // Fails when a pressable part takes the accent or a white fill at rest outside the named
    // marks: a check box, a radio or switch state, progress, the played waveform, the today
    // disc of a calendar, a status badge or dot, an artwork decoration and the drag marks.
    @Test("no pressable part takes a light resting fill outside the named marks")
    func sourceHasNoLightRestingButtonFills() throws {
        var flagged: [String] = []
        var usedExceptions: Set<Int> = []
        let root = Self.appSourcesURL.path
        let files = try FileManager.default.subpathsOfDirectory(atPath: root)
            .filter { $0.hasSuffix(".swift") }
            .sorted()
        for relative in files {
            let url = Self.appSourcesURL.appendingPathComponent(relative)
            let lines = try String(contentsOf: url, encoding: .utf8).split(separator: "\n", omittingEmptySubsequences: false)
            for (index, line) in lines.enumerated() where Self.isLightFill(String(line)) {
                let matching = Self.exceptions.indices.filter { relative.hasSuffix(Self.exceptions[$0].path) && line.contains(Self.exceptions[$0].snippet) }
                if let exception = matching.max(by: { Self.exceptions[$0].snippet.count < Self.exceptions[$1].snippet.count }) {
                    usedExceptions.insert(exception)
                } else {
                    flagged.append("\(relative):\(index + 1): \(line.trimmingCharacters(in: .whitespaces))")
                }
            }
        }
        let stale = Self.exceptions.indices.filter { !usedExceptions.contains($0) }
            .map { "\(Self.exceptions[$0].path) | \(Self.exceptions[$0].snippet)" }
        #expect(flagged.isEmpty, "light resting fills: \(flagged.joined(separator: "; "))")
        #expect(stale.isEmpty, "named marks that no longer draw a light fill: \(stale.joined(separator: "; "))")
    }

    /// The named marks that keep a light fill because they are not button faces at rest.
    private struct LightFillException {
        let path: String
        let snippet: String
    }

    private static let exceptions: [LightFillException] = [
        // The plate under a code that a phone camera reads, no button.
        LightFillException(path: "iphone-bridge-card.swift", snippet: ".background(TranscriberTheme.textPrimary)"),
        LightFillException(path: "design-system/organisms/markdown-response.swift", snippet: "checked ? TranscriberTheme.accent"),
        LightFillException(path: "onboarding-view.swift", snippet: "selected ? TranscriberTheme.accent"),
        LightFillException(path: "calendar-week-view.swift", snippet: "Circle().fill(TranscriberTheme.accent)"),
        LightFillException(path: "calendar-month-view.swift", snippet: "today ? TranscriberTheme.accent"),
        LightFillException(path: "meetings-week-view.swift", snippet: "Circle().fill(TranscriberTheme.textPrimary)"),
        LightFillException(path: "overlay-artwork/compositions.swift", snippet: ".fill(TranscriberTheme.accent)"),
        LightFillException(path: "overlay-artwork/compositions.swift", snippet: "Capsule().fill(TranscriberTheme.accent)"),
        LightFillException(path: "overlay-artwork/compositions.swift", snippet: "Rectangle().fill(TranscriberTheme.textPrimary)"),
        LightFillException(path: "dictionary-suggestion-prompt-controller.swift", snippet: "backgroundColor = NSColor(TranscriberTheme.accent)"),
        LightFillException(path: "design-system/molecules/setup-steps.swift", snippet: ".fill(TranscriberTheme.accent)"),
        LightFillException(path: "design-system/organisms/sidebar-view.swift", snippet: ".fill(TranscriberTheme.accent)"),
        LightFillException(path: "design-system/molecules/underline-tabs.swift", snippet: "isSelected ? TranscriberTheme.accent"),
        LightFillException(path: "notes-block-editor.swift", snippet: ".fill(TranscriberTheme.textPrimary)"),
        LightFillException(path: "folders-panel.swift", snippet: "Capsule().fill(TranscriberTheme.textPrimary)"),
        LightFillException(path: "models-list-layout.swift", snippet: ".background(TranscriberTheme.textPrimary)"),
        LightFillException(path: "shortcuts-view.swift", snippet: ".fill(TranscriberTheme.textPrimary)"),
        LightFillException(path: "design-system/molecules/pane-divider.swift", snippet: ".fill(TranscriberTheme.textPrimary)"),
        LightFillException(path: "design-system/molecules/pane-divider.swift", snippet: "isHovering || isFocused ? TranscriberTheme.textPrimary"),
        LightFillException(path: "design-system/molecules/slider.swift", snippet: ".fill(TranscriberTheme.textPrimary)"),
        LightFillException(path: "design-system/atoms/brand-mark.swift", snippet: "index == Wave.coralBar ? TranscriberTheme.recordingFill : TranscriberTheme.textPrimary"),
        LightFillException(path: "design-system/atoms/switch-style.swift", snippet: "size == .compact && !isOn ? TranscriberTheme.textLabel : TranscriberTheme.textPrimary"),
        LightFillException(path: "design-system/molecules/stepped-slider.swift", snippet: "index == nil ? TranscriberTheme.backgroundBase : TranscriberTheme.textPrimary"),
        LightFillException(path: "meeting-speaker-lanes.swift", snippet: "context.fill(head, with: .color(TranscriberTheme.textPrimary))"),
        LightFillException(path: "models-list-layout.swift", snippet: ".fill(TranscriberTheme.textPrimary)"),
        LightFillException(path: "models-view.swift", snippet: ".fill(TranscriberTheme.textPrimary)"),
        LightFillException(path: "overlay-artwork/compositions.swift", snippet: "LinearGradient(colors: [TranscriberTheme.accent"),
    ]

    /// A fill or background assignment that names the accent, pure white text ink or system white
    /// as its colour on the same line, with no opacity and no tint or text role in between.
    private static func isLightFill(_ line: String) -> Bool {
        let patterns = [
            "(fill|background)\\([^)]*TranscriberTheme\\.accent(?![A-Za-z.])",
            "(fill|background)\\([^)]*TranscriberTheme\\.textPrimary(?![A-Za-z.])",
            "(fill|background)\\([^)]*Color\\.white(?![A-Za-z.])",
            "(fill|background|backgroundColor)\\s*[:=][^/\\n]*TranscriberTheme\\.accent(?![A-Za-z.])",
            "(fill|background|backgroundColor)\\s*[:=][^/\\n]*TranscriberTheme\\.textPrimary(?![A-Za-z.])",
        ]
        return patterns.contains { line.range(of: $0, options: .regularExpression) != nil }
    }

    @ViewBuilder
    private static func styledButton(kind: TranscriberButtonStyle.Kind,
                                     forced: TranscriberForcedInteractionState?) -> some View {
        let button = Button {} label: { Color.clear.frame(width: 44, height: 28) }
            .buttonStyle(.transcriber(kind, usesDefaultHeight: false))
        if let forced {
            button.environment(\.transcriberForcedInteractionState, forced)
        } else {
            button
        }
    }

    private static func centerColor(of kind: TranscriberButtonStyle.Kind,
                                    forced: TranscriberForcedInteractionState? = nil) throws -> (red: Double, green: Double, blue: Double) {
        let renderer = ImageRenderer(content: styledButton(kind: kind, forced: forced))
        renderer.scale = 2
        let image = try #require(renderer.cgImage)
        let bitmap = try #require(NSBitmapImageRep(cgImage: image))
        let pixel = try #require(bitmap.colorAt(x: bitmap.pixelsWide / 2, y: bitmap.pixelsHigh / 2)?.usingColorSpace(.sRGB))
        let page = pageComponents()
        let alpha = Double(pixel.alphaComponent)
        return (Double(pixel.redComponent) * alpha + page.red * (1 - alpha),
                Double(pixel.greenComponent) * alpha + page.green * (1 - alpha),
                Double(pixel.blueComponent) * alpha + page.blue * (1 - alpha))
    }

    /// The darkest point of the middle band of the face, away from the top highlight strip and
    /// the strong edge, so the reading is the fill itself.
    private static func darkestBandColor(of kind: TranscriberButtonStyle.Kind) throws -> (red: Double, green: Double, blue: Double) {
        let renderer = ImageRenderer(content: styledButton(kind: kind, forced: nil))
        renderer.scale = 2
        let image = try #require(renderer.cgImage)
        let bitmap = try #require(NSBitmapImageRep(cgImage: image))
        let page = pageComponents()
        var darkest: (red: Double, green: Double, blue: Double)?
        var darkestLuminance = Double.greatestFiniteMagnitude
        for y in (bitmap.pixelsHigh / 4)..<(3 * bitmap.pixelsHigh / 4) {
            for x in (bitmap.pixelsWide / 4)..<(3 * bitmap.pixelsWide / 4) {
                guard let pixel = bitmap.colorAt(x: x, y: y)?.usingColorSpace(.sRGB) else { continue }
                let alpha = Double(pixel.alphaComponent)
                let color = (red: Double(pixel.redComponent) * alpha + page.red * (1 - alpha),
                             green: Double(pixel.greenComponent) * alpha + page.green * (1 - alpha),
                             blue: Double(pixel.blueComponent) * alpha + page.blue * (1 - alpha))
                let luminance = Self.luminance(of: color)
                if luminance < darkestLuminance {
                    darkestLuminance = luminance
                    darkest = color
                }
            }
        }
        return try #require(darkest)
    }

    /// A plain colour through the same renderer, so both readings share one colour path.
    private static func plainColor(_ color: Color) throws -> (red: Double, green: Double, blue: Double) {
        let renderer = ImageRenderer(content: color.frame(width: 44, height: 28))
        renderer.scale = 2
        let image = try #require(renderer.cgImage)
        let bitmap = try #require(NSBitmapImageRep(cgImage: image))
        let pixel = try #require(bitmap.colorAt(x: bitmap.pixelsWide / 2, y: bitmap.pixelsHigh / 2)?.usingColorSpace(.sRGB))
        let page = pageComponents()
        let alpha = Double(pixel.alphaComponent)
        return (Double(pixel.redComponent) * alpha + page.red * (1 - alpha),
                Double(pixel.greenComponent) * alpha + page.green * (1 - alpha),
                Double(pixel.blueComponent) * alpha + page.blue * (1 - alpha))
    }

    private static func pageComponents() -> (red: Double, green: Double, blue: Double) {
        let page = NSColor(TranscriberTheme.backgroundBase).usingColorSpace(.sRGB) ?? NSColor(TranscriberTheme.backgroundBase)
        return (Double(page.redComponent), Double(page.greenComponent), Double(page.blueComponent))
    }

    private static func luminance(of color: (red: Double, green: Double, blue: Double)) -> Double {
        func linearized(_ value: Double) -> Double {
            value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linearized(color.red) + 0.7152 * linearized(color.green) + 0.0722 * linearized(color.blue)
    }
}

private extension TranscriberButtonStyle.Kind {
    static var allRestKinds: [TranscriberButtonStyle.Kind] {
        [.primary, .recording, .positive, .secondary, .destructive, .quiet]
    }
}
