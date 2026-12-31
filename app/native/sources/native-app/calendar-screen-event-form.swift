// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Event Form
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The form of a new or edited event in the right panel. Its values are the draft the panel holds,
// so the grid draws the block as it is typed, and Save hands the draft to the commit gate.
import SwiftUI
import TranscriberCore

/// The lengths of the form that no shared token carries, in unzoomed points.
private enum CalendarScreenFormMetrics {
    /// The field of the typed length beside the times.
    static var lengthWidth: CGFloat { 76 }
    /// The time fields beside the length, exactly as wide as "00:00" needs with the field's own
    /// padding, so start, arrow, end and length stand on one line at the panel's own width.
    static var timeWidth: CGFloat { 56 }
}

struct CalendarScreenEventForm: View {
    let context: CalendarScreenContext
    let draft: CalendarScreenDraft

    @State private var typed: CalendarTypedDates
    @State private var lastTime: [CalendarDraftGuest] = []
    /// The length still being typed beside the times, nil while the field is not being edited.
    @State private var lengthEdit: String?
    @FocusState private var titleFocused: Bool
    @FocusState private var notesFocused: Bool
    @FocusState private var lengthFocused: Bool
    @FocusState private var startDateFocused: Bool
    @FocusState private var endDateFocused: Bool
    @FocusState private var startTimeFocused: Bool
    @FocusState private var endTimeFocused: Bool
    @FocusState private var guestsFocused: Bool

    init(context: CalendarScreenContext, draft: CalendarScreenDraft) {
        self.context = context
        self.draft = draft
        _typed = State(initialValue: draft.typedDates)
        _lengthEdit = State(initialValue: draft.lengthEdit)
    }

    private var model: CalendarScreenModel { context.model }
    private var appState: AppState { context.appState }
    private var gate: CalendarScreenCommit? { context.gate as? CalendarScreenCommit }

    /// The calendar the form shows and reads in: the page's own, in the zone of the draft. The
    /// grid keeps the page's zone, so only the form's own fields read this one.
    private var formCalendar: Calendar {
        CalendarScreenFormModel.calendar(for: draft.event, base: context.calendar)
    }

    // MARK: - 1. CALENDAR

    private var targets: [CalendarEventWriteTarget] {
        let all = CalendarScreenTargets.all(appState: appState, controller: context.controller)
        guard let original = draft.original else { return all }
        // A change can only move an event within its own account.
        let account = original.source == .eventKit ? CalendarScreenTargets.macAccount.id : original.accountID
        return all.filter { $0.account.id == account }
    }

    /// The calendar the form stands on: the chosen one, the event's own, else the default.
    private func target(among targets: [CalendarEventWriteTarget], sources: CalendarColumnSources) -> CalendarEventWriteTarget? {
        if let chosen = draft.target { return chosen }
        if let original = draft.original {
            return targets.first { $0.calendar.id == original.calendarID }
        }
        return CalendarScreenColumnModel.defaultTarget(among: targets, sources: sources)
    }

    /// The accounts and calendars behind the default rule, as the column reads them.
    private var sources: CalendarColumnSources {
        CalendarScreenTargets.sources(appState: appState, controller: context.controller, store: .standard)
    }

    private func fields(for target: CalendarEventWriteTarget?) -> CalendarFormFields {
        guard let target else { return CalendarFormFields() }
        return CalendarFormFields.make(provider: target.account.provider, calendar: target.calendar,
                                       original: draft.original)
    }

    // MARK: - 2. BODY

