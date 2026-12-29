// ───────────────────────────────────────────────────────────────
// MODULE: Global Search Layout
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The keyboard list of the global search panel: the scope menu beside the search field, what one
// result row shows, which actions the panel lists and the keys the panel answers itself.
// MARK: - 1. IMPORTS
import SwiftUI
import TranscriberCore

// MARK: - 2. SHORTCUTS
enum GlobalSearchShortcuts {
    /// Return opens the selected result, or the meetings of the selected person.
    static let primary = TranscriberShortcut.returnKey
    static let actions = MeetingsBottomEdge.actionsShortcut

    /// Every key the panel answers itself. None may belong to a menu item.
    static let listShortcuts: [TranscriberShortcut] = [actions]
}

// MARK: - 3. SCOPE
/// What the search covers: everything, one kind of result, or the People directory. The scope
/// menu beside the search field lists them in the order the chips once did.
enum GlobalSearchScope: Hashable {
    case all
    case kind(GlobalSearchKind)
    case people

    /// All first, then every kind, with People right after Meetings.
    static var options: [GlobalSearchScope] {
        var options: [GlobalSearchScope] = [.all]
        for kind in GlobalSearchKind.allCases {
            options.append(.kind(kind))
            if kind == .meeting { options.append(.people) }
        }
        return options
    }

    init(_ request: GlobalSearchRequest) {
        if request.showsPeople {
            self = .people
        } else if let kind = request.kind {
            self = .kind(kind)
        } else {
            self = .all
        }
    }

    var label: String {
        switch self {
        case .all: return SearchCopy.Scope.all
        case .kind(let kind): return kind.searchLabel
        case .people: return SearchCopy.Scope.people
        }
    }

    /// The kind inside a sentence.
    var sentenceName: String {
        switch self {
        case .all: return SearchCopy.Scope.everything
        case .kind, .people: return label.lowercased()
        }
    }

    var symbol: String {
        switch self {
        case .all: return "square.grid.2x2"
        case .kind(let kind): return kind.listSymbol
        case .people: return "person.crop.circle"
        }
    }

    /// The request with this scope chosen. A chosen person is dropped, and People also clears the
    /// app filter it does not use, as the chips did.
    func applied(to request: GlobalSearchRequest) -> GlobalSearchRequest {
        var request = request
        request.person = nil
        switch self {
        case .all:
            request.showsPeople = false
            request.kind = nil
        case .kind(let kind):
            request.showsPeople = false
            request.kind = kind
        case .people:
            request.showsPeople = true
            request.kind = .meeting
            request.app = ""
        }
        return request
    }
}

// MARK: - 3b. SORT
/// The order of the results within each kind section. Date is the search's own order, newest
/// first after the title matches; Matches puts the items that mention the words most on top.
enum GlobalSearchSort: String, CaseIterable, Hashable {
    case date = "Date"
    case matches = "Matches"

    var symbol: String {
        switch self {
        case .date: return "calendar"
        case .matches: return "number"
        }
    }

    /// The word the sort menu and the scope chip show for the sort.
    var label: String {
        switch self {
        case .date: return SearchCopy.Sort.date
        case .matches: return SearchCopy.Sort.matches
        }
    }

    /// The sort trigger names the chosen order, so it is visible before anyone opens it.
    static func buttonTitle(_ sort: GlobalSearchSort) -> String {
        SearchCopy.Sort.buttonTitle(sort.label)
    }
}

// MARK: - 4. ROWS
/// Which columns a result row has room for. A narrow panel folds the match count first and then
/// moves the date to the second line.
enum GlobalSearchRowShape: Equatable {
    case full, withoutCount, dateBelow

    /// `width` is the panel's width in unzoomed points.
    static func forPanel(width: CGFloat) -> GlobalSearchRowShape {
        if width >= GlobalSearchPanelLayout.countColumnLeastWidth { return .full }
        return width >= GlobalSearchPanelLayout.dateColumnLeastWidth ? .withoutCount : .dateBelow
    }
}

/// One result as two lines: the kind icon, the title over the excerpt, then the match count and
/// the date in columns of their own.
struct GlobalSearchRow: Equatable {
    let id: String
    let icon: TranscriberListIcon
    let title: String
    let subtitle: String
    let accessories: [TranscriberListAccessory]
    /// The count a folded column no longer draws, which VoiceOver still reads.
    var spokenCount: String? = nil
}

