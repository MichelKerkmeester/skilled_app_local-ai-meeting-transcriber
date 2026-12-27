// ───────────────────────────────────────────────────────────────
// MODULE: Panel Width Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
@testable import TranscriberApp

@Suite("Panel widths")
struct PanelWidthTests {
    @Test("a stored width inside its limits stands, and a missing, broken or outside one takes the standard")
    func resolvedWidth() {
        #expect(TranscriberPanelWidthLogic.resolved(stored: 260, standard: 284, minimum: 240, maximum: 560) == 260)
        #expect(TranscriberPanelWidthLogic.resolved(stored: nil, standard: 284, minimum: 240, maximum: 560) == 284)
        #expect(TranscriberPanelWidthLogic.resolved(stored: .nan, standard: 284, minimum: 240, maximum: 560) == 284)
        #expect(TranscriberPanelWidthLogic.resolved(stored: 239, standard: 284, minimum: 240, maximum: 560) == 284)
        #expect(TranscriberPanelWidthLogic.resolved(stored: 561, standard: 284, minimum: 240, maximum: 560) == 284)
        #expect(TranscriberPanelWidthLogic.resolved(stored: 240, standard: 284, minimum: 240, maximum: 560) == 240)
        #expect(TranscriberPanelWidthLogic.resolved(stored: 560, standard: 284, minimum: 240, maximum: 560) == 560)
    }

