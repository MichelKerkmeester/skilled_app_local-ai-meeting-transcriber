// ───────────────────────────────────────────────────────────────
// MODULE: Insights Layout
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI

// MARK: - 1. INSIGHTS CARD
/// One card the Insights page can draw. Only the stable name is stored, so figures and local
/// content never enter the layout preference.
enum InsightsCard: String, CaseIterable, Codable, Hashable, Sendable {
    case periodTotals
    case dailyActivity
    case ranking
    case streak
    case wordScale
    case apps
    case meetingTypes
    case models
    case typingSuggestions
    case achievements
    case words
    case allTimeTotals
    case curiosities

    var title: String {
        switch self {
        case .periodTotals: return "Period totals"
        case .dailyActivity: return "Daily activity"
        case .ranking: return "Who you meet with"
        case .wordScale: return "Words per day"
        case .streak: return "Dictation streaks"
        case .apps: return "Dictations by app"
        case .meetingTypes: return "Meetings by type"
        case .models: return "Dictations by model"
        case .typingSuggestions: return "Typing suggestions"
        case .achievements: return "Achievements"
        case .words: return "Most-used words"
        case .allTimeTotals: return "All time totals"
        case .curiosities: return "Curiosities"
        }
    }

    /// The shared action panel reads stored symbol names and translates them to the same glyph family.
    var actionSymbol: String {
        switch self {
        case .periodTotals: return "chart.bar"
        case .dailyActivity: return "chart.line.uptrend.xyaxis"
        case .ranking: return "person.2"
        case .wordScale: return "calendar"
        case .streak: return "flame"
        case .apps: return "macwindow"
        case .meetingTypes: return "person.wave.2"
        case .models: return "cpu"
        case .typingSuggestions: return "text.cursor"
        case .achievements: return "star"
        case .words: return "textformat"
        case .allTimeTotals: return "clock"
        case .curiosities: return "questionmark.circle"
        }
    }

    /// How many columns this card takes in a row of the given count. Daily activity takes two
    /// of three, so the chart keeps its width beside the ranking. The wide cards take the row.
    func span(columns: Int) -> Int {
        let columns = max(1, columns)
        switch self {
        case .periodTotals, .achievements, .words, .allTimeTotals, .curiosities:
            return columns
        case .dailyActivity:
            return columns == 3 ? 2 : 1
        default:
            return 1
        }
    }
}

// MARK: - 2. INSIGHTS CARD LAYOUT
/// The saved order and the hidden names. Reading reconciles the names with the cards this version
/// knows, so a damaged or older value cannot empty the page and a new card finds its standard place.
struct InsightsCardLayout: Codable, Equatable, Sendable {
    private(set) var order: [InsightsCard]
    private(set) var hidden: Set<InsightsCard>

    /// The cards a person adds from Cards, hidden until then.
    static let addedByHand: Set<InsightsCard> = [.wordScale]

    /// A nil order is the standard one. A card a person adds by hand starts hidden in any
    /// arrangement that does not name it yet, so a saved page shows what it showed before.
    init(order saved: [InsightsCard]? = nil, hidden: Set<InsightsCard> = []) {
        let order = saved ?? InsightsCard.allCases
        let unnamed = Self.addedByHand.filter { saved?.contains($0) != true }
        var resolved: [InsightsCard] = []
        var seen: Set<InsightsCard> = []
        for card in order where seen.insert(card).inserted {
            resolved.append(card)
        }
        // The ranking joins an arrangement saved before it just ahead of the streaks, so no card
        // the person placed moves relative to another.
        if !seen.contains(.ranking), let streak = resolved.firstIndex(of: .streak) {
            resolved.insert(.ranking, at: streak)
            seen.insert(.ranking)
        }
        for card in InsightsCard.allCases where !seen.contains(card) {
            let standardIndex = InsightsCard.allCases.firstIndex(of: card)!
            let following = resolved.enumerated().filter {
                InsightsCard.allCases.firstIndex(of: $0.element)! > standardIndex
            }.min { $0.offset < $1.offset }
            if let following {
                resolved.insert(card, at: following.offset)
            } else {
                let preceding = resolved.enumerated().filter {
                    InsightsCard.allCases.firstIndex(of: $0.element)! < standardIndex
                }.max { $0.offset < $1.offset }
                resolved.insert(card, at: preceding.map { $0.offset + 1 } ?? min(standardIndex, resolved.count))
            }
            seen.insert(card)
        }
        self.order = resolved
        self.hidden = hidden.union(unnamed)
    }

    static let standard = InsightsCardLayout()

    var shown: [InsightsCard] {
        order.filter { !hidden.contains($0) }
    }

    var isStandard: Bool {
        order == InsightsCard.allCases && hidden == Self.addedByHand
    }

    func packedRows(available: Set<InsightsCard>, columns: Int) -> [[InsightsCard]] {
        let visible = order.filter { available.contains($0) && !hidden.contains($0) }
        return Self.packing(visible, columns: columns)
    }

    /// Cards fill their rows in order, each taking its span. A card that does not fit the rest
    /// of the row starts the next one, so no card moves ahead of another. A wide card closes
    /// any row it follows and takes a row alone.
    static func packing(_ cards: [InsightsCard], columns: Int) -> [[InsightsCard]] {
        let columns = max(1, columns)
        var rows: [[InsightsCard]] = []
        var row: [InsightsCard] = []
        var used = 0
        func closeRow() {
            guard !row.isEmpty else { return }
            rows.append(row)
            row = []
            used = 0
        }
        for card in cards {
            let span = card.span(columns: columns)
            if span >= columns {
                closeRow()
                rows.append([card])
                continue
            }
            if used + span > columns { closeRow() }
            row.append(card)
            used += span
            if used == columns { closeRow() }
        }
        closeRow()
        return rows
    }

