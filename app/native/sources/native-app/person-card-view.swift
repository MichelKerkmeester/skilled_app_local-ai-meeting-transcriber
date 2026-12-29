// ───────────────────────────────────────────────────────────────
// MODULE: Person Panel
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The panel beside the People table for one person: which person and tab it shows, what it reads
// for them, the words it draws and its Card, Details, Timeline and Voice tabs.
// MARK: - 1. IMPORTS
import SwiftUI
import TranscriberCore

// MARK: - 2. STATE
/// The tabs of the panel, in the order they stand.
enum PersonPanelTab: String, CaseIterable, Hashable {
    case card, details, timeline, voice

    var title: String {
        switch self {
        case .card: return PeopleCopy.Panel.cardTab
        case .details: return PeopleCopy.Panel.detailsTab
        case .timeline: return PeopleCopy.Panel.timelineTab
        case .voice: return PeopleCopy.Panel.voiceTab
        }
    }
}

/// Which person the panel shows, by id and never by name, and on which tab.
struct PersonPanelState: Equatable {
    private(set) var personID: String?
    var tab: PersonPanelTab = .card

    var isOpen: Bool { personID != nil }

    /// A click on a row. A panel that is already open keeps its tab for the next person.
    mutating func open(_ id: String) {
        if personID == nil { tab = .card }
        personID = id
    }

    /// Return on a row: it closes the panel on the person it already shows.
    mutating func toggle(_ id: String) {
        if personID == id { close() } else { open(id) }
    }

    /// The selection moved. An open panel goes with it and closes on a voice without a name.
    mutating func follow(personID id: String?) {
        guard isOpen else { return }
        if let id { open(id) } else { close() }
    }

    mutating func close() { personID = nil }

    /// Where the panel stands: beside the table while a list's least width is left there, else
    /// over the whole page.
    static func coversPage(pageWidth: CGFloat, panelWidth: CGFloat, scale: CGFloat) -> Bool {
        pageWidth > 0 && pageWidth - panelWidth < listMinimumWidth * scale
    }

    /// The least width of the list left beside the panel, in points before the zoom.
    static let listMinimumWidth: CGFloat = 400
}

// MARK: - 3. DATA
/// One unticked task of a meeting's notes that this person owns.
struct PersonTask: Sendable, Equatable, Identifiable {
    let meetingID: Int64
    let line: Int
    let text: String
    let due: String?

    var id: String { "\(meetingID):\(line)" }
}

/// One meeting of the person with its one line.
struct PersonTimelineRow: Sendable, Equatable, Identifiable {
    let id: Int64
    let title: String
    let date: Date?
    let line: String?
}

/// Everything the panel reads for one person.
struct PersonPanelData: Sendable, Equatable {
    var personID: String
    /// The recorded length of their meetings in the last 30 days.
    var togetherSeconds: Double = 0
    /// Their share of the measured speaking seconds in those meetings, nil when no voice was.
    var talkShare: Double? = nil
    var tasks: [PersonTask] = []
    var timeline: [PersonTimelineRow] = []
    var hasMore = false
    /// The typed details of this person, read with the rest in the same store read.
    var details = PersonDetails()
    /// False when the details tables do not stand yet, so the tab says so instead of empty.
    var detailsAvailable = true
    /// The departments already typed for people, for the Department choices.
    var departments: [String] = []
}

// MARK: - 4. LOGIC
enum PersonPanelLogic {
    /// The room between the name, with Edit and the cross on its line, and the facts under it.
    static let headGap: CGFloat = TranscriberStep.space8

    /// The meetings the timeline reads at a time.
    // token-exempt(stepValue): the timeline page count is a number of meetings not a text size
    static let pageSize = 20
    /// The meetings the Card tab lists.
    static let recentLimit = 3
    /// The days the contact bar, Talk time and Together look back.
    static let windowDays = 30

    static func since(_ now: Date) -> Date { now.addingTimeInterval(-Double(windowDays) * 86_400) }

    /// The notes a meeting's page shows: the summary, or what was typed when there is none.
    static func notes(formatted: String, manual: String) -> (text: String, isManual: Bool) {
        formatted.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? (manual, true) : (formatted, false)
    }