    @Test("a pull stops at the least and the most width, in the direction of its side")
    func dragValue() {
        #expect(TranscriberPanelWidthLogic.dragValue(start: 284, translation: 40, growsRightward: true,
                                                     minimum: 240, maximum: 560) == 324)
        #expect(TranscriberPanelWidthLogic.dragValue(start: 284, translation: -100, growsRightward: true,
                                                     minimum: 240, maximum: 560) == 240)
        #expect(TranscriberPanelWidthLogic.dragValue(start: 284, translation: 1_000, growsRightward: true,
                                                     minimum: 240, maximum: 560) == 560)
        #expect(TranscriberPanelWidthLogic.dragValue(start: 284, translation: 40, growsRightward: false,
                                                     minimum: 240, maximum: 560) == 244)
        #expect(TranscriberPanelWidthLogic.dragValue(start: 284, translation: -100, growsRightward: false,
                                                     minimum: 240, maximum: 560) == 384)
    }

    @Test("a held mark stands at the height the pointer holds the edge, inside it, and at the middle without one")
    func heldMarkHeight() {
        let edge: CGFloat = 600
        #expect(TranscriberPanelWidthLogic.heldVerticalOffset(centerY: nil, edgeHeight: edge) == 0)
        #expect(TranscriberPanelWidthLogic.heldVerticalOffset(centerY: 300, edgeHeight: edge) == 0)
        #expect(TranscriberPanelWidthLogic.heldVerticalOffset(centerY: 433, edgeHeight: edge) == 133)
        #expect(TranscriberPanelWidthLogic.heldVerticalOffset(centerY: 100, edgeHeight: edge) == -200)
        // A pointer past either end holds the mark at that end, still inside the edge.
        #expect(TranscriberPanelWidthLogic.heldVerticalOffset(centerY: 0, edgeHeight: edge)
            == -edge / 2 + TranscriberPaneDividerMetrics.heldMarkHalfHeight)
        #expect(TranscriberPanelWidthLogic.heldVerticalOffset(centerY: 10_000, edgeHeight: edge)
            == edge / 2 - TranscriberPaneDividerMetrics.heldMarkHalfHeight)
        #expect(TranscriberPanelWidthLogic.heldVerticalOffset(centerY: .nan, edgeHeight: edge) == 0)
        #expect(TranscriberPanelWidthLogic.heldVerticalOffset(centerY: 100, edgeHeight: 20) == 0)
    }

    @Test("a chosen Desk list width stands inside its limits and the reading area keeps 400 points at every window width and zoom")
    func deskListChosenWidth() {
        // The standard stays the side panel share, so a page with no chosen width draws at the standard width.
        #expect(MeetingsDeskMetrics.listWidth(page: 925, factor: 1) == 284)
        #expect(MeetingsDeskMetrics.listWidth(page: 1_400, factor: 1, chosenWidth: 400) == 400)
        #expect(MeetingsDeskMetrics.listWidth(page: 1_400, factor: 1, chosenWidth: 560) == 560)
        #expect(MeetingsDeskMetrics.listWidth(page: 1_400, factor: 1, chosenWidth: 999)
            == MeetingsDeskMetrics.listWidth(page: 1_400, factor: 1))
        #expect(MeetingsDeskMetrics.listWidth(page: 1_400, factor: 1.5, chosenWidth: 300) == 450)

        for factor: CGFloat in [1, 1.5] {
            for pageUnzoomed in stride(from: 520, through: 1_920, by: 37) {
                let page = CGFloat(pageUnzoomed) * factor
                for chosen: CGFloat in [240, 400, 560] {
                    let list = MeetingsDeskMetrics.listWidth(page: page, factor: factor, chosenWidth: chosen)
                    if pageUnzoomed < 760 {
                        // Folded, the list takes the whole page whatever width was chosen.
                        #expect(list == page)
                    } else {
                        let reading = CGFloat(pageUnzoomed) - list / factor - 1 / factor
                        #expect(reading >= 400 - 1)
                        #expect(list / factor >= 240 - 1)
                        #expect(list / factor <= 560)
                    }
                }
                if pageUnzoomed >= 760 {
                    let pullMaximum = MeetingsDeskMetrics.listPullMaximum(page: page, factor: factor)
                    let reading = CGFloat(pageUnzoomed) - pullMaximum / factor - 1 / factor
                    #expect(reading >= 400 - 1)
                    #expect(pullMaximum / factor <= 560)
                }
            }
        }
    }

    @Test("a chosen Timeline preview width stands inside its limits and the day rows keep 400 points at every window width and zoom")
    func timelinePreviewChosenWidth() {
        for factor: CGFloat in [1, 1.5] {
            let mainLeast = MeetingsDeskMetrics.mainLeastWidth(factor: factor)
            for pageUnzoomed in stride(from: 760, through: 1_920, by: 37) {
                let page = CGFloat(pageUnzoomed) * factor
                for chosen: CGFloat in [240, 400, 560] {
                    let pane = MeetingsDeskMetrics.previewWidth(
                        page: page, factor: factor, chosenWidth: chosen, mainLeast: mainLeast)
                    let rows = CGFloat(pageUnzoomed) - pane / factor - 1 / factor
                    #expect(rows >= 400 - 1)
                    #expect(pane / factor >= 240 - 1)
                    #expect(pane / factor <= 560)
                }
                let pullMaximum = MeetingsDeskMetrics.previewPullMaximum(
                    page: page, factor: factor, mainLeast: mainLeast)
                let rows = CGFloat(pageUnzoomed) - pullMaximum / factor - 1 / factor
                #expect(rows >= 400 - 1)
                #expect(pullMaximum / factor <= 560)
            }
        }
        #expect(MeetingsDeskMetrics.previewWidth(page: 1_400, factor: 1, chosenWidth: 400, mainLeast: 400) == 400)
        #expect(MeetingsDeskMetrics.previewWidth(page: 1_920, factor: 1, chosenWidth: 560, mainLeast: 400) == 560)
        #expect(MeetingsDeskMetrics.previewWidth(page: 1_400, factor: 1, chosenWidth: 999, mainLeast: 400)
            == MeetingsDeskMetrics.previewWidth(page: 1_400, factor: 1, chosenWidth: nil, mainLeast: 400))
    }

    @Test("a chosen Folders preview width stands inside its limits, the list keeps 400 points and Name keeps its least width")
    func foldersPreviewChosenWidth() {
        let widths: [FoldersColumn: CGFloat] = [.tasks: 60, .people: 80, .date: 80, .time: 50, .length: 60]
        for factor: CGFloat in [1, 1.5] {
            for pageUnzoomed in stride(from: 520, through: 1_920, by: 37) {
                let page = CGFloat(pageUnzoomed) * factor
                let standard = TranscriberFluidLength.sidePanel.points(width: page, factor: factor)
                let plan = FoldersPagePlan.plan(page: page, preview: standard + 1, widths: widths,
                                                nameLeast: 200 * factor, gap: 8 * factor, insets: 40 * factor)
                let needed = FoldersPagePlan.needed(columns: plan.columns, widths: widths,
                                                    nameLeast: 200 * factor, gap: 8 * factor, insets: 40 * factor)
                let mainLeast = max(MeetingsDeskMetrics.mainLeastWidth(factor: factor), needed)
                for chosen: CGFloat in [240, 400, 560] {
                    let pane = MeetingsDeskMetrics.previewWidth(
                        page: page, factor: factor, chosenWidth: chosen, mainLeast: mainLeast)
                    if plan.showsPreview {
                        let listFrame = CGFloat(pageUnzoomed) - pane / factor - 1 / factor
                        #expect(listFrame >= 400 - 1)
                        #expect(listFrame >= needed / factor - 1)
                        #expect(pane / factor >= 240 - 1)
                        #expect(pane / factor <= 560)
                    }
                }
            }
        }
    }

    @Test("a chosen width never folds the Desk or Timeline pane away or brings it back, and the Folders preview folds at the standard width")
    func foldWidthsStay() {
        for factor: CGFloat in [1, 1.5] {
            for pageUnzoomed in stride(from: 520, through: 1_920, by: 41) {
                let page = CGFloat(pageUnzoomed) * factor
                #expect(MeetingsDeskMetrics.isFolded(page: page, factor: factor) == (pageUnzoomed < 760))
                for chosen: CGFloat in [240, 560] {
                    let list = MeetingsDeskMetrics.listWidth(page: page, factor: factor, chosenWidth: chosen)
                    #expect((list == page) == (pageUnzoomed < 760))
                }
            }
        }
        // The Folders plan reads the standard preview: with these column widths Name at its
        // least width and the rest need 610 points, and the standard preview at the crossing
        // page is 284, so the preview stands from a page of 895 points.
        let widths: [FoldersColumn: CGFloat] = [.tasks: 60, .people: 80, .date: 80, .time: 50, .length: 60]
        func showsPreview(_ page: CGFloat) -> Bool {
            let standard = TranscriberFluidLength.sidePanel.points(width: page, factor: 1)
            return FoldersPagePlan.plan(page: page, preview: standard + 1, widths: widths,
                                        nameLeast: 200, gap: 8, insets: 40).showsPreview
        }
        #expect(!showsPreview(894))
        #expect(showsPreview(895))
    }

    @Test("a chosen meeting rail width stands above the side panel share and an outside one falls back to it")
    func meetingRailWidth() {
        #expect(MeetingPageLayout.contextRailWidth(width: 1240, status: .completed, isKnownEmpty: false,
                                                   factor: 1) == 344)
        #expect(MeetingPageLayout.contextRailWidth(width: 1240, status: .completed, isKnownEmpty: false,
                                                   factor: 1, chosenWidth: 400) == 400)
        #expect(MeetingPageLayout.contextRailWidth(width: 1240, status: .completed, isKnownEmpty: false,
                                                   factor: 1, chosenWidth: 999) == 344)
        #expect(MeetingPageLayout.contextRailWidth(width: 1240, status: .completed, isKnownEmpty: false,
                                                   factor: 1.5, chosenWidth: 300) == 450)
    }

    @Test("a chosen Models details width stands above the fluid share, and the list keeps its least width")
    func modelsDetailsWidth() {
        #expect(ModelsPageLayout.paneWidth(1240, factor: 1, chosenWidth: 420) == 420)
        #expect(ModelsPageLayout.paneWidth(1240, factor: 1, chosenWidth: 999) == ModelsPageLayout.paneWidth(1240, factor: 1))
        #expect(ModelsPageLayout.showsPaneBeside(width: 1100, factor: 1, chosenWidth: 480))
        #expect(!ModelsPageLayout.showsPaneBeside(width: 800, factor: 1, chosenWidth: 480))
        #expect(SettingsPageMetrics.resolvedListPoints(300) == 300)
        #expect(SettingsPageMetrics.resolvedListPoints(120) == 180)
        #expect(SettingsPageMetrics.resolvedListPoints(nil) == 180)
        #expect(SettingsPageMetrics.chosenListWidth(300, factor: 1) == 300)
    }

    @Test("chosen chat widths stand above the fluid shares and a wide history still gives way")
    func chatWidths() {
        let metrics = ChatPopoverMetrics(scale: 1)
        #expect(metrics.historyWidth(window: 1400, chosenWidth: 360) == 360)
        #expect(metrics.historyWidth(window: 1400, chosenWidth: 999) == metrics.historyWidth(window: 1400))
        #expect(metrics.inspectorWidth(surface: 1400, chosenWidth: 420) == 420)
        #expect(metrics.inspectorWidth(surface: 1400, chosenWidth: 100) == metrics.inspectorWidth(surface: 1400))
        #expect(metrics.historyGivesWay(width: 800, chosenHistoryWidth: 400))
        #expect(!metrics.historyGivesWay(width: 900, chosenHistoryWidth: 400))
        #expect(ChatPopoverMetrics(scale: 1).panelWidth(visibleColumn: 1200, chosenWidth: 700) == 700)
        #expect(ChatPopoverMetrics(scale: 1).panelWidth(visibleColumn: 600, chosenWidth: 700) == 568)
    }

    @Test("a release stores the pulled width against the width the pull found, and the least at the least")
    func releaseStoresPulledWidth() {
        // The host preview already draws 324 as its value at the release, so the release compares
        // with 284, where the pull found the panel.
        #expect(TranscriberPanelWidthLogic.releasedValue(start: 284, candidate: 324, minimum: 240, maximum: 560) == 324)
        #expect(TranscriberPanelWidthLogic.releasedValue(start: 284, candidate: 284, minimum: 240, maximum: 560) == nil)
        // A pull that grows a fitted width only part way to its least stores the least.
        #expect(TranscriberPanelWidthLogic.releasedValue(start: 200, candidate: 210, minimum: 240, maximum: 560) == 240)
        #expect(TranscriberPanelWidthLogic.releasedValue(start: 200, candidate: 200, minimum: 240, maximum: 560) == nil)
        // A pull back under a fitted start stores nothing new.
        #expect(TranscriberPanelWidthLogic.releasedValue(start: 200, candidate: 190, minimum: 240, maximum: 560) == nil)
    }

    @Test("a pull measured from the pointer start keeps its translation while the edge moves with the panel")
    func pullTracksPointerWhileEdgeMoves() {
        // The pointer starts at 500 and moves to 510, 530 and 560 in global points. The edge
        // stands at the pointer after every step, so each translation still reads from 500.
        let start: CGFloat = 284
        let pointerStart: CGFloat = 500
        var edgeX: CGFloat = 0
        var candidates: [CGFloat] = []
        for pointerX: CGFloat in [510, 530, 560] {
            let candidate = TranscriberPanelWidthLogic.dragValue(
                start: start, translation: pointerX - pointerStart, growsRightward: true,
                minimum: 240, maximum: 560)
            candidates.append(candidate)
            edgeX = pointerStart + (candidate - start)
            #expect(edgeX == pointerX)
        }
        #expect(candidates == [294, 314, 344])
    }

    @Test("one shared width behind several growing columns takes its share of a pull")
    func sharedWidthTakesItsShare() {
        #expect(TranscriberPanelWidthLogic.dragValue(start: 220, translation: 90, growsRightward: true,
                                                     minimum: 160, maximum: 400, growingCount: 3) == 250)
        #expect(TranscriberPanelWidthLogic.dragValue(start: 220, translation: 90, growsRightward: true,
                                                     minimum: 160, maximum: 400, growingCount: 1) == 310)
        #expect(TranscriberPanelWidthLogic.dragValue(start: 220, translation: 90, growsRightward: true,
                                                     minimum: 160, maximum: 400, growingCount: 0) == 310)
        #expect(TranscriberPanelWidthLogic.dragValue(start: 220, translation: 90, growsRightward: false,
                                                     minimum: 160, maximum: 400, growingCount: 3) == 190)
    }

    @Test("a width fitted under its least grows back from where it stands instead of jumping to the least")
    func fittedStart() {
        #expect(TranscriberPanelWidthLogic.dragValue(start: 200, translation: 10, growsRightward: true,
                                                     minimum: 240, maximum: 560) == 210)
        #expect(TranscriberPanelWidthLogic.dragValue(start: 200, translation: -10, growsRightward: true,
                                                     minimum: 240, maximum: 560) == 200)
        #expect(TranscriberPanelWidthLogic.stepped(200, widenBy: -1, step: 8, minimum: 240, maximum: 560) == 200)
        #expect(TranscriberPanelWidthLogic.stepped(200, widenBy: 1, step: 8, minimum: 240, maximum: 560) == 208)
    }
}