enum GlobalSearchRowLogic {
    static func row(
        for result: GlobalSearchResult,
        shape: GlobalSearchRowShape = .full,
        now: Date = Date(),
        calendar: Calendar = .current,
        locale: Locale = .current
    ) -> GlobalSearchRow {
        let title = result.title.isEmpty ? result.kind.searchLabel : result.title
        // A meeting result names its day and its clock time in one value. Every other kind
        // keeps the day alone in its column.
        let isMeeting = result.kind == .meeting
        let stamp = isMeeting
            ? TranscriberDateFormatting.listDateTime(result.date, locale: locale, timeZone: calendar.timeZone)
            : dayText(result.date, now: now, calendar: calendar)
        var below = secondLine(for: result, title: title)
        let count = result.matchCount.flatMap { $0 > 0 ? TranscriberMatchCount.label($0) : nil }
        var accessories: [TranscriberListAccessory] = []
        // An uncounted row keeps the column, so every excerpt ends at one x.
        if shape == .full { accessories.append(.column(count ?? "", .matchCount)) }
        if shape == .dateBelow {
            below = [stamp, below].filter { !$0.isEmpty }.joined(separator: " · ")
        } else {
            accessories.append(.column(stamp, isMeeting ? .dateTime : .date))
        }
        return GlobalSearchRow(
            id: result.id,
            icon: .symbol(result.kind.rowSymbol),
            title: title,
            subtitle: below,
            accessories: accessories,
            spokenCount: shape == .full ? nil : count
        )
    }

    /// The day of a row: the word Today, else the date every list writes.
    static func dayText(_ date: Date, now: Date = Date(), calendar: Calendar = .current) -> String {
        calendar.isDate(date, inSameDayAs: now)
            ? SearchCopy.Row.today : TranscriberDateFormatting.listDate(date, timeZone: calendar.timeZone)
    }

    /// The line under a title: the excerpt with the app it came from in front of it, or the app
    /// alone where the excerpt only repeats the title.
    static func secondLine(for result: GlobalSearchResult, title: String) -> String {
        let excerpt = subtitle(excerpt: result.excerpt, title: title,
                               titleIsText: result.kind == .dictation || result.kind == .command)
        guard !result.appName.isEmpty else { return excerpt }
        guard excerpt.isEmpty else { return result.appName + " · " + excerpt }
        return result.kind == .dictation ? SearchCopy.Row.dictatedIn(result.appName) : result.appName
    }

    /// A recent meeting's second line: its present folder and its recorded length.
    static func recentMeetingLine(folderName: String?, durationSeconds: Double) -> String {
        [folderName ?? SearchCopy.Row.unfiled, MeetingsListFormatting.recordingLength(durationSeconds)]
            .compactMap { $0 }.joined(separator: " · ")
    }

    /// The flattened excerpt without the title it repeats: nothing when the excerpt is the title,
    /// stands inside it or is mostly the title again, only what follows when it begins with the
    /// whole title. Ellipses of a cut excerpt or title do not count in the comparison.
    /// `titleIsText` marks a result whose title is the first words of its own text, such as a
    /// dictation, so an excerpt that opens where the title ends repeats it too.
    static func subtitle(excerpt: String, title: String, titleIsText: Bool = false) -> String {
        let flat = flattened(excerpt)
        let shown = withoutEllipses(flat), plain = withoutEllipses(flattened(title))
        guard !shown.isEmpty else { return "" }
        guard !plain.isEmpty else { return flat }
        let loose: String.CompareOptions = [.caseInsensitive, .diacriticInsensitive]
        if plain.range(of: shown, options: loose) != nil { return "" }
        if let range = shown.range(of: plain, options: loose) {
            let rest = shown[range.upperBound...]
            if range.lowerBound == shown.startIndex, let next = rest.first, !next.isLetter, !next.isNumber {
                return rest.trimmingCharacters(in: .whitespaces.union(.punctuationCharacters))
            }
            // A title that is most of the excerpt is repeated by it. A title a longer sentence only
            // mentions is not.
            return plain.count * 2 >= shown.count ? "" : flat
        }
        return titleIsText && opensOnEnd(of: plain, shown) ? "" : flat
    }

