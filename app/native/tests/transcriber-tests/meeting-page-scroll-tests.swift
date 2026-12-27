// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Page Scroll Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// A finished page too low for its document scrolls as a whole, keeps the document at its floor or
// its own height, and keeps what was typed when the window crosses that point.
import AppKit
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
@Suite("Meeting page in a low window")
struct MeetingPageScrollTests {
    @Test("A transcript with open lanes that asks for more than is left scrolls the page as a whole")
    func transcriptNeed() {
        func scrolls(_ need: CGFloat) -> Bool {
            MeetingPageLayout.pageScrolls(viewport: 800, documentTop: 323, factor: 2, stacksDetails: false,
                                          hasWaitingCards: false, documentNeed: need)
        }
        #expect(!scrolls(0))
        #expect(!scrolls(477))
        #expect(scrolls(478))
    }

    @Test("The page scrolls only when less than the floor is left for the document, at every zoom")
    func floorRule() {
        for factor in [CGFloat(1), 1.5, 2] {
            let floor = MeetingPageMetrics.documentFloorHeight * factor
            #expect(!MeetingPageLayout.pageScrolls(viewport: 300 + floor, documentTop: 300, factor: factor,
                                                   stacksDetails: false, hasWaitingCards: false))
            #expect(MeetingPageLayout.pageScrolls(viewport: 299 + floor, documentTop: 300, factor: factor,
                                                  stacksDetails: false, hasWaitingCards: false))
        }
        // Nothing is measured yet, so nothing moves.
        #expect(!MeetingPageLayout.pageScrolls(viewport: 0, documentTop: 300, factor: 1,
                                               stacksDetails: false, hasWaitingCards: false))
        #expect(!MeetingPageLayout.pageScrolls(viewport: 500, documentTop: 0, factor: 1,
                                               stacksDetails: false, hasWaitingCards: false))
    }

    @Test("A stacked details pane scrolls the page as a whole while a line waits, at any room and zoom")
    func stackedWaitingRule() {
        for factor in [CGFloat(1), 1.5, 2] {
            let floor = MeetingPageMetrics.documentFloorHeight * factor
            // Room at and past the floor still scrolls, because the pane below takes the height.
            #expect(MeetingPageLayout.pageScrolls(viewport: 300 + floor, documentTop: 300, factor: factor,
                                                  stacksDetails: true, hasWaitingCards: true))
            #expect(MeetingPageLayout.pageScrolls(viewport: 300 + 4 * floor, documentTop: 300, factor: factor,
                                                  stacksDetails: true, hasWaitingCards: true))
            // Without a waiting line, or without the stack below, the floor alone decides.
            #expect(!MeetingPageLayout.pageScrolls(viewport: 300 + floor, documentTop: 300, factor: factor,
                                                   stacksDetails: true, hasWaitingCards: false))
            #expect(!MeetingPageLayout.pageScrolls(viewport: 300 + floor, documentTop: 300, factor: factor,
                                                   stacksDetails: false, hasWaitingCards: true))
            #expect(MeetingPageLayout.pageScrolls(viewport: 299 + floor, documentTop: 300, factor: factor,
                                                  stacksDetails: false, hasWaitingCards: true))
        }
        // Nothing is measured yet, so nothing moves, also with a waiting line.
        #expect(!MeetingPageLayout.pageScrolls(viewport: 0, documentTop: 300, factor: 1,
                                               stacksDetails: true, hasWaitingCards: true))
        #expect(!MeetingPageLayout.pageScrolls(viewport: 500, documentTop: 0, factor: 1,
                                               stacksDetails: true, hasWaitingCards: true))
    }

    @Test("The wheel goes to the page only from a part with nothing of its own to scroll")
    func wheelRule() {
        #expect(MeetingPageScroll.handsOn(deltaX: 0, deltaY: -8, innerCanScroll: false, pageCanScroll: true))
        #expect(!MeetingPageScroll.handsOn(deltaX: 0, deltaY: -8, innerCanScroll: true, pageCanScroll: true))
        #expect(!MeetingPageScroll.handsOn(deltaX: 0, deltaY: -8, innerCanScroll: false, pageCanScroll: false))
        // A sideways turn stays with a wide table.
        #expect(!MeetingPageScroll.handsOn(deltaX: -8, deltaY: -1, innerCanScroll: false, pageCanScroll: true))
    }

    /// Under the head, the tabs and the floor of the document together, so the page has to scroll.
    private static let lowHeight: CGFloat = 280

    @Test("The page starts to scroll as a whole where the room under its tabs falls below the floor")
    func floorIsTheTurningPoint() async throws {
        // A page that scrolls as a whole gives its document the whole height, so the turn is a jump.
        var rooms: [(scrolls: Bool, room: CGFloat)] = []
        for height in stride(from: CGFloat(300), through: 380, by: 10) {
            let page = try await MeetingPageProbe.make(width: 520, height: height)
            defer { page.close() }
            await page.settle(20)
            let whole = try #require(page.pageScroll)
            let tabs = try #require(page.frame("Transcript"))
            rooms.append((MeetingPageScroll.canScroll(whole), height - tabs.maxY))
        }
        let floor = MeetingPageMetrics.documentFloorHeight
        let still = try #require(rooms.first { !$0.scrolls }, "every height scrolls")
        let moving = try #require(rooms.last { $0.scrolls }, "no height scrolls")
        #expect(moving.room < still.room, "a higher page scrolls while a lower one holds still")
        // The tab word ends a few points above the line its document starts on.
        #expect(still.room >= floor, "the page holds still with \(still.room) points left")
        #expect(moving.room < floor + 16, "the page scrolls with \(moving.room) points left")
    }

    @Test("A low page scrolls as a whole and no part of its document scrolls, with and without the right column",
          arguments: [CGFloat(520), 1_225], ["Notes", "Transcript", "empty"])
    func oneScrollView(width: CGFloat, document: String) async throws {
        let page = try await MeetingPageProbe.make(width: width, height: Self.lowHeight) { library, id in
            if document == "empty" { _ = library.controller.updateMeetingNotes(id: id, notes: "") }
        }
        defer { page.close() }
        if document == "Transcript" { try await page.press("Transcript") }
        await page.settle(20)
        let whole = try #require(page.pageScroll)
        #expect(MeetingPageScroll.canScroll(whole))
        #expect(page.innerScrolls.filter(MeetingPageScroll.canScroll).isEmpty, "\(document) at \(width)")
    }

    @Test("A page with room keeps still")
    func tallPageHoldsStill() async throws {
        let page = try await MeetingPageProbe.make(height: 900)
        defer { page.close() }
        let whole = try #require(page.pageScroll)
        #expect(!MeetingPageScroll.canScroll(whole))
    }

    @Test("A short note on a low page still has the floor under it")
    func documentHasTheFloor() async throws {
        let page = try await MeetingPageProbe.make(width: 520, height: Self.lowHeight) { library, id in
            _ = library.controller.updateMeetingNotes(id: id, notes: "One line.")
        }
        defer { page.close() }
        await page.settle(20)
        try expectFloor(on: page, factor: 1)
    }

    @Test("A draft, the caret and undo survive a window that crosses the floor")
    func draftSurvivesCrossing() async throws {
        let page = try await MeetingPageProbe.make(width: 520, height: 900)
        defer { page.close() }
        await page.show()
        let editor = try #require(page.editor as? NotesEditorTextView)
        editor.window?.makeFirstResponder(editor)
        editor.insertText("Typed draft ", replacementRange: NSRange(location: 0, length: 0))
        await page.settle()
        let caret = editor.selectedRange()

        await page.setHeight(Self.lowHeight)
        let low = try #require(page.pageScroll)
        #expect(MeetingPageScroll.canScroll(low))
        #expect(page.editor === editor)
        #expect(editor.string.contains("Typed draft"))
        #expect(editor.selectedRange() == caret)

        await page.setHeight(900)
        let tall = try #require(page.pageScroll)
        #expect(!MeetingPageScroll.canScroll(tall))
        #expect(page.editor === editor)
        #expect(editor.selectedRange() == caret)
        editor.undo(nil)
        await page.settle()
        #expect(!editor.string.contains("Typed draft"))
    }
}