@Suite("Panel width storage")
@MainActor
struct PanelWidthStorageTests {
    @Test("a chosen width is kept per panel, forgotten on clear, and a broken value reads as the standard")
    func storage() throws {
        let suite = "PanelWidthStorageTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = TranscriberPanelWidthStore(defaults: defaults)

        #expect(store.width(panel: TranscriberPanelWidthID.meetingsPreview, standard: 344,
                            minimum: 240, maximum: 560) == 344)
        store.setWidth(300, panel: TranscriberPanelWidthID.meetingsPreview)
        #expect(store.storedWidth(panel: TranscriberPanelWidthID.meetingsPreview) == 300)
        #expect(store.width(panel: TranscriberPanelWidthID.meetingsPreview, standard: 344,
                            minimum: 240, maximum: 560) == 300)
        #expect(store.storedWidth(panel: TranscriberPanelWidthID.sidebar) == nil)

        defaults.set("broken", forKey: "panelWidth.\(TranscriberPanelWidthID.sidebar)")
        #expect(store.width(panel: TranscriberPanelWidthID.sidebar, standard: 196,
                            minimum: 168, maximum: 320) == 196)

        defaults.set(Double.infinity, forKey: "panelWidth.\(TranscriberPanelWidthID.modelsDetails)")
        #expect(store.width(panel: TranscriberPanelWidthID.modelsDetails, standard: 344,
                            minimum: 240, maximum: 480) == 344)

        store.setWidth(999, panel: TranscriberPanelWidthID.meetingsPreview)
        #expect(store.width(panel: TranscriberPanelWidthID.meetingsPreview, standard: 344,
                            minimum: 240, maximum: 560) == 344)

        store.clear(panel: TranscriberPanelWidthID.meetingsPreview)
        #expect(store.storedWidth(panel: TranscriberPanelWidthID.meetingsPreview) == nil)
    }

    @Test("a new store reads the Desk list and preview widths at open, and a reset forgets both to the standard")
    func deskAndPreviewStorage() throws {
        let suite = "PanelWidthStorageTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(400, forKey: "panelWidth.\(TranscriberPanelWidthID.meetingsDeskList)")
        defaults.set(440, forKey: "panelWidth.\(TranscriberPanelWidthID.meetingsPreview)")
        let store = TranscriberPanelWidthStore(defaults: defaults)

        #expect(store.storedWidth(panel: TranscriberPanelWidthID.meetingsDeskList) == 400)
        #expect(store.storedWidth(panel: TranscriberPanelWidthID.meetingsPreview) == 440)
        #expect(MeetingsDeskMetrics.listWidth(
            page: 1_400, factor: 1, chosenWidth: store.storedWidth(panel: TranscriberPanelWidthID.meetingsDeskList)) == 400)
        #expect(MeetingsDeskMetrics.previewWidth(
            page: 1_400, factor: 1, chosenWidth: store.storedWidth(panel: TranscriberPanelWidthID.meetingsPreview),
            mainLeast: 400) == 440)

        store.clear(panel: TranscriberPanelWidthID.meetingsDeskList)
        store.clear(panel: TranscriberPanelWidthID.meetingsPreview)
        #expect(store.storedWidth(panel: TranscriberPanelWidthID.meetingsDeskList) == nil)
        #expect(store.storedWidth(panel: TranscriberPanelWidthID.meetingsPreview) == nil)
        #expect(MeetingsDeskMetrics.listWidth(
            page: 1_400, factor: 1, chosenWidth: store.storedWidth(panel: TranscriberPanelWidthID.meetingsDeskList))
            == MeetingsDeskMetrics.listWidth(page: 1_400, factor: 1))
        #expect(MeetingsDeskMetrics.previewWidth(
            page: 1_400, factor: 1, chosenWidth: store.storedWidth(panel: TranscriberPanelWidthID.meetingsPreview),
            mainLeast: 400)
            == MeetingsDeskMetrics.previewWidth(page: 1_400, factor: 1, chosenWidth: nil, mainLeast: 400))

        // A defaults write after the store opened does not move its readers.
        defaults.set(300, forKey: "panelWidth.\(TranscriberPanelWidthID.meetingsDeskList)")
        #expect(store.storedWidth(panel: TranscriberPanelWidthID.meetingsDeskList) == nil)
    }

    @Test("a store reads each number once when it opens, so a later defaults write does not move its readers")
    func readsOnceAtOpen() throws {
        let suite = "PanelWidthStorageTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(300, forKey: "panelWidth.\(TranscriberPanelWidthID.sidebar)")
        let store = TranscriberPanelWidthStore(defaults: defaults)
        #expect(store.storedWidth(panel: TranscriberPanelWidthID.sidebar) == 300)

        defaults.set(200, forKey: "panelWidth.\(TranscriberPanelWidthID.sidebar)")
        #expect(store.storedWidth(panel: TranscriberPanelWidthID.sidebar) == 300)

        store.setWidth(240, panel: TranscriberPanelWidthID.sidebar)
        #expect(store.storedWidth(panel: TranscriberPanelWidthID.sidebar) == 240)
        #expect(defaults.double(forKey: "panelWidth.\(TranscriberPanelWidthID.sidebar)") == 240)
    }
}

