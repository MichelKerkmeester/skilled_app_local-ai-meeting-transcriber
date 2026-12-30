// ───────────────────────────────────────────────────────────────
// MODULE: Control Row Height Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Controls that stand side by side share one height and one centre line, a chosen card is as tall
// as its neighbour, and a duplicated template takes the keyboard. Every name here is invented.
import AppKit
import Foundation
import HeadlessPresentationTestSupport
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
@Suite("Control rows share one height")
struct ControlRowHeightTests {
    /// The drawn frame of the button a reader hears as `label`, in the hosted view's coordinates.
    private func button<V: View>(_ label: String, in probe: RenderedViewProbe<V>) throws -> CGRect {
        let node = probe.nodes.first { $0.role == NSAccessibility.Role.button.rawValue && $0.label == label }
        return try #require(node.flatMap { probe.localFrame($0) }, "no button \(label) in \(probe.strings)")
    }

    private func expectRow<V: View>(_ labels: [String], in probe: RenderedViewProbe<V>,
                                    height: CGFloat = TranscriberControlSize.regular.height) throws {
        let frames = try labels.map { try button($0, in: probe) }
        for (label, frame) in zip(labels, frames) {
            #expect(abs(frame.height - rem(height)) <= 1, "\(label) is \(frame.height) high")
            #expect(abs(frame.midY - frames[0].midY) <= 1, "\(label) stands at \(frame.midY), not \(frames[0].midY)")
        }
    }

    @Test("A notice's button and its close share the regular height",
          arguments: [TranscriberNotice.Presentation.bar, .panel, .outcome])
    func noticeControls(presentation: TranscriberNotice.Presentation) async throws {
        let probe = RenderedViewProbe(TranscriberNotice(style: .info, presentation: presentation,
                                                        message: "Format words per app", actionTitle: "Set up",
                                                        action: {}, dismissHelp: "Skip app formatting",
                                                        onDismiss: {}),
                                      width: 620, height: 120)
        defer { probe.close() }
        await probe.settle()
        try expectRow(["Set up", "Skip app formatting"], in: probe)
    }

    @Test("The compact sync card's button and its close share the regular height")
    func syncCardControls() async throws {
        let library = SampleLibrary.preview()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let probe = RenderedViewProbe(IPhoneBridgeCard(appState: library.controller.appState,
                                                       controller: library.controller, compact: true)
            .fixedSize(), width: 700, height: 80)
        defer { probe.close() }
        await probe.settle()
        let close = try button(SetupGuideCopy.IPhoneBridge.hideCompanionPrompt, in: probe)
        let others = probe.nodes.filter {
            $0.role == NSAccessibility.Role.button.rawValue && $0.label != SetupGuideCopy.IPhoneBridge.hideCompanionPrompt
        }
        let action = try #require(others.first.flatMap { probe.localFrame($0) }, "\(probe.strings)")
        #expect(abs(action.height - close.height) <= 1, "\(action.height) beside \(close.height)")
        #expect(abs(close.height - rem(TranscriberControlSize.regular.height)) <= 1, "close is \(close.height)")
        #expect(abs(action.midY - close.midY) <= 1)
    }