/// The document starts above its editor, so what lies under the editor's top is the least it has.
@MainActor
private func expectFloor(on page: MeetingPageProbe, factor: CGFloat) throws {
    let whole = try #require(page.pageScroll)
    let content = try #require(whole.documentView)
    let editor = try #require(page.editor?.enclosingScrollView)
    let top = editor.convert(editor.bounds, to: content).minY
    // The room between the tabs and the first line is part of the document too.
    let lead = MeetingPageMetrics.notesShortTopGap * factor + TranscriberTheme.spacing8
    #expect(content.frame.height - top >= MeetingPageMetrics.documentFloorHeight * factor - lead - 1)
}

/// Changes the process-wide zoom, so it runs only in its own process.
@MainActor
@Suite("Meeting page in a low window at zoom", .serialized,
       .enabled(if: ProcessInfo.processInfo.environment["TRANSCRIBER_ZOOM_GLOBAL_TESTS"] == "1"))
struct MeetingPageScrollZoomTests {
    private func setZoom(_ step: TranscriberZoomStep) {
        TranscriberTheme.zoom.set(step)
        UserDefaults.standard.removeObject(forKey: TranscriberZoom.preferenceKey)
    }

    @Test("The smallest window at 150 percent gives the document its floor")
    func smallestWindow() async throws {
        setZoom(.percent150)
        defer { setZoom(.percent100) }
        let page = try await MeetingPageProbe.make(width: 520, height: 600)
        defer { page.close() }
        await page.settle(20)
        let whole = try #require(page.pageScroll)
        #expect(MeetingPageScroll.canScroll(whole))
        try expectFloor(on: page, factor: 1.5)
    }

