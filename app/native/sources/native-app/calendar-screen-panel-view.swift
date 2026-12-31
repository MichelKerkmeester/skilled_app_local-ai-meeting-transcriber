// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Panel View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import SwiftUI
import TranscriberCore

// MARK: - 1. PANEL
/// The right panel. The shell gives it its width, its ground and its resize edge, and this view
/// draws what `context.model.panelContent` names: what comes next when nothing is chosen, else
/// the chosen meeting, event, day or new event. Every change leaves as a proposal to the gate.
struct CalendarScreenPanelView: View {
    let context: CalendarScreenContext

    @Environment(\.calendarPageRenderInput) private var renderInput
    @State private var player = SpeakerSamplePlayer()
    @State private var tickFailure: String?
    @State private var failedTick: CalendarTaskLine?
    /// Counts the tries, so a notice that reads the same as the last one is new and is said again.
    @State private var tickTry = 0
    @State private var allGuestsOf: TodayCardID? = nil
    /// The earlier meetings of the next event's series, when that event lies past the shown range.
    @State private var nextSeries: [MeetingRecord] = []
    /// The folder chosen for the event that stands in the panel.
    @State private var chosenFolder: (key: String, id: Int64?)? = nil

    private var model: CalendarScreenModel { context.model }
    private var appState: AppState { context.appState }
    private var controller: TranscriberController { context.controller }

    private var source: CalendarPanelSource {
        var inputs = context.data.inputs
        let known = Set(inputs.seriesMeetings.map(\.id))
        inputs.seriesMeetings += nextSeries.filter { !known.contains($0.id) }
        let coming = UnifiedCalendarEvent.filter(
            appState.upcomingCalendarEvents + appState.laterCalendarEvents,
            disabledCalendarIDs: model.pageHiddenCalendarIDs(offInSettings: Set(appState.config.disabledCalendarIDs)))
        return CalendarPanelSource(
            inputs: inputs, allDayEvents: context.data.allDayEvents, comingEvents: renderInput == nil ? coming : [],
            consentedAccounts: Set(appState.calendarAccountWriteConsent.filter(\.value).keys),
            now: context.now, calendar: context.calendar)
    }

    var body: some View {
        let source = source
        // The next event and the chosen detail are worked out once per drawing and handed on.
        // The task keys read the same values, so a task fires exactly when what it loads changes.
        let next = CalendarScreenPanelModel.nextEvent(in: source)
        let detail = chosenDetail(in: source)
        GeometryReader { proxy in
            content(source: source, next: next, detail: detail, width: proxy.size.width)
        }
        .task(id: next.map(CalendarAnswers.key) ?? "") { await loadNextSeries(source, next: next) }
        .task(id: folderKey(detail)) { loadFolder(detail) }
        .onDisappear { player.stop() }
    }

    /// The detail of the chosen block, nil for every other panel content.
    private func chosenDetail(in source: CalendarPanelSource) -> CalendarPanelDetail? {
        guard case .block(let id) = model.panelContent else { return nil }
        return CalendarScreenPanelModel.detail(of: id, in: source)
    }

    @ViewBuilder
    private func content(source: CalendarPanelSource, next: UnifiedCalendarEvent?,
                         detail: CalendarPanelDetail?, width: CGFloat) -> some View {
        switch model.panelContent {
        case .idle:
            idle(source: source, next: next)
        case .block:
            if let detail {
                detailPane(detail, source: source, width: width)
            } else {
                idle(source: source, next: next)
            }
        case .day(let date):
            dayPane(CalendarScreenPanelModel.dayList(date, in: source), width: width)
        case .draft(let draft):
            draftPane(draft, width: width)
                // Another event's form starts fresh.
                .id(draft.original.map(CalendarAnswers.key) ?? "new-\(model.drag.newBlocks)")
        }
    }

    // MARK: - 2. CHOSEN ITEM

