// ───────────────────────────────────────────────────────────────
// MODULE: People Table Layout
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The People page as a table: its columns and the order they give way in, the sort over the named
// people while the unnamed voices stay pinned on top, the words of a row and what each key does.
// MARK: - 1. IMPORTS
import AppKit
import Foundation
import TranscriberCore

// MARK: - 2. SORT
/// The columns of the People table, each one a sort.
enum PeopleSortKey: String, CaseIterable, Hashable {
    case name, email, source, contact, meetings, lastMet, voice

    var title: String {
        switch self {
        case .name: return "Name"
        case .email: return "Email"
        case .source: return "Source"
        case .contact: return "Contact · 30 days"
        case .meetings: return "Meetings"
        case .lastMet: return "Last met"
        case .voice: return "Voice"
        }
    }
}

struct PeopleSort: Equatable {
    var announcement: String {
        guard let column = PeopleTable.columns.first(where: { $0.key == key }) else { return key.title }
        return TranscriberInlineTableLayout.sortChipLabel(columnTitle: column.title, style: column.sortStyle ?? .text,
                                                      ascending: ascending)
    }

    var key: PeopleSortKey
    var ascending: Bool

    /// The people met most lately lead, until a person chooses another order.
    static let standard = PeopleSort(key: .lastMet, ascending: false)

    static let memory = TranscriberTableSortMemory(page: "people")

    static func load(_ memory: TranscriberTableSortMemory = Self.memory) -> PeopleSort {
        let stored: (key: PeopleSortKey, ascending: Bool) = memory.load(fallback: standard.key,
                                                                         fallbackAscending: standard.ascending)
        return PeopleSort(key: stored.key, ascending: stored.ascending)
    }

    func save(_ memory: TranscriberTableSortMemory = Self.memory) {
        memory.save(key, ascending: ascending)
    }
}

// MARK: - 3. TABLE
/// One cell of the People table: a person's id and the column. The name and the email edit.
typealias PeopleCell = TranscriberTableCell<String, PeopleSortKey>

enum PeopleTable {
    /// The resting width of each column, in points before the zoom. The Email
    /// column is the flexible one and takes what the fixed columns leave, down to its minimum.
    /// Name and Voice always show. In a narrow window the contact bar gives way first, then
    /// Source, Email, Last met and Meetings, so the name that renames and the voice that plays stay
    /// at every width. Headings stand flush with their column, as the cells do.
    /// How narrow a person can pull each column, in points on screen.
    @MainActor static var leastWidths: [PeopleSortKey: CGFloat] {
        Dictionary(uniqueKeysWithValues: columns.map { ($0.key, rem($0.minWidth)) })
    }

    static let columns: [TranscriberTableColumn<PeopleSortKey>] = [
        TranscriberTableColumn(key: .name, title: PeopleSortKey.name.title, minWidth: 200,
                          headerInset: -TranscriberInlineTableMetrics.cellInset),
        TranscriberTableColumn(key: .email, title: PeopleSortKey.email.title, minWidth: 120, dropOrder: 3,
                          headerInset: -TranscriberInlineTableMetrics.cellInset, wholeWidth: 180),
        TranscriberTableColumn(key: .source, title: PeopleSortKey.source.title, minWidth: 60, dropOrder: 2,
                          headerInset: -TranscriberInlineTableMetrics.cellInset),
        TranscriberTableColumn(key: .contact, title: PeopleSortKey.contact.title, minWidth: contactBarWidth,
                          dropOrder: 1, sortStyle: .number,
                          headerInset: -TranscriberInlineTableMetrics.cellInset),
        TranscriberTableColumn(key: .meetings, title: PeopleSortKey.meetings.title, minWidth: 56,
                          dropOrder: 5, sortStyle: .number, alignsTrailing: true,
                          headerInset: -TranscriberInlineTableMetrics.cellInset),
        TranscriberTableColumn(key: .lastMet, title: PeopleSortKey.lastMet.title, minWidth: 96,
                          dropOrder: 4, sortStyle: .date, alignsTrailing: true,
                          headerInset: -TranscriberInlineTableMetrics.cellInset),
        TranscriberTableColumn(key: .voice, title: PeopleSortKey.voice.title, minWidth: 96,
                          sortStyle: .number, headerInset: -TranscriberInlineTableMetrics.cellInset),
    ]

