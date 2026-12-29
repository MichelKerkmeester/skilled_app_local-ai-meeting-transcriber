// ───────────────────────────────────────────────────────────────
// MODULE: Design System Organism Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

/// The organism contract: one card, one action bar and panel pair, one player control group and
/// one list screen shell, each in the organisms folder with a page and used by the screens.
@Suite("Design system organisms")
struct DesignSystemOrganismTests {
    static var repoApp: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
    }
    static var sourcesURL: URL { repoApp.appendingPathComponent("native/sources/native-app") }
    static func source(_ path: String) throws -> String {
        try String(contentsOf: repoApp.appendingPathComponent(path), encoding: .utf8)
    }

    @Test("a detail pane takes the fluid side panel width until a host stores one")
    func detailPaneWidth() {
        typealias Pane = TranscriberDetailPane<EmptyView, EmptyView, EmptyView, EmptyView>
        #expect(Pane.width(page: 800, stored: nil, factor: 1) == 284)
        #expect(Pane.width(page: 1000, stored: nil, factor: 1) == 300)
        #expect(Pane.width(page: 1900, stored: nil, factor: 1) == 344)
        #expect(Pane.width(page: 2850, stored: nil, factor: 1.5) == 516)
        #expect(Pane.width(page: 1000, stored: 410, factor: 1) == 410)
    }

    @Test("a drawn detail pane stands at the stored width, or at the share of the page without one")
    @MainActor
    func detailPaneDrawnWidth() async {
        final class Seen { var width: CGFloat = 0 }
        for (stored, expected) in [(410, 410), (nil, 300)] as [(CGFloat?, CGFloat)] {
            let seen = Seen()
            let pane = TranscriberDetailPane(title: "Quillet planning", storedWidth: stored) { Text("Point 1") } empty: { EmptyView() }
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { seen.width = $0 }
            let page = HStack(spacing: 0) { Spacer(minLength: 0); pane }
                .environment(\.transcriberPageWidth, 1000)
            let probe = RenderedViewProbe(page, width: 1000, height: 400)
            await probe.settle(4)
            probe.close()
            #expect(abs(seen.width - expected) <= 0.5, "stored \(String(describing: stored)) draws \(seen.width)")
        }
    }

    @Test("a detail pane keeps its actions in view, its edge free and its empty state alone")
    @MainActor
    func detailPaneContent() async throws {
        func pane(_ title: String?, points: Int) -> some View {
            TranscriberDetailPane(title: title, facts: "10 December", storedWidth: rem(344),
                                  actions: [.init(title: "Open meeting", run: {}), .init(title: "Ask", run: {})], onClose: {}) {
                ForEach(0..<points, id: \.self) { point in
                    TranscriberDetailSection(title: "Section \(point + 1)") { Text("Point") }
                }
            } empty: { Text("No meeting selected") }
        }
        // Forty sections are far more than the pane can show, so they scroll between its head and its foot.
        for points in [1, 40] {
            let probe = RenderedViewProbe(pane("Quillet planning", points: points), width: rem(344), height: rem(400))
            defer { probe.close() }
            await probe.settle(4)
            let bounds = probe.window.frame
            func frame(_ label: String) throws -> CGRect { try #require(probe.node(label: label), "no \(label)").frame }
            let close = try frame("Close"), open = try frame("Open meeting"), ask = try frame("Ask"), first = try frame("Section 1")
            for button in [close, open, ask] { #expect(bounds.contains(button), "\(points) sections push \(button) out of \(bounds)") }
            #expect(abs(open.width - ask.width) <= 1 && abs(open.midY - ask.midY) <= 1)
            // Screen coordinates grow upward: the head, the first section, then the actions.
            #expect(close.minY > first.maxY && first.minY > open.maxY)
            // A host lays its resize edge over the leading side, so no control comes near it.
            let edge = bounds.minX + TranscriberTheme.spacing20 - 1
            #expect(probe.nodes.filter { $0.role == "AXButton" }.allSatisfy { $0.frame.minX >= edge })
        }
        let empty = RenderedViewProbe(pane(nil, points: 1), width: rem(344), height: rem(400))
        defer { empty.close() }
        await empty.settle(4)
        #expect(empty.strings.contains("No meeting selected"))
        #expect(!empty.nodes.contains { $0.role == "AXButton" }, "a pane with nothing chosen offers an action")
    }

    @Test("a lone count offers each person by name and hands the chosen one on")
    @MainActor
    func countChooser() {
        let links = ["Avery Quinn", "Jordan Vale"].map { name in
            TranscriberPersonLink(person: MeetingParticipantDraft(participantIdentifier: name, displayName: name),
                                  card: { TranscriberPersonCard(name: name, count: 1, last: nil, folders: []) },
                                  open: {}, filter: {}, rename: {})
        }
        var picked: [String] = []
        let rows = TranscriberAvatarStackLogic.countSections(links) { picked.append($0.person.displayName) }
            .flatMap(\.actions)
        #expect(rows.map(\.title) == ["Avery Quinn", "Jordan Vale"])
        rows.last?.perform()
        #expect(picked == ["Jordan Vale"])
    }

    @Test("the split button chevron half shades and compresses while the pointer is down on it")
    func splitChevronPressed() throws {
        let chrome = try Self.source("native/sources/native-app/design-system/atoms/trigger-chrome.swift")
        #expect(!chrome.contains("private struct TranscriberTriggerIsPressedKey"))
        #expect(!chrome.contains("private extension EnvironmentValues"))
        let overlay = try Self.source("native/sources/native-app/design-system/organisms/meeting-now-overlay.swift")
        #expect(overlay.contains("@Environment(\\.transcriberTriggerIsPressed)"))
        #expect(overlay.contains("TranscriberPressCompression(isPressed: physicalPressed)"))
    }

    @Test("the player controls replace the old play button style")
    func playerControls() throws {
        let player = try Self.source("native/sources/native-app/meeting-recording-player-view.swift")
        #expect(player.contains("TranscriberPlayerControls("))
        #expect(!player.contains("MeetingPlayButtonStyle"))
        let controls = try Self.source("native/sources/native-app/design-system/organisms/player-controls.swift")
        #expect(controls.contains("struct TranscriberPlayerControls"))
        #expect(controls.contains("TranscriberPlayerButtonStyle()"))
        // A disabled skip is the bare glyph, so the dead controls never look more like buttons than the live ones.
        #expect(controls.contains(".buttonStyle(.transcriber(.quiet, disabledPlate: false))"))
    }

    @Test("the setup action bar carries the 71 point onboarding footer metrics")
    func setupActionBar() throws {
        #expect(TranscriberActionBar.SetupMetrics.barHeight == 71)
        #expect(TranscriberActionBar.SetupMetrics.horizontalPadding == 32)
        #expect(TranscriberActionBar.SetupMetrics.spacing == 12)
        #expect(TranscriberActionBar.SetupMetrics.quietSpacing == 8)
        #expect(TranscriberActionBar.SetupMetrics.controlHeight == 32)
        #expect(TranscriberActionBar.SetupMetrics.buttonTextSize == 13)
        #expect(TranscriberActionBar.SetupMetrics.backArrowSize == 15)
        #expect(TranscriberActionBar.SetupMetrics.forwardArrowSize == 16)
        let bar = try Self.source("native/sources/native-app/design-system/organisms/action-bar.swift")
        #expect(bar.contains("case list, setup"))
        #expect(bar.contains("var setupLeadingLabel: String?"))
        #expect(bar.contains("var setupQuietLabel: String?"))
        #expect(bar.contains("var setupPrimaryLabel: String?"))
        #expect(bar.contains("setupPrimaryShowsArrow"))
    }

    @Test("a wide page column stops at 1240 and adds no inset")
    func pageColumn() throws {
        let layout = try Self.source("native/sources/native-app/page-layout.swift")
        let column = try #require(layout.range(of: "func transcriberPageColumn() -> some View {"))
        let body = String(layout[column.upperBound...].prefix(200))
        #expect(body.contains("frame(maxWidth: TranscriberTheme.pageWideMaxWidth"))
        #expect(body.contains("frame(maxWidth: .infinity"))
        #expect(!body.contains(".padding("))
        // The unused wide option is gone, so one name says how a page grows past 960.
        #expect(!layout.contains("wide: Bool"))
    }

    @MainActor
    @Test("a one line row cuts its title before a tag, and a two line row its tags first")
    func rowTags() {
        #expect(TranscriberListRow.keepsTagsWhole(under: nil))
        #expect(!TranscriberListRow.keepsTagsWhole(under: .titleFirst))
        #expect(!TranscriberListRow.keepsTagsWhole(under: .meta))
    }
}