    private func detailPane(_ detail: CalendarPanelDetail, source: CalendarPanelSource, width: CGFloat) -> some View {
        pane(title: detail.title, width: width, foot: foot(detail)) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                factsLine(detail.facts, hex: detail.event?.calendarColorHex)
                headActions(detail)
            }
            .padding(.top, TranscriberTheme.spacing4)
        } content: {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
                if asksAnswer(detail) { answerCard(detail) }
                // An open invitation is answered first, so its guests read right under it.
                if let event = detail.event, detail.kind == .coming || detail.kind == .past, !event.guests.isEmpty {
                    guestList(event, id: detail.id)
                }
                facts(detail)
                if let summary = detail.summary {
                    rule
                    TranscriberDetailSection(title: detail.summaryTitle) { paragraph(summary) }
                }
                if !detail.tasks.isEmpty {
                    TranscriberDetailSection(title: CalendarCopy.DetailPane.openTasks(detail.tasks.count)) {
                        taskRows(detail.tasks)
                    }
                }
                if answersFirst(detail), let event = detail.event {
                    joinControls(event, joins: detail.joins, canAdd: detail.canAdd)
                }
                if detail.viewOnly {
                    Text(CalendarCopy.CalendarEditingCopy.viewOnly)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textRow)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    /// Only a meeting still to come can be answered.
    private func asksAnswer(_ detail: CalendarPanelDetail) -> Bool {
        detail.canAnswer && detail.kind == .coming
    }

    /// An invitation not accepted is read before it is joined, so its join stands last.
    private func answersFirst(_ detail: CalendarPanelDetail) -> Bool {
        asksAnswer(detail) && detail.answer != .accepted
    }

    /// The join of a coming event, or Open meeting and Play of a stored one.
    @ViewBuilder
    private func headActions(_ detail: CalendarPanelDetail) -> some View {
        if let meetingID = detail.meetingID {
            buttonRow {
                Button { controller.showMeetingDocument(id: meetingID) } label: {
                    TranscriberButtonLabel(CalendarCopy.Page.openMeeting, leading: .arrowSquareOut)
                }
                .buttonStyle(.transcriber(.secondary, size: .regular))
                if let path = detail.recordingPath {
                    let playing = player.playingSampleID == meetingID
                    Button { play(meetingID, path: path) } label: {
                        TranscriberButtonLabel(playing ? CalendarCopy.DetailPane.stop : CalendarCopy.DetailPane.play,
                                               leading: playing ? .stop : .play)
                    }
                    .buttonStyle(.transcriber(.secondary, size: .regular))
                }
            }
        } else if let event = detail.event, !answersFirst(detail) {
            joinControls(event, joins: detail.joins, canAdd: detail.canAdd)
        }
    }

    @ViewBuilder
    private func joinControls(_ event: UnifiedCalendarEvent, joins: [MeetingJoinDefaultAction], canAdd: Bool) -> some View {
        if !joins.isEmpty || canAdd {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                if let first = joins.first {
                    splitJoin(event, first: first, others: Array(joins.dropFirst()))
                }
                if canAdd {
                    Button {
                        controller.createMeetingFromCalendarEvent(event, folderID: nil)
                        model.reload()
                    } label: {
                        TranscriberButtonLabel(CalendarCopy.DetailPane.addToMeetings, leading: .plus)
                    }
                    .buttonStyle(.transcriber(.secondary, size: .regular))
                }
            }
        }
    }

    private func splitJoin(_ event: UnifiedCalendarEvent, first: MeetingJoinDefaultAction,
                           others: [MeetingJoinDefaultAction]) -> some View {
        let sections = others.isEmpty ? [] : [TranscriberActionSection(id: "join-ways", actions: others.map { way in
            TranscriberAction(id: "join-\(way.buttonLabel)", title: way.buttonLabel, symbol: way.symbolName) {
                controller.joinCalendarEvent(event, action: way)
            }
        })]
        return TranscriberSplitButton(
            title: first.buttonLabel, symbol: first.symbolName, sections: sections,
            menuID: "calendar-screen.join", menuTitle: CalendarCopy.EventEditor.join,
            spansRow: true, face: .neutral
        ) { controller.joinCalendarEvent(event, action: first) }
    }

    private func answerCard(_ detail: CalendarPanelDetail) -> some View {
        TranscriberCard(style: .raised, inset: TranscriberTheme.spacing12, fill: TranscriberTheme.surfacePrimary) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: TranscriberTheme.spacing6) {
                        question
                        Spacer(minLength: 0)
                        answers(detail)
                    }
                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                        question
                        HStack(spacing: TranscriberTheme.spacing6) { answers(detail) }
                    }
                }
                if let sentence = detail.answerSentence {
                    Text(sentence)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textRow)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var question: some View {
        Text(CalendarCopy.EventEditor.going)
            .font(TranscriberTheme.callout())
            .foregroundStyle(TranscriberTheme.textPrimary)
            .fixedSize()
    }

    private func answers(_ detail: CalendarPanelDetail) -> some View {
        ForEach([(CalendarEventResponse.accepted, CalendarCopy.EventEditor.yes),
                 (.tentative, CalendarCopy.EventEditor.maybe),
                 (.declined, CalendarCopy.EventEditor.no)], id: \.0) { response, label in
            let isCurrent = detail.answer == response
            Button {
                guard !isCurrent, let event = detail.event else { return }
                context.gate.submit(CalendarEditProposal(kind: .answer, event: event, response: response))
            } label: { TranscriberButtonLabel(label) }
            .buttonStyle(.transcriber(isCurrent ? .primary : .secondary, size: .regular))
            .accessibilityAddTraits(isCurrent ? .isSelected : [])
            .fixedSize()
        }
    }

    /// Buttons side by side while they fit whole, else one under the other.
    private func buttonRow<Buttons: View>(trailing: Bool = false, @ViewBuilder _ buttons: () -> Buttons) -> some View {
        let buttons = buttons()
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: TranscriberTheme.spacing8) {
                if trailing { Spacer(minLength: 0) }
                buttons.fixedSize()
            }
            VStack(alignment: trailing ? .trailing : .leading, spacing: TranscriberTheme.spacing8) { buttons }
                .frame(maxWidth: .infinity, alignment: trailing ? .trailing : .leading)
        }
    }

    private func guestList(_ event: UnifiedCalendarEvent, id: TodayCardID) -> some View {
        let shown = allGuestsOf == id ? event.guests : Array(event.guests.prefix(6))
        return TranscriberDetailSection(title: CalendarCopy.EventEditor.guestCount(event.guests.count)) {
            ForEach(shown) { guest in
                let name = guest.isSelf ? CalendarCopy.EventEditor.guestName(guest.displayName) : guest.displayName
                HStack(spacing: TranscriberTheme.spacing8) {
                    TranscriberIcon(guestIcon(guest.response), size: TranscriberTheme.glyphSmall, weight: .state,
                                    label: CalendarScreenPanelCopy.answered(guest.response))
                        .foregroundStyle(guestInk(guest.response))
                    Text(name)
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textRow)
                        .transcriberCut(name, truncation: .middle)
                        .transcriberHelp(guest.email)
                    if guest.isOrganizer { quiet(CalendarCopy.EventEditor.organizer) }
                    if guest.isOptional { quiet(CalendarCopy.EventEditor.optional) }
                    Spacer(minLength: 0)
                }
            }
            if event.guests.count > shown.count {
                Button { allGuestsOf = id } label: {
                    TranscriberButtonLabel(CalendarCopy.EventEditor.showAll(event.guests.count))
                }
                .buttonStyle(.transcriber(.quiet, size: .regular, hangs: .leading))
                .accessibilityLabel(CalendarCopy.EventEditor.showAllGuests(event.guests.count))
            }
        }
    }

    private func guestIcon(_ response: CalendarEventResponse) -> TranscriberPhosphorName {
        switch response {
        case .accepted: .check
        case .tentative: .question
        case .declined: .x
        case .needsAction: .minusCircle
        }
    }

    private func guestInk(_ response: CalendarEventResponse) -> Color {
        switch response {
        case .accepted: TranscriberTheme.successText
        case .tentative: TranscriberTheme.warningText
        case .declined: TranscriberTheme.destructiveText
        case .needsAction: TranscriberTheme.textTertiary
        }
    }

    /// The written facts in two groups: who and where it is filed, then what the calendar says.
    @ViewBuilder
    private func facts(_ detail: CalendarPanelDetail) -> some View {
        let listsGuests = !(detail.event?.guests.isEmpty ?? true) && (detail.kind == .coming || detail.kind == .past)
        let showsPeople = detail.people != nil && !listsGuests
        let chosen = chosenFolder(for: detail)
        let folderName = chosen.flatMap { id in appState.folders.first { $0.id == id }?.name } ?? detail.folderName
        // An event that cannot be edited here still takes a folder, since that writes to no calendar.
        let picksFolder = detail.event != nil && detail.meetingID == nil && !detail.canEdit && detail.kind == .coming
        if picksFolder, let event = detail.event {
            rule
            folderPicker(event, chosen: chosen)
        }
        // The picker already names the folder, so the group and its rule stand only while a line is left.
        let showsFolder = folderName != nil && !picksFolder
        if showsPeople || showsFolder {
            rule
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing10) {
                if showsPeople, let people = detail.people {
                    line(.users, people,
                         note: detail.accepted > 0 ? CalendarScreenPanelCopy.accepted(detail.accepted) : nil)
                }
                if showsFolder, let folder = folderName { line(.folderSimple, folder) }
            }
        }
        if let event = detail.event {
            rule
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing10) {
                if let url = event.meetingURL { line(.videoCamera, CalendarScreenPanelModel.callName(url)) }
                if let location = event.location, !location.isEmpty, location != event.meetingURL?.absoluteString {
                    line(.pushPinSimple, location)
                }
                if let repeats = CalendarScreenPanelModel.repeatWords(event, calendar: context.calendar) {
                    line(.arrowsClockwise, repeats)
                }
                if let name = event.calendarName {
                    let account = appState.calendarAccounts.first { $0.id == event.accountID }?.email
                    line(.calendarBlank, account.map { CalendarCopy.EventEditor.calendarChoice(name, $0) } ?? name,
                         hex: event.calendarColorHex)
                }
                if let reminder = CalendarScreenPanelModel.reminderWords(event.reminders) { line(.bell, reminder) }
                if let notes = event.notes, !notes.isEmpty { line(.textAlignLeft, notes, lines: 4) }
            }
        }
    }

    // MARK: Folder

    private func chosenFolder(for detail: CalendarPanelDetail) -> Int64? {
        guard let event = detail.event, chosenFolder?.key == CalendarAnswers.key(event) else { return nil }
        return chosenFolder?.id
    }

    private func folderPicker(_ event: UnifiedCalendarEvent, chosen: Int64?) -> some View {
        let folders = CalendarScreenFormModel.folderChoices(appState.folders)
        let selected = chosen.flatMap { id in folders.firstIndex { $0.id == id } }
        return TranscriberPopUpButton(
            itemID: "calendar-screen.folder", label: CalendarScreenFormCopy.folderLabel,
            choices: ([CalendarScreenFormCopy.noFolder] + folders.map(\.path)).enumerated().map {
                TranscriberAction(id: "folder-\($0.offset)", title: $0.element, symbol: "")
            },
            selectedIndex: selected.map { $0 + 1 } ?? 0,
            closedTitle: selected.map { CalendarScreenFormCopy.folder(folders[$0].path) }, isFormField: true
        ) { index in
            let id = index == 0 ? nil : folders[index - 1].id
            CalendarEventFolder.choose(
                id, for: event.resolvedCalendarOccurrence, wholeSeries: true, store: controller.dictationStore)
            chosenFolder = (CalendarAnswers.key(event), id)
        }
    }

    private func folderKey(_ detail: CalendarPanelDetail?) -> String {
        "\(detail?.event.map(CalendarAnswers.key) ?? "")-\(model.reloadToken)"
    }

    private func loadFolder(_ detail: CalendarPanelDetail?) {
        chosenFolder = detail?.event.map { event in
            (CalendarAnswers.key(event), CalendarEventFolder.folderID(
                for: event.resolvedCalendarOccurrence, store: controller.dictationStore))
        }
    }

    // MARK: Foot

    private func foot(_ detail: CalendarPanelDetail) -> AnyView? {
        guard let event = detail.event else { return nil }
        let changes = detail.canEdit || detail.canCopy
        let link = event.htmlLink
        guard changes || link != nil || detail.addsToMeetings else { return nil }
        let outlook = event.source == .microsoftCalendar
        let openWords = outlook ? CalendarCopy.EventEditor.openInOutlook : CalendarCopy.EventEditor.openInGoogleCalendar
        let slot = CalendarEditSlot(start: event.startDate, end: event.endDate, isAllDay: event.isAllDay)
        let glyphInset = (rem(TranscriberControlSize.regular.height) - TranscriberTheme.glyphSmall) / 2
        let label = Text(detail.footLabel)
            .font(TranscriberTheme.caption())
            .foregroundStyle(TranscriberTheme.textTertiary)
        let add = Group {
            if detail.addsToMeetings {
                Button {
                    controller.createMeetingFromCalendarEvent(event, folderID: nil)
                    model.reload()
                } label: {
                    TranscriberButtonLabel(CalendarCopy.DetailPane.addToMeetings, leading: .plus)
                }
                .buttonStyle(.transcriber(.quiet, size: .regular, hangs: .trailing))
            }
        }
        let icons = Group {
            if changes {
                HStack(spacing: TranscriberTheme.spacing4) {
                    if detail.canEdit {
                        footIcon(.pencilSimple, CalendarScreenPanelCopy.editEvent) {
                            context.gate.submit(CalendarEditProposal(
                                kind: .edit, event: event, old: slot, draft: CalendarEventDraft(event)))
                        }
                    }
                    if detail.canCopy {
                        footIcon(.copy, CalendarScreenPanelCopy.duplicate) {
                            context.gate.submit(CalendarEditProposal(
                                kind: .create, event: event, old: slot, new: slot, isCopy: true,
                                draft: CalendarEventDraft(event)))
                        }
                    }
                    if detail.canEdit {
                        footIcon(.trash, CalendarScreenPanelCopy.removeWord(for: event)) {
                            context.gate.submit(CalendarEditProposal(kind: .delete, event: event, old: slot))
                        }
                    }
                    if let link {
                        footIcon(.arrowSquareOut, openWords) { NSWorkspace.shared.open(link) }
                    }
                }
                // A button without fill ends its line with its glyph, not with its frame.
                .padding(.trailing, -glyphInset)
            } else if let link {
                Button { NSWorkspace.shared.open(link) } label: {
                    TranscriberButtonLabel(openWords, leading: .arrowSquareOut)
                }
                .buttonStyle(.transcriber(.quiet, size: .regular, hangs: .trailing))
            }
        }
        // One line while it fits; the label gives way before the row wraps, and where even
        // that does not fit the add word takes a line of its own above the icons.
        return AnyView(ViewThatFits(in: .horizontal) {
            HStack(spacing: TranscriberTheme.spacing4) {
                label
                Spacer(minLength: TranscriberTheme.spacing8)
                add
                icons
            }
            HStack(spacing: TranscriberTheme.spacing4) {
                add
                Spacer(minLength: TranscriberTheme.spacing8)
                icons
            }
            VStack(alignment: .trailing, spacing: TranscriberTheme.spacing4) {
                HStack(spacing: TranscriberTheme.spacing4) {
                    label
                    Spacer(minLength: TranscriberTheme.spacing8)
                    add
                }
                HStack(spacing: TranscriberTheme.spacing4) {
                    Spacer(minLength: 0)
                    icons
                }
            }
        })
    }

    private func footIcon(_ icon: TranscriberPhosphorName, _ words: String, run: @escaping () -> Void) -> some View {
        Button(action: run) {
            TranscriberIcon(icon, size: TranscriberTheme.glyphSmall)
                .frame(width: rem(TranscriberControlSize.regular.height),
                       height: rem(TranscriberControlSize.regular.height))
                .contentShape(Rectangle())
        }
        .transcriberIconButton(help: words, size: .regular, tone: .quiet)
        .accessibilityLabel(words)
    }

    // MARK: - 3. IDLE

    private func idle(source: CalendarPanelSource, next: UnifiedCalendarEvent?) -> some View {
        let running = appState.recordingMeetingID.flatMap { id -> CalendarPanelLive? in
            guard let row = appState.folderBrowserMeetings.first(where: { $0.id == id }),
                  let start = MeetingBrowserLogic.parseDate(row.startTime) else { return nil }
            return CalendarPanelLive(meetingID: id, title: row.title, start: start)
        }
        let idle = CalendarScreenPanelModel.idle(anchor: context.span.anchor, running: running, next: next, in: source)
        // In a narrow window the idle panel covers the page, and only a press on its button shows it.
        let pressed = model.panelRequest == true
        return ScrollView {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
                if pressed {
                    HStack {
                        Spacer(minLength: 0)
                        TranscriberCloseButton(action: { model.hidePanel() })
                    }
                }
                if let live = idle.live {
                    recordingCard(live)
                    rule
                }
                if lacksAccounts {
                    connectCard
                }
                if let next = idle.next {
                    nextSection(next)
                } else {
                    Text(CalendarScreenPanelCopy.nothingComing)
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textRow)
                }
                if !idle.taskGroups.isEmpty {
                    rule
                    openTasks(idle)
                }
                if let week = idle.week {
                    rule
                    TranscriberDetailSection(title: week.title) {
                        Text(week.facts)
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textTertiary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(TranscriberTheme.spacing20)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    /// Nothing is connected, so there is nothing to read or add but the Mac's own calendars.
    private var lacksAccounts: Bool {
        !appState.calendarAccounts.contains { $0.isEnabled && $0.provider != .apple }
    }

    private var connectCard: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            Text(CalendarScreenPanelCopy.noAccounts)
                .font(TranscriberTheme.calloutMedium())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .accessibilityAddTraits(.isHeader)
            connectOffer
        }
    }

    /// The way to connect an account: the sentence and the buttons that lead there.
    private var connectOffer: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            paragraph(CalendarScreenPanelCopy.connectSentence)
            buttonRow {
                Button { Task { await controller.connectGoogleCalendarAccount() } } label: {
                    TranscriberButtonLabel(CalendarScreenPanelCopy.connectGoogle)
                }
                .buttonStyle(.transcriber(.secondary, size: .regular))
                if appState.microsoftCalendarConfigured {
                    Button { Task { await controller.connectMicrosoftCalendarAccount() } } label: {
                        TranscriberButtonLabel(CalendarScreenPanelCopy.connectMicrosoft)
                    }
                    .buttonStyle(.transcriber(.secondary, size: .regular))
                }
            }
        }
    }

    private func recordingCard(_ live: CalendarPanelLive) -> some View {
        TranscriberCard(style: .raised, inset: TranscriberTheme.spacing12, border: TranscriberTheme.recording) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                HStack(spacing: TranscriberTheme.spacing8) {
                    Circle()
                        .fill(TranscriberTheme.recording)
                        .frame(width: TranscriberTheme.spacing8, height: TranscriberTheme.spacing8)
                    Text(CalendarScreenPanelCopy.recording)
                        .font(TranscriberTheme.calloutMedium())
                        .foregroundStyle(TranscriberTheme.destructiveText)
                    Spacer(minLength: TranscriberTheme.spacing8)
                    clock(since: live.start)
                }
                Text(live.title)
                    .font(TranscriberTheme.calloutMedium())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(live.title, lines: 2)
                    .transcriberHelp(live.title)
                buttonRow {
                    Button {
                        if !controller.openActiveMeetingNotes() { controller.showMeetingDocument(id: live.meetingID) }
                    } label: { TranscriberButtonLabel(CalendarScreenPanelCopy.liveMeeting, leading: .users) }
                    .buttonStyle(.transcriber(.secondary, size: .regular))
                    Button { controller.requestStopMeetingRecording() } label: {
                        TranscriberButtonLabel(CalendarCopy.DetailPane.stop, leading: .stop)
                    }
                    .buttonStyle(.transcriber(.destructive, size: .regular))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// The running length of the recording. A picture pins the moment, the app counts on.
    private func clock(since start: Date) -> some View {
        TimelineView(.periodic(from: start, by: 1)) { timeline in
            let seconds = max(0, Int((renderInput == nil ? timeline.date : context.now).timeIntervalSince(start)))
            Text(String(format: "%02d:%02d", seconds / 60, seconds % 60))
                .font(TranscriberTheme.metadataMonospaced())
                .foregroundStyle(TranscriberTheme.textTertiary)
        }
    }

    private func nextSection(_ next: CalendarPanelNext) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            TranscriberDetailSection(title: next.heading, facts: next.time) {
                Button { model.choose(.block(next.id)) } label: {
                    Text(next.event.title)
                        .font(TranscriberTheme.calloutMedium())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, rem(TranscriberControlSize.regular.sidePadding))
                }
                .buttonStyle(.transcriber(.quiet, size: .regular, hangs: .horizontal))
                if let people = next.people { line(.users, people) }
            }
            if let summary = next.summary {
                TranscriberDetailSection(title: CalendarCopy.DetailPane.lastTime) { paragraph(summary) }
            }
            joinControls(next.event, joins: next.joins, canAdd: next.joins.isEmpty)
                .padding(.top, TranscriberTheme.spacing4)
        }
    }

    private func openTasks(_ idle: CalendarPanelIdle) -> some View {
        TranscriberDetailSection(title: CalendarScreenPanelCopy.openTasks, count: idle.openTaskCount) {
            ForEach(idle.taskGroups) { group in
                Text(group.title)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .transcriberCut(group.title)
                    .transcriberHelp(group.title)
                    .padding(.top, TranscriberTheme.spacing4)
                taskRows(group.tasks)
            }
        }
    }

    // MARK: - 4. DAY LIST AND NEW EVENT

    private func dayPane(_ day: CalendarPanelDay, width: CGFloat) -> some View {
        let open = TranscriberDetailPaneAction(title: CalendarScreenPanelCopy.openDay, symbol: .calendarBlank) {
            model.trigger(.chooseOther, destination: .openDay(day.day))
        }
        return pane(title: day.title, width: width, actions: [open]) {
            if !day.facts.isEmpty { factsLine(day.facts, hex: nil).padding(.top, TranscriberTheme.spacing4) }
        } content: {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                if day.rows.isEmpty {
                    paragraph(CalendarCopy.Shared.nothingOnThisDay)
                }
                ForEach(day.rows) { row in
                    Button { model.choose(.block(row.id)) } label: {
                        HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing8) {
                            Text(row.time)
                                .font(TranscriberTheme.caption())
                                .monospacedDigit()
                                .foregroundStyle(TranscriberTheme.textTertiary)
                                .fixedSize()
                            Text(row.title)
                                .font(TranscriberTheme.callout())
                                .foregroundStyle(TranscriberTheme.textPrimary)
                                .transcriberCut(row.title)
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, rem(TranscriberControlSize.regular.sidePadding))
                    }
                    .buttonStyle(.transcriber(.quiet, size: .regular, hangs: .horizontal))
                }
            }
        }
    }

    /// The form of a new or edited event. An account that may only read asks for editing here
    /// first, with the chosen time kept.
    @ViewBuilder
    private func draftPane(_ draft: CalendarScreenDraft, width: CGFloat) -> some View {
        if let asks = consentAsked(draft) {
            let targets = controller.calendarWriteTargets()
            let kept = CalendarScreenPanelModel.keptTime(
                start: draft.event.start, end: draft.event.end, calendar: context.calendar)
            pane(title: CalendarScreenPanelCopy.allowEditingTitle, width: width) {
                factsLine("\(asks.email) · \(CalendarCopy.Integration.viewOnly)", hex: nil)
                    .padding(.top, TranscriberTheme.spacing4)
            } content: {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
                    consentCard(asks)
                    paragraph(CalendarScreenPanelCopy.chosenTimeKept(kept))
                    if !targets.isEmpty { writableChoice(targets: targets) }
                }
            }
        } else if lacksAccounts, CalendarScreenTargets.all(appState: appState, controller: controller).isEmpty {
            // No account and no Mac calendar takes a new event: a form would save nowhere, so
            // the panel says how to connect one and keeps the chosen time.
            let kept = CalendarScreenPanelModel.keptTime(
                start: draft.event.start, end: draft.event.end, calendar: context.calendar)
            pane(title: CalendarScreenPanelCopy.noAccounts, width: width) {
                EmptyView()
            } content: {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
                    connectOffer
                    paragraph(CalendarScreenPanelCopy.chosenTimeKept(kept))
                }
            }
        } else {
            CalendarScreenEventForm(context: context, draft: draft)
        }
    }

    /// The account to ask: the chosen calendar's, or the first one when no calendar at all
    /// takes a new event yet.
    private func consentAsked(_ draft: CalendarScreenDraft) -> CalendarAccount? {
        guard draft.original == nil else { return nil }
        let consent = appState.calendarAccountWriteConsent
        if let chosen = draft.target?.account {
            return chosen.provider == .apple || consent[chosen.id] == true ? nil : chosen
        }
        let accounts = appState.calendarAccounts.filter { $0.isEnabled && $0.provider != .apple }
        let sources = CalendarScreenTargets.sources(appState: appState, controller: controller, store: .standard)
        let mac = Set(CalendarScreenColumnModel.writableMac(sources).map(\.id))
        if let id = CalendarScreenColumnModel.defaultCalendarID(sources), mac.contains(id) { return nil }
        return accounts.contains { consent[$0.id] == true } ? nil : accounts.first
    }

    private func consentCard(_ account: CalendarAccount) -> some View {
        TranscriberCard(style: .raised, inset: TranscriberTheme.spacing12, fill: TranscriberTheme.surfacePrimary) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                Text(CalendarCopy.Integration.allowEditingFor(account.email))
                    .font(TranscriberTheme.calloutMedium())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(CalendarCopy.Integration.permissionPrompt(account.provider.name))
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textRow)
                    .fixedSize(horizontal: false, vertical: true)
                buttonRow(trailing: true) {
                    Button { model.dismissChoice() } label: { TranscriberButtonLabel(CalendarCopy.Shared.cancel) }
                        .buttonStyle(.transcriber(.secondary, size: .regular))
                    Button { controller.requestCalendarWriteConsent(account, true) } label: {
                        TranscriberButtonLabel(CalendarCopy.Integration.continueTo(account.provider.name))
                    }
                    .buttonStyle(.transcriber(.primary, size: .regular))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func writableChoice(targets: [CalendarEventWriteTarget]) -> some View {
        TranscriberDetailSection(title: CalendarScreenPanelCopy.alsoPossible) {
            paragraph(CalendarScreenPanelCopy.pickWritable)
            TranscriberPopUpButton(
                itemID: "calendar-screen.writable",
                label: CalendarScreenPanelCopy.calendar,
                choices: targets.enumerated().map { index, target in
                    TranscriberAction(id: "writable-\(index)", title: CalendarCopy.EventEditor.calendarChoice(
                        target.calendar.displayName, target.account.email), symbol: "")
                },
                selectedIndex: nil, closedTitle: CalendarScreenPanelCopy.calendar, isFormField: true
            ) { index in
                // The same draft with another calendar: an update, not a drop.
                let target = targets[index]
                model.editDraft { $0.target = target; $0.choosesTarget = true }
            }
        }
    }

    // MARK: - 5. PARTS

    private func pane<Top: View, Content: View>(
        title: String, width: CGFloat, actions: [TranscriberDetailPaneAction] = [], foot: AnyView? = nil,
        @ViewBuilder top: @escaping () -> Top, @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        TranscriberDetailPane(
            title: title, titleFont: TranscriberTheme.title2Semibold(), titleSize: 20, storedWidth: width,
            actions: actions, onClose: { model.dismissChoice() }, ownFoot: foot, fillsHost: true,
            footRule: true, leading: { EmptyView() }, top: top, content: content, empty: { EmptyView() })
    }

    private var rule: some View {
        TranscriberDivider()
    }

    private func factsLine(_ words: String, hex: String?) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing8) {
            if let hex { swatch(hex) }
            Text(words)
                .font(TranscriberTheme.caption())
                .monospacedDigit()
                .foregroundStyle(TranscriberTheme.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func swatch(_ hex: String) -> some View {
        RoundedRectangle(cornerRadius: TranscriberTheme.cornerTiny)
            .fill(CalendarScreenHue.nearest(hexString: hex).color)
            .frame(width: TranscriberTheme.spacing10, height: TranscriberTheme.spacing10)
            .accessibilityHidden(true)
    }

    private func line(_ icon: TranscriberPhosphorName, _ text: String, note: String? = nil, hex: String? = nil,
                      lines: Int = 1) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing8) {
            TranscriberIcon(icon, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textTertiary)
                .accessibilityHidden(true)
            if let hex { swatch(hex) }
            Text(text)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textRow)
                .transcriberCut(text, lines: lines)
                .transcriberHelp(text)
            if let note { quiet(note).fixedSize() }
            Spacer(minLength: 0)
        }
    }

    private func quiet(_ words: String) -> some View {
        Text(words)
            .font(TranscriberTheme.caption())
            .foregroundStyle(TranscriberTheme.textTertiary)
    }

    private func paragraph(_ words: String) -> some View {
        Text(words)
            .font(TranscriberTheme.callout())
            .foregroundStyle(TranscriberTheme.textPrimary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func taskRows(_ tasks: [CalendarTaskLine]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(tasks) { task in
                TranscriberActionItemRow(text: task.title, isDone: task.isDone, onToggle: { tick(task) },
                                         keepsEmptyColumns: false)
            }
            if let tickFailure {
                TranscriberNotice(style: .failure, message: tickFailure,
                                  actionTitle: MeetingCopy.Shared.tryAgain,
                                  action: { if let failedTick { tick(failedTick) } })
                    .id(tickTry)
            }
        }
    }

    // MARK: - 6. WORK

    private func tick(_ task: CalendarTaskLine) {
        Task { @MainActor in
            // A failure stays until another try or another tick answers it.
            tickFailure = await controller.toggleCalendarTask(task)
            failedTick = tickFailure == nil ? nil : task
            tickTry += 1
            model.reload()
        }
    }

    private func play(_ meetingID: Int64, path: String) {
        if player.playingSampleID == meetingID {
            player.stop()
            return
        }
        Task { @MainActor in
            _ = await player.play(sampleID: meetingID, recordingURL: URL(fileURLWithPath: path),
                                  start: 0, end: .greatestFiniteMagnitude,
                                  hold: controller.meetingAudioHold(for: meetingID))
        }
    }

    private func loadNextSeries(_ source: CalendarPanelSource, next: UnifiedCalendarEvent?) async {
        guard renderInput == nil, let event = next else { return }
        let databaseURL = controller.dictationStore.resolvedDatabaseURL
        let series = event.resolvedCalendarOccurrence.seriesID
        let found = await Task.detached(priority: .utility) {
            (try? DictationStore(databaseURL: databaseURL).meetingsByCalendarEventIDs(
                [event.id], seriesIDs: series.map { [$0] } ?? [], excludingPending: true)) ?? []
        }.value
        guard !Task.isCancelled else { return }
        nextSeries = found
    }
}
