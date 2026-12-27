// ───────────────────────────────────────────────────────────────
// MODULE: Insights State Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pictures of the states of the sidebar and Insights, for the screenshot reference. Every
// name, title and address in them is invented.
import AppKit
import Foundation
import SwiftUI
@testable import TranscriberApp
@testable import TranscriberCore

@MainActor
enum InsightsStateShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    static func screens() -> [Shot] {
        let window = NSSize(width: 1225, height: 800)
        let tall = NSSize(width: 1240, height: 1760)
        // At 150 percent these pages stack, far past one and a half times their height at 100.
        let allApps = stackedAware(tall, at150: 4_500), stacked = stackedAware(tall, at150: 3_700)
        let withBadges = stackedAware(tall, at150: 4_200)
        // Its own height at 150, so the page that pins the zoom does not draw the same picture again.
        let narrow = stackedAware(NSSize(width: 520, height: 2000), at150: 3_600)
        return [
            insights("21s-insights-all-apps", "Other apps and Other types opened: every row in place, each with its words, and Show fewer at the end",
                     snapshot: figures(), open: [.apps, .meetingTypes], size: allApps, achievements: largeAchievements()),
            insights("21s-insights-all-apps-150", "Other apps and Other types opened at 150 percent zoom: every row in place, each with its words, and Show fewer at the end",
                     snapshot: figures(), open: [.apps, .meetingTypes], zoom: .percent150, size: NSSize(width: 1225, height: 4500),
                     achievements: largeAchievements()),
            insights("21t-insights-typing-suggestions", "Apps beside meeting types, and under them the models beside the typing figures",
                     snapshot: figures(), size: stacked),
            insights("21t-insights-typing-suggestions-150", "The same rows stacked at 150 percent zoom",
                     snapshot: figures(), zoom: .percent150, size: NSSize(width: 1225, height: 3700)),
            insights("21t-insights-no-suggestions", "Without typing suggestions the models take their row, and unrecorded ones show their note",
                     snapshot: figures(typing: false), size: stacked),
            insights("21w-insights-twelve-months", "A period that crosses the new year: both years named, weekly bars and the month pager",
                     snapshot: year(), size: stacked, restingRange: .twelveMonths),
            insights("21x-insights-long-names", "Long app, model and type names and large counts",
                     snapshot: longNames(), size: withBadges, achievements: largeAchievements()),
            insights("21y-insights-row-hover", "The pointer on Other apps and on the Words dictated tile",
                     snapshot: figures(), size: withBadges, achievements: largeAchievements(),
                     resting: InsightsRestingInteraction(appFoldRow: .hover, tile: (.words, .hover))),
            // The tiles stand far down the stacked page, so at this zoom only the whole page shows them.
            insights("21y-insights-row-hover-150", "The same pointers at 150 percent zoom, on the whole stacked page",
                     snapshot: figures(), zoom: .percent150, size: NSSize(width: 1225, height: 4200), achievements: largeAchievements(),
                     resting: InsightsRestingInteraction(appFoldRow: .hover, tile: (.words, .hover))),
            insights("21z-insights-focus", "The focus ring on Other apps and on the Words dictated tile, and a calendar day chosen by keyboard",
                     snapshot: figures(), size: withBadges, achievements: largeAchievements(),
                     resting: InsightsRestingInteraction(appFoldRow: .focused, tile: (.words, .focused),
                                                         day: figures().dailyActivity[19].date)),
            insights("21aa-insights-card-controls", "The grip and Hide control under the pointer on Daily activity",
                     snapshot: figures(), size: stacked, restingCardHover: .dailyActivity),
            insights("21ab-insights-card-controls-150", "The card controls under the pointer at 150 percent zoom",
                     snapshot: figures(), zoom: .percent150, size: NSSize(width: 1225, height: 3700),
                     restingCardHover: .dailyActivity),
            insights("21ac-insights-cards-menu", "The Actions panel with every card marked, History and Reset layout",
                     snapshot: figures(), size: window, opensCardsMenu: true),
            insights("21ad-insights-cards-menu-150", "The Actions panel with every card marked at 150 percent zoom",
                     snapshot: figures(), zoom: .percent150, size: NSSize(width: 1225, height: 1000),
                     opensCardsMenu: true),
            insights("insights-cards-panel", "The Cards panel over the page, every real card in its group with a picture and a switch",
                     snapshot: figures(), size: NSSize(width: 1120, height: 660), achievements: largeAchievements(),
                     cardsPanel: InsightsCardsPanelRestingState(open: true, hovered: .dailyActivity)),
            insights("insights-cards-panel-150", "The Cards panel at 150 percent zoom",
                     snapshot: figures(), zoom: .percent150, size: NSSize(width: 1120, height: 660),
                     achievements: largeAchievements(),
                     cardsPanel: InsightsCardsPanelRestingState(open: true, hovered: .dailyActivity)),
            insights("insights-cards-search", "The Cards panel searched for words, with the matching cards in their groups",
                     snapshot: figures(), size: NSSize(width: 1120, height: 660), achievements: largeAchievements(),
                     cardsPanel: InsightsCardsPanelRestingState(open: true, query: "words")),
            insights("insights-cards-panel-no-match", "The Cards panel searched without a match, with its empty message",
                     snapshot: figures(), size: NSSize(width: 1120, height: 660), achievements: largeAchievements(),
                     cardsPanel: InsightsCardsPanelRestingState(open: true, query: "zzzz")),
            insights("insights-cards-panel-header-hover", "The Cards panel with the pointer on Reset in its header",
                     snapshot: figures(), size: NSSize(width: 1120, height: 660), achievements: largeAchievements(),
                     hiddenCards: [.words],
                     cardsPanel: InsightsCardsPanelRestingState(open: true, headerHover: .reset)),
            insights("insights-cards-panel-wide", "The Cards panel in a window 1920 points wide",
                     snapshot: figures(), size: NSSize(width: 1920, height: 1080), achievements: largeAchievements(),
                     cardsPanel: InsightsCardsPanelRestingState(open: true, hovered: .dailyActivity)),
            insights("insights-cards-panel-small", "The Cards panel in the smallest window, taking the whole column",
                     snapshot: figures(), size: NSSize(width: 520, height: 760), achievements: largeAchievements(),
                     cardsPanel: InsightsCardsPanelRestingState(open: true)),
            insights("21ae-insights-card-drag", "Daily activity mid-drag with its offset and the drop mark on Dictation streaks",
                     snapshot: figures(), size: stacked,
                     restingDrag: InsightsDragRestingState(
                         card: .dailyActivity,
                         offset: CGSize(width: 160, height: 120),
                         target: InsightsDropTarget(card: .streak, after: true, horizontal: true))),
            insights("21af-insights-card-drag-150", "The card drag and drop mark at 150 percent zoom",
                     snapshot: figures(), zoom: .percent150, size: NSSize(width: 1225, height: 3700),
                     restingDrag: InsightsDragRestingState(
                         card: .dailyActivity,
                         offset: CGSize(width: 160, height: 120),
                         target: InsightsDropTarget(card: .streak, after: true, horizontal: true))),
            insights("21ag-insights-two-cards-hidden", "Most-used words and Curiosities hidden, with the other cards closing the gaps",
                     snapshot: figures(), size: stacked, hiddenCards: [.words, .curiosities]),
            insights("21ah-insights-two-cards-hidden-150", "Two hidden cards and the closed gaps at 150 percent zoom",
                     snapshot: figures(), zoom: .percent150, size: NSSize(width: 1225, height: 3700),
                     hiddenCards: [.words, .curiosities]),
            insights("21ai-insights-all-cards-hidden", "Every card hidden, with one message and its Cards action",
                     snapshot: figures(), size: window, hiddenCards: InsightsCard.allCases),
            insights("21aj-insights-all-cards-hidden-150", "The all-hidden message and Cards action at 150 percent zoom",
                     snapshot: figures(), zoom: .percent150, size: NSSize(width: 1225, height: 1000),
                     hiddenCards: InsightsCard.allCases),
            insights("21ak-insights-one-narrow", "One narrow column with the same cards and the Cards action in sight",
                     snapshot: figures(), size: narrow),
            insights("21al-insights-one-narrow-150", "The narrow card column at 150 percent zoom",
                     snapshot: figures(), zoom: .percent150, size: NSSize(width: 520, height: 3000)),
            refreshFailed("21n-insights-refresh-failed", "Earlier figures kept under the card of a failed refresh", size: window),
            updating("21u-insights-updating", "The saved figures on screen at once, with Updating figures in the bar", zoom: .percent100, size: window),
            insights("21v-insights-1920", "Insights on a large window: the cards keep the widest column and stand centred under the full-width bar",
                     snapshot: figures(), size: NSSize(width: 1920, height: 1080)),
        ] + story()
    }

    // MARK: - Story and ranking

    /// The states of the story and the ranking, each in the whole window as the drawings have it.
    private static func story() -> [Shot] {
        let people = InsightsRankingRoute(segment: .people, selected: "jordan")
        return [
            drawn("insights-1", "The story, the four figures and Daily activity beside the ranking"),
            drawnZoomed("insights-1-150", "The overview at 150 percent zoom", zoom: .percent150),
            drawn("insights-1-small", "The overview in the smallest window", size: NSSize(width: 520, height: 760)),
            drawn("insights-cards-panel-window", "The Cards panel in the whole window, over the page beside the side nav",
                  cardsPanel: InsightsCardsPanelRestingState(open: true, hovered: .dailyActivity),
                  size: NSSize(width: 1440, height: 900)),
            drawn("insights-2", "The ranking page with one person chosen", route: people),
            // Without Daily activity the ranking and the streaks share the first row, as the drawing has them.
            drawn("insights-3", "Further down: the ranking beside the streaks, then apps, types and words",
                  hidden: [.dailyActivity, .typingSuggestions, .models], section: .streak),
            drawn("insights-ranking-people", "The ranking page for people", route: people),
            drawn("insights-ranking-folders", "The ranking page for folders", route: InsightsRankingRoute(segment: .folders)),
            drawn("insights-ranking-templates", "The ranking page for templates", route: InsightsRankingRoute(segment: .templates)),
            drawn("insights-story-folded", "The story folded to its two lines", folded: true),
            drawn("insights-no-people", "No participant in any meeting", source: InsightsRankingSource(meetings: [
                InsightsRankingMeeting(id: 1, title: "Halvik launch standup", date: moment(10, 11, 3), seconds: 900)])),
            drawn("insights-long-names", "Names far longer than their column", source: rankingSource(named: {
                "\($0) with a very long invented family name" })),
            drawn("insights-ranking-long-names", "The ranking page with long names",
                  route: people, source: rankingSource(named: { "\($0) with a very long invented family name" })),
            drawn("insights-many-rows", "Forty people, so the list scrolls", route: InsightsRankingRoute(), source: crowd()),
            drawn("insights-ranking-narrow-detail", "A narrow window shows the details alone",
                  route: InsightsRankingRoute(segment: .people, selected: "jordan", showsDetail: true),
                  size: NSSize(width: 740, height: 660)),
            drawn("insights-words-per-day", "Words per day added from Cards", hidden: [.dailyActivity, .ranking], shown: [.wordScale], section: .streak),
            drawn("insights-4", "Window 1000 wide at ninety percent, two columns and the four figures in one line",
                  size: NSSize(width: 1000, height: 589)),
            drawn("insights-5", "Window 1920 wide at full size, three columns with Daily activity taking two",
                  size: NSSize(width: 1920, height: 1131)),
            loading("insights-story-loading", "The story, figures and cards before the first figures arrive"),
        ]
    }

    private static func moment(_ day: Int, _ hour: Int = 9, _ minute: Int = 53, month: Int = 12) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour, minute: minute))!
    }

    private static func drawn(_ name: String, _ state: String, route: InsightsRankingRoute? = nil,
                              hidden: [InsightsCard] = [], shown: [InsightsCard] = [], section: InsightsSection = .words,
                              folded: Bool = false, source: InsightsRankingSource? = nil,
                              cardsPanel: InsightsCardsPanelRestingState? = nil,
                              size: NSSize = NSSize(width: 1120, height: 660)) -> Shot {
        let notes = ["## Action items\n" + (0..<9).map { "- [\($0 < 7 ? "x" : " ")] Follow up \($0) {owner=Jordan Vale}" }.joined(separator: "\n")]
        return Shot(name: name, state: state, size: size, prepare: { fixture in
            fixture.showInsights(drawnSnapshot(), section: section)
            let suite = "InsightsStateShots.\(name)"
            let defaults = UserDefaults(suiteName: suite)!
            defaults.removePersistentDomain(forName: suite)
            let store = InsightsLayoutStore(defaults: defaults)
            var layout = InsightsCardLayout()
            for card in hidden { layout = layout.hiding(card) }
            for card in shown { layout = layout.showing(card) }
            store.save(layout)
            fixture.controller.insightsRender = InsightsRenderState(source: source ?? rankingSource(), notes: notes,
                                                                    route: route, layoutStore: store, storyFolded: folded,
                                                                    cardsPanel: cardsPanel)
        }, view: { fixture in fixture.dashboard })
    }

    private static func drawnZoomed(_ name: String, _ state: String, zoom: TranscriberZoomStep,
                                    size: NSSize = NSSize(width: 1120, height: 660)) -> Shot {
        var shot = drawn(name, state, size: size)
        shot.zoom = zoom
        shot.scalesHeightWithZoom = true
        return shot
    }

    private static func loading(_ name: String, _ state: String) -> Shot {
        let store = preferenceStore(named: name)
        return Shot(name: name, state: state, size: NSSize(width: 925, height: 660), view: { _ in
            AnyView(InsightsView(initialSection: .words, loadSnapshot: { _ in
                try await Task.sleep(nanoseconds: 600_000_000_000)
                return drawnSnapshot()
            }, loadCuriosity: { _, _ in nil }, onBack: {}, clock: { moment(10, 12, 0) }, layoutStore: store)
                .background(TranscriberTheme.backgroundBase))
        })
    }

    /// The figures of the drawings: the 30 days to 10.12.2026.
    private static func drawnSnapshot() -> InsightsSnapshot {
        let words = [540, 780, 650, 0, 320, 890, 770, 630, 510, 960, 0, 0, 720, 810, 450, 620, 930, 0, 310, 560, 780,
                     0, 820, 0, 340, 319, 910, 730, 1320, 86]
        // Each week's figures stand on its first day in the range.
        let weekStarts = [0, 5, 12, 19, 26]
        let meetingWords = [7380, 9840, 10520, 8150, 12470], meetings = [3, 6, 6, 3, 6]
        let minutes = [115.0, 155, 170, 125, 195], pace = [128.0, 146, 131, 141, 144]
        let start = moment(11, 0, 0, month: 11)
        let days = words.indices.map { index -> InsightsDailyActivity in
            let week = weekStarts.lastIndex { $0 <= index }!
            let first = weekStarts[week] == index
            let spoken = first ? meetingWords[week] : 0
            return InsightsDailyActivity(date: Calendar.current.date(byAdding: .day, value: index, to: start)!,
                                         words: words[index] + spoken, meetings: first ? meetings[week] : 0,
                                         meetingWords: spoken, averageWPM: words[index] > 0 ? pace[week] : 0,
                                         meetingSeconds: first ? minutes[week] * 60 : 0)
        }
        let selected = InsightsTotals(dictationWords: words.reduce(0, +), dictationSessions: 184, meetingWords: 48_360,
                                      meetings: 24, averageWPM: 138, meetingDurationSeconds: 760 * 60)
        let apps = [("Notes", 74), ("Mail", 46), ("Messages", 32), ("Browser", 21), ("Other", 11)]
        let types = [("Standup", 9), ("Design review", 6), ("One on one", 4), ("Planning", 3), ("Workshop", 2)]
        return InsightsSnapshot(
            range: .thirtyDays, generatedAt: moment(10, 12, 0), lifetime: InsightsBoardFixture.wide.lifetime,
            selected: selected, dailyActivity: days, currentStreakDays: 6, longestStreakDays: 12, activeDaysInRange: 24,
            dictationWords: InsightsBoardFixture.wide.dictationWords, meetingWords: InsightsBoardFixture.wide.meetingWords,
            appUsage: apps.map { InsightsUsage(id: "name:\($0.0.lowercased())", name: $0.0, sessions: $0.1, words: $0.1 * 80) },
            meetingTypeUsage: types.map { InsightsUsage(id: "type:\($0.0.lowercased())", name: $0.0, sessions: $0.1, words: $0.1 * 400) },
            earlierMeetingSeconds: 880 * 60)
    }

    private static func rankingSource(named: (String) -> String = { $0 }) -> InsightsRankingSource {
        let jordan = InsightsRankingPerson(id: "jordan", name: named("Jordan Vale"))
        var meetings: [InsightsRankingMeeting] = []
        func add(_ title: String, _ date: Date, _ minutes: Double, _ person: InsightsRankingPerson,
                 folder: (Int64, String)? = nil, template: String? = nil, speech: [InsightsRankingSpeech] = []) {
            meetings.append(InsightsRankingMeeting(
                id: Int64(meetings.count + 1), title: title, date: date, seconds: minutes * 60, folderID: folder?.0,
                folderName: folder?.1, templateID: template?.lowercased(), templateName: template, people: [person],
                speech: speech))
        }
        let projects = (Int64(1), "Client projects"), product = (Int64(2), "Product")
        add("Halvik launch standup", moment(10, 11, 3), 15, jordan, template: "Standup",
            speech: [InsightsRankingSpeech(personID: "jordan", seconds: 34), InsightsRankingSpeech(personID: nil, seconds: 66)])
        add("Zorvane quarterly planning", moment(10), 25, jordan, folder: projects, template: "Planning")
        add("Quillet design review", moment(9), 25, jordan, folder: product, template: "Design review")
        add("Brennix Labs onboarding", moment(8), 49, jordan, folder: projects)
        add("Telodo roadmap sync", moment(2), 45, jordan, folder: product)
        add("Vantor budget review", moment(1), 45, jordan)
        add("Quillet weekly sync", moment(30, month: 11), 35, jordan, template: "Standup")
        add("Halvik pricing call", moment(17, month: 11), 16, jordan)
        add("Vantor kickoff", moment(12, month: 11), 30, jordan, folder: projects)
        for (id, name, minutes) in [("avery", "Avery Quinn", 370.0), ("sam", "Sam Ortega", 210),
                                    ("rune", "Rune Brandt", 80), ("lena", "Lena Mori", 40)] {
            add("Weekly sync", moment(3), minutes, InsightsRankingPerson(id: id, name: named(name)), folder: projects)
        }
        return InsightsRankingSource(meetings: meetings)
    }

    private static func crowd() -> InsightsRankingSource {
        InsightsRankingSource(meetings: (1...40).map { index in
            InsightsRankingMeeting(id: Int64(index), title: "Sync \(index)", date: moment(3), seconds: Double(3_000 - index * 60),
                                   people: [InsightsRankingPerson(id: "p\(index)", name: "Invented Person \(index)")])
        })
    }

    static func components() -> [Shot] { [] }

    /// The canvas of a tall page that pins no zoom. A run at 150 percent grows its height by the
    /// zoom, so this hands it the height that growth has to start from.
    private static func stackedAware(_ size: NSSize, at150: CGFloat) -> NSSize {
        guard ProcessInfo.processInfo.environment["TRANSCRIBER_SCREENSHOT_ZOOM"] == "150" else { return size }
        return NSSize(width: size.width, height: ceil(at150 / TranscriberZoomStep.percent150.factor))
    }

    /// One badge per track with the widest counts a tile has to hold: 500,000 words and 1,000
    /// meetings, two tracks still locked.
    private static func largeAchievements() -> [Achievement] {
        let counts: [AchievementTrack: (count: Int, tiers: Int)] = [
            .meetings: (1_000, 6), .hours: (320, 5), .words: (500_000, 5), .notes: (180, 5),
            .people: (0, 0), .terms: (64, 4), .templates: (0, 0), .streak: (31, 5),
        ]
        let day = InsightsBoardFixture.now.addingTimeInterval(-86_400 * 9)
        return AchievementTrack.allCases.map { track in
            let standing = counts[track] ?? (0, 0)
            return Achievement(track: track, count: standing.count, unlockedTiers: standing.tiers,
                               unlocked: standing.tiers > 0 ? day : nil)
        }
    }

    /// The board's figures with invented models and typing suggestions, which the board draws none of.
    private static func figures(typing: Bool = true) -> InsightsSnapshot {
        let base = InsightsBoardFixture.wide
        // The extra Retro meeting type joins the ring's total, so the selected meetings rise with it.
        let selected = InsightsTotals(dictationWords: base.selected.dictationWords,
                                      dictationSessions: base.selected.dictationSessions,
                                      meetingWords: base.selected.meetingWords,
                                      meetings: base.selected.meetings + 1,
                                      averageWPM: base.selected.averageWPM,
                                      meetingDurationSeconds: base.selected.meetingDurationSeconds)
        return InsightsSnapshot(
            range: base.range, generatedAt: base.generatedAt, lifetime: base.lifetime, selected: selected,
            dailyActivity: base.dailyActivity, currentStreakDays: base.currentStreakDays,
            longestStreakDays: base.longestStreakDays, activeDaysInRange: base.activeDaysInRange,
            dictationWords: base.dictationWords, meetingWords: base.meetingWords,
            modelUsage: [
                InsightsUsage(id: "whisper:small", name: "Whisper Small", sessions: 96, words: 8400, backend: "whisper"),
                InsightsUsage(id: "openai-realtime:gpt-live-transcribe:wss://api.example.com/v1/realtime",
                              name: "Realtime transcription", sessions: 52, words: 5100,
                              backend: "openai-realtime", endpoint: "wss://api.example.com/v1/realtime"),
                InsightsUsage(id: "unknown", name: "Not recorded", sessions: 36, words: 2255),
            ],
            appUsage: base.appUsage, meetingTypeUsage: base.meetingTypeUsage + [
                InsightsUsage(id: "type:retro", name: "Retro", sessions: 1, words: 600),
            ],
            cotypist: typing ? InsightsCotypistTotals(wordsAccepted: 4210, suggestionsAccepted: 612, acceptanceRate: 0.38, rateDays: 14) : nil,
            earlierMeetingSeconds: base.earlierMeetingSeconds)
    }

    /// Twelve months ending on the board's day, so the range starts in the year before. Every
    /// figure has a wave of its own, so each of the four sparklines draws a readable line.
    private static func year() -> InsightsSnapshot {
        let base = figures()
        let today = Calendar.current.startOfDay(for: base.generatedAt)
        let days = (0..<365).reversed().compactMap { back -> InsightsDailyActivity? in
            guard let date = Calendar.current.date(byAdding: .day, value: -back, to: today) else { return nil }
            let day = Double(back)
            let dictated = Int((820 + 320 * sin(day / 22)).rounded())
            let transcribed = Int((2500 + 1500 * sin(day / 27 + 1)).rounded())
            let meetings = max(0, Int((2 + 1.6 * sin(day / 18)).rounded()))
            let pace = 110 + 24 * sin(day / 24 + 2)
            return InsightsDailyActivity(date: date, words: dictated + transcribed, meetings: meetings,
                                         meetingWords: transcribed, averageWPM: pace,
                                         meetingSeconds: Double(meetings) * 1_800)
        }
        return InsightsSnapshot(
            range: .twelveMonths, generatedAt: base.generatedAt, lifetime: base.lifetime, selected: base.selected,
            dailyActivity: days, currentStreakDays: base.currentStreakDays, longestStreakDays: base.longestStreakDays,
            activeDaysInRange: days.filter { $0.words > 0 }.count, dictationWords: base.dictationWords,
            meetingWords: base.meetingWords, modelUsage: base.modelUsage, appUsage: base.appUsage,
            meetingTypeUsage: base.meetingTypeUsage, earlierMeetingSeconds: base.earlierMeetingSeconds)
    }

    /// Invented names far longer than a column, and counts that fit the stated session totals.
    private static func longNames() -> InsightsSnapshot {
        let base = figures()
        func usage(_ prefix: String, _ sessions: [Int], backend: String? = nil, endpoint: String? = nil) -> [InsightsUsage] {
            sessions.enumerated().map { index, count in
                InsightsUsage(id: "\(prefix)-\(index + 1)", name: "\(prefix) \(index + 1) with a very long invented name",
                              sessions: count, words: 640_000 - (index + 1) * 1_000, backend: backend, endpoint: endpoint)
            }
        }
        // Twelve app shares sum to the 184 dictation sessions and nine type shares to the 25
        // meetings, so no row reads past 100 percent.
        let appSessions = [33, 28, 24, 21, 19, 17, 15, 11, 7, 4, 3, 2]
        let modelSessions = (1...7).map { 409 - $0 * 9 }
        let typeSessions = [7, 5, 4, 3, 2, 1, 1, 1, 1]
        let lifetime = InsightsTotals(dictationWords: 500_000, dictationSessions: base.lifetime.dictationSessions,
                                      meetingWords: 640_000, meetings: 1_000, averageWPM: base.lifetime.averageWPM,
                                      meetingDurationSeconds: 1_152_000)
        return InsightsSnapshot(
            range: base.range, generatedAt: base.generatedAt, lifetime: lifetime, selected: base.selected,
            dailyActivity: base.dailyActivity, currentStreakDays: base.currentStreakDays,
            longestStreakDays: base.longestStreakDays, activeDaysInRange: base.activeDaysInRange,
            dictationWords: base.dictationWords, meetingWords: base.meetingWords,
            modelUsage: usage("Model", modelSessions, backend: "openai-realtime",
                              endpoint: "wss://a-very-long-invented-host.speech.example.com/v1/realtime"),
            appUsage: usage("App", appSessions), meetingTypeUsage: usage("Type", typeSessions), cotypist: base.cotypist)
    }

    /// A preference domain invented for one picture, never the settings of the app.
    private static func preferenceStore(named: String, hidden: [InsightsCard] = []) -> InsightsLayoutStore {
        let suite = "InsightsStateShots.\(named)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let store = InsightsLayoutStore(defaults: defaults)
        store.save(InsightsCardLayout(hidden: Set(hidden)))
        return store
    }

    /// The saved figures arrive and the newer read fails after them.
    private static func refreshFailed(_ name: String, _ state: String, size: NSSize) -> Shot {
        struct Failure: Error {}
        let snapshot = figures()
        let store = preferenceStore(named: name)
        return Shot(name: name, state: state, size: size, view: { _ in
            AnyView(InsightsView(initialSection: .words, loadSnapshot: { _ in snapshot }, loadFigures: { _ in
                AsyncThrowingStream { answers in
                    answers.yield(InsightsFigures(snapshot: snapshot, isUpdating: true))
                    answers.finish(throwing: Failure())
                }
            }, loadCuriosity: { _, _ in nil }, onBack: {}, clock: { InsightsBoardFixture.now },
                layoutStore: store)
                .background(TranscriberTheme.backgroundBase))
        })
    }

    private static func insights(_ name: String, _ state: String, snapshot: InsightsSnapshot,
                                 open: Set<InsightsBreakdownCard> = [], zoom: TranscriberZoomStep? = nil,
                                 size: NSSize, restingRange: InsightsRange? = nil,
                                 achievements: [Achievement] = [],
                                 resting: InsightsRestingInteraction? = nil,
                                 restingCardHover: InsightsCard? = nil,
                                 restingDrag: InsightsDragRestingState? = nil,
                                 hiddenCards: [InsightsCard] = [],
                                 opensCardsMenu: Bool = false,
                                 cardsPanel: InsightsCardsPanelRestingState? = nil) -> Shot {
        let store = preferenceStore(named: name, hidden: hiddenCards)
        var shot = Shot(name: name, state: state, size: size, view: { _ in
            AnyView(InsightsView(initialSection: .words, achievements: achievements,
                                 loadSnapshot: { _ in snapshot }, loadCuriosity: { _, _ in nil },
                                 onBack: {}, restingOpenBreakdowns: open, restingRange: restingRange,
                                 restingInteraction: resting, restingCardHover: restingCardHover,
                                 restingCardsPanel: cardsPanel, restingDrag: restingDrag,
                                 clock: { InsightsBoardFixture.now }, layoutStore: store)
                .background(TranscriberTheme.backgroundBase))
        })
        if opensCardsMenu {
            // Cards stands in Actions now, so the panel opens with the same keys a person presses.
            shot.afterLayout = { _, window in
                for type in [NSEvent.EventType.keyDown, .keyUp] {
                    guard let event = NSEvent.keyEvent(
                        with: type, location: .zero, modifierFlags: [.command],
                        timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
                        context: nil, characters: "k", charactersIgnoringModifiers: "k",
                        isARepeat: false, keyCode: 40) else { continue }
                    window.sendEvent(event)
                }
            }
        }
        shot.zoom = zoom
        // A state page drawn at another zoom grows its canvas, so its full content stays in view.
        shot.scalesHeightWithZoom = true
        return shot
    }

    /// The saved figures with the newer ones still on their way, which the app passes through fast.
    private static func updating(_ name: String, _ state: String, zoom: TranscriberZoomStep, size: NSSize) -> Shot {
        let snapshot = figures()
        let store = preferenceStore(named: name)
        var shot = Shot(name: name, state: state, size: size, view: { _ in
            AnyView(InsightsView(initialSection: .words, loadSnapshot: { _ in snapshot }, loadFigures: { _ in
                AsyncThrowingStream { answers in
                    answers.yield(InsightsFigures(snapshot: snapshot, isUpdating: true))
                    Task {
                        try? await Task.sleep(for: .seconds(3_600))
                        answers.finish()
                    }
                }
            }, loadCuriosity: { _, _ in nil }, onBack: {}, clock: { InsightsBoardFixture.now },
                layoutStore: store)
                .background(TranscriberTheme.backgroundBase))
        })
        shot.zoom = zoom
        return shot
    }
}
