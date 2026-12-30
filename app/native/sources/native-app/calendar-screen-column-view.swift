// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Column View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import TranscriberCore

// MARK: - 1. COLUMN
/// The calendar column left of the grid, as wide as the person pulls it and as high as the page. A narrow
/// window shows it over the grid instead. It holds search and new event, the month and the
/// calendars of every account with an eye that hides one on this page only.
struct CalendarScreenColumnView: View {
    let context: CalendarScreenContext
    /// The drawn width of the column, which the month fills.
    let width: CGFloat
    private let store: UserDefaults?

    @Environment(\.calendarPageRenderInput) private var renderInput
    @State private var isSearching = false
    @State private var storedDefaultID: String?
    @FocusState private var searchFocused: Bool

    /// A nil store keeps the default calendar in memory, for tests and pictures.
    init(context: CalendarScreenContext, width: CGFloat? = nil, store: UserDefaults? = .standard) {
        self.context = context
        self.width = width ?? rem(CalendarScreenLayout.columnWidth)
        self.store = store
        _storedDefaultID = State(initialValue: CalendarScreenDefaultCalendar.stored(store))
    }

    private var model: CalendarScreenModel { context.model }
    private var inset: CGFloat { TranscriberTheme.spacing12 }
    private var showsSearch: Bool { isSearching || !model.searchText.isEmpty }

    private var sources: CalendarColumnSources {
        let appState = context.appState
        return CalendarColumnSources(
            accounts: appState.calendarAccounts,
            accountCalendars: context.controller.calendarAccountCalendars,
            macCalendars: appState.availableEventKitCalendars,
            disabledIDs: Set(appState.config.disabledCalendarIDs),
            hiddenIDs: model.hiddenCalendarIDs,
            failures: context.data.inputs.failures,
            isReading: appState.calendarProviderRequests > 0 || context.data.isLoading,
            storedDefaultID: storedDefaultID)
    }

    var body: some View {
        let sources = self.sources
        VStack(alignment: .leading, spacing: 0) {
            topRow(sources)
                .padding(.horizontal, inset)
                .frame(height: rem(CalendarScreenLayout.headHeight))
            CalendarColumnMonth(context: context, form: .column, room: width - 2 * inset, onPick: pick)
                .padding(.horizontal, inset)
                .frame(maxWidth: .infinity)
            calendarList(sources)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .task {
            guard renderInput == nil else { return }
            await context.controller.refreshAvailableEventKitCalendars()
        }
        .onChange(of: model.wantsSearch, initial: true) { _, wanted in
            guard wanted else { return }
            model.wantsSearch = false
            isSearching = true
        }
    }

    // MARK: Search and new event

    private func topRow(_ sources: CalendarColumnSources) -> some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            if showsSearch {
                searchField
            } else {
                edgeButton(.magnifyingGlass, label: CalendarScreenColumnCopy.search, edge: .leading) {
                    isSearching = true
                }
                Spacer(minLength: 0)
            }
            edgeButton(.notePencil, label: CalendarScreenColumnCopy.newEvent, edge: .trailing) {
                model.choose(.draft(CalendarScreenColumnModel.newEvent(
                    on: context.calendar.startOfDay(for: context.appState.calendarPageDay),
                    now: context.now, sources: sources)))
                model.isColumnOpen = false
            }
        }
    }

    private var searchField: some View {
        TranscriberSearchField(
            CalendarScreenColumnCopy.searchPlaceholder,
            text: Binding(get: { model.searchText }, set: { model.searchText = $0 }),
            isFocused: $searchFocused,
            accessibilityLabel: CalendarScreenColumnCopy.search,
            onEmptyEscape: { closeSearch() },
            chrome: .boxed)
            // The field's editor joins the window after the field appears.
            .onAppear { DispatchQueue.main.async { searchFocused = true } }
            // While the caret is here the page keeps its hands off the keys, or the arrows
            // would step the days in place of moving the caret.
            .transcriberKeyMonitor(isActive: searchFocused, takesSideArrows: false, ownsKeys: searchFocused) { _, _ in
                false
            }
            // An empty search that loses the caret has nothing left to show.
            .onChange(of: searchFocused) { _, focused in
                if !focused && model.searchText.isEmpty { closeSearch() }
            }
    }

    private func closeSearch() {
        model.searchText = ""
        isSearching = false
        searchFocused = false
    }

    /// A button without fill at an edge of the column: its mark stands on the content's line and
    /// its padding hangs over it.
    private func edgeButton(
        _ icon: TranscriberPhosphorName, label: String, edge: Edge.Set, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            TranscriberIcon(icon, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textRow)
                .padding(.horizontal, rem(TranscriberControlSize.regular.sidePadding))
                .frame(height: rem(TranscriberControlSize.regular.height))
                .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(.quiet, size: .regular, hangs: edge))
        .transcriberHelp(label)
        .accessibilityLabel(label)
    }

    private func pick(_ day: Date) {
        context.appState.calendarPageDay = context.calendar.startOfDay(for: day)
        model.isColumnOpen = false
    }

    // MARK: Calendars

    private func calendarList(_ sources: CalendarColumnSources) -> some View {
        ScrollView(.vertical) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                ForEach(CalendarScreenColumnModel.groups(sources)) { group in
                    groupView(group)
                }
                addAccountRow
            }
            .padding(.horizontal, inset)
            .padding(.top, TranscriberTheme.spacing16)
            .padding(.bottom, TranscriberTheme.spacing12)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func groupView(_ group: CalendarColumnGroup) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(group.title)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .transcriberCut(group.title)
                .padding(.horizontal, TranscriberTheme.spacing6)
                .padding(.bottom, TranscriberTheme.spacing4)
                .accessibilityAddTraits(.isHeader)
            if let note = group.note {
                Text(note)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, TranscriberTheme.spacing6)
            }
            ForEach(group.rows) { row in
                CalendarColumnRowView(
                    row: row,
                    onToggle: { model.setCalendar(row.id, hidden: !row.isHidden) },
                    onMakeDefault: row.isReadOnly || row.isDefault ? nil : {
                        storedDefaultID = row.id
                        CalendarScreenDefaultCalendar.store(row.id, in: store)
                    })
            }
        }
    }

    private var addAccountRow: some View {
        Button {
            context.controller.openSettings(.pane(.meetings), anchor: SettingsSearchIndex.anchor("Calendar accounts"))
        } label: {
            HStack(spacing: TranscriberTheme.spacing8) {
                TranscriberIcon(.plus, size: TranscriberTheme.glyphSmall)
                    // The mark stands on the line of the colour squares above it.
                    .frame(width: rem(CalendarScreenColumnMetrics.swatchSide))
                Text(CalendarScreenColumnCopy.addAccount)
                    .font(TranscriberTheme.callout())
                Spacer(minLength: 0)
            }
            .foregroundStyle(TranscriberTheme.textPrimary)
            .padding(.horizontal, TranscriberTheme.spacing6)
            .frame(height: rem(TranscriberRowHeight.sidebar.height))
            .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(.quiet, compresses: false))
        .accessibilityLabel(CalendarScreenColumnCopy.addAccount)
    }
}

