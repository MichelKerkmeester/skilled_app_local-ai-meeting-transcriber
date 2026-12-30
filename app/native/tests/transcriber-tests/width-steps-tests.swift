// ───────────────────────────────────────────────────────────────
// MODULE: Width Steps Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import Observation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

// A width step inside one presentation must lay out the visible content again without rebuilding
// the rows and day columns whose content, columns and selection stay the same. The fixture mirrors
// the hidden walk: 320 meetings in 40 folders plus a full coming week at 150 percent, with the
// list open in a window far outside every screen that is never ordered in.

@Suite("WidthSteps", .serialized)
struct QuietWidthStepsTests {
    @Test("twenty one-point steps each way rebuild no unchanged row or day content")
    @MainActor
    func stableRange() async throws {
        let fixture = try WidthStepsFixture()
        defer { fixture.close() }
        try fixture.prepare()
        fixture.hostDashboard(width: 2_160)
        fixture.draw()
        try await fixture.settle(1_500)
        fixture.showMeetingsHome()
        fixture.draw()
        try await fixture.settle(900)
        fixture.draw()

        let before = fixture.counters()
        try #require(before["folderTreeRowBodyRuns", default: 0] > 0,
                     "the row content body is not instrumented")
        try #require(before["meetingsWeekDayColumnBodyRuns", default: 0] > 0,
                     "the day content body is not instrumented")

        // A stored sidebar drag at 150 percent: drawn one point is 1 / 1.5 stored points.
        let factor = TranscriberTheme.zoom.factor
        let startStored: CGFloat = 200
        fixture.sidebarStore.setWidth(startStored, panel: TranscriberPanelWidthID.sidebar)
        fixture.draw()
        try await fixture.settle(80)
        let beforeDrag = fixture.counters()
        for step in 1...20 {
            fixture.sidebarStore.setWidth(startStored + CGFloat(step) / factor,
                                          panel: TranscriberPanelWidthID.sidebar)
            fixture.draw()
            try await fixture.settle(16)
        }
        for step in stride(from: 19, through: 0, by: -1) {
            fixture.sidebarStore.setWidth(startStored + CGFloat(step) / factor,
                                          panel: TranscriberPanelWidthID.sidebar)
            fixture.draw()
            try await fixture.settle(16)
        }
        fixture.draw()
        try await fixture.settle(80)
        let afterDrag = fixture.counters()
        expectNoBodyOrPreparationDelta(beforeDrag, afterDrag, "a sidebar width step")

        // A window resize by one point each way around a stable width.
        fixture.sidebarStore.setWidth(startStored, panel: TranscriberPanelWidthID.sidebar)
        fixture.setWidth(2_100)
        fixture.draw()
        try await fixture.settle(120)
        let beforeResize = fixture.counters()
        for step in 1...20 {
            fixture.setWidth(2_100 - CGFloat(step))
            fixture.draw()
            try await fixture.settle(16)
        }
        for step in stride(from: 19, through: 0, by: -1) {
            fixture.setWidth(2_100 - CGFloat(step))
            fixture.draw()
            try await fixture.settle(16)
        }
        fixture.draw()
        try await fixture.settle(80)
        let afterResize = fixture.counters()
        expectNoBodyOrPreparationDelta(beforeResize, afterResize, "a window width step")

        // The drawing followed both paths: a fresh host of the final size draws the same window.
        try await fixture.expectWindowMatchesFreshHost()
    }

    @Test("one point either side of every column, card, day label, header, footer and fluid zoom transition")
    @MainActor
    func crossings() async throws {
        let fixture = try WidthStepsFixture()
        defer { fixture.close() }
        try fixture.prepare()
        let storedSidebar = fixture.sidebarStore.storedWidth(panel: TranscriberPanelWidthID.sidebar)
        let inlineWidth = DashboardWindowLayout.inlineWidth(for: .inline, storedWidth: storedSidebar)
        let hairline = TranscriberTheme.hairline
        let widths = FoldersPageColumns.widths()
        let gap = rem(TranscriberInlineTableMetrics.columnGap)
        let horizontalInset = rem(TranscriberInlineTableMetrics.horizontalInset)
        let plate = rem(TranscriberPageGrid.listPlateInset)
        let nameLeast = rem(FoldersPageMetrics.nameLeast)
        let trailingInset = rem(TranscriberFolderTreeRowMetrics.trailingInset)
        let insets = 2 * (plate + horizontalInset)

        fixture.hostDashboard(width: 2_160)
        fixture.draw()
        try await fixture.settle(1_500)
        fixture.showMeetingsHome()
        fixture.draw()
        try await fixture.settle(900)
        fixture.draw()

        func plan(windowWidth: CGFloat) -> FoldersPagePlan {
            let page = windowWidth - inlineWidth - hairline
            return FoldersPagePlan.plan(
                page: page, preview: 0, widths: widths, nameLeast: nameLeast,
                gap: gap, insets: insets)
        }

        // Every column fold transition, one point either side, in both directions.
        var transitions: [(low: CGFloat, high: CGFloat)] = []
        var lastColumns = plan(windowWidth: 520).columns
        for width in 521...2160 {
            let columns = plan(windowWidth: CGFloat(width)).columns
            if columns != lastColumns {
                transitions.append((CGFloat(width - 1), CGFloat(width)))
                lastColumns = columns
            }
        }
        try #require(transitions.count >= 2, "no column fold transition found: \(transitions)")

        for transition in transitions {
            for width in [transition.low, transition.high] {
                fixture.setWidth(width)
                fixture.draw()
                try await fixture.settle(120)
                let page = width - inlineWidth - hairline
                let table = page - 2 * plate
                let columns = plan(windowWidth: width).columns
                let trailing = columns.filter { $0 != .name }
                let others = trailing.reduce(0) { $0 + (widths[$1] ?? 0) }
                let gaps = CGFloat(columns.count - 1) * gap
                let expectedName = max(table - others - gaps - horizontalInset - trailingInset, 0)
                let layout = TranscriberFolderTreeRowLayout(
                    gap: gap, horizontalInset: horizontalInset, trailingInset: trailingInset,
                    trailing: trailing.map { .init(width: widths[$0] ?? 0, alignment: .trailing) },
                    intrinsicNameWidth: widths[.name] ?? 0)
                let produced = layout.columnWidths(totalWidth: table)
                #expect(abs(produced[0] - expectedName) < 0.001,
                        "the Name width left the header column edge at window \(width): \(produced[0]) and \(expectedName)")
                #expect(Array(produced.dropFirst()) == trailing.map { widths[$0] ?? 0 },
                        "a trailing column left its fixed width at window \(width)")
            }
            fixture.setWidth(transition.high)
            fixture.draw()
            try await fixture.settle(120)
            fixture.setWidth(transition.low)
            fixture.draw()
            try await fixture.settle(120)
            fixture.setWidth(transition.high)
            fixture.draw()
            try await fixture.settle(120)
            try await fixture.expectWindowMatchesFreshHost()
            fixture.setWidth(transition.low)
            fixture.draw()
            try await fixture.settle(120)
            try await fixture.expectWindowMatchesFreshHost()
        }

        // Direct hosts of the week strip around its own choice thresholds.
        let calendar = Calendar.current
        let weekStart = MeetingsWeekLogic.weekStart(of: Date(), calendar: calendar)
        let cardStart = calendar.date(byAdding: .hour, value: 10, to: weekStart) ?? weekStart
        let card = TodayCard(id: .meeting(90_001), kind: .recorded(.completed),
                             title: "Invented planning review with the whole team",
                             start: cardStart, end: cardStart.addingTimeInterval(1_800))
        let prepared = MeetingsWeekLogic.prepareWeek(
            events: [card], weekStart: weekStart, calendar: calendar, locale: Locale.current)
        let now = cardStart
        let today = calendar.startOfDay(for: cardStart)

        func probeView(_ model: TimelineWidthModel, joins: Bool = true,
                       hidesEmptyDays: Bool = false) -> TimelineProbeView {
            TimelineProbeView(model: model, prepared: prepared, now: now, today: today,
                              joins: joins, hidesEmptyDays: hidesEmptyDays)
        }
        func probeHost(_ drawnWidth: CGFloat, joins: Bool = true,
                       hidesEmptyDays: Bool = false) -> WidthHost {
            let model = TimelineWidthModel(drawnWidth)
            return WidthHost(AnyView(probeView(model, joins: joins, hidesEmptyDays: hidesEmptyDays)),
                             width: drawnWidth, height: 360)
        }

        let factor = TranscriberTheme.zoom.factor
        let spacing4 = TranscriberTheme.spacing4

        // Day label threshold.
        let day = prepared.days[0]
        let labelMinimum = day.weekdayWidth + 20 + spacing4
        var labelBoundary: CGFloat?
        for page in 400...2_400 {
            let low = MeetingsWeekLogic.columnWidth(pageWidth: CGFloat(page))
            let high = MeetingsWeekLogic.columnWidth(pageWidth: CGFloat(page + 1))
            if (labelMinimum <= low) != (labelMinimum <= high) {
                labelBoundary = CGFloat(page)
                break
            }
        }
        if let labelBoundary {
            try await expectTimelineCrossing(
                lowWidth: rem(labelBoundary), highWidth: rem(labelBoundary + 1),
                prepared: prepared, now: now, today: today,
                contentBody: "meetingsWeekDayColumnBodyRuns",
                expectContentRebuild: true, place: "the day label")
        }

        // Card fitting thresholds inside one day presentation.
        var cardBoundary: CGFloat?
        func rowLayout(_ page: CGFloat) -> TranscriberEventCardLineLayout.RowLayout {
            TranscriberEventCardLineLayout.rowLayout(
                title: card.title, startText: CalendarPageModel.clockLabel(card.start),
                actionLabel: "Join", showsGlyph: false,
                availableWidth: MeetingsWeekLogic.columnWidth(pageWidth: page),
                titleSize: TranscriberStep.text13, titleWeight: .semibold)
        }
        for page in 400...3_200 {
            let low = rowLayout(CGFloat(page))
            let high = rowLayout(CGFloat(page + 1))
            let labelLow = labelMinimum <= MeetingsWeekLogic.columnWidth(pageWidth: CGFloat(page))
            let labelHigh = labelMinimum <= MeetingsWeekLogic.columnWidth(pageWidth: CGFloat(page + 1))
            if low != high && labelLow == labelHigh {
                cardBoundary = CGFloat(page)
                break
            }
        }
        if let cardBoundary {
            try await expectTimelineCrossing(
                lowWidth: rem(cardBoundary), highWidth: rem(cardBoundary + 1),
                prepared: prepared, now: now, today: today,
                contentBody: "meetingsWeekDayColumnBodyRuns",
                expectContentRebuild: false, place: "the card fitting")
        }

        // Single-day card form: hides empty days on a week with cards only on the first day.
        let oneDayHost = probeHost(1_200, hidesEmptyDays: true)
        defer { oneDayHost.close() }
        oneDayHost.draw()
        try await oneDayHost.settle(80)
        let singleFresh = probeHost(1_200, hidesEmptyDays: true)
        defer { singleFresh.close() }
        try await oneDayHost.expectMatches(singleFresh, "the single-day card form")

        // Header alternatives: the words and the short range switch at one drawn point.
        func headerProbeRaw(_ width: CGFloat) -> WidthHost {
            let model = TimelineWidthModel(width)
            return WidthHost(AnyView(probeView(model)), width: width, height: 220)
        }
        func calendarWidth(_ width: CGFloat) async throws -> CGFloat {
            let probe = headerProbeRaw(width)
            defer { probe.close() }
            probe.draw()
            try await probe.settle(40)
            let node = try #require(probe.node(label: "Calendar"), "no Calendar button at \(width)")
            return node.frame.width
        }
        func chooserWidth(_ drawnWidth: CGFloat) async throws -> CGFloat {
            let probe = headerProbeRaw(drawnWidth)
            defer { probe.close() }
            probe.draw()
            try await probe.settle(40)
            let node = try #require(probe.nodes().first { ($0.label ?? "").contains("Choose a week") },
                                    "no week chooser at \(drawnWidth)")
            return node.frame.width
        }
        let wideCalendar = try await calendarWidth(1_500)
        let narrowCalendar = try await calendarWidth(500)
        var low = 500
        var high = 1_500
        while high - low > 1 {
            let mid = (low + high) / 2
            let width = try await calendarWidth(CGFloat(mid))
            if abs(width - wideCalendar) < abs(width - narrowCalendar) { low = mid } else { high = mid }
        }
        try await expectTimelineCrossing(
            lowWidth: CGFloat(low), highWidth: CGFloat(high),
            prepared: prepared, now: now, today: today,
            contentBody: "meetingsWeekDayColumnBodyRuns",
            expectContentRebuild: false, place: "the header words")

        let fullChooser = try await chooserWidth(CGFloat(high))
        let shortChooser = try await chooserWidth(260)
        if abs(fullChooser - shortChooser) > 1 {
            var lowChooser = 260
            var highChooser = low
            while highChooser - lowChooser > 1 {
                let mid = (lowChooser + highChooser) / 2
                let width = try await chooserWidth(CGFloat(mid))
                if abs(width - fullChooser) < abs(width - shortChooser) {
                    highChooser = mid
                } else {
                    lowChooser = mid
                }
            }
            try await expectTimelineCrossing(
                lowWidth: CGFloat(lowChooser), highWidth: CGFloat(highChooser),
                prepared: prepared, now: now, today: today,
                contentBody: "meetingsWeekDayColumnBodyRuns",
                expectContentRebuild: false, place: "the header range")
        }

        // Footer height threshold.
        let pinnedHeight = rem(360)
        #expect(!SidebarFooterHeightLayout.pinsFooter(height: pinnedHeight - 1, minimum: pinnedHeight))
        #expect(SidebarFooterHeightLayout.pinsFooter(height: pinnedHeight + 1, minimum: pinnedHeight))
        let footerModel = SidebarSizeModel(width: rem(196), height: pinnedHeight + 1)
        func footerProbe(_ model: SidebarSizeModel) -> WidthHost {
            WidthHost(AnyView(SidebarSizeProbe(model: model, appState: fixture.state,
                                               controller: fixture.controller,
                                               presentation: fixture.presentation)),
                      width: 360, height: 700)
        }
        let footerHost = footerProbe(footerModel)
        defer { footerHost.close() }
        footerHost.draw()
        try await footerHost.settle(100)
        func settingsRelativeY(_ host: WidthHost) throws -> CGFloat {
            let node = try #require(host.nodes().first { $0.label == "Settings" }, "no Settings row")
            return node.frame.minY - host.window.contentRect(forFrameRect: host.window.frame).origin.y
        }
        #expect(try settingsRelativeY(footerHost) >= 0, "the pinned footer did not show Settings")
        let footerFreshPinned = footerProbe(SidebarSizeModel(width: rem(196), height: pinnedHeight + 1))
        defer { footerFreshPinned.close() }
        try await footerHost.expectMatches(footerFreshPinned, "the pinned footer")
        footerModel.height = pinnedHeight - 1
        footerHost.draw()
        try await footerHost.settle(100)
        #expect(try settingsRelativeY(footerHost) < 0,
                "the scrolled footer did not move Settings below the column at once")
        let footerFreshScrolling = footerProbe(SidebarSizeModel(width: rem(196), height: pinnedHeight - 1))
        defer { footerFreshScrolling.close() }
        try await footerHost.expectMatches(footerFreshScrolling, "the scrolling footer")
        footerModel.height = pinnedHeight + 1
        footerHost.draw()
        try await footerHost.settle(100)
        #expect(try settingsRelativeY(footerHost) >= 0,
                "the pinned footer did not return Settings to the foot at once")
        let wideSettingsWidth = footerHost.nodes().first { $0.label == "Settings" }?.frame.width ?? 0
        footerModel.width = rem(188)
        footerHost.draw()
        try await footerHost.settle(100)
        let narrowSettingsWidth = footerHost.nodes().first { $0.label == "Settings" }?.frame.width ?? 0
        #expect(try settingsRelativeY(footerHost) >= 0,
                "a width step while pinned moved Settings off its foot")
        #expect(abs((wideSettingsWidth - narrowSettingsWidth) - (rem(196) - rem(188))) < 1,
                "a width step while pinned did not narrow the sidebar content: \(wideSettingsWidth) and \(narrowSettingsWidth)")

        // Fluid zoom thresholds: the pure curve in both directions, then a live scale change.
        var zoomBoundary: CGFloat?
        for width in 1_001...2_400 {
            if TranscriberFluidScale.scale(width: CGFloat(width))
                != TranscriberFluidScale.scale(width: CGFloat(width - 1)) {
                zoomBoundary = CGFloat(width)
                break
            }
        }
        if let zoomBoundary {
            let below = TranscriberFluidScale.scale(width: zoomBoundary - 1)
            let above = TranscriberFluidScale.scale(width: zoomBoundary)
            #expect(below < above)
            #expect(TranscriberFluidScale.scale(width: zoomBoundary + 7, current: below) == below)
            #expect(TranscriberFluidScale.scale(width: zoomBoundary + 8, current: below) == above)
            #expect(TranscriberFluidScale.scale(width: zoomBoundary - 8, current: above) == above)
            #expect(TranscriberFluidScale.scale(width: zoomBoundary - 9, current: above) == below)
        }
        let beforeZoom = fixture.counters()
        TranscriberTheme.zoom.setScale(0.98)
        fixture.draw()
        try await fixture.settle(120)
        let afterZoomDown = fixture.counters()
        try await fixture.expectWindowMatchesFreshHost()
        #expect((afterZoomDown["folderTreeRowBodyRuns"] ?? 0) > (beforeZoom["folderTreeRowBodyRuns"] ?? 0),
                "a fluid zoom step left the row content stale")
        #expect((afterZoomDown["meetingsWeekDayColumnBodyRuns"] ?? 0)
            > (beforeZoom["meetingsWeekDayColumnBodyRuns"] ?? 0),
                "a fluid zoom step left the day content stale")
        TranscriberTheme.zoom.setScale(1)
        fixture.draw()
        try await fixture.settle(120)
        let afterZoomUp = fixture.counters()
        try await fixture.expectWindowMatchesFreshHost()
        #expect((afterZoomUp["folderTreeRowBodyRuns"] ?? 0) > (afterZoomDown["folderTreeRowBodyRuns"] ?? 0),
                "the upward fluid zoom step left the row content stale")
        #expect((afterZoomUp["meetingsWeekDayColumnBodyRuns"] ?? 0)
            > (afterZoomDown["meetingsWeekDayColumnBodyRuns"] ?? 0),
                "the upward fluid zoom step left the day content stale")
    }

    @MainActor
    private func expectTimelineCrossing(
        lowWidth: CGFloat, highWidth: CGFloat,
        prepared: MeetingsWeekPrepared, now: Date, today: Date,
        contentBody: String, expectContentRebuild: Bool, place: String
    ) async throws {
        let model = TimelineWidthModel(lowWidth)
        func view(_ model: TimelineWidthModel) -> AnyView {
            AnyView(TimelineProbeView(model: model, prepared: prepared, now: now, today: today,
                                      joins: true, hidesEmptyDays: false))
        }
        let host = WidthHost(view(model), width: lowWidth, height: 360)
        defer { host.close() }
        host.draw()
        try await host.settle(80)
        let counter = PerformanceCounters.Name(rawValue: contentBody)
        let before = PerformanceCounters.value(counter)
        model.drawnWidth = highWidth
        host.setSize(width: highWidth, height: 360)
        host.draw()
        try await host.settle(80)
        let afterUp = PerformanceCounters.value(counter)
        if expectContentRebuild {
            #expect(afterUp > before, "\(place) crossing up did not rebuild the day content")
        } else {
            #expect(afterUp == before, "\(place) crossing up rebuilt unchanged day content")
        }
        let freshHigh = WidthHost(view(TimelineWidthModel(highWidth)), width: highWidth, height: 360)
        defer { freshHigh.close() }
        try await host.expectMatches(freshHigh, "\(place) crossing up")

        let beforeDown = PerformanceCounters.value(counter)
        model.drawnWidth = lowWidth
        host.setSize(width: lowWidth, height: 360)
        host.draw()
        try await host.settle(80)
        let afterDown = PerformanceCounters.value(counter)
        if expectContentRebuild {
            #expect(afterDown > beforeDown, "\(place) crossing down did not rebuild the day content")
        } else {
            #expect(afterDown == beforeDown, "\(place) crossing down rebuilt unchanged day content")
        }
        let freshLow = WidthHost(view(TimelineWidthModel(lowWidth)), width: lowWidth, height: 360)
        defer { freshLow.close() }
        try await host.expectMatches(freshLow, "\(place) crossing down")
    }

    private func expectNoBodyOrPreparationDelta(
        _ before: [String: Int], _ after: [String: Int], _ place: String,
        sourceLocation: SourceLocation = #_sourceLocation
    ) {
        for name in WidthStepsFixture.contentBodyNames {
            let delta = after[name, default: 0] - before[name, default: 0]
            #expect(delta == 0, "\(place) rebuilt the content body \(name) \(delta) times",
                    sourceLocation: sourceLocation)
        }
        for name in WidthStepsFixture.preparationNames {
            let delta = after[name, default: 0] - before[name, default: 0]
            #expect(delta == 0, "\(place) prepared \(name) again \(delta) times",
                    sourceLocation: sourceLocation)
        }
    }
}

