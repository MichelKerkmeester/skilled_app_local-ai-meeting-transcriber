// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Guest Field
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The guests of the event form: from People or by address, each with its optional mark and a way
// off. Suggestions come from the library's People and from nowhere else.
import SwiftUI
import TranscriberCore

struct CalendarScreenGuestField: View {
    let context: CalendarScreenContext
    let draft: CalendarScreenDraft
    /// The guests of the last meeting of this series who have an address.
    let lastTime: [CalendarDraftGuest]

    @State private var text = ""
    @State private var people: [MeetingParticipantDraft] = []
    @State private var isBad = false
    @FocusState private var isFocused: Bool

    private var suggestions: [CalendarDraftGuest] {
        guard isFocused, !text.trimmingCharacters(in: .whitespaces).isEmpty else { return [] }
        return CalendarScreenGuestModel.suggestions(people, draft: draft)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            TextField("", text: $text)
                .textFieldStyle(.plain)
                .focused($isFocused)
                .onSubmit(addTyped)
                .transcriberField(CalendarScreenFormCopy.guestPlaceholder, value: text, isFocused: isFocused,
                                  isInvalid: isBad, accessibilityLabel: CalendarScreenFormCopy.guestLabel,
                                  shortPlaceholder: CalendarScreenFormCopy.shortGuestPlaceholder)
            if isBad {
                Text(CalendarScreenFormCopy.badAddress)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.destructiveText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !suggestions.isEmpty { suggestionList }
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
        .onChange(of: text) { _, _ in isBad = false }
        .task(id: text) { await search(text) }
    }

    private var suggestionList: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(suggestions, id: \.email) { guest in
                Button { add(guest) } label: {
                    HStack(spacing: TranscriberTheme.spacing8) {
                        TranscriberAvatar(name: guest.name ?? guest.email)
                        VStack(alignment: .leading, spacing: 0) {
                            Text(guest.name ?? guest.email)
                                .font(TranscriberTheme.callout())
                                .foregroundStyle(TranscriberTheme.textPrimary)
                                .transcriberCut(guest.name ?? guest.email)
                            Text(guest.email)
                                .font(TranscriberTheme.caption())
                                .foregroundStyle(TranscriberTheme.textTertiary)
                                .transcriberCut(guest.email, truncation: .middle)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(TranscriberTheme.spacing6)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.transcriber(.quiet, compresses: false))
            }
        }
        .background(TranscriberTheme.surfacePrimary,
                    in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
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
            .buttonStyle(.transcriberIcon(size: .compact, tone: .quiet))
            .transcriberHelp(CalendarScreenFormCopy.remove(name))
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
            } else {
                Button(action: toggle) { TranscriberIcon(.userCircleDashed, size: TranscriberTheme.glyphSmall) }
                    .buttonStyle(.transcriberIcon(size: .compact, tone: .quiet))
            }
        }
        .transcriberHelp(words)
        .accessibilityLabel(words)
    }

    private func change(_ edit: (inout CalendarScreenDraft) -> Void) {
        var next = draft
        edit(&next)
        context.model.updateDraft(next)
    }

    /// One press adds a person and leaves the caret in the field for the next.
    private func add(_ guest: CalendarDraftGuest) {
        change { CalendarScreenGuestModel.add([guest], to: &$0) }
        text = ""
        isFocused = true
    }

    private func addTyped() {
        let typed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !typed.isEmpty else { return }
        if CalendarScreenGuestModel.isAddress(typed) {
            add(CalendarDraftGuest(email: typed))
        } else if let first = suggestions.first {
            add(first)
        } else {
            isBad = true
            isFocused = true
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