/// The column's own lengths, in unzoomed points.
enum CalendarScreenColumnMetrics {
    /// The colour square of a calendar.
    static let swatchSide: CGFloat = 10
}

// MARK: - 2. CALENDAR ROW
/// One calendar. A press anywhere on the row hides it from this page or shows it again.
private struct CalendarColumnRowView: View {
    let row: CalendarColumnRow
    let onToggle: () -> Void
    /// Nil for a calendar that takes no event and for the one that is the default already.
    let onMakeDefault: (() -> Void)?

    @State private var isHovered = false

    private var toggleWords: String {
        row.isHidden ? CalendarScreenColumnCopy.show(row.name) : CalendarScreenColumnCopy.hide(row.name)
    }

    private var explanation: String {
        row.isReadOnly ? toggleWords + "\n" + CalendarScreenColumnCopy.readOnly : toggleWords
    }

    private var hue: Color {
        CalendarScreenHue.nearest(hexString: row.colorHex).color
    }

    private var spoken: String {
        var words = [row.isHidden ? CalendarScreenColumnCopy.hidden : CalendarScreenColumnCopy.shown]
        if row.isDefault { words.append(CalendarScreenColumnCopy.defaultMark) }
        if row.isReadOnly { words.append(CalendarScreenColumnCopy.readOnly) }
        return words.joined(separator: ", ")
    }

    private var menu: [TranscriberActionSection] {
        var actions = [TranscriberAction(id: "toggle", title: toggleWords,
                                         symbol: row.isHidden ? "eye" : "eye.slash", perform: onToggle)]
        if let onMakeDefault {
            actions.append(TranscriberAction(id: "default", title: CalendarScreenColumnCopy.makeDefault,
                                             symbol: "checkmark", perform: onMakeDefault))
        }
        return [TranscriberActionSection(id: "calendar", actions: actions)]
    }

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: TranscriberTheme.spacing8) {
                swatch
                Text(row.name)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(row.isHidden ? TranscriberTheme.textTertiary : TranscriberTheme.textPrimary)
                    .transcriberCut(row.name)
                Spacer(minLength: TranscriberTheme.spacing6)
                trailing
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    // Every name is cut on one line, whether or not the eye is showing.
                    .frame(minWidth: TranscriberTheme.glyphSmall, alignment: .trailing)
            }
            .padding(.horizontal, TranscriberTheme.spacing6)
            .frame(height: rem(TranscriberRowHeight.sidebar.height))
            .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(.quiet, compresses: false))
        .onHover { isHovered = $0 }
        .transcriberHelp(explanation)
        .accessibilityLabel(row.name)
        .accessibilityValue(spoken)
        .accessibilityAction(named: CalendarScreenColumnCopy.makeDefault) { onMakeDefault?() }
        .transcriberItemContextMenu(itemID: "calendar-column-" + row.id, title: row.name, sections: menu)
    }

    /// Filled for a shown calendar, an outline for a hidden one, so it reads without the hue.
    private var swatch: some View {
        let shape = RoundedRectangle(cornerRadius: TranscriberTheme.cornerTiny)
        return Group {
            if row.isHidden {
                shape.strokeBorder(hue, lineWidth: TranscriberTheme.hairline)
            } else {
                shape.fill(hue)
            }
        }
        .frame(width: rem(CalendarScreenColumnMetrics.swatchSide), height: rem(CalendarScreenColumnMetrics.swatchSide))
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var trailing: some View {
        if row.isHidden {
            TranscriberIcon(.eyeSlash, size: TranscriberTheme.glyphSmall)
        } else if isHovered {
            TranscriberIcon(.eye, size: TranscriberTheme.glyphSmall)
        } else if row.isDefault {
            Text(CalendarScreenColumnCopy.defaultMark)
                .font(TranscriberTheme.caption())
                .fixedSize()
        } else if row.isReadOnly {
            TranscriberIcon(.lockSimple, size: TranscriberTheme.glyphSmall)
        }
    }
}