// MARK: - Counter names

private extension WidthStepsFixture {
    static let contentBodyNames = [
        "folderTreeRowBodyRuns", "meetingsWeekDayColumnBodyRuns",
    ]
    static let preparationNames = [
        "foldersContentBuild", "foldersColumnWidthsMeasured", "foldersFilterRuns",
        "foldersSummariesBuilds", "foldersTreeRowsBuilds", "foldersWeekEventsBuilds",
        "foldersWeekDaysBuilds", "foldersMeetingRowRuns", "foldersPlaceRowRuns",
        "folderStatsKeyBuild",
    ]
}

// MARK: - The fixture

@MainActor
private final class WidthStepsFixture {
    let home: URL
    private(set) var controller: TranscriberController!
    private var store: DictationStore!
    private(set) var window: NSWindow!
    private(set) var host: NSHostingView<AnyView>!
    let presentation = makeSidebarPresentation()
    private var previousDefaults: [String: Any]?
    private var previousZoomValue: Any?
    private var previousZoomStep: TranscriberZoomStep = .actualSize
    private var previousZoomScale: CGFloat = 1
    private var previousEnhanced: Any?
    private let enhancedAttribute = NSAccessibility.Attribute(rawValue: "AXEnhancedUserInterface")
    var sidebarStore: TranscriberPanelWidthStore { .live }
    var state: AppState { controller.appState }
    private let windowHeight: CGFloat = 1_269
    private(set) var fixedNow = Date()
    private var originalSidebarWidth: CGFloat?

