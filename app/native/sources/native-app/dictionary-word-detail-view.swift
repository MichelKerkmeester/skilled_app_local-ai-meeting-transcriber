// ───────────────────────────────────────────────────────────────
// MODULE: Dictionary Word Detail View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pane beside the Dictionary table: one written word with its category and counts, every
// spelling it is heard as, the sentences of meetings it corrected and the edit of all of it.
// MARK: - 1. IMPORTS
import SwiftUI
import TranscriberCore

// MARK: - 2. PANE
struct DictionaryWordDetailView: View {
    let group: DictionaryGroup
    let facts: String
    let sentences: [DictionarySentence]
    /// The open edit, or nil while the pane reads.
    @Binding var draft: DictionaryGroupDraft?
    /// The heard form whose strength, tags and date stand under the chips.
    @Binding var shownForm: UUID?
    let focus: FocusState<DictionaryCell?>.Binding
    let allTags: [String]
    /// The width on screen when the pane covers the list, nil while it stands beside it.
    var coveringWidth: CGFloat? = nil
    let onEdit: () -> Void
    let onSave: () -> Void
    let onCancel: () -> Void
    let onAddForm: () -> Void
    let onOpenSentence: (DictionarySentence) -> Void
    var onClose: (() -> Void)? = nil

    /// The field of the written word in the edit, which belongs to no heard form.
    static let writtenCell = DictionaryCell(row: UUID(uuidString: "FFFFFFFF-FFFF-FFFF-FFFF-FFFFFFFFFFFE")!,
                                            column: .replacement)

    var body: some View {
        TranscriberDetailPane(
            title: group.word,
            facts: facts,
            badge: group.category?.title,
            storedWidth: coveringWidth,
            actions: actions,
            onClose: onClose,
            titleFont: TranscriberTheme.title2Semibold(),
            titleSize: 20,
            content: { if draft == nil { reading } else { editing } },
            empty: { EmptyView() })
        .accessibilityIdentifier("dictionary.pane")
    }

    private var actions: [TranscriberDetailPaneAction] {
        if draft == nil {
            return [TranscriberDetailPaneAction(title: DictionaryPageCopy.edit, symbol: .pencilSimple, run: onEdit)]
        }
        // While the pane edits, the page bar already holds the one Cancel and Save pair every
        // editing page shows in that spot, so the foot keeps its Edit action at rest only.
        return []
    }

    // MARK: - 2a. READING

    @ViewBuilder
    private var reading: some View {
        TranscriberDetailSection(title: DictionaryPageCopy.WordDetail.heardAs) {
            TranscriberWordFlowLayout(spacing: TranscriberTheme.spacing4) {
                ForEach(group.heard) { entry in
                    TranscriberChoiceChip(title: entry.word, isChosen: shownForm == entry.id,
                                          spokenTitle: DictionaryPageCopy.WordDetail.spokenForm(entry.word, Self.formFacts(entry))) {
                        shownForm = shownForm == entry.id ? nil : entry.id
                    }
                }
                TranscriberChoiceChip(title: "", symbol: .plus, spokenTitle: DictionaryPageCopy.addForm,
                                      action: onAddForm)
            }
            // A plain word has no chip to open, so its one entry says its facts at rest.
            if let entry = group.heard.first(where: { $0.id == shownForm })
                ?? (group.heard.isEmpty ? group.entries.first : nil) {
                Text(Self.formFacts(entry))
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        TranscriberDetailSection(title: DictionaryPageCopy.WordDetail.inYourMeetings) {
            if sentences.isEmpty {
                Text(DictionaryPageCopy.WordDetail.noSentences)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
                    ForEach(sentences) { sentence($0) }
                }
            }
        }
    }

    /// The strength, tags and date of one stored form, said here because the table lists words
    /// and not single forms.
    static func formFacts(_ entry: CustomWord) -> String {
        var parts = [DictionaryPageCopy.WordDetail.factsMatch(
            DictionaryListLogic.matchTerm,
            DictionaryListLogic.percentLabel(entry.matchingThreshold),
            DictionaryListLogic.bandChip(for: entry.matchingThreshold))]
        if !entry.tags.isEmpty {
            parts.append(DictionaryPageCopy.WordDetail.tags(entry.tags.joined(separator: ", ")))
        }
        if let added = entry.addedAt { parts.append(DictionaryPageCopy.WordDetail.added(DictionaryPageCopy.day(added))) }
        return parts.joined(separator: " · ")
    }

    private func sentence(_ sentence: DictionarySentence) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing3) {
            HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing8) {
                Button { onOpenSentence(sentence) } label: {
                    Text(sentence.title)
                        .font(TranscriberTheme.captionSemibold())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.transcriber(.quiet))
                .help(DictionaryPageCopy.WordDetail.open(sentence.title))
                .accessibilityAddTraits(.isLink)
                Spacer(minLength: 0)
                Text(Self.meetingDay(sentence.startTime))
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .monospacedDigit()
                    .fixedSize()
            }
            if let line = sentence.line {
                Text(Self.marked(line))
                    .font(TranscriberTheme.body())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(Self.struck(line))
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(DictionaryPageCopy.WordDetail.heardAsValue(line.heardText))
            }
        }
    }

    static func meetingDay(_ startTime: String) -> String {
        guard let date = MeetingBrowserLogic.parseDate(startTime) else { return "" }
        let day = DictionaryPageCopy.relativeDay(date)
        return day.prefix(1).uppercased() + day.dropFirst()
    }

    static func marked(_ line: DictionarySentence.Line) -> AttributedString {
        // The written word takes the one search highlight of the app, in its primary ink on
        // its tint, so a found word reads the same here as in every search result.
        let full = line.before + line.written + line.after
        let start = full.index(full.startIndex, offsetBy: line.before.count)
        let end = full.index(start, offsetBy: line.written.count)
        return TranscriberSearchHighlightLogic.attributed(full, ranges: [start..<end])
    }

    static func struck(_ line: DictionarySentence.Line) -> AttributedString {
        var heard = AttributedString(line.heard)
        heard.strikethroughStyle = .single
        return AttributedString(line.before) + heard + AttributedString(line.after)
    }

    // MARK: - 2b. EDITING

    private var written: Binding<String> {
        Binding(get: { draft?.written ?? group.word }, set: { draft?.written = $0 })
    }

    @ViewBuilder
    private var editing: some View {
        TranscriberDetailSection(title: DictionaryPageCopy.WordDetail.word) {
            TranscriberInlineTextCell(placeholder: DictionaryPageCopy.WordDetail.word, text: written, focus: focus,
                                      focusValue: Self.writtenCell, isRowHovered: true,
                                      accessibilityLabel: DictionaryPageCopy.WordDetail.word, onSubmit: onSave)
        }
        TranscriberDetailSection(title: DictionaryPageCopy.WordDetail.category) {
            TranscriberWordFlowLayout(spacing: TranscriberTheme.spacing4) {
                TranscriberChoiceChip(title: DictionaryPageCopy.WordDetail.none, isChosen: draft?.category == nil) { draft?.category = nil }
                ForEach(CustomWordCategory.allCases) { category in
                    TranscriberChoiceChip(title: category.title, isChosen: draft?.category == category) {
                        draft?.category = category
                    }
                }
            }
        }
        TranscriberDetailSection(title: DictionaryPageCopy.WordDetail.heardAs) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                ForEach(draft?.forms ?? []) { form in
                    DictionaryFormEditor(
                        form: binding(form),
                        focus: focus,
                        allTags: allTags,
                        canRemove: (draft?.forms.count ?? 0) > 1,
                        onSubmit: onSave,
                        onRemove: { draft?.forms.removeAll { $0.id == form.id } })
                }
                Button(action: onAddForm) {
                    TranscriberButtonLabel(DictionaryPageCopy.addForm, leading: .plus)
                }
                .buttonStyle(.transcriber(.quiet, size: .compact))
            }
        }
    }

    private func binding(_ form: DictionaryGroupDraft.Form) -> Binding<DictionaryGroupDraft.Form> {
        Binding(
            get: { draft?.forms.first { $0.id == form.id } ?? form },
            set: { value in
                guard let index = draft?.forms.firstIndex(where: { $0.id == form.id }) else { return }
                draft?.forms[index] = value
            })
    }
}