    /// The gap between two columns, in points before the zoom.
    static let columnGap: CGFloat = TranscriberStep.space16

    /// The point size of the table's cells: the caption role, so a two line row stays compact.
    static let cellTextSize: CGFloat = TranscriberStep.text13

    /// The column the open panel covers, since it shows the address itself. The Voice
    /// column stands beside the panel, and the width plan folds other columns before it.
    static let panelHiddenColumns: Set<PeopleSortKey> = [.email]

    /// The length of the contact bar in points before the zoom.
    static let contactBarWidth: CGFloat = 100

    /// The room the Email column keeps for its address in points before the zoom, so a short
    /// address shows whole even in a narrower column.
    static let emailWholeWidth: CGFloat = 180
    /// The longest count the Voice column is sized for, alongside the empty state.
    static let voiceWidthSample = "99 samples"
    static let voiceWidthSamples = [voiceWidthSample, "No voice yet"]

    /// The face of a row and the gap after it, in points before the zoom.
    static var faceSlotWidth: CGFloat { TranscriberAvatarSize.face.side + 8 }

    /// The cells Tab walks: a person's name, then their email.
    static let editableColumns: [PeopleSortKey] = [.name, .email]

    /// The widest values the Meetings and Voice columns are sized for, whatever the current rows
    /// hold, so a count and the play button sit at one x in every row and on every visit instead
    /// of shifting between "1 sample" and "3 samples" or between a short and a long list.
    static let meetingsWidthSample = "9999"

    /// The preferred width of each column in points at the current zoom, measured from the
    /// header and every row in the current sections, not only the rows a lazy stack has drawn.
    /// While an address is being typed its typed text is measured in place of the stored one.
    static func measuredWidths(for items: [PeopleListItem],
                               editingEmail: (personID: String, text: String)? = nil) -> [PeopleSortKey: CGFloat] {
        var names: [String] = []
        var emails: [String] = []
        var sources: [String] = []
        var meetings: [String] = [meetingsWidthSample]
        var lastMets: [String] = []
        var voices: [String] = voiceWidthSamples
        var titleWidth: CGFloat = 0
        for item in items {
            switch item {
            case .person(let person):
                names.append(person.displayName)
                if let editingEmail, editingEmail.personID == person.personID {
                    emails.append(editingEmail.text.isEmpty ? noEmailLabel : editingEmail.text)
                } else {
                    emails.append(person.email?.isEmpty == false ? (person.email ?? "") : noEmailLabel)
                }
                sources.append(sourceLabel(for: person))
                meetings.append("\(person.meetingCount)")
                lastMets.append(lastMetLabel(person.lastMetAt))
                voices.append(voiceLabel(person.sampleCount))
            case .voice(let voice):
                names.append(voice.speakerLabel)
                titleWidth = max(titleWidth, meetingLineWidth(voice.meetingTitle))
                meetings.append("1")
                lastMets.append(lastMetLabel(voice.createdAt))
                voices.append(voiceLabel(1))
            }
        }
        func sortable(_ key: PeopleSortKey) -> Bool { columns.first { $0.key == key }?.isSortable ?? false }
        func width(_ key: PeopleSortKey, _ values: [String], size: CGFloat = cellTextSize,
                   weight: NSFont.Weight = .regular, extra: CGFloat = 0) -> CGFloat {
            TranscriberTableMeasurement.preferredWidth(header: key.title, values: values, cellSize: size,
                                                  cellWeight: weight, sortable: sortable(key), extra: extra)
        }
        let zoom = TranscriberTheme.zoom.factor
        return [
            .name: max(width(.name, names, weight: .medium, extra: faceSlotWidth), titleWidth),
            .email: width(.email, emails),
            .source: width(.source, sources),
            .contact: width(.contact, [], extra: contactBarWidth),
            .meetings: width(.meetings, meetings, weight: .medium),
            .lastMet: width(.lastMet, lastMets, weight: .medium),
            // The extra is scaled inside, so the button goes back to unzoomed points here.
            .voice: width(.voice, voices, extra: (TranscriberTheme.glyphLarge + TranscriberTheme.spacing6) / zoom),
        ]
    }

    /// Where an unnamed voice's meeting title starts, past the face.
    static var meetingLineLeading: CGFloat { rem(faceSlotWidth) }

