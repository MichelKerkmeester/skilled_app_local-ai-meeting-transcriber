// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Chat Scope Picker
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import TranscriberCore

struct MeetingChatScopePicker: View {
    let scope: MeetingChatScope
    let folders: [MeetingFolder]
    let meetings: [MeetingChatSourceChoice]
    let onChange: (MeetingChatScope) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var mode = 2
    @State private var folderID: Int64?
    @State private var selected = Set<Int64>()
    @State private var query = ""
    @FocusState private var queryFocused: Bool
    @State private var datesEnabled = false
    @State private var start = Date()
    @State private var end = Date()
    @State private var typedStart: TranscriberTypedDate?
    @State private var typedEnd: TranscriberTypedDate?
    @State private var refusedTyping = false
    @PresentingWindowSize private var presentingContentSize
    private var windowWidth: CGFloat? { presentingContentSize?.width }
    private var windowHeight: CGFloat? { presentingContentSize?.height }
    private var dateBounds: ClosedRange<Date> { MeetingChatScopePolicy.dateBounds(meetings: meetings) }
    /// The range as leaving the field would commit it: the day still being typed wins and moves the
    /// other one when they cross. Nil when the typed text cannot be read.
    static func range(start: Date, end: Date, typedStart: TranscriberTypedDate?, typedEnd: TranscriberTypedDate?) -> (from: Date, through: Date)? {
        guard let from = TranscriberTypedDate.resolved(typedStart, committed: start),
              let through = TranscriberTypedDate.resolved(typedEnd, committed: end) else { return nil }
        return typedEnd == nil ? (from, max(from, through)) : (min(from, through), through)
    }
    private func bounded(_ date: Date) -> Date { min(max(Calendar.current.startOfDay(for: date), dateBounds.lowerBound), dateBounds.upperBound) }
    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            Label { Text(ChatCopy.Common.meetingContext) } icon: { TranscriberIcon(.archive, size: TranscriberTheme.glyphLarge) }.font(TranscriberTheme.title2())
            Text(ChatCopy.ScopePicker.intro)
                .font(TranscriberTheme.font(.callout)).foregroundStyle(TranscriberTheme.textSecondary)
            // Tinted and compact: a scope filter in a sheet whose Apply button is the primary action.
            HStack(spacing: TranscriberTheme.spacing8) {
                Text(ChatCopy.ScopePicker.search).accessibilityHidden(true)
                TranscriberSegmentedControl(
                    options: [0, 1, 2],
                    selection: $mode,
                    accessibilityLabel: ChatCopy.ScopePicker.search,
                    selectedKind: .tinted,
                    size: .compact,
                    title: { [ChatCopy.ScopePicker.allSavedMeetings, ChatCopy.ScopePicker.folder, ChatCopy.ScopePicker.specificMeetings][$0] }
                )
            }
            if mode == 1 {
                let folderChoices = [TranscriberAction(id: "folder-choose", title: ChatCopy.ScopePicker.chooseAFolder, symbol: "folder")]
                    + folders.map { TranscriberAction(id: "folder-\($0.id)", title: $0.name, symbol: "folder") }
                let folderIndex = folderID.flatMap { id in folders.firstIndex(where: { $0.id == id }).map { $0 + 1 } } ?? 0
                TranscriberPopUpButton(itemID: "chat.scope.folder", label: ChatCopy.ScopePicker.folder, choices: folderChoices,
                                  selectedIndex: folderIndex, width: 220) { index in
                    folderID = index == 0 ? nil : folders[index - 1].id
                }
                Text(ChatCopy.ScopePicker.folderOnlyDetail).font(TranscriberTheme.font(.caption)).foregroundStyle(TranscriberTheme.textSecondary)
            }
            if mode == 2 {
                TranscriberSearchField(ChatCopy.ScopePicker.findMeetingsPlaceholder, text: $query, isFocused: $queryFocused,
                                  accessibilityIdentifier: "chatScope.search")
                    .padding(TranscriberTheme.spacing8).background(TranscriberTheme.backgroundRaised, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
                HStack {
                    Text(selected.isEmpty ? ChatCopy.ScopePicker.noMeetingsSelected : ChatCopy.ScopePicker.selected(selected.count))
                        .font(TranscriberTheme.caption()).foregroundStyle(TranscriberTheme.textSecondary)
                    Spacer()
                    if !selected.isEmpty {
                        Button { selected.removeAll(); datesEnabled = false } label: { TranscriberButtonLabel(ChatCopy.ScopePicker.clearSelection) }
                            .buttonStyle(.transcriber(.quiet, size: .compact))
                    }
                }
                List(meetings.filter { query.isEmpty || $0.title.localizedCaseInsensitiveContains(query) }) { meeting in
                    Toggle(isOn: Binding(get: { selected.contains(meeting.id) }, set: { if $0 { selected.insert(meeting.id) } else { selected.remove(meeting.id) } })) {
                        VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) { Text(meeting.title).font(TranscriberTheme.calloutMedium()).foregroundStyle(TranscriberTheme.textPrimary).transcriberCut(meeting.title); Text(TranscriberDateFormatting.listDateTime(meeting.startDate)).font(TranscriberTheme.font(.caption)).foregroundStyle(TranscriberTheme.textSecondary) }
                    }.toggleStyle(ZoomedCheckboxStyle(showsLabel: true))
                }.frame(height: rem(ChatPageScopeLogic.sheetListHeight(windowHeight: windowHeight, scale: TranscriberTheme.zoom.factor)))
            }
            Toggle(ChatCopy.ScopePicker.dateRange, isOn: $datesEnabled).toggleStyle(ZoomedCheckboxStyle(showsLabel: true)).disabled(meetings.isEmpty)
            if datesEnabled {
                HStack {
                    TranscriberDateField(itemID: "chat.scope.from", label: ChatCopy.ScopePicker.from,
                                    selection: Binding(get: { start }, set: { start = bounded($0) }),
                                    range: dateBounds, width: 170, onTyping: { typedStart = $0; refusedTyping = false })
                    TranscriberDateField(itemID: "chat.scope.through", label: ChatCopy.ScopePicker.through,
                                    selection: Binding(get: { end }, set: { end = bounded($0) }),
                                    range: dateBounds, width: 170, onTyping: { typedEnd = $0; refusedTyping = false })
                }
                .onChange(of: start) { _, value in if end < value { end = value } }
                .onChange(of: end) { _, value in if start > value { start = value } }
                if refusedTyping {
                    Text(ChatCopy.ScopePicker.invalidDate)
                        .font(TranscriberTheme.metadata()).foregroundStyle(TranscriberTheme.destructiveText)
                }
            }
            HStack {
                Spacer()
                Button { dismiss() } label: { TranscriberButtonLabel(ChatCopy.Common.cancel) }
                    .buttonStyle(.transcriber(.secondary, size: .regular)).keyboardShortcut(.cancelAction)
                Button {
                    let selection: MeetingChatSelection
                    if mode == 1 { guard let folderID else { return }; selection = .folder(folderID) }
                    else { selection = mode == 2 ? .meetings(selected.sorted()) : .all }
                    let filtersEnabled = datesEnabled && !(mode == 2 && selected.isEmpty)
                    // Apply is clicked with the caret still in a date field, so what is typed there counts.
                    guard let (from, through) = Self.range(start: start, end: end, typedStart: typedStart, typedEnd: typedEnd) else {
                        refusedTyping = true
                        return
                    }
                    let candidate = MeetingChatScope(selection: selection, startDate: filtersEnabled ? Calendar.current.startOfDay(for: from) : nil,
                        endDateExclusive: filtersEnabled ? Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: through)) : nil)
                    guard MeetingChatScopePolicy.validDates(candidate) else { return }
                    onChange(candidate)
                    dismiss()
                } label: {
                    TranscriberButtonLabel(ChatCopy.ScopePicker.apply)
                }.buttonStyle(.transcriber(.primary, size: .regular)).keyboardShortcut(.defaultAction).disabled(mode == 1 && folderID == nil)
            }
        }
        .font(TranscriberTheme.callout())
        .padding(TranscriberTheme.spacing24)
            .frame(width: rem(ChatPageScopeLogic.sheetWidth(windowWidth: windowWidth, scale: TranscriberTheme.zoom.factor)))
        .background(TranscriberTheme.backgroundBase)
        .onAppear {
            switch scope.selection { case .all: mode = 0; case .folder(let id): mode = 1; folderID = id; case .meetings(let ids): mode = 2; selected = Set(ids) }
            datesEnabled = !meetings.isEmpty && (scope.startDate != nil || scope.endDateExclusive != nil)
            start = bounded(scope.startDate ?? Calendar.current.date(byAdding: .day, value: -6, to: Calendar.current.startOfDay(for: Date()))!)
            end = bounded(scope.endDateExclusive.map { $0.addingTimeInterval(-1) } ?? Date())
            if start > end { start = end }
        }
    }
}