    /// Whether a task's owner is this person: the whole name, or the first name alone when no
    /// other person on the page has that first name.
    static func owns(_ owner: String?, name: String, others: [String]) -> Bool {
        guard let owner = owner?.trimmingCharacters(in: .whitespaces), !owner.isEmpty else { return false }
        func same(_ lhs: String, _ rhs: String) -> Bool {
            lhs.compare(rhs, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
        }
        if same(owner, name) { return true }
        let first = PeopleListLogic.firstName(name)
        return same(owner, first) && !others.contains { same(PeopleListLogic.firstName($0), first) }
    }

    static func openTasks(meetingID: Int64, notes: String, name: String, others: [String]) -> [PersonTask] {
        MeetingNotesStructure.parse(notes).actions
            .filter { !$0.isDone && owns($0.owner, name: name, others: others) }
            .map { PersonTask(meetingID: meetingID, line: $0.line, text: plain($0.text), due: $0.due) }
    }

    /// The timeline line of a meeting: the count of the person's open tasks there, else its first
    /// decision, else nothing.
    static func line(openTasks: Int, notes: String) -> String? {
        if openTasks > 0 { return openTasksLine(openTasks) }
        return MeetingNotesStructure.parse(notes).decisions.first.map { plain($0.text) }
    }

    static func openTasksLine(_ count: Int) -> String {
        PeopleCopy.Panel.openTasksLine(count)
    }

    /// Words of a note without their inline marks.
    static func plain(_ text: String) -> String {
        NotesInlineParser.words(text)
    }

    /// The notes with the task on `line` ticked, or nil when that line no longer holds it.
    static func ticked(_ notes: String, task: PersonTask) -> String? {
        let current = MeetingNotesStructure.parse(notes).action(forLine: task.line)
        guard let current, !current.isDone, plain(current.text) == task.text else { return nil }
        return MeetingNotesCheckbox.toggled(notes, line: task.line)
    }

    static func talkLabel(_ share: Double?) -> String {
        share.map { "\(Int(($0 * 100).rounded()))%" } ?? PeopleCopy.Panel.notMeasuredDash
    }

    static func togetherLabel(_ seconds: Double) -> String {
        FolderBrowserLogic.recordedLabel(seconds) ?? PeopleCopy.Panel.zeroDuration
    }

    static func dueLabel(_ due: String, timeZone: TimeZone = .current) -> String {
        let parts = due.split(separator: "-").compactMap { Int($0) }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        guard parts.count == 3,
              let date = calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2])) else { return due }
        return TranscriberDateFormatting.listDate(date, timeZone: timeZone)
    }

    /// "09.12.2026 9:53": the day and the clock time in one value.
    static func stamp(_ date: Date?, locale: Locale = .current, timeZone: TimeZone = .current) -> String {
        guard let date else { return "" }
        return TranscriberDateFormatting.listDateTime(date, locale: locale, timeZone: timeZone)
    }

    // MARK: Writes

    /// Ticks a task in the notes its meeting page shows, with the page's own write. False when the
    /// notes changed or could not be saved.
    @MainActor
    static func write(_ task: PersonTask, controller: TranscriberController) -> Bool {
        guard let meeting = controller.meeting(id: task.meetingID) else { return false }
        let document = notes(formatted: meeting.formattedNotes, manual: controller.typedManualNotes(for: meeting))
        guard let changed = ticked(document.text, task: task) else { return false }
        if document.isManual {
            return controller.updateMeetingManualNotes(id: task.meetingID, notes: changed)
        }
        return controller.updateMeetingNotes(id: task.meetingID, notes: changed, replacing: document.text) == .saved
    }

    // MARK: Reads

    /// Reads the panel of one person. Call it off the main thread. The meetings of the person
    /// are read once, and the tasks and the first timeline page come from that one read, so a
    /// change of person parses each meeting's notes once.
    static func read(databaseURL: URL, personID: String, name: String, others: [String], now: Date) throws -> PersonPanelData {
        let store = DictationStore(databaseURL: databaseURL)
        let time = try store.personTime(personID: personID, since: since(now))
        let all = try store.personMeetingNotes(personID: personID, limit: Int(Int32.max))
        var tasks: [PersonTask] = []
        for meeting in all {
            let document = notes(formatted: meeting.formattedNotes, manual: meeting.manualNotes).text
            tasks += openTasks(meetingID: meeting.meetingID, notes: document, name: name, others: others)
        }
        let pageRows = timelineRows(Array(all.prefix(pageSize + 1)), name: name, others: others)
        let page = (rows: Array(pageRows.prefix(pageSize)), hasMore: pageRows.count > pageSize)
        let available = (try? store.personDetailsAvailable()) ?? false
        let details = available ? try store.personDetails(personID: personID) : PersonDetails()
        let departments = available ? try store.personDetailDepartments() : []
        return PersonPanelData(personID: personID, togetherSeconds: time.together,
                               talkShare: time.spoken > 0 && time.measured > 0 ? time.spoken / time.measured : nil,
                               tasks: tasks, timeline: page.rows, hasMore: page.hasMore,
                               details: details, detailsAvailable: available, departments: departments)
    }

    static func timelinePage(databaseURL: URL, personID: String, name: String, others: [String],
                             offset: Int) throws -> (rows: [PersonTimelineRow], hasMore: Bool) {
        // One row beyond the page proves more meetings follow.
        let meetings = try DictationStore(databaseURL: databaseURL)
            .personMeetingNotes(personID: personID, limit: pageSize + 1, offset: offset)
        let rows = timelineRows(meetings, name: name, others: others)
        return (Array(rows.prefix(pageSize)), meetings.count > pageSize)
    }

    /// The whole span of one Timeline jump in one store read, newest first. Call it off the
    /// main thread.
    static func timelineRange(databaseURL: URL, personID: String, name: String, others: [String],
                              from: Date, until: Date) throws -> [PersonTimelineRow] {
        let meetings = try DictationStore(databaseURL: databaseURL)
            .personMeetingNotes(personID: personID, from: from, until: until)
        return timelineRows(meetings, name: name, others: others)
    }

    /// The rows of one set of meeting notes: the title and date of each meeting with its line
    /// of open tasks or its first decision.
    static func timelineRows(
        _ meetings: [(meetingID: Int64, title: String, startTime: String,
                      formattedNotes: String, manualNotes: String)],
        name: String, others: [String]
    ) -> [PersonTimelineRow] {
        meetings.map { meeting in
            let document = notes(formatted: meeting.formattedNotes, manual: meeting.manualNotes).text
            let open = openTasks(meetingID: meeting.meetingID, notes: document, name: name, others: others).count
            return PersonTimelineRow(id: meeting.meetingID,
                                     title: meeting.title.isEmpty ? PeopleCopy.Panel.untitledMeeting : meeting.title,
                                     date: MeetingBrowserLogic.parseDate(meeting.startTime),
                                     line: line(openTasks: open, notes: document))
        }
    }
}

// MARK: - 4b. TIMELINE PERIODS AND WEEKS
/// One jump of the Timeline tab. A jump names a month: the month of now, the month before it,
/// the same month a year ago, or a month the picker chose.
enum PersonTimelinePeriod: Equatable {
    case thisMonth, lastMonth, lastYear
    case month(year: Int, month: Int)

