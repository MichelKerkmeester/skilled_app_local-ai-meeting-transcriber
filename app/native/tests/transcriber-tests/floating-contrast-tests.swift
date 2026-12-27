// ───────────────────────────────────────────────────────────────
// MODULE: Floating Contrast Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Floating surfaces while the Increase Contrast setting changes. Every name here is invented.
import AppKit
import Foundation
import QuartzCore
import Testing
@testable import TranscriberApp

@MainActor
@Suite("Floating contrast", .serialized)
struct FloatingContrastTests {
    private func components(_ color: CGColor?) -> [CGFloat] {
        (color?.components ?? []).map { ($0 * 10_000).rounded() / 10_000 }
    }

    private func layerColours(_ view: NSView) -> [[CGFloat]] {
        (view.layer?.sublayers ?? []).map { components($0.backgroundColor) }
    }

    // The forced value stands only for the block, so no other suite inherits it.
    private func withContrastOn(_ body: () -> Void) {
        let previous = TranscriberTheme.contrast.forced
        TranscriberTheme.contrast.forced = true
        defer { TranscriberTheme.contrast.forced = previous }
        body()
    }

    @Test("The theme edge itself steps up when the setting turns on")
    func themeEdgeStepsUp() {
        let rest = components(NSColor(TranscriberTheme.surfaceBorder).cgColor)
        withContrastOn {
            #expect(components(NSColor(TranscriberTheme.surfaceBorder).cgColor) != rest)
        }
        #expect(components(NSColor(TranscriberTheme.surfaceBorder).cgColor) == rest)
    }

    @Test("The floating pill keeps its colours when the setting turns on")
    func floatingPillKeepsColours() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let store = makeTestConfigStore(supportDirectory: directory)
        let config = AppConfig()
        store.save(config)
        let indicator = FloatingIndicatorController(configStore: store)
        defer { indicator.close(); try? FileManager.default.removeItem(at: directory) }
        indicator.setState(.recording, config: config)
        let content = try #require(indicator.contentView)
        let border = NSColor.transcriberHex(TranscriberTheme.textPrimaryHex)
            .withAlphaComponent(CGFloat(TranscriberTheme.floatingPillStrokeAlpha)).cgColor
        let background = components(content.layer?.backgroundColor)
        let borderColour = components(content.layer?.borderColor)
        let colours = layerColours(content)
        #expect(borderColour == components(border))
        #expect(background == components(NSColor.clear.cgColor))
        #expect(!colours.isEmpty)
        withContrastOn {
            #expect(components(content.layer?.borderColor) == borderColour)
            #expect(components(content.layer?.borderColor) == components(border))
            #expect(components(content.layer?.backgroundColor) == background)
            #expect(layerColours(content) == colours)
        }
    }

    @Test("The recorder bars keep their colour when the setting turns on")
    func recorderBarsKeepColour() {
        let view = MeetingRecorderWaveView(frame: NSRect(x: 0, y: 0, width: 168, height: 24))
        view.configure(power: { -20 }, isResting: false, reduceMotion: false, frozenLevels: [0.8])
        defer { view.stop() }
        let fresh = TranscriberTheme.appKitWhite
            .withAlphaComponent(CGFloat(TranscriberTheme.floatingBarFillAlpha)).cgColor
        let colours = layerColours(view)
        #expect(!colours.isEmpty)
        #expect(colours.allSatisfy { $0 == components(fresh) })
        withContrastOn {
            #expect(layerColours(view) == colours)
            #expect(layerColours(view).allSatisfy { $0 == components(fresh) })
        }
    }

    @Test("The notch bars keep their colour when the setting turns on")
    func notchBarsKeepColour() {
        let view = NotchWaveformView(frame: CGRect(x: 0, y: 0, width: 160, height: 20))
        view.configure(power: { -20 }, scrolling: false, reduceMotion: false,
                       accent: RecordingIndicatorPalette.accent)
        defer { view.stop() }
        let fresh = RecordingIndicatorPalette.accent.cgColor
        let colours = layerColours(view)
        let shadows = (view.layer?.sublayers ?? []).map { components($0.shadowColor) }
        #expect(!colours.isEmpty)
        #expect(colours.allSatisfy { $0 == components(fresh) })
        #expect(shadows.allSatisfy { $0 == components(fresh) })
        withContrastOn {
            #expect(layerColours(view) == colours)
            #expect((view.layer?.sublayers ?? []).map { components($0.shadowColor) } == shadows)
        }
    }

    @Test("The completion outline keeps its colour when the setting turns on")
    func completionOutlineKeepsColour() {
        let view = NotchCompletionAnimationView(frame: NSRect(x: 0, y: 0, width: 200, height: 40))
        view.update(completionID: 0, reduceMotion: false, accent: RecordingIndicatorPalette.accent)
        defer { view.stop() }
        let fresh = RecordingIndicatorPalette.accent.cgColor
        func strokes() -> [[CGFloat]] {
            (view.layer?.sublayers ?? []).map { components(($0 as? CAShapeLayer)?.strokeColor) }
        }
        #expect(strokes().count == 2)
        #expect(strokes().allSatisfy { $0 == components(fresh) })
        let drawn = strokes()
        withContrastOn {
            #expect(strokes() == drawn)
            #expect(strokes().allSatisfy { $0 == components(fresh) })
        }
    }

    @Test("The dismiss button keeps its colours when the setting turns on")
    func dismissButtonKeepsColours() {
        let button = NotificationDismissButton.make(target: nil, action: nil)
        let fill = TranscriberTheme.appKitBlack
            .withAlphaComponent(TranscriberTheme.dismissFillAlpha).cgColor
        let edge = TranscriberTheme.appKitWhite
            .withAlphaComponent(TranscriberTheme.dismissEdgeAlpha).cgColor
        #expect(components(button.layer?.backgroundColor) == components(fill))
        #expect(components(button.layer?.borderColor) == components(edge))
        withContrastOn {
            #expect(components(button.layer?.backgroundColor) == components(fill))
            #expect(components(button.layer?.borderColor) == components(edge))
        }
    }
}
