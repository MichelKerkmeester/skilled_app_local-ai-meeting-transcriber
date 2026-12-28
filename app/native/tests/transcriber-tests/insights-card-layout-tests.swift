// ───────────────────────────────────────────────────────────────
// MODULE: Insights Card Layout Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import HeadlessPresentationTestSupport
import SwiftUI
import Testing
@testable import TranscriberCore
@testable import TranscriberApp

@MainActor
@Suite("Insights card layout", .serialized)
struct InsightsCardLayoutTests {
    private static let now = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 19, hour: 12))!

    private func isolatedStore(_ layout: InsightsCardLayout = .standard)
        throws -> (store: InsightsLayoutStore, defaults: UserDefaults, suite: String) {
        let suite = "InsightsCardLayoutTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        let store = InsightsLayoutStore(defaults: defaults)
        store.save(layout)
        return (store, defaults, suite)
    }

    private func snapshot() -> InsightsSnapshot {
        let calendar = Calendar.current
        let start = calendar.date(byAdding: .day, value: -29, to: calendar.startOfDay(for: Self.now))!
        let days = (0..<30).map { index in
            InsightsDailyActivity(date: calendar.date(byAdding: .day, value: index, to: start)!,
                                  words: 500 + index * 10, meetings: 1 + index % 2,
                                  meetingWords: 200, averageWPM: 130)
        }
        let totals = InsightsTotals(dictationWords: 12_000, dictationSessions: 80,
                                    meetingWords: 6_000, meetings: 45, averageWPM: 135,
                                    meetingDurationSeconds: 36_000)
        return InsightsSnapshot(
            range: .thirtyDays,
            generatedAt: Self.now,
            lifetime: totals,
            selected: totals,
            dailyActivity: days,
            currentStreakDays: 5,
            longestStreakDays: 12,
            activeDaysInRange: 30,
            dictationWords: [InsightsWordFrequency(word: "lantern", count: 8)],
            meetingWords: [InsightsWordFrequency(word: "budget", count: 5)],
            modelUsage: [InsightsUsage(id: "whisper:small", name: "Whisper Small", sessions: 80,
                                       words: 12_000, backend: "whisper")],
            appUsage: [InsightsUsage(id: "notes", name: "Notes", sessions: 80, words: 12_000)],
            meetingTypeUsage: [InsightsUsage(id: "standup", name: "Standup", sessions: 45, words: 6_000)],
            cotypist: InsightsCotypistTotals(wordsAccepted: 420, suggestionsAccepted: 61,
                                             acceptanceRate: 0.4, rateDays: 14)
        )
    }

    private func page(store: InsightsLayoutStore, pasteboard: NSPasteboard,
                      restingCardHover: InsightsCard? = nil,
                      restingDrag: InsightsDragRestingState? = nil,
                      counterScope: String = "",
                      onBack: @escaping () -> Void = {}) -> InsightsView {
        let snapshot = snapshot()
        return InsightsView(
            initialSection: .words,
            loadSnapshot: { _ in snapshot },
            loadCuriosity: { _, _ in nil },
            onBack: onBack,
            restingCardHover: restingCardHover,
            restingDrag: restingDrag,
            clock: { Self.now },
            counterScope: counterScope,
            pasteboard: pasteboard,
            layoutStore: store
        )
    }

    @Test("the standard order packs the rows of the present page")
    func standardOrderPacksPresentRows() {
        let layout = InsightsCardLayout()
        #expect(layout.order == InsightsCard.allCases)
        // Words per day starts hidden, so the standard rows hold every other card.
        #expect(layout.hidden == [.wordScale])
        #expect(layout.packedRows(available: Set(InsightsCard.allCases), columns: 2) == [
            [.periodTotals],
            [.dailyActivity, .ranking],
            [.streak, .apps],
            [.meetingTypes, .models],
            [.typingSuggestions],
            [.achievements],
            [.words],
            [.allTimeTotals],
            [.curiosities],
        ])
        // Daily activity takes two of three beside the ranking, and the model and typing
        // cards end the single cards in a row the next wide card closes.
        #expect(layout.packedRows(available: Set(InsightsCard.allCases), columns: 3) == [
            [.periodTotals],
            [.dailyActivity, .ranking],
            [.streak, .apps, .meetingTypes],
            [.models, .typingSuggestions],
            [.achievements],
            [.words],
            [.allTimeTotals],
            [.curiosities],
        ])
        #expect(layout.packedRows(available: Set(InsightsCard.allCases), columns: 1)
            == layout.shown.map { [$0] })
    }

    @Test("spans fill a row in order and a card that does not fit starts the next row")
    func spansFillRowsInOrder() {
        // Daily activity alone before a wide card takes that row alone.
        #expect(InsightsCardLayout.packing([.dailyActivity, .words], columns: 3)
            == [[.dailyActivity], [.words]])
        // Two single cards ahead of Daily activity leave one place, so it starts the next row
        // and the ranking fills the place beside it.
        #expect(InsightsCardLayout.packing([.streak, .apps, .dailyActivity, .ranking], columns: 3)
            == [[.streak, .apps], [.dailyActivity, .ranking]])
        // A hidden card leaves a gap the later cards close in the same order.
        let layout = InsightsCardLayout().hiding(.apps)
        #expect(layout.packedRows(available: Set(InsightsCard.allCases), columns: 3) == [
            [.periodTotals],
            [.dailyActivity, .ranking],
            [.streak, .meetingTypes, .models],
            [.typingSuggestions],
            [.achievements],
            [.words],
            [.allTimeTotals],
            [.curiosities],
        ])
        #expect(InsightsCard.dailyActivity.span(columns: 3) == 2)
        #expect(InsightsCard.dailyActivity.span(columns: 2) == 1)
        #expect(InsightsCard.ranking.span(columns: 3) == 1)
        #expect(InsightsCard.words.span(columns: 3) == 3)
        #expect(InsightsCard.words.span(columns: 1) == 1)
    }

    @Test("moves at the first, middle and last places close the gap")
    func movesCloseTheGap() {
        let standard = InsightsCardLayout()
        let first = standard.moving(.periodTotals, relativeTo: .apps, after: true)
        #expect(first.order.first == .dailyActivity)
        #expect(first.order.firstIndex(of: .periodTotals) == 5)
        #expect(Set(first.order) == Set(InsightsCard.allCases))

        let middle = standard.moving(.models, by: -1)
        #expect(middle.order.firstIndex(of: .models) == 6)
        #expect(middle.order.firstIndex(of: .meetingTypes) == 7)

        let last = standard.moving(.curiosities, by: -1)
        #expect(last.order.firstIndex(of: .curiosities) == 11)
        #expect(last.order.firstIndex(of: .allTimeTotals) == 12)
        #expect(standard.moving(.curiosities, by: 1) == standard)

        let hidden = standard.hiding(.streak)
        let moved = hidden.moving(.dailyActivity, by: 1)
        #expect(moved.shown.firstIndex(of: .apps) == 3)
        #expect(moved.shown.firstIndex(of: .dailyActivity) == 2)
        #expect(moved.hidden == [.streak, .wordScale])
    }

    @Test("hide and show keep the card's place and the menu mark")
    func hideAndShowKeepThePlace() {
        let standard = InsightsCardLayout()
        let hidden = standard.hiding(.words)
        #expect(!hidden.shown.contains(.words))
        #expect(hidden.order == standard.order)
        #expect(hidden.showing(.words) == standard)

        var changed = hidden
        let sections = InsightsCardEditing.menuSections(
            layout: hidden,
            available: Set(InsightsCard.allCases).subtracting([.words]),
            canUndo: true,
            canRedo: false,
            toggle: { changed = changed.toggling($0) },
            undo: {}, redo: {}, reset: {}
        )
        let rows = sections[0].actions
        #expect(rows.count == InsightsCard.allCases.count)
        #expect(rows.first { $0.title == "Most-used words" }?.mark == .off)
        #expect(rows.first { $0.title == "Most-used words" }?.subtitle == InsightsCopy.CardEditing.noFiguresInThisPeriod)
        #expect(rows.first { $0.title == "Daily activity" }?.mark == .on)
        #expect(sections.last?.actions.first?.title == InsightsCopy.CardEditing.resetLayout)
        #expect(sections[1].actions.allSatisfy { $0.shortcutIsMenuOwned })

        rows.first { $0.title == "Most-used words" }?.perform()
        #expect(!changed.hidden.contains(.words))
    }

    @Test("panel search matches name and line without case and keeps every real card otherwise")
    func panelSearchFiltersGroups() {
        let all = InsightsCardEditing.filteredPanelGroups(query: "")
        #expect(all.flatMap(\.cards).count == InsightsCard.allCases.count)
        #expect(Set(all.flatMap(\.cards)) == Set(InsightsCard.allCases))

        let words = InsightsCardEditing.filteredPanelGroups(query: "WORDS").flatMap(\.cards)
        #expect(words.contains(.words))
        #expect(words.contains(.wordScale))
        #expect(!words.contains(.ranking))

        let line = InsightsCardEditing.filteredPanelGroups(query: "each app").flatMap(\.cards)
        #expect(line == [.apps])
        #expect(InsightsCardEditing.filteredPanelGroups(query: "no such card anywhere").isEmpty)
        #expect(InsightsCardEditing.filteredPanelGroups(query: "   ")
            .flatMap(\.cards).count == InsightsCard.allCases.count)
    }

    @Test("the panel takes the whole column when only a sliver would stand beside it")
    func panelWidthTakesTheColumn() {
        let wanted = InsightsPageMetrics.panelWidth
        #expect(InsightsCardEditing.panelWidth(detailWidth: wanted + rem(121)) == wanted)
        #expect(InsightsCardEditing.panelWidth(detailWidth: wanted + rem(120)) == wanted + rem(120))
        #expect(InsightsCardEditing.panelWidth(detailWidth: rem(520)) == rem(520))
        #expect(InsightsCardEditing.panelWidth(detailWidth: 0) == 0)
    }

    @Test("undo after a panel switch restores the layout and redo takes it again")
    func undoAfterPanelSwitch() throws {
        let isolated = try isolatedStore()
        defer { isolated.defaults.removePersistentDomain(forName: isolated.suite) }
        let session = InsightsLayoutSession(store: isolated.store)
        session.commit(session.layout.toggling(.words))
        #expect(session.layout.hidden.contains(.words))
        #expect(session.canUndo)
        session.undo()
        #expect(!session.layout.hidden.contains(.words))
        #expect(session.canRedo)
        session.redo()
        #expect(session.layout.hidden.contains(.words))
    }

    @Test("a damaged value falls back without being written")
    func damagedValueFallsBackWithoutWriting() throws {
        let isolated = try isolatedStore()
        defer { isolated.defaults.removePersistentDomain(forName: isolated.suite) }
        isolated.defaults.set("not a layout", forKey: InsightsLayoutStore.preferenceKey)
        let before = isolated.defaults.string(forKey: InsightsLayoutStore.preferenceKey)
        #expect(isolated.store.load() == .standard)
        #expect(isolated.defaults.string(forKey: InsightsLayoutStore.preferenceKey) == before)
    }

    @Test("unknown, double and missing names reconcile without losing a card")
    func unknownAndMissingNamesReconcile() throws {
        let isolated = try isolatedStore()
        defer { isolated.defaults.removePersistentDomain(forName: isolated.suite) }
        isolated.defaults.set(
            "{\"order\":[\"words\",\"unknown\",\"words\",\"periodTotals\"],\"hidden\":[\"words\",\"unknown\"]}",
            forKey: InsightsLayoutStore.preferenceKey
        )
        let layout = isolated.store.load()
        #expect(layout.order == [
            .dailyActivity, .ranking, .streak, .wordScale, .apps, .meetingTypes, .models, .typingSuggestions,
            .achievements, .words, .periodTotals, .allTimeTotals, .curiosities,
        ])
        #expect(layout.hidden == [.words, .wordScale])
        #expect(Set(layout.order) == Set(InsightsCard.allCases))

        let missing = InsightsCardLayout(order: InsightsCard.allCases.filter { $0 != .words })
        #expect(missing.order == InsightsCard.allCases)
    }

    @Test("a saved order from before keeps every card in its place and gains the ranking before the streaks")
    func savedOrderFromBeforeKeepsEveryPlace() throws {
        let isolated = try isolatedStore()
        defer { isolated.defaults.removePersistentDomain(forName: isolated.suite) }
        // The eleven cards and one hidden card of a layout saved before the ranking and Words per day.
        isolated.defaults.set(
            "{\"order\":[\"words\",\"streak\",\"periodTotals\",\"curiosities\",\"dailyActivity\",\"apps\",\"meetingTypes\",\"models\",\"typingSuggestions\",\"achievements\",\"allTimeTotals\"],\"hidden\":[\"models\"]}",
            forKey: InsightsLayoutStore.preferenceKey
        )
        let layout = isolated.store.load()
        // Words per day joins ahead of the first card past its standard place, as every card
        // missing from a saved order does, and stays hidden until it is added.
        #expect(layout.order == [
            .wordScale, .words, .ranking, .streak, .periodTotals, .curiosities, .dailyActivity, .apps,
            .meetingTypes, .models, .typingSuggestions, .achievements, .allTimeTotals,
        ])
        #expect(layout.hidden == [.models, .wordScale])
    }

    @Test("an older plain order keeps its known cards in their chosen sequence")
    func olderPlainOrderKeepsKnownSequence() throws {
        let isolated = try isolatedStore()
        defer { isolated.defaults.removePersistentDomain(forName: isolated.suite) }
        isolated.defaults.set("curiosities,words,periodTotals", forKey: InsightsLayoutStore.preferenceKey)
        let layout = isolated.store.load()
        let known: [InsightsCard] = [.curiosities, .words, .periodTotals]
        #expect(layout.order.filter { known.contains($0) } == known)
        #expect(Set(layout.order) == Set(InsightsCard.allCases))
        // A layout from before gains Words per day hidden, so the page shows what it showed.
        #expect(layout.hidden == [.wordScale])
    }

    @Test("the store round-trips names through a preference store of the test's own")
    func storeRoundTripsThroughIsolatedPreferences() throws {
        let isolated = try isolatedStore()
        defer { isolated.defaults.removePersistentDomain(forName: isolated.suite) }
        let session = InsightsLayoutSession(store: isolated.store)
        let changed = session.layout.moving(.periodTotals, relativeTo: .apps, after: true).hiding(.words)
        session.commit(changed)
        let reloaded = InsightsLayoutSession(store: isolated.store).layout
        #expect(reloaded == changed)
        #expect(reloaded.hidden == [.words, .wordScale])
    }

    @Test("Undo and Redo step through moves, hides and Reset layout")
    func undoAndRedoCoverEveryChange() throws {
        let isolated = try isolatedStore()
        defer { isolated.defaults.removePersistentDomain(forName: isolated.suite) }
        let session = InsightsLayoutSession(store: isolated.store)
        let original = session.layout
        session.commit(original.hiding(.words))
        #expect(session.canUndo)
        session.undo()
        #expect(session.layout == original)
        #expect(session.canRedo)
        session.redo()
        #expect(session.layout.hidden == [.words, .wordScale])
        session.reset()
        #expect(session.layout.isStandard)
        session.undo()
        #expect(session.layout.hidden == [.words, .wordScale])
        session.redo()
        #expect(session.layout.isStandard)
    }

    @Test("a drag saves its crossings as one step and Escape restores the origin")
    func dragIsOneUndoStepAndCancelRestores() throws {
        let isolated = try isolatedStore()
        defer { isolated.defaults.removePersistentDomain(forName: isolated.suite) }
        let session = InsightsLayoutSession(store: isolated.store)
        let original = session.layout
        session.beginInteraction()
        let moved = original.moving(.periodTotals, relativeTo: .apps, after: true)
        session.commitDuringInteraction(moved)
        let finished = moved.hiding(.words)
        session.commitDuringInteraction(finished)
        #expect(!session.canUndo)
        session.endInteraction(keep: true)
        #expect(session.canUndo)
        session.undo()
        #expect(session.layout == original)
        session.redo()
        #expect(session.layout == finished)

        session.beginInteraction()
        session.commitDuringInteraction(session.layout.hiding(.apps))
        session.endInteraction(keep: false)
        #expect(session.layout == finished)
    }

    @Test("a lone half-width card takes the whole row")
    func loneHalfWidthCardTakesWholeRow() async throws {
        let hidden = Set(InsightsCard.allCases.filter { $0 != .typingSuggestions })
        let isolated = try isolatedStore(InsightsCardLayout(hidden: hidden))
        defer { isolated.defaults.removePersistentDomain(forName: isolated.suite) }
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        let probe = RenderedViewProbe(page(store: isolated.store, pasteboard: pasteboard),
                                      width: 1000 * TranscriberTheme.zoom.factor,
                                      height: 1800 * TranscriberTheme.zoom.factor)
        defer { probe.close() }
        await probe.settle(16)
        let card = try #require(probe.node(label: InsightsCopy.CardEditing.cardLabel(InsightsCard.typingSuggestions.title))).frame
        let expected = InsightsPageLogic.column(detailWidth: 1000 * TranscriberTheme.zoom.factor).content
        #expect(abs(card.width - expected) <= 2, "card \(card.width), row \(expected)")
    }

    @Test("a lone card shares the whole row in three columns")
    func loneCardSharesWholeRowInThreeColumns() async throws {
        let hidden = Set(InsightsCard.allCases.filter { $0 != .typingSuggestions })
        let isolated = try isolatedStore(InsightsCardLayout(hidden: hidden))
        defer { isolated.defaults.removePersistentDomain(forName: isolated.suite) }
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        let probe = RenderedViewProbe(page(store: isolated.store, pasteboard: pasteboard),
                                      width: 1920 * TranscriberTheme.zoom.factor,
                                      height: 1800 * TranscriberTheme.zoom.factor)
        defer { probe.close() }
        await probe.settle(16)
        let card = try #require(probe.node(label: InsightsCopy.CardEditing.cardLabel(InsightsCard.typingSuggestions.title))).frame
        let expected = InsightsPageLogic.column(detailWidth: 1920 * TranscriberTheme.zoom.factor).content
        #expect(abs(card.width - expected) <= 2, "card \(card.width), row \(expected)")
    }

    @Test("a card hides on the page and the Cards rows in Actions bring it back")
    func pageHideAndCardsMenuRestore() async throws {
        let isolated = try isolatedStore()
        defer { isolated.defaults.removePersistentDomain(forName: isolated.suite) }
        defer { TranscriberMenuPanelHost.shared.close(notify: false) }
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        let probe = RenderedViewProbe(page(store: isolated.store, pasteboard: pasteboard),
                                      width: 1200 * TranscriberTheme.zoom.factor,
                                      height: 2400 * TranscriberTheme.zoom.factor)
        defer { probe.close() }
        await probe.settle(16)

        try #require(probe.node(label: InsightsCopy.CardEditing.reorderLabel(InsightsCard.periodTotals.title))).focus()
        await probe.settle()
        #expect(try #require(probe.node(label: InsightsCopy.CardEditing.hideLabel(InsightsCard.periodTotals.title))).press())
        await probe.settle()
        #expect(isolated.store.load().hidden.contains(.periodTotals))
        #expect(probe.node(label: InsightsCopy.CardEditing.cardLabel(InsightsCard.periodTotals.title)) == nil)
        #expect(probe.strings.contains { $0.contains(InsightsCopy.CardEditing.hiddenCard(InsightsCard.periodTotals.title)) })

        // Cards stands in Actions now, so the restore goes through the panel's card rows.
        let actions = try #require(probe.nodes.first {
            ($0.label ?? "").hasPrefix("Actions") && $0.role == NSAccessibility.Role.button.rawValue
        })
        #expect(actions.press())
        await probe.settle()
        func cardRow() -> RenderedAccessibilityNode? {
            probe.nodes.first {
                ($0.label ?? "").contains("Period totals") && $0.role == NSAccessibility.Role.button.rawValue
            }
        }
        if cardRow() == nil {
            // The row stands past the panel's first screen, so filter the panel by its name.
            let keyCodes: [Character: UInt16] = ["a": 0, "d": 2, "e": 14, "i": 34, "l": 37, "o": 31,
                                                 "p": 35, "r": 15, "s": 1, "t": 17, " ": 49]
            for character in "Period totals" {
                for type in [NSEvent.EventType.keyDown, .keyUp] {
                    let event = try #require(NSEvent.keyEvent(
                        with: type, location: .zero, modifierFlags: [],
                        timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: probe.window.windowNumber,
                        context: nil, characters: String(character), charactersIgnoringModifiers: String(character),
                        isARepeat: false, keyCode: keyCodes[character] ?? 0))
                    probe.window.sendEvent(event)
                }
            }
            await probe.settle()
        }
        #expect(try #require(cardRow()).press())
        await probe.settle()
        #expect(!isolated.store.load().hidden.contains(.periodTotals))
    }

    // The grip draws faintly at rest and clears on hover or focus. Hide draws only then. Both
    // stay with VoiceOver and the keyboard, and the drawn grip takes no press at rest.
    @Test("a resting card draws its grip faintly, keeps Hide for hover, and both stay reachable")
    func restingControlsStayReachable() async throws {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/insights-card-editing.swift")
        let source = try String(contentsOf: url, encoding: .utf8)
        #expect(source.contains("opacity(showsControls ? 1 : TranscriberTheme.opacityLight)"),
                "the grip does not draw faintly at rest")
        #expect(source.contains("base: .transcriber(.secondary), isVisible: showsControls"),
                "Hide no longer waits for hover or focus")
        #expect(source.contains(".allowsHitTesting(showsControls)"),
                "the resting grip takes presses that belong to the card")
        // The drop mark takes the neutral accent, never a chart colour.
        #expect(source.contains(".fill(TranscriberTheme.accentText)"))
        #expect(!source.contains("chartCategory"))
        let isolated = try isolatedStore()
        defer { isolated.defaults.removePersistentDomain(forName: isolated.suite) }
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        let probe = RenderedViewProbe(page(store: isolated.store, pasteboard: pasteboard),
                                      width: 1200 * TranscriberTheme.zoom.factor,
                                      height: 2400 * TranscriberTheme.zoom.factor)
        defer { probe.close() }
        await probe.settle(16)
        var cards = 0
        for card in InsightsCard.allCases where probe.node(label: InsightsCopy.CardEditing.cardLabel(card.title)) != nil {
            cards += 1
            #expect(probe.node(label: InsightsCopy.CardEditing.reorderLabel(card.title)) != nil, "no grip on \(card.title)")
            #expect(probe.node(label: InsightsCopy.CardEditing.hideLabel(card.title)) != nil, "no Hide on \(card.title)")
        }
        #expect(cards > 3, "the page drew \(cards) cards")

        // Hide works on a card nothing has touched yet.
        #expect(try #require(probe.node(label: InsightsCopy.CardEditing.hideLabel(InsightsCard.dailyActivity.title))).press())
        await probe.settle()
        #expect(isolated.store.load().hidden.contains(.dailyActivity))
    }

    // Cards stands in the page bar beside the range and the exports. It opens the panel with
    // the toggles and history. The same entries stay in Actions.
    @Test("Cards stands in the page bar and opens its panel with toggles, undo, redo and reset")
    func cardsButtonStandsInThePageBar() async throws {
        let isolated = try isolatedStore()
        defer { isolated.defaults.removePersistentDomain(forName: isolated.suite) }
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        let probe = RenderedViewProbe(page(store: isolated.store, pasteboard: pasteboard),
                                      width: 1120 * TranscriberTheme.zoom.factor,
                                      height: 1200 * TranscriberTheme.zoom.factor)
        defer { probe.close() }
        await probe.settle(16)
        let cards = try #require(probe.node(label: InsightsCopy.CardEditing.cards), "no Cards button in \(probe.strings)")
        #expect(cards.role == NSAccessibility.Role.button.rawValue)
        #expect(cards.press())
        await probe.settle()
        let texts = probe.strings
        #expect(texts.contains(InsightsCopy.CardEditing.reset), "\(texts)")
        #expect(texts.contains(InsightsCopy.CardEditing.undo), "\(texts)")
        #expect(texts.contains(InsightsCopy.CardEditing.redo), "\(texts)")
        #expect(texts.contains { $0.contains("Daily activity") }, "\(texts)")
        #expect(texts.contains { $0.contains("of \(InsightsCard.allCases.count)") }, "\(texts)")

        // The page holds the same words as card headings and bar history buttons, so the
        // panel controls are picked by their identifiers.
        // A switch in the panel hides its card on the page at once, and Undo brings it back.
        let row = try #require(probe.nodes.first { $0.identifier == "insights-card-panel-\(InsightsCard.words.rawValue)" },
                               "no panel row for Most-used words in \(texts)")
        #expect(row.press())
        await probe.settle()
        #expect(isolated.store.load().hidden.contains(.words))
        let undo = try #require(probe.nodes.first { $0.identifier == "insights.cards.\(InsightsCopy.CardEditing.undo.lowercased())" },
                                "no Undo in \(probe.strings)")
        #expect(undo.press())
        await probe.settle()
        #expect(!isolated.store.load().hidden.contains(.words))
    }

    @Test("the close cross closes the Cards panel")
    func cardsPanelCrossCloses() async throws {
        let isolated = try isolatedStore()
        defer { isolated.defaults.removePersistentDomain(forName: isolated.suite) }
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        let probe = RenderedViewProbe(page(store: isolated.store, pasteboard: pasteboard),
                                      width: 1120 * TranscriberTheme.zoom.factor,
                                      height: 1200 * TranscriberTheme.zoom.factor)
        defer { probe.close() }
        await probe.settle(16)
        try await openCardsPanel(probe)
        let close = try #require(probe.nodes.first { $0.identifier == "insights.cards.close" }, "no close cross in \(probe.strings)")
        #expect(close.press())
        await probe.settle(24, milliseconds: 25)
        #expect(!cardsPanelIsOpen(probe), "the close cross left the Cards panel open")
    }

    @Test("Escape closes the Cards panel")
    func cardsPanelEscapeCloses() async throws {
        let isolated = try isolatedStore()
        defer { isolated.defaults.removePersistentDomain(forName: isolated.suite) }
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        let probe = RenderedViewProbe(page(store: isolated.store, pasteboard: pasteboard),
                                      width: 1120 * TranscriberTheme.zoom.factor,
                                      height: 1200 * TranscriberTheme.zoom.factor)
        defer { probe.close() }
        await probe.settle(16)
        TranscriberHeadlessPresentationOrderInTransparent(probe.window)
        try await openCardsPanel(probe)
        let escape = try #require(NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: probe.window.windowNumber,
            context: nil, characters: "\u{1b}", charactersIgnoringModifiers: "\u{1b}",
            isARepeat: false, keyCode: 53))
        NSApp.sendEvent(escape)
        await probe.settle(4, milliseconds: 25)
        if cardsPanelIsOpen(probe) { probe.window.sendEvent(escape) }
        await probe.settle(24, milliseconds: 25)
        #expect(!cardsPanelIsOpen(probe), "Escape left the Cards panel open")
    }

    @Test("a click beside the Cards panel closes it")
    func cardsPanelBesideClickCloses() async throws {
        let isolated = try isolatedStore()
        defer { isolated.defaults.removePersistentDomain(forName: isolated.suite) }
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        let probe = RenderedViewProbe(page(store: isolated.store, pasteboard: pasteboard),
                                      width: 1120 * TranscriberTheme.zoom.factor,
                                      height: 1200 * TranscriberTheme.zoom.factor)
        defer { probe.close() }
        await probe.settle(16)
        TranscriberHeadlessPresentationOrderInTransparent(probe.window)
        try await openCardsPanel(probe)
        let point = NSPoint(x: 40, y: probe.window.contentView?.bounds.midY ?? 300)
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            probe.window.sendEvent(try #require(NSEvent.mouseEvent(
                with: type, location: point, modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: probe.window.windowNumber,
                context: nil, eventNumber: 0, clickCount: 1, pressure: 1)))
        }
        await probe.settle(24, milliseconds: 25)
        #expect(!cardsPanelIsOpen(probe), "a click beside the Cards panel left it open")
    }

    private func openCardsPanel<Content: View>(_ probe: RenderedViewProbe<Content>) async throws {
        let cards = try #require(probe.node(label: InsightsCopy.CardEditing.cards), "no Cards button in \(probe.strings)")
        #expect(cards.press())
        await probe.settle(16)
        #expect(cardsPanelIsOpen(probe), "the Cards panel did not open")
    }

    private func cardsPanelIsOpen<Content: View>(_ probe: RenderedViewProbe<Content>) -> Bool {
        probe.nodes.contains { $0.identifier == "insights-card-panel-\(InsightsCard.words.rawValue)" }
    }

    @Test("arrow keys move a focused card without taking chart keys")
    func arrowKeysMoveFocusedCard() async throws {
        let isolated = try isolatedStore()
        defer { isolated.defaults.removePersistentDomain(forName: isolated.suite) }
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        let probe = RenderedViewProbe(page(store: isolated.store, pasteboard: pasteboard),
                                      width: 1200 * TranscriberTheme.zoom.factor,
                                      height: 2400 * TranscriberTheme.zoom.factor)
        defer { probe.close() }
        await probe.settle(16)
        let card = try #require(probe.node(label: InsightsCopy.CardEditing.reorderLabel(InsightsCard.dailyActivity.title)))
        card.focus()
        await probe.settle()
        #expect(probe.node(label: InsightsCopy.CardEditing.reorderLabel(InsightsCard.dailyActivity.title))?.isFocused == true)
        let before = isolated.store.load().order.firstIndex(of: .dailyActivity)!
        for type in [NSEvent.EventType.keyDown, .keyUp] {
            let event = try #require(NSEvent.keyEvent(
                with: type, location: .zero, modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: probe.window.windowNumber,
                context: nil, characters: "\u{F701}", charactersIgnoringModifiers: "\u{F701}",
                isARepeat: false, keyCode: 125))
            probe.window.sendEvent(event)
        }
        await probe.settle()
        let after = isolated.store.load().order.firstIndex(of: .dailyActivity)!
        #expect(after > before)
    }

    @Test("VoiceOver has the same move and hide actions as the card menu")
    func voiceOverActionsMatchCardMenu() throws {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/insights-card-editing.swift")
        let source = try String(contentsOf: url, encoding: .utf8)
        let copy = try String(contentsOf: url.deletingLastPathComponent().appendingPathComponent("insights-copy.swift"),
                              encoding: .utf8)
        #expect(source.contains(".accessibilityAction(named: InsightsCopy.CardEditing.moveEarlier)"))
        #expect(source.contains(".accessibilityAction(named: InsightsCopy.CardEditing.moveLater)"))
        #expect(source.contains(".accessibilityAction(named: InsightsCopy.CardEditing.hide)"))
        #expect(copy.contains("Move earlier"))
        #expect(copy.contains("Move later"))
        #expect(copy.contains("Hide"))

        var layout = InsightsCardLayout()
        let sections = InsightsCardEditing.cardSections(layout: layout, card: .words, move: { card, offset in
            layout = layout.moving(card, by: offset)
        }, hide: { card in
            layout = layout.hiding(card)
        })
        #expect(sections[0].actions[0].isEnabled)
        sections[0].actions[0].perform()
        #expect(layout.order.firstIndex(of: .words) == 9)
        sections[1].actions[0].perform()
        #expect(layout.hidden == [.words, .wordScale])
    }

    @Test("drag offset and pointer hover stay outside the card run counter")
    func dragAndHoverDoNotRunCards() async throws {
        let isolated = try isolatedStore()
        defer { isolated.defaults.removePersistentDomain(forName: isolated.suite) }
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        let scope = UUID().uuidString
        let drag = InsightsDragRestingState(
            card: .dailyActivity,
            offset: CGSize(width: 120, height: 80),
            target: InsightsDropTarget(card: .streak, after: true, horizontal: true)
        )
        let probe = RenderedViewProbe(
            page(store: isolated.store, pasteboard: pasteboard,
                 restingCardHover: .dailyActivity, restingDrag: drag, counterScope: scope),
            width: 1200 * TranscriberTheme.zoom.factor,
            height: 2400 * TranscriberTheme.zoom.factor
        )
        defer { probe.close() }
        await probe.settle(16)
        let before = PerformanceCounters.value(.insightsCardRuns, scope: scope)
        #expect(before > 0)
        await probe.settle(16)
        #expect(PerformanceCounters.value(.insightsCardRuns, scope: scope) == before)
    }

    private func editableFields(in probe: RenderedViewProbe<some View>) -> [NSTextField] {
        func all(_ view: NSView) -> [NSTextField] {
            ((view as? NSTextField).map { $0.isEditable ? [$0] : [] } ?? []) + view.subviews.flatMap(all)
        }
        guard let root = probe.window.contentView else { return [] }
        return all(root)
    }

    @Test("Undo in the hidden-card toast shows that card and keeps a later move")
    func hideToastUndoRestoresThatCardOnly() async throws {
        let isolated = try isolatedStore()
        defer { isolated.defaults.removePersistentDomain(forName: isolated.suite) }
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        let previousToastSeconds = InsightsPageMetrics.toastSeconds
        InsightsPageMetrics.toastSeconds = 30
        defer { InsightsPageMetrics.toastSeconds = previousToastSeconds }
        let probe = RenderedViewProbe(page(store: isolated.store, pasteboard: pasteboard),
                                      width: 1200 * TranscriberTheme.zoom.factor,
                                      height: 2400 * TranscriberTheme.zoom.factor)
        defer { probe.close() }
        await probe.settle(16)

        let hidden = InsightsCard.apps
        let moved = InsightsCard.meetingTypes
        try #require(probe.node(label: InsightsCopy.CardEditing.reorderLabel(hidden.title))).focus()
        await probe.settle()
        #expect(try #require(probe.node(label: InsightsCopy.CardEditing.hideLabel(hidden.title))).press())
        await probe.settle()
        #expect(isolated.store.load().hidden.contains(hidden))
        let before = try #require(isolated.store.load().order.firstIndex(of: moved))
        try #require(probe.node(label: InsightsCopy.CardEditing.reorderLabel(moved.title))).focus()
        await probe.settle()
        for type in [NSEvent.EventType.keyDown, .keyUp] {
            let event = try #require(NSEvent.keyEvent(
                with: type, location: .zero, modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: probe.window.windowNumber,
                context: nil, characters: "\u{F701}", charactersIgnoringModifiers: "\u{F701}",
                isARepeat: false, keyCode: 125))
            probe.window.sendEvent(event)
        }
        await probe.settle()
        let after = try #require(isolated.store.load().order.firstIndex(of: moved))
        #expect(after != before)
        let undo = try #require(probe.node(label: InsightsCopy.CardEditing.undo), "no toast Undo in \(probe.strings)")
        #expect(undo.press())
        await probe.settle()
        let settled = isolated.store.load()
        #expect(!settled.hidden.contains(hidden))
        #expect(settled.order.firstIndex(of: moved) == after)
    }

    @Test("Escape closes the Cards panel from a row instead of leaving the page")
    func escapeClosesCardsPanelFromRow() async throws {
        let isolated = try isolatedStore()
        defer { isolated.defaults.removePersistentDomain(forName: isolated.suite) }
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        var backs = 0
        let probe = RenderedViewProbe(
            page(store: isolated.store, pasteboard: pasteboard, onBack: { backs += 1 }),
            width: 1200 * TranscriberTheme.zoom.factor,
            height: 2400 * TranscriberTheme.zoom.factor)
        defer { probe.close() }
        await probe.settle(16)
        #expect(try #require(probe.node(label: InsightsCopy.CardEditing.cards)).press())
        await probe.settle()
        let search = try #require(editableFields(in: probe).first, "no Cards search field")
        #expect(probe.window.makeFirstResponder(search))
        await probe.settle(4)
        let row = try #require(probe.nodes.first { $0.identifier == "insights-card-panel-\(InsightsCard.words.rawValue)" })
        #expect(row.press())
        await probe.settle()
        #expect(probe.nodes.contains { $0.identifier == "insights.cards.panel" })
        let sink = FocusSinkView(frame: .zero)
        probe.window.contentView?.addSubview(sink)
        #expect(probe.window.makeFirstResponder(sink))
        await probe.settle(4)
        #expect(TranscriberKeyRouting.focus(of: probe.window.firstResponder) == .none)
        for type in [NSEvent.EventType.keyDown, .keyUp] {
            let event = try #require(NSEvent.keyEvent(
                with: type, location: .zero, modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: probe.window.windowNumber,
                context: nil, characters: "\u{1B}", charactersIgnoringModifiers: "\u{1B}",
                isARepeat: false, keyCode: 53))
            NSApp.sendEvent(event)
        }
        await probe.settle()
        #expect(backs == 0)
        #expect(!probe.nodes.contains { $0.identifier == "insights.cards.panel" })
    }

    @Test("all hidden cards leave one message with the Cards action")
    func allHiddenLeavesMessageAndCardsAction() async throws {
        let isolated = try isolatedStore(InsightsCardLayout(hidden: Set(InsightsCard.allCases)))
        defer { isolated.defaults.removePersistentDomain(forName: isolated.suite) }
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        let probe = RenderedViewProbe(page(store: isolated.store, pasteboard: pasteboard),
                                      width: 1000 * TranscriberTheme.zoom.factor,
                                      height: 1000 * TranscriberTheme.zoom.factor)
        defer { probe.close() }
        await probe.settle(16)
        #expect(probe.strings.contains(InsightsCopy.Page.allCardsHidden))
        #expect(probe.nodes.contains { $0.label == InsightsCopy.CardEditing.cards })
        #expect(probe.strings.contains { $0.hasPrefix(InsightsCopy.Page.overview) })
    }

    // Fails when a tight breakdown card drops its share meter again, so the same row at a
    // narrower width loses the figure its wide twin shows.
    @Test("a ranked row keeps its meter and a fixed title column at every width")
    func rankedRowKeepsItsMeter() throws {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/insights-view.swift")
        let source = try String(contentsOf: url, encoding: .utf8)
        let row = try #require(source.components(separatedBy: "private func rankedRow").last?
            .components(separatedBy: "private func emptyBreakdown").first)
        #expect(row.contains(".tintedMeter(row.fraction, color: color"))
        #expect(!row.contains("tight || isClose ? []"))
        #expect(row.contains("titleWidth ?? InsightsPageMetrics.rowLabelWidth"))
    }

    // Fails when the all-hidden block loses its glyph again or stands at a fixed height
    // near the top instead of centred in the page's free height.
    @Test("the all-hidden block draws its glyph centred in the free height")
    func allHiddenBlockCentresInFreeHeight() throws {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/insights-view.swift")
        let source = try String(contentsOf: url, encoding: .utf8)
        let empty = try #require(source.components(separatedBy: "private func emptyCardState").last?
            .components(separatedBy: "private func card(for section").first)
        #expect(empty.contains("symbol: \"rectangle.on.rectangle\""))
        #expect(empty.contains("TranscriberEmptyPlacementLogic.centre"))
        #expect(empty.contains("inputs.freeHeight"))
        #expect(!empty.contains("symbol: \"cards\""))
        #expect(!empty.contains("InsightsPageMetrics.errorHeight"))
    }
}

@MainActor
private final class FocusSinkView: NSView {
    override var acceptsFirstResponder: Bool { true }
}
