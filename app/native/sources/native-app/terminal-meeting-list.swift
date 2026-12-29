// ───────────────────────────────────────────────────────────────
// MODULE: Terminal Meeting List
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Darwin
import SwiftUI
import TranscriberCore
import UniformTypeIdentifiers

// MARK: - 1. DRAG TYPE AND SESSION
/// The drag type a meeting row carries into the terminal. It holds only the choice and the meeting
/// number, never a title, notes or transcript: the drop reads the title back from the list it dropped
/// onto, so a meeting deleted while the list was open inserts nothing.
let terminalMeetingDragType = UTType(exportedAs: "com.skilled.transcriber.terminal-meeting", conformingTo: .data)

/// The drag a row is carrying, held beside its provider so the drop delegate can act in the same
/// turn the drag lands, without waiting for the provider to load.
@MainActor
enum TerminalDragSession {
    private(set) static var choice: TerminalInsertChoice?
    private(set) static var meetingID: Int64?
    private static var generation = UUID()

    static func begin(choice: TerminalInsertChoice, meetingID: Int64) -> NSItemProvider {
        clear()
        Self.choice = choice
        Self.meetingID = meetingID
        let provider = NSItemProvider()
        let dragID = generation
        let payload = "\(choice == .number ? "number" : "title")|\(meetingID)"
        let lifetime = DragLifetime {
            if Self.generation == dragID { Self.clear() }
        }
        provider.registerDataRepresentation(forTypeIdentifier: terminalMeetingDragType.identifier, visibility: .ownProcess) { completion in
            withExtendedLifetime(lifetime) { completion(Data(payload.utf8), nil) }
            return nil
        }
        return provider
    }

    static func clear() {
        generation = UUID()
        choice = nil
        meetingID = nil
    }

    /// The choice and number a payload written by `begin` carries, or nil for any other text.
    nonisolated static func decode(_ payload: String) -> (choice: TerminalInsertChoice, meetingID: Int64)? {
        let parts = payload.split(separator: "|", omittingEmptySubsequences: false)
        guard parts.count == 2, let id = Int64(parts[1]) else { return nil }
        switch parts[0] {
        case "number": return (.number, id)
        case "title": return (.title, id)
        default: return nil
        }
    }

    private final class DragLifetime: Sendable {
        let finish: @MainActor @Sendable () -> Void

        init(_ finish: @escaping @MainActor @Sendable () -> Void) {
            self.finish = finish
        }

        deinit {
            Task { @MainActor [finish] in finish() }
        }
    }
}

// MARK: - 2. LIST LOGIC
/// One recorded meeting as the Terminal list draws it: the row the folder browser already reads,
/// with its start parsed once and its title folded once as bytes, so searching a letter over
/// every title is one short scan per title and never folds or bridges a title again per keystroke.
struct TerminalMeetingItem: Identifiable, Equatable {
    let row: FolderMeetingRow
    let date: Date
    let foldedTitleBytes: [UInt8]
    /// The month this item groups under, worked out once with its heading, so grouping
    /// a list reads them instead of asking the calendar again per item.
    let monthKey: Int
    let monthTitle: String
    /// The date and clock time as the row stacks them, formatted once with the month
    /// and heading, so a row reads the words instead of asking the calendar and the
    /// clock style again on every draw and for its spoken label.
    let dateTimeText: String

    init(row: FolderMeetingRow, date: Date) {
        self.row = row
        self.date = date
        foldedTitleBytes = Array(TerminalMeetingListLogic.foldedSearchText(row.title).utf8)
        let parts = Calendar.current.dateComponents([.year, .month], from: date)
        monthKey = (parts.year ?? 0) * 12 + (parts.month ?? 1)
        monthTitle = date.formatted(.dateTime.month(.wide).year())
        dateTimeText = TranscriberDateFormatting.listDateTime(date)
    }

    var id: Int64 { row.id }
    var title: String { row.title }
}

/// One month of the list, newest first, with the count of its shown recordings.
struct TerminalMeetingSection: Identifiable, Equatable {
    let title: String
    let recordingsText: String
    let items: [TerminalMeetingItem]

    var id: String { title }
}

