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
        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        guard let parsed = try? AttributedString(markdown: text, options: options) else { return text }
        return String(parsed.characters)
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

    /// Reads the panel of one person. Call it off the main thread.
    static func read(databaseURL: URL, personID: String, name: String, others: [String], now: Date) throws -> PersonPanelData {
        let store = DictationStore(databaseURL: databaseURL)
        let time = try store.personTime(personID: personID, since: since(now))
        var tasks: [PersonTask] = []
        for meeting in try store.personMeetingNotes(personID: personID, limit: Int(Int32.max)) {
            let document = notes(formatted: meeting.formattedNotes, manual: meeting.manualNotes).text
            tasks += openTasks(meetingID: meeting.meetingID, notes: document, name: name, others: others)
        }
        let page = try timelinePage(databaseURL: databaseURL, personID: personID, name: name, others: others, offset: 0)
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
        let rows = meetings.prefix(pageSize).map { meeting in
            let document = notes(formatted: meeting.formattedNotes, manual: meeting.manualNotes).text
            let open = openTasks(meetingID: meeting.meetingID, notes: document, name: name, others: others).count
            return PersonTimelineRow(id: meeting.meetingID,
                                     title: meeting.title.isEmpty ? PeopleCopy.Panel.untitledMeeting : meeting.title,
                                     date: MeetingBrowserLogic.parseDate(meeting.startTime),
                                     line: line(openTasks: open, notes: document))
        }
        return (Array(rows), meetings.count > pageSize)
    }
}