    /// The width the Name column needs to draw an unnamed voice's meeting title whole, in points at
    /// the current zoom: the face, then the title.
    static func meetingLineWidth(_ title: String) -> CGFloat {
        meetingLineLeading + TranscriberTableMeasurement.textWidth(title, size: meetingLineTextSize)
    }

    private static let meetingLineTextSize: CGFloat = TranscriberStep.text11

    /// The measured cells of one set of rows: the preferred width of every column and the widest
    /// meeting title an unnamed voice draws in the Name column. Measuring sets every cell in type,
    /// so these are kept between the steps of a resize and measured again only when the rows, the
    /// open edit, the day, the zoom or the font change.
    struct Measurements: Equatable {
        let widths: [PeopleSortKey: CGFloat]
        let titleWidth: CGFloat
        /// The width the address being typed needs to stand whole, or zero while none is typed.
        var typedEmailWidth: CGFloat = 0
    }

    /// The cells these rows need, measured once.
    static func measure(for items: [PeopleListItem],
                        editingEmail: (personID: String, text: String)? = nil) -> Measurements {
        let titleWidth = items.compactMap { item -> CGFloat? in
            if case .voice(let voice) = item { return meetingLineWidth(voice.meetingTitle) }
            return nil
        }.max() ?? 0
        let typed = editingEmail.flatMap { edit -> String? in
            let drawn = items.contains { item in
                if case .person(let person) = item { return person.personID == edit.personID }
                return false
            }
            guard drawn else { return nil }
            return edit.text.isEmpty ? noEmailLabel : edit.text
        }
        // The typed address stands in its field well, so it needs the well's insets as well.
        let typedWidth = typed.map { text in
            TranscriberTableMeasurement.textWidth(text, size: cellTextSize)
                + 2 * TranscriberInlineTableMetrics.cellInset * TranscriberTheme.zoom.factor
        } ?? 0
        return Measurements(widths: measuredWidths(for: items, editingEmail: editingEmail),
                            titleWidth: titleWidth, typedEmailWidth: typedWidth)
    }

    /// The People columns at `tableWidth`, the room between the table's side insets, from cells
    /// measured earlier. Each fixed column stands at its resting width and the flexible
    /// column takes the rest, so a resize step re-runs only this arithmetic and never sets a cell
    /// in type again. Columns give way in their drop order until the rest fit. The Meetings column
    /// also leaves whenever the Name column is too narrow for an unnamed voice's meeting title: a
    /// count is worth less than a whole title. The Email column shows while it holds its whole
    /// width and while an address being typed stands whole in it; an address too long for the
    /// column draws nothing there, so one long address never takes the column from everyone else,
    /// and a typed address moves to the line under the name instead of being cut.
    /// `hidesContact` takes the Contact column away while nobody was met in its thirty days.
    static func layout(measurements: Measurements, tableWidth: CGFloat, scale: CGFloat, panelOpen: Bool = false,
                       hidesContact: Bool = false) -> TranscriberTableColumnLayout<PeopleSortKey> {
        let shared = (TranscriberPageGrid.wideColumn - 2 * TranscriberStep.space20) * scale
        guard tableWidth > shared else {
            return narrowLayout(measurements: measurements, tableWidth: tableWidth, scale: scale,
                                panelOpen: panelOpen, hidesContact: hidesContact)
        }
        // Past the reading width one flexible column would open a hole before the counts and
        // dates, so the text columns take the room in proportion to the width their words need,
        // as the shared tables do. The change grows in over the first stretch of extra width.
        let base = narrowLayout(measurements: measurements, tableWidth: shared, scale: scale,
                                panelOpen: panelOpen, hidesContact: hidesContact)
        let textKeys = base.columns.map(\.key).filter { [.name, .email, .source].contains($0) }
        let need = textKeys.reduce(CGFloat(0)) { $0 + (measurements.widths[$1] ?? 0) }
        guard need > 0 else { return base }
        var widths: [PeopleSortKey: CGFloat] = [:]
        for column in base.columns { widths[column.key] = base.width(column.key) }
        let extra = tableWidth - shared
        let room = textKeys.reduce(extra) { $0 + (base.width($1) ?? 0) }
        let flex: PeopleSortKey = textKeys.contains(.email) && !panelOpen ? .email : .name
        let step = min(extra / (400 * scale), 1)
        var left = room
        for key in textKeys where key != flex {
            let resting = base.width(key) ?? 0
            let shares = room * (measurements.widths[key] ?? 0) / need
            let width = (resting + (shares - resting) * step).rounded(.down)
            widths[key] = width
            left -= width
        }
        widths[flex] = left.rounded(.down)
        return TranscriberTableColumnLayout(columns: base.columns, widths: widths)
    }