    /// The shortest run of shared words that counts as the title's end said again.
    static let shortestRepeat = 12

    private static func flattened(_ text: String) -> String {
        text.replacingOccurrences(of: "\n", with: " ").trimmingCharacters(in: .whitespaces)
    }

    private static func withoutEllipses(_ text: String) -> String {
        var text = text[...]
        while true {
            if text.hasPrefix("…") || text.hasPrefix(" ") { text = text.dropFirst() }
            else if text.hasSuffix("…") || text.hasSuffix(" ") { text = text.dropLast() }
            else if text.hasPrefix("...") { text = text.dropFirst(3) }
            else if text.hasSuffix("...") { text = text.dropLast(3) }
            else { return String(text) }
        }
    }

    /// Whether `excerpt` opens with the words `title` ends on, in a run long enough to read as the
    /// same sentence: at least half of the excerpt, from the start of a word.
    private static func opensOnEnd(of title: String, _ excerpt: String) -> Bool {
        let shortest = max(shortestRepeat, excerpt.count / 2)
        var start = title.startIndex
        while start < title.endIndex, title[start...].count >= shortest {
            if start == title.startIndex || title[title.index(before: start)].isWhitespace,
               excerpt.range(of: String(title[start...]),
                             options: [.caseInsensitive, .diacriticInsensitive, .anchored]) != nil {
                return true
            }
            start = title.index(after: start)
        }
        return false
    }

    /// A section's title with its count, such as "Meetings · 6", with a plus while more can load.
    static func sectionTitle(kind: GlobalSearchKind, count: Int, hasMore: Bool) -> String {
        "\(kind.searchLabel) · \(count)" + (hasMore ? "+" : "")
    }

    /// The most results one search without a person lists.
    static let resultLimit = 100

    /// Whether more results exist than the list holds, so every section count is a lower bound.
    static func isCut(count: Int, hasPerson: Bool, hasMore: Bool) -> Bool {
        hasMore || (!hasPerson && count >= resultLimit)
    }

    /// The foot's left side: how many rows the list holds and whether there are more, or the way
    /// to start while nothing is typed. While the rows do not answer what is typed, and after an
    /// error, it says nothing.
    static func countLine(count: Int, showsPeopleList: Bool, hasPerson: Bool, hasMore: Bool,
                          hasCompleted: Bool = true, isSettled: Bool = true) -> String {
        guard isSettled else { return "" }
        guard hasCompleted else { return SearchCopy.Foot.typeToSearch }
        if hasPerson && hasMore { return SearchCopy.Foot.meetingsMore(count) }
        if !showsPeopleList && !hasPerson && count >= resultLimit { return SearchCopy.Foot.topResults }
        if showsPeopleList { return SearchCopy.Foot.people(count) }
        return SearchCopy.Foot.results(count)
    }

    /// Copy shown before a query is typed, above the kinds the search can start with.
    static var preSearchMessage: String { SearchCopy.Scope.preSearchAll }
    /// The field's placeholder, following the chosen kind so the words never contradict the scope.
    static func searchPlaceholder(for scope: GlobalSearchScope) -> String {
        scope == .all ? SearchCopy.Scope.placeholderAll : SearchCopy.Scope.placeholder(scope.sentenceName)
    }
    /// The same sentence once a kind is chosen, so it never promises more than the search covers.
    static func preSearchMessage(for scope: GlobalSearchScope) -> String {
        scope == .all ? preSearchMessage : SearchCopy.Scope.preSearch(scope.sentenceName)
    }
    /// The kinds offered before a query is typed. All is what the field already searches.
    static var startScopes: [GlobalSearchScope] { GlobalSearchScope.options.filter { $0 != .all } }
    /// The kinds the empty field offers for the chosen scope. Once a kind narrows the search, All
    /// stands last as the way back, so no other button moves for it.
    static func offeredScopes(for scope: GlobalSearchScope) -> [GlobalSearchScope] {
        scope == .all ? startScopes : startScopes + [.all]
    }
    /// Whether the kinds stand as chips under the field. Before a search the start buttons name
    /// them, and one person's meetings are not a kind.
    static func showsScopeChips(showsStartChoices: Bool, isPreviewing: Bool, hasPerson: Bool) -> Bool {
        !showsStartChoices && !isPreviewing && !hasPerson
    }

