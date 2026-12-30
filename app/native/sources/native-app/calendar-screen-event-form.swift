// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Event Form
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The form of a new or edited event in the right panel. Its values are the draft the panel holds,
// so the grid draws the block as it is typed, and Save hands the draft to the commit gate.
import SwiftUI
import TranscriberCore

struct CalendarScreenEventForm: View {
    let context: CalendarScreenContext
    let draft: CalendarScreenDraft

    @State private var typed = CalendarTypedDates()
    @State private var problem: CalendarScreenFormModel.Problem? = nil
    @State private var lastTime: [CalendarDraftGuest] = []
    @FocusState private var titleFocused: Bool
    @FocusState private var notesFocused: Bool

    private var model: CalendarScreenModel { context.model }
    private var appState: AppState { context.appState }
    private var gate: CalendarScreenCommit? { context.gate as? CalendarScreenCommit }

    // MARK: - 1. CALENDAR

    private var targets: [CalendarEventWriteTarget] {
        let all = CalendarScreenTargets.all(appState: appState, controller: context.controller)
        guard let original = draft.original else { return all }
        // A change can only move an event within its own account.
        let account = original.source == .eventKit ? CalendarScreenTargets.macAccount.id : original.accountID
        return all.filter { $0.account.id == account }
    }

    /// The calendar the form stands on: the chosen one, the event's own, else the default.
    private var target: CalendarEventWriteTarget? {
        if let chosen = draft.target { return chosen }
        if let original = draft.original {
            return targets.first { $0.calendar.id == original.calendarID }
        }
        let sources = CalendarScreenTargets.sources(appState: appState, controller: context.controller, store: .standard)
        let id = CalendarScreenColumnModel.defaultCalendarID(sources)
        return targets.first { $0.calendar.id == id } ?? targets.first
    }

    private var fields: CalendarFormFields {
        guard let target else { return CalendarFormFields() }
        return CalendarFormFields.make(provider: target.account.provider, calendar: target.calendar,
                                       original: draft.original)
    }

