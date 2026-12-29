// ───────────────────────────────────────────────────────────────
// MODULE: Dictionary Page Model
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// What the Dictionary works out once per change of the words or of the correction record, so a
// keystroke or a step of a window resize only filters what is already built.
// MARK: - 1. IMPORTS
import SwiftUI
import TranscriberCore

// MARK: - 2. INDEX
struct DictionaryPageIndex {
    let words: [CustomWord]
    let groups: [DictionaryGroup]
    /// The folded search text of each group, in the order of `groups`.
    let searchTexts: [String]
    /// The tags of each group, in the order of `groups`.
    let groupTags: [[String]]
    /// The group of every stored entry, so a selection by an entry id survives a regrouping.
    let groupByEntry: [UUID: Int]
    let categoryCounts: [DictionaryCategoryCount]
    let tagCounts: [DictionaryTagCount]

    init(words: [CustomWord]) {
        self.words = words
        groups = DictionaryGroups.make(words)
        searchTexts = groups.map(DictionaryGroups.searchText)
        groupTags = groups.map(\.tags)
        var byEntry: [UUID: Int] = [:]
        for (index, group) in groups.enumerated() {
            for entry in group.entries { byEntry[entry.id] = index }
        }
        groupByEntry = byEntry
        categoryCounts = DictionaryGroups.categoryCounts(groups)
        tagCounts = DictionaryBrowser.tagCounts(in: words)
    }

    func group(holding entry: UUID?) -> DictionaryGroup? {
        entry.flatMap { groupByEntry[$0] }.map { groups[$0] }
    }

    /// Where a group stands in `groups`, for the row values kept beside it.
    func position(of group: DictionaryGroup) -> Int? {
        groupByEntry[group.id]
    }
}

// MARK: - 3. MODEL
@MainActor
@Observable
final class DictionaryPageModel {
    private(set) var summary = DictionaryCorrectionSummary()
    private(set) var sentences: [DictionarySentence] = []
    /// The entries `sentences` belong to, so another word never shows them.
    private(set) var sentenceIDs: Set<UUID> = []

    @ObservationIgnored private var cachedIndex: DictionaryPageIndex?
    @ObservationIgnored private var cachedOrder: (sort: DictionaryGroupSort, tallies: Int, groups: [DictionaryGroup], texts: [String])?
    @ObservationIgnored private var tallyStamp = 0
    @ObservationIgnored private var cachedCounts: [UUID: Int] = [:]
    @ObservationIgnored private var cachedMeasure: (scale: CGFloat, tallies: Int, value: DictionaryColumns.Measured)?
    @ObservationIgnored private var cachedTagWidths: (scale: CGFloat, words: [CustomWord], widths: [[CGFloat]], overflow: CGFloat)?

    func index(of words: [CustomWord]) -> DictionaryPageIndex {
        if let cachedIndex, cachedIndex.words == words { return cachedIndex }
        let built = DictionaryPageIndex(words: words)
        cachedIndex = built
        cachedOrder = nil
        cachedMeasure = nil
        return built
    }

    var counts: [UUID: Int] {
        // Reading the summary keeps the view observing it.
        _ = summary
        return cachedCounts
    }

    /// The groups the search and filters leave, in the order of the sort.
    func shown(_ index: DictionaryPageIndex, query: DictionaryQuery, category: DictionaryCategoryFilter,
               sort: DictionaryGroupSort) -> [DictionaryGroup] {
        let counts = counts
        if cachedOrder?.sort != sort || cachedOrder?.tallies != tallyStamp {
            let ordered = DictionaryGroups.sorted(index.groups, by: sort, counts: counts)
            let texts = ordered.map { group in
                index.groupByEntry[group.id].map { index.searchTexts[$0] } ?? ""
            }
            cachedOrder = (sort, tallyStamp, ordered, texts)
        }
        guard let order = cachedOrder else { return [] }
        let needle = DictionaryBrowser.foldedKey(query.search.trimmingCharacters(in: .whitespacesAndNewlines))
        let resolved = query.resolved(against: index.words)
        return order.groups.indices.compactMap { position in
            DictionaryGroups.matches(order.groups[position], searchText: order.texts[position], needle: needle,
                                     query: resolved, category: category) ? order.groups[position] : nil
        }
    }

    /// The corrections of every stored word, for the foot of the list.
    func total(of index: DictionaryPageIndex) -> Int {
        let counts = counts
        return index.words.reduce(0) { $0 + (counts[$1.id] ?? 0) }
    }

