// ───────────────────────────────────────────────────────────────
// MODULE: Room For Words Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

/// Words that must stand whole where the room holds them, and read in white where a person can
/// press them.
@MainActor
@Suite("Room for words", .serialized)
struct RoomForWordsTests {
    /// The help each cut text of a view gives after it is laid out, by its whole words. Empty help
    /// means the words stand whole.
    private func help(of view: some View, width: CGFloat, height: CGFloat) async -> [String: String] {
        var seen: [String: String] = [:]
        TranscriberCutTextLog.observer = { seen[$0] = $1 }
        InterfaceFactCenter.shared.begin(page: "room")
        defer {
            InterfaceFactCenter.shared.end()
            TranscriberCutTextLog.observer = nil
        }
        let probe = RenderedViewProbe(view, width: width, height: height)
        defer { probe.close() }
        await probe.settle(10)
        return seen
    }

    private func form(jobTitle: String, custom: String) -> PersonDetailsView {
        var details = PersonDetails()
        details.jobTitle = jobTitle
        details.customFields = [PersonCustomField(label: "Slack name", value: custom, position: 0)]
        return PersonDetailsView(
            personName: "Jordan Synthetic", details: details, available: true, editing: true,
            draft: PersonDetailsDraft(details: details), departments: [],
            onBeginEdit: { _ in }, onAddField: { _ in }, onDraftChange: { _ in }, onSave: {}, onCancel: {})
    }

    // 233 points is the form in the least wide person panel.
    @Test("A short value stands whole in the form of the narrowest person panel")
    func narrowPersonForm() async throws {
        let factor = TranscriberTheme.zoom.factor
        let seen = await help(of: form(jobTitle: "Product designer", custom: "@jordan"),
                              width: 233 * factor, height: 900 * factor)
        #expect(seen["Product designer"] == "", "\(seen)")
        #expect(seen["@jordan"] == "", "\(seen)")
    }

    @Test("A value too long for the whole form keeps its full words in its own tooltip")
    func cutFieldNamesItself() async throws {
        let factor = TranscriberTheme.zoom.factor
        let long = "Lead product designer for the whole Zorvane platform and partner teams"
        let seen = await help(of: form(jobTitle: long, custom: "@jordan"),
                              width: 233 * factor, height: 900 * factor)
        #expect(seen[long] == long, "\(seen)")
    }

    @Test("The labels stand beside their inputs while the form has room for both")
    func labelPlace() {
        for factor: CGFloat in [1, 1.5] {
            let gap = 8 * factor
            #expect(PersonDetailsLogic.stacksLabels(formWidth: 233 * factor, factor: factor, gap: gap))
            #expect(!PersonDetailsLogic.stacksLabels(formWidth: 293 * factor, factor: factor, gap: gap))
            #expect(!PersonDetailsLogic.stacksLabels(formWidth: 0, factor: factor, gap: gap))
        }
    }

    @Test("A donut legend gives a name the room between it and its count")
    func legendName() async throws {
        let name = "Design review"
        func width(_ words: String) -> CGFloat {
            let font = AppFonts.font(size: rem(13), weight: .medium)
            return (words as NSString).size(withAttributes: [.font: font]).width.rounded(.up)
        }
        // The narrow ring, the gap after it, then dot, name, count and share with their gaps, and
        // four points to spare. A spacer that holds room of its own cuts the name here.
        let room = TranscriberChartMetrics.donutSizeNarrow + TranscriberTheme.spacing24
            + TranscriberChartMetrics.legendDotSize + width(name) + width("6") + TranscriberTheme.spacing32
            + 4 * TranscriberTheme.spacing8 + rem(4)
        let chart = TranscriberDonutChart(
            slices: [TranscriberDonutSlice(id: "a", label: name, value: 6, color: .blue)], caption: "Meetings")
            .environment(\.transcriberDonutLegendRowHeight, rem(32))
        let seen = await help(of: chart, width: room, height: rem(220))
        #expect(seen[name] == "", "\(seen)")
    }

    @Test("The owner switch of the action items reads in white")
    func ownerSwitchInk() async throws {
        let page = try await MeetingPageProbe.make { library, id in
            try library.store.updateMeetingNotes(
                id: id, formattedNotes: "## Action items\n\n- [ ] Draft the note\n")
        }
        defer { page.close() }
        await page.show()
        #expect(await page.waitForControl(NotesTaskOrder.byOwnerTitle))
        let frame = try #require(page.frame(NotesTaskOrder.byOwnerTitle))
        let (rep, size) = try #require(page.picture())
        let bitmap = try #require(FinderBitmap(rep: rep, viewWidth: size.width, viewHeight: size.height))
        let ink = try #require(FinderInkLogic.sample(frame: frame, in: bitmap))
        #expect(ink.ink == "primary", "\(ink.ink) \(ink.inkHex) in \(frame)")
    }
}