// MARK: - 3. MONTH
/// The month of the column and of the title, with its own shown month and the marks of its
/// days. A month is read once; the eye filters what was read, so it never reads again.
private struct CalendarColumnMonth: View {
    let context: CalendarScreenContext
    let form: TranscriberMonthPickerForm
    var room: CGFloat = rem(TranscriberMonthGridMetrics.weekNumberRoomPoints)
    let onPick: (Date) -> Void
    var onToday: (() -> Void)? = nil

    private struct Read {
        var recorded: [MeetingRecord] = []
        var events: [UnifiedCalendarEvent] = []
    }

    @Environment(\.calendarPageRenderInput) private var renderInput
    @State private var shownMonth: Date?
    @State private var reads: [CalendarMonthDotsCache.Key: Read] = [:]

    private var calendar: Calendar { context.calendar }
    private var day: Date { calendar.startOfDay(for: context.appState.calendarPageDay) }
    /// The day the arrows of the keyboard stand on, which only the open picker has.
    private var focusDay: Date { (form == .floating ? context.model.pickerDay : nil) ?? day }
    private var month: Date { shownMonth ?? TranscriberCalendarLogic.startOfMonth(focusDay, calendar: calendar) }

    private var key: CalendarMonthDotsCache.Key {
        CalendarMonthDotsCache.Key(
            month: month, revision: context.model.reloadToken,
            disabledCalendarIDs: Set(context.appState.config.disabledCalendarIDs))
    }

    private var dots: CalendarMonthDots {
        let read = renderInput.map { Read(recorded: $0.monthRecorded, events: $0.monthEvents) }
            ?? reads[key] ?? Read()
        return CalendarMonthDots.make(
            recorded: read.recorded,
            events: UnifiedCalendarEvent.filter(read.events, disabledCalendarIDs: context.model.hiddenCalendarIDs),
            calendar: calendar)
    }

    var body: some View {
        let dots = self.dots
        TranscriberMonthPickerView(
            month: Binding(get: { month }, set: { shownMonth = $0 }),
            selected: day,
            focusDay: focusDay,
            today: calendar.startOfDay(for: context.now),
            recordedDays: dots.recorded,
            upcomingDays: dots.upcoming,
            calendar: calendar,
            onPick: onPick,
            onToday: onToday,
            form: form,
            columnRoom: room)
            .onChange(of: focusDay) { _, _ in shownMonth = nil }
            .task(id: key) { await load(key) }
    }

    private func load(_ key: CalendarMonthDotsCache.Key) async {
        guard renderInput == nil, reads[key] == nil else { return }
        let end = calendar.date(byAdding: .month, value: 1, to: key.month) ?? key.month.addingTimeInterval(31 * 86_400)
        let range = DateInterval(start: key.month, end: end)
        let databaseURL = context.controller.dictationStore.resolvedDatabaseURL
        async let answer = context.controller.calendarPageEvents(in: range, disabledIDs: key.disabledCalendarIDs)
        let recorded = await Task.detached(priority: .utility) { () -> [MeetingRecord] in
            let store = DictationStore(databaseURL: databaseURL)
            return (try? store.meetings(startingFrom: range.start, to: range.end, excludingPending: true)) ?? []
        }.value
        let events = await answer.events
        guard !Task.isCancelled else { return }
        reads[key] = Read(recorded: recorded, events: events)
    }
}

// MARK: - 4. TITLE PICKER
/// The month picker the title opens while the column is folded.
struct CalendarScreenTitlePickerView: View {
    let context: CalendarScreenContext

    var body: some View {
        CalendarColumnMonth(context: context, form: .floating, onPick: { pick($0) }, onToday: {
            pick(context.now)
            context.model.askForToday()
        })
    }

    private func pick(_ day: Date) {
        context.appState.calendarPageDay = context.calendar.startOfDay(for: day)
        context.model.isPickerOpen = false
    }
}