    /// The indices, in list order, of the dictations whose words need a second line. A dictation
    /// is its words, so it shows on up to two lines. Other titles stay on one.
    static func tallRows(_ results: [GlobalSearchResult], panelWidth: CGFloat) -> Set<Int> {
        let room = GlobalSearchPanelLayout.titleRoom(panelWidth: panelWidth)
        var tall: Set<Int> = []
        for (index, result) in results.enumerated() where result.kind == .dictation {
            let width = TranscriberTableMeasurement.textWidth(
                result.title.replacingOccurrences(of: "\n", with: " "),
                size: TranscriberStep.text13, weight: .medium)
            if width > room * TranscriberTheme.zoom.factor { tall.insert(index) }
        }
        return tall
    }

    /// Copy of a search that is running, and of the error and no-match states' way on.

    /// The error as a title, without the full stop it carries as a sentence.
    static func errorTitle(_ reason: String) -> String {
        reason.hasSuffix(".") ? String(reason.dropLast()) : reason
    }

    /// Whether a kind, date or app filter narrows the search, which decides whether a no-match
    /// state offers Clear filters.
    static func hasActiveFilters(scope: GlobalSearchScope, period: GlobalSearchPeriod, app: String) -> Bool {
        if scope != .all { return true }
        if period != .all { return true }
        return !app.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// The no-match sentence for a complete response, naming the words that found nothing. A list
    /// of one person's meetings has no typed words to name.
    static func noMatchMessage(query: String) -> String {
        let query = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return query.isEmpty ? SearchCopy.Row.noMatches : SearchCopy.Row.noMatchesFor(query)
    }

    /// The results with each kind kept together, the kinds in the fixed section order and each
    /// kind's results in their own order, so the list reads in kind sections and the arrow keys
    /// walk it as drawn.
    static func groupedByKind(_ results: [GlobalSearchResult]) -> [GlobalSearchResult] {
        sections(results).flatMap(\.results)
    }

    /// The results grouped by kind and, within each kind, in the chosen order: the search's own
    /// date order, or the most matches first with the date order breaking ties.
    static func grouped(_ results: [GlobalSearchResult], sort: GlobalSearchSort) -> [GlobalSearchResult] {
        sections(results).flatMap { section -> [GlobalSearchResult] in
            guard sort == .matches else { return section.results }
            return section.results.enumerated().sorted { lhs, rhs in
                let left = lhs.element.matchCount ?? 0, right = rhs.element.matchCount ?? 0
                return left == right ? lhs.offset < rhs.offset : left > right
            }.map(\.element)
        }
    }

    /// A person row's gray accessory: how many meetings they are in.
    static func meetingCountLabel(_ count: Int) -> String {
        SearchCopy.Row.meetingCount(count)
    }

    /// The fixed order of the kind sections: meetings and dictations first, as the
    /// mockup lists them, then the other kinds in their declared order.
    static let sectionOrder: [GlobalSearchKind] = {
        let lead: [GlobalSearchKind] = [.meeting, .dictation]
        return lead + GlobalSearchKind.allCases.filter { !lead.contains($0) }
    }()

    /// One section per kind that came back, in the fixed kind order, each keeping its results'
    /// ranked order.
    static func sections(_ results: [GlobalSearchResult]) -> [(kind: GlobalSearchKind, results: [GlobalSearchResult])] {
        var byKind: [GlobalSearchKind: [GlobalSearchResult]] = [:]
        for result in results { byKind[result.kind, default: []].append(result) }
        return sectionOrder.compactMap { kind in byKind[kind].map { (kind, $0) } }
    }
}

// MARK: - 5. ACTIONS
/// One command of the panel as the action panel lists it, without what it does.
struct GlobalSearchActionItem: Equatable {
    enum ID: Equatable {
        case open, showMeetings, copyText, backToResults, backToPeople, showMore
        case removeRecent, clearRecentSearches, clearRecentOpened
        case scope(GlobalSearchScope)
        case period(GlobalSearchPeriod)
    }