@Suite("Panel divider cursor")
@MainActor
struct PanelDividerCursorTests {
    @Test("a held divider keeps the resize pointer while a hand handle moves under it")
    func resizePointerWinsWhileHeld() {
        var shown: [DragHandCursorPointer] = []
        let owner = DragHandCursorOwner { shown.append($0) }

        owner.setHovered(true, for: "block-grip")
        owner.setDividerDragging(true, for: "preview-edge")
        owner.setHovered(true, for: "block-grip")
        #expect(shown.last == .resizeLeftRight)

        owner.setDividerDragging(false, for: "preview-edge")
        #expect(shown.last == .arrow)

        owner.setHovered(true, for: "block-grip")
        #expect(shown.last == .openHand)

        owner.setDividerHovered(true, for: "preview-edge")
        #expect(shown.last == .resizeLeftRight)

        owner.setHovered(false, for: "block-grip")
        owner.setDividerHovered(false, for: "preview-edge")
        #expect(shown.last == .arrow)
    }
}

@Suite("Panel width store readers", .serialized)
@MainActor
struct PanelWidthStoreReaderTests {
    @Test("a store write moves a laid out page column at once")
    func storeWriteMovesLaidOutColumn() async throws {
        // The probe hosts the real meeting page in a hidden window. The rail edge reads its
        // width from the live store, so a write through the store must lay the page out again
        // with no other change.
        let store = TranscriberPanelWidthStore.live
        store.clear(panel: TranscriberPanelWidthID.meetingRail)
        defer { store.clear(panel: TranscriberPanelWidthID.meetingRail) }
        let probe = try await MeetingPageProbe.make()
        defer { probe.close() }
        let edge = try #require(probe.control("Details width"), "no details edge on the page")
        let beforeFrame = try #require(probe.frame(edge), "no frame for the details edge")
        let beforeWidth = try #require(edge.value.flatMap { Int($0.split(separator: " ").first ?? "") },
                                       "no width on the details edge")