    /// The year and month the jump stands on, for the picker button and its title.
    func anchor(now: Date, calendar: Calendar = .current) -> (year: Int, month: Int) {
        let parts = calendar.dateComponents([.year, .month], from: now)
        let year = parts.year ?? 0, month = parts.month ?? 1
        switch self {
        case .thisMonth: return (year, month)
        case .lastMonth:
            return month > 1 ? (year, month - 1) : (year - 1, 12)
        case .lastYear: return (year - 1, month)
        case .month(let chosenYear, let chosenMonth): return (chosenYear, chosenMonth)
        }
    }

    /// The span a jump loads: the whole ISO weeks the month touches, with the week before the
    /// month's first week standing whole beside it, so a month that opens mid-week still reads
    /// from a Monday. The end is the Monday after the week the next month opens in.
    func range(now: Date, calendar: Calendar = .current) -> (from: Date, until: Date) {
        let anchor = anchor(now: now, calendar: calendar)
        let first = calendar.date(from: DateComponents(year: anchor.year, month: anchor.month, day: 1))
            ?? now
        let next = calendar.date(byAdding: .month, value: 1, to: first) ?? first
        let start = PersonTimelineLogic.monday(of: first, calendar: calendar)
            .addingTimeInterval(-7 * 86_400)
        let end = PersonTimelineLogic.monday(of: next, calendar: calendar)
            .addingTimeInterval(7 * 86_400)
        return (start, end)
    }

    /// The words of the picker button, such as Dec 2026.
    func pickerTitle(now: Date, calendar: Calendar = .current, locale: Locale = .current) -> String {
        let anchor = anchor(now: now, calendar: calendar)
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = locale
        formatter.dateFormat = "LLL yyyy"
        let date = calendar.date(from: DateComponents(year: anchor.year, month: anchor.month, day: 1)) ?? now
        return formatter.string(from: date)
    }

    /// The words for a span with no meeting in it.
    func emptyLine(now: Date, calendar: Calendar = .current, locale: Locale = .current) -> String {
        switch self {
        case .thisMonth: return PeopleCopy.Timeline.noMeetingsThisMonth
        case .lastMonth: return PeopleCopy.Timeline.noMeetingsLastMonth
        case .lastYear: return PeopleCopy.Timeline.noMeetingsLastYear
        case .month:
            let formatter = DateFormatter()
            formatter.calendar = calendar
            formatter.locale = locale
            formatter.dateFormat = "LLLL yyyy"
            let anchor = anchor(now: now, calendar: calendar)
            let date = calendar.date(from: DateComponents(year: anchor.year, month: anchor.month, day: 1)) ?? now
            return PeopleCopy.Timeline.noMeetingsInMonth(formatter.string(from: date))
        }
    }
}

/// One ISO week of the Timeline with its meetings, newest week first.
struct PersonTimelineWeek: Identifiable, Equatable {
    let monday: Date?
    let number: Int?
    let year: Int?
    let rangeLabel: String
    let rows: [PersonTimelineRow]

    var id: String { monday.map { "\(Int($0.timeIntervalSince1970))" } ?? "nodate" }
}

/// The week and search rules of the Timeline tab as pure values.
enum PersonTimelineLogic {
    /// The Monday that opens the ISO week a date stands in, at the start of its day.
    static func monday(of date: Date, calendar: Calendar = .current) -> Date {
        var iso = Calendar(identifier: .iso8601)
        iso.timeZone = calendar.timeZone
        iso.locale = calendar.locale
        let day = calendar.startOfDay(for: date)
        let weekday = iso.component(.weekday, from: day)
        let daysBack = (weekday + 5) % 7
        return calendar.date(byAdding: .day, value: -daysBack, to: day) ?? day
    }

    /// The rows in ISO weeks, newest first. A row with no date stands last under no week.
    static func weeks(of rows: [PersonTimelineRow], calendar: Calendar = .current,
                      locale: Locale = .current) -> [PersonTimelineWeek] {
        var byMonday: [Date: [PersonTimelineRow]] = [:]
        var undated: [PersonTimelineRow] = []
        for row in rows {
            if let date = row.date {
                byMonday[monday(of: date, calendar: calendar), default: []].append(row)
            } else {
                undated.append(row)
            }
        }
        var weeks = byMonday.keys.sorted(by: >).map { monday -> PersonTimelineWeek in
            let weekRows = byMonday[monday] ?? []
            var iso = Calendar(identifier: .iso8601)
            iso.timeZone = calendar.timeZone
            iso.locale = calendar.locale
            return PersonTimelineWeek(monday: monday,
                                      number: iso.component(.weekOfYear, from: monday),
                                      year: iso.component(.yearForWeekOfYear, from: monday),
                                      rangeLabel: rangeLabel(monday: monday, calendar: calendar, locale: locale),
                                      rows: weekRows)
        }
        if !undated.isEmpty {
            weeks.append(PersonTimelineWeek(monday: nil, number: nil, year: nil,
                                            rangeLabel: PeopleCopy.Timeline.noDate, rows: undated))
        }
        return weeks
    }