    private static func narrowLayout(measurements: Measurements, tableWidth: CGFloat, scale: CGFloat,
                                     panelOpen: Bool,
                                     hidesContact: Bool) -> TranscriberTableColumnLayout<PeopleSortKey> {
        let gap = columnGap * scale
        let base: [PeopleSortKey] = columns.map(\.key).filter { !(hidesContact && $0 == .contact) }
        var shown = panelOpen ? base.filter { !panelHiddenColumns.contains($0) } : base
        var nameWanted = 200 * scale

        func fixedWidth(_ key: PeopleSortKey) -> CGFloat {
            switch key {
            case .name: return nameWanted
            case .email: return 120 * scale
            case .source: return 60 * scale
            case .contact: return contactBarWidth * scale
            case .meetings: return 56 * scale
            // Wide enough for a whole date in figures of one width.
            case .lastMet: return 96 * scale
            case .voice: return 96 * scale
            }
        }
        func required(_ keys: [PeopleSortKey]) -> CGFloat {
            keys.reduce(CGFloat(0)) { $0 + fixedWidth($1) } + gap * CGFloat(max(keys.count - 1, 0))
        }
        func columnWidths() -> [PeopleSortKey: CGFloat] {
            let flex: PeopleSortKey = !panelOpen && shown.contains(.email) ? .email : .name
            var result: [PeopleSortKey: CGFloat] = [:]
            for key in shown where key != flex {
                result[key] = fixedWidth(key)
            }
            let others = result.values.reduce(CGFloat(0), +)
            result[flex] = max(tableWidth - others - gap * CGFloat(max(shown.count - 1, 0)), 0)
            return result
        }

        for key in [PeopleSortKey.contact, .source, .email, .lastMet, .meetings] {
            while required(shown) > tableWidth, shown.contains(key) {
                shown.removeAll { $0 == key }
            }
        }
        var widths = columnWidths()
        if shown.contains(.meetings), let nameWidth = widths[.name],
           nameWidth < measurements.titleWidth {
            shown.removeAll { $0 == .meetings }
            nameWanted = max(200 * scale, measurements.titleWidth)
            widths = columnWidths()
            if !panelOpen, shown.contains(.email), (widths[.email] ?? 0) < 120 * scale {
                let fixed = shown.filter { $0 != .name && $0 != .email }
                    .reduce(CGFloat(0)) { $0 + fixedWidth($1) }
                nameWanted = max(200 * scale,
                                 tableWidth - fixed - gap * CGFloat(max(shown.count - 1, 0)) - 120 * scale)
                widths = columnWidths()
            }
        }
        if shown.contains(.email), let emailWidth = widths[.email] {
            let need = max(measurements.typedEmailWidth, emailWholeWidth * scale)
            if emailWidth < need.rounded(.down) {
                shown.removeAll { $0 == .email }
                // Source and Contact left to make room for the address, so without it each comes
                // back where the table holds it and the name keeps a meeting title whole.
                for key in [PeopleSortKey.source, .contact]
                where !shown.contains(key) && !(panelOpen && panelHiddenColumns.contains(key)) {
                    let before = shown
                    shown = base.filter { shown.contains($0) || $0 == key }
                    let cuts = shown.contains(.meetings) && (columnWidths()[.name] ?? 0) < measurements.titleWidth
                    if required(shown) > tableWidth || cuts { shown = before }
                }
                widths = columnWidths()
            }
        }
        let total = widths.values.reduce(CGFloat(0), +) + gap * CGFloat(max(shown.count - 1, 0))
        if total > tableWidth, widths.values.reduce(CGFloat(0), +) > 0 {
            let squeeze = max(tableWidth - gap * CGFloat(max(shown.count - 1, 0)), 0)
                / widths.values.reduce(CGFloat(0), +)
            widths = widths.mapValues { $0 * squeeze }
        }
        var rounded: [PeopleSortKey: CGFloat] = [:]
        for key in shown {
            rounded[key] = (widths[key] ?? 0).rounded(.down)
        }
        let flex: PeopleSortKey = !panelOpen && shown.contains(.email) ? .email : .name
        if shown.contains(flex) {
            let leftover = tableWidth - gap * CGFloat(max(shown.count - 1, 0))
                - rounded.values.reduce(CGFloat(0), +)
            rounded[flex] = (rounded[flex] ?? 0) + max(leftover, 0)
        }
        return TranscriberTableColumnLayout(
            columns: columns.filter { rounded[$0.key] != nil },
            widths: rounded)
    }