    init() throws {
        home = FileManager.default.temporaryDirectory
            .appendingPathComponent("width-steps-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(
            at: home.appendingPathComponent("Library/Preferences"), withIntermediateDirectories: true)
        let defaults = UserDefaults.standard
        previousDefaults = defaults.volatileDomain(forName: UserDefaults.argumentDomain)
        var values = previousDefaults ?? [:]
        values[TranscriberZoom.preferenceKey] = TranscriberZoomStep.percent150.rawValue
        values[MeetingsFolderBrowserMemory.storageKey] =
            #"{"defaults":{"iconSize":"medium","sort":{"key":"lastMeeting","ascending":false}},"folders":{"all":{"pickedView":"list","sort":{"key":"lastMeeting","ascending":false},"iconSize":"medium"}}}"#
        values[MeetingsFolderBrowserMemory.storageKey + ".responsive"] = true
        values[ChatPageLayoutPlan.startHistoryOpenKey] = true
        defaults.setVolatileDomain(values, forName: UserDefaults.argumentDomain)
        previousZoomValue = defaults.object(forKey: TranscriberZoom.preferenceKey)
        previousZoomStep = TranscriberTheme.zoom.step
        previousZoomScale = TranscriberTheme.zoom.scale
        TranscriberTheme.zoom.set(.percent150)
        _ = NSApplication.shared
        previousEnhanced = NSApp.accessibilityAttributeValue(enhancedAttribute)
        NSApp.accessibilitySetValue(true, forAttribute: enhancedAttribute)
    }