/// The chooser's three kinds of thing a scope can hold.
enum ChatScopeChooserTab: String, CaseIterable, Identifiable {
    case meetings, folders, people
    var id: String { rawValue }
    var title: String {
        switch self {
        case .meetings: ChatCopy.ScopePicker.meetingsTab
        case .folders: ChatCopy.ScopePicker.foldersTab
        case .people: ChatCopy.ScopePicker.peopleTab
        }
    }
    var searchPlaceholder: String {
        switch self {
        case .meetings: ChatCopy.ScopePicker.searchMeetings
        case .folders: ChatCopy.ScopePicker.searchFolders
        case .people: ChatCopy.ScopePicker.searchPeople
        }
    }
}

/// One person a chooser can check, with the meetings that name them.
struct ChatScopeChooserPerson: Identifiable {
    var name: String
    var meetingIDs: [Int64]
    var id: String { name }
}

/// The in-window chooser for the start page scope row. It stands inside the window
/// under the row that opened it, its list scrolls inside the height the caller
/// gives it, and every toggle writes the stored scope at once through the same
/// setter the sheet picker uses. A folder or a person stands for the meetings it
/// holds, as the stored scope allows no other shape.
struct MeetingChatScopeChooser: View {
    let scope: MeetingChatScope
    let folders: [MeetingFolder]
    let meetings: [MeetingChatSourceChoice]
    let people: [ChatScopeChooserPerson]
    let onChange: (MeetingChatScope) -> Void
    let onClose: () -> Void