    /// The People columns at `tableWidth`, measured from these rows.
    static func layout(for items: [PeopleListItem], tableWidth: CGFloat, scale: CGFloat,
                       editingEmail: (personID: String, text: String)? = nil, panelOpen: Bool = false)
        -> TranscriberTableColumnLayout<PeopleSortKey> {
        layout(measurements: measure(for: items, editingEmail: editingEmail),
               tableWidth: tableWidth, scale: scale, panelOpen: panelOpen)
    }

    /// Whether a resting address stands whole in an Email column of this width, in points at the
    /// current zoom. A cut address reads as another one, so the cell stays empty instead.
    static func showsRestingEmail(_ address: String, columnWidth: CGFloat) -> Bool {
        // The half point absorbs the rounding of a shared width, so an exact fit is not refused.
        TranscriberTableMeasurement.textWidth(address, size: cellTextSize) <= columnWidth + 0.5
    }

    /// Whether the line under the table about the contact bars stands: only while the bars show.
    static func showsBarFootnote(_ layout: TranscriberTableColumnLayout<PeopleSortKey>) -> Bool {
        layout.shows(.contact)
    }

    /// The spare room the Needs a name hint keeps after its words.
    private static let groupHintSlack: CGFloat = 6

    /// The width the column heading and count need before the Needs a name hint can fit whole.
    static func groupHintFits(note: String, title: String, count: Int, width: CGFloat) -> Bool {
        let zoom = TranscriberTheme.zoom.factor
        let titleWidth = TranscriberTableMeasurement.textWidth(title.uppercased(), size: TranscriberInlineTableMetrics.headerLabelSize,
                                                           weight: .semibold)
            + CGFloat(title.count) * 0.6 * zoom
        let countWidth = TranscriberTableMeasurement.textWidth("\(count)", size: TranscriberInlineTableMetrics.headerLabelSize, weight: .medium)
        let noteWidth = TranscriberTableMeasurement.textWidth(note, size: TranscriberInlineTableMetrics.headerLabelSize)
        let chrome = 2 * TranscriberTheme.spacing20 + rem(columnGap) + rem(groupHintSlack)
        return width >= titleWidth + countWidth + noteWidth + chrome
    }

    /// The rows of people in the chosen order. Names compare without case or accents, an empty
    /// email sorts last in both directions, and a tie falls back to the name and then the id, so
    /// the order never shifts between two reads of the same store.
    static func sorted(_ people: [PersonWithVoice], by sort: PeopleSort) -> [PersonWithVoice] {
        func byName(_ lhs: PersonWithVoice, _ rhs: PersonWithVoice) -> Bool {
            let order = lhs.displayName.compare(rhs.displayName, options: [.caseInsensitive, .diacriticInsensitive])
            if order != .orderedSame { return order == .orderedAscending }
            return lhs.personID < rhs.personID
        }
        return people.sorted { lhs, rhs in
            let order: ComparisonResult
            switch sort.key {
            case .name:
                order = lhs.displayName.compare(rhs.displayName, options: [.caseInsensitive, .diacriticInsensitive])
            case .email:
                switch (lhs.email?.isEmpty == false ? lhs.email : nil, rhs.email?.isEmpty == false ? rhs.email : nil) {
                case (nil, nil): order = .orderedSame
                // An empty email is not a value to sort by, so it stays at the end either way.
                case (nil, _): return false
                case (_, nil): return true
                case (let left?, let right?): order = left.compare(right, options: [.caseInsensitive])
                }
            case .source:
                order = compare(rank(lhs), rank(rhs))
            case .contact:
                order = compare(lhs.recentMeetingCount, rhs.recentMeetingCount)
            case .meetings:
                order = compare(lhs.meetingCount, rhs.meetingCount)
            case .lastMet:
                order = compare(lhs.lastMetAt, rhs.lastMetAt)
            case .voice:
                order = compare(lhs.sampleCount, rhs.sampleCount)
            }
            if order == .orderedSame { return byName(lhs, rhs) }
            return sort.ascending ? order == .orderedAscending : order == .orderedDescending
        }
    }