// MARK: - 5. PANEL
/// The person beside the table: face, name and the words under it over the four tabs, and the
/// actions of the open tab at the foot. It draws what it is given and reports what was pressed.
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
    /// The Details edit form, owned by the host so its bar can save and cancel it.
    var detailsEditing = false
    var detailsSaveReady = true
    var detailsDraft: PersonDetailsDraft? = nil
    var detailsFocusField: PersonDetailsField? = nil
    var detailsFocusToken = 0
    /// The open note field, owned by the host so its words outlive the panel. Nil while the
    /// stored note reads at rest.
    var noteDraft: PersonNoteDraft? = nil
    /// Set while the host asks before it leaves this person with changed words.
    var leavePrompt: String? = nil
    var onKeepEditing: () -> Void = {}
    var onDiscardChanges: () -> Void = {}
    var onBeginDetailsEdit: (PersonDetailsField?) -> Void = { _ in }
    var onAddDetailsField: () -> Void = {}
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

    @FocusState private var noteFocused: Bool
    @FocusState private var detailsEditFocused: Bool

    /// Under the name: the typed job title and company when either stands, else the count of
    /// meetings, as the table row reads them.
    private var facts: String {
        person.subtitle ?? PeopleListLogic.count(person.meetingCount, PeopleCopy.Panel.meetingWord)
    }

    /// The foot of the pane is the open tab's own work: Cancel and Save while details are
    /// edited, nothing on Details at rest since that tab brings a foot of its own, and Edit
    /// for a rename on the other tabs.
    private var footActions: [TranscriberDetailPaneAction] {
        if tab == .details {
            guard detailsEditing else { return [] }
            return [
                TranscriberDetailPaneAction(title: PeopleCopy.cancel, run: onCancelDetails),
                TranscriberDetailPaneAction(title: PeopleCopy.save, kind: .primary, isEnabled: detailsSaveReady, run: onSaveDetails),
            ]
        }
        return [TranscriberDetailPaneAction(title: PeopleCopy.edit, symbol: .pencilSimple, run: onEdit)]
    }

    private var detailsFoot: AnyView? {
        guard tab == .details, !detailsEditing, data != nil else { return nil }
        return AnyView(PersonDetailsFoot(available: data?.detailsAvailable ?? true,
                                         editFocused: $detailsEditFocused,
                                         onEdit: { onBeginDetailsEdit(nil) }))
    }

    var body: some View {
        TranscriberDetailPane(
            title: person.displayName,
            facts: facts,
            storedWidth: width,
            actions: footActions,
            onClose: onClose,
            ownFoot: detailsFoot,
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
            if !isEditing, tab == .details { DispatchQueue.main.async { detailsEditFocused = true } }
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
            pendingFocusField: detailsFocusField,
            pendingFocusToken: detailsFocusToken,
            onBeginEdit: onBeginDetailsEdit,
            onAddField: onAddDetailsField,
            onDraftChange: onDetailsDraftChange,
            onSave: onSaveDetails,
            onCancel: onCancelDetails)
    }

    // MARK: Card

    private var card: some View {
        Group {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                emailLine
                HStack(spacing: TranscriberTheme.spacing8) {
                    figure(PersonPanelLogic.talkLabel(data?.talkShare), PeopleCopy.Panel.talkTime)
                    figure(PersonPanelLogic.togetherLabel(data?.togetherSeconds ?? 0), PeopleCopy.Panel.together30Days)
                }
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
                    .foregroundStyle(stored == nil ? TranscriberTheme.textTertiary : TranscriberTheme.textSecondary)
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
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .truncationMode(.middle)
                .help(person.email ?? PeopleTable.noEmailLabel)
                .textSelection(.enabled)
            Spacer(minLength: 0)
            Text(PeopleCopy.Panel.from(PeopleTable.sourceLabel(for: person)))
                .font(TranscriberTheme.metadata())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .lineLimit(1)
                .fixedSize()
        }
        .accessibilityElement(children: .combine)
    }

    private func figure(_ value: String, _ label: String) -> some View {
        TranscriberCard(style: .raised, inset: TranscriberTheme.spacing12) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                Text(value)
                    .font(TranscriberTheme.title2Semibold())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .monospacedDigit()
                    .lineLimit(1)
                Text(label)
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .help(label)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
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
                    .lineLimit(2)
                    .help(task.text)
                Spacer(minLength: 0)
                if let due = task.due {
                    Text(PersonPanelLogic.dueLabel(due))
                        .font(TranscriberTheme.metadata())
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
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .accessibilityHidden(true)
                Text(meeting.title)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .lineLimit(1)
                    .help(meeting.title)
                Spacer(minLength: TranscriberTheme.spacing4)
                Text(PersonPanelLogic.stamp(meeting.date))
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .monospacedDigit()
                    .fixedSize()
            }
            .frame(maxWidth: .infinity, minHeight: rem(TranscriberRowHeight.sidebar.height), alignment: .leading)
            .contentShape(Rectangle())
            .modifier(SidebarRowFeedback(isSelected: false))
        }
        .buttonStyle(.plain)
        .accessibilityHint(PeopleCopy.Panel.opensMeeting)
    }

    private func quietLine(_ words: String) -> some View {
        Text(words)
            .font(TranscriberTheme.caption())
            .foregroundStyle(TranscriberTheme.textTertiary)
    }

    // MARK: Timeline

    @ViewBuilder
    private var timeline: some View {
        let rows = data?.timeline ?? []
        if rows.isEmpty {
            if data != nil { quietLine(PeopleCopy.Panel.noMeetingsYet) }
        } else {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(rows) { meeting in
                    timelineRow(meeting, isLast: meeting.id == rows.last?.id)
                        .onAppear { if meeting.id == rows.last?.id, data?.hasMore == true { onLoadMore() } }
                }
            }
        }
    }

    private func timelineRow(_ meeting: PersonTimelineRow, isLast: Bool) -> some View {
        Button { onOpenMeeting(meeting.id) } label: {
            VStack(alignment: .leading, spacing: 0) {
                Text(PersonPanelLogic.stamp(meeting.date))
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .monospacedDigit()
                    .frame(minHeight: TranscriberTheme.spacing16)
                Text(meeting.title)
                    .font(TranscriberTheme.captionSemibold())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .help(meeting.title)
                    .frame(minHeight: TranscriberTheme.spacing16)
                if let line = meeting.line {
                    Text(line)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .help(line)
                        .frame(minHeight: TranscriberTheme.spacing16)
                }
            }
            .lineLimit(1)
            .padding(.leading, TranscriberTheme.spacing20)
            .padding(.bottom, isLast ? 0 : TranscriberTheme.spacing12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(alignment: .topLeading) { rail(isLast: isLast) }
            .contentShape(Rectangle())
            .modifier(SidebarRowFeedback(isSelected: false))
        }
        .buttonStyle(.plain)
        .accessibilityHint(PeopleCopy.Panel.opensMeeting)
    }

    /// The dot of a meeting and the line down to the next one.
    private func rail(isLast: Bool) -> some View {
        ZStack(alignment: .top) {
            if !isLast {
                Rectangle()
                    .fill(TranscriberTheme.surfaceBorder)
                    .frame(width: TranscriberTheme.hairline)
                    .padding(.top, TranscriberTheme.spacing8)
                    .padding(.bottom, -TranscriberTheme.spacing8)
            }
            Circle()
                .fill(TranscriberTheme.textSecondary)
                .frame(width: TranscriberTheme.spacing6, height: TranscriberTheme.spacing6)
                .padding(.top, TranscriberTheme.spacing4)
        }
        .frame(width: TranscriberTheme.spacing6)
        .accessibilityHidden(true)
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
                .buttonStyle(.transcriber(.destructiveTinted, size: .regular))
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
                    .help(sample.meetingTitle)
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
            .help(sample.recordingURL == nil ? PeopleListLogic.sampleNotKeptNote
                  : (isPlaying ? PeopleCopy.Panel.stopVoiceSample : PeopleCopy.Panel.playVoiceSample))
            .accessibilityLabel(PeopleCopy.Panel.samplePlayLabel(playing: isPlaying, meeting: sample.meetingTitle))
            Button { onDelete(sample) } label: { TranscriberIcon(.trash, size: TranscriberTheme.glyphSmall) }
                .buttonStyle(.transcriberIcon(size: .regular))
                .help(PeopleCopy.Panel.deleteVoiceSample)
                .accessibilityLabel(PeopleCopy.Panel.deleteSampleFrom(sample.meetingTitle))
        }
        .frame(minHeight: rem(TranscriberRowHeight.twoLine.height))
    }
}