    /// The dates a week covers: the day and month words within one month, both months across
    /// two, and both years across a year turn.
    static func rangeLabel(monday: Date, calendar: Calendar = .current, locale: Locale = .current) -> String {
        let sunday = calendar.date(byAdding: .day, value: 6, to: monday) ?? monday
        func dayMonth(_ date: Date) -> String {
            let formatter = DateFormatter()
            formatter.calendar = calendar
            formatter.locale = locale
            formatter.dateFormat = "d LLLL"
            return formatter.string(from: date)
        }
        func full(_ date: Date) -> String {
            let formatter = DateFormatter()
            formatter.calendar = calendar
            formatter.locale = locale
            formatter.dateFormat = "d LLLL yyyy"
            return formatter.string(from: date)
        }
        let startYear = calendar.component(.year, from: monday)
        let endYear = calendar.component(.year, from: sunday)
        if startYear != endYear { return "\(full(monday)) to \(full(sunday))" }
        if calendar.component(.month, from: monday) != calendar.component(.month, from: sunday) {
            return "\(dayMonth(monday)) to \(dayMonth(sunday))"
        }
        let month = DateFormatter()
        month.calendar = calendar
        month.locale = locale
        month.dateFormat = "LLLL"
        return "\(calendar.component(.day, from: monday)) to \(calendar.component(.day, from: sunday)) \(month.string(from: monday))"
    }

    /// Whether a search word stands in the title or the line of a row.
    static func matches(_ row: PersonTimelineRow, query: String) -> Bool {
        let terms = TranscriberSearchHighlightLogic.terms(in: query)
        guard !terms.isEmpty else { return false }
        let texts = [row.title, row.line].compactMap { $0 }
        return texts.contains { text in
            !TranscriberSearchHighlightLogic.ranges(in: text, terms: terms).isEmpty
        }
    }

    /// The rows a search keeps, in their order. An empty search keeps every row.
    static func filtered(_ rows: [PersonTimelineRow], query: String) -> [PersonTimelineRow] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return rows }
        return rows.filter { matches($0, query: trimmed) }
    }

    /// The rows a chosen jump keeps. With no jump every row stands, and a row with no
    /// date stands only then.
    static func inPeriod(_ rows: [PersonTimelineRow], period: PersonTimelinePeriod?, now: Date,
                         calendar: Calendar = .current) -> [PersonTimelineRow] {
        guard let period else { return rows }
        let span = period.range(now: now, calendar: calendar)
        return rows.filter { row in
            guard let date = row.date else { return false }
            return date >= span.from && date < span.until
        }
    }

    /// The words of one row with the search hits marked in the shared tint.
    static func marked(_ text: String, query: String) -> AttributedString {
        TranscriberSearchHighlightLogic.attributed(
            text, terms: TranscriberSearchHighlightLogic.terms(in: query))
    }
}

/// The Timeline row sizes: the date column the titles stand clear of, and the drawn row step.
private enum PersonTimelineMetrics {
    static var dateColumnWidth: CGFloat { rem(112) }
    static var rowHeight: CGFloat { rem(38) }
}

// MARK: - 5. PANEL
/// The person beside the table: face, name and the words under it over the four tabs, and the
/// action of the open tab at the head beside the cross. It draws what it is given and reports
/// what was pressed.
struct PersonPanelView: View {
    let person: PersonWithVoice
    /// Nil until the first read of this person lands.
    let data: PersonPanelData?
    let failed: Bool
    @Binding var tab: PersonPanelTab
    let samples: [PersonVoiceSample]
    let samplesLoaded: Bool
    let playingSampleID: Int64?
    var now = Date()
    /// Set when the panel covers the page.
    var width: CGFloat? = nil
    /// The Details edit form, owned by the host so its head can save and cancel it.
    var detailsEditing = false
    var detailsEditMode: PersonDetailsEditMode = .full
    var detailsSaveReady = true
    var detailsDraft: PersonDetailsDraft? = nil
    var detailsFocusField: PersonDetailsField? = nil
    var detailsFocusToken = 0
    /// The Details row that takes the keyboard back after it was closed.
    var detailsReturnField: PersonDetailsField? = nil
    var onSubmitDetailsRow: () -> Void = {}
    var onDetailsRowFocus: (Bool) -> Void = { _ in }
    var detailsPendingRemovalID: UUID? = nil
    var detailsPictureHoveredCustomIndex: Int? = nil
    var detailsPictureRemovedCustom: PersonDetailsDraft.Custom? = nil
    var detailsPictureRemovedIndex = 0
    var detailsPictureAsk = false
    var onRemoveDetailsCustom: ((Int) -> Void)? = nil
    /// The open note field, owned by the host so its words outlive the panel. Nil while the
    /// stored note reads at rest.
    var noteDraft: PersonNoteDraft? = nil
    /// Set while the host asks before it leaves this person with changed words.
    var leavePrompt: String? = nil
    var onKeepEditing: () -> Void = {}
    var onDiscardChanges: () -> Void = {}
    var onBeginDetailsEdit: (PersonDetailsField?) -> Void = { _ in }
    var onAddDetailsField: (PersonDetailsGroup) -> Void = { _ in }
    var onDetailsDraftChange: (PersonDetailsDraft) -> Void = { _ in }
    var onSaveDetails: () -> Void = {}
    var onCancelDetails: () -> Void = {}
    var onNoteChange: (PersonNoteDraft?) -> Void = { _ in }
    var onSaveNote: () -> Void = {}
    let onClose: () -> Void
    let onEdit: () -> Void
    let onRetry: () -> Void
    let onTick: (PersonTask) -> Void
    let onOpenMeeting: (Int64) -> Void
    let onLoadMore: () -> Void
    let onPlay: (PersonVoiceSample) -> Void
    let onDelete: (PersonVoiceSample) -> Void
    let onForget: () -> Void
    /// The Timeline jump and its search, owned by the host so a jump loads its span there.
    var timelinePeriod: Binding<PersonTimelinePeriod?> = .constant(.thisMonth)
    var timelineQuery: Binding<String> = .constant("")
    /// Whether the month picker stands under the jump chips, owned by the host so Escape closes it first.
    var timelinePickerOpen: Binding<Bool> = .constant(false)
    /// The meetings of the chosen span, or nil while the first page of the panel stands.
    var timelineRows: [PersonTimelineRow]? = nil
    var timelineLoaded = false