    private static func compare<Value: Comparable>(_ lhs: Value, _ rhs: Value) -> ComparisonResult {
        lhs < rhs ? .orderedAscending : (lhs > rhs ? .orderedDescending : .orderedSame)
    }

    /// Contacts first from A, as the strongest source of a name, then Calendar, Manual and Local,
    /// in the order the Source column reads them.
    private static func rank(_ person: PersonWithVoice) -> Int {
        if person.emailIsManual { return 2 }
        switch person.source {
        case .contacts: return 0
        case .calendar: return 1
        case .local: return 3
        }
    }

    /// The list sections in table order: the unnamed voices pinned above, newest first as the
    /// store reads them, then the people in the sort.
    static func sections(_ sections: [PeopleListSection], sort: PeopleSort) -> [PeopleListSection] {
        sections.map { section in
            guard section.id == "voices" else { return section }
            let people: [PersonWithVoice] = section.items.compactMap { if case .person(let person) = $0 { return person }; return nil }
            return PeopleListSection(id: section.id, title: section.title, items: sorted(people, by: sort).map(PeopleListItem.person))
        }
    }

    /// The group title over each section of the table.
    static func groupTitle(_ section: PeopleListSection) -> String {
        section.id == "unnamed" ? "Needs a name" : "People"
    }

    // MARK: - 4. CELL WORDS

    /// What a rename does, said where the name edits, since a new name reaches every meeting.
    static let renameNote = "Speaker names in every meeting follow the new name."

    /// What the Source column says.
    static func sourceLabel(_ source: MeetingPersonSource) -> String {
        switch source {
        case .contacts: return "Contacts"
        case .calendar: return "Calendar"
        case .local: return "Local"
        }
    }

    /// The Source chip of a person's row. The chip sits beside the email and says where that
    /// address came from, so a hand-set address reads Manual: it tells the reader no calendar
    /// sync will replace it, which Calendar or Local would not.
    static let manualSourceLabel = "Manual"

    static func sourceLabel(for person: PersonWithVoice) -> String {
        person.emailIsManual ? manualSourceLabel : sourceLabel(person.source)
    }

    /// The resting email cell and its placeholder while it edits.
    static let noEmailLabel = "No email"
    static let emailPlaceholder = "name@example.org"
    static let editEmailTitle = "Edit email"
    static let editEmailSubtitle = "Keeps the address separate from Contacts."

    /// Said under the address field of a person Contacts knows, where a typed address is easy to
    /// take for a change to the contact.
    static let contactsEmailNote = "Only this Mac uses the new address. Contacts stays unchanged. Clear the field to remove the override."

    static func emailNote(for person: PersonWithVoice, editing: Bool) -> String? {
        editing && person.namedByContacts ? contactsEmailNote : nil
    }

    /// A narrow table has no Email column, so the field takes its own line while it is edited.
    static func showsEmailLine(layout: TranscriberTableColumnLayout<PeopleSortKey>, editing: Bool) -> Bool {
        editing && !layout.shows(.email)
    }

    /// Where the email field, its correction and its note start. They stand under the Email column.
    /// A table without one starts them at the row's own edge, so the field spans the lit row and
    /// leaves no gap under the disclosure and the initials.
    static func emailLinesLeading(layout: TranscriberTableColumnLayout<PeopleSortKey>) -> CGFloat {
        guard layout.shows(.email) else { return 0 }
        return layout.columns.prefix { $0.key != .email }
            .reduce(CGFloat(0)) { $0 + (layout.width($1.key) ?? 0) + rem(columnGap) }
    }

    /// Under a field whose value the store could not write. The text is fine, so Save stays live.
    static let saveFailedMessage = "Couldn't save on this Mac. Try Save again."
    static let emptyNameMessage = "A name can't be empty"

    /// The red edge belongs to a value that has to change, not to a save that can be tried again.
    static func marksField(_ message: String?) -> Bool {
        message != nil && message != saveFailedMessage
    }