    func prepare() throws {
        let support = home.appendingPathComponent("library", isDirectory: true)
        try FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        let store = DictationStore(databaseURL: support.appendingPathComponent("transcriber.db"))
        try store.migrateIfNeeded()
        self.store = store
        fixedNow = Date()
        var folders: [Int64] = []
        var subfolders: [Int64] = []
        for index in 0..<8 {
            folders.append(try store.createFolder(name: "Invented folder \(index + 1)"))
        }
        for index in 0..<32 {
            subfolders.append(try store.createFolder(
                name: "Invented subfolder \(index + 1)", parentID: folders[index % folders.count]))
        }
        let places = folders + subfolders
        let start = Date(timeIntervalSince1970: 1_750_000_000)
        let people = ["Ada Example", "Bram Sample", "Cleo Invented", "Dani Placeholder", "Eli Fixture"]
        for index in 0..<320 {
            let characters = index == 0 ? 140_000 : 1_000 + index * 40
            let when = start.addingTimeInterval(-Double(index) * 5_400)
            let folderID: Int64? = index % 5 == 0 ? nil : places[index % places.count]
            let id = try store.insertMeeting(
                title: "Invented meeting \(index)", calendarEventID: nil,
                startTime: when, endTime: when.addingTimeInterval(1_800),
                rawTranscript: Self.transcript(characters: characters),
                formattedNotes: index == 319 ? ""
                    : "## Summary\n\nInvented notes \(index).\n\n- [ ] An invented task\n- A second line",
                micAudioPath: nil, systemAudioPath: nil, savedRecordingPath: nil, folderID: folderID)
            if index < 50 && index % 2 == 0 {
                try store.attachMeetingParticipant(
                    meetingID: id,
                    participant: MeetingParticipantDraft(
                        participantIdentifier: "manual:\(index % people.count)",
                        displayName: people[index % people.count]))
            }
        }
        try Self.insertFullWeek(into: store, folders: folders, now: fixedNow)
        MainThreadReads.shared.keep(store.resolvedDatabaseURL)
        let configStore = makeTestConfigStore(supportDirectory: support)
        var config = AppConfig()
        config.hasCompletedOnboarding = true
        config.meetingHookEnabled = false
        config.autoExportMarkdownEnabled = false
        config.iCloudSyncEnabled = false
        configStore.save(config)
        controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: support, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: configStore, downloadedBackendOptions: { [] })
        controller.calendarReader = CalendarReader(availableCalendars: { [] }, upcomingEvents: { _, _, _, _ in [] })
        controller.calendarAccountStore = CalendarAccountStore(defaults: nil, initialAccounts: [])
        controller.calendarWriteConsentStore = CalendarWriteConsentStore(defaults: nil)
        controller.syncAppState()
    }

    private static func insertFullWeek(into store: DictationStore, folders: [Int64], now: Date) throws {
        let calendar = Calendar.current
        let weekStart = MeetingsWeekLogic.weekStart(of: now, calendar: calendar)
        for day in 0..<7 {
            let dayStart = calendar.date(byAdding: .day, value: day, to: weekStart) ?? weekStart
            let count = day == 2 ? 4 : 2
            for slot in 0..<count {
                let start = calendar.date(byAdding: .hour, value: 9 + slot * 2, to: dayStart) ?? dayStart
                _ = try store.insertMeeting(
                    title: "Invented week meeting \(day + 1)-\(slot + 1)", calendarEventID: nil,
                    startTime: start, endTime: start.addingTimeInterval(1_200),
                    rawTranscript: "You: an invented sentence about the agenda.\n",
                    formattedNotes: "## Summary\n\nInvented week notes \(day + 1).\n",
                    micAudioPath: nil, systemAudioPath: nil, savedRecordingPath: nil,
                    folderID: folders[(day + slot) % folders.count])
            }
        }
    }

    var hasFullWeekMeetingCount: Int { 16 }

    func hostDashboard(width: CGFloat) {
        let dashboard = DashboardRootView(
            appState: state, controller: controller, sidebarPresentation: presentation)
            .environment(\.meetingsTodayNow, fixedNow)
        host = NSHostingView(rootView: AnyView(dashboard))
        let size = NSSize(width: width, height: windowHeight)
        window = PinnedScaleWindow(
            contentRect: NSRect(x: -20_000, y: -20_000, width: size.width, height: size.height),
            styleMask: [.titled, .resizable, .fullSizeContentView], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.appearance = NSAppearance(named: .darkAqua)
        window.contentView = host
        host.frame = NSRect(origin: .zero, size: size)
        originalSidebarWidth = sidebarStore.storedWidth(panel: TranscriberPanelWidthID.sidebar)
    }

    func showMeetingsHome() {
        controller.showMeetingsHome()
    }

    func setWidth(_ width: CGFloat) {
        let size = NSSize(width: width, height: windowHeight)
        window.setFrame(
            NSRect(x: -20_000, y: -20_000, width: width, height: size.height), display: false)
        host.frame = NSRect(origin: .zero, size: window.contentRect(forFrameRect: window.frame).size)
    }

    func draw() {
        host.layoutSubtreeIfNeeded()
        window.displayIfNeeded()
        CATransaction.flush()
    }

    func settle(_ milliseconds: Int) async throws {
        try await Task.sleep(for: .milliseconds(milliseconds))
    }

    func counters() -> [String: Int] {
        var result: [String: Int] = [:]
        for name in Self.contentBodyNames + Self.preparationNames + ["foldersPageBodyRuns", "foldersContextRuns"] {
            result[name] = PerformanceCounters.value(PerformanceCounters.Name(rawValue: name))
        }
        return result
    }

    func windowSnapshot(host: NSView, window: NSWindow) -> (nodes: [(String?, String?, CGRect)], bitmap: NSBitmapImageRep)? {
        NSApp.accessibilitySetValue(true, forAttribute: enhancedAttribute)
        let origin = window.contentRect(forFrameRect: window.frame).origin
        var nodes: [(String?, String?, CGRect)] = []
        for element in RenderedAccessibilityNode.all(host) {
            let screen = element.frame
            guard screen.width > 0, screen.height > 0,
                  screen.minX.isFinite, screen.maxX.isFinite,
                  screen.minY.isFinite, screen.maxY.isFinite else { continue }
            let label = (element.label?.isEmpty ?? true) ? nil : element.label
            let identifier = (element.identifier?.isEmpty ?? true) ? nil : element.identifier
            guard label != nil || identifier != nil else { continue }
            let frame = CGRect(x: screen.minX - origin.x, y: screen.minY - origin.y,
                               width: screen.width, height: screen.height)
            guard frame.minX >= -1, frame.maxX <= host.bounds.width + 1,
                  frame.minY >= -1, frame.maxY <= host.bounds.height + 1 else { continue }
            nodes.append((label, identifier, frame))
        }
        nodes.sort { a, b in
            if a.2.minY != b.2.minY { return a.2.minY < b.2.minY }
            if a.2.minX != b.2.minX { return a.2.minX < b.2.minX }
            if (a.1 ?? "") != (b.1 ?? "") { return (a.1 ?? "") < (b.1 ?? "") }
            return (a.0 ?? "") < (b.0 ?? "")
        }
        let rect = NSRect(origin: .zero, size: host.bounds.size)
        guard let bitmap = host.bitmapImageRepForCachingDisplay(in: rect) else { return nil }
        host.cacheDisplay(in: rect, to: bitmap)
        return (nodes, bitmap)
    }

    func nodesEqual(_ a: [(String?, String?, CGRect)], _ b: [(String?, String?, CGRect)]) -> Bool {
        guard a.count == b.count else { return false }
        for (left, right) in zip(a, b) {
            guard left.0 == right.0, left.1 == right.1 else { return false }
            let lf = left.2, rf = right.2
            guard abs(lf.minX - rf.minX) <= 0.5, abs(lf.minY - rf.minY) <= 0.5,
                  abs(lf.width - rf.width) <= 0.5, abs(lf.height - rf.height) <= 0.5 else { return false }
        }
        return true
    }

    func bitmapsEqual(_ a: NSBitmapImageRep, _ b: NSBitmapImageRep) -> Bool {
        guard a.pixelsWide == b.pixelsWide, a.pixelsHigh == b.pixelsHigh,
              a.samplesPerPixel == b.samplesPerPixel, a.bitsPerPixel == b.bitsPerPixel,
              let aData = a.bitmapData, let bData = b.bitmapData else { return false }
        let bytesPerPixel = max(1, a.bitsPerPixel / 8)
        var mismatched = 0
        for y in 0..<a.pixelsHigh {
            let aRow = aData.advanced(by: y * a.bytesPerRow)
            let bRow = bData.advanced(by: y * b.bytesPerRow)
            for x in 0..<a.pixelsWide {
                let aPixel = aRow.advanced(by: x * bytesPerPixel)
                let bPixel = bRow.advanced(by: x * bytesPerPixel)
                var differs = false
                for byte in 0..<bytesPerPixel where abs(Int(aPixel[byte]) - Int(bPixel[byte])) > 4 {
                    differs = true
                    break
                }
                if differs {
                    mismatched += 1
                    if mismatched > 100 { return false }
                }
            }
        }
        return true
    }

    func expectWindowMatchesFreshHost() async throws {
        let freshPresentation = makeSidebarPresentation()
        let freshRoot = DashboardRootView(
            appState: state, controller: controller, sidebarPresentation: freshPresentation)
            .environment(\.meetingsTodayNow, fixedNow)
        let freshHost = NSHostingView(rootView: AnyView(freshRoot))
        let size = window.contentRect(forFrameRect: window.frame).size
        let freshWindow = PinnedScaleWindow(
            contentRect: NSRect(x: -20_000, y: -20_000, width: size.width, height: size.height),
            styleMask: [.titled, .resizable, .fullSizeContentView], backing: .buffered, defer: false)
        freshWindow.isReleasedWhenClosed = false
        freshWindow.appearance = NSAppearance(named: .darkAqua)
        freshWindow.contentView = freshHost
        freshHost.frame = NSRect(origin: .zero, size: size)
        defer {
            freshWindow.contentView = nil
            freshWindow.close()
        }
        let deadline = ContinuousClock.now + .seconds(3)
        var sameNodes = false
        var sameBitmap = false
        var difference = "no snapshot"
        while true {
            window.makeFirstResponder(nil)
            freshWindow.makeFirstResponder(nil)
            draw()
            freshHost.layoutSubtreeIfNeeded()
            freshWindow.displayIfNeeded()
            CATransaction.flush()
            if let mine = windowSnapshot(host: host, window: window),
               let theirs = windowSnapshot(host: freshHost, window: freshWindow) {
                sameNodes = nodesEqual(mine.nodes, theirs.nodes)
                sameBitmap = bitmapsEqual(mine.bitmap, theirs.bitmap)
                if !sameNodes {
                    let pairs = Array(zip(mine.nodes, theirs.nodes))
                    let index = pairs.firstIndex { left, right in
                        left.0 != right.0 || left.1 != right.1
                            || abs(left.2.minX - right.2.minX) > 0.5
                            || abs(left.2.minY - right.2.minY) > 0.5
                            || abs(left.2.width - right.2.width) > 0.5
                            || abs(left.2.height - right.2.height) > 0.5
                    }
                    let pair = index.map { "\($0): \(pairs[$0].0) and \(pairs[$0].1)" }
                        ?? "count \(mine.nodes.count) and \(theirs.nodes.count)"
                    difference = "nodes \(mine.nodes.count) and \(theirs.nodes.count), first \(pair)"
                }
            }
            if sameNodes && sameBitmap { return }
            if ContinuousClock.now >= deadline { break }
            try await Task.sleep(for: .milliseconds(50))
        }
        #expect(sameNodes, "the hosted window did not draw the accessibility nodes a fresh host draws: \(difference)")
        #expect(sameBitmap, "the hosted window did not draw the bitmap a fresh host draws")
    }

    func close() {
        if let originalSidebarWidth {
            sidebarStore.setWidth(originalSidebarWidth, panel: TranscriberPanelWidthID.sidebar)
        } else {
            sidebarStore.clear(panel: TranscriberPanelWidthID.sidebar)
        }
        if let window {
            window.contentView = nil
            window.close()
        }
        if let previousDefaults {
            UserDefaults.standard.setVolatileDomain(previousDefaults, forName: UserDefaults.argumentDomain)
        }
        let defaults = UserDefaults.standard
        if let previousZoomValue {
            defaults.set(previousZoomValue, forKey: TranscriberZoom.preferenceKey)
        } else {
            defaults.removeObject(forKey: TranscriberZoom.preferenceKey)
        }
        TranscriberTheme.zoom.reload()
        if previousZoomStep != TranscriberTheme.zoom.step {
            TranscriberTheme.zoom.set(previousZoomStep)
        }
        if previousZoomScale != TranscriberTheme.zoom.scale {
            TranscriberTheme.zoom.setScale(previousZoomScale)
        }
        if let previousEnhanced {
            NSApp.accessibilitySetValue(previousEnhanced, forAttribute: enhancedAttribute)
        }
        MainThreadReads.shared.stop()
        try? FileManager.default.removeItem(at: home)
    }

    private static func transcript(characters: Int) -> String {
        var text = ""
        var line = 0
        while text.count < characters {
            let speaker = line % 2 == 0 ? "You" : "Others"
            text += String(format: "[%02d:%02d:%02d] ", line / 360, line / 6 % 60, line * 10 % 60)
                + "\(speaker): an invented sentence about the agenda and the plan, number \(line).\n"
            line += 1
        }
        return text
    }
}

