// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Guest Field
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The guests of the event form: from People or by address, each with its optional mark and a way
// off. Suggestions come from the library's People and float over the rows below in the shared panel.
import SwiftUI
import TranscriberCore

struct CalendarScreenGuestField: View {
    let context: CalendarScreenContext
    let draft: CalendarScreenDraft
    /// The guests of the last meeting of this series who have an address.
    let lastTime: [CalendarDraftGuest]
    var externalFocus: FocusState<Bool>.Binding? = nil

    @State private var text: String
    @State private var people: [MeetingParticipantDraft] = []
    @State private var isBad = false
    @State private var selectedID: String? = nil
    @State private var suggestionsClosed = false
    @FocusState private var isFocused: Bool

    init(
        context: CalendarScreenContext, draft: CalendarScreenDraft, lastTime: [CalendarDraftGuest],
        externalFocus: FocusState<Bool>.Binding? = nil
    ) {
        self.context = context
        self.draft = draft
        self.lastTime = lastTime
        self.externalFocus = externalFocus
        _text = State(initialValue: draft.guestText)
    }

    private var focused: Bool { externalFocus?.wrappedValue ?? isFocused }

    private var suggestions: [CalendarDraftGuest] {
        guard focused, !suggestionsClosed, !text.trimmingCharacters(in: .whitespaces).isEmpty else { return [] }
        return CalendarScreenGuestModel.suggestions(people, draft: draft, query: text)
    }

    private var selected: String? {
        let ids = suggestions.map(\.email)
        if let selectedID, ids.contains(selectedID) { return selectedID }
        return ids.first
    }