    /// What saving a typed email does: nothing for the stored value, a clear for an empty field,
    /// a save for a well formed address, or the inline correction to show under the cell.
    enum EmailCommit: Equatable {
        case unchanged
        case save(String)
        case clear
        case invalid(String)
    }

    static func emailCommit(text: String, original: String) -> EmailCommit {
        let value = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.lowercased() == original.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() { return .unchanged }
        if value.isEmpty { return .clear }
        guard MeetingPersonEmail.isValid(value) else { return .invalid(MeetingPersonEmail.formatMessage) }
        return .save(value.lowercased())
    }

    /// The Voice cell after the play button: "3 samples", or "No voice yet" for a person whose
    /// samples were all deleted.
    static func voiceLabel(_ samples: Int) -> String {
        samples == 0 ? "No voice yet" : PeopleListLogic.count(samples, "sample")
    }

    /// The Last met cell: "Today", or a date such as "09.12.2026".
    static func lastMetLabel(_ date: Date, now: Date = Date(), timeZone: TimeZone = .current) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        if calendar.isDate(date, inSameDayAs: now) { return "Today" }
        return TranscriberDateFormatting.listDate(date, timeZone: timeZone)
    }

    /// How many of the last 30 days' meetings included one person, as the bar says it on hover.
    static func contactLabel(_ count: Int, of total: Int) -> String {
        "\(count) of \(total) \(total == 1 ? "meeting" : "meetings") in the last 30 days"
    }

    /// The line under the table that says what the bars mean.
    static func contactFootnote(total: Int) -> String {
        guard total > 0 else { return "No meetings in the last 30 days." }
        guard total > 1 else {
            return "Each bar shows how many of your meetings in the last 30 days included that person. There is 1 meeting in the last 30 days."
        }
        return "Each bar shows how many of your \(total) meetings in the last 30 days included that person."
    }

    /// What VoiceOver reads for a person's row: every field in column order.
    static func accessibilityLabel(_ person: PersonWithVoice, recentTotal: Int = 0, now: Date = Date()) -> String {
        var parts = [person.displayName]
        if person.namedByContacts { parts.append("name from Contacts") }
        if let subtitle = person.subtitle { parts.append(subtitle) }
        parts.append(person.email.map { "email \($0)" } ?? "no email")
        parts.append("source \(sourceLabel(for: person))")
        parts.append(recentTotal > 0 ? contactLabel(person.recentMeetingCount, of: recentTotal)
                     : "no meetings in the last 30 days")
        parts.append(PeopleListLogic.count(person.meetingCount, "meeting"))
        parts.append("last met \(lastMetLabel(person.lastMetAt, now: now))")
        parts.append(voiceLabel(person.sampleCount))
        return parts.joined(separator: ", ")
    }

    /// What Rename does, or why it cannot: a name Contacts owns is set there.
    static let renameSubtitle = "Changes the local name on this Mac."
    static let contactsRenameSubtitle = "Contacts sets this name."

    static func renameSubtitle(for person: PersonWithVoice) -> String {
        person.namedByContacts ? contactsRenameSubtitle : renameSubtitle
    }

    /// Why Merge stays dimmed when no duplicate person shares a contact or email.
    static func mergeDisabledReason(candidateCount: Int) -> String? {
        candidateCount > 0 ? nil : "No matching duplicate found."
    }

    /// The separate destructive labels for a sample and for a voice. The sample row opens a page,
    /// so its caret says more follows and it takes no ellipsis.
    static let deleteSampleTitle = "Delete a sample"
    static let forgetVoiceTitle = "Forget voice…"

    /// The name cell of a voice nobody named: "Who is Speaker 3?".
    static func unnamedTitle(_ voice: UnnamedVoiceRow) -> String {
        "Who is \(voice.speakerLabel)?"
    }

    static func unnamedAccessibilityLabel(_ voice: UnnamedVoiceRow, now: Date = Date()) -> String {
        "\(voice.speakerLabel), not named yet, heard in \(voice.meetingTitle), \(lastMetLabel(voice.createdAt, now: now))"
    }

    /// The action bar's normal count over everyone in the library.
    static func barDetail(people: Int, unnamed: Int) -> String {
        let count = PeopleListLogic.peopleCount(people)
        switch unnamed {
        case 0: return count
        case 1: return "\(count), 1 voice needs a name"
        default: return "\(count), \(unnamed) voices need a name"
        }
    }

    // MARK: - 5. KEYS

    /// What a key does on the table.
    enum Outcome: Equatable {
        case moveUp, moveDown
        /// Return on a person: the panel opens, or closes on the row it already shows.
        case openCard
        /// Return on an unnamed voice: its meeting opens, where the label is named.
        case openVoiceMeeting
        /// Space: the selected row's voice plays, or stops.
        case play
        case commitCell, escapeCell
        case closeCard
        case clearQuery
        case toggleActions
        case itemMenu
        case action(TranscriberShortcut)
        case ignore
    }

    enum SelectedRow: Equatable {
        case person, voice, none
    }

    /// The table's keys: Return opens the person, Space plays the voice as Quick Look would
    /// preview a file, and Escape closes the panel before it clears the search. While a name holds
    /// the keyboard, Return saves and Escape reverts.
    static func outcome(for command: TranscriberListCommand, cellFocused: Bool, selected: SelectedRow,
                        hasQuery: Bool, hasRows: Bool, panelOpen: Bool = false) -> Outcome {
        if cellFocused {
            switch command {
            case .activate: return .commitCell
            case .escape: return .escapeCell
            case .shortcut(let shortcut) where shortcut == PeopleShortcuts.actions: return .toggleActions
            default: return .ignore
            }
        }
        switch command {
        case .moveUp: return hasRows ? .moveUp : .ignore
        case .moveDown: return hasRows ? .moveDown : .ignore
        case .activate:
            switch selected {
            case .person: return .openCard
            case .voice: return .openVoiceMeeting
            case .none: return .ignore
            }
        case .escape:
            if panelOpen { return .closeCard }
            return hasQuery ? .clearQuery : .ignore
        case .itemMenu:
            return hasRows ? .itemMenu : .ignore
        case .shortcut(let shortcut):
            if shortcut == PeopleShortcuts.play { return selected == .none ? .ignore : .play }
            if shortcut == PeopleShortcuts.actions { return .toggleActions }
            return .action(shortcut)
        }
    }

    static func playbackHint(available: Bool, playing: Bool, query: String, editing: Bool) -> String? {
        guard available, takesBareKeys(query: query, cellFocused: editing) else { return nil }
        return playing ? "Stop" : "Play"
    }

    /// Space plays only while the search field is empty, so a name with a space in it can still
    /// be typed.
    static func takesBareKeys(query: String, cellFocused: Bool) -> Bool {
        query.isEmpty && !cellFocused
    }
}