    func lastUsed(_ group: DictionaryGroup) -> Date? {
        group.entries.compactMap { summary.tallies[$0.id]?.lastUsed }.max()
    }

    /// The widest cell of each measured column over every word, never only the shown ones, so a
    /// search does not move a column.
    func measured(_ index: DictionaryPageIndex, scale: CGFloat) -> DictionaryColumns.Measured {
        let counts = counts
        if let cachedMeasure, cachedMeasure.scale == scale, cachedMeasure.tallies == tallyStamp {
            return cachedMeasure.value
        }
        let tagData = tagWidths(of: index, scale: scale)
        // The least Tags width that still shows a chip: the widest first chip of any word, plus
        // the count where a word holds more tags than that one chip.
        let tagsMinimum = tagData.widths.compactMap { chips -> CGFloat? in
            guard let first = chips.first else { return nil }
            return first + (chips.count > 1 ? TranscriberTheme.spacing4 + tagData.overflow : 0)
        }.max() ?? 0
        // A word row draws no cell inset, only the gap between columns, so a column that gives
        // way on a narrow page is measured without one.
        let undrawn = 2 * rem(TranscriberInlineTableMetrics.cellInset)
        let value = DictionaryColumns.Measured(
            word: TranscriberTableMeasurement.preferredWidth(
                header: DictionaryGroupSortKey.word.title, values: index.groups.map(\.word),
                cellSize: TranscriberListMetrics.titleSize, cellWeight: .medium, sortable: true),
            category: TranscriberTableMeasurement.preferredWidth(
                header: DictionaryGroupSortKey.category.title,
                values: CustomWordCategory.allCases.map(\.title) + [DictionaryPageCopy.noCategory],
                cellSize: TranscriberListMetrics.titleSize, sortable: true) - undrawn,
            tags: tagData.widths.map {
                DictionaryColumns.tagsFullWidth(chipWidths: $0, spacing: TranscriberTheme.spacing4)
            }.max() ?? 0,
            tagsMinimum: tagsMinimum,
            heard: TranscriberTableMeasurement.preferredWidth(
                header: DictionaryGroupSortKey.heard.title, values: index.groups.map(\.heardText),
                cellSize: TranscriberListMetrics.titleSize, sortable: true) - undrawn,
            corrections: TranscriberTableMeasurement.preferredWidth(
                header: DictionaryGroupSortKey.corrections.title,
                values: index.groups.map { "\(DictionaryGroups.count(of: $0, in: counts))" },
                cellSize: TranscriberListMetrics.titleSize, sortable: true))
        cachedMeasure = (scale, tallyStamp, value)
        return value
    }

    /// The width of every tag chip of every group and of the overflow count, set in type once
    /// per change of the words and of the zoom, so a drawn row only adds the widths up.
    func tagWidths(of index: DictionaryPageIndex, scale: CGFloat) -> (widths: [[CGFloat]], overflow: CGFloat) {
        if let cachedTagWidths, cachedTagWidths.scale == scale, cachedTagWidths.words == index.words {
            return (cachedTagWidths.widths, cachedTagWidths.overflow)
        }
        let widths = index.groupTags.map { tags in tags.map(DictionaryColumns.tagChipWidth) }
        let overflow = DictionaryColumns.tagOverflowWidth()
        cachedTagWidths = (scale, index.words, widths, overflow)
        return (widths, overflow)
    }

    func apply(_ summary: DictionaryCorrectionSummary) {
        tallyStamp &+= 1
        cachedCounts = summary.tallies.mapValues(\.count)
        self.summary = summary
    }

    func loadSummary(databaseURL: URL) async {
        let loaded = await Task.detached(priority: .userInitiated) {
            try? DictationStore(databaseURL: databaseURL, readOnly: true).dictionaryCorrectionSummary()
        }.value
        guard !Task.isCancelled, let loaded, loaded != summary else { return }
        apply(loaded)
    }

    func loadSentences(of ids: Set<UUID>, databaseURL: URL) async {
        let wanted = Array(ids)
        let loaded = await Task.detached(priority: .userInitiated) {
            (try? DictationStore(databaseURL: databaseURL, readOnly: true).dictionarySentences(wordIDs: wanted)) ?? []
        }.value
        guard !Task.isCancelled else { return }
        sentences = loaded
        sentenceIDs = ids
    }
}