    @Test("A waiting card stands clear of the stacked pane below it in the smallest window",
          arguments: [TranscriberZoomStep.percent150, .percent200], [1, 3])
    func waitingCardClearOfStackedPane(zoom: TranscriberZoomStep, cards: Int) async throws {
        setZoom(zoom)
        defer { setZoom(.percent100) }
        let page = try await MeetingPageProbe.make(width: 520, height: 660) { library, id in
            try insertWaitingLines(library, meetingID: id, count: cards)
        }
        defer { page.close() }
        try await expectKeepClearOfPane(page, cards: cards)
    }

    @Test("An empty note in the smallest window keeps a waiting card clear of the stacked pane below it")
    func waitingCardClearOfStackedPaneWhenNotesEmpty() async throws {
        setZoom(.percent150)
        defer { setZoom(.percent100) }
        let page = try await MeetingPageProbe.make(width: 520, height: 660) { library, id in
            _ = library.controller.updateMeetingNotes(id: id, notes: "")
            try insertWaitingLines(library, meetingID: id, count: 1)
        }
        defer { page.close() }
        try await page.press("Notes")
        #expect(page.has("No notes for this meeting"))
        try await expectKeepClearOfPane(page, cards: 1)
    }

    /// The cards load from the chat store after the page appears. Each Keep ends before the
    /// pane below starts, in the places the page gives them.
    private func expectKeepClearOfPane(_ page: MeetingPageProbe, cards: Int) async throws {
        func keeps() -> [RenderedAccessibilityNode] {
            page.controls.filter { $0.label?.hasPrefix("Keep suggestion:") == true }
        }
        var found = keeps()
        let deadline = Date().addingTimeInterval(10)
        while found.count < cards, Date() < deadline {
            await page.settle(2)
            found = keeps()
        }
        try #require(found.count == cards, "the page holds \(found.count) waiting cards")
        await page.settle(20)
        // The note stands whole above the cards, so none of its last lines lies under one.
        if let editor = page.editor {
            let root = try #require(editor.window?.contentView)
            let text = editor.convert(editor.bounds, to: root)
            let textBottom = root.isFlipped ? text.maxY : root.bounds.height - text.minY
            let card = try #require(page.textFrame(ChatCopy.NoteSuggestion.fromChat), "no waiting card names its source")
            #expect(textBottom <= card.minY + 1, "the note ends at \(textBottom), the first card starts at \(card.minY)")
        }
        let pane = try #require(page.control("Details"), "the page has no details pane")
        let paneFrame = try #require(page.frame(pane),
                                     "the details pane has no frame")
        for keep in found {
            let keepFrame = try #require(page.frame(keep))
            #expect(keepFrame.maxY <= paneFrame.minY + 1,
                    "Keep ends at \(keepFrame.maxY), the pane starts at \(paneFrame.minY)")
        }
    }

    @Test("A fitting flipped document rests at its top inset, a taller one ends at its cap")
    func endScrollHonoursTopInset() {
        // A short note whose height plus both insets fits the clip is left at rest: scrolling
        // it to 0 would lift its first heading by the top inset.
        #expect(ScreenCatalogEndScroll.fits(documentHeight: 300, topInset: 18, bottomInset: 24, clipHeight: 400))
        #expect(ScreenCatalogEndScroll.fits(documentHeight: 358, topInset: 18, bottomInset: 24, clipHeight: 400))
        #expect(!ScreenCatalogEndScroll.fits(documentHeight: 359, topInset: 18, bottomInset: 24, clipHeight: 400))
        #expect(ScreenCatalogEndScroll.cap(documentHeight: 1000, bottomInset: 24, clipHeight: 400) == 624)
        // The clamp floor is the rest offset -18, never 0, and the ceiling is the cap.
        #expect(ScreenCatalogEndScroll.clampedFlipped(originY: -50, documentHeight: 1000, topInset: 18, bottomInset: 24, clipHeight: 400) == -18)
        #expect(ScreenCatalogEndScroll.clampedFlipped(originY: -18, documentHeight: 1000, topInset: 18, bottomInset: 24, clipHeight: 400) == -18)
        #expect(ScreenCatalogEndScroll.clampedFlipped(originY: 700, documentHeight: 1000, topInset: 18, bottomInset: 24, clipHeight: 400) == 624)
        #expect(ScreenCatalogEndScroll.clampedFlipped(originY: 100, documentHeight: 1000, topInset: 18, bottomInset: 24, clipHeight: 400) == 100)
    }

    /// Saves waiting lines on finished turns of one meeting, as a press of Into a note does.
    private func insertWaitingLines(_ library: SampleLibrary, meetingID: Int64, count: Int) throws {
        let chats = MeetingChatStore(databaseURL: library.store.resolvedDatabaseURL)
        for index in 0..<count {
            let session = try chats.createSession(scope: .init(selection: .meetings([meetingID])),
                                                  title: "Beside", anchorMeetingID: meetingID)
            let turn = try chats.beginTurn(sessionID: session.id, question: "Which risk did we name?",
                                           scope: session.scope, provider: "test", model: "test")
            _ = try chats.finishTurn(turnID: turn.id, answer: "Waiting line \(index + 1).",
                                     citations: [], dependencies: [])
            let suggestion = MeetingChatSuggestion(turnID: turn.id, meetingID: meetingID,
                                                   text: "Waiting line \(index + 1) holds the frame.",
                                                   kind: index == 0 ? "Risk" : nil,
                                                   timestamp: "06:52", sourceSeconds: 412, state: .pending)
            _ = try chats.setSuggestion(suggestion, turnID: turn.id)
        }
    }
}