    @State private var tab: ChatScopeChooserTab = .meetings
    @State private var query = ""
    /// The row under the pointer, so its plate answers and the chosen rows keep theirs.
    @State private var hoveredRow: String? = nil
    @FocusState private var queryFocused: Bool
    @Environment(\.chatScopeChooserPreviewHoveredRow) private var previewHoveredRow

    private var trimmedQuery: String { query.trimmingCharacters(in: .whitespacesAndNewlines) }

    private func matches(_ text: String) -> Bool {
        trimmedQuery.isEmpty || text.localizedCaseInsensitiveContains(trimmedQuery)
    }

    private var shownMeetings: [MeetingChatSourceChoice] { meetings.filter { matches($0.title) } }
    private var shownFolders: [MeetingFolder] { folders.filter { matches($0.name) } }
    private var shownPeople: [ChatScopeChooserPerson] { people.filter { matches($0.name) } }

    private var footerCount: String {
        scope.selection == .all
            ? ChatCopy.ScopePicker.allMeetings
            : ChatCopy.ScopePicker.selectedCount(ChatPageScopeLogic.chooserSelectionCount(scope: scope, choices: meetings))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: TranscriberTheme.spacing8) {
                TranscriberSearchField(tab.searchPlaceholder, text: $query, isFocused: $queryFocused,
                                       accessibilityLabel: ChatCopy.ScopePicker.search,
                                       onEmptyEscape: onClose)
                Button(action: onClose) {
                    TranscriberIcon(.x, size: TranscriberTheme.glyphSmall)
                }
                .buttonStyle(.transcriberIcon(size: .regular))
                .transcriberHelp("Close")
                .accessibilityLabel("Close")
            }
            .padding(.horizontal, TranscriberTheme.spacing16)
            .padding(.top, TranscriberTheme.spacing12)
            TranscriberUnderlineTabs(options: ChatScopeChooserTab.allCases, selection: $tab,
                                     accessibilityLabel: ChatCopy.ScopePicker.scopeChooser,
                                     title: { $0.title }, badge: tabCount, badgeStyle: .plain)
                .padding(.horizontal, TranscriberTheme.spacing16)
                .padding(.top, TranscriberTheme.spacing4)
            chooserList
            HStack(spacing: TranscriberTheme.spacing8) {
                Text(footerCount)
                    .font(TranscriberTheme.font(.caption))
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .monospacedDigit()
                Spacer(minLength: TranscriberTheme.spacing8)
                Button { clearSelection() } label: { TranscriberButtonLabel(ChatCopy.ScopePicker.clear) }
                    .buttonStyle(.transcriber(.quiet, size: .compact))
                    .disabled(scope.selection == .all)
            }
            .padding(.horizontal, TranscriberTheme.spacing16)
            .padding(.vertical, TranscriberTheme.spacing8)
            .overlay(alignment: .top) {
                TranscriberDivider(orientation: .horizontal)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
        .background(TranscriberTheme.backgroundRaised, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
        .overlay(
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                .stroke(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
                .allowsHitTesting(false))
        .onChange(of: tab) { _, _ in query = "" }
        .onAppear { queryFocused = true }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(ChatCopy.ScopePicker.scopeChooser)
    }

    private func tabCount(_ tab: ChatScopeChooserTab) -> String? {
        switch tab {
        case .meetings: "\(meetings.count)"
        case .folders: "\(folders.count)"
        case .people: "\(people.count)"
        }
    }

    private func clearSelection() {
        var next = scope
        next.selection = .all
        onChange(next)
    }

    @ViewBuilder
    private var chooserList: some View {
        List {
            switch tab {
            case .meetings:
                if shownMeetings.isEmpty { emptyRow }
                ForEach(shownMeetings) { meeting in meetingRow(meeting) }
            case .folders:
                if shownFolders.isEmpty { emptyRow }
                ForEach(shownFolders) { folder in folderRow(folder) }
            case .people:
                if shownPeople.isEmpty { emptyRow }
                ForEach(shownPeople) { person in personRow(person) }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(TranscriberTheme.backgroundRaised)
    }

    private var emptyRow: some View {
        Text(ChatCopy.ScopePicker.noResults)
            .font(TranscriberTheme.font(.caption))
            .foregroundStyle(TranscriberTheme.textSecondary)
            .frame(minHeight: TranscriberTheme.controlHeight, alignment: .leading)
            .listRowSeparator(.hidden)
            .listRowInsets(rowInsets)
    }

    /// One edge pair for every row, meeting the search field and the foot at the
    /// same inset, with the row height the control height plus its top and bottom.
    private var rowInsets: EdgeInsets {
        EdgeInsets(top: TranscriberTheme.spacing5, leading: TranscriberTheme.spacing16,
                   bottom: TranscriberTheme.spacing5, trailing: TranscriberTheme.spacing16)
    }

    private func rowPlate(id: String, checked: Bool) -> Color {
        if checked { return TranscriberTheme.surfaceSelected }
        return hoveredRow == id || previewHoveredRow == id ? TranscriberTheme.backgroundHover : Color.clear
    }

    private func meetingChecked(_ id: Int64) -> Bool {
        if case .meetings(let ids) = scope.selection { return ids.contains(id) }
        return false
    }

    private func meetingRow(_ meeting: MeetingChatSourceChoice) -> some View {
        let checked = meetingChecked(meeting.id)
        let rowID = "meeting-\(meeting.id)"
        return Toggle(isOn: Binding(
            get: { checked },
            set: { _ in onChange(ChatPageScopeLogic.togglingMeeting(meeting.id, scope: scope, choices: meetings)) })) {
            HStack(spacing: TranscriberTheme.spacing8) {
                Text(meeting.title)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(meeting.title)
                Spacer(minLength: TranscriberTheme.spacing8)
                Text(TranscriberDateFormatting.listDateTime(meeting.startDate))
                    .font(TranscriberTheme.font(.caption))
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .monospacedDigit()
                    .transcriberCut(TranscriberDateFormatting.listDateTime(meeting.startDate))
            }
            .frame(minHeight: TranscriberTheme.controlHeight)
        }
        .toggleStyle(ZoomedCheckboxStyle(showsLabel: true))
        .listRowBackground(rowPlate(id: rowID, checked: checked))
        .listRowSeparator(.hidden)
        .listRowInsets(rowInsets)
        .onHover { hovering in hoveredRow = hovering ? rowID : nil }
    }

    private func folderRow(_ folder: MeetingFolder) -> some View {
        let checked = ChatPageScopeLogic.isFolderChecked(folder.id, scope: scope, choices: meetings)
        let count = meetings.filter { $0.folderID == folder.id }.count
        let rowID = "folder-\(folder.id)"
        return Toggle(isOn: Binding(
            get: { checked },
            set: { _ in onChange(ChatPageScopeLogic.togglingFolder(folder.id, scope: scope, choices: meetings)) })) {
            HStack(spacing: TranscriberTheme.spacing8) {
                TranscriberIcon(.folderSimple, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .accessibilityHidden(true)
                Text(folder.name)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(folder.name)
                Spacer(minLength: TranscriberTheme.spacing8)
                Text(ChatPageScopeLogic.countLabel(count))
                    .font(TranscriberTheme.font(.caption))
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .monospacedDigit()
                    .transcriberCut(ChatPageScopeLogic.countLabel(count))
            }
            .frame(minHeight: TranscriberTheme.controlHeight)
        }
        .toggleStyle(ZoomedCheckboxStyle(showsLabel: true))
        .listRowBackground(rowPlate(id: rowID, checked: checked))
        .listRowSeparator(.hidden)
        .listRowInsets(rowInsets)
        .onHover { hovering in hoveredRow = hovering ? rowID : nil }
    }

    private func personRow(_ person: ChatScopeChooserPerson) -> some View {
        let checked = ChatPageScopeLogic.isPersonChecked(meetingIDs: person.meetingIDs, scope: scope, choices: meetings)
        let rowID = "person-\(person.name)"
        return Toggle(isOn: Binding(
            get: { checked },
            set: { _ in onChange(ChatPageScopeLogic.togglingPerson(meetingIDs: person.meetingIDs, scope: scope, choices: meetings)) })) {
            HStack(spacing: TranscriberTheme.spacing8) {
                TranscriberIcon(.user, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .accessibilityHidden(true)
                Text(person.name)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(person.name)
                Spacer(minLength: TranscriberTheme.spacing8)
                Text(ChatPageScopeLogic.countLabel(person.meetingIDs.count))
                    .font(TranscriberTheme.font(.caption))
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .monospacedDigit()
                    .transcriberCut(ChatPageScopeLogic.countLabel(person.meetingIDs.count))
            }
            .frame(minHeight: TranscriberTheme.controlHeight)
        }
        .toggleStyle(ZoomedCheckboxStyle(showsLabel: true))
        .listRowBackground(rowPlate(id: rowID, checked: checked))
        .listRowSeparator(.hidden)
        .listRowInsets(rowInsets)
        .onHover { hovering in hoveredRow = hovering ? rowID : nil }
    }
}
