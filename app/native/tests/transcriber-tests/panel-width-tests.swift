// ───────────────────────────────────────────────────────────────
// MODULE: Panel Width Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import HeadlessPresentationTestSupport
import SwiftUI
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
        #expect(MeetingsPaneMetrics.listWidth(page: 925, factor: 1) == 284)
        #expect(MeetingsPaneMetrics.listWidth(page: 1_400, factor: 1, chosenWidth: 400) == 400)
        #expect(MeetingsPaneMetrics.listWidth(page: 1_400, factor: 1, chosenWidth: 560) == 560)
        #expect(MeetingsPaneMetrics.listWidth(page: 1_400, factor: 1, chosenWidth: 999)
            == MeetingsPaneMetrics.listWidth(page: 1_400, factor: 1))
        #expect(MeetingsPaneMetrics.listWidth(page: 1_400, factor: 1.5, chosenWidth: 300) == 450)

        for factor: CGFloat in [1, 1.5] {
            for pageUnzoomed in stride(from: 520, through: 1_920, by: 37) {
                let page = CGFloat(pageUnzoomed) * factor
                for chosen: CGFloat in [240, 400, 560] {
                    let list = MeetingsPaneMetrics.listWidth(page: page, factor: factor, chosenWidth: chosen)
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
                    let pullMaximum = MeetingsPaneMetrics.listPullMaximum(page: page, factor: factor)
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
            let mainLeast = MeetingsPaneMetrics.mainLeastWidth(factor: factor)
            for pageUnzoomed in stride(from: 760, through: 1_920, by: 37) {
                let page = CGFloat(pageUnzoomed) * factor
                for chosen: CGFloat in [240, 400, 560] {
                    let pane = MeetingsPaneMetrics.previewWidth(
                        page: page, factor: factor, chosenWidth: chosen, mainLeast: mainLeast)
                    let rows = CGFloat(pageUnzoomed) - pane / factor - 1 / factor
                    #expect(rows >= 400 - 1)
                    #expect(pane / factor >= 240 - 1)
                    #expect(pane / factor <= 560)
                }
                let pullMaximum = MeetingsPaneMetrics.previewPullMaximum(
                    page: page, factor: factor, mainLeast: mainLeast)
                let rows = CGFloat(pageUnzoomed) - pullMaximum / factor - 1 / factor
                #expect(rows >= 400 - 1)
                #expect(pullMaximum / factor <= 560)
            }
        }
        #expect(MeetingsPaneMetrics.previewWidth(page: 1_400, factor: 1, chosenWidth: 400, mainLeast: 400) == 400)
        #expect(MeetingsPaneMetrics.previewWidth(page: 1_920, factor: 1, chosenWidth: 560, mainLeast: 400) == 560)
        #expect(MeetingsPaneMetrics.previewWidth(page: 1_400, factor: 1, chosenWidth: 999, mainLeast: 400)
            == MeetingsPaneMetrics.previewWidth(page: 1_400, factor: 1, chosenWidth: nil, mainLeast: 400))
    }

    @Test("a chosen Folders preview width stands inside its limits, the list keeps 400 points and Name keeps its least width")
    func foldersPreviewChosenWidth() {
        let widths: [FoldersColumn: CGFloat] = [.tasks: 60, .people: 80, .dateTime: 138, .length: 60]
        for factor: CGFloat in [1, 1.5] {
            for pageUnzoomed in stride(from: 520, through: 1_920, by: 37) {
                let page = CGFloat(pageUnzoomed) * factor
                let standard = TranscriberFluidLength.sidePanel.points(width: page, factor: factor)
                let plan = FoldersPagePlan.plan(page: page, preview: standard + 1, widths: widths,
                                                nameLeast: 200 * factor, gap: 8 * factor, insets: 40 * factor)
                let needed = FoldersPagePlan.needed(columns: plan.columns, widths: widths,
                                                    nameLeast: 200 * factor, gap: 8 * factor, insets: 40 * factor)
                let mainLeast = max(MeetingsPaneMetrics.mainLeastWidth(factor: factor), needed)
                for chosen: CGFloat in [240, 400, 560] {
                    let pane = MeetingsPaneMetrics.previewWidth(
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
                #expect(MeetingsPaneMetrics.isFolded(page: page, factor: factor) == (pageUnzoomed < 760))
                for chosen: CGFloat in [240, 560] {
                    let list = MeetingsPaneMetrics.listWidth(page: page, factor: factor, chosenWidth: chosen)
                    #expect((list == page) == (pageUnzoomed < 760))
                }
            }
        }
        // The Folders plan reads the standard preview: with these column widths Name at its
        // least width and the rest need 610 points, and the standard preview at the crossing
        // page is 284, so the preview stands from a page of 895 points.
        let widths: [FoldersColumn: CGFloat] = [.tasks: 60, .people: 80, .dateTime: 138, .length: 60]
        func showsPreview(_ page: CGFloat) -> Bool {
            let standard = TranscriberFluidLength.sidePanel.points(width: page, factor: 1)
            return FoldersPagePlan.plan(page: page, preview: standard + 1, widths: widths,
                                        nameLeast: 200, gap: 8, insets: 40).showsPreview
        }
        #expect(!showsPreview(894))
        #expect(showsPreview(895))
    }

    @Test("a Folders panel covers the list under the week on a narrow page and stands beside it on a wide one")
    func foldersPanelCoversWhenNarrow() {
        #expect(MeetingsPaneMetrics.panelCovers(page: 999, factor: 1))
        #expect(!MeetingsPaneMetrics.panelCovers(page: 1_000, factor: 1))
        #expect(MeetingsPaneMetrics.panelCovers(page: 1_498, factor: 1.5))
        #expect(!MeetingsPaneMetrics.panelCovers(page: 1_500, factor: 1.5))
        #expect(!MeetingsPaneMetrics.panelCovers(page: 900, factor: 0))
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
        #expect(MeetingsPaneMetrics.listWidth(
            page: 1_400, factor: 1, chosenWidth: store.storedWidth(panel: TranscriberPanelWidthID.meetingsDeskList)) == 400)
        #expect(MeetingsPaneMetrics.previewWidth(
            page: 1_400, factor: 1, chosenWidth: store.storedWidth(panel: TranscriberPanelWidthID.meetingsPreview),
            mainLeast: 400) == 440)

        store.clear(panel: TranscriberPanelWidthID.meetingsDeskList)
        store.clear(panel: TranscriberPanelWidthID.meetingsPreview)
        #expect(store.storedWidth(panel: TranscriberPanelWidthID.meetingsDeskList) == nil)
        #expect(store.storedWidth(panel: TranscriberPanelWidthID.meetingsPreview) == nil)
        #expect(MeetingsPaneMetrics.listWidth(
            page: 1_400, factor: 1, chosenWidth: store.storedWidth(panel: TranscriberPanelWidthID.meetingsDeskList))
            == MeetingsPaneMetrics.listWidth(page: 1_400, factor: 1))
        #expect(MeetingsPaneMetrics.previewWidth(
            page: 1_400, factor: 1, chosenWidth: store.storedWidth(panel: TranscriberPanelWidthID.meetingsPreview),
            mainLeast: 400)
            == MeetingsPaneMetrics.previewWidth(page: 1_400, factor: 1, chosenWidth: nil, mainLeast: 400))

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