/// The list rules as pure values, so a test reaches grouping, search, selection and the empty
/// states without a window or a process.
enum TerminalMeetingListLogic {
    /// Recorded meetings only, newest first: a meeting that was recorded, shown by its length or
    /// by audio still stored. A meeting whose audio was not kept, or was deleted later, was
    /// recorded too and stands here as it does on the meeting pages. A row whose start cannot be
    /// read cannot be grouped under a month, so it stays out rather than standing under a wrong
    /// heading.
    static func recordedItems(from rows: [FolderMeetingRow]) -> [TerminalMeetingItem] {
        rows.compactMap { row -> TerminalMeetingItem? in
            guard row.hasRecording || row.durationSeconds > 0,
                  let date = MeetingBrowserLogic.parseDate(row.startTime) else { return nil }
            return TerminalMeetingItem(row: row, date: date)
        }
        .sorted { ($0.date, $0.id) > ($1.date, $1.id) }
    }

    /// The text a search reads: capitals and accents folded away, so "cafe" finds "Café" and a
    /// composed accent matches the same word typed with a separate accent. Titles take this once
    /// when the list loads and the query takes it once per letter, so the byte scan below stays
    /// the only work per title.
    static func foldedSearchText(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }

    /// The query with its ends trimmed. An empty query matches every title.
    static func trimmedQuery(_ query: String) -> String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// The items a search leaves, by title. The search reads the folded title bytes the items
    /// carry, so a letter typed in the field costs one pass over short byte strings and opens no
    /// connection. A text search per title would bridge and fold every title on every keystroke.
    static func matching(_ items: [TerminalMeetingItem], query: String) -> [TerminalMeetingItem] {
        let needle = Array(foldedSearchText(trimmedQuery(query)).utf8)
        guard !needle.isEmpty else { return items }
        return items.filter { contains($0.foldedTitleBytes, needle: needle) }
    }

    /// Whether the needle bytes stand in the haystack bytes. One C byte search per title keeps a
    /// letter over ten thousand titles at one short call each, where a text search per title
    /// bridges and folds every title again.
    static func contains(_ haystack: [UInt8], needle: [UInt8]) -> Bool {
        guard !needle.isEmpty, needle.count <= haystack.count else { return false }
        return haystack.withUnsafeBufferPointer { haystackPointer in
            needle.withUnsafeBufferPointer { needlePointer in
                Darwin.memmem(UnsafeMutableRawPointer(mutating: haystackPointer.baseAddress), haystackPointer.count,
                              UnsafeMutableRawPointer(mutating: needlePointer.baseAddress), needlePointer.count) != nil
            }
        }
    }

    /// The matching items under their month headings, newest month first. The month
    /// stands on each item, so grouping reads it instead of the calendar again.
    static func sections(of items: [TerminalMeetingItem], query: String) -> [TerminalMeetingSection] {
        var order: [Int] = []
        var grouped: [Int: [TerminalMeetingItem]] = [:]
        var titles: [Int: String] = [:]
        for item in matching(items, query: query) {
            if grouped[item.monthKey] == nil {
                order.append(item.monthKey)
                titles[item.monthKey] = item.monthTitle
            }
            grouped[item.monthKey, default: []].append(item)
        }
        return order.compactMap { key in
            guard let rows = grouped[key], let title = titles[key] else { return nil }
            return TerminalMeetingSection(title: title, recordingsText: recordingsText(count: rows.count), items: rows)
        }
    }

    static func recordingsText(count: Int) -> String {
        count == 1 ? "1 recording" : "\(count) recordings"
    }

    /// What the list shows below its search when nothing is left to drag: no recording at all, or a
    /// search that matched no title. The two cases say different words, so each has its own text.
    enum EmptyText: Equatable {
        case noRecordings
        case noMatches(String)

        var title: String {
            switch self {
            case .noRecordings: "No recorded meetings yet"
            case .noMatches: "No matches"
            }
        }

        var detail: String {
            switch self {
            case .noRecordings:
                "Meetings with a recording appear here, even when the audio is gone, so you can drag one into the shell."
            case .noMatches(let query):
                "No recorded meeting has a title with \"\(query)\"."
            }
        }
    }

    static func emptyText(recordedCount: Int, matchedCount: Int, query: String) -> EmptyText? {
        if recordedCount == 0 { return .noRecordings }
        guard matchedCount == 0 else { return nil }
        return .noMatches(trimmedQuery(query))
    }

