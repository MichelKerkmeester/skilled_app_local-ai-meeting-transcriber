// ───────────────────────────────────────────────────────────────
// MODULE: Dictionary List Layout Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

extension DictionaryBrowserTests {
    private static let base = Date(timeIntervalSince1970: 1_800_000_000)

    private static func id(_ index: Int) -> UUID {
        UUID(uuidString: String(format: "00000000-0000-0000-0000-%012d", index))!
    }

    @Test("The Dictionary keys are free in the app menu and distinct")
    func listKeysAvoidTheMenuBar() {
        let menu = AppDelegate().standardMenus().mainMenu
        for shortcut in DictionaryShortcuts.listShortcuts {
            #expect(!shortcut.isOwned(by: menu), "\(shortcut.label) belongs to a menu item")
        }
        #expect(Set(DictionaryShortcuts.listShortcuts).count == DictionaryShortcuts.listShortcuts.count)
        #expect(DictionaryShortcuts.add.label == "⇧⌘N")
        #expect(DictionaryShortcuts.select.label == "⇧⌘↵")
        #expect(DictionaryShortcuts.delete.label == "⌃X")
        #expect(DictionaryShortcuts.exportFile.label == "⌘E")
        #expect(DictionaryShortcuts.exportFile == MeetingDetailShortcuts.export)
        // Select All belongs to the Edit menu; the list's own monitor answers it, so it is drawn
        // as menu-owned and kept out of the keys above.
        #expect(DictionaryShortcuts.selectAll.isOwned(by: menu))
        // The mockup's Command-M is the Window menu's Minimize, so the threshold takes Shift too.
        #expect(TranscriberShortcut("m", .command).isOwned(by: menu))
    }

    @Test("A threshold reads as the band the filter puts it in, and presets match exact values")
    func thresholdBands() {
        #expect(DictionaryThresholdPreset.band(for: 0.85) == .standard)
        #expect(DictionaryThresholdPreset.band(for: 0.92) == .strict)
        #expect(DictionaryThresholdPreset.band(for: 0.78) == .loose)
        #expect(DictionaryThresholdPreset.matches(0.95) == .strict)
        #expect(DictionaryThresholdPreset.matches(0.92) == nil)
        #expect(DictionaryListLogic.bandChip(for: 0.85) == DictionaryPageCopy.Presets.standard)
        #expect(DictionaryListLogic.bandChip(for: 0.78) == DictionaryPageCopy.Presets.loose)
        for preset in DictionaryThresholdPreset.allCases {
            #expect(CustomWord.thresholdRange.contains(preset.value))
            #expect(DictionaryThresholdPreset.band(for: preset.value) == preset)
        }
    }

