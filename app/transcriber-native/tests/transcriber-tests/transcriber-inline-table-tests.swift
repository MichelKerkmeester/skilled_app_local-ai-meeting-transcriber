// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Inline Table Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import TranscriberCore
import Testing
@testable import TranscriberNativeApp

@Suite("Transcriber inline table")
struct TranscriberInlineTableTests {
    private enum Column: Hashable { case name, note, score, date }

    private static let columns: [TranscriberTableColumn<Column>] = [
        TranscriberTableColumn(key: .name, title: "Name", fraction: 2, minWidth: 100),
        TranscriberTableColumn(key: .note, title: "Note", fraction: 1, minWidth: 80, dropOrder: 2),
        TranscriberTableColumn(key: .score, title: "Score", fraction: 1, minWidth: 60, sortStyle: .number),
        TranscriberTableColumn(key: .date, title: "Date", fraction: 0, minWidth: 80, dropOrder: 1, sortStyle: .date),
    ]

    @Test("Sort choices expose the current column and order and preserve an explicit direction")
    @MainActor
    func panelChoices() {
        var selection: Column?
        var ascending = false
        let chip = TranscriberTableSortChip(columns: Self.columns, activeKey: .score, ascending: true) {
            selection = $0
            ascending = $1
        }
        let sections = chip.sections
        #expect(sections.flatMap(\.actions).filter { TranscriberActionPanelLogic.mark(of: $0) == .on }.map(\.title) == ["Score", "Low to high"])
        sections.first?.actions.first { $0.title == "Score" }?.perform()
        #expect(selection == .score && ascending)
        sections.last?.actions.last?.perform()
        #expect(selection == .score && !ascending)
        sections.first?.actions.last?.perform()
        #expect(selection == .date && !ascending)
    }

    @Test("A wide table shows every column and shares the spare width by fraction")
    func wideTableSharesTheSpareWidth() {
        let layout = TranscriberInlineTableLayout.layout(Self.columns, tableWidth: 600)
        #expect(layout.columns.map(\.key) == [.name, .note, .score, .date])
        // 600 less two 8 point insets and three 8 point gaps leaves 560, of which the minimums
        // take 320 and the rest goes 2 : 1 : 1 : 0.
        #expect(layout.width(.name) == 220)
        #expect(layout.width(.note) == 140)
        #expect(layout.width(.score) == 120)
        #expect(layout.width(.date) == 80)
    }

    @Test("A narrow table drops columns in their drop order and never drops one without it")
    func narrowTableDropsInOrder() {
        let noDate = TranscriberInlineTableLayout.layout(Self.columns, tableWidth: 300)
        #expect(noDate.columns.map(\.key) == [.name, .note, .score])
        #expect(!noDate.shows(.date))
        let essentials = TranscriberInlineTableLayout.layout(Self.columns, tableWidth: 200)
        #expect(essentials.columns.map(\.key) == [.name, .score])
        // Below the minimums the last columns still show, squeezed evenly, so a cell never
        // runs off the page.
        let squeezed = TranscriberInlineTableLayout.layout(Self.columns, tableWidth: 120)
        #expect(squeezed.columns.map(\.key) == [.name, .score])
        let total = (squeezed.width(.name) ?? 0) + (squeezed.width(.score) ?? 0)
        #expect(total <= 120 - 2 * 8 - 8)
    }

    @Test("Columns give way at the same unzoomed width at every zoom")
    func zoomScalesTheBreakpoints() {
        let atDouble = TranscriberInlineTableLayout.layout(Self.columns, tableWidth: 600, scale: 2)
        let atNormal = TranscriberInlineTableLayout.layout(Self.columns, tableWidth: 300, scale: 1)
        #expect(atDouble.columns.map(\.key) == atNormal.columns.map(\.key))
        #expect(atDouble.width(.name) == (atNormal.width(.name) ?? 0) * 2)
    }

    @Test("A header click sorts by its column; a second click reverses; a new column starts its own way")
    func headerClickSortsAndReverses() {
        let name = Self.columns[0]
        let score = Self.columns[2]
        let date = Self.columns[3]
        let first = TranscriberInlineTableLayout.headerClick(score, activeKey: Column.name, ascending: true)
        #expect(first.key == .score && first.ascending == false)
        let reversed = TranscriberInlineTableLayout.headerClick(score, activeKey: first.key, ascending: first.ascending)
        #expect(reversed.key == .score && reversed.ascending == true)
        let byName = TranscriberInlineTableLayout.headerClick(name, activeKey: Column.date, ascending: false)
        #expect(byName.key == .name && byName.ascending == true)
        #expect(TranscriberInlineTableLayout.headerClick(date, activeKey: Column.name, ascending: true).ascending == false)
        var fixed = name
        fixed.sortStyle = nil
        let unchanged = TranscriberInlineTableLayout.headerClick(fixed, activeKey: Column.score, ascending: false)
        #expect(unchanged.key == .score && unchanged.ascending == false)
    }