    /// The next or previous item in list order, clamped at both ends, for the arrow keys.
    static func sibling(of current: Int64?, in items: [TerminalMeetingItem], offset: Int) -> TerminalMeetingItem? {
        guard !items.isEmpty else { return nil }
        guard let current, let index = items.firstIndex(where: { $0.id == current }) else {
            return offset >= 0 ? items.first : items.last
        }
        let target = min(max(index + offset, 0), items.count - 1)
        return items[target]
    }
}

/// Keeps the folded items of the folder browser rows they were made from, for the process,
/// so leaving and reopening the page folds no title again. While the same key is handed
/// in the kept items come back as they are, so a redraw parses no start, folds no title
/// and sorts nothing. The key holds the rows and the locale and calendar the folded
/// titles and month headings read, because the library can move on before its new rows
/// arrive, and a changed row, locale or calendar rebuilds the items. It is a class
/// because the page reads it while it draws, and a write to view state there would ask
/// for the next draw.
@MainActor
final class TerminalRecordedItemsCache {
    struct CacheKey: Equatable {
        let rows: [FolderMeetingRow]
        let localeID: String
        let calendarID: Calendar.Identifier
        let timeZoneID: String
    }

    private static var storedKey: CacheKey?
    private static var storedItems: [TerminalMeetingItem] = []

    static func key(for rows: [FolderMeetingRow]) -> CacheKey {
        CacheKey(rows: rows, localeID: Locale.current.identifier,
                 calendarID: Calendar.current.identifier, timeZoneID: Calendar.current.timeZone.identifier)
    }

    func items(from rows: [FolderMeetingRow]) -> [TerminalMeetingItem] {
        let key = Self.key(for: rows)
        if Self.storedKey == key { return Self.storedItems }
        Self.storedKey = key
        Self.storedItems = TerminalMeetingListLogic.recordedItems(from: rows)
        return Self.storedItems
    }
}

// MARK: - 3. MEETING LIST
/// The meeting list beside the shell: a find field, recorded meetings under their months, and the
/// drag hint at the foot. A row inserts by drag, by Return, by Option-Return or by its menu, and
/// every path ends in the page's one insert rule.
struct TerminalMeetingList: View {
    let items: [TerminalMeetingItem]
    @Binding var query: String
    @Binding var selectedID: Int64?
    var isInsertEnabled = false
    let onInsert: (TerminalInsertChoice, TerminalMeetingItem) -> Void

    @FocusState private var searchFocused: Bool
    @FocusState private var focusedRowID: Int64?

    private var sections: [TerminalMeetingSection] {
        TerminalMeetingListLogic.sections(of: items, query: query)
    }

    private var shownItems: [TerminalMeetingItem] {
        sections.flatMap(\.items)
    }

    var body: some View {
        let sections = TerminalMeetingListLogic.sections(of: items, query: query)
        let emptyText = TerminalMeetingListLogic.emptyText(recordedCount: items.count,
                                                           matchedCount: sections.reduce(0) { $0 + $1.items.count },
                                                           query: query)
        return VStack(spacing: 0) {
            searchHead
            if let emptyText {
                emptyState(emptyText)
            } else {
                scrollList(sections)
            }
            // The hint speaks of rows to drag, so it stands only under rows.
            if emptyText == nil {
                hintFoot
            }
        }
        .onAppear { keepSelection(sections) }
        .onChange(of: items) { _, _ in keepSelection(sections) }
        .onChange(of: query) { _, _ in keepSelection(sections) }
    }

    /// A selection that names a meeting the list no longer shows falls back to the first shown row,
    /// so Return always has a row to insert and the plate never stands on a missing meeting. The
    /// sections the body just grouped are handed in, so the fallback reads them instead of
    /// grouping the items again.
    private func keepSelection(_ sections: [TerminalMeetingSection]) {
        let shown = sections.flatMap(\.items)
        if let selectedID, shown.contains(where: { $0.id == selectedID }) { return }
        selectedID = shown.first?.id
    }

    /// The find row: the field stands in a page-bar high row with a hairline under it, on the
    /// same line as the shell tabs, its left edge on the heading and glyph edge of the list.
    private var searchHead: some View {
        TranscriberSearchField("Find a meeting…", text: $query, isFocused: $searchFocused,
                               accessibilityLabel: "Find a meeting",
                               chrome: .boxed, size: .regular)
            .padding(.horizontal, TranscriberTheme.spacing20)
            .frame(height: rem(TranscriberPageGrid.pageBarHeight))
            .overlay(alignment: .bottom) {
                TranscriberDivider(tone: .list)
                    .allowsHitTesting(false)
            }
    }