        store.setWidth(560, panel: TranscriberPanelWidthID.meetingRail)
        await probe.settle(20)

        let moved = try #require(probe.control("Details width"), "no details edge after the write")
        let drawn = 560 * TranscriberTheme.zoom.factor
        #expect(moved.value == "\(Int(drawn.rounded())) points")
        let afterFrame = try #require(probe.frame(moved), "no frame for the details edge after the write")
        // The rail stands at the trailing side, so a wider rail moves its edge left by the growth.
        #expect(abs((afterFrame.minX - beforeFrame.minX) + (drawn - CGFloat(beforeWidth))) <= 2)
    }
}

@Suite("Panel divider accessibility")
struct PanelDividerAccessibilityTests {
    @Test("arrows widen in the direction their side reads, and VoiceOver reads the width in points")
    func arrowsAndValue() {
        #expect(TranscriberPanelWidthLogic.widenSteps(rightArrow: true, side: .leading) == 1)
        #expect(TranscriberPanelWidthLogic.widenSteps(rightArrow: false, side: .leading) == -1)
        #expect(TranscriberPanelWidthLogic.widenSteps(rightArrow: true, side: .trailing) == -1)
        #expect(TranscriberPanelWidthLogic.widenSteps(rightArrow: false, side: .trailing) == 1)
        #expect(TranscriberPanelWidthLogic.stepped(284, widenBy: 1, step: 8, minimum: 240, maximum: 560) == 292)
        #expect(TranscriberPanelWidthLogic.stepped(560, widenBy: 1, step: 8, minimum: 240, maximum: 560) == 560)
        #expect(TranscriberPanelWidthLogic.accessibilityValue(width: 448.4) == "448 points")
        #expect(TranscriberPanelWidthLogic.accessibilityValue(width: 448.6) == "449 points")
    }
}