// MARK: - Direct hosted view

@Observable
private final class TimelineWidthModel {
    var drawnWidth: CGFloat

    init(_ drawnWidth: CGFloat) {
        self.drawnWidth = drawnWidth
    }
}

private struct TimelineProbeView: View {
    let model: TimelineWidthModel
    let prepared: MeetingsWeekPrepared
    let now: Date
    let today: Date
    let joins: Bool
    let hidesEmptyDays: Bool

    var body: some View {
        MeetingsWeekTimeline<EmptyView>(
            week: prepared, now: now, today: today, firstBusyDay: nil,
            pageWidth: model.drawnWidth / TranscriberTheme.zoom.factor,
            folderColours: [:], folderNames: [:], chosenCardID: nil,
            hasComing: true, isFolded: false, hidesEmptyDays: hidesEmptyDays,
            hidesPastDays: false,
            onPreviousWeek: {}, onNextWeek: {}, onToday: {}, onPickWeek: { _ in },
            onOpenCalendarDay: { _ in }, onOpenCalendar: {}, onToggleFold: {},
            onToggleHideEmptyDays: {}, onToggleHidePastDays: {}, onSelectCard: { _ in }, onActivateCard: { _ in },
            onJoinCard: { _ in }, joinsCard: { _ in joins }, menuItemID: { _ in "" },
            menuSections: { _ in [] }, nextLine: { EmptyView() })
    }
}