    @Test("The scope chip names the one filter that is on, or counts them")
    func scopeLabel() {
        let tags = [DictionaryTagCount(tag: "Clients", count: 2)]
        var query = DictionaryQuery()
        query.search = "zor"
        #expect(DictionaryListLogic.scopeLabel(query, tagCounts: tags) == DictionaryPageCopy.List.allWords)
        query.tag = .tag("clients")
        #expect(DictionaryListLogic.scopeLabel(query, tagCounts: tags) == "Clients")
        query.threshold = .loose
        #expect(DictionaryListLogic.scopeLabel(query, tagCounts: tags) == DictionaryPageCopy.List.filterCount(2))
        var stale = DictionaryQuery()
        stale.tag = .tag("Gone")
        #expect(DictionaryListLogic.scopeLabel(stale, tagCounts: tags) == DictionaryPageCopy.List.allWords)
        #expect(DictionaryListLogic.headerCount(visible: 6, total: 6) == "6")
        // The sort has its own chip now, so the filter chip never names it.
        var sorted = DictionaryQuery()
        sorted.sort = .alphabetical
        #expect(DictionaryListLogic.scopeLabel(sorted, tagCounts: tags) == DictionaryPageCopy.List.allWords)
        sorted.tag = .tag("Clients")
        #expect(DictionaryListLogic.scopeLabel(sorted, tagCounts: tags) == "Clients")
        #expect(DictionaryListLogic.searchPlaceholder == "Search words…")
        #expect(DictionaryListLogic.headerCount(visible: 3, total: 35)
                == DictionaryPageCopy.List.ofTotal(visible: 3, total: 35))
    }

    @Test("A search tints the same text in a word and its replacement that the filter matched")
    func searchHighlightFollowsTheFilter() {
        #expect(TranscriberSearchHighlightLogic.terms(in: "   ").isEmpty)
        #expect(TranscriberSearchHighlightLogic.terms(in: " k ") == ["k"])
        var query = DictionaryQuery()
        query.search = " zoe "
        let word = CustomWord(word: "Zoë", replacement: "Zoey Park")
        #expect(DictionaryBrowser.matches(word, query: query))
        let terms = TranscriberSearchHighlightLogic.terms(in: query.search)
        let wordRanges = TranscriberSearchHighlightLogic.ranges(in: word.word, terms: terms)
        #expect(wordRanges.map { String(word.word[$0]) } == ["Zoë"])
        let replacement = word.replacement ?? ""
        #expect(TranscriberSearchHighlightLogic.ranges(in: replacement, terms: terms).map { String(replacement[$0]) } == ["Zoe"])
        let tinted = TranscriberSearchHighlightLogic.attributed(word.word, terms: terms)
        #expect(tinted.runs.contains { $0.backgroundColor == TranscriberTheme.searchHighlight })
    }

    @Test("A click selects one word; Command marks and unmarks; Shift marks the run from the anchor")
    func clickSelection() {
        let order = (1...5).map(Self.id)
        let plain = DictionaryListLogic.clicked(order[2], command: false, shift: false, marked: [order[0]], anchor: order[0], order: order)
        #expect(plain.marked.isEmpty && plain.anchor == order[2])
        let first = DictionaryListLogic.clicked(order[3], command: true, shift: false, marked: [], anchor: order[1], order: order)
        #expect(first.marked == [order[1], order[3]])
        let off = DictionaryListLogic.clicked(order[3], command: true, shift: false, marked: first.marked, anchor: order[3], order: order)
        #expect(off.marked == [order[1]])
        let run = DictionaryListLogic.clicked(order[0], command: false, shift: true, marked: [], anchor: order[2], order: order)
        #expect(run.marked == Set(order[0...2]) && run.anchor == order[2])
    }

    @Test("A cell holding the keyboard takes Return, Escape and Command-K only; the table clears marks before the search")
    func keyOutcomes() {
        #expect(DictionaryListLogic.outcome(for: .activate, cellFocused: true, hasMarked: false, hasQuery: false, hasRows: true) == .commitCell)
        #expect(DictionaryListLogic.outcome(for: .escape, cellFocused: true, hasMarked: false, hasQuery: true, hasRows: true) == .escapeCell)
        #expect(DictionaryListLogic.outcome(for: .moveDown, cellFocused: true, hasMarked: false, hasQuery: false, hasRows: true) == .ignore)
        #expect(DictionaryListLogic.outcome(for: .shortcut(DictionaryShortcuts.actions), cellFocused: true,
                                            hasMarked: false, hasQuery: false, hasRows: true) == .toggleActions)
        #expect(DictionaryListLogic.outcome(for: .shortcut(DictionaryShortcuts.duplicate), cellFocused: true,
                                            hasMarked: false, hasQuery: false, hasRows: true) == .ignore)
        #expect(DictionaryListLogic.outcome(for: .activate, cellFocused: false, hasMarked: false, hasQuery: false, hasRows: true) == .edit)
        #expect(DictionaryListLogic.outcome(for: .activate, cellFocused: false, hasMarked: false, hasQuery: false, hasRows: false) == .ignore)
        // Return with words marked opens Set match instead of editing one and dropping the marks.
        #expect(DictionaryListLogic.outcome(for: .activate, cellFocused: false, hasMarked: true, hasQuery: false, hasRows: true) == .openMatch)
        #expect(DictionaryListLogic.outcome(for: .escape, cellFocused: false, hasMarked: true, hasQuery: true, hasRows: true) == .clearMarked)
        #expect(DictionaryListLogic.outcome(for: .escape, cellFocused: false, hasMarked: false, hasQuery: true, hasRows: true) == .clearQuery)
        #expect(DictionaryListLogic.outcome(for: .shortcut(DictionaryShortcuts.actions), cellFocused: false,
                                            hasMarked: false, hasQuery: false, hasRows: true) == .toggleActions)
        #expect(DictionaryListLogic.outcome(for: .shortcut(DictionaryShortcuts.duplicate), cellFocused: false,
                                            hasMarked: false, hasQuery: false, hasRows: true) == .action(DictionaryShortcuts.duplicate))
    }

    @Test("Shift-Command-Return marks word after word from the keyboard, and Command-A only where no text is selected")
    func keyboardMarking() {
        let order = (1...3).map(Self.id)
        var marked: Set<UUID> = []
        var cursor = order.first
        for _ in 0..<2 {
            let outcome = DictionaryListLogic.outcome(for: .shortcut(DictionaryShortcuts.select), cellFocused: false,
                                                      hasMarked: !marked.isEmpty, hasQuery: false, hasRows: true)
            #expect(outcome == .toggleMark)
            if let current = cursor { marked.insert(current) }
            cursor = TranscriberListSelection.moved(cursor, in: order, by: 1)
        }
        #expect(marked == [order[0], order[1]])
        #expect(DictionaryListLogic.outcome(for: .shortcut(DictionaryShortcuts.select), cellFocused: false,
                                            hasMarked: true, hasQuery: false, hasRows: false) == .ignore)
        #expect(DictionaryListLogic.selectAllApplies(focus: .singleLineField, fieldIsEmpty: true, isEditing: false))
        #expect(DictionaryListLogic.selectAllApplies(focus: .none, fieldIsEmpty: true, isEditing: false))
        #expect(!DictionaryListLogic.selectAllApplies(focus: .singleLineField, fieldIsEmpty: false, isEditing: false))
        #expect(!DictionaryListLogic.selectAllApplies(focus: .singleLineField, fieldIsEmpty: true, isEditing: true))
    }

    @Test("Saving an edit keeps the word's id, date and tags, and an unchanged or empty word stores nothing")
    func editDraft() {
        let original = CustomWord(id: Self.id(1), word: "fenkaru", replacement: "Fen-Karu", addedAt: Self.base, tags: ["Team"])
        var draft = DictionaryEditDraft(editing: original)
        #expect(draft.committed(original: original, now: Self.base) == nil)
        draft.replacement = "  "
        draft.threshold = 0.9
        let saved = draft.committed(original: original, now: Self.base.addingTimeInterval(60))
        #expect(saved?.id == original.id && saved?.addedAt == original.addedAt && saved?.tags == ["Team"])
        #expect(saved?.replacement == nil && saved?.matchingThreshold == 0.9)
        draft.word = " "
        #expect(!draft.canSave && draft.committed(original: original, now: Self.base) == nil)
        let added = DictionaryEditDraft(word: " Zorvane ").committed(original: nil, now: Self.base)
        #expect(added?.word == "Zorvane" && added?.replacement == nil && added?.matchingThreshold == 0.85)
    }

    @Test("A bulk threshold is clamped and a duplicate lands after its original with a new id")
    func bulkThresholdAndDuplicate() {
        let words = [
            CustomWord(id: Self.id(1), word: "quillet", replacement: "Quillet", addedAt: Self.base, tags: ["Product"]),
            CustomWord(id: Self.id(2), word: "Telodo", replacement: nil, matchingThreshold: 0.78, addedAt: Self.base),
        ]
        let set = DictionaryEdits.setting(threshold: 0.5, for: [Self.id(2)], in: words)
        #expect(set[1].matchingThreshold == CustomWord.thresholdRange.lowerBound && set[0] == words[0])
        let now = Self.base.addingTimeInterval(120)
        let result = DictionaryEdits.duplicating(id: Self.id(1), in: words, now: now)
        #expect(result?.words.count == 3 && result?.words[1].id == result?.copyID)
        #expect(result?.copyID != Self.id(1) && result?.words[1].word == "quillet" && result?.words[1].tags == ["Product"])
        #expect(result?.words[1].addedAt == now)
        #expect(DictionaryEdits.duplicating(id: Self.id(9), in: words, now: now) == nil)
        // A row now shows three tags before it counts the rest.
        let chips = DictionaryListLogic.tagChips(["A", "B", "C", "D"])
        #expect(chips.shown == ["A", "B", "C"] && chips.overflow == 1)
        #expect(DictionaryListLogic.tagChips(["A", "B", "C"]).overflow == 0)
    }

    @Test("The tag pages keep every id unique, whatever the tags are named")
    func tagPageIDsStayUnique() {
        // Tags named after the fixed choices once took their ids, so the arrows stuck and
        // Return ran the fixed choice.
        let tags = ["all", "untagged", "new", "any", "create", "named-all", "Product"]
        let filter = DictionaryActionIDs.tagFilterPage(tags: tags)
        #expect(Set(filter).count == filter.count)
        #expect(filter.prefix(2) == [DictionaryActionIDs.tagFilterAll, DictionaryActionIDs.tagFilterUntagged])
        let add = DictionaryActionIDs.addTagPage(tags: tags)
        #expect(Set(add).count == add.count && add.last == DictionaryActionIDs.newTag)
        let remove = tags.map(DictionaryActionIDs.removeTag)
        #expect(Set(remove).count == remove.count)
        #expect(DictionaryActionIDs.addTagPage(tags: []) == [DictionaryActionIDs.newTag])
    }

    @Test("The tags panel has one glyph column: the ticks, with the plus of Add tag under them")
    @MainActor
    func tagsPanelOneGlyphColumn() throws {
        let word = CustomWord(word: "fenkaru", replacement: nil, tags: ["Product"])
        let sections = DictionaryListLogic.tagsPanelSections(for: word, allTags: ["Clients", "Product"], id: "tags",
                                                             onToggle: { _ in }, onAdd: {})
        let rows = TranscriberActionPanelLogic.flattened(sections)
        let shows = TranscriberActionPanelLogic.showsMarkColumn(sections)
        #expect(shows)
        #expect(rows.map(\.symbol) == ["", "", "plus"])
        let add = try #require(rows.last)
        // With no tag to tick there is no column, and Add tag keeps its plus as an icon.
        let bare = DictionaryListLogic.tagsPanelSections(for: CustomWord(word: "fenkaru", replacement: nil, tags: []),
                                                         allTags: [], id: "tags", onToggle: { _ in }, onAdd: {})
        let alone = TranscriberActionPanelLogic.showsMarkColumn(bare)
        #expect(!alone)
        #expect(add.symbol == "plus")
    }

    @Test("An unchanged copy commits nothing, so the list drops it as Escape would")
    func unchangedCopyCommitsNothing() {
        let copy = CustomWord(id: Self.id(3), word: "quillet", replacement: "Quillet", addedAt: Self.base, tags: ["Product"])
        #expect(DictionaryEditDraft(editing: copy).committed(original: copy, now: Self.base) == nil)
        var changed = DictionaryEditDraft(editing: copy)
        changed.word = "quillets"
        #expect(changed.committed(original: copy, now: Self.base)?.word == "quillets")
    }

    @Test("A click on a row's check box toggles that word and keeps the other marks")
    func checkBoxClickKeepsTheOtherMarks() {
        let order = [Self.id(1), Self.id(2), Self.id(3)]
        let marks = Set(order)
        func hits(_ x: CGFloat) -> Bool {
            DictionaryListLogic.clickHitsMark(x: x, inset: 10, boxWidth: 22, spacing: 10)
        }
        #expect(hits(12) && hits(31) && hits(36))
        #expect(!hits(38) && !hits(140) && !hits(-1))
        // The box press changes that word alone, where the plain row click keeps no marks at all.
        #expect(DictionaryListLogic.togglingMark(Self.id(2), in: marks) == [Self.id(1), Self.id(3)])
        #expect(DictionaryListLogic.togglingMark(Self.id(2), in: []) == [Self.id(2)])
        #expect(DictionaryListLogic.clicked(Self.id(2), command: false, shift: false, marked: marks,
                                            anchor: Self.id(1), order: order).marked.isEmpty)
        #expect(DictionaryListLogic.clicked(Self.id(2), command: true, shift: false, marked: marks,
                                            anchor: Self.id(1), order: order).marked == [Self.id(1), Self.id(3)])
    }

    @Test("A click in the box of a list with nothing marked marks that word alone")
    func firstMarkNeedsNoModifier() {
        // Every row draws its box at rest, so the row reads a click there as the box's.
        #expect(DictionaryListLogic.clickHitsMark(x: 12, inset: 10, boxWidth: 22, spacing: 10))
        #expect(!DictionaryListLogic.clickHitsMark(x: 60, inset: 10, boxWidth: 22, spacing: 10))
    }

    @Test("The header check box shows none, some and every shown word marked, and moves the shown words only")
    func headerMarkStatesWithHiddenWords() {
        let shown = [Self.id(1), Self.id(2), Self.id(3)]
        // A filter hides the fourth word, which keeps its mark through every press below.
        let hidden = Self.id(4)
        #expect(DictionaryListLogic.headerMark(shown: shown, marked: []) == .off)
        #expect(DictionaryListLogic.headerMark(shown: shown, marked: [hidden]) == .off)
        #expect(DictionaryListLogic.headerMark(shown: shown, marked: [hidden, Self.id(1)]) == .mixed)
        #expect(DictionaryListLogic.headerMark(shown: shown, marked: Set(shown)) == .on)
        #expect(DictionaryListLogic.headerMark(shown: [], marked: [hidden]) == .off)
        let markedAll = DictionaryListLogic.headerMarkToggling(shown: shown, marked: [hidden, Self.id(1)])
        #expect(markedAll == [hidden, Self.id(1), Self.id(2), Self.id(3)])
        #expect(DictionaryListLogic.headerMarkToggling(shown: shown, marked: markedAll) == [hidden])
        #expect(DictionaryListLogic.headerMarkToggling(shown: shown, marked: []) == Set(shown))
    }

    /// Invented words for the hosted page tests: six single-form words as the drawing lists them.
    private static let frameWords: [CustomWord] = [
        CustomWord(id: id(41), word: "Silparth", replacement: nil, addedAt: base.addingTimeInterval(500),
                   category: .term),
        CustomWord(id: id(42), word: "fenkaru", replacement: "Fen-Karu", addedAt: base.addingTimeInterval(400)),
        CustomWord(id: id(43), word: "Telodo", replacement: nil, addedAt: base.addingTimeInterval(300),
                   category: .product),
        CustomWord(id: id(44), word: "brenix labs", replacement: "Brennix Labs",
                   addedAt: base.addingTimeInterval(200), tags: ["Client projects"], category: .company),
        CustomWord(id: id(45), word: "quillet", replacement: "Quillet", addedAt: base.addingTimeInterval(100),
                   tags: ["Hiring"], category: .person),
        CustomWord(id: id(46), word: "Zorvane", replacement: nil, addedAt: base, tags: ["Client projects"],
                   category: .company),
    ]

    @Test("the search field, header box and rows share one left edge with and without the pane at both zooms")
    @MainActor
    func sharedLeftEdgeInEveryState() async throws {
        defer {
            TranscriberTheme.zoom.set(.percent100)
            DictionaryBrowserState.shared.reset()
        }
        let library = SampleLibrary.preview { $0.controller.updateConfig { $0.customWords = Self.frameWords } }
        defer { try? FileManager.default.removeItem(at: library.support) }
        var searchOffset: CGFloat?
        for zoom in [TranscriberZoomStep.percent100, .percent150] {
            TranscriberTheme.zoom.set(zoom)
            let factor = TranscriberTheme.zoom.factor
            for paneOpen in [false, true] {
                DictionaryBrowserState.shared.reset()
                DictionaryBrowserState.shared.openState = paneOpen ? .selected(Self.id(44)) : .none
                // Narrow enough that a gutter taken from the list beside the pane would fall
                // below the page gutter, so the boxes keep the search edge here too.
                let probe = RenderedViewProbe(
                    DictionaryView(appState: library.controller.appState, controller: library.controller),
                    width: 800 * factor, height: 800 * factor)
                await probe.settle()
                let search = try #require(probe.nodes.first { $0.identifier == "dictionary.search" },
                                          "no search field at \(zoom) pane \(paneOpen)")
                let headerBox = try #require(probe.node(label: DictionaryPageCopy.Browser.shownWordsMarked),
                                             "no header box at \(zoom) pane \(paneOpen)")
                let row = try #require(probe.nodes.first { ($0.label ?? "").hasPrefix("Fen-Karu,") },
                                       "no Fen-Karu row at \(zoom) pane \(paneOpen)")
                let wordHeader = try #require(
                    probe.node(label: DictionaryPageCopy.Page.sortBy(DictionaryGroupSortKey.word.title)),
                    "no Word heading at \(zoom) pane \(paneOpen)")
                // The search field chrome may stand in from the row edge, but by the same much in
                // every state: a pane that moves the boxes off the search row breaks it here.
                let offset = (headerBox.frame.minX - search.frame.minX) / factor
                if let searchOffset {
                    #expect(abs(offset - searchOffset) <= 1,
                            "the boxes stand \(offset) from the search field at \(zoom) with the pane \(paneOpen), \(searchOffset) elsewhere")
                } else {
                    searchOffset = offset
                }
                #expect(abs((row.frame.minX - headerBox.frame.minX) + rem(8)) <= 2,
                        "the row plate stands off the header box at \(zoom) pane \(paneOpen)")
                #expect(abs((wordHeader.frame.minX - headerBox.frame.minX) - rem(32)) <= 2,
                        "Word stands \(wordHeader.frame.minX - headerBox.frame.minX) from the box at \(zoom) pane \(paneOpen)")
                probe.close()
            }
        }
    }

    @Test("the smallest window at 150 percent fits whole with a word marked, and the marked bar folds into Actions")
    @MainActor
    func smallestWindowFitsWithMarkedWords() async throws {
        defer {
            TranscriberTheme.zoom.set(.percent100)
            DictionaryBrowserState.shared.reset()
        }
        let library = SampleLibrary.preview { $0.controller.updateConfig { $0.customWords = Self.frameWords } }
        defer { try? FileManager.default.removeItem(at: library.support) }
        TranscriberTheme.zoom.set(.percent150)
        DictionaryBrowserState.shared.reset()
        DictionaryBrowserState.shared.openState = .markedClosed([Self.id(44)])
        // The page width the 520 point window leaves at 150 percent, beside its rail.
        let probe = RenderedViewProbe(
            DictionaryView(appState: library.controller.appState, controller: library.controller),
            width: 412, height: 760)
        await probe.settle(16)
        defer { probe.close() }
        let window = probe.window.frame
        let search = try #require(probe.nodes.first { $0.identifier == "dictionary.search" }, "no search field")
        #expect(search.frame.maxX <= window.maxX + 2, "the search field runs past the window: \(search.frame)")
        let corrections = try #require(
            probe.node(label: DictionaryPageCopy.Page.sortBy(DictionaryGroupSortKey.corrections.title)),
            "no Corrections heading")
        #expect(corrections.frame.maxX <= window.maxX + 2,
                "the Corrections heading runs past the window: \(corrections.frame)")
        let row = try #require(probe.nodes.first { ($0.label ?? "").hasPrefix("Fen-Karu,") }, "no Fen-Karu row")
        #expect(row.frame.maxX <= window.maxX + 2, "a row runs past the window: \(row.frame)")
        let actions = try #require(probe.nodes.first { ($0.label ?? "").hasPrefix("Actions") }, "no Actions button")
        #expect(actions.frame.maxX <= window.maxX + 2, "Actions runs past the window: \(actions.frame)")
        #expect(!probe.nodes.contains { ($0.label ?? "").contains("Delete") },
                "the marked bar kept its actions on the bar past the window edge")
        // At a wide width the same marked bar keeps its actions on the bar.
        DictionaryBrowserState.shared.reset()
        DictionaryBrowserState.shared.openState = .markedClosed([Self.id(44)])
        let wide = RenderedViewProbe(
            DictionaryView(appState: library.controller.appState, controller: library.controller),
            width: 900 * TranscriberTheme.zoom.factor, height: 760)
        await wide.settle(16)
        defer { wide.close() }
        #expect(wide.nodes.contains { ($0.label ?? "").contains("Delete") },
                "the marked bar lost its actions at a wide width")
        #expect(wide.nodes.first { ($0.label ?? "").hasPrefix("Fen-Karu,") } != nil)
    }

    @Test("the table draws its tags in the tag shape with no cross while the side panel can remove them")
    func tableTagsShareTheTagShape() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        let page = try String(contentsOf: root.appendingPathComponent("sources/native-app/dictionary-view.swift"),
                              encoding: .utf8)
        let start = try #require(page.range(of: "private func rowTagsCell"))
        let end = page.range(of: "private func presentTagsPanel", range: start.upperBound..<page.endIndex)
        let cell = String(page[start.lowerBound..<(end?.lowerBound ?? page.endIndex)])
        // A row only shows its tags, so they are the flat badge. The panel keeps the tag with its cross.
        #expect(cell.contains("TranscriberBadge(text: tag)"))
        #expect(!cell.contains("onRemove"))
        let detail = try String(contentsOf: root
            .appendingPathComponent("sources/native-app/dictionary-word-detail-view.swift"), encoding: .utf8)
        // The shared tag group draws the removable tag, so the keyboard reaches each one.
        #expect(detail.contains("TranscriberTagGroup(title: DictionaryPageCopy.WordDetail.tags,"))
        #expect(detail.contains("style: .removable,"))
    }

    @Test("Whole tag chips stand to the column width and the rest behind their count")
    func fittedTagChips() {
        func fitted(_ widths: [CGFloat], _ column: CGFloat) -> Int {
            DictionaryListLogic.fittedTagCount(chipWidths: widths, columnWidth: column,
                                               overflowWidth: 20, spacing: 4)
        }
        #expect(fitted([40, 40, 40], 200) == 3)
        #expect(fitted([40, 40, 40], 100) == 1)
        #expect(fitted([40, 40, 40], 64) == 1)
        #expect(fitted([40, 40, 40], 63) == 0)
        #expect(fitted([], 100) == 0)
        #expect(fitted([300], 100) == 0)
    }

    @Test("A new or renamed word may not repeat a stored one, whatever its capitals")
    func duplicatesAreFoundWithoutCase() {
        let words = [CustomWord(id: Self.id(1), word: "Silparth", replacement: nil),
                     CustomWord(id: Self.id(2), word: "fenkaru", replacement: nil)]
        // Adding: fails when a spelling that differs only in capitals or spaces is stored twice.
        #expect(DictionaryListLogic.duplicate(of: " silparth ", in: words)?.id == Self.id(1))
        #expect(DictionaryListLogic.duplicate(of: "Silparthe", in: words) == nil)
        #expect(DictionaryListLogic.duplicate(of: "  ", in: words) == nil)
        // Renaming: onto another word is refused, and a word may keep its own name.
        #expect(DictionaryListLogic.duplicate(of: "FENKARU", in: words, excluding: Self.id(1))?.id == Self.id(2))
        #expect(DictionaryListLogic.duplicate(of: "SILPARTH", in: words, excluding: Self.id(1)) == nil)
        #expect(DictionaryListLogic.duplicateMessage(for: "Silparth")
                == DictionaryPageCopy.List.duplicateMessage("Silparth"))
    }

    @Test("Tags set on the new word row are stored with it, and an edit keeps a word's tags")
    func draftTagsAreStored() throws {
        let added = try #require(DictionaryEditDraft(word: "Zorvane", tags: ["Team"]).committed(original: nil, now: Self.base))
        #expect(added.tags == ["Team"])
        let renamed = try #require(DictionaryTable.applying("Zorvan", to: .word, of: added))
        #expect(renamed.tags == ["Team"])
    }

    @Test("A narrow Dictionary gives up the meter and then the band before Same as heard is cut")
    @MainActor
    func narrowMatchColumnGivesWay() {
        let words = [CustomWord(id: Self.id(1), word: "Zorvane", replacement: nil)]
        let need = DictionaryTable.replacementNeed(scale: 1)
        let wide = DictionaryTable.layout(for: words, tableWidth: 900, scale: 1)
        #expect((wide.width(.threshold) ?? 0) >= DictionaryTable.matchWidth)
        // The table beside the compact rail of a 620 point window, and narrower.
        for width in [CGFloat(360), 320, 290] {
            let narrow = DictionaryTable.layout(for: words, tableWidth: width, scale: 1)
            let match = narrow.width(.threshold) ?? 0
            // Fails when the meter stays while "Same as heard" is cut.
            #expect((narrow.width(.replacement) ?? 0) >= need || match < DictionaryTable.bandMatchWidth, "\(width)")
        }
        // The name stands over the words, past the arrow that leads them.
        let replacement = DictionaryTable.columns.first { $0.key == .replacement }
        #expect(replacement?.headerInset == DictionaryTable.arrowGutter)
    }

    @Test("A replacement longer than Same as heard is whole while a column can still give way or lend")
    @MainActor
    func longerReplacementIsNotCut() {
        let words = [
            CustomWord(id: Self.id(1), word: "Fixture word 36", replacement: "Fixture Word 36"),
            CustomWord(id: Self.id(2), word: "featherstone winterbourne collaborative",
                       replacement: "Featherstone-Winterbourne Collaborative of Lower Marlow",
                       tags: ["Product", "Clients"]),
            CustomWord(id: Self.id(3), word: "Zorvane", replacement: nil),
        ]
        let short = TranscriberTableMeasurement.preferredWidth(
            header: DictionarySortKey.replacement.title, values: [words[0].replacement ?? ""],
            cellSize: TranscriberListMetrics.titleSize, extra: DictionaryTable.arrowGutter)
        for width in [CGFloat(900), 620, 578, 508] {
            let layout = DictionaryTable.layout(for: words, tableWidth: width, scale: 1)
            #expect((layout.width(.replacement) ?? 0) >= short.rounded(.down), "\(width)")
        }
        // The long word lends its surplus, so the wide table gives up no whole column for this.
        let wide = DictionaryTable.layout(for: words, tableWidth: 620, scale: 1)
        #expect(wide.shows(.tags))
    }

    @Test("A Match column at its floor keeps its meter and band word at every zoom step")
    func matchFloorSurvivesRounding() {
        for scale in [0.67, 0.8, 0.9, 1, 1.1, 1.25, 1.5, 1.75, 2] as [CGFloat] {
            for form in [DictionaryTable.MatchForm.meter, .band] {
                let columns = DictionaryTable.columns.map { column in
                    var column = column
                    if column.key == .threshold { column.minWidth = form.minWidth }
                    return column
                }
                // Nothing is measured, so a wide table gives Match exactly its floor, rounded down.
                let width = TranscriberInlineTableLayout.layout(columns, tableWidth: 2000, scale: scale)
                    .width(.threshold)
                // Fails at 67, 80, 90 and 110 percent when the width meets the unrounded floor.
                #expect(DictionaryTable.fits(form, columnWidth: width, scale: scale), "\(form) at \(scale)")
            }
        }
        // A column a point under the floor still gives the band word up.
        #expect(!DictionaryTable.fits(.band, columnWidth: 104, scale: 1.1))
    }

    @Test("At the operator's window no value is cut: the match gives way first and the tags count when a pair has no room")
    @MainActor
    func operatorWindowKeepsValuesWhole() {
        let words = SampleLibrary.dictionaryWords
        let measured = DictionaryTable.measuredWidths(for: words)
        // The table at 150 percent in the operator's two windows, in points at 100 percent.
        for width in [CGFloat(578), 508] {
            let layout = DictionaryTable.layout(for: words, tableWidth: width, scale: 1)
            #expect(layout.shows(.tags), "\(width)")
            #expect((layout.width(.replacement) ?? 0) >= min(measured[.replacement] ?? 0, DictionaryTable.replacementNeed(scale: 1)).rounded(.down), "\(width)")
            #expect((layout.width(.word) ?? 0) >= min(measured[.word] ?? 0, DictionaryTable.wordRoom).rounded(.down), "\(width)")
            for word in words where !word.tags.isEmpty {
                let room = layout.width(.tags) ?? 0
                // Fails when chips are drawn in a column that cuts them.
                switch DictionaryListLogic.tagCell(tags: word.tags, columnWidth: room) {
                case .chips(let tags): #expect(DictionaryTable.chipsWidth(tags) <= room, "\(word.word) at \(width)")
                case .countButton:
                    #expect(DictionaryTable.countButtonWidth(word.tags.count).rounded(.down) <= room, "\(word.word) at \(width)")
                }
            }
        }
    }

    /// The image's pixels as red, green, blue and alpha, row by row from the top.
    private static func rgba(_ image: CGImage) -> [UInt8]? {
        let width = image.width
        var pixels = [UInt8](repeating: 0, count: width * image.height * 4)
        let drawn = pixels.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(data: buffer.baseAddress, width: width, height: image.height,
                                          bitsPerComponent: 8, bytesPerRow: width * 4,
                                          space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: image.height))
            return true
        }
        return drawn ? pixels : nil
    }

    // Fails when the chip strokes a raw capsule, whose ends stand outside the curve as a short
    // straight line: its outline then leaves the shared capsule shape the buttons draw.
    @Test("a choice chip outline is a clean pill at its ends")
    @MainActor
    func choiceChipEndsAreClean() throws {
        let chip = TranscriberChoiceChip(title: "", isChosen: true) {}
        let renderer = ImageRenderer(content: chip.fixedSize())
        renderer.scale = 4
        let image = try #require(renderer.cgImage)
        let outline = TranscriberControlShape.rounded(TranscriberTheme.cornerTag)
        let reference = outline
            .fill(TranscriberTheme.surfaceSelected)
            .overlay {
                outline.strokeBorder(TranscriberTheme.borderStrong, lineWidth: 1)
            }
            .frame(width: CGFloat(image.width) / 4, height: CGFloat(image.height) / 4)
        let referenceRenderer = ImageRenderer(content: reference)
        referenceRenderer.scale = 4
        let referenceImage = try #require(referenceRenderer.cgImage)
        #expect(referenceImage.width == image.width && referenceImage.height == image.height)
        let chipPixels = try #require(Self.rgba(image))
        let referencePixels = try #require(Self.rgba(referenceImage))
        var differing = 0
        var total = 0
        for index in stride(from: 3, to: chipPixels.count, by: 4) {
            total += 1
            if abs(Int(chipPixels[index]) - Int(referencePixels[index])) > 40 { differing += 1 }
        }
        #expect(differing <= total / 200,
                "\(differing) of \(total) pixels of the chip outline stand off the shared tag corner")
    }

    // Fails when the search placeholder is cut mid-word: at the smallest width the page gives
    // the field and at 200 percent the short form must stand whole inside the field. The field
    // is read in a hosted window, where its native text draws for real, never in a stand-in
    // picture that centres the field and hides where its words end. Words drawn whole end
    // where the same form ends unconstrained, so the narrow ink end must match a wide one.
    @Test("the dictionary search placeholder is never cut at the smallest width or at 200 percent")
    @MainActor
    func searchPlaceholderNeverCut() async throws {
        defer { TranscriberTheme.zoom.set(.percent100) }
        for zoom in [TranscriberZoomStep.percent100, .percent200] {
            TranscriberTheme.zoom.set(zoom)
            for width in [CGFloat(300), 220] {
                // Words cut by the field run on to its side padding. Their closing dots stand under
                // the measured band, so whole words end more than the width of those dots before it.
                func limit(_ scale: CGFloat) -> Int {
                    Int((width - rem(TranscriberFieldStyle.sidePadding(.regular)) - rem(20)) * scale)
                }
                let real = try await Self.searchInkEnd(DictionarySearchProbe(), width: width)
                let fullWide = try await Self.searchInkEnd(DictionarySearchProbe(), width: 600)
                let shortWide = try await Self.searchInkEnd(
                    DictionarySearchProbe(placeholder: "Search", shortPlaceholder: "Search"), width: 600)
                #expect(real.inkEnd > Int(30 * real.scale), "no placeholder drew at \(width) points and \(zoom)")
                #expect(real.inkEnd == fullWide.inkEnd || real.inkEnd == shortWide.inkEnd,
                        "placeholder ink ends at \(real.inkEnd) at \(width) points and \(zoom), whole forms end at \(fullWide.inkEnd) and \(shortWide.inkEnd)")
                // Words the field has to cut must pass the limit, or the check above proves nothing.
                let long = String(repeating: "Search words ", count: 8)
                let cut = try await Self.searchInkEnd(
                    DictionarySearchProbe(placeholder: long, shortPlaceholder: long), width: width)
                #expect(cut.inkEnd >= limit(cut.scale),
                        "cut words end at \(cut.inkEnd), limit \(limit(cut.scale)), at \(width) points and \(zoom)")
            }
        }
    }

    /// The last pixel column of a hosted search field that holds ink of its words, with the
    /// backing scale the window drew at.
    @MainActor
    private static func searchInkEnd(_ probe: DictionarySearchProbe, width: CGFloat) async throws -> (inkEnd: Int, scale: CGFloat) {
        let height = rem(TranscriberControlSize.regular.height)
        let hosted = RenderedViewProbe(probe.frame(width: width, height: height, alignment: .topLeading),
                                       width: width, height: height)
        defer { hosted.close() }
        await hosted.settle(16)
        let view = try #require(hosted.window.contentView)
        view.displayIfNeeded()
        let bitmap = try #require(view.bitmapImageRepForCachingDisplay(in: view.bounds))
        view.cacheDisplay(in: view.bounds, to: bitmap)
        let scale = CGFloat(bitmap.pixelsWide) / view.bounds.width
        var rect = view.bounds
        let image = try #require(bitmap.cgImage(forProposedRect: &rect, context: nil, hints: nil))
        let pixels = try #require(rgba(image))
        let top = image.height * 35 / 100
        let bottom = image.height * 65 / 100
        // The field face fills the whole width, so ink is what stands off that fill,
        // not what passes one brightness line. The fill is the band's commonest colour.
        var fillCounts: [UInt32: Int] = [:]
        for y in top..<bottom {
            for x in 0..<image.width {
                let offset = (y * image.width + x) * 4
                guard pixels[offset + 3] > 200 else { continue }
                let colour = UInt32(pixels[offset]) << 16 | UInt32(pixels[offset + 1]) << 8
                    | UInt32(pixels[offset + 2])
                fillCounts[colour, default: 0] += 1
            }
        }
        let fill = fillCounts.max { $0.value < $1.value }?.key ?? 0
        let fillRed = Int(fill >> 16 & 0xFF)
        let fillGreen = Int(fill >> 8 & 0xFF)
        let fillBlue = Int(fill & 0xFF)
        func standsOffFill(_ x: Int, _ y: Int) -> Bool {
            let offset = (y * image.width + x) * 4
            guard pixels[offset + 3] > 200 else { return false }
            let distance = abs(Int(pixels[offset]) - fillRed)
                + abs(Int(pixels[offset + 1]) - fillGreen)
                + abs(Int(pixels[offset + 2]) - fillBlue)
            return distance > 45
        }
        // A column counts when at least two rows of the band stand off the fill there,
        // so one stray anti-aliased pixel at the border never reads as cut-off words.
        // The outer eight points at each end are the field's own edge chrome, never
        // the words, and stand at the zoom the field draws at.
        func colCount(_ x: Int) -> Int {
            var count = 0
            for y in top..<bottom where standsOffFill(x, y) { count += 1 }
            return count
        }
        var inkEnd = 0
        let edge = Int(rem(8) * scale)
        for x in edge..<(image.width - edge) {
            if colCount(x) >= 2 { inkEnd = max(inkEnd, x) }
        }
        return (inkEnd, scale)
    }

    // Fails when the pane entrance stops following Reduce Motion: the settled pane must draw
    // whole and at full strength under either setting, from the identity transition.
    @Test("the pane renders whole at once under Reduce Motion")
    @MainActor
    func paneRendersUnderReduceMotion() throws {
        #expect(DictionaryPaneMotion.choice(reduceMotion: true) == .identity)
        #expect(DictionaryPaneMotion.choice(reduceMotion: false) == .blended)
        let packageRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let viewSource = try String(contentsOf: packageRoot
            .appendingPathComponent("sources/native-app/dictionary-view.swift"), encoding: .utf8)
        #expect(viewSource.components(separatedBy: "DictionaryPaneMotion.choice(reduceMotion: reduceMotion)").count == 3,
                "both pane entrances must take their transition from the Reduce Motion choice")
        let group = try #require(DictionaryGroups.make([
            CustomWord(word: "half week", replacement: "Halvik", category: .company),
        ]).first)
        func render(reduceMotion: Bool) throws -> [UInt8] {
            let view = DictionaryPaneProbe(group: group).environment(\.transcriberReducedMotion, reduceMotion)
            let renderer = ImageRenderer(content: view.frame(width: 300, height: 420))
            renderer.scale = 2
            let image = try #require(renderer.cgImage)
            return try #require(Self.rgba(image))
        }
        let still = try render(reduceMotion: true)
        let moving = try render(reduceMotion: false)
        #expect(still == moving, "the pane draws to a different settled picture under Reduce Motion")
        #expect(still.indices.contains { offset in
            offset % 4 == 3 && still[offset] == 255
        }, "no full-strength ink drew")
        #expect(still.indices.contains { offset in
            offset % 4 == 0 && still[offset] > 200
        }, "the pane title did not draw at full strength")
    }

    @Test("the pane edit puts fields beside their labels in the reading order")
    @MainActor
    func paneEditRows() async throws {
        let group = try #require(DictionaryGroups.make([
            CustomWord(word: "brenix labs", replacement: "Brennix Labs", tags: ["Client projects"],
                       category: .company),
        ]).first)
        let probe = RenderedViewProbe(DictionaryPaneProbe(group: group, editing: true), width: 356, height: 640)
        defer { probe.close() }
        await probe.settle()
        let detail = DictionaryPageCopy.WordDetail.self
        for expected in [detail.category, detail.tags, detail.heardAs, detail.match,
                         detail.details, detail.matching, "Brennix Labs", "Company"] {
            #expect(probe.strings.contains { $0.contains(expected) || $0 == expected },
                    "\(expected) in \(probe.strings)")
        }
    }

    @Test("Nothing found names the search, and one button brings back every word")
    func nothingFoundWords() {
        var query = DictionaryQuery()
        query.search = "moonlit"
        #expect(DictionaryListLogic.nothingFound(query: query, total: 6)
            == .init(title: DictionaryPageCopy.List.noWordsMatch("moonlit"),
                     detail: DictionaryPageCopy.List.clearSearchToSee(
                        DictionaryPageCopy.List.allWordsPhrase(DictionaryPageCopy.List.spelledOutNames[6])),
                     action: DictionaryPageCopy.List.clearSearch))
        query.threshold = .strict
        #expect(DictionaryListLogic.nothingFound(query: query, total: 60).action == DictionaryPageCopy.List.showAllWords)
        query.search = "  "
        #expect(DictionaryListLogic.nothingFound(query: query, total: 1)
            == .init(title: DictionaryPageCopy.List.noWordsMatchFilters,
                     detail: DictionaryPageCopy.List.clearFiltersToSee(DictionaryPageCopy.List.theOneWord),
                     action: DictionaryPageCopy.List.clearFilters))
    }
}

/// The dictionary search field as the page draws it, at rest with its short placeholder.
private struct DictionarySearchProbe: View {
    var placeholder = DictionaryListLogic.searchPlaceholder
    var shortPlaceholder = "Search"
    @FocusState private var focused: Bool

    var body: some View {
        TranscriberSearchField(placeholder, text: .constant(""),
                               isFocused: $focused, chrome: .boxed, shortPlaceholder: shortPlaceholder)
    }
}

/// The word pane of one group, as the page draws it beside the list.
private struct DictionaryPaneProbe: View {
    let group: DictionaryGroup
    var editing = false
    @FocusState private var cellFocus: DictionaryCell?
    @State private var draft: DictionaryGroupDraft?
    @State private var shownForm: UUID?

    var body: some View {
        DictionaryWordDetailView(
            group: group,
            facts: DictionaryPageCopy.facts(count: 31, since: nil, lastUsed: nil),
            sentences: [],
            draft: $draft,
            shownForm: $shownForm,
            focus: $cellFocus,
            allTags: [],
            onEdit: {},
            onSave: {},
            onCancel: {},
            onAddForm: {},
            onOpenSentence: { _ in })
            .onAppear { if editing, draft == nil { draft = DictionaryGroupDraft(editing: group) } }
    }
}