    @Test("The sort chip and the header name the column and the direction in words")
    func sortWords() {
        #expect(TranscriberInlineTableLayout.sortChipLabel(columnTitle: "Heard as", style: .text, ascending: true)
                == "Sort: Heard as, A to Z")
        #expect(TranscriberSortDirectionStyle.number.title(ascending: false) == "High to low")
        #expect(TranscriberSortDirectionStyle.date.title(ascending: false) == "Newest first")
        #expect(TranscriberInlineTableLayout.headerAccessibilityValue(isActive: true, style: .text, ascending: false) == "Sorted Z to A")
        #expect(TranscriberInlineTableLayout.headerAccessibilityValue(isActive: false, style: .text, ascending: false).isEmpty)
    }

    @Test("Tab walks the row's editable cells, then the next row; Shift-Tab walks back; the ends leave the table")
    func tabOrder() {
        let rows = ["a", "b"]
        let editable: [Column] = [.name, .note, .score]
        func cell(_ row: String, _ column: Column) -> TranscriberTableCell<String, Column> { TranscriberTableCell(row: row, column: column) }
        #expect(TranscriberInlineTableFocus.next(from: cell("a", .name), rows: rows, columns: editable) == cell("a", .note))
        #expect(TranscriberInlineTableFocus.next(from: cell("a", .score), rows: rows, columns: editable) == cell("b", .name))
        #expect(TranscriberInlineTableFocus.next(from: cell("b", .name), rows: rows, columns: editable, backwards: true) == cell("a", .score))
        #expect(TranscriberInlineTableFocus.next(from: cell("b", .score), rows: rows, columns: editable) == nil)
        #expect(TranscriberInlineTableFocus.next(from: cell("a", .name), rows: rows, columns: editable, backwards: true) == nil)
        // A cell that is not in the walk, or a row that is gone, has no next cell.
        #expect(TranscriberInlineTableFocus.next(from: cell("a", .date), rows: rows, columns: editable) == nil)
        #expect(TranscriberInlineTableFocus.next(from: cell("z", .name), rows: rows, columns: editable) == nil)
        #expect(TranscriberInlineTableFocus.row(after: "a", in: rows, by: 1) == "b")
        #expect(TranscriberInlineTableFocus.row(after: "b", in: rows, by: 1) == "b")
    }

    @Test("Return saves a changed cell, trimmed, and stores nothing for an unchanged one")
    func commitSavesChangedText() {
        var edit = TranscriberInlineEdit(cell: "a", original: "Brennix Labs")
        #expect(edit.commit(allowsEmpty: false) == .unchanged)
        edit.text = "  Brennix Labs  "
        #expect(edit.commit(allowsEmpty: false) == .unchanged)
        edit.text = "Brennix Labs Inc "
        #expect(edit.isChanged)
        #expect(edit.commit(allowsEmpty: false) == .save("Brennix Labs Inc"))
    }

    @Test("A required cell refuses to be emptied; an optional one stores empty as cleared")
    func emptyCells() {
        var required = TranscriberInlineEdit(cell: "word", original: "quillet")
        required.text = "   "
        #expect(required.commit(allowsEmpty: false) == .refuse)
        var optional = TranscriberInlineEdit(cell: "replacement", original: "Quillet")
        optional.text = ""
        #expect(optional.commit(allowsEmpty: true) == .save(""))
        let alreadyEmpty = TranscriberInlineEdit(cell: "replacement", original: "")
        #expect(alreadyEmpty.commit(allowsEmpty: true) == .unchanged)
    }

    @Test("Escape reverts typed text first and leaves the cell on the second press")
    func escapeRevertsThenLeaves() {
        var edit = TranscriberInlineEdit(cell: "a", original: "Telodo", text: "Teledo")
        #expect(edit.escape == .revert)
        edit = edit.reverted()
        #expect(edit.text == "Telodo" && edit.cell == "a")
        #expect(edit.escape == .leave)
        #expect(edit.commit(allowsEmpty: false) == .unchanged)
    }

    @Test("A cell draws nothing at rest, the Slate hairline on a hovered row and the field well with focus")
    func cellChrome() {
        let rest = TranscriberInlineCellState(isFocused: false, isRowHovered: false)
        let hover = TranscriberInlineCellState(isFocused: false, isRowHovered: true)
        let focus = TranscriberInlineCellState(isFocused: true, isRowHovered: true)
        #expect(rest == .rest && rest.fill == nil && rest.edge == nil)
        #expect(hover == .hover && hover.fill == nil && hover.edge == TranscriberTheme.listBorder)
        #expect(focus == .focus && focus.fill == TranscriberTheme.backgroundRaised && focus.edge == TranscriberTheme.borderStrong)
        // The table keeps the Raycast list numbers, so it lines up with every other list.
        #expect(TranscriberInlineTableMetrics.rowHeight == TranscriberListMetrics.rowHeight)
        #expect(TranscriberInlineTableMetrics.headerHeight == 28)
    }

    @Test("A pinned group line names its title and count, and the sort memory of one page never reads another's")
    func pinnedGroupAndSortMemory() throws {
        #expect(TranscriberTablePinnedGroup.title("Needs a name", count: 2) == "Needs a name, 2")
        let suite = "inline-table-tests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let people = TranscriberTableSortMemory(page: "people", defaults: defaults)
        people.save(DictionarySortKey.addedAt, ascending: false)
        let stored: (key: DictionarySortKey, ascending: Bool) = people.load(fallback: .word, fallbackAscending: true)
        #expect(stored.key == .addedAt && !stored.ascending)
        let other: (key: DictionarySortKey, ascending: Bool) = TranscriberTableSortMemory(page: "dictionary", defaults: defaults)
            .load(fallback: .word, fallbackAscending: true)
        #expect(other.key == .word && other.ascending)
    }
}