    var body: some View {
        let state = model.saveState(for: draft)
        let failed = gate?.failure.flatMap { $0.proposalID == draft.saving && draft.saving != nil ? $0 : nil }
        // The calendars, the target and the fields are worked out once per drawing and handed to
        // every row. A popup choice changes the draft, so the next drawing works them out again.
        let writeTargets = self.targets
        let writeTarget = target(among: writeTargets, sources: sources)
        let formFields = fields(for: writeTarget)
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                    titleField
                    timeRows(fields: formFields)
                    eventTypeRow(fields: formFields)
                    row(.arrowsClockwise) { repeatField }
                    let quietType = CalendarScreenFormModel.isQuietType(draft.event.eventType)
                    if formFields.guests && !quietType {
                        row(.users) {
                            CalendarScreenGuestField(
                                context: context, draft: draft, lastTime: lastTime,
                                externalFocus: $guestsFocused)
                        }
                        // The floating list belongs to this row, above every row that follows it.
                        .zIndex(guestsFocused ? 1 : 0)
                    }
                    if !quietType { meetingLink(fields: formFields) }
                    row(.pushPinSimple) {
                        CalendarField(placeholder: CalendarScreenFormCopy.placePlaceholder, text: binding(\.location),
                                      accessibilityLabel: CalendarCopy.EventEditor.location,
                                      onSubmit: { trigger(.returnInField) })
                    }
                    row(.textAlignLeft) { descriptionField }
                    TranscriberDivider()
                    row(.calendarBlank) { calendarField(targets: writeTargets, target: writeTarget, fields: formFields) }
                    row(.folderSimple) { folderField }
                    row(.briefcase) { showAsFields(fields: formFields) }
                    row(.bell) { reminderFields(fields: formFields) }
                    notices
                }
                // While a write runs the fields are off, for as short as it lasts: typing then
                // would be discarded when the write lands.
                .disabled(gate?.isWriting == true)
                .padding(TranscriberTheme.spacing16)
                .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            if state.holdsWork || failed != nil || draft.original?.canModify == true {
                TranscriberDivider()
                footer(state: state, failed: failed, target: writeTarget)
            }
        }
        .frame(minWidth: 0, maxWidth: .infinity)
        .onAppear {
            syncFieldState()
            if draft.original == nil && draft.event.title.isEmpty {
                DispatchQueue.main.async { titleFocused = true }
            }
        }
        .onChange(of: model.titleFocusRequests) { _, _ in
            // A press on the draft's own block puts the caret back in the title.
            DispatchQueue.main.async { titleFocused = true }
        }
        .onChange(of: model.focusRequest) { _, _ in
            // A refused trigger puts the caret in the field that needs work.
            DispatchQueue.main.async {
                switch model.focusField {
                case .title: titleFocused = true
                case .startDate: startDateFocused = true
                case .endDate: endDateFocused = true
                case .startTime: startTimeFocused = true
                case .endTime: endTimeFocused = true
                case .length: lengthFocused = true
                case .guests: guestsFocused = true
                case nil: break
                }
            }
        }
        .task(id: draft.original?.id) { await loadLastTime() }
        .onChange(of: typed) { _, _ in syncFieldState() }
        .onChange(of: lengthEdit) { _, _ in syncFieldState() }
        .transcriberKeyMonitor(
            isActive: true, editorShortcuts: [Self.saveKey, .escape], composingShortcuts: [Self.saveKey]
        ) { command, focus in
            switch command {
            case .shortcut(Self.saveKey): trigger(.commandReturn)
            case .activate:
                // The guest field takes Return itself and only adds. Every other one-line field
                // saves through the rule; a multi-line editor keeps its newline.
                guard focus == .singleLineField, !guestsFocused else { return false }
                trigger(.returnInField)
            case .escape: cancel()
            default: return false
            }
            return true
        }
    }

    /// Hands the current field text to the model before every key trigger. Click and navigation
    /// triggers read the same stored fields through the model's one save-state gathering.
    private func syncFieldState() {
        let typed = typed, lengthEdit = lengthEdit
        model.editDraft { next in
            next.typedDates = typed
            next.lengthEdit = lengthEdit
        }
    }

    private func trigger(_ trigger: CalendarSaveTrigger) {
        syncFieldState()
        model.trigger(trigger)
    }

    private static let saveKey = TranscriberShortcut(key: .returnKey, .command)

    /// A row that starts with the mark of what it holds.
    private func row<Content: View>(
        _ icon: TranscriberPhosphorName?, @ViewBuilder _ content: () -> Content
    ) -> some View {
        HStack(alignment: .top, spacing: TranscriberTheme.spacing8) {
            Group {
                if let icon {
                    TranscriberIcon(icon, size: TranscriberTheme.glyphSmall)
                        .foregroundStyle(TranscriberTheme.textTertiary)
                } else {
                    Color.clear
                }
            }
            .frame(width: TranscriberTheme.glyphSmall, height: rem(TranscriberControlSize.regular.height))
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) { content() }
                .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - 3. TITLE AND TIME

    private var titleField: some View {
        TextField("", text: binding(\.title))
            .textFieldStyle(.plain)
            .focused($titleFocused)
            .onSubmit { trigger(.returnInField) }
            .transcriberField(CalendarScreenFormCopy.titlePlaceholder, value: draft.event.title,
                              isFocused: titleFocused, font: TranscriberTheme.title3(),
                              accessibilityLabel: CalendarCopy.EventEditor.title)
    }

    @ViewBuilder
    private func timeRows(fields formFields: CalendarFormFields) -> some View {
        let event = draft.event
        let calendar = formCalendar
        let spansDays = event.isAllDay || !calendar.isDate(event.start, inSameDayAs: event.end)
        if !event.isAllDay {
            row(.clock) {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: TranscriberTheme.spacing6) {
                        times
                        length
                    }
                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                        HStack(spacing: TranscriberTheme.spacing6) { times }
                        length
                    }
                }
            }
        }
        row(event.isAllDay ? .clock : nil) {
            dateField(CalendarCopy.EventEditor.startDate, itemID: "calendar-screen.form.start",
                      date: Binding(get: { event.start }, set: { day in
                          change {
                              $0.event.moveStart(to: CalendarTimeEntry.date(on: day, keepingTimeOf: $0.event.start, calendar: calendar))
                          }
                      }), typed: $typed.startDay, focus: $startDateFocused)
            if spansDays {
                dateField(CalendarCopy.EventEditor.endDate, itemID: "calendar-screen.form.end",
                          date: Binding(get: {
                              event.isAllDay ? CalendarScreenFormModel.lastDay(of: event, calendar: calendar) : event.end
                          }, set: { day in
                              change {
                                  if $0.event.isAllDay {
                                      let next = calendar.date(byAdding: .day, value: 1, to: day) ?? day
                                      $0.event.end = calendar.startOfDay(for: next)
                                  } else {
                                      $0.event.end = CalendarTimeEntry.date(on: day, keepingTimeOf: $0.event.end, calendar: calendar)
                                  }
                              }
                          }), typed: $typed.endDay, focus: $endDateFocused)
            }
            HStack(spacing: TranscriberTheme.spacing8) {
                Toggle(CalendarCopy.EventEditor.allDay, isOn: Binding(
                    get: { event.isAllDay },
                    set: { on in change { CalendarScreenFormModel.setAllDay(on, in: &$0.event, calendar: calendar) } }))
                    .labelsHidden()
                    .toggleStyle(.transcriberSwitch)
                Text(CalendarCopy.EventEditor.allDay)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textRow)
                    .fixedSize()
                Spacer(minLength: TranscriberTheme.spacing8)
                // No zone word for an event whose zone name this Mac cannot read: the word would
                // name this Mac's zone over times that are not in it.
                if !event.isAllDay && formFields.takesTimeZone && draft.original?.timeZoneName == nil { zone }
            }
        }
    }

    /// The event type, chosen only in a new draft on a calendar that takes it; a stored event
    /// only shows the type it was made with, which cannot change after the event is made.
    @ViewBuilder
    private func eventTypeRow(fields formFields: CalendarFormFields) -> some View {
        if CalendarScreenFormModel.choosesEventType(draft: draft, fields: formFields) {
            row(.tag) {
                popUp("eventtype", label: CalendarScreenFormCopy.eventTypeLabel,
                      titles: CalendarScreenFormModel.eventTypes.map(\.title),
                      selected: CalendarScreenFormModel.eventTypes.firstIndex {
                          $0.id == (draft.event.eventType ?? "default")
                      }) { index in
                    change {
                        let id = CalendarScreenFormModel.eventTypes[index].id
                        $0.event.eventType = id == "default" ? nil : id
                    }
                }
            }
        } else if let original = draft.original, original.eventType != nil {
            row(.tag) {
                Text(CalendarScreenFormCopy.eventTypeTitle(original.eventType))
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textRow)
                    .frame(minHeight: rem(TranscriberControlSize.regular.height))
            }
        }
    }

    @ViewBuilder
    private var times: some View {
        CalendarTimeField(
            label: CalendarCopy.EventEditor.startTime,
            date: Binding(get: { draft.event.start }, set: { time in change { $0.event.moveStart(to: time) } }),
            typed: $typed.startTime, width: rem(CalendarScreenFormMetrics.timeWidth),
            onSubmit: { trigger(.returnInField) }, calendar: formCalendar, externalFocus: $startTimeFocused)
        TranscriberIcon(.arrowRight, size: TranscriberTheme.glyphSmall)
            .foregroundStyle(TranscriberTheme.textTertiary)
            .accessibilityHidden(true)
        CalendarTimeField(label: CalendarCopy.EventEditor.endTime, date: binding(\.end), typed: $typed.endTime,
                          width: rem(CalendarScreenFormMetrics.timeWidth),
                          onSubmit: { trigger(.returnInField) }, calendar: formCalendar, externalFocus: $endTimeFocused)
    }

    /// The length beside the times, typed as words like "45m" or "1h 30m". The end follows when
    /// the field is left or Return is pressed; a text that is not a length goes back to the old
    /// length without a word of error.
    @ViewBuilder
    private var length: some View {
        let seconds = CalendarScreenFormModel.wallLength(
            from: draft.event.start, to: draft.event.end, calendar: formCalendar)
        if seconds > 0 {
            let shown = CalendarPageModel.durationLabel(seconds: seconds)
            let text = Binding(get: { lengthEdit ?? shown }, set: { lengthEdit = $0 })
            TextField("", text: text)
                .textFieldStyle(.plain)
                .focused($lengthFocused)
                .onSubmit { commitLength(); trigger(.returnInField) }
                .transcriberField(nil, value: lengthFocused ? (lengthEdit ?? shown) : shown,
                                  isFocused: lengthFocused,
                                  accessibilityLabel: CalendarScreenFormCopy.lengthLabel)
                .frame(width: rem(CalendarScreenFormMetrics.lengthWidth))
                .onChange(of: lengthFocused) { _, focused in
                    if focused { lengthEdit = shown } else { commitLength() }
                }
        }
    }

    private func commitLength() {
        guard let text = lengthEdit else { return }
        lengthEdit = nil
        guard let seconds = CalendarScreenFormModel.parseLength(text) else { return }
        change { $0.event.end = $0.event.start.addingTimeInterval(seconds) }
    }

    /// The zone word beside All day, now a menu that opens from it: this Mac's zone first,
    /// then the recent ones, then all, with a search field. Changing it keeps the clock time
    /// the form shows and moves the moment; the grid stays in this Mac's zone. The rows are
    /// built only when the menu opens, and the recent zones go through the page model's store.
    /// The word wears the quiet trigger face — its caret, its hover edge and the hand — at the
    /// same size, so the row around it does not grow.
    private var zone: some View {
        let macZone = context.calendar.timeZone
        let current = draft.event.timeZone ?? macZone
        let name = CalendarScreenFormModel.zoneName(current)
        return TranscriberMenuTrigger(
            itemID: "calendar-screen.form.zone",
            title: CalendarScreenFormCopy.timeZone,
            sections: [],
            sectionsProvider: { [self] in
                CalendarScreenFormModel.zoneSections(
                    current: current, macZone: macZone, recent: model.recentZones(macZone: macZone),
                    onSelect: { zone in
                        model.rememberZone(zone, macZone: macZone)
                        change { $0.event = CalendarScreenFormModel.movedToZone($0.event, to: zone, macZone: macZone) }
                    })
            },
            placeholder: CalendarScreenFormCopy.searchTimeZones,
            selectedID: "zone-\(current.identifier)",
            queryLabel: CalendarScreenFormCopy.timeZone,
            face: .bare
        ) {
            HStack(spacing: TranscriberTheme.spacing4) {
                Text(name)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .transcriberCut(name)
                TranscriberTriggerCaret(size: rem(TranscriberStep.glyph12))
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .accessibilityHidden(true)
            }
        }
        .transcriberHelp(current.localizedName(for: .generic, locale: .current) ?? name)
        .accessibilityLabel(CalendarScreenFormCopy.timeZone)
        .accessibilityValue(name)
    }

    private func dateField(
        _ label: String, itemID: String, date: Binding<Date>, typed: Binding<TranscriberTypedDate?>,
        focus: FocusState<Bool>.Binding
    ) -> some View {
        TranscriberDateField(
            itemID: itemID, label: label, selection: date, fillsWidth: true, display: .weekday,
            timeZone: formCalendar.timeZone,
            onTyping: { typed.wrappedValue = $0 }, onSubmit: { trigger(.returnInField) },
            externalFocus: focus)
    }

    private var descriptionField: some View {
        TextEditor(text: binding(\.notes))
            .font(TranscriberTheme.callout())
            .scrollContentBackground(.hidden)
            .focused($notesFocused)
            .frame(height: rem(TranscriberRowHeight.twoLine.height + TranscriberControlSize.regular.height))
            .padding(TranscriberTheme.spacing4)
            .overlay(alignment: .topLeading) {
                if draft.event.notes.isEmpty {
                    Text(CalendarScreenFormCopy.descriptionPlaceholder)
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .padding(.horizontal, TranscriberTheme.spacing8)
                        .padding(.vertical, TranscriberTheme.spacing4)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
            .transcriberTextArea(isFocused: notesFocused)
            .accessibilityLabel(CalendarScreenFormCopy.descriptionLabel)
    }

    // MARK: - 4. CHOICES

    private var repeatField: some View {
        let choices = CalendarScreenFormModel.repeatChoices(for: draft, calendar: formCalendar)
        // A kept rule of another shape stays what the calendar holds.
        let selected = choices.firstIndex { $0.value == draft.event.repeats } ?? 0
        return popUp("repeat", label: CalendarScreenFormCopy.repeatLabel, titles: choices.map(\.title),
                     selected: selected) { index in
            change { $0.event.repeats = choices[index].value }
        }
    }

    @ViewBuilder
    private func meetingLink(fields: CalendarFormFields) -> some View {
        switch fields.meetingLink {
        case .hidden:
            EmptyView()
        case .offer(let label):
            row(.videoCamera) {
                HStack(spacing: TranscriberTheme.spacing8) {
                    Toggle(label, isOn: binding(\.addMeet))
                        .labelsHidden()
                        .toggleStyle(.transcriberSwitch)
                    Text(label)
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(minHeight: rem(TranscriberControlSize.regular.height))
            }
        case .fixed(let sentence):
            row(.videoCamera) {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                    if let url = draft.original?.meetingURL {
                        Text(CalendarScreenPanelModel.callName(url))
                            .font(TranscriberTheme.callout())
                            .foregroundStyle(TranscriberTheme.textPrimary)
                    }
                    caption(sentence)
                }
                .padding(.top, TranscriberTheme.spacing4)
            }
        }
    }

    @ViewBuilder
    private func calendarField(targets: [CalendarEventWriteTarget], target: CalendarEventWriteTarget?,
                               fields: CalendarFormFields) -> some View {
        if let target, fields.choosesCalendar, targets.count > 1 {
            popUp("calendar", label: CalendarCopy.Shared.calendar, titles: targets.map(calendarTitle),
                  selected: targets.firstIndex { $0.id == target.id }) { index in
                change {
                    $0.target = targets[index]
                    $0.choosesTarget = true
                }
            }
        } else {
            let words = target.map(calendarTitle) ?? draft.original?.calendarName
                ?? CalendarCopy.EventEditor.noWritableCalendar
            Text(words)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textRow)
                .transcriberCut(words, truncation: .middle)
                .transcriberHelp(words)
                .frame(minHeight: rem(TranscriberControlSize.regular.height))
            if draft.original?.source == .microsoftCalendar { caption(CalendarCopy.Write.noMove) }
        }
    }

    private func calendarTitle(_ target: CalendarEventWriteTarget) -> String {
        target.account.provider == .apple
            ? target.calendar.displayName
            : CalendarCopy.EventEditor.calendarChoice(target.calendar.displayName, target.account.email)
    }

    private var folderField: some View {
        let folders = CalendarScreenFormModel.folderChoices(appState.folders)
        let selected = draft.folderID.flatMap { id in folders.firstIndex { $0.id == id } }
        let closed = selected.map { CalendarScreenFormCopy.folder(folders[$0].path) }
            ?? CalendarScreenFormCopy.noFolder
        return popUp("folder", label: CalendarScreenFormCopy.folderLabel,
                     titles: [CalendarScreenFormCopy.noFolder] + folders.map(\.path),
                     selected: selected.map { $0 + 1 } ?? 0, closed: closed) { index in
            change {
                $0.folderID = index == 0 ? nil : folders[index - 1].id
                $0.setsFolder = true
            }
        }
    }

    @ViewBuilder
    private func showAsFields(fields: CalendarFormFields) -> some View {
        let isFree = (draft.event.availability ?? draft.original?.availability) == .free
        let showAs = popUp("showas", label: CalendarScreenFormCopy.showAs,
                           titles: [CalendarScreenFormCopy.busy, CalendarScreenFormCopy.free],
                           selected: isFree ? 1 : 0) { index in
            change { $0.event.availability = index == 1 ? .free : .busy }
        }
        if fields.visibility {
            let isPrivate = draft.event.isPrivate ?? draft.original?.isPrivate ?? false
            let visibility = popUp(
                "visibility", label: CalendarScreenFormCopy.visibility,
                titles: [CalendarScreenFormCopy.defaultVisibility, CalendarScreenFormCopy.privateEvent],
                selected: isPrivate ? 1 : 0
            ) { index in
                change { $0.event.isPrivate = index == 1 }
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: TranscriberTheme.spacing8) {
                    showAs.fixedSize()
                    visibility.fixedSize()
                }
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                    showAs
                    visibility
                }
            }
        } else {
            showAs
        }
    }

    @ViewBuilder
    private func reminderFields(fields: CalendarFormFields) -> some View {
        let held = draft.event.reminders ?? draft.original?.reminders
        let reminders = held ?? []
        let limit = fields.reminderLimit
        if held == nil {
            caption(CalendarScreenFormCopy.defaultReminders)
                .frame(minHeight: rem(TranscriberControlSize.regular.height))
        }
        ForEach(Array(reminders.enumerated()), id: \.offset) { index, reminder in
            var minutes = CalendarScreenFormModel.reminderMinutes
            if !minutes.contains(reminder.minutesBefore) { minutes.append(reminder.minutesBefore) }
            let choices = minutes
            return HStack(spacing: TranscriberTheme.spacing4) {
                popUp("reminder-\(index)", label: CalendarScreenFormCopy.reminder,
                      titles: choices.map(CalendarScreenFormModel.reminderTitle),
                      selected: choices.firstIndex(of: reminder.minutesBefore)) { choice in
                    var next = reminders
                    next[index] = CalendarReminder(minutesBefore: choices[choice], byEmail: reminder.byEmail)
                    change { $0.event.reminders = next }
                }
                Button {
                    var next = reminders
                    next.remove(at: index)
                    change { $0.event.reminders = next }
                } label: {
                    TranscriberIcon(.x, size: TranscriberTheme.glyphSmall)
                }
                .transcriberIconButton(help: CalendarScreenFormCopy.removeReminder, size: .compact)
                .accessibilityLabel(CalendarScreenFormCopy.removeReminder)
            }
        }
        if let limit, reminders.count >= limit.count {
            caption(limit.sentence)
        } else {
            Button {
                change { $0.event.reminders = reminders + [CalendarReminder(minutesBefore: 10)] }
            } label: {
                TranscriberButtonLabel(CalendarScreenFormCopy.addReminder, leading: .plus)
            }
            .buttonStyle(.transcriber(.quiet, size: .regular, hangs: .leading))
        }
    }

    private func popUp(
        _ id: String, label: String, titles: [String], selected: Int?, closed: String? = nil,
        onSelect: @escaping (Int) -> Void
    ) -> TranscriberPopUpButton {
        TranscriberPopUpButton(
            itemID: "calendar-screen.form.\(id)", label: label,
            choices: titles.enumerated().map { TranscriberAction(id: "\(id)-\($0.offset)", title: $0.element, symbol: "") },
            selectedIndex: selected, closedTitle: closed, isFormField: true, onSelect: onSelect)
    }

    private func caption(_ words: String) -> some View {
        Text(words)
            .font(TranscriberTheme.caption())
            .foregroundStyle(TranscriberTheme.textTertiary)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: - 5. FOOT

    @ViewBuilder
    private var notices: some View {
        if let problem = model.validationProblem {
            TranscriberNotice(style: .warning, message: problem.sentence)
        } else if typed.endsTooEarly(in: draft.event, calendar: formCalendar) && !draft.event.isAllDay {
            TranscriberNotice(style: .warning, message: CalendarCopy.EventEditor.endAfterStart)
        }
    }

    private enum FooterAction: Identifiable {
        case cancel, retry, send

        var id: String {
            switch self {
            case .cancel: "cancel"
            case .retry: "retry"
            case .send: "send"
            }
        }
    }

    private func footer(state: CalendarSaveState, failed: CalendarCommitFailure?,
                        target: CalendarEventWriteTarget?) -> some View {
        var actions: [FooterAction] = [.cancel]
        if failed?.canRetry == true {
            actions.append(.retry)
        } else if state.hasGuests && state.holdsWork {
            actions.append(.send)
        }
        let buttons = TranscriberDialogButtonRow(items: actions) { action in
            footerButton(action, state: state, target: target)
        }
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            if let failed {
                TranscriberNotice(style: .failure, message: failed.message)
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: TranscriberTheme.spacing12) {
                    trashButton
                    if !state.hasGuests && failed == nil && state.holdsWork { savesCaption }
                    Spacer(minLength: 0)
                    buttons
                }
                HStack(spacing: TranscriberTheme.spacing12) {
                    trashButton
                    Spacer(minLength: 0)
                    buttons
                }
            }
        }
        .padding(TranscriberTheme.spacing12)
    }

    /// A quiet trash at the foot of a stored event's form, never of a new draft. It sends the
    /// same delete proposal the panel foot and the Delete key send, so the gate asks its
    /// questions about guests and series and the Undo stands.
    private var trashButton: some View {
        Group {
            if let original = draft.original, original.canModify {
                Button {
                    let proposal = CalendarEditProposal(
                        kind: .delete, event: original,
                        old: CalendarEditSlot(start: original.startDate, end: original.endDate,
                                              isAllDay: original.isAllDay))
                    // The delete is a proposal this form sends, so it marks its id on the
                    // draft: the gate closes this form when it lands and names a failure here.
                    change { $0.saving = proposal.id }
                    context.gate.submit(proposal)
                } label: {
                    TranscriberIcon(.trash, size: TranscriberTheme.glyphSmall)
                        .frame(width: rem(TranscriberControlSize.regular.height),
                               height: rem(TranscriberControlSize.regular.height))
                        .contentShape(Rectangle())
                }
                .transcriberIconButton(help: CalendarScreenPanelCopy.removeWord(for: original),
                                       size: .regular, tone: .quiet)
                .accessibilityLabel(CalendarScreenPanelCopy.removeWord(for: original))
                // A running write comes first: the delete queues behind it otherwise.
                .disabled(gate?.isWriting == true)
            }
        }
    }

    /// The quiet word at the left of the foot of a form without guests: with guests nothing
    /// stands there, and the caption goes when it does not fit beside Cancel.
    private var savesCaption: some View {
        Text(CalendarScreenFormCopy.savesWhenYouLeave)
            .font(TranscriberTheme.caption())
            .foregroundStyle(TranscriberTheme.textTertiary)
            .fixedSize()
    }

    @ViewBuilder
    private func footerButton(_ action: FooterAction, state: CalendarSaveState,
                              target: CalendarEventWriteTarget?) -> some View {
        switch action {
        case .cancel:
            Button(action: cancel) {
                TranscriberDialogButtonLabel(
                    title: CalendarCopy.Shared.cancel,
                    cap: TranscriberShortcut.escape.label)
            }
            .buttonStyle(.transcriber(.secondary, size: .regular))
        case .retry:
            Button { gate?.retry() } label: {
                TranscriberDialogButtonLabel(
                    title: CalendarCopy.Shared.tryAgain, cap: Self.saveKey.label)
            }
            .buttonStyle(.transcriber(.primary, size: .regular))
            .disabled(gate?.isWriting == true)
        case .send:
            let sendTitle = draft.original == nil
                ? CalendarQuestionCopy.sendInvite : CalendarQuestionCopy.sendUpdate
            // Where the provider refuses a quiet write there is no arrow, only the send button.
            let sections: [TranscriberActionSection] = gate?.quietRefused(for: draft) == true ? [] : [
                TranscriberActionSection(id: "save-without-mail", actions: [
                    TranscriberAction(
                        id: "save-without-mail", title: CalendarQuestionCopy.saveWithoutMail, symbol: "") {
                            trigger(.saveQuietButton)
                        },
                ]),
            ]
            TranscriberSplitButton(
                title: sendTitle, sections: sections,
                menuID: "calendar-screen.form.send-options",
                menuTitle: CalendarScreenFormCopy.moreWaysToSave
            ) { trigger(.sendButton) }
            .disabled(
                !state.hasTitle || state.hasUnreadText || state.hasUnaddedGuest
                    || gate?.isWriting == true || target == nil)
        }
    }

    // MARK: - 6. WORK

    private func change(_ edit: (inout CalendarScreenDraft) -> Void) {
        model.editDraft(edit)
    }

    private func binding<Value>(_ path: WritableKeyPath<CalendarEventDraft, Value>) -> Binding<Value> {
        Binding(get: { draft.event[keyPath: path] }, set: { value in change { $0.event[keyPath: path] = value } })
    }

    private func cancel() {
        // A running write comes first: Escape waits like every other trigger. Otherwise a drag
        // puts its block back and leaves the form as it is.
        if gate?.isWriting != true, model.drag.cancel() { return }
        trigger(.escape)
    }

    private func loadLastTime() async {
        guard let original = draft.original else { return }
        let inputs = context.data.inputs
        guard let last = CalendarPageModel.lastSeriesMeeting(
            of: original, in: inputs.seriesMeetings + inputs.recorded, knownAs: inputs.knownAs) else { return }
        let databaseURL = context.controller.dictationStore.resolvedDatabaseURL
        let people = await Task.detached(priority: .utility) {
            (try? DictationStore(databaseURL: databaseURL).listMeetingParticipants(meetingID: last.id)) ?? []
        }.value
        guard !Task.isCancelled else { return }
        lastTime = people.compactMap { person in
            person.emailAddress.flatMap {
                CalendarScreenGuestModel.isAddress($0) ? CalendarDraftGuest(email: $0, name: person.displayName) : nil
            }
        }
    }
}