    func moving(_ card: InsightsCard, relativeTo target: InsightsCard, after: Bool) -> InsightsCardLayout {
        guard card != target, shown.contains(card), shown.contains(target), let source = order.firstIndex(of: card) else {
            return self
        }
        var next = order
        next.remove(at: source)
        guard let destination = next.firstIndex(of: target) else { return self }
        next.insert(card, at: destination + (after ? 1 : 0))
        return InsightsCardLayout(order: next, hidden: hidden)
    }

    func moving(_ card: InsightsCard, by offset: Int) -> InsightsCardLayout {
        let visible = shown
        guard offset != 0, let source = visible.firstIndex(of: card) else { return self }
        let destination = source + offset
        guard visible.indices.contains(destination) else { return self }
        return moving(card, relativeTo: visible[destination], after: offset > 0)
    }

    func hiding(_ card: InsightsCard) -> InsightsCardLayout {
        guard !hidden.contains(card) else { return self }
        var next = self
        next.hidden.insert(card)
        return next
    }

    func showing(_ card: InsightsCard) -> InsightsCardLayout {
        guard hidden.contains(card) else { return self }
        var next = self
        next.hidden.remove(card)
        return next
    }

    func toggling(_ card: InsightsCard) -> InsightsCardLayout {
        hidden.contains(card) ? showing(card) : hiding(card)
    }

    enum CodingKeys: String, CodingKey {
        case order, hidden
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let names = try container.decode([String].self, forKey: .order)
        let hiddenNames = try container.decodeIfPresent([String].self, forKey: .hidden) ?? []
        self.init(order: names.compactMap(InsightsCard.init(rawValue:)),
                  hidden: Set(hiddenNames.compactMap(InsightsCard.init(rawValue:))))
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(order.map(\.rawValue), forKey: .order)
        let hiddenNames = InsightsCard.allCases.filter { hidden.contains($0) }.map(\.rawValue)
        try container.encode(hiddenNames, forKey: .hidden)
    }
}

// MARK: - 3. INSIGHTS LAYOUT STORE
/// One preference holds names alone. A read never repairs the stored value, because only a choice
/// by the person may replace a damaged or older arrangement.
final class InsightsLayoutStore {
    static let preferenceKey = "insightsCardLayout.v1"

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> InsightsCardLayout {
        guard let saved = defaults.string(forKey: Self.preferenceKey) else { return .standard }
        if let data = saved.data(using: .utf8), let decoded = try? JSONDecoder().decode(InsightsCardLayout.self, from: data) {
            return decoded
        }
        let olderOrder = saved.split(separator: ",").compactMap { InsightsCard(rawValue: String($0)) }
        return InsightsCardLayout(order: olderOrder)
    }

    @discardableResult
    func save(_ layout: InsightsCardLayout) -> InsightsCardLayout {
        let resolved = InsightsCardLayout(order: layout.order, hidden: layout.hidden)
        let data = try? JSONEncoder().encode(resolved)
        if let data, let saved = String(data: data, encoding: .utf8) {
            defaults.set(saved, forKey: Self.preferenceKey)
        }
        return resolved
    }
}

// MARK: - 4. INSIGHTS LAYOUT SESSION
/// Applies each choice at once and registers one reverse step with its undo manager.
/// A drag forms one interaction, so its crossings save at once but Undo takes back the whole drag.
@MainActor
final class InsightsLayoutSession: ObservableObject {
    @Published private(set) var layout: InsightsCardLayout

    private let store: InsightsLayoutStore
    private let undoManager: UndoManager
    private var interactionOrigin: InsightsCardLayout?

    init(store: InsightsLayoutStore, undoManager: UndoManager = UndoManager()) {
        self.store = store
        self.undoManager = undoManager
        layout = store.load()
    }

    var isInteracting: Bool { interactionOrigin != nil }
    var canUndo: Bool { interactionOrigin == nil && undoManager.canUndo }
    var canRedo: Bool { interactionOrigin == nil && undoManager.canRedo }

    func detach() {
        undoManager.removeAllActions(withTarget: self)
    }

    func commit(_ next: InsightsCardLayout) {
        guard interactionOrigin == nil else { return }
        restore(next)
    }

    func reset() {
        commit(.standard)
    }

    func undo() {
        guard interactionOrigin == nil else { return }
        undoManager.undo()
    }

    func redo() {
        guard interactionOrigin == nil else { return }
        undoManager.redo()
    }

    func beginInteraction() {
        guard interactionOrigin == nil else { return }
        interactionOrigin = layout
    }

    func commitDuringInteraction(_ next: InsightsCardLayout) {
        guard interactionOrigin != nil else { return }
        apply(next)
    }

    func endInteraction(keep: Bool) {
        guard let origin = interactionOrigin else { return }
        interactionOrigin = nil
        if keep {
            if layout != origin { registerUndo(origin) }
        } else {
            apply(origin)
        }
    }

    private func restore(_ next: InsightsCardLayout) {
        guard next != layout else { return }
        registerUndo(layout)
        apply(next)
    }

    private func registerUndo(_ previous: InsightsCardLayout) {
        undoManager.registerUndo(withTarget: self) { session in
            session.restore(previous)
        }
        undoManager.setActionName("Arrange Insights cards")
    }

    private func apply(_ next: InsightsCardLayout) {
        layout = store.save(next)
    }
}