    @FocusState private var noteFocused: Bool
    @FocusState private var detailsEditFocused: Bool
    @FocusState private var timelineSearchFocused: Bool
    @State private var timelinePickerMonth = Date()

    /// Under the name: the typed job title and company when either stands, and the count
    /// of meetings beside them, as the table row reads them.
    private var facts: String {
        let meetings = PeopleListLogic.count(person.meetingCount, PeopleCopy.Panel.meetingWord)
        guard let subtitle = person.subtitle else { return meetings }
        return "\(subtitle) · \(meetings)"
    }

    /// The main action of the open tab at the head, beside the cross: Edit at rest, and
    /// Cancel and Save while the Details form stands open. On Details at rest Edit opens
    /// that form, and on the other tabs it renames the person.
    private var headAccessory: AnyView? {
        if detailsEditing, detailsEditMode == .full {
            return AnyView(HStack(spacing: TranscriberTheme.spacing8) {
                Button(action: onCancelDetails) {
                    TranscriberButtonLabel(PeopleCopy.cancel)
                }
                .buttonStyle(.transcriber(.secondary, size: .compact))
                .fixedSize(horizontal: true, vertical: false)
                .transcriberHelp(PeopleCopy.cancel)
                Button(action: onSaveDetails) {
                    TranscriberButtonLabel(PeopleCopy.save)
                }
                .buttonStyle(.transcriber(.secondary, size: .compact))
                .fixedSize(horizontal: true, vertical: false)
                .disabled(!detailsSaveReady)
                .transcriberHelp(PeopleCopy.save)
            })
        }
        let title = tab == .details ? PeopleCopy.DetailsTab.editDetails : PeopleCopy.edit
        return AnyView(
            Button(action: tab == .details ? { onBeginDetailsEdit(nil) } : onEdit) {
                TranscriberButtonLabel(PeopleCopy.edit, leading: .pencilSimple)
            }
            .buttonStyle(.transcriber(.secondary, size: .compact))
            .fixedSize(horizontal: true, vertical: false)
            .focused($detailsEditFocused)
            .transcriberHelp(title)
            .accessibilityLabel(title))
    }

    var body: some View {
        TranscriberDetailPane(
            title: person.displayName,
            facts: facts,
            titleFont: TranscriberTheme.title3Semibold(),
            titleGap: PersonPanelLogic.headGap,
            storedWidth: width,
            onClose: onClose,
            headAccessory: headAccessory,
            leading: {
                TranscriberAvatar(name: person.displayName, size: TranscriberAvatarSize.card.side,
                                  fontSize: TranscriberAvatarSize.card.initialsSize)
            },
            top: {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                    if let leavePrompt { leaveQuestion(leavePrompt) }
                    TranscriberUnderlineTabs(options: PersonPanelTab.allCases, selection: $tab,
                                             accessibilityLabel: PeopleCopy.Panel.viewsOf(person.displayName), title: \.title)
                }
            },
            content: { content },
            empty: { EmptyView() })
        .onChange(of: detailsEditing) { _, isEditing in
            // The keyboard returns to Edit, where the next press starts again. The button stands
            // only after this update, so the focus follows it.
            // A row closed with Escape or Cancel keeps the keyboard instead.
            if !isEditing, tab == .details, detailsReturnField == nil {
                DispatchQueue.main.async { detailsEditFocused = true }
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        if failed {
            TranscriberNotice(style: .failure, message: PeopleCopy.Panel.readFailed,
                              actionTitle: PeopleCopy.tryAgain, action: onRetry)
        }
        switch tab {
        case .card: card
        case .details: detailsTab
        case .timeline: timeline
        case .voice: voice
        }
    }

    /// Keep editing is the safe choice and stands first.
    private func leaveQuestion(_ prompt: String) -> some View {
        TranscriberNotice(style: .warning, title: PeopleCopy.Leave.title, message: prompt,
                          actionTitle: PeopleCopy.Leave.keepEditing, action: onKeepEditing,
                          secondaryActionTitle: PeopleCopy.Leave.discardChanges, secondaryAction: onDiscardChanges,
                          secondaryIsDestructive: true, titleTakesInk: true)
    }

    private var detailsTab: some View {
        PersonDetailsView(
            personName: person.displayName,
            details: data?.details,
            available: data?.detailsAvailable ?? true,
            editing: detailsEditing,
            draft: detailsDraft,
            departments: data?.departments ?? [],
            now: now,
            editMode: detailsEditMode,
            saveReady: detailsSaveReady,
            pendingRemovalCustomID: detailsPendingRemovalID,
            initialRemovedCustom: detailsPictureRemovedCustom,
            initialRemovedIndex: detailsPictureRemovedIndex,
            pictureAsk: detailsPictureAsk,
            pictureHoveredCustomIndex: detailsPictureHoveredCustomIndex,
            pendingFocusField: detailsFocusField,
            pendingFocusToken: detailsFocusToken,
            returnFocusField: detailsReturnField,
            onSubmitRow: onSubmitDetailsRow,
            onRowFocus: onDetailsRowFocus,
            onBeginEdit: onBeginDetailsEdit,
            onAddField: onAddDetailsField,
            onDraftChange: onDetailsDraftChange,
            onSave: onSaveDetails,
            onCancel: onCancelDetails,
            onRemoveCustom: onRemoveDetailsCustom)
    }

    // MARK: Card

    private var card: some View {
        Group {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                emailLine
                // Both boxes take the taller one's height, so a caption that wraps keeps them equal.
                HStack(spacing: TranscriberTheme.spacing8) {
                    figure(PersonPanelLogic.talkLabel(data?.talkShare), PeopleCopy.Panel.talkTime)
                    figure(PersonPanelLogic.togetherLabel(data?.togetherSeconds ?? 0), PeopleCopy.Panel.together30Days)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            TranscriberDetailSection(title: PeopleCopy.Panel.openWith(PeopleListLogic.firstName(person.displayName)),
                                     count: data.map(\.tasks.count)) {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(data?.tasks ?? []) { task in taskRow(task) }
                    if data?.tasks.isEmpty == true { quietLine(PeopleCopy.Panel.noOpenTasks) }
                }
            }
            TranscriberDetailSection(title: PeopleCopy.Panel.recentMeetings) {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach((data?.timeline ?? []).prefix(PersonPanelLogic.recentLimit)) { meeting in
                        meetingRow(meeting)
                    }
                    if data?.timeline.isEmpty == true { quietLine(PeopleCopy.Panel.noMeetingsYet) }
                }
            }
            TranscriberDetailSection(title: PeopleCopy.Panel.note) {
                noteSection
            }
        }
    }