/// The measured cells of the People table, kept until the rows, the open edit, the day, the zoom
/// or the font change. A window resize changes none of them, so each step shares the new table
/// width out over the cells already measured instead of setting every cell of every row in type
/// again. The day is part of the key because a Last met label reads "Today" only on its day.
@MainActor
final class PeopleTableWidthMemory {
    private struct Key: Equatable {
        let items: [PeopleListItem]
        let editingPersonID: String?
        let editingText: String?
        let factor: CGFloat
        let day: Date
        let font: String
    }

    private var key: Key?
    private var kept: PeopleTable.Measurements?
    /// How often the cells were measured. A resize that changes no row measures nothing new.
    private(set) var measurementsMade = 0

    func layout(for items: [PeopleListItem], tableWidth: CGFloat, scale: CGFloat,
                factor: CGFloat = TranscriberTheme.zoom.factor, now: Date = Date(),
                editingEmail: (personID: String, text: String)? = nil,
                panelOpen: Bool = false,
                hidesContact: Bool = false) -> TranscriberTableColumnLayout<PeopleSortKey> {
        let next = Key(items: items, editingPersonID: editingEmail?.personID, editingText: editingEmail?.text,
                       factor: factor, day: Calendar.current.startOfDay(for: now), font: AppFonts.family)
        let measurements: PeopleTable.Measurements
        if next == key, let existing = kept {
            measurements = existing
        } else {
            measurements = PeopleTable.measure(for: items, editingEmail: editingEmail)
            key = next
            kept = measurements
            measurementsMade += 1
        }
        return PeopleTable.layout(measurements: measurements, tableWidth: tableWidth, scale: scale,
                                  panelOpen: panelOpen, hidesContact: hidesContact)
    }
}
