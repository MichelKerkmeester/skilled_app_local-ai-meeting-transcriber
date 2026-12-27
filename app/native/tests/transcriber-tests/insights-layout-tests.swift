// ───────────────────────────────────────────────────────────────
// MODULE: Insights Layout Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import SwiftUI
import Testing
@testable import TranscriberCore
@testable import TranscriberApp

/// Where the header bar and the cards stand while the page loads and after, in a hosted page whose
/// scroll bar takes space. The page is measured at the zoom the process already has, so the suite
/// changes it only in the check that asks for it through the environment.
@MainActor
@Suite("Insights layout", .serialized)
struct InsightsLayoutTests {
    @MainActor
    private final class Page {
        var frames: [String: CGRect] = [:]
        var isOpen = false
    }

    private static let now = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 19, hour: 12))!

    /// Thirty days of figures, enough for the loaded page to run past the window and scroll.
    private static func snapshot(apps: [InsightsUsage] = [InsightsUsage(id: "a", name: "Notes", sessions: 74, words: 10)],
                                 types: [InsightsUsage] = [InsightsUsage(id: "t", name: "Standup", sessions: 9, words: 10)],
                                 models: [InsightsUsage] = [], cotypist: InsightsCotypistTotals? = nil)
        -> InsightsSnapshot {
        let calendar = Calendar.current
        let start = calendar.date(byAdding: .day, value: -29, to: calendar.startOfDay(for: now))!
        let days = (0..<30).map { index in
            InsightsDailyActivity(date: calendar.date(byAdding: .day, value: index, to: start)!,
                                  words: 400 + index * 20, meetings: index % 3, meetingWords: 100, averageWPM: 130)
        }
        let totals = InsightsTotals(dictationWords: 15755, dictationSessions: 184, meetingWords: 48360,
                                    meetings: 24, averageWPM: 138, meetingDurationSeconds: 45600)
        return InsightsSnapshot(
            range: .thirtyDays, generatedAt: now, lifetime: totals, selected: totals, dailyActivity: days,
            currentStreakDays: 6, longestStreakDays: 12, activeDaysInRange: 30, dictationWords: [], meetingWords: [],
            modelUsage: models, appUsage: apps, meetingTypeUsage: types, cotypist: cotypist)
    }

    private func settle(_ probe: RenderedViewProbe<some View>) async {
        await probe.settle()
        for scroll in probe.scrollViews {
            scroll.scrollerStyle = .legacy
            scroll.tile()
        }
        await probe.settle()
    }

    // At 390 the totals keep two columns in a tight window. The last width is the detail of the 520
    // point window beside the rail.
    @Test("the header bar and the cards keep their places when the figures arrive", arguments: [
        CGFloat(1180), CGFloat(1000), CGFloat(672), CGFloat(390), CGFloat(278),
    ])
    func loadingKeepsEveryPlace(width: CGFloat) async throws {
        let page = Page()
        let view = InsightsView(
            initialSection: .words,
            loadSnapshot: { _ in
                while !page.isOpen { try await Task.sleep(for: .milliseconds(10)) }
                return Self.snapshot()
            },
            loadCuriosity: { _, _ in nil }, onBack: {}, clock: { Self.now },
            onLayout: { page.frames[$0] = $1 })
        let probe = RenderedViewProbe(view, width: width * TranscriberTheme.zoom.factor, height: 700 * TranscriberTheme.zoom.factor)
        defer { probe.close() }
        await settle(probe)
        let loading = page.frames
        page.isOpen = true
        await settle(probe)
        let loaded = page.frames

        // The scroll bar is there, so the equality below covers it.
        let scroll = try #require(probe.scrollViews.first)
        #expect((scroll.documentView?.frame.height ?? 0) > scroll.contentView.bounds.height)
        #expect(scroll.contentView.bounds.width < scroll.frame.width)
        // The streak grid is the placeholder cells while loading and the week rows afterwards.
        for id in ["bar", "strip", "chart", "streak", "streak-grid"] {
            let before = try #require(loading[id], "\(id) before")
            let after = try #require(loaded[id], "\(id) after")
            #expect(abs(before.minX - after.minX) <= 1, "\(id) moved across: \(before) to \(after)")
            #expect(abs(before.minY - after.minY) <= 1, "\(id) moved down: \(before) to \(after)")
            #expect(abs(before.width - after.width) <= 1, "\(id) changed width: \(before) to \(after)")
            #expect(abs(before.height - after.height) <= 1, "\(id) changed height: \(before) to \(after)")
        }
        // The loading shapes of the totals stay inside their card.
        let card = try #require(loading["strip"])
        let shapes = try #require(loading["strip-shapes"])
        #expect(shapes.minY >= card.minY - 1 && shapes.maxY <= card.maxY + 1, "shapes \(shapes) outside the card \(card)")
        let strip = try #require(loaded["strip"])
        let bar = try #require(loaded["bar"])
        #expect(bar.minX == 0 && abs(bar.width - width * TranscriberTheme.zoom.factor) <= 1, "the bar is \(bar)")
        let leading = strip.minX - bar.minX
        let trailing = bar.maxX - strip.maxX
        #expect(abs(leading - trailing) <= 1, "gutters \(leading) and \(trailing)")
    }

    @Test("the loading calendar stands where the loaded weeks do at 150 percent",
          .enabled(if: ProcessInfo.processInfo.environment["TRANSCRIBER_ZOOM_GLOBAL_TESTS"] == "1"))
    func loadingCalendarKeepsItsPlaceZoomed() async throws {
        TranscriberTheme.zoom.set(.percent150)
        defer { TranscriberTheme.zoom.set(.percent100) }
        try await loadingKeepsEveryPlace(width: 1000)
    }

    @Test("a date within a label's width of the period end gives its place to it")
    func crowdedEndTickLeaves() {
        func kept(_ centres: [CGFloat]) -> Set<Int> {
            TranscriberBarChartLogic.clearTicks(centres.enumerated().map { (index: $0.offset, centre: $0.element, width: 40) },
                                                gap: 4)
        }
        // The end stands 79 points past its neighbour, one short of a label's width of room.
        #expect(kept([0, 100, 179]) == [0, 2])
        #expect(kept([0, 100, 180]) == [0, 1, 2])
        // Further from the end the small gap is enough.
        #expect(kept([0, 44, 124]) == [0, 1, 2])
    }

    @Test("side by side, the rows of the two breakdowns stand on the same lines")
    func pairedListsEndTogether() async throws {
        let apps = ["Notes", "Mail", "Slack", "Safari", "Finder"]
        func usage(_ names: [String]) -> [InsightsUsage] {
            names.enumerated().map { InsightsUsage(id: $0.element, name: $0.element, sessions: 9 - $0.offset, words: 100) }
        }
        let snapshot = Self.snapshot(apps: usage(apps),
                                     types: usage(["Standup", "Review", "Planning", "Workshop", "Retro"]))
        // Without Daily activity the two breakdowns share their row again, as they do further down.
        let suite = "InsightsLayoutTests.paired.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = InsightsLayoutStore(defaults: defaults)
        store.save(InsightsCardLayout(hidden: [.dailyActivity]))
        let view = InsightsView(initialSection: .words, loadSnapshot: { _ in snapshot },
                                loadCuriosity: { _, _ in nil }, onBack: {}, clock: { Self.now },
                                layoutStore: store)
        let probe = RenderedViewProbe(view, width: 1000 * TranscriberTheme.zoom.factor, height: 2000 * TranscriberTheme.zoom.factor)
        defer { probe.close() }
        await probe.settle()
        // A ranked row speaks its name and its figures in one, a legend row its share as its name.
        let ranked = probe.nodes.filter { node in
            node.text.contains { text in apps.contains { text.hasPrefix("\($0), ") && text.contains(InsightsCopy.Chart.wordCount(100)) } }
        }.map(\.frame).sorted { $0.minY < $1.minY }
        let legend = probe.nodes.filter { $0.label?.hasSuffix(" percent") == true }.map(\.frame).sorted { $0.minY < $1.minY }
        try #require(ranked.count == 5 && legend.count == 5, "\(ranked.count) rows beside \(legend.count)")
        for (row, entry) in zip(ranked, legend) {
            // The ranked row speaks from the box of its words, so the centres tell the line.
            #expect(abs(row.midY - entry.midY) <= 1, "\(entry) beside \(row)")
        }
    }

    // At 1000 the two cards stand side by side, and at 640 they stack with the legend at its own pitch.
    @Test("with more types than the legend holds, the button under the ring ends on the legend's last row",
          arguments: [CGFloat(1000), CGFloat(640)])
    func typeToggleEndsWithTheLegend(width: CGFloat) async throws {
        func usage(_ names: [String]) -> [InsightsUsage] {
            names.enumerated().map { InsightsUsage(id: $0.element, name: $0.element, sessions: 9 - $0.offset, words: 100) }
        }
        let snapshot = Self.snapshot(apps: usage(["Notes", "Mail", "Slack", "Safari", "Finder", "Terminal"]),
                                     types: usage(["Standup", "Review", "Planning", "Workshop", "Retro", "Kickoff"]))
        let view = InsightsView(initialSection: .words, loadSnapshot: { _ in snapshot },
                                loadCuriosity: { _, _ in nil }, onBack: {}, clock: { Self.now })
        let probe = RenderedViewProbe(view, width: width * TranscriberTheme.zoom.factor, height: 2600 * TranscriberTheme.zoom.factor)
        defer { probe.close() }
        await probe.settle()
        let button = try #require(probe.node(label: InsightsCopy.Breakdown.showAllTypes)).frame
        // Screen frames count upwards, so the last row is the one with the smallest y.
        let last = try #require(probe.nodes.filter { $0.label?.hasSuffix(" percent") == true }.map(\.frame)
            .min { $0.minY < $1.minY })
        #expect(abs(button.minY - last.minY) <= 1, "\(button) beside \(last)")
        #expect(button.maxX <= last.minX, "\(button) stands under the ring, left of \(last)")
    }

    @Test("side by side, the model card's note ends level with the typing card's last caption")
    func modelAndTypingEndTogether() async throws {
        let snapshot = Self.snapshot(
            models: [InsightsUsage(id: "whisper:small", name: "Whisper Small", sessions: 96, words: 8400, backend: "whisper"),
                     InsightsUsage(id: "unknown", name: "Not recorded", sessions: 36, words: 2255)],
            cotypist: InsightsCotypistTotals(wordsAccepted: 4210, suggestionsAccepted: 612, acceptanceRate: 0.38, rateDays: 14))
        // Hide the cards ahead of them so the model and typing cards share their row.
        let suite = "InsightsLayoutTests.models.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = InsightsLayoutStore(defaults: defaults)
        store.save(InsightsCardLayout(hidden: [.dailyActivity, .ranking, .streak, .apps, .meetingTypes]))
        let view = InsightsView(initialSection: .words, loadSnapshot: { _ in snapshot },
                                loadCuriosity: { _, _ in nil }, onBack: {}, clock: { Self.now },
                                layoutStore: store)
        let probe = RenderedViewProbe(view, width: 1000 * TranscriberTheme.zoom.factor, height: 2000 * TranscriberTheme.zoom.factor)
        defer { probe.close() }
        await probe.settle()
        let note = try #require(probe.node(containing: InsightsCopy.Breakdown.unrecordedModelNote(36))).frame
        let caption = try #require(probe.node(containing: InsightsCopy.Breakdown.takenLastDays(14))).frame
        // Screen frames count upwards, so the lower edge is the smallest y.
        #expect(abs(note.minY - caption.minY) <= 1, "\(note) beside \(caption)")
    }

    @Test("the achievements stand two across on a narrow page, and one across only where two cannot",
          arguments: [(CGFloat(340), 2), (CGFloat(246), 1)])
    func achievementColumns(width: CGFloat, columns: Int) async throws {
        let badges = InsightsBoardFixture.achievements(InsightsBoardFixture.wide)
        let probe = RenderedViewProbe(AchievementGallery(badges: badges, onSelect: { _ in }),
                                      width: width * TranscriberTheme.zoom.factor, height: 1600 * TranscriberTheme.zoom.factor)
        defer { probe.close() }
        await probe.settle()
        let tiles = try badges.map { badge in
            try #require(probe.nodes.first { $0.label?.hasPrefix("\(badge.title), ") == true }, "\(badge.title)").frame
        }
        #expect(Set(tiles.map { $0.minX.rounded() }).count == columns, "\(tiles)")
        // The tiles of a row draw to one height, however their words wrap.
        for row in Dictionary(grouping: tiles, by: { $0.midY.rounded() }).values {
            #expect(Set(row.map { $0.height.rounded() }).count == 1, "\(row)")
        }
    }

    @Test("the Curiosities row opens on a press and says whether it is open")
    func curiositiesRowSaysItsState() async throws {
        let view = InsightsView(initialSection: .words, loadSnapshot: { _ in Self.snapshot() },
                                loadCuriosity: { _, _ in nil }, onBack: {}, clock: { Self.now })
        let probe = RenderedViewProbe(view, width: 1000 * TranscriberTheme.zoom.factor, height: 2000 * TranscriberTheme.zoom.factor)
        defer { probe.close() }
        await probe.settle()
        let closed = try #require(probe.node(label: InsightsCopy.Curiosities.title))
        #expect(closed.value == InsightsCopy.Curiosities.collapsed)
        #expect(closed.press())
        await probe.settle()
        #expect(probe.node(label: InsightsCopy.Curiosities.title)?.value == InsightsCopy.Curiosities.expanded)
        #expect(probe.strings.contains { $0.contains(InsightsCopy.Curiosities.noEligibleSwitches) })
        // One card holds both. Two cards would put their padding and the gap between them here.
        let row = try #require(probe.node(label: InsightsCopy.Curiosities.title)).frame
        let heading = try #require(probe.node(containing: InsightsCopy.Curiosities.metricTitle)).frame
        let gap = row.minY - heading.maxY
        #expect(row.height > 0 && heading.height > 0)
        #expect(gap >= 0 && gap < TranscriberTheme.spacing20, "gap \(gap) from \(row) to \(heading)")
    }

    @Test("the first dictation draws no sparkline in any cell, so the cells stay alike")
    func firstDictationStripHasNoLines() {
        let base = Self.snapshot()
        let first = InsightsSnapshot(
            range: base.range, generatedAt: base.generatedAt, lifetime: base.lifetime, selected: base.selected,
            dailyActivity: base.dailyActivity, currentStreakDays: 1, longestStreakDays: 1, activeDaysInRange: 1,
            dictationWords: [], meetingWords: [],
            firstDictation: InsightsFirstDictation(destinationName: "Notes", day: Self.now, words: 24))
        #expect(InsightsPageLogic.periodItems(base).contains { $0.showsTrend })
        #expect(!InsightsPageLogic.periodItems(first).contains { $0.showsTrend })
    }

    /// Fails when the tooltip under a sparkline slides left over the words of its own cell again.
    @Test("a tooltip under a sparkline starts no further left than the line while the card has room")
    func sparklineTooltipStaysOffTheFigure() {
        // Measured from the leading edge of the line, with the card reaching well past it on both sides.
        let card: ClosedRange<CGFloat> = -200...600
        func x(_ side: TranscriberSparklineTooltipSide, at point: CGFloat, within: ClosedRange<CGFloat>) -> CGFloat {
            TranscriberSparklineLogic.tooltipX(side, x: point, width: 180, within: within)
        }
        // Near the start it grows to the right of the point, and further on it centres on it.
        #expect(x(.below, at: 0, within: card) == 90)
        #expect(x(.below, at: 130, within: card) == 130)
        #expect(x(.above, at: 0, within: card) == 0)
        // At the card's end its edge wins, and the tooltip rests on it.
        #expect(x(.below, at: 560, within: card) == 510)
        #expect(x(.below, at: 0, within: -900...68) == -22)
        #expect(x(.above, at: 0, within: -900...68) == -22)
        // A card narrower than the tooltip centres it, as above.
        #expect(x(.below, at: 0, within: -10...70) == 30)
    }

    // At 800 no line fits beside a whole figure in four cells, and each still fits beside its value.
    @Test("four cells too narrow for a line beside a figure keep their lines under the labels")
    func narrowCellsKeepTheirLines() async {
        let items = InsightsPageLogic.periodItems(Self.snapshot())
        let probe = RenderedViewProbe(TranscriberStatStrip(items: items, size: .regular),
                                      width: 800 * TranscriberTheme.zoom.factor, height: 200 * TranscriberTheme.zoom.factor)
        defer { probe.close() }
        await probe.settle()
        let lines = probe.nodes.filter { $0.label?.hasSuffix(" trend") == true }
        #expect(lines.count == 4, "\(probe.strings)")
        #expect(Set(lines.map { $0.frame.midY.rounded() }).count == 1, "\(lines.map(\.frame))")
    }

    @Test("a totals strip too narrow for two labels takes one column")
    func narrowStripTakesOneColumn() {
        let items = InsightsPageLogic.periodItems(Self.snapshot())
        func height(_ width: CGFloat) -> CGFloat {
            NSHostingController(rootView: TranscriberStatStrip(items: items, size: .compact))
                .sizeThatFits(in: NSSize(width: width * TranscriberTheme.zoom.factor, height: 2000)).height
        }
        // Four rows against two.
        #expect(height(240) > height(600) * 1.5, "\(height(240)) against \(height(600))")
    }

    @Test("the story and Daily activity take their lowest allowed heights at the drawing width")
    func storyAndDailyTakeLowestHeights() async throws {
        var frames: [String: CGRect] = [:]
        let snapshot = InsightsBoardFixture.wide
        let view = InsightsView(initialSection: .words, loadSnapshot: { _ in snapshot },
                                loadCuriosity: { _, _ in nil }, onBack: {}, clock: { snapshot.generatedAt },
                                onLayout: { frames[$0] = $1 })
        let probe = RenderedViewProbe(view, width: 1120 * TranscriberTheme.zoom.factor,
                                       height: 1600 * TranscriberTheme.zoom.factor)
        defer { probe.close() }
        await probe.settle()
        let factor = TranscriberTheme.zoom.factor
        let story = try #require(frames["story"], "no story frame in \(frames.keys)")
        let strip = try #require(frames["strip"], "no strip frame in \(frames.keys)")
        let chart = try #require(frames["chart"], "no chart frame in \(frames.keys)")
        // The story plot takes the lower drawn step, so the card stands near its drawn height.
        // The totals card takes the dense strip height. Daily activity takes the height of its
        // parts: the plot, its axis labels and the foot line. The gaps are the drawn 12.
        #expect(story.height <= 212 * factor, "story \(story.height / factor)")
        #expect(abs(strip.height / factor - TranscriberStatStripMetrics.denseCellsHeight) <= 2,
                "strip \(strip.height / factor)")
        #expect(chart.height <= 248 * factor, "daily activity \(chart.height / factor)")
        #expect(abs((strip.minY - story.maxY) / factor - 12) <= 3,
                "gap under the story \((strip.minY - story.maxY) / factor)")
        #expect(abs((chart.minY - strip.maxY) / factor - 12) <= 3,
                "gap over daily activity \((chart.minY - strip.maxY) / factor)")
    }

    @Test("the five drawing names stand whole in the ranking list at the drawing width")
    func rankingNamesStandWholeAtDrawingWidth() async throws {
        let people = [("avery", "Avery Quinn", 370.0), ("jordan", "Jordan Vale", 285.0),
                      ("sam", "Sam Ortega", 210.0), ("rune", "Rune Brandt", 80.0), ("lena", "Lena Mori", 40.0)]
        let source = InsightsRankingSource(meetings: people.enumerated().map { index, person in
            InsightsRankingMeeting(id: Int64(index + 1), title: "Meeting \(index + 1)", date: Self.now,
                                   seconds: person.2 * 60, folderID: nil, folderName: nil,
                                   templateID: nil, templateName: nil,
                                   people: [InsightsRankingPerson(id: person.0, name: person.1)], speech: [])
        })
        let rows = InsightsRanking.rows(source, segment: .people)
        let view = InsightsRankingView(source: source, failed: false, range: .thirtyDays, now: Self.now,
                                       dates: "11.11.2026 – 10.12.2026", narrow: false,
                                       route: .constant(InsightsRankingRoute(segment: .people, selected: "jordan")),
                                       rangePicker: { EmptyView() }, loadNotes: nil, onBack: {}, onRetry: {},
                                       onOpen: { _ in }, onOpenMeeting: { _ in })
        let probe = RenderedViewProbe(view, width: 920 * TranscriberTheme.zoom.factor,
                                       height: 660 * TranscriberTheme.zoom.factor)
        defer { probe.close() }
        await probe.settle()
        let factor = TranscriberTheme.zoom.factor
        let font = TranscriberTheme.nativeFont(size: 12, weight: .semibold)
        // What a row keeps beside the name: place, face, time, the gaps, its side inset and
        // the least meter the shared rows allow. The name comes first, so what is left of the
        // measured row for the name must hold the name whole.
        let besideName = InsightsRankingMetrics.placeWidth + rem(TranscriberAvatarSize.face.side)
            + InsightsRankingMetrics.timeWidth + TranscriberTheme.spacing6 * 4
            + TranscriberTheme.spacing8 * 2 + TranscriberListMetrics.meterMinWidth
        #expect(rows.count == 5, "\(rows.map(\.name))")
        for row in rows {
            let rowFrame = try #require(probe.nodes
                .filter { ($0.label ?? "").contains(row.name) }
                .map(\.frame).max { $0.width < $1.width }, "no row for \(row.name) in \(probe.strings)")
            let nameWidth = (row.name as NSString).size(withAttributes: [.font: font]).width
            #expect(rowFrame.width - besideName >= nameWidth - factor,
                    "\(row.name) row \(rowFrame.width / factor), name \(nameWidth / factor)")
        }
    }

    /// Five people with their drawn times, for the ranking card on the first screen.
    private static func fivePeopleSource() -> InsightsRankingSource {
        let people = [("avery", "Avery Quinn", 370.0), ("jordan", "Jordan Vale", 285.0),
                      ("sam", "Sam Ortega", 210.0), ("rune", "Rune Brandt", 80.0), ("lena", "Lena Mori", 40.0)]
        return InsightsRankingSource(meetings: people.enumerated().map { index, person in
            InsightsRankingMeeting(id: Int64(index + 1), title: "Meeting \(index + 1)", date: Self.now,
                                   seconds: person.2 * 60, folderID: nil, folderName: nil,
                                   templateID: nil, templateName: nil,
                                   people: [InsightsRankingPerson(id: person.0, name: person.1)], speech: [])
        })
    }

    // At the drawing size the Busiest day foot line and the fifth ranking row stand inside the
    // window: the story ends, the figures end and both lower cards close within 660 points.
    @Test("at 1120 by 660 the foot line and the fifth person stand inside the window")
    func firstScreenStandsInsideTheDrawingWindow() async throws {
        var frames: [String: CGRect] = [:]
        let snapshot = InsightsBoardFixture.wide
        let view = InsightsView(initialSection: .words, loadSnapshot: { _ in snapshot },
                                loadCuriosity: { _, _ in nil }, onBack: {},
                                loadRanking: { _ in Self.fivePeopleSource() },
                                clock: { snapshot.generatedAt },
                                onLayout: { frames[$0] = $1 })
        let factor = TranscriberTheme.zoom.factor
        let probe = RenderedViewProbe(view, width: 1120 * factor, height: 660 * factor)
        defer { probe.close() }
        await probe.settle()
        let window = probe.window.frame
        let chart = try #require(frames["chart"], "no chart frame in \(frames.keys)")
        // Screen frames count upwards, so a card inside the window ends at or above its foot.
        #expect(chart.minY >= window.minY - 2, "daily activity ends at \(chart.minY), window at \(window.minY)")
        let busiest = try #require(probe.node(containing: InsightsCopy.Chart.busiestDay), "no foot line in \(probe.strings)").frame
        #expect(busiest.minY >= window.minY - 2 && busiest.maxY <= window.maxY + 2,
                "foot line \(busiest) outside window \(window)")
        let fifth = try #require(probe.node(label: "5, Lena Mori, 40m"), "no fifth row in \(probe.strings)").frame
        #expect(fifth.minY >= window.minY - 2 && fifth.maxY <= window.maxY + 2,
                "fifth row \(fifth) outside window \(window)")
    }

    // Beside the taller streaks card the five ranking rows spread over the card height the row
    // gives them, so no empty room stands under the fifth person.
    @Test("the ranking rows spread over the height of the card beside them")
    func rankingRowsSpreadOverTheirCard() async throws {
        let suite = "InsightsLayoutTests.spread.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = InsightsLayoutStore(defaults: defaults)
        store.save(InsightsCardLayout(hidden: [.dailyActivity, .typingSuggestions, .models]))
        let snapshot = InsightsBoardFixture.wide
        let view = InsightsView(initialSection: .words, loadSnapshot: { _ in snapshot },
                                loadCuriosity: { _, _ in nil }, onBack: {},
                                loadRanking: { _ in Self.fivePeopleSource() },
                                clock: { snapshot.generatedAt },
                                layoutStore: store)
        let factor = TranscriberTheme.zoom.factor
        let probe = RenderedViewProbe(view, width: 1120 * factor, height: 2000 * factor)
        defer { probe.close() }
        await probe.settle()
        let card = try #require(probe.node(label: InsightsCopy.CardEditing.cardLabel(InsightsCard.ranking.title))).frame
        let names = ["Avery Quinn", "Jordan Vale", "Sam Ortega", "Rune Brandt", "Lena Mori"]
        let rows = try names.map { name in
            try #require(probe.nodes.first { ($0.label ?? "").contains(name) && ($0.label ?? "").contains(",") },
                         "no row for \(name) in \(probe.strings)").frame
        }
        let fifth = try #require(rows.last)
        // The fifth row ends within its card padding and the last row gap of the card foot.
        #expect(fifth.minY - card.minY <= (InsightsPageMetrics.cardPadding + TranscriberTheme.spacing20) * 2,
                "fifth row stands \(fifth.minY - card.minY) over the card foot")
        // Five packed rows would span their own heights plus the small gaps alone.
        let packed = CGFloat(names.count) * InsightsRankingMetrics.cardRowHeight
            + CGFloat(names.count - 1) * TranscriberTheme.spacing4
        #expect(rows.first!.maxY - fifth.minY > packed + TranscriberTheme.spacing12,
                "rows span \(rows.first!.maxY - fifth.minY) against packed \(packed)")
    }

    @Test("one column under 900, two from there, three from a content of 1112, fewer at a larger zoom")
    func columnRuleSweepsWidthsAndZooms() {
        #expect(InsightsPageLogic.columnCount(detailWidth: 400) == 1)
        #expect(InsightsPageLogic.columnCount(detailWidth: 899) == 1)
        #expect(InsightsPageLogic.columnCount(detailWidth: 900) == 2)
        #expect(InsightsPageLogic.columnCount(detailWidth: 1159) == 2)
        #expect(InsightsPageLogic.columnCount(detailWidth: 1160) == 3)
        #expect(InsightsPageLogic.columnCount(detailWidth: 1920) == 3)
        #expect(InsightsPageLogic.columnCount(detailWidth: 4400) == 3)
        // The same window holds fewer columns at 150 and 200 percent.
        #expect(InsightsPageLogic.columnCount(detailWidth: 1626, factor: TranscriberZoomStep.percent150.factor) == 2)
        #expect(InsightsPageLogic.columnCount(detailWidth: 1528, factor: TranscriberZoomStep.percent200.factor) == 1)
        #expect(InsightsPageLogic.columnCount(detailWidth: 1350, factor: TranscriberZoomStep.percent150.factor) == 2)
        // At 5120 and a scale of 1.12 the layout of 1920 stands, the column at its widest.
        let widest = InsightsPageLogic.column(detailWidth: 5120, factor: 1.12)
        #expect(abs(widest.content / 1.12 - 1192) <= 2, "content \(widest.content / 1.12)")
        #expect(InsightsPageLogic.columnCount(detailWidth: 5120, factor: 1.12) == 3)
        #expect(InsightsPageLogic.columnCount(detailWidth: 4899, factor: 1.12) == 3)

        let rows = InsightsCardLayout().packedRows(available: Set(InsightsCard.allCases), columns: 3)
        let content = InsightsPageLogic.column(detailWidth: 1920).content
        let gap = InsightsPageMetrics.cardGap
        func width(_ card: InsightsCard) -> CGFloat {
            InsightsPageLogic.cardWidth(card, rows: rows, columns: 3, content: content, gap: gap)
        }
        #expect(abs(width(.periodTotals) - content) <= 1, "period totals \(width(.periodTotals))")
        #expect(abs(width(.dailyActivity) - (content - gap) * 2 / 3) <= 1, "daily activity \(width(.dailyActivity))")
        #expect(abs(width(.ranking) - (content - gap) / 3) <= 1, "ranking \(width(.ranking))")
        // A row that cannot be filled shares its width among its cards.
        #expect(abs(width(.models) - (content - gap) / 2) <= 1, "models \(width(.models))")
        #expect(abs(width(.typingSuggestions) - (content - gap) / 2) <= 1,
                "typing suggestions \(width(.typingSuggestions))")
    }

    /// The frames of the named cards in a hosted page, for the column tests.
    @MainActor
    private func cardFrames(_ probe: RenderedViewProbe<some View>, _ names: [String]) throws -> [String: CGRect] {
        try Dictionary(uniqueKeysWithValues: names.map { name in
            (name, try #require(probe.node(label: InsightsCopy.CardEditing.cardLabel(name)), "no \(name) card").frame)
        })
    }

    @Test("at a page of 1723 Daily activity takes two of three and the next row holds three cards")
    func threeColumnsPackTheStandardRows() async throws {
        let snapshot = Self.snapshot(models: [InsightsUsage(id: "whisper:small", name: "Whisper Small", sessions: 96, words: 8400, backend: "whisper")],
                                     cotypist: InsightsCotypistTotals(wordsAccepted: 4210, suggestionsAccepted: 612, acceptanceRate: 0.38, rateDays: 14))
        let view = InsightsView(initialSection: .words, loadSnapshot: { _ in snapshot },
                                loadCuriosity: { _, _ in nil }, onBack: {}, clock: { Self.now })
        let factor = TranscriberTheme.zoom.factor
        let probe = RenderedViewProbe(view, width: 1723 * factor, height: 2600 * factor)
        defer { probe.close() }
        await settle(probe)
        let names = ["Daily activity", "Who you meet with", "Dictation streaks", "Dictations by app", "Meetings by type"]
        let frames = try cardFrames(probe, names)
        let daily = try #require(frames["Daily activity"])
        let ranking = try #require(frames["Who you meet with"])
        #expect(abs(daily.minY - ranking.minY) <= 2, "daily \(daily) beside ranking \(ranking)")
        #expect(abs(daily.width - 2 * ranking.width) <= 2 * factor, "daily \(daily.width) against ranking \(ranking.width)")
        let streaks = try #require(frames["Dictation streaks"])
        let apps = try #require(frames["Dictations by app"])
        let types = try #require(frames["Meetings by type"])
        #expect(abs(streaks.minY - apps.minY) <= 2 && abs(apps.minY - types.minY) <= 2,
                "streaks \(streaks), apps \(apps), types \(types)")
        #expect(streaks.minX < apps.minX && apps.minX < types.minX, "the row reads in order")
        let window = probe.window.frame
        for frame in frames.values {
            #expect(frame.minX >= window.minX - 2 && frame.maxX <= window.maxX + 2, "card \(frame) outside \(window)")
        }
    }

    @Test("a resize across the column border repacks the cards in place")
    func resizeAcrossColumnsRepacksInPlace() async throws {
        let view = InsightsView(initialSection: .words, loadSnapshot: { _ in Self.snapshot() },
                                loadCuriosity: { _, _ in nil }, onBack: {}, clock: { Self.now })
        let factor = TranscriberTheme.zoom.factor
        let probe = RenderedViewProbe(view, width: 914 * factor, height: 2600 * factor)
        defer { probe.close() }
        await settle(probe)
        let names = ["Daily activity", "Who you meet with", "Dictation streaks"]
        var frames = try cardFrames(probe, names)
        var daily = try #require(frames["Daily activity"])
        var ranking = try #require(frames["Who you meet with"])
        #expect(abs(daily.width - ranking.width) <= 2 * factor, "two columns: \(daily.width) against \(ranking.width)")

        let size = NSSize(width: 1723 * factor, height: 2600 * factor)
        probe.window.setContentSize(size)
        probe.window.contentView?.frame = NSRect(origin: .zero, size: size)
        await settle(probe)
        frames = try cardFrames(probe, names)
        daily = try #require(frames["Daily activity"])
        ranking = try #require(frames["Who you meet with"])
        let streaks = try #require(frames["Dictation streaks"])
        #expect(abs(daily.minY - ranking.minY) <= 2, "daily \(daily) beside ranking \(ranking) after the resize")
        #expect(abs(daily.width - 2 * ranking.width) <= 2 * factor,
                "three columns after the resize: \(daily.width) against \(ranking.width)")
        #expect(streaks.minY < daily.minY, "streaks \(streaks) after daily activity \(daily)")
    }
}