    /// The note about this person, typed on the Card tab. A click, or the Edit action on it,
    /// opens the field; Save keeps the words and Cancel puts the stored note back.
    @ViewBuilder
    private var noteSection: some View {
        let stored = data?.details.note
        if let noteDraft {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                TextEditor(text: noteBinding(noteDraft))
                    .font(TranscriberTheme.caption())
                    .scrollContentBackground(.hidden)
                    .focused($noteFocused)
                    .frame(minHeight: rem(TranscriberRowHeight.twoLine.height * 2))
                    .transcriberTextArea(isFocused: noteFocused)
                    .accessibilityLabel(PeopleCopy.Panel.noteAbout(person.displayName))
                if let failure = noteDraft.failure {
                    PeopleErrorLine(message: failure)
                }
                HStack(spacing: TranscriberTheme.spacing8) {
                    Button { onNoteChange(nil) } label: { TranscriberButtonLabel(PeopleCopy.cancel) }
                        .buttonStyle(.transcriber(.secondary, size: .regular))
                    Button(action: onSaveNote) { TranscriberButtonLabel(PeopleCopy.save) }
                        .buttonStyle(.transcriber(.primary, size: .regular))
                        .disabled(noteDraft.saving || noteDraft.text == (stored ?? ""))
                }
            }
            // The field is built again after another tab, so only the keyboard is set here
            // and the typed words stay as the host holds them.
            .onAppear { DispatchQueue.main.async { noteFocused = true } }
        } else {
            Button { beginNote(stored) } label: {
                Text(stored ?? PeopleCopy.Panel.addANote)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(stored == nil ? TranscriberTheme.textTertiary : TranscriberTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.transcriber(.quiet))
            .accessibilityLabel(stored.map { PeopleCopy.Panel.noteAbout(person.displayName, note: $0) }
                                 ?? PeopleCopy.Panel.addNoteAbout(person.displayName))
            .accessibilityHint(PeopleCopy.Panel.noteHint)
            .accessibilityAction(named: PeopleCopy.Panel.editNote) { beginNote(stored) }
        }
    }

    private func noteBinding(_ draft: PersonNoteDraft) -> Binding<String> {
        Binding(get: { draft.text }, set: { text in
            var next = draft
            next.text = text
            next.failure = nil
            onNoteChange(next)
        })
    }

    private func beginNote(_ stored: String?) {
        onNoteChange(PersonNoteDraft(personID: person.personID, stored: stored ?? "", text: stored ?? ""))
    }