// MARK: - 3. FORM EDITOR
/// One heard form in the edit: its spelling, how close a word must sound and its tags.
private struct DictionaryFormEditor: View {
    @Binding var form: DictionaryGroupDraft.Form
    let focus: FocusState<DictionaryCell?>.Binding
    let allTags: [String]
    let canRemove: Bool
    let onSubmit: () -> Void
    let onRemove: () -> Void
    @State private var isMatchPresented = false
    @State private var isAddingTag = false
    @State private var anchor = TranscriberMenuAnchorModel()

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
            HStack(spacing: TranscriberTheme.spacing4) {
                TranscriberInlineTextCell(placeholder: DictionaryPageCopy.WordDetail.heardAs, text: $form.spelling,
                                          focus: focus,
                                          focusValue: DictionaryCell(row: form.id, column: .word),
                                          isRowHovered: true, accessibilityLabel: DictionaryPageCopy.WordDetail.heardAs,
                                          onSubmit: onSubmit)
                Button(action: onRemove) { TranscriberIcon(.x, size: TranscriberTheme.glyphSmall) }
                    .buttonStyle(.transcriberIcon(size: .compact))
                    .disabled(!canRemove)
                    .help(DictionaryPageCopy.WordDetail.remove(form.spelling))
                    .accessibilityLabel(DictionaryPageCopy.WordDetail.remove(form.spelling))
            }
            DictionaryMatchCell(
                showsMeter: true,
                threshold: form.threshold,
                focus: focus,
                focusValue: DictionaryCell(row: form.id, column: .threshold),
                isRowHovered: true,
                isPresented: $isMatchPresented,
                onStep: { form.threshold = DictionaryTable.stepped(form.threshold, by: $0) },
                onSet: { form.threshold = DictionaryMatchDraft.clamp($0) },
                onOpen: { isMatchPresented = true },
                onTab: { _ in false })
            Group {
                if form.tags.isEmpty {
                    // With no tag to stand beside, the add control carries the name of what it
                    // adds instead of standing alone as a bare plus.
                    Button(action: { isAddingTag = true }) {
                        TranscriberButtonLabel(DictionaryPageCopy.List.addTagTitle, leading: .plus)
                    }
                    .buttonStyle(.transcriber(.quiet, size: .compact))
                    .help(DictionaryPageCopy.WordDetail.addATag)
                    .accessibilityLabel(DictionaryPageCopy.List.addTagTitle)
                } else {
                    DictionaryTagsCell(tags: form.tags, showsAdd: true, onOpen: { isAddingTag = true },
                                       onRemove: { tag in form.tags.removeAll { $0 == tag } })
                }
            }
            .transcriberTagPicker(isPresented: $isAddingTag, anchor: anchor, tags: form.tags, allTags: allTags,
                                  onAdd: { form.tags = CustomWord.normalizedTags(form.tags + [$0]) },
                                  onRemove: { tag in form.tags.removeAll { $0 == tag } })
        }
    }
}