    @ViewBuilder
    private func applyingFocus<Content: View>(_ content: Content) -> some View {
        if let externalFocus {
            content.focused(externalFocus)
        } else {
            content.focused($isFocused)
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            // Room for the field, which draws over the panel's shadow so the field stays readable.
            Color.clear.frame(height: TranscriberTheme.controlHeight)
            if isBad {
                Text(CalendarScreenFormCopy.badAddress)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.destructiveText)
                    .fixedSize(horizontal: false, vertical: true)
            } else if !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                Text(CalendarScreenFormCopy.guestTyping)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(CalendarScreenGuestModel.shown(draft), id: \.email) { guestRow($0) }
            let missing = lastTime.filter { guest in
                !CalendarScreenGuestModel.list(draft).contains { $0.email.lowercased() == guest.email.lowercased() }
            }
            if !missing.isEmpty {
                Button { change { CalendarScreenGuestModel.add(missing, to: &$0) } } label: {
                    TranscriberButtonLabel(CalendarScreenFormCopy.addLastTime, leading: .users)
                }
                .buttonStyle(.transcriber(.quiet, size: .regular, hangs: .leading))
            }
        }
        .overlay(alignment: .topLeading) {
            // The panel floats over the rows below and under the field, so its shadow never
            // darkens the field's own text.
            if !suggestions.isEmpty {
                GeometryReader { proxy in
                    suggestionPanel(
                        width: min(TranscriberListMetrics.actionPanelWidth, max(0, proxy.size.width)))
                        .offset(y: TranscriberTheme.controlHeight + TranscriberTheme.spacing4)
                }
            }
        }
        .overlay(alignment: .topLeading) {
            applyingFocus(TextField("", text: $text))
                .textFieldStyle(.plain)
                .onSubmit { addTyped(chosenEmail: selectedID) }
                .transcriberField(CalendarScreenFormCopy.guestPlaceholder, value: text, isFocused: focused,
                                  isInvalid: isBad, accessibilityLabel: CalendarScreenFormCopy.guestLabel,
                                  shortPlaceholder: CalendarScreenFormCopy.shortGuestPlaceholder)
        }
        .onChange(of: text) { _, _ in
            isBad = false
            suggestionsClosed = false
            selectedID = nil
            // A row from an earlier query never shows while the new search runs.
            people = []
            syncGuestText()
        }
        .task(id: text) { await search(text) }
        .transcriberKeyMonitor(isActive: focused) { command, _ in
            switch command {
            case .moveUp where !suggestions.isEmpty: moveSelection(-1)
            case .moveDown where !suggestions.isEmpty: moveSelection(1)
            case .activate:
                // Return here only adds a guest, whether the floating list stands or not.
                addTyped(chosenEmail: selectedID)
            case .escape where !suggestions.isEmpty:
                // The first Escape closes only the suggestions. The form never saves or sends.
                suggestionsClosed = true
                selectedID = nil
            default: return false
            }
            return true
        }
    }

    /// The shared list panel in an overlay: arrows, Return and hover share one selection, and
    /// the rows below do not move down when the suggestions open.
    private func suggestionPanel(width: CGFloat) -> some View {
        let actions = suggestions.map { guest in
            var action = TranscriberAction(
                id: guest.email, title: guest.name ?? guest.email, symbol: "") { add(guest) }
            action.subtitle = guest.email
            action.avatarName = guest.name ?? guest.email
            return action
        }
        return TranscriberActionPanel(
            sections: [TranscriberActionSection(id: "guest-suggestions", actions: actions)],
            selectedID: selected,
            query: .constant(""),
            width: width,
            queryLabel: CalendarScreenFormCopy.guestLabel,
            showsFilterField: false,
            focusesFilterField: false,
            maximumHeight: 280,
            onHover: { selectedID = $0 },
            onRun: { $0.perform() })
            .transcriberElevation(.floating)
            .accessibilityLabel(CalendarScreenFormCopy.guestLabel)
    }

    private func moveSelection(_ offset: Int) {
        selectedID = TranscriberListSelection.moved(
            selected, in: suggestions.map(\.email), by: offset)
    }

    private func guestRow(_ guest: CalendarDraftGuest) -> some View {
        let name = guest.name ?? guest.email
        return HStack(spacing: TranscriberTheme.spacing8) {
            TranscriberAvatar(name: name)
            Text(name)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .transcriberCut(name, truncation: .middle)
                .transcriberHelp(guest.email)
            Spacer(minLength: 0)
            optionalButton(guest, name: name)
            Button { change { CalendarScreenGuestModel.remove(guest.email, from: &$0) } } label: {
                TranscriberIcon(.x, size: TranscriberTheme.glyphSmall)
            }
            .transcriberIconButton(help: CalendarScreenFormCopy.remove(name), size: .compact)
            .accessibilityLabel(CalendarScreenFormCopy.remove(name))
        }
    }

    /// Only an optional guest carries a word. A required one has a quiet mark that makes it so.
    @ViewBuilder
    private func optionalButton(_ guest: CalendarDraftGuest, name: String) -> some View {
        let words = guest.isOptional
            ? CalendarScreenFormCopy.makeRequired(name) : CalendarScreenFormCopy.makeOptional(name)
        let toggle = { change { CalendarScreenGuestModel.toggleOptional(guest.email, in: &$0) } }
        Group {
            if guest.isOptional {
                Button(action: toggle) { TranscriberButtonLabel(CalendarScreenFormCopy.optional) }
                    .buttonStyle(.transcriber(.quiet, size: .compact))
                    .fixedSize()
                    .transcriberHelp(words)
            } else {
                Button(action: toggle) { TranscriberIcon(.userCircleDashed, size: TranscriberTheme.glyphSmall) }
                    .transcriberIconButton(help: words, size: .compact)
            }
        }
        .accessibilityLabel(words)
    }

    private func change(_ edit: (inout CalendarScreenDraft) -> Void) {
        context.model.editDraft(edit)
    }

    /// Keeps an unadded address in the draft, so every trigger sees it and sending stays blocked.
    private func syncGuestText() {
        let typed = text
        context.model.editDraft { $0.guestText = typed }
    }

    private func setFocused(_ value: Bool) {
        if let externalFocus {
            externalFocus.wrappedValue = value
        } else {
            isFocused = value
        }
    }

    /// One press adds a person and leaves the caret in the field for the next.
    private func add(_ guest: CalendarDraftGuest) {
        text = ""
        selectedID = nil
        suggestionsClosed = false
        change {
            CalendarScreenGuestModel.add([guest], to: &$0)
            $0.guestText = ""
        }
        setFocused(true)
    }

    /// Return in this field only adds. A row chosen with an arrow key or the pointer wins;
    /// otherwise a full typed address wins over a suggestion never chosen. The form's save rule
    /// never sees this key as a save trigger.
    private func addTyped(chosenEmail: String?) {
        let typed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !typed.isEmpty else { return }
        if let guest = CalendarScreenGuestModel.onReturn(
            typed: typed, suggestions: suggestions, chosenEmail: chosenEmail)
        {
            add(guest)
        } else {
            isBad = true
            setFocused(true)
        }
    }

    private func search(_ query: String) async {
        let query = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else {
            people = []
            return
        }
        let databaseURL = context.controller.dictationStore.resolvedDatabaseURL
        let found = await Task.detached(priority: .userInitiated) {
            (try? DictationStore(databaseURL: databaseURL).searchMeetingPeople(query: query, limit: 20)) ?? []
        }.value
        guard !Task.isCancelled else { return }
        people = found
    }
}