    private var emailLine: some View {
        HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing8) {
            Text(person.email ?? PeopleTable.noEmailLabel)
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(person.email == nil ? TranscriberTheme.textTertiary : TranscriberTheme.textPrimary)
                .transcriberCut(person.email ?? PeopleTable.noEmailLabel)
                .minimumScaleFactor(0.85)
                .truncationMode(.middle)
                .transcriberHelp(person.email ?? PeopleTable.noEmailLabel)
                .textSelection(.enabled)
            Spacer(minLength: 0)
            Text(PeopleCopy.Panel.from(PeopleTable.sourceLabel(for: person)))
                .font(TranscriberTheme.metadata())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .transcriberCut(PeopleCopy.Panel.from(PeopleTable.sourceLabel(for: person)))
                .fixedSize()
        }
        .accessibilityElement(children: .combine)
    }

    private func figure(_ value: String, _ label: String) -> some View {
        TranscriberCard(style: .raised, inset: TranscriberTheme.spacing12, border: TranscriberTheme.listHairline) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                Text(value)
                    .font(TranscriberTheme.title3Semibold())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .monospacedDigit()
                    .transcriberCut(value)
                Text(label)
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(PeopleCopy.Panel.figureLabel(label, value))
    }

    private func taskRow(_ task: PersonTask) -> some View {
        Toggle(isOn: Binding(get: { false }, set: { if $0 { onTick(task) } })) {
            HStack(spacing: TranscriberTheme.spacing8) {
                Text(task.text)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(task.text, lines: 2)
                    .transcriberHelp(task.text)
                Spacer(minLength: 0)
                if let due = task.due {
                    Text(PersonPanelLogic.dueLabel(due))
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .monospacedDigit()
                        .fixedSize()
                }
            }
        }
        .toggleStyle(ZoomedCheckboxStyle(showsLabel: true))
        .frame(minHeight: rem(TranscriberRowHeight.sidebar.height))
    }

    private func meetingRow(_ meeting: PersonTimelineRow) -> some View {
        Button { onOpenMeeting(meeting.id) } label: {
            HStack(spacing: TranscriberTheme.spacing8) {
                TranscriberIcon(.waveform, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .accessibilityHidden(true)
                Text(meeting.title)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(meeting.title)
                    .transcriberHelp(meeting.title)
                Spacer(minLength: TranscriberTheme.spacing4)
                Text(PersonPanelLogic.stamp(meeting.date))
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .monospacedDigit()
                    .fixedSize()
            }
            .frame(maxWidth: .infinity, minHeight: rem(TranscriberRowHeight.sidebar.height), alignment: .leading)
            .contentShape(Rectangle())
            .modifier(SidebarRowFeedback(isSelected: false))
        }
        .buttonStyle(.transcriberPlain)
        .accessibilityHint(PeopleCopy.Panel.opensMeeting)
    }

    private func quietLine(_ words: String) -> some View {
        Text(words)
            .font(TranscriberTheme.caption())
            .foregroundStyle(TranscriberTheme.textRow)
    }

    // MARK: Timeline

    @ViewBuilder
    private var timeline: some View {
        let source = timelineRows ?? data?.timeline ?? []
        let query = timelineQuery.wrappedValue
        let period = timelinePeriod.wrappedValue
        let shown = PersonTimelineLogic.filtered(
            PersonTimelineLogic.inPeriod(source, period: period, now: now), query: query)
        let weeks = PersonTimelineLogic.weeks(of: shown)
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            TranscriberSearchField(PeopleCopy.Timeline.searchPlaceholder, text: timelineQuery,
                                   isFocused: $timelineSearchFocused,
                                   accessibilityLabel: PeopleCopy.Timeline.searchLabel,
                                   chrome: .search)
            // A narrow panel wraps the periods onto a second line rather than cut their names.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: TranscriberTheme.spacing6) {
                    timelinePeriodChips
                    Spacer(minLength: 0)
                    timelineMonthButton
                }
                TranscriberWordFlowLayout(spacing: TranscriberTheme.spacing6) {
                    timelinePeriodChips
                    timelineMonthButton
                }
            }
            if timelinePickerOpen.wrappedValue {
                let chosen = period ?? .thisMonth
                let anchor = chosen.anchor(now: now)
                let anchorDate = Calendar.current.date(
                    from: DateComponents(year: anchor.year, month: anchor.month, day: 1)) ?? now
                TranscriberMonthPickerView(month: $timelinePickerMonth, selected: anchorDate,
                                           focusDay: anchorDate, today: Calendar.current.startOfDay(for: now),
                                           calendar: .current,
                                           onPick: { date in
                                               let parts = Calendar.current.dateComponents([.year, .month], from: date)
                                               if let year = parts.year, let month = parts.month {
                                                   timelinePeriod.wrappedValue = .month(year: year, month: month)
                                               }
                                               timelinePickerOpen.wrappedValue = false
                                           })
                .onAppear { timelinePickerMonth = anchorDate }
            }
            if timelineRows == nil, !timelineLoaded, data == nil, period != nil {
                ProgressView().transcriberSpinner().accessibilityLabel(PeopleCopy.Panel.noMeetingsYet)
            } else if shown.isEmpty {
                let words = query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    ? (period?.emptyLine(now: now) ?? PeopleCopy.Panel.noMeetingsYet)
                    : PeopleCopy.Timeline.noMatch(query)
                quietLine(words)
            } else {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(weeks.enumerated()), id: \.element.id) { index, week in
                        if let year = week.year, index > 0, weeks[index - 1].year != year {
                            timelineYearHead(year)
                        }
                        timelineWeekHead(week)
                        ForEach(week.rows) { meeting in
                            timelineRow(meeting, query: query)
                                .onAppear {
                                    if timelineRows == nil, meeting.id == source.last?.id,
                                       data?.hasMore == true {
                                        onLoadMore()
                                    }
                                }
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var timelinePeriodChips: some View {
        timelineChip(PeopleCopy.Timeline.thisMonth, period: .thisMonth)
        timelineChip(PeopleCopy.Timeline.lastMonth, period: .lastMonth)
        timelineChip(PeopleCopy.Timeline.lastYear, period: .lastYear)
    }

    /// One Timeline jump chip. A press on the chosen chip clears the jump, and the list
    /// shows every meeting again.
    private func timelineChip(_ title: String, period: PersonTimelinePeriod) -> some View {
        TranscriberChoiceChip(title: title, isChosen: timelinePeriod.wrappedValue == period,
                              spokenTitle: title, gap: TranscriberStep.space6) {
            timelinePeriod.wrappedValue = timelinePeriod.wrappedValue == period ? nil : period
        }
    }

    /// The year a week opens under when the week above it stood in another year.
    private func timelineYearHead(_ year: Int) -> some View {
        Text("\(year)")
            .font(TranscriberTheme.captionMedium())
            .foregroundStyle(TranscriberTheme.textTertiary)
            .monospacedDigit()
            .transcriberCut("\(year)")
            .padding(.top, TranscriberTheme.spacing16)
            .padding(.bottom, TranscriberTheme.spacing4)
            .accessibilityAddTraits(.isHeader)
    }

    /// The month the picker stands on, and the button that opens it naming that month. It
    /// stands as one of the row's chips and holds its intrinsic width, so the month name
    /// never truncates beside them.
    private var timelineMonthButton: some View {
        let period = timelinePeriod.wrappedValue ?? .thisMonth
        let anchor = period.anchor(now: now)
        let anchorDate = Calendar.current.date(
            from: DateComponents(year: anchor.year, month: anchor.month, day: 1)) ?? now
        let monthChosen: Bool = if case .month = period { true } else { false }
        return TranscriberChoiceChip(title: period.pickerTitle(now: now),
                                     leadingSymbol: .calendarBlank, symbol: .caretDown,
                                     isChosen: monthChosen,
                                     spokenTitle: PeopleCopy.Timeline.chooseMonth, gap: TranscriberStep.space6) {
            timelinePickerMonth = anchorDate
            timelinePickerOpen.wrappedValue.toggle()
        }
        .environment(\.transcriberTriggerIsOpen, timelinePickerOpen.wrappedValue)
        .fixedSize(horizontal: true, vertical: false)
    }

    @ViewBuilder
    private func timelineWeekNumber(_ week: PersonTimelineWeek) -> some View {
        if let number = week.number {
            Text(PeopleCopy.Timeline.week(number))
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .transcriberCut(PeopleCopy.Timeline.week(number))
                .fixedSize()
        }
    }

    private func timelineWeekRange(_ week: PersonTimelineWeek) -> some View {
        Text(week.rangeLabel)
            .font(TranscriberTheme.caption())
            .foregroundStyle(TranscriberTheme.textTertiary)
            .transcriberCut(week.rangeLabel)
    }

    private func timelineWeekCount(_ week: PersonTimelineWeek) -> some View {
        Text(PeopleCopy.Timeline.meetingCount(week.rows.count))
            .font(TranscriberTheme.caption())
            .foregroundStyle(TranscriberTheme.textTertiary)
            .monospacedDigit()
            .transcriberCut(PeopleCopy.Timeline.meetingCount(week.rows.count))
            .fixedSize()
    }

    /// One week head: its number and dates at the leading side and its meeting count at the
    /// trailing side, over a hairline.
    private func timelineWeekHead(_ week: PersonTimelineWeek) -> some View {
        // A narrow panel puts the dates on their own line rather than cut them.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: TranscriberTheme.spacing8) {
                timelineWeekNumber(week)
                timelineWeekRange(week)
                Spacer(minLength: TranscriberTheme.spacing8)
                timelineWeekCount(week)
            }
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                HStack(spacing: TranscriberTheme.spacing8) {
                    timelineWeekNumber(week)
                    Spacer(minLength: TranscriberTheme.spacing8)
                    timelineWeekCount(week)
                }
                timelineWeekRange(week)
            }
        }
        .padding(.top, TranscriberTheme.spacing24)
        .padding(.bottom, TranscriberTheme.spacing12)
        .frame(maxWidth: .infinity)
        .overlay(alignment: .bottom) {
            Rectangle().fill(TranscriberTheme.surfaceBorder).frame(height: TranscriberTheme.hairline)
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }

    private func timelineRow(_ meeting: PersonTimelineRow, query: String) -> some View {
        Button { onOpenMeeting(meeting.id) } label: {
            HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing16) {
                Text(PersonPanelLogic.stamp(meeting.date))
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .monospacedDigit()
                    .fixedSize()
                    .frame(width: PersonTimelineMetrics.dateColumnWidth, alignment: .leading)
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                    Text(PersonTimelineLogic.marked(meeting.title, query: query))
                        .font(TranscriberTheme.captionSemibold())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .transcriberCut(meeting.title)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if let line = meeting.line {
                        Text(PersonTimelineLogic.marked(line, query: query))
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textRow)
                            .transcriberCut(line)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .padding(.horizontal, TranscriberTheme.spacing8)
            .padding(.vertical, TranscriberTheme.spacing8)
            .frame(maxWidth: .infinity, minHeight: PersonTimelineMetrics.rowHeight, alignment: .leading)
            .contentShape(Rectangle())
            .modifier(SidebarRowFeedback(isSelected: false))
        }
        .buttonStyle(.transcriberPlain)
        .padding(.horizontal, -TranscriberTheme.spacing8)
        .accessibilityHint(PeopleCopy.Panel.opensMeeting)
    }

    // MARK: Voice

    @ViewBuilder
    private var voice: some View {
        if !samplesLoaded {
            ProgressView().transcriberSpinner().accessibilityLabel(PeopleCopy.Panel.loadingVoiceSamples)
        } else if samples.isEmpty {
            quietLine(PeopleTable.voiceLabel(0))
        } else {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(samples) { sample in sampleRow(sample) }
            }
            Button(action: onForget) { TranscriberButtonLabel(PeopleTable.forgetVoiceTitle) }
                .buttonStyle(.transcriber(.destructive, size: .regular))
        }
    }

    private func sampleRow(_ sample: PersonVoiceSample) -> some View {
        let isPlaying = playingSampleID == sample.id
        let facts = "\(TranscriberDateFormatting.listDate(sample.createdAt)) · \(PeopleListLogic.sampleLength(sample))"
        return HStack(spacing: TranscriberTheme.spacing4) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                Text(sample.meetingTitle)
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberHelp(sample.meetingTitle)
                Text(facts)
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .monospacedDigit()
            }
            .lineLimit(1)
            .accessibilityElement(children: .combine)
            Spacer(minLength: TranscriberTheme.spacing4)
            Button { onPlay(sample) } label: {
                TranscriberIcon(isPlaying ? .stop : .play, size: TranscriberTheme.glyphSmall)
            }
            .buttonStyle(.transcriberIcon(size: .regular))
            .disabled(sample.recordingURL == nil)
            .transcriberHelp(sample.recordingURL == nil ? PeopleListLogic.sampleNotKeptNote
                  : (isPlaying ? PeopleCopy.Panel.stopVoiceSample : PeopleCopy.Panel.playVoiceSample))
            .accessibilityLabel(PeopleCopy.Panel.samplePlayLabel(playing: isPlaying, meeting: sample.meetingTitle))
            Button { onDelete(sample) } label: { TranscriberIcon(.trash, size: TranscriberTheme.glyphSmall) }
                .buttonStyle(.transcriberIcon(size: .regular))
                .transcriberHelp(PeopleCopy.Panel.deleteVoiceSample)
                .accessibilityLabel(PeopleCopy.Panel.deleteSampleFrom(sample.meetingTitle))
        }
        .frame(minHeight: rem(TranscriberRowHeight.twoLine.height))
    }
}