// MARK: - Panel divider keyboard

/// What a divider probe recorded: the widths and stops it committed, its resets and every
/// report that it took or gave up the keyboard.
@MainActor
private final class PanelDividerKeyboardRecorder {
    var verticalCommits: [CGFloat] = []
    var verticalResets = 0
    var verticalPreviews: [CGFloat?] = []
    var horizontalCommits: [Int] = []
    var verticalFocus: [Bool] = []
    var horizontalFocus: [Bool] = []
}

/// The state a keyboard probe shows and changes from the test.
@MainActor
@Observable
private final class KeyboardHolderProbeModel {
    var showsField = false
    var holderPressed = false
    var width: CGFloat = 200
    var selection = 0
}

/// A plain mutable box for a binding a probe passes to the part under test.
private final class ProbeValueBox<Value> {
    var value: Value
    init(_ value: Value) { self.value = value }
}

/// One vertical pull edge and one pull edge between named stops, beside a holder that can take
/// the keyboard and then leave. The white strip at the foot of the probe tells a bitmap reader
/// which end of the bitmap stands at the foot.
private struct PanelDividerKeyboardProbeView: View {
    let model: KeyboardHolderProbeModel
    let recorder: PanelDividerKeyboardRecorder
    @FocusState private var fieldFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            if model.showsField {
                Text("Invented holder")
                    .focusable()
                    .focused($fieldFocused)
                    .onAppear { fieldFocused = true }
                    .onKeyPress(keys: [KeyEquivalent("a")]) { _ in
                        model.holderPressed = true
                        return .handled
                    }
            }
            HStack(alignment: .center, spacing: 0) {
                Color(white: 0.15)
                    .frame(width: model.width, height: rem(120))
                TranscriberPanelWidthDivider(
                    value: model.width, minimum: rem(120), maximum: rem(320), standard: rem(200),
                    side: .leading, label: "Probe panel width",
                    onPreview: { recorder.verticalPreviews.append($0) },
                    onCommit: { drawn in
                        model.width = drawn
                        recorder.verticalCommits.append(drawn)
                    },
                    onReset: {
                        model.width = rem(200)
                        recorder.verticalResets += 1
                    },
                    onFocusChange: { recorder.verticalFocus.append($0) })
                Color.black
                    .frame(width: rem(120), height: rem(120))
            }
            TranscriberPaneDivider(
                stops: [
                    TranscriberPaneDividerStop(id: "two", label: "2 rows", offset: 0),
                    TranscriberPaneDividerStop(id: "one", label: "1 row", offset: -40),
                    TranscriberPaneDividerStop(id: "folded", label: "Folded", offset: -80),
                ],
                selection: model.selection,
                accessibilityLabel: "Probe pane height",
                onCommit: { index in
                    model.selection = index
                    recorder.horizontalCommits.append(index)
                },
                onFocusChange: { recorder.horizontalFocus.append($0) })
                .frame(width: rem(300))
            Spacer(minLength: 0)
            Color.white
                .frame(height: 2)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.black)
    }
}