    let id: ID
    let title: String
    let symbol: String
    var shortcut: TranscriberShortcut? = nil
    var isEnabled = true
    var mark: TranscriberActionMark = .none
}

/// Where the panel stands when the action panel opens.
struct GlobalSearchActionContext: Equatable {
    var scope: GlobalSearchScope = .all
    var period: GlobalSearchPeriod = .all
    var hasSelection = false
    var showsPeopleList = false
    var hasPerson = false
    var hasMore = false
    var isPreviewing = false
    var canCopyPreview = false
    var appFilter = ""
    /// The lists under the empty field stand in place of results.
    var showsRecents = false
    var hasRecentSearches = false
    var hasRecentOpened = false
}

enum GlobalSearchActionLogic {
    /// Whether a narrowing filter is active, so the search offers Clear filters on no matches.
    static func hasActiveFilters(_ context: GlobalSearchActionContext) -> Bool {
        GlobalSearchRowLogic.hasActiveFilters(scope: context.scope, period: context.period, app: context.appFilter)
    }

    /// The first section: what Return does, then copy, more meetings and the ways back. A
    /// preview offers its copy first.
    static func primary(_ context: GlobalSearchActionContext) -> [GlobalSearchActionItem] {
        if context.isPreviewing {
            var items = [
                GlobalSearchActionItem(id: .copyText, title: SearchCopy.copyText, symbol: "doc.on.doc",
                                       isEnabled: context.canCopyPreview),
            ]
            if context.hasMore {
                items.append(GlobalSearchActionItem(id: .showMore, title: SearchCopy.showMoreMeetings, symbol: "ellipsis"))
            }
            items.append(GlobalSearchActionItem(id: .backToResults, title: SearchCopy.backToResults, symbol: "chevron.left"))
            return items
        }
        var items: [GlobalSearchActionItem] = []
        if context.showsRecents {
            return [
                GlobalSearchActionItem(id: .open, title: SearchCopy.open, symbol: "arrow.up.right.square",
                                       shortcut: GlobalSearchShortcuts.primary, isEnabled: context.hasSelection),
                GlobalSearchActionItem(id: .removeRecent, title: SearchCopy.Action.removeFromRecent, symbol: "xmark.circle",
                                       isEnabled: context.hasSelection),
            ]
        }
        if context.showsPeopleList {
            items.append(GlobalSearchActionItem(id: .showMeetings, title: SearchCopy.showMeetings, symbol: "person.wave.2",
                                                shortcut: GlobalSearchShortcuts.primary, isEnabled: context.hasSelection))
        } else {
            items.append(GlobalSearchActionItem(id: .open, title: SearchCopy.open, symbol: "arrow.up.right.square",
                                                shortcut: GlobalSearchShortcuts.primary, isEnabled: context.hasSelection))
        }
        if context.canCopyPreview {
            items.append(GlobalSearchActionItem(id: .copyText, title: SearchCopy.copyText, symbol: "doc.on.doc"))
        }
        if context.hasMore {
            items.append(GlobalSearchActionItem(id: .showMore, title: SearchCopy.showMoreMeetings, symbol: "ellipsis"))
        }
        if context.hasPerson {
            items.append(GlobalSearchActionItem(id: .backToPeople, title: SearchCopy.backToPeople, symbol: "chevron.left"))
        }
        return items
    }

    /// The commands that empty a recent list, for each list that holds something.
    static func recentClears(_ context: GlobalSearchActionContext) -> [GlobalSearchActionItem] {
        var items: [GlobalSearchActionItem] = []
        if context.hasRecentSearches {
            items.append(GlobalSearchActionItem(id: .clearRecentSearches, title: SearchCopy.Action.clearLastSearches, symbol: "trash"))
        }
        if context.hasRecentOpened {
            items.append(GlobalSearchActionItem(id: .clearRecentOpened, title: SearchCopy.Action.clearLastOpened, symbol: "trash"))
        }
        return items
    }

    /// The scope choices with the mark column on the current one, so the row keeps its icon.
    static func scopes(_ context: GlobalSearchActionContext) -> [GlobalSearchActionItem] {
        GlobalSearchScope.options.map { scope in
            GlobalSearchActionItem(id: .scope(scope), title: scope.label, symbol: scope.symbol,
                                   mark: scope == context.scope ? .on : .off)
        }
    }