    @Test("The head of a person's Details form and its own field rows share one height")
    func personDetailsControls() async throws {
        let page = try await ClickPage.open(details: PersonDetails(
            customFields: [PersonCustomField(label: "Slack name", value: "@jordan")]))
        defer { page.close() }
        #expect(page.probe.node(label: PeopleCopy.DetailsTab.editDetails)?.press() == true
            || page.probe.node(label: PeopleCopy.edit)?.press() == true)
        #expect(await page.wait { page.probe.node(label: PeopleCopy.cancel) != nil }, "\(page.probe.strings)")
        await page.probe.settle(10)
        try expectRow([PeopleCopy.cancel, PeopleCopy.save, "Close"], in: page.probe)
        let remove = try button(PeopleCopy.DetailsTab.removeFieldLabel("Slack name"), in: page.probe)
        #expect(abs(remove.height - rem(TranscriberControlSize.regular.height)) <= 1, "remove is \(remove.height)")
        let value = try #require(page.probe.nodes.first {
            $0.label == PeopleCopy.DetailsTab.fieldValue(label: "Slack name")
        }.flatMap { page.probe.localFrame($0) }, "\(page.probe.strings)")
        #expect(abs(remove.midY - value.midY) <= 1, "remove at \(remove.midY), its field at \(value.midY)")
    }

    @Test("The head of the dictionary word pane shares one height with its close")
    func wordPaneControls() async throws {
        let library = SampleLibrary.preview()
        DictionaryBrowserState.shared.reset()
        let probe = RenderedViewProbe(DictionaryView(appState: library.controller.appState,
                                                     controller: library.controller),
                                      width: 1225, height: 900, actsAsKey: true)
        defer {
            DictionaryBrowserState.shared.reset()
            probe.close()
            try? FileManager.default.removeItem(at: library.support)
        }
        await probe.settle(30)
        let row = try #require(probe.nodes.first { $0.label?.hasPrefix("Brennix Labs") == true }, "\(probe.strings)")
        #expect(row.press())
        await probe.settle(30)
        try expectRow([DictionaryPageCopy.edit, "Close"], in: probe)
        let edit = try #require(probe.nodes.first {
            $0.role == NSAccessibility.Role.button.rawValue && $0.label == DictionaryPageCopy.edit
        })
        #expect(edit.press())
        await probe.settle(30)
        try expectRow([DictionaryPageCopy.cancel, DictionaryPageCopy.save, "Close"], in: probe)
        // The cross of a heard form stands beside its field, once there is more than one form.
        let add = try #require(probe.nodes.first {
            $0.role == NSAccessibility.Role.button.rawValue && $0.label == DictionaryPageCopy.addForm
        }, "\(probe.strings)")
        #expect(add.press())
        await probe.settle(30)
        let cross = try #require(probe.nodes.first {
            $0.role == NSAccessibility.Role.button.rawValue
                && $0.label?.hasPrefix(DictionaryPageCopy.WordDetail.remove("")) == true
        }.flatMap { probe.localFrame($0) }, "\(probe.strings)")
        #expect(abs(cross.height - rem(TranscriberControlSize.regular.height)) <= 1, "cross is \(cross.height)")
    }

    @Test("The notch review's two answers share the regular height")
    func notchReviewControls() async throws {
        let probe = RenderedViewProbe(NotchLiveInstructionView(
            instruction: "Rewrite this paragraph", status: "The paragraph changed.", appName: "Notes",
            appIcon: nil, accent: TranscriberTheme.accent, requiresReview: true, outcome: .success,
            onReview: {}, onCollapse: {}, onCancel: {})
            .environment(\.transcriberZoomExempt, true)
            .frame(width: NotchInstructionMetrics.instructionWidth, height: 190),
                                      width: NotchInstructionMetrics.instructionWidth, height: 190)
        defer { probe.close() }
        await probe.settle()
        try expectRow([NotchInstructionLogic.dismissTitle, NotchInstructionLogic.reviewAction], in: probe)
    }

    @Test("A chosen theme card is as tall as its neighbour")
    func themeCards() {
        let theme = OverlayThemeCatalog.named(OverlayThemeCatalog.selectedID())
        func height(chosen: Bool) -> CGFloat {
            NSHostingView(rootView: AppearanceThemeTile(theme: theme, isSelected: chosen, onSelect: {}, onDelete: nil)
                .frame(width: 180)).fittingSize.height
        }
        #expect(height(chosen: true) == height(chosen: false))
    }

    private func page(_ tab: DashboardTab, width: CGFloat) async throws -> (Fixture, RenderedViewProbe<AnyView>) {
        let fixture = try Fixture.make()
        fixture.show(tab)
        // The calendar tab draws the page a person sees: the new page, on by default.
        if tab == .calendar { fixture.appState.usesCalendarScreen = true }
        let probe = RenderedViewProbe(fixture.dashboard, width: width, height: 790, actsAsKey: true)
        await probe.settle(20)
        return (fixture, probe)
    }

    @Test("The calendar, dictionary and template bars hold one height")
    func pageBars() async throws {
        for (tab, labels) in [(DashboardTab.calendar, [CalendarCopy.Shared.today, CalendarCopy.Page.nextWeek]),
                              (.templates, [TemplatesCopy.duplicate, "Text"]),
                              (.dictionary, ["All words", "To review"])] {
            let (fixture, probe) = try await page(tab, width: 1440)
            defer {
                probe.close()
                try? FileManager.default.removeItem(at: fixture.support)
            }
            // The whole name first: a header action may start with the same word as a bar control.
            let buttons = probe.nodes.filter { $0.role == NSAccessibility.Role.button.rawValue }.compactMap(\.label)
            let named = labels.map { wanted in
                buttons.first { $0 == wanted } ?? buttons.first { $0.hasPrefix(wanted) } ?? wanted
            }
            try expectRow(named, in: probe)
            if tab == .dictionary {
                let field = try #require(probe.nodes.first { $0.label == DictionaryPageCopy.Page.searchLabel }
                    .flatMap { probe.localFrame($0) }, "\(probe.strings)")
                let choice = try button(named[0], in: probe)
                #expect(abs(field.midY - choice.midY) <= 1, "field at \(field.midY), switch at \(choice.midY)")
            }
        }
    }

    @Test("A duplicated template takes the keyboard at once",
          arguments: [TemplatesCopy.duplicate, TemplatesCopy.Page.duplicateToEdit])
    func duplicateTakesTheKeyboard(label: String) async throws {
        let (fixture, probe) = try await page(.templates, width: 1440)
        defer {
            probe.close()
            try? FileManager.default.removeItem(at: fixture.support)
        }
        let control = try #require(probe.nodes.first {
            $0.role == NSAccessibility.Role.button.rawValue && $0.label?.hasPrefix(label) == true
        }, "\(probe.strings)")
        #expect(control.press())
        await probe.settle(30)
        #expect(probe.isTypingTarget, "the keyboard stands on \(probe.responderName)")
    }
}