    // MARK: - 2. BODY

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                    titleField
                    timeRows
                    row(.arrowsClockwise) { repeatField }
                    if fields.guests {
                        row(.users) {
                            CalendarScreenGuestField(context: context, draft: draft, lastTime: lastTime)
                        }
                    }
                    meetingLink
                    row(.pushPinSimple) {
                        CalendarField(placeholder: CalendarScreenFormCopy.placePlaceholder, text: binding(\.location),
                                      accessibilityLabel: CalendarCopy.EventEditor.location)
                    }
                    row(.textAlignLeft) { descriptionField }
                    TranscriberDivider()
                    row(.calendarBlank) { calendarField }
                    row(.folderSimple) { folderField }
                    row(.briefcase) { showAsFields }
                    row(.bell) { reminderFields }
                    notices
                }
                .padding(TranscriberTheme.spacing16)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            TranscriberDivider()
            footer
        }
        .onAppear {
            if draft.original == nil && draft.event.title.isEmpty {
                DispatchQueue.main.async { titleFocused = true }
            }
        }
        .task(id: draft.original?.id) { await loadLastTime() }
        .onChange(of: typed) { _, _ in problem = nil }
        .transcriberKeyMonitor(
            isActive: true, editorShortcuts: [Self.saveKey, .escape], composingShortcuts: [Self.saveKey]
        ) { command, _ in
            switch command {
            case .shortcut(Self.saveKey): save()
            case .escape: cancel()
            default: return false
            }
            return true
        }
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
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - 3. TITLE AND TIME

    private var titleField: some View {
        TextField("", text: binding(\.title))
            .textFieldStyle(.plain)
            .focused($titleFocused)
            .transcriberField(CalendarScreenFormCopy.titlePlaceholder, value: draft.event.title,
                              isFocused: titleFocused, accessibilityLabel: CalendarCopy.EventEditor.title)
    }

    @ViewBuilder
    private var timeRows: some View {
        let event = draft.event
        let spansDays = event.isAllDay || !context.calendar.isDate(event.start, inSameDayAs: event.end)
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
                              $0.event.moveStart(to: CalendarTimeEntry.date(on: day, keepingTimeOf: $0.event.start))
                          }
                      }), typed: $typed.startDay)
            if spansDays {
                dateField(CalendarCopy.EventEditor.endDate, itemID: "calendar-screen.form.end",
                          date: Binding(get: {
                              event.isAllDay ? CalendarScreenFormModel.lastDay(of: event) : event.end
                          }, set: { day in
                              change {
                                  if $0.event.isAllDay {
                                      let next = context.calendar.date(byAdding: .day, value: 1, to: day) ?? day
                                      $0.event.end = context.calendar.startOfDay(for: next)
                                  } else {
                                      $0.event.end = CalendarTimeEntry.date(on: day, keepingTimeOf: $0.event.end)
                                  }
                              }
                          }), typed: $typed.endDay)
            }
            HStack(spacing: TranscriberTheme.spacing8) {
                Toggle(CalendarCopy.EventEditor.allDay, isOn: Binding(
                    get: { event.isAllDay },
                    set: { on in change { CalendarScreenFormModel.setAllDay(on, in: &$0.event) } }))
                    .labelsHidden()
                    .toggleStyle(.transcriberSwitch)
                Text(CalendarCopy.EventEditor.allDay)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textRow)
                    .fixedSize()
                Spacer(minLength: TranscriberTheme.spacing8)
                if !event.isAllDay { zone }
            }
        }
    }

    @ViewBuilder
    private var times: some View {
        CalendarTimeField(
            label: CalendarCopy.EventEditor.startTime,
            date: Binding(get: { draft.event.start }, set: { time in change { $0.event.moveStart(to: time) } }),
            typed: $typed.startTime)
        TranscriberIcon(.arrowRight, size: TranscriberTheme.glyphSmall)
            .foregroundStyle(TranscriberTheme.textTertiary)
            .accessibilityHidden(true)
        CalendarTimeField(label: CalendarCopy.EventEditor.endTime, date: binding(\.end), typed: $typed.endTime)
    }

    @ViewBuilder
    private var length: some View {
        let seconds = draft.event.end.timeIntervalSince(draft.event.start)
        if seconds > 0 {
            Text(CalendarPageModel.durationLabel(seconds: seconds))
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .fixedSize()
        }
    }

    /// The times are those of this Mac's zone, which is named so they are never in doubt.
    private var zone: some View {
        let identifier = context.calendar.timeZone.identifier
        let name = (identifier.split(separator: "/").last.map(String.init) ?? identifier)
            .replacingOccurrences(of: "_", with: " ")
        return Text(name)
            .font(TranscriberTheme.caption())
            .foregroundStyle(TranscriberTheme.textTertiary)
            .transcriberCut(name)
            .transcriberHelp(context.calendar.timeZone.localizedName(for: .generic, locale: .current) ?? name)
    }

    private func dateField(
        _ label: String, itemID: String, date: Binding<Date>, typed: Binding<TranscriberTypedDate?>
    ) -> some View {
        TranscriberDateField(
            itemID: itemID, label: label, selection: date, fillsWidth: true, display: .weekday,
            onTyping: { typed.wrappedValue = $0 })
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
        let choices = CalendarScreenFormModel.repeatChoices(for: draft, calendar: context.calendar)
        // A kept rule of another shape stays what the calendar holds.
        let selected = choices.firstIndex { $0.value == draft.event.repeats } ?? 0
        return popUp("repeat", label: CalendarScreenFormCopy.repeatLabel, titles: choices.map(\.title),
                     selected: selected) { index in
            change { $0.event.repeats = choices[index].value }
        }
    }

    @ViewBuilder
    private var meetingLink: some View {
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
    private var calendarField: some View {
        let targets = targets
        if let target, fields.choosesCalendar, targets.count > 1 {
            popUp("calendar", label: CalendarCopy.Shared.calendar, titles: targets.map(calendarTitle),
                  selected: targets.firstIndex { $0.id == target.id }) { index in
                change { $0.target = targets[index] }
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
    private var showAsFields: some View {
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
    private var reminderFields: some View {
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
        if let problem {
            TranscriberNotice(style: .warning, message: problem.sentence)
        } else if typed.endsTooEarly(in: draft.event) && !draft.event.isAllDay {
            TranscriberNotice(style: .warning, message: CalendarCopy.EventEditor.endAfterStart)
        }
    }

    private var footer: some View {
        let failed = gate?.failure.flatMap { $0.proposalID == draft.saving && draft.saving != nil ? $0 : nil }
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            if let failed {
                TranscriberNotice(style: .failure, message: failed.message)
            }
            HStack(spacing: TranscriberTheme.spacing8) {
                Button(action: cancel) {
                    HStack(spacing: TranscriberTheme.spacing8) {
                        TranscriberButtonLabel(CalendarCopy.Shared.cancel)
                        TranscriberKeyCap(glyph: TranscriberShortcut.escape.label).accessibilityHidden(true)
                    }
                }
                .buttonStyle(.transcriber(.secondary, size: .regular))
                .fixedSize()
                Spacer(minLength: 0)
                Button {
                    if failed?.canRetry == true { gate?.retry() } else { save() }
                } label: {
                    HStack(spacing: TranscriberTheme.spacing8) {
                        TranscriberButtonLabel(failed?.canRetry == true
                            ? CalendarCopy.Shared.tryAgain : CalendarScreenFormCopy.save)
                        TranscriberKeyCap(glyph: Self.saveKey.label).accessibilityHidden(true)
                    }
                }
                .buttonStyle(.transcriber(.primary, size: .regular))
                .disabled(gate?.isWriting == true || target == nil)
                .fixedSize()
            }
        }
        .padding(TranscriberTheme.spacing12)
    }

    // MARK: - 6. WORK

    private func change(_ edit: (inout CalendarScreenDraft) -> Void) {
        var next = draft
        edit(&next)
        // A changed form is a new write, not another try of the one that failed.
        if next != draft, gate?.failure?.proposalID == draft.saving { next.saving = nil }
        context.model.updateDraft(next)
    }

    private func binding<Value>(_ path: WritableKeyPath<CalendarEventDraft, Value>) -> Binding<Value> {
        Binding(get: { draft.event[keyPath: path] }, set: { value in change { $0.event[keyPath: path] = value } })
    }

    private func save() {
        guard gate?.isWriting != true, let target else { return }
        switch CalendarScreenFormModel.submission(draft, typed: typed, fields: fields, calendar: context.calendar) {
        case .failure(let found):
            problem = found
        case .success(var sent):
            // Only a calendar other than the event's own is a move.
            let moves = sent.original == nil || target.calendar.id != sent.original?.calendarID
            let proposal = CalendarEditProposal(
                kind: sent.original == nil ? .create : .edit, event: sent.original, draft: sent.event,
                target: moves ? target : nil, folderID: sent.folderID,
                setsFolder: sent.original == nil ? sent.folderID != nil : sent.setsFolder)
            sent.saving = proposal.id
            model.updateDraft(sent)
            context.gate.submit(proposal)
        }
    }

    private func cancel() {
        // Escape during a drag puts the block back and leaves the form as it is.
        guard !model.drag.cancel() else { return }
        model.dismissChoice()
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