    /// The date ranges with the mark column on the current one. The People list has none.
    static func periods(_ context: GlobalSearchActionContext) -> [GlobalSearchActionItem] {
        guard !context.showsPeopleList || context.hasPerson else { return [] }
        return GlobalSearchPeriod.allCases.map { period in
            GlobalSearchActionItem(id: .period(period), title: period.label, symbol: "calendar",
                                   mark: period == context.period ? .on : .off)
        }
    }
}

// MARK: - 6. KEYS
/// Focus rules that keep typing and list movement apart: the list answers arrows and Return only
/// while the search field holds the caret and no input method is composing text.
enum GlobalSearchFocusLogic {
    static func routesListKey(fieldFocused: Bool, composing: Bool) -> Bool {
        fieldFocused && !composing
    }
}

enum GlobalSearchKeyLogic {
    enum Outcome: Equatable {
        /// Left to the search field.
        case passThrough
        /// Move the selection by one row.
        case move(Int)
        /// Open the selected result.
        case open
        /// Empty a typed query, or close the panel when the field is empty.
        case escape
        case toggleActions
        case itemMenu
        case action(TranscriberShortcut)
    }

    /// What a key does while the action panel is closed. The panel's field is the shared search
    /// field, so the panel moves, opens and closes from its key monitor, and leaves every key to
    /// an input method that is still composing.
    static func outcome(for command: TranscriberListCommand) -> Outcome {
        switch command {
        case .moveUp: return .move(-1)
        case .moveDown: return .move(1)
        case .activate: return .open
        case .escape: return .escape
        case .itemMenu: return .itemMenu
        case .shortcut(let shortcut):
            return shortcut == GlobalSearchShortcuts.actions ? .toggleActions : .action(shortcut)
        }
    }
}

// MARK: - 6b. TRANSITION
/// How the panel comes and goes: an opacity fade only, no slide and no scale, quick enough to
/// read as instant, and no animation at all with Reduce Motion on.
enum GlobalSearchTransition {
    static let duration: TimeInterval = TranscriberMotion.navigationDuration

    static func animation(reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .easeOut(duration: duration)
    }

    static var transition: AnyTransition { .opacity }

    /// The dimmed window behind the panel, as the approved mockup draws it: black at 60 percent.
    static let scrimOpacity: Double = TranscriberTheme.opacityStrong
    /// The panel's distance from the top of the window. Its shadow is the spotlight elevation.
    static let topInset: CGFloat = 80
    /// The room at each side of the panel and under it, on screen: the page gutter of a window
    /// this wide.
    @MainActor static func sideInset(windowWidth: CGFloat, factor: CGFloat = TranscriberTheme.zoom.factor) -> CGFloat {
        TranscriberFluidLength.pageGutter.points(width: windowWidth, factor: factor)
    }