    private func emptyState(_ text: TerminalMeetingListLogic.EmptyText) -> some View {
        TranscriberEmptyState(symbol: "doc.text", title: text.title, detail: text.detail, layout: .inline) { EmptyView() }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(.horizontal, TranscriberTheme.spacing12)
            .padding(.top, TranscriberTheme.spacing12)
    }

    /// The month and its count on one line. A narrow list puts the count under the month
    /// instead of cutting the month.
    private func monthHeading(_ section: TerminalMeetingSection) -> some View {
        ViewThatFits(in: .horizontal) {
            TranscriberListSectionHeader(title: section.title, facts: section.recordingsText)
            VStack(alignment: .leading, spacing: 0) {
                TranscriberListSectionHeader(title: section.title)
                Text(section.recordingsText)
                    // One line, so a sliver of a list never breaks the word apart.
                    .transcriberCut(section.recordingsText)
                    .font(TranscriberTheme.metadata())
                    .textCase(.uppercase)
                    .monospacedDigit()
                    .foregroundStyle(TranscriberTheme.textLabel)
                    .padding(.horizontal, TranscriberTheme.spacing10)
            }
        }
    }

    private func scrollList(_ sections: [TerminalMeetingSection]) -> some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(sections) { section in
                    monthHeading(section)
                        .padding(.bottom, TranscriberTheme.spacing6)
                    ForEach(section.items) { item in
                        TerminalMeetingRow(item: item,
                                           isSelected: item.id == selectedID,
                                           isInsertEnabled: isInsertEnabled,
                                           focusBinding: $focusedRowID,
                                           onMove: { offset in move(from: item, offset: offset) },
                                           onSelect: { select(item) },
                                           onInsert: { choice in onInsert(choice, item) })
                            .equatable()
                    }
                }
            }
            .padding(.horizontal, TranscriberTheme.spacing10)
            .padding(.top, TranscriberTheme.spacing8)
            .padding(.bottom, TranscriberTheme.spacing8)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .focusSection()
    }

    private func select(_ item: TerminalMeetingItem) {
        selectedID = item.id
        focusedRowID = item.id
    }

    /// The arrow keys move the selection and the focus together, clamped at both ends of the
    /// matching rows, so the plate the person sees is the row Return inserts.
    private func move(from item: TerminalMeetingItem, offset: Int) {
        guard let sibling = TerminalMeetingListLogic.sibling(of: item.id, in: shownItems, offset: offset) else { return }
        selectedID = sibling.id
        focusedRowID = sibling.id
    }

    /// The hint at the foot of the list: its rule stops short of the pane edges, its grip stands
    /// in the glyph slot of the rows above at half the shared grip size, so it
    /// stays quieter than the words, and its words stand on the title edge of the rows.
    private var hintFoot: some View {
        HStack(spacing: TranscriberTheme.spacing6) {
            TranscriberGripDots()
                .scaleEffect(0.5)
                .foregroundStyle(TranscriberTheme.textRow)
                .frame(width: rem(TranscriberListMetrics.iconBoxSide), alignment: .center)
                .accessibilityHidden(true)
            Text("Drag into the shell to insert an ID or text.")
                .font(TranscriberTheme.metadata())
                .foregroundStyle(TranscriberTheme.textRow)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.leading, TranscriberTheme.spacing20)
        .padding(.trailing, TranscriberTheme.spacing12)
        .padding(.top, TranscriberTheme.spacing12)
        .padding(.bottom, TranscriberTheme.spacing12)
        .overlay(alignment: .topLeading) {
            TranscriberDivider(tone: .list)
                .padding(.horizontal, TranscriberTheme.spacing12)
                .allowsHitTesting(false)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Drag into the shell to insert an ID or text.")
    }
}

// MARK: - 4. MEETING ROW
/// One recorded meeting: a document glyph that becomes a drag handle under the pointer, its title
/// over its date and time, and its number at the trailing edge. The row is the drag source, the
/// keyboard stop and the insert menu of the list.
private struct TerminalMeetingRow: View {
    let item: TerminalMeetingItem
    let isSelected: Bool
    let isInsertEnabled: Bool
    /// The list's focus, bound by this row's number, so Tab and the arrows land on one row.
    var focusBinding: FocusState<Int64?>.Binding
    let onMove: (Int) -> Void
    let onSelect: () -> Void
    let onInsert: (TerminalInsertChoice) -> Void