@Observable
private final class SidebarSizeModel {
    var width: CGFloat
    var height: CGFloat

    init(width: CGFloat, height: CGFloat) {
        self.width = width
        self.height = height
    }
}

private struct SidebarSizeProbe: View {
    let model: SidebarSizeModel
    let appState: AppState
    let controller: TranscriberController
    let presentation: DashboardSidebarPresentation

    var body: some View {
        SidebarView(appState: appState, controller: controller)
            .environment(presentation)
            .frame(width: model.width, height: model.height)
    }
}

@MainActor
private final class WidthHost {
    let host: NSHostingView<AnyView>
    let window: NSWindow
    private let enhancedAttribute = NSAccessibility.Attribute(rawValue: "AXEnhancedUserInterface")

    init(_ view: AnyView, width: CGFloat, height: CGFloat) {
        _ = NSApplication.shared
        NSApp.accessibilitySetValue(true, forAttribute: enhancedAttribute)
        host = NSHostingView(rootView: view)
        host.sizingOptions = []
        host.appearance = NSAppearance(named: .darkAqua)
        host.frame = NSRect(origin: .zero, size: NSSize(width: width, height: height))
        window = PinnedScaleWindow(
            contentRect: NSRect(x: -20_000, y: -20_000, width: width, height: height),
            styleMask: [.borderless], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.appearance = NSAppearance(named: .darkAqua)
        window.contentView = host
    }

    func setSize(width: CGFloat, height: CGFloat) {
        window.setFrame(NSRect(x: -20_000, y: -20_000, width: width, height: height), display: false)
        host.frame = NSRect(origin: .zero, size: window.contentRect(forFrameRect: window.frame).size)
    }

    func draw() {
        host.layoutSubtreeIfNeeded()
        window.displayIfNeeded()
        CATransaction.flush()
    }

    func settle(_ milliseconds: Int) async throws {
        try await Task.sleep(for: .milliseconds(milliseconds))
    }

    func nodes() -> [RenderedAccessibilityNode] {
        NSApp.accessibilitySetValue(true, forAttribute: enhancedAttribute)
        return RenderedAccessibilityNode.all(host)
    }

    func node(label: String) -> RenderedAccessibilityNode? {
        nodes().first { $0.label == label }
    }

    private struct SnapshotNode {
        let label: String?
        let identifier: String?
        let frame: CGRect
    }

    private func snapshot() -> ([SnapshotNode], NSBitmapImageRep)? {
        let origin = window.contentRect(forFrameRect: window.frame).origin
        var list: [SnapshotNode] = []
        for element in nodes() {
            let screen = element.frame
            guard screen.width > 0, screen.height > 0,
                  screen.minX.isFinite, screen.maxX.isFinite,
                  screen.minY.isFinite, screen.maxY.isFinite else { continue }
            let label = (element.label?.isEmpty ?? true) ? nil : element.label
            let identifier = (element.identifier?.isEmpty ?? true) ? nil : element.identifier
            guard label != nil || identifier != nil else { continue }
            let frame = CGRect(x: screen.minX - origin.x, y: screen.minY - origin.y,
                               width: screen.width, height: screen.height)
            guard frame.minX >= -1, frame.maxX <= host.bounds.width + 1,
                  frame.minY >= -1, frame.maxY <= host.bounds.height + 1 else { continue }
            list.append(SnapshotNode(label: label, identifier: identifier, frame: frame))
        }
        list.sort { a, b in
            if a.frame.minY != b.frame.minY { return a.frame.minY < b.frame.minY }
            if a.frame.minX != b.frame.minX { return a.frame.minX < b.frame.minX }
            if (a.identifier ?? "") != (b.identifier ?? "") {
                return (a.identifier ?? "") < (b.identifier ?? "")
            }
            return (a.label ?? "") < (b.label ?? "")
        }
        let rect = NSRect(origin: .zero, size: host.bounds.size)
        guard let bitmap = host.bitmapImageRepForCachingDisplay(in: rect) else { return nil }
        host.cacheDisplay(in: rect, to: bitmap)
        return (list, bitmap)
    }

    private func nodesEqual(_ a: [SnapshotNode], _ b: [SnapshotNode]) -> Bool {
        guard a.count == b.count else { return false }
        for (left, right) in zip(a, b) {
            guard left.label == right.label, left.identifier == right.identifier else { return false }
            guard abs(left.frame.minX - right.frame.minX) <= 0.5,
                  abs(left.frame.minY - right.frame.minY) <= 0.5,
                  abs(left.frame.width - right.frame.width) <= 0.5,
                  abs(left.frame.height - right.frame.height) <= 0.5 else { return false }
        }
        return true
    }

    private func bitmapsEqual(_ a: NSBitmapImageRep, _ b: NSBitmapImageRep) -> Bool {
        guard a.pixelsWide == b.pixelsWide, a.pixelsHigh == b.pixelsHigh,
              a.samplesPerPixel == b.samplesPerPixel, a.bitsPerPixel == b.bitsPerPixel,
              let aData = a.bitmapData, let bData = b.bitmapData else { return false }
        let bytesPerPixel = max(1, a.bitsPerPixel / 8)
        var mismatched = 0
        for y in 0..<a.pixelsHigh {
            let aRow = aData.advanced(by: y * a.bytesPerRow)
            let bRow = bData.advanced(by: y * b.bytesPerRow)
            for x in 0..<a.pixelsWide {
                let aPixel = aRow.advanced(by: x * bytesPerPixel)
                let bPixel = bRow.advanced(by: x * bytesPerPixel)
                var differs = false
                for byte in 0..<bytesPerPixel where abs(Int(aPixel[byte]) - Int(bPixel[byte])) > 4 {
                    differs = true
                    break
                }
                if differs {
                    mismatched += 1
                    if mismatched > 100 { return false }
                }
            }
        }
        return true
    }

    func expectMatches(_ fresh: WidthHost, _ place: String) async throws {
        let deadline = ContinuousClock.now + .seconds(3)
        var equalNodes = false
        var equalBitmap = false
        var difference = "no snapshot"
        while true {
            draw()
            fresh.draw()
            if let mine = snapshot(), let theirs = fresh.snapshot() {
                equalNodes = nodesEqual(mine.0, theirs.0)
                equalBitmap = bitmapsEqual(mine.1, theirs.1)
                if !equalNodes {
                    let pairs = Array(zip(mine.0, theirs.0))
                    let index = pairs.firstIndex { left, right in
                        left.label != right.label || left.identifier != right.identifier
                            || abs(left.frame.minX - right.frame.minX) > 0.5
                            || abs(left.frame.minY - right.frame.minY) > 0.5
                            || abs(left.frame.width - right.frame.width) > 0.5
                            || abs(left.frame.height - right.frame.height) > 0.5
                    }
                    let pair = index.map {
                        "\($0): \(pairs[$0].0.label ?? "nil") \(pairs[$0].0.frame) and \(pairs[$0].1.label ?? "nil") \(pairs[$0].1.frame)"
                    } ?? "count \(mine.0.count) and \(theirs.0.count)"
                    difference = "nodes \(mine.0.count) and \(theirs.0.count), first \(pair)"
                }
            }
            if equalNodes && equalBitmap { return }
            if ContinuousClock.now >= deadline { break }
            try await Task.sleep(for: .milliseconds(50))
        }
        #expect(equalNodes, "\(place): the hosted view did not draw the accessibility nodes a fresh host draws: \(difference)")
        #expect(equalBitmap, "\(place): the hosted view did not draw the bitmap a fresh host draws")
    }

    func close() {
        window.contentView = nil
        window.close()
    }
}