    /// The panel's leading edge in drawn points. The panel centres over the content beside
    /// the sidebar, so it follows the sidebar when the sidebar is wide, narrow or hidden.
    /// The page gutter stays at both sides of the window, so a narrow window still holds
    /// the whole panel. `sidebarWidth` is the drawn width of the inline sidebar column.
    @MainActor static func panelLeading(windowWidth: CGFloat, sidebarWidth: CGFloat, panelWidth: CGFloat,
                                          factor: CGFloat = TranscriberTheme.zoom.factor) -> CGFloat {
        let gutter = sideInset(windowWidth: windowWidth, factor: factor)
        let contentLeading = sidebarWidth > 0 ? sidebarWidth + TranscriberTheme.hairline : 0
        let centred = contentLeading + (windowWidth - contentLeading - panelWidth) / 2
        return min(max(centred, gutter), max(gutter, windowWidth - gutter - panelWidth))
    }
}

// MARK: - 6. PANEL SIZE
/// A cut list in unzoomed points: the whole rows it shows and the panel that holds them over the
/// More below line.
struct GlobalSearchListFit: Equatable {
    let rows: CGFloat
    let panel: CGFloat
}

/// The panel's size in unzoomed points: a 680 point floating window, as tall as what it lists.
/// The search line, the action bar, the section headers and the two line rows add up, from three
/// rows' room at the least to the 580 point cap.
enum GlobalSearchPanelLayout {
    static let width: CGFloat = 680
    static let maximumHeight: CGFloat = 580
    static let searchLineHeight: CGFloat = 56
    static let rowHeight = TranscriberRowHeight.twoLine.height
    static let recentSearchHeight = TranscriberRowHeight.menu.height
    /// The room over the first section title of a list.
    static let listTopPadding: CGFloat = TranscriberStep.space4
    /// The least panel widths, in unzoomed points, that keep the match count column, the date
    /// column and the count in the foot beside its keys.
    static let countColumnLeastWidth: CGFloat = 520
    static let dateColumnLeastWidth: CGFloat = 420
    static let footCountLeastWidth: CGFloat = 420
    /// The kinds under the recent lists before their first layout measures them.
    static let startBlockHeight: CGFloat = 128
    static let actionBarHeight: CGFloat = 38
    /// The foot label starts on the edge of the search glyph and the section headings.
    static let footLeadingInset: CGFloat = TranscriberStep.space16
    static let sectionHeaderHeight: CGFloat = 27
    static let listBottomPadding: CGFloat = TranscriberStep.space8
    static let showMoreHeight: CGFloat = 44
    /// What a second title line adds to a row.
    static let secondTitleLineHeight: CGFloat = 17
    /// The kind chips before their first layout measures them.
    static let chipRowHeight: CGFloat = 40
    /// What the glyph, the count and date columns, the insets and the gaps take of a result row,
    /// so what is left is the room of its title.
    static let titleRoomLost: CGFloat = 300
    static func titleRoom(panelWidth: CGFloat) -> CGFloat { max(0, panelWidth - titleRoomLost) }
    /// The room over the first person, in a list without section titles.
    static let peopleListTopPadding: CGFloat = TranscriberStep.space6
    /// The app filter row and a line that says something is unavailable.
    static let filterRowHeight: CGFloat = 44
    static let messageRowHeight: CGFloat = 44
    static let minimumRows = 3
    /// How long a search may run before the word Searching shimmers, so a quick answer never
    /// flashes it.
    static let shimmerDelay: Duration = .milliseconds(300)

    static var minimumHeight: CGFloat {
        searchLineHeight + actionBarHeight + listTopPadding + sectionHeaderHeight
            + CGFloat(minimumRows) * rowHeight + listBottomPadding
    }

    /// The list area of an empty, no match or error block: that of the shortest list, so these
    /// states and the start stand in a panel of one height.
    static var emptyStateHeight: CGFloat { minimumHeight - searchLineHeight - actionBarHeight }

    /// Room between the search line and the top of an open action panel, and between the
    /// panel and the action bar.
    static let actionPanelTopGap: CGFloat = 7
    static let actionPanelBottomGap: CGFloat = TranscriberStep.space6

    /// The root action panel's height estimate before its first layout measure, so the sheet grows
    /// to its 283 point open state instead of clamping the panel on the first frame.
    static let rootActionPanelHeight: CGFloat = 184

    /// The panel with its list area set to the empty, no match or error block.
    static func emptyHeight(extraLines: CGFloat = 0) -> CGFloat {
        min(maximumHeight, searchLineHeight + actionBarHeight + extraLines + emptyStateHeight)
    }

    /// The bottom edge of every row from the top of a list: the results in sections of these
    /// sizes, each under its title, or `people` in one run under the top padding.
    static func rowEdges(sections: [Int] = [], people: Int = 0, tall: Set<Int> = []) -> [CGFloat] {
        var y: CGFloat = people > 0 ? peopleListTopPadding : listTopPadding
        var edges: [CGFloat] = []
        var index = 0
        for rows in sections {
            y += sectionHeaderHeight
            for _ in 0..<rows {
                y += rowHeight + (tall.contains(index) ? secondTitleLineHeight : 0)
                index += 1
                edges.append(y)
            }
        }
        for _ in 0..<people {
            y += rowHeight
            edges.append(y)
        }
        return edges
    }

    /// The bottom edge of every recent row from the top of the list, each list under its title.
    /// A list with nothing in it takes no room.
    static func recentEdges(searches: Int, meetings: Int) -> [CGFloat] {
        var y = listTopPadding
        var edges: [CGFloat] = []
        for (rows, height) in [(searches, recentSearchHeight), (meetings, rowHeight)] where rows > 0 {
            y += sectionHeaderHeight
            for _ in 0..<rows {
                y += height
                edges.append(y)
            }
        }
        return edges
    }