    @State private var isHovering = false
    @Environment(\.transcriberListKeysSuspended) private var listKeysSuspended

    var body: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            glyphSlot
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                Text(item.title)
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(item.title)
                    .transcriberHelp(item.title)
                Text(item.dateTimeText)
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .transcriberCut(item.dateTimeText)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text("#\(item.id)")
                .font(TranscriberTheme.metadataMonospaced())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .transcriberCut("#\(item.id)")
                .fixedSize()
        }
        .padding(.leading, TranscriberTheme.spacing10)
        .padding(.trailing, TranscriberTheme.spacing8)
        .frame(height: rem(TranscriberRowHeight.twoLine.height))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(isSelected ? TranscriberTheme.surfaceSelected : Color.clear,
                    in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
        .contentShape(Rectangle())
        // Only the chosen row takes keyboard focus, so Tab reaches the list once and the arrows
        // carry focus from row to row. The plate marks the row, so no native ring is drawn.
        .focusable(isSelected)
        .focusEffectDisabled()
        .focused(focusBinding, equals: item.id)
        .onHover { hovering in
            // The glyph swap is instant and unanimated, so Reduce Motion changes nothing here.
            isHovering = hovering
        }
        .onTapGesture { onSelect() }
        .transcriberPointer()
        .onKeyPress(.upArrow) { move(-1) }
        .onKeyPress(.downArrow) { move(1) }
        .onKeyPress(keys: [.return]) { press in
            guard !listKeysSuspended else { return .ignored }
            onInsert(press.modifiers.contains(.option) ? .title : .number)
            return .handled
        }
        .onDrag {
            // Option is read at the drag's first step, in the same turn the drag begins.
            TerminalDragSession.begin(choice: NSEvent.modifierFlags.contains(.option) ? .title : .number,
                                      meetingID: item.id)
        } preview: {
            Text(item.title)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .padding(TranscriberTheme.spacing8)
                .background(TranscriberTheme.backgroundRaised, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
        }
        .transcriberItemContextMenu(
            itemID: "terminal-meeting-\(item.id)",
            title: item.title,
            lazySections: {
                [TranscriberActionSection(id: "insert", title: "Insert into shell", actions: [
                    TranscriberAction(id: "insert-number", title: "Insert number", symbol: "number",
                                      isEnabled: isInsertEnabled) { onInsert(.number) },
                    TranscriberAction(id: "insert-title", title: "Insert title", symbol: "textformat",
                                      isEnabled: isInsertEnabled) { onInsert(.title) },
                ])]
            }
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(item.title), \(item.dateTimeText), #\(item.id)")
        .accessibilityHint("Return inserts the number. Option Return inserts the quoted title.")
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
        .accessibilityAction(named: "Insert number") { onInsert(.number) }
        .accessibilityAction(named: "Insert title") { onInsert(.title) }
    }

    /// The fixed slot both glyphs share, so the title never moves when the pointer crosses the row.
    private var glyphSlot: some View {
        Group {
            if isHovering {
                TranscriberGripDots()
                    .scaleEffect(0.5)
                    .foregroundStyle(TranscriberTheme.textTertiary)
            } else {
                TranscriberIcon(.fileText, size: TranscriberTheme.glyphSmall, weight: .line)
                    .foregroundStyle(TranscriberTheme.textTertiary)
            }
        }
        .frame(width: rem(TranscriberListMetrics.iconBoxSide), alignment: .center)
        .accessibilityHidden(true)
    }

    private func move(_ offset: Int) -> KeyPress.Result {
        guard !listKeysSuspended else { return .ignored }
        onMove(offset)
        return .handled
    }
}

/// A redraw that hands a row the same item, plate and insert state again describes
/// nothing new for it, so the list wraps each row equatable and only a changed row
/// draws again. The closures and the focus binding stay out of the comparison: they
/// address the same list storage and the same item every pass, and the row reads its
/// hover and the suspended-keys environment itself, so those still reach its body.
extension TerminalMeetingRow: Equatable {
    static func == (left: Self, right: Self) -> Bool {
        left.item == right.item
            && left.isSelected == right.isSelected
            && left.isInsertEnabled == right.isInsertEnabled
    }
}