/// A holder in front of the part under test. The holder takes the keyboard when it
/// appears, so removing it shows who takes the keyboard next.
private struct KeyboardHolderProbe<Content: View>: View {
    let model: KeyboardHolderProbeModel
    @FocusState private var fieldFocused: Bool
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            if model.showsField {
                Text("Invented holder")
                    .focusable()
                    .focused($fieldFocused)
                    .onAppear { fieldFocused = true }
                    .onKeyPress(keys: [KeyEquivalent("a")]) { _ in
                        model.holderPressed = true
                        return .handled
                    }
            }
            content()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.black)
        .padding(TranscriberTheme.spacing12)
    }
}

@Suite("Panel divider keyboard", .serialized)
@MainActor
struct PanelDividerKeyboardTests {
    @Test("no pull edge takes the keyboard at open or when the holder leaves, and each grip draws at rest")
    func edgesStayUnfocused() async throws {
        TranscriberFocusModality.shared.setInput(.pointer)
        let model = KeyboardHolderProbeModel()
        let recorder = PanelDividerKeyboardRecorder()
        let probe = RenderedViewProbe(
            PanelDividerKeyboardProbeView(model: model, recorder: recorder), width: 420, height: 320)
        defer { probe.close() }
        await probe.settle(12, milliseconds: 25)

        // The window only opened. Neither edge may hold the keyboard or take an arrow.
        #expect(focusedLabels(probe).isEmpty,
                "a control held the keyboard at open: \(focusedLabels(probe)), focus reports \(recorder.verticalFocus) and \(recorder.horizontalFocus)")
        let vertical = try #require(probe.node(label: "Probe panel width"), "no vertical probe edge")
        let restBrightness = try #require(
            brightness(in: probe.window, at: windowPoint(centerOf: vertical.frame, in: probe.window)),
            "no bitmap for the vertical grip at rest")
        sendKey(probe.window, keyCode: 124, characters: "\u{F703}")
        sendKey(probe.window, keyCode: 125, characters: "\u{F701}")
        await probe.settle(6, milliseconds: 25)
        #expect(recorder.verticalCommits.isEmpty && recorder.horizontalCommits.isEmpty,
                "an arrow moved an edge at open: widths \(recorder.verticalCommits), stops \(recorder.horizontalCommits)")
        #expect(model.width == 200 && model.selection == 0,
                "an arrow changed a probe edge at open: width \(model.width), stop \(model.selection)")

        // The holder takes the keyboard, then leaves the page.
        #expect(await focusHolder(probe, model: model),
                "the holder never took the keyboard, so its leaving proves nothing: focused \(focusedLabels(probe)), reports \(recorder.verticalFocus) and \(recorder.horizontalFocus)")
        model.showsField = false
        await probe.settle(20, milliseconds: 25)

        #expect(focusedLabels(probe).isEmpty,
                "a control took the keyboard when the holder left: \(focusedLabels(probe)), focus reports \(recorder.verticalFocus) and \(recorder.horizontalFocus)")
        #expect(!recorder.verticalFocus.contains(true) && !recorder.horizontalFocus.contains(true),
                "an edge reported the keyboard after the holder left: \(recorder.verticalFocus) and \(recorder.horizontalFocus)")
        sendKey(probe.window, keyCode: 124, characters: "\u{F703}")
        sendKey(probe.window, keyCode: 123, characters: "\u{F702}")
        sendKey(probe.window, keyCode: 125, characters: "\u{F701}")
        sendKey(probe.window, keyCode: 126, characters: "\u{F700}")
        await probe.settle(6, milliseconds: 25)
        #expect(recorder.verticalCommits.isEmpty && recorder.horizontalCommits.isEmpty,
                "an arrow moved an edge after the holder left: widths \(recorder.verticalCommits), stops \(recorder.horizontalCommits)")

        // A resting grip reads at the border strength, well under the white of a held grip.
        let afterBrightness = try #require(
            brightness(in: probe.window, at: windowPoint(centerOf: vertical.frame, in: probe.window)),
            "no bitmap for the vertical grip after the holder left")
        #expect(restBrightness < 0.6 && afterBrightness < 0.6,
                "a vertical grip drew bright at rest: \(restBrightness) and \(afterBrightness)")
        let horizontal = try #require(probe.node(label: "Probe pane height"), "no horizontal probe edge")
        let horizontalFrame = horizontal.frame
        let horizontalGrip = windowPoint(
            centerOf: CGRect(x: horizontalFrame.midX, y: horizontalFrame.minY + rem(TranscriberPaneDividerMetrics.gripBottomInset + TranscriberPaneDividerMetrics.gripHeight / 2),
                             width: 0, height: 0),
            in: probe.window)
        let horizontalBrightness = try #require(brightness(in: probe.window, at: horizontalGrip),
                                                "no bitmap for the horizontal grip at rest")
        #expect(horizontalBrightness < 0.6,
                "the horizontal grip drew bright at rest: \(horizontalBrightness)")
    }

    @Test("a press on an edge gives it the keyboard, the arrows then move it, and losing the keyboard leaves the arrows to the page")
    func pressGivesKeyboard() async throws {
        TranscriberFocusModality.shared.setInput(.pointer)
        let model = KeyboardHolderProbeModel()
        let recorder = PanelDividerKeyboardRecorder()
        let probe = RenderedViewProbe(
            PanelDividerKeyboardProbeView(model: model, recorder: recorder), width: 420, height: 320)
        defer { probe.close() }
        await probe.settle(12, milliseconds: 25)

        // Synthetic presses answer only in a window the WindowServer holds. It stays at zero
        // alpha with pointer events passing through, so nothing shows on the screen.
        TranscriberHeadlessPresentationOrderInTransparent(probe.window)
        await probe.settle(6, milliseconds: 25)

        let step = rem(TranscriberPaneDividerMetrics.keyboardStep)
        let vertical = try #require(probe.node(label: "Probe panel width"), "no vertical probe edge")
        let verticalPoint = windowPoint(centerOf: vertical.frame, in: probe.window)
        sendMouse(probe.window, .leftMouseDown, at: verticalPoint)
        sendMouse(probe.window, .leftMouseUp, at: verticalPoint)
        await poll(probe) { recorder.verticalFocus.contains(true) }
        #expect(recorder.verticalFocus.contains(true),
                "a press on the vertical edge did not give it the keyboard: reports \(recorder.verticalFocus), focused \(focusedLabels(probe))")
        let heldBrightness = try #require(brightness(in: probe.window, at: verticalPoint),
                                          "no bitmap for the held vertical grip")
        #expect(heldBrightness > 0.85,
                "the vertical grip did not draw bright while a person held it by press: \(heldBrightness)")

        sendKey(probe.window, keyCode: 124, characters: "\u{F703}")
        await probe.settle(6, milliseconds: 25)
        #expect(recorder.verticalCommits.last == 200 + step,
                "the right arrow after a press did not widen by one step: commits \(recorder.verticalCommits)")
        sendKey(probe.window, keyCode: 123, characters: "\u{F702}")
        await probe.settle(6, milliseconds: 25)
        #expect(recorder.verticalCommits.last == 200,
                "the left arrow after a press did not narrow by one step: commits \(recorder.verticalCommits)")

        let horizontal = try #require(probe.node(label: "Probe pane height"), "no horizontal probe edge")
        let horizontalPoint = windowPoint(centerOf: horizontal.frame, in: probe.window)
        sendMouse(probe.window, .leftMouseDown, at: horizontalPoint)
        sendMouse(probe.window, .leftMouseUp, at: horizontalPoint)
        await poll(probe) { recorder.horizontalFocus.contains(true) }
        #expect(recorder.horizontalFocus.contains(true),
                "a press on the horizontal edge did not give it the keyboard: reports \(recorder.horizontalFocus)")
        sendKey(probe.window, keyCode: 125, characters: "\u{F701}")
        await probe.settle(6, milliseconds: 25)
        #expect(recorder.horizontalCommits.last == 1,
                "the down arrow after a press did not step the horizontal edge: commits \(recorder.horizontalCommits)")
        sendKey(probe.window, keyCode: 126, characters: "\u{F700}")
        await probe.settle(6, milliseconds: 25)
        #expect(recorder.horizontalCommits.last == 0,
                "the up arrow after a press did not step the horizontal edge back: commits \(recorder.horizontalCommits)")

        // A pull still moves the vertical edge by the pull, and a double click still resets it.
        let pulledFrom = model.width
        sendMouse(probe.window, .leftMouseDown, at: verticalPoint)
        sendMouse(probe.window, .leftMouseDragged, at: NSPoint(x: verticalPoint.x + 16, y: verticalPoint.y))
        sendMouse(probe.window, .leftMouseUp, at: NSPoint(x: verticalPoint.x + 16, y: verticalPoint.y))
        await poll(probe) { recorder.verticalCommits.count >= 3 }
        await probe.settle(6, milliseconds: 25)
        #expect(recorder.verticalCommits.last == pulledFrom + 16,
                "a pull of 16 points did not widen by the pull: commits \(recorder.verticalCommits) from \(pulledFrom)")

        // The pull moved the edge, so the double click aims at where it stands after the pull.
        let resetPoint = windowPoint(centerOf: (try #require(probe.node(label: "Probe panel width"))).frame,
                                     in: probe.window)
        sendMouse(probe.window, .leftMouseDown, at: resetPoint, clickCount: 1)
        sendMouse(probe.window, .leftMouseUp, at: resetPoint, clickCount: 1)
        sendMouse(probe.window, .leftMouseDown, at: resetPoint, clickCount: 2)
        sendMouse(probe.window, .leftMouseUp, at: resetPoint, clickCount: 2)
        await poll(probe) { recorder.verticalResets >= 1 }
        #expect(recorder.verticalResets >= 1,
                "a double click on the vertical edge did not reset it: resets \(recorder.verticalResets), commits \(recorder.verticalCommits)")
        #expect(model.width == rem(200),
                "a double click did not return the vertical edge to its standard width: \(model.width)")

        // Once the holder holds the keyboard instead, the arrows belong to the page again.
        let commitsBeforeLoss = recorder.verticalCommits
        #expect(await focusHolder(probe, model: model),
                "the holder never took the keyboard from the vertical edge, so its loss proves nothing: reports \(recorder.verticalFocus)")
        #expect(recorder.verticalFocus.last == false,
                "the vertical edge still reported the keyboard while the holder held it: \(recorder.verticalFocus)")
        sendKey(probe.window, keyCode: 124, characters: "\u{F703}")
        await probe.settle(6, milliseconds: 25)
        #expect(recorder.verticalCommits == commitsBeforeLoss,
                "an arrow still moved the vertical edge after it lost the keyboard: \(recorder.verticalCommits)")

        // A VoiceOver step reaches the adjustable action whether or not the edge holds the
        // keyboard, so it moves the edge from the accessibility node itself.
        let assistiveNode = try #require(probe.node(label: "Probe panel width"), "no vertical probe edge")
        let widthBeforeStep = model.width
        let increment = NSSelectorFromString("accessibilityPerformIncrement")
        #expect(assistiveNode.node.responds(to: increment),
                "the vertical edge takes no VoiceOver increment: focused \(focusedLabels(probe))")
        if assistiveNode.node.responds(to: increment) {
            _ = assistiveNode.node.perform(increment)
        }
        await probe.settle(6, milliseconds: 25)
        #expect(recorder.verticalCommits.last == widthBeforeStep + step,
                "a VoiceOver step did not move the vertical edge by one step: commits \(recorder.verticalCommits), width \(model.width) from \(widthBeforeStep)")

        // Walking the key loop is how Tab arrives. It runs here without the keyboard
        // navigation gate, so the run says whether Tab reaches the edge on this Mac at all.
        TranscriberFocusModality.shared.setInput(.keyboard)
        let reportsBeforeWalk = recorder.verticalFocus.count
        for _ in 0..<12 where !recorder.verticalFocus[reportsBeforeWalk...].contains(true) {
            probe.window.selectKeyView(
                following: probe.window.firstResponder as? NSView ?? probe.window.contentView ?? NSView())
            await probe.settle(2, milliseconds: 20)
        }
        TranscriberFocusModality.shared.setInput(.pointer)
        #expect(recorder.verticalFocus[reportsBeforeWalk...].contains(true),
                "walking the key loop never gave the vertical edge the keyboard: reports \(recorder.verticalFocus), focused \(focusedLabels(probe))")
    }

    @Test("a pull edge keeps no mark for a stolen focus after the holder leaves")
    func pullLeavesNoMarkForStolenFocus() async throws {
        TranscriberFocusModality.shared.setInput(.pointer)
        let model = KeyboardHolderProbeModel()
        let recorder = PanelDividerKeyboardRecorder()
        let probe = RenderedViewProbe(
            PanelDividerKeyboardProbeView(model: model, recorder: recorder), width: 420, height: 320)
        defer { probe.close() }
        await probe.settle(12, milliseconds: 25)
        TranscriberHeadlessPresentationOrderInTransparent(probe.window)
        await probe.settle(6, milliseconds: 25)

        // A real pull with movement. Every step of the pull sets a mark again, after the
        // arrival at its start was accepted and spent.
        let step = rem(TranscriberPaneDividerMetrics.keyboardStep)
        let vertical = try #require(probe.node(label: "Probe panel width"), "no vertical probe edge")
        let verticalPoint = windowPoint(centerOf: vertical.frame, in: probe.window)
        sendMouse(probe.window, .leftMouseDown, at: verticalPoint)
        sendMouse(probe.window, .leftMouseDragged, at: NSPoint(x: verticalPoint.x + 8, y: verticalPoint.y))
        // The settles between the steps stand in for the run loop turns of a pull by hand,
        // so the arrival at the pull start is accepted and spent before the next step sets
        // a mark again.
        await probe.settle(4, milliseconds: 25)
        sendMouse(probe.window, .leftMouseDragged, at: NSPoint(x: verticalPoint.x + 16, y: verticalPoint.y))
        await probe.settle(4, milliseconds: 25)
        sendMouse(probe.window, .leftMouseUp, at: NSPoint(x: verticalPoint.x + 16, y: verticalPoint.y))
        await poll(probe) { recorder.verticalCommits.last == 216 }
        #expect(recorder.verticalCommits.last == 216,
                "a pull of 16 points did not widen by the pull: commits \(recorder.verticalCommits)")

        // The wait stands past the short life of a mark. The edge keeps the keyboard the
        // pull gave it at its start, so an arrow still steps it.
        await probe.settle(20, milliseconds: 25)
        sendKey(probe.window, keyCode: 124, characters: "\u{F703}")
        await probe.settle(6, milliseconds: 25)
        #expect(recorder.verticalCommits.last == 216 + step,
                "the edge lost the keyboard its pull gave it while it still held it: commits \(recorder.verticalCommits)")

        #expect(await focusHolder(probe, model: model),
                "the holder never took the keyboard from the vertical edge, so its leaving proves nothing: reports \(recorder.verticalFocus)")
        #expect(recorder.verticalFocus.last == false,
                "the vertical edge still reported the keyboard while the holder held it: \(recorder.verticalFocus)")
        let commitsAtLoss = recorder.verticalCommits
        let reportsAfterLoss = recorder.verticalFocus.count
        model.showsField = false
        await probe.settle(20, milliseconds: 25)
        sendKey(probe.window, keyCode: 124, characters: "\u{F703}")
        sendKey(probe.window, keyCode: 123, characters: "\u{F702}")
        await probe.settle(6, milliseconds: 25)
        #expect(recorder.verticalCommits == commitsAtLoss
                && !recorder.verticalFocus[reportsAfterLoss...].contains(true),
                "a mark left by a pull opened the gate for a stolen focus: commits \(recorder.verticalCommits), reports \(recorder.verticalFocus)")

        // A bare key loop set with pointer modality stands in for the arrival the focus
        // engine makes when it hands the keyboard to the edge, as the Tab walk does with
        // keyboard modality for a given arrival.
        TranscriberFocusModality.shared.setInput(.pointer)
        for _ in 0..<16 where !recorder.verticalFocus[reportsAfterLoss...].contains(true) {
            probe.window.selectKeyView(
                following: probe.window.firstResponder as? NSView ?? probe.window.contentView ?? NSView())
            await probe.settle(2, milliseconds: 20)
        }
        await probe.settle(8, milliseconds: 25)
        sendKey(probe.window, keyCode: 124, characters: "\u{F703}")
        sendKey(probe.window, keyCode: 123, characters: "\u{F702}")
        await probe.settle(6, milliseconds: 25)
        #expect(recorder.verticalCommits == commitsAtLoss
                && !recorder.verticalFocus[reportsAfterLoss...].contains(true),
                "a mark left by a pull accepted a later arrival: commits \(recorder.verticalCommits), reports \(recorder.verticalFocus)")
    }

    @Test("Tab gives each edge the keyboard and the arrows then move it",
          .enabled("Keyboard navigation is off on this Mac") {
              await MainActor.run { NSApplication.shared.isFullKeyboardAccessEnabled }
          })
    func tabGivesKeyboard() async throws {
        let model = KeyboardHolderProbeModel()
        let recorder = PanelDividerKeyboardRecorder()
        let probe = RenderedViewProbe(
            PanelDividerKeyboardProbeView(model: model, recorder: recorder), width: 420, height: 320)
        defer { probe.close() }
        await probe.settle(12, milliseconds: 25)

        let step = rem(TranscriberPaneDividerMetrics.keyboardStep)
        #expect(await walkKeyLoop(probe, toLabel: "Probe panel width"),
                "Tab never reached the vertical edge: focused \(focusedLabels(probe))")
        sendKey(probe.window, keyCode: 124, characters: "\u{F703}")
        await probe.settle(6, milliseconds: 25)
        #expect(recorder.verticalCommits.last == 200 + step,
                "the right arrow after Tab did not widen the vertical edge: commits \(recorder.verticalCommits)")

        #expect(await walkKeyLoop(probe, toLabel: "Probe pane height"),
                "Tab never reached the horizontal edge: focused \(focusedLabels(probe))")
        sendKey(probe.window, keyCode: 125, characters: "\u{F701}")
        await probe.settle(6, milliseconds: 25)
        #expect(recorder.horizontalCommits.last == 1,
                "the down arrow after Tab did not step the horizontal edge: commits \(recorder.horizontalCommits)")
    }

    @Test("no other plain focusable part takes the keyboard at open or when the holder leaves")
    func otherPartsStayUnfocused() async throws {
        let stepped = ProbeValueBox<Int?>(1)
        try await expectUnfocused("stepped slider", value: { String(describing: stepped.value) }) {
            TranscriberSteppedSlider(label: "Probe stepped", steps: [
                TranscriberSteppedSlider.Step(value: 0, title: "Low"),
                TranscriberSteppedSlider.Step(value: 1, title: "Mid"),
                TranscriberSteppedSlider.Step(value: 2, title: "High"),
            ], selection: Binding(get: { stepped.value }, set: { stepped.value = $0 }))
        }

        let sliderFocus = ProbeValueBox<[Bool]>([])
        let slider = ProbeValueBox(1)
        try await expectUnfocused("step slider", value: { String(slider.value) },
                                  tookFocus: { sliderFocus.value.contains(true) }) {
            TranscriberSlider(values: [0, 1, 2], selection: Binding(get: { slider.value }, set: { slider.value = $0 }),
                              label: "Probe slider", valueLabel: { String($0) },
                              onFocusChange: { sliderFocus.value.append($0) })
        }

        let rangeFocus = ProbeValueBox<[Bool]>([])
        let range = ProbeValueBox(50.0)
        try await expectUnfocused("range slider", value: { String(range.value) },
                                  tookFocus: { rangeFocus.value.contains(true) }) {
            TranscriberSlider(value: Binding(get: { range.value }, set: { range.value = $0 }),
                              in: 0...100, marks: [], label: "Probe range",
                              valueLabel: { String(Int($0)) }, step: 1, trackWidth: 200,
                              onFocusChange: { rangeFocus.value.append($0) })
        }
    }

    @Test("a press on the range slider gives it the keyboard")
    func rangePressGivesKeyboard() async throws {
        TranscriberFocusModality.shared.setInput(.pointer)
        let range = ProbeValueBox(50.0)
        let rangeFocus = ProbeValueBox<[Bool]>([])
        let probe = RenderedViewProbe(
            TranscriberSlider(value: Binding(get: { range.value }, set: { range.value = $0 }),
                              in: 0...100, marks: [], label: "Probe range",
                              valueLabel: { String(Int($0)) }, step: 1, trackWidth: 200,
                              onFocusChange: { rangeFocus.value.append($0) }),
            width: 420, height: 200)
        defer { probe.close() }
        await probe.settle(12, milliseconds: 25)
        TranscriberHeadlessPresentationOrderInTransparent(probe.window)
        await probe.settle(6, milliseconds: 25)
        let node = try #require(probe.node(label: "Probe range"), "no range slider node")
        let point = windowPoint(centerOf: node.frame, in: probe.window)
        sendMouse(probe.window, .leftMouseDown, at: point)
        sendMouse(probe.window, .leftMouseUp, at: point)
        await probe.settle(8, milliseconds: 25)
        #expect(rangeFocus.value.contains(true),
                "a press on the range slider did not give it the keyboard: reports \(rangeFocus.value), focused \(focusedLabels(probe))")
    }

    @Test("a press on a slider gives it the keyboard and the arrows then move it, and a VoiceOver step moves the stepped slider")
    func sliderPressGivesKeyboard() async throws {
        TranscriberFocusModality.shared.setInput(.pointer)
        do {
            let slider = ProbeValueBox(1)
            let probe = RenderedViewProbe(
                TranscriberSlider(values: [0, 1, 2],
                                  selection: Binding(get: { slider.value }, set: { slider.value = $0 }),
                                  label: "Probe slider", valueLabel: { String($0) }),
                width: 420, height: 200)
            defer { probe.close() }
            await probe.settle(12, milliseconds: 25)
            TranscriberHeadlessPresentationOrderInTransparent(probe.window)
            await probe.settle(6, milliseconds: 25)
            let node = try #require(probe.node(label: "Probe slider"), "no step slider node")
            let point = windowPoint(centerOf: node.frame, in: probe.window)
            sendMouse(probe.window, .leftMouseDown, at: point)
            sendMouse(probe.window, .leftMouseUp, at: point)
            await probe.settle(8, milliseconds: 25)
            sendKey(probe.window, keyCode: 124, characters: "\u{F703}")
            await probe.settle(6, milliseconds: 25)
            #expect(slider.value == 2,
                    "the right arrow after a press did not move the step slider: \(slider.value)")
        }

        do {
            // The range slider steps by arrow once the key loop gives it the keyboard.
            let range = ProbeValueBox(50.0)
            let rangeFocus = ProbeValueBox<[Bool]>([])
            let probe = RenderedViewProbe(
                TranscriberSlider(value: Binding(get: { range.value }, set: { range.value = $0 }),
                                  in: 0...100, marks: [], label: "Probe range",
                                  valueLabel: { String(Int($0)) }, step: 1, trackWidth: 200,
                                  onFocusChange: { rangeFocus.value.append($0) }),
                width: 420, height: 200)
            defer { probe.close() }
            await probe.settle(12, milliseconds: 25)
            TranscriberFocusModality.shared.setInput(.keyboard)
            for _ in 0..<8 where !rangeFocus.value.contains(true) {
                probe.window.selectKeyView(
                    following: probe.window.firstResponder as? NSView ?? probe.window.contentView ?? NSView())
                await probe.settle(2, milliseconds: 20)
            }
            TranscriberFocusModality.shared.setInput(.pointer)
            #expect(rangeFocus.value.contains(true),
                    "the key loop did not give the range slider the keyboard: reports \(rangeFocus.value)")
            sendKey(probe.window, keyCode: 124, characters: "\u{F703}")
            await probe.settle(6, milliseconds: 25)
            #expect(range.value == 51,
                    "the right arrow after the key loop did not step the range slider: \(range.value), reports \(rangeFocus.value)")
        }

        do {
            let stepped = ProbeValueBox<Int?>(1)
            let probe = RenderedViewProbe(
                TranscriberSteppedSlider(label: "Probe stepped", steps: [
                    TranscriberSteppedSlider.Step(value: 0, title: "Low"),
                    TranscriberSteppedSlider.Step(value: 1, title: "Mid"),
                    TranscriberSteppedSlider.Step(value: 2, title: "High"),
                ], selection: Binding(get: { stepped.value }, set: { stepped.value = $0 })),
                width: 420, height: 260)
            defer { probe.close() }
            await probe.settle(12, milliseconds: 25)
            // A VoiceOver step reaches the adjustable action from the accessibility node.
            let node = try #require(probe.node(label: "Probe stepped"), "no stepped slider node")
            let increment = NSSelectorFromString("accessibilityPerformIncrement")
            #expect(node.node.responds(to: increment),
                    "the stepped slider takes no VoiceOver increment: focused \(focusedLabels(probe))")
            if node.node.responds(to: increment) {
                _ = node.node.perform(increment)
            }
            await probe.settle(6, milliseconds: 25)
            #expect(stepped.value == 2,
                    "a VoiceOver step did not move the stepped slider: \(String(describing: stepped.value))")
        }
    }

    /// Hosts one part behind the holder and checks it neither holds the keyboard at open
    /// nor takes it when the holder leaves, and that no arrow moves its value in either place.
    /// `tookFocus` reads the part's own focus report where it makes one.
    private func expectUnfocused<Content: View>(
        _ name: String, value: () -> String, tookFocus: () -> Bool = { false },
        @ViewBuilder content: @escaping () -> Content
    ) async throws {
        TranscriberFocusModality.shared.setInput(.pointer)
        let model = KeyboardHolderProbeModel()
        let probe = RenderedViewProbe(
            KeyboardHolderProbe(model: model, content: content), width: 520, height: 420)
        defer { probe.close() }
        await probe.settle(16, milliseconds: 25)

        #expect(focusedLabels(probe).isEmpty && !tookFocus(),
                "\(name) held the keyboard at open: focused \(focusedLabels(probe)), reports \(tookFocus())")
        let valueAtOpen = value()
        sendArrows(probe.window)
        await probe.settle(10, milliseconds: 25)
        #expect(value() == valueAtOpen,
                "\(name) took an arrow at open: \(valueAtOpen) to \(value())")

        #expect(await focusHolder(probe, model: model),
                "the holder never took the keyboard before \(name), so its leaving proves nothing: focused \(focusedLabels(probe))")
        model.showsField = false
        await probe.settle(20, milliseconds: 25)

        #expect(focusedLabels(probe).isEmpty && !tookFocus(),
                "\(name) took the keyboard when the holder left: focused \(focusedLabels(probe)), reports \(tookFocus())")
        let valueAfterLeave = value()
        sendArrows(probe.window)
        await probe.settle(10, milliseconds: 25)
        #expect(value() == valueAfterLeave,
                "\(name) took an arrow after the holder left: \(valueAfterLeave) to \(value())")
    }

    private func focusedLabels<Content: View>(_ probe: RenderedViewProbe<Content>) -> [String] {
        probe.nodes.filter(\.isFocused).compactMap(\.label)
    }

    /// Shows the holder and sends it a letter until it answers, which proves the holder itself
    /// holds the keyboard in the focus engine the edges use. The answer is the proof because a
    /// holder's focus does not read back reliably through its accessibility node.
    private func focusHolder<Content: View>(_ probe: RenderedViewProbe<Content>,
                                            model: KeyboardHolderProbeModel) async -> Bool {
        model.showsField = true
        model.holderPressed = false
        for _ in 0..<20 where !model.holderPressed {
            sendKey(probe.window, keyCode: 0, characters: "a")
            await probe.settle(1, milliseconds: 20)
        }
        return model.holderPressed
    }

    private func poll<Content: View>(_ probe: RenderedViewProbe<Content>, until condition: () -> Bool) async {
        for _ in 0..<40 where !condition() {
            await probe.settle(1, milliseconds: 20)
        }
    }

    /// Steps the key loop from wherever it stands until the named control holds the keyboard.
    /// The walk stands in for Tab, so it reports keyboard navigation as the app monitor would
    /// and puts the pointer modality back when it ends.
    private func walkKeyLoop<Content: View>(_ probe: RenderedViewProbe<Content>, toLabel label: String) async -> Bool {
        TranscriberFocusModality.shared.setInput(.keyboard)
        defer { TranscriberFocusModality.shared.setInput(.pointer) }
        for _ in 0..<16 {
            probe.window.selectKeyView(
                following: probe.window.firstResponder as? NSView ?? probe.window.contentView ?? NSView())
            await probe.settle(2, milliseconds: 20)
            if focusedLabels(probe).contains(label) { return true }
        }
        return focusedLabels(probe).contains(label)
    }

    private func sendArrows(_ window: NSWindow) {
        sendKey(window, keyCode: 124, characters: "\u{F703}")
        sendKey(window, keyCode: 125, characters: "\u{F701}")
        sendKey(window, keyCode: 123, characters: "\u{F702}")
        sendKey(window, keyCode: 126, characters: "\u{F700}")
    }

    private func sendKey(_ window: NSWindow, keyCode: UInt16, characters: String) {
        guard let event = NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
            context: nil, characters: characters, charactersIgnoringModifiers: characters,
            isARepeat: false, keyCode: keyCode) else { return }
        window.sendEvent(event)
    }

    private func sendMouse(_ window: NSWindow, _ type: NSEvent.EventType, at point: NSPoint, clickCount: Int = 1) {
        guard let event = NSEvent.mouseEvent(
            with: type, location: point, modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
            context: nil, eventNumber: 0, clickCount: clickCount, pressure: 1) else { return }
        window.sendEvent(event)
    }

    /// The window point at the centre of an accessibility frame in screen coordinates.
    private func windowPoint(centerOf frame: CGRect, in window: NSWindow) -> NSPoint {
        window.convertPoint(fromScreen: NSPoint(x: frame.midX, y: frame.midY))
    }

    /// The brightness at a window point, read from a fresh bitmap of the whole host. The white
    /// strip at the foot of the probe says which end of the bitmap stands at the foot.
    private func brightness(in window: NSWindow, at point: NSPoint) -> CGFloat? {
        guard let host = window.contentView else { return nil }
        host.layoutSubtreeIfNeeded()
        let rect = host.bounds
        guard let bitmap = host.bitmapImageRepForCachingDisplay(in: rect) else { return nil }
        host.cacheDisplay(in: rect, to: bitmap)
        let scale = CGFloat(bitmap.pixelsWide) / max(1, rect.width)
        let x = min(bitmap.pixelsWide - 1, max(0, Int(point.x * scale)))
        let footIsFirstRow = (bitmap.colorAt(x: 1, y: 1)?.usingColorSpace(.sRGB)?.brightnessComponent ?? 0) > 0.8
        let fromFoot = Int(point.y * scale)
        let y = footIsFirstRow ? fromFoot : bitmap.pixelsHigh - 1 - fromFoot
        let clampedY = min(bitmap.pixelsHigh - 1, max(0, y))
        return bitmap.colorAt(x: x, y: clampedY)?.usingColorSpace(.sRGB)?.brightnessComponent
    }
}