    /// The panel before a search with no recent lists: as high as the line and its buttons need.
    static func startHeight(startBlock: CGFloat, extraLines: CGFloat = 0) -> CGFloat {
        min(maximumHeight, searchLineHeight + actionBarHeight + extraLines + startBlock)
    }

    /// The panel with the recent lists and the kinds under them, never past the cap.
    static func recentHeight(searches: Int, meetings: Int, startBlock: CGFloat, extraLines: CGFloat = 0) -> CGFloat {
        let list = (recentEdges(searches: searches, meetings: meetings).last ?? 0) + startBlock + listBottomPadding
        return min(maximumHeight, max(minimumHeight, searchLineHeight + actionBarHeight + extraLines + list))
    }

    /// How a list longer than a panel of `panel` points is cut: on the last whole row that leaves
    /// room for the More below line, with the panel drawn exactly that high. `chrome` is what the
    /// panel holds beside the list and `trailing` what the list holds under its last row. Nil
    /// when every row shows.
    static func listFit(panel: CGFloat, chrome: CGFloat, edges: [CGFloat], trailing: CGFloat = 0) -> GlobalSearchListFit? {
        let room = panel - chrome
        // Half a point of slack, so a height that was scaled and divided again is not a cut.
        guard let last = edges.last, last + trailing > room + 0.5,
              let rows = edges.last(where: { $0 <= room - TranscriberListMetrics.actionPanelMoreHeight }) else { return nil }
        return GlobalSearchListFit(rows: rows, panel: chrome + rows + TranscriberListMetrics.actionPanelMoreHeight)
    }

    /// Which sections, of these row counts, a cut after `shownRows` points goes through: their
    /// head is drawn over fewer rows than it counts. A section wholly under the cut shows no head
    /// at rest and all its rows once scrolled to, so it is not one of them.
    static func sectionsCut(sections: [Int], shownRows: CGFloat?) -> [Bool] {
        var y = listTopPadding
        return sections.map { rows in
            y += sectionHeaderHeight
            let first = y
            y += CGFloat(rows) * rowHeight
            guard let shownRows else { return false }
            return shownRows > first && shownRows < y - 0.5
        }
    }

    /// The height with an action panel of `panelHeight` open above the bar: the fitted height
    /// when the panel already fits, otherwise just enough, never past the cap.
    static func height(withActionPanel panelHeight: CGFloat, over fitted: CGFloat) -> CGFloat {
        let needed = searchLineHeight + actionPanelTopGap + panelHeight + actionPanelBottomGap + actionBarHeight
        return min(maximumHeight, max(fitted, needed))
    }

    /// The most height an open action panel may take between the search line and the action bar
    /// at a given panel height, so its lower edge, filter row and footer stay visible.
    static func actionPanelMaximumHeight(panelHeight: CGFloat) -> CGFloat {
        max(120, panelHeight - searchLineHeight - actionPanelTopGap - actionBarHeight - actionPanelBottomGap)
    }

    /// The drawn height of the panel. Over the window it never grows past the room it has, so its
    /// last row and its foot stay inside. Over a bare screen it keeps its height at 100 percent.
    static func drawnHeight(content: CGFloat, zoom: CGFloat, available: CGFloat, inWindow: Bool) -> CGFloat {
        min(content * zoom, inWindow ? max(0, available) : max(content, available))
    }

    /// `fillsCap` is for content with no row count to fit, such as a preview, which takes the full
    /// height.
    static func height(sections: Int, rows: Int, hasMore: Bool = false, extraLines: CGFloat = 0, fillsCap: Bool = false) -> CGFloat {
        if fillsCap { return maximumHeight }
        let list = (sections > 0 ? listTopPadding : 0) + CGFloat(sections) * sectionHeaderHeight
            + CGFloat(rows) * rowHeight + listBottomPadding + (hasMore ? showMoreHeight : 0)
        return min(maximumHeight, max(minimumHeight, searchLineHeight + actionBarHeight + extraLines + list))
    }
}
