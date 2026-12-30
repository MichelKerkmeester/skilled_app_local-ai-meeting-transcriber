// ───────────────────────────────────────────────────────────────
// MODULE: Dictionary Word Detail View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pane beside the Dictionary table: one written word with its category and counts, every
// spelling it is heard as, the sentences of meetings it corrected and the edit of all of it.
// MARK: - 1. IMPORTS
import SwiftUI
import TranscriberCore

/// The sizes of one property row in the word pane, asked for by name where the row asks.
private enum DictionaryWordRowMetrics {
    static var labelWidth: CGFloat { rem(84) }
    static var rowHeight: CGFloat { rem(38) }
}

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
    /// Opens the edit with the keyboard in one field, for a press on its row. Nil keeps the
    /// plain edit, which puts the keyboard in the word.
    var onEditField: ((DictionaryCell) -> Void)? = nil
    /// Adds and takes off a tag of one heard form while the pane reads.
    var onAddTag: (UUID, String) -> Void = { _, _ in }
    var onRemoveTag: (UUID, String) -> Void = { _, _ in }
    /// The choice row a press asked for, which opens its list once the edit stands.
    @State private var arrival: DictionaryPaneChoice?
    /// The property row a picture holds hovered.
    var pictureHoveredCell: DictionaryCell? = nil

    /// The field of the written word in the edit, which belongs to no heard form.
    static let writtenCell = DictionaryCell(row: UUID(uuidString: "FFFFFFFF-FFFF-FFFF-FFFF-FFFFFFFFFFFE")!,
                                            column: .replacement)

    var body: some View {
        TranscriberDetailPane(
            title: draft?.written ?? group.word,
            facts: facts,
            badge: nil,
            storedWidth: coveringWidth,
            onClose: onClose,
            headAccessory: headAccessory,
            titleFont: TranscriberTheme.title2Semibold(),
            titleSize: 20,
            titleField: draft == nil ? nil : AnyView(wordField),
            content: { if draft == nil { reading } else { editing } },
            empty: { EmptyView() })
        .accessibilityIdentifier("dictionary.pane")
    }

    /// The main action at the head, beside the cross: Edit at rest, and Cancel and Save while
    /// the pane edits.
    private var headAccessory: AnyView? {
        if draft == nil {
            return AnyView(
                Button(action: onEdit) {
                    TranscriberButtonLabel(DictionaryPageCopy.edit, leading: .pencilSimple)
                }
                .buttonStyle(.transcriber(.secondary, size: .regular))
                .fixedSize(horizontal: true, vertical: false)
                .transcriberHelp(DictionaryPageCopy.edit)
                .accessibilityLabel(DictionaryPageCopy.edit))
        }
        return AnyView(HStack(spacing: TranscriberTheme.spacing8) {
            Button(action: onCancel) {
                TranscriberButtonLabel(DictionaryPageCopy.cancel)
            }
            .buttonStyle(.transcriber(.secondary, size: .regular))
            .fixedSize(horizontal: true, vertical: false)
            .transcriberHelp(DictionaryPageCopy.cancel)
            Button(action: onSave) {
                TranscriberButtonLabel(DictionaryPageCopy.save)
            }
            .buttonStyle(.transcriber(.secondary, size: .regular))
            .fixedSize(horizontal: true, vertical: false)
            .transcriberHelp(DictionaryPageCopy.save)
        })
    }

    /// The written word as a field in the title place while the pane edits.
    private var wordField: some View {
        TextField("", text: written)
            .textFieldStyle(.plain)
            .frame(maxWidth: .infinity, alignment: .leading)
            .font(TranscriberTheme.title2Semibold())
            .focused(focus, equals: Self.writtenCell)
            .transcriberField(DictionaryPageCopy.WordDetail.word, value: draft?.written ?? group.word,
                              isFocused: focus.wrappedValue == Self.writtenCell, isInvalid: false,
                              font: TranscriberTheme.title2Semibold(),
                              accessibilityLabel: DictionaryPageCopy.WordDetail.word, chrome: .boxed,
                              minHeight: 38)
            .onSubmit(onSave)
    }

    // MARK: - 2a. READING

    /// The heard form the rows stand on: the chosen one, else the first heard form, else the
    /// plain entry of a word with no heard form.
    private var shownEntry: CustomWord? {
        group.heard.first(where: { $0.id == shownForm })
            ?? group.heard.first
            ?? (group.heard.isEmpty ? group.entries.first : nil)
    }

    @ViewBuilder
    private var reading: some View {
        let entry = shownEntry
        groupDivider
        TranscriberDetailSection(title: DictionaryPageCopy.WordDetail.details, quietHeading: true) {
            VStack(alignment: .leading, spacing: 0) {
                propertyRow(label: DictionaryPageCopy.WordDetail.category,
                            value: group.category?.title, cell: Self.writtenCell, opens: .category,
                            empty: DictionaryPageCopy.noCategory)
                if let entry, !entry.tags.isEmpty {
                    DictionaryPaneTags(tags: entry.tags, allTags: allTags,
                                       onAdd: { onAddTag(entry.id, $0) }, onRemove: { onRemoveTag(entry.id, $0) })
                } else {
                    propertyRow(label: DictionaryPageCopy.WordDetail.tags, value: nil,
                                cell: entry.map { DictionaryCell(row: $0.id, column: .tags) }, opens: .tags)
                }
            }
        }
        groupDivider
        TranscriberDetailSection(title: DictionaryPageCopy.WordDetail.matching, quietHeading: true) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                VStack(alignment: .leading, spacing: 0) {
                    propertyRow(label: DictionaryPageCopy.WordDetail.heardAs, value: entry?.word,
                                cell: entry.map { DictionaryCell(row: $0.id, column: .word) },
                                addWhenEmpty: onAddForm)
                    propertyRow(label: DictionaryPageCopy.WordDetail.match,
                                value: entry.map {
                                    DictionaryListLogic.percentLabel($0.matchingThreshold)
                                        + " " + DictionaryListLogic.bandChip(for: $0.matchingThreshold)
                                },
                                cell: entry.map { DictionaryCell(row: $0.id, column: .threshold) },
                                opens: .match)
                }
                // With several heard forms the chips choose which one the rows stand on, and
                // the add chip adds another. One form needs neither.
                if group.heard.count > 1 {
                    TranscriberWordFlowLayout(spacing: TranscriberTheme.spacing4) {
                        ForEach(group.heard) { form in
                            TranscriberChoiceChip(title: form.word, isChosen: shownForm == form.id,
                                                  spokenTitle: DictionaryPageCopy.WordDetail.spokenForm(form.word, Self.formFacts(form)), gap: TranscriberStep.space4) {
                                shownForm = shownForm == form.id ? nil : form.id
                            }
                        }
                        TranscriberChoiceChip(title: "", symbol: .plus, spokenTitle: DictionaryPageCopy.addForm,
                                              gap: TranscriberStep.space4, action: onAddForm)
                            .transcriberOwnStop()
                    }
                    .transcriberChoiceRow(group.heard.map(\.id), chosen: shownForm,
                                          clear: { shownForm = nil }) { shownForm = $0 }
                }
            }
        }
        groupDivider
        sentencesSection
        if let added = entry?.addedAt {
            Text(DictionaryPageCopy.WordDetail.added(DictionaryPageCopy.day(added)))
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textTertiary)
        }
    }

    /// The hairline between the pane's groups, and under its head, as the People panel draws it.
    private var groupDivider: some View {
        TranscriberDivider()
    }

    private var sentencesSection: some View {
        TranscriberDetailSection(title: DictionaryPageCopy.WordDetail.inYourMeetings, quietHeading: true) {
            if sentences.isEmpty {
                Text(DictionaryPageCopy.WordDetail.noSentences)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textRow)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
                    ForEach(sentences) { sentence($0) }
                }
            }
        }
    }

    /// One property row as one button over the panel width: its label on one line, its value
    /// or the Add word, and a chevron where a value stands or a plus where none does. A press
    /// opens the edit on that field. The row bleeds a step into the pane padding on each side,
    /// so its plate covers the panel width.
    private func propertyRow(label: String, value: String?, cell: DictionaryCell?,
                             addWhenEmpty: (() -> Void)? = nil,
                             opens: DictionaryPaneChoice? = nil,
                             empty: String = DictionaryPageCopy.WordDetail.add) -> some View {
        Button {
            arrival = opens
            if value == nil, let addWhenEmpty {
                addWhenEmpty()
            } else if let cell, let onEditField {
                onEditField(cell)
            } else {
                onEdit()
            }
        } label: {
            HStack(spacing: TranscriberTheme.spacing8) {
                Text(label)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .frame(width: DictionaryWordRowMetrics.labelWidth, alignment: .leading)
                    .transcriberCut(label)
                    .fixedSize()
                Text(value ?? empty)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(value ?? empty)
                Spacer(minLength: 0)
                TranscriberIcon(value == nil ? .plus : .caretRight, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textRow)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, TranscriberTheme.spacing12)
            .frame(minHeight: DictionaryWordRowMetrics.rowHeight)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .modifier(SidebarRowFeedback(isSelected: false,
                                         forcesHover: pictureHoveredCell != nil && pictureHoveredCell == cell))
        }
        .buttonStyle(.transcriberPlain)
        .padding(.horizontal, -TranscriberTheme.spacing12)
        .accessibilityLabel("\(label), \(value ?? DictionaryPageCopy.WordDetail.notSet)")
        .accessibilityHint(DictionaryPageCopy.edit)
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
                        .transcriberCut(sentence.title)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.transcriber(.quiet))
                .transcriberHelp(DictionaryPageCopy.WordDetail.open(sentence.title))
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

    /// The heard form the edit rows stand on: the chosen one, else the first in the draft.
    private var shownDraftForm: DictionaryGroupDraft.Form? {
        draft?.forms.first { $0.id == shownForm } ?? draft?.forms.first
    }

    @ViewBuilder
    private var editing: some View {
        groupDivider
        TranscriberDetailSection(title: DictionaryPageCopy.WordDetail.details, quietHeading: true) {
            VStack(alignment: .leading, spacing: 0) {
                editRow(label: DictionaryPageCopy.WordDetail.category) {
                    categoryField
                        .onAppear { openArrivingCategory() }
                }
                if let form = shownDraftForm {
                    editRow(label: DictionaryPageCopy.WordDetail.tags, alignsTop: true) {
                        DictionaryTagsFieldEditor(
                            form: binding(form), focus: focus, allTags: allTags,
                            opensAtOnce: arrival == .tags, onOpened: { arrival = nil })
                    }
                }
            }
        }
        groupDivider
        TranscriberDetailSection(title: DictionaryPageCopy.WordDetail.matching, quietHeading: true) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                VStack(alignment: .leading, spacing: 0) {
                    if let form = shownDraftForm {
                        editRow(label: DictionaryPageCopy.WordDetail.heardAs) {
                            HStack(spacing: TranscriberTheme.spacing4) {
                                TranscriberInlineTextCell(
                                    placeholder: DictionaryPageCopy.WordDetail.heardAs,
                                    text: binding(form).spelling, focus: focus,
                                    focusValue: DictionaryCell(row: form.id, column: .word),
                                    isRowHovered: true,
                                    accessibilityLabel: DictionaryPageCopy.WordDetail.heardAs,
                                    onSubmit: onSave)
                                if (draft?.forms.count ?? 0) > 1 {
                                    Button {
                                        draft?.forms.removeAll { $0.id == form.id }
                                        if shownForm == form.id {
                                            shownForm = draft?.forms.first?.id
                                        }
                                    } label: {
                                        TranscriberIcon(.x, size: TranscriberTheme.glyphSmall)
                                    }
                                    .transcriberIconButton(help: DictionaryPageCopy.WordDetail.remove(form.spelling), size: .regular)
                                    .accessibilityLabel(DictionaryPageCopy.WordDetail.remove(form.spelling))
                                }
                            }
                        }
                        editRow(label: DictionaryPageCopy.WordDetail.match) {
                            DictionaryMatchFieldEditor(
                                form: binding(form), focus: focus, onSubmit: onSave,
                                opensAtOnce: arrival == .match, onOpened: { arrival = nil })
                        }
                    }
                }
                if (draft?.forms.count ?? 0) > 1 {
                    TranscriberWordFlowLayout(spacing: TranscriberTheme.spacing4) {
                        ForEach(draft?.forms ?? []) { form in
                            TranscriberChoiceChip(
                                title: form.spelling.isEmpty ? DictionaryPageCopy.WordDetail.newForm : form.spelling,
                                isChosen: shownDraftForm?.id == form.id,
                                spokenTitle: DictionaryPageCopy.WordDetail.spokenForm(form.spelling, ""), gap: TranscriberStep.space4) {
                                shownForm = form.id
                            }
                        }
                        TranscriberChoiceChip(title: "", symbol: .plus, spokenTitle: DictionaryPageCopy.addForm,
                                              gap: TranscriberStep.space4, action: onAddForm)
                            .transcriberOwnStop()
                    }
                    .transcriberChoiceRow((draft?.forms ?? []).map(\.id), chosen: shownDraftForm?.id) { shownForm = $0 }
                }
                Button(action: onAddForm) {
                    TranscriberButtonLabel(DictionaryPageCopy.addForm, leading: .plus)
                }
                .buttonStyle(.transcriber(.quiet, size: .compact))
            }
        }
        groupDivider
        sentencesSection
        if let added = shownEntry?.addedAt {
            Text(DictionaryPageCopy.WordDetail.added(DictionaryPageCopy.day(added)))
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textTertiary)
        }
    }

    /// One edit row in the reading rows places: its label on one line, its field beside it.
    private func editRow<Content: View>(label: String, alignsTop: Bool = false,
                                        @ViewBuilder content: () -> Content) -> some View {
        HStack(alignment: alignsTop ? .top : .center, spacing: TranscriberTheme.spacing8) {
            Text(label)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .frame(width: DictionaryWordRowMetrics.labelWidth, alignment: .leading)
                .frame(height: alignsTop ? rem(TranscriberControlSize.compact.height) : nil)
                .transcriberCut(label)
                .fixedSize()
            content()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, TranscriberTheme.spacing12)
        .frame(minHeight: DictionaryWordRowMetrics.rowHeight)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, -TranscriberTheme.spacing12)
    }

    /// Opens the category menu the press asked for, once its trigger stands in the window.
    private func openArrivingCategory() {
        guard arrival == .category else { return }
        arrival = nil
        DispatchQueue.main.async {
            TranscriberMenuTriggerRegistry.shared.open { $0 == "dictionary-pane-category" }
        }
    }

    /// The category as a field beside its label, opening the shared menu panel.
    private var categoryField: some View {
        TranscriberMenuTrigger(itemID: "dictionary-pane-category",
                               title: DictionaryPageCopy.WordDetail.category,
                               sections: categorySections, keepsSectionTitles: true,
                               help: DictionaryPageCopy.WordDetail.category, variant: .list,
                               face: .field, alignsTrailing: true) {
            HStack(spacing: TranscriberTheme.spacing4) {
                Text(draft?.category?.title ?? DictionaryPageCopy.WordDetail.none)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(draft?.category?.title ?? DictionaryPageCopy.WordDetail.none)
                Spacer(minLength: 0)
                TranscriberTriggerCaret(size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textRow)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, TranscriberTheme.spacing10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .accessibilityLabel(DictionaryPageCopy.WordDetail.category)
        .accessibilityValue(draft?.category?.title ?? DictionaryPageCopy.WordDetail.none)
    }

    private var categorySections: [TranscriberActionSection] {
        let none = TranscriberAction(id: "category-none", title: DictionaryPageCopy.WordDetail.none,
                                     symbol: "", mark: draft?.category == nil ? .on : .off) {
            draft?.category = nil
        }
        let choices = CustomWordCategory.allCases.map { category in
            TranscriberAction(id: "category-\(category.rawValue)", title: category.title, symbol: "",
                              mark: draft?.category == category ? .on : .off) {
                draft?.category = category
            }
        }
        return [TranscriberActionSection(id: "category", actions: [none] + choices, kind: .radio)]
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

// MARK: - 3. FORM FIELDS
/// A row of the pane whose press asks for a list rather than a cursor.
private enum DictionaryPaneChoice { case category, tags, match }

/// The Match field of one heard form in the edit, beside its label.
private struct DictionaryMatchFieldEditor: View {
    @Binding var form: DictionaryGroupDraft.Form
    let focus: FocusState<DictionaryCell?>.Binding
    var onSubmit: () -> Void = {}
    var opensAtOnce = false
    var onOpened: () -> Void = {}
    @State private var isMatchPresented = false

    var body: some View {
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
            .onAppear {
                guard opensAtOnce else { return }
                onOpened()
                DispatchQueue.main.async { isMatchPresented = true }
            }
    }
}

/// The tags of the shown form while the pane reads: every name whole, each with its cross, and
/// the add button after them. Every line starts on the edge of the pane's other values.
private struct DictionaryPaneTags: View {
    let tags: [String]
    let allTags: [String]
    let onAdd: (String) -> Void
    let onRemove: (String) -> Void
    @State private var isAdding = false
    @State private var anchor = TranscriberMenuAnchorModel()

    var body: some View {
        HStack(alignment: .top, spacing: TranscriberTheme.spacing8) {
            Text(DictionaryPageCopy.WordDetail.tags)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .frame(width: DictionaryWordRowMetrics.labelWidth, alignment: .leading)
                .frame(height: rem(TranscriberControlSize.compact.height))
                .fixedSize()
            // The shared group gives the keyboard its way to each tag and Delete to take it off.
            TranscriberTagGroup(title: DictionaryPageCopy.WordDetail.tags,
                                tags: tags.map { TranscriberTagGroup.Tag(id: $0, label: $0) }, style: .removable,
                                onRemove: { onRemove($0.id) }, onAdd: { isAdding = true })
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, TranscriberTheme.spacing4)
        .transcriberTagPicker(isPresented: $isAdding, anchor: anchor, tags: tags, allTags: allTags,
                              onAdd: onAdd, onRemove: onRemove)
    }
}

/// The Tags field of one heard form in the edit, beside its label.
private struct DictionaryTagsFieldEditor: View {
    @Binding var form: DictionaryGroupDraft.Form
    let focus: FocusState<DictionaryCell?>.Binding
    let allTags: [String]
    var opensAtOnce = false
    var onOpened: () -> Void = {}
    @State private var isAddingTag = false
    @State private var anchor = TranscriberMenuAnchorModel()

    var body: some View {
        Group {
            if form.tags.isEmpty {
                // With no tag to stand beside, the add control carries the name of what it
                // adds instead of standing alone as a bare plus.
                TranscriberAddTagButton { isAddingTag = true }
                    .transcriberHelp(DictionaryPageCopy.WordDetail.addATag)
            } else {
                DictionaryTagsCell(tags: form.tags, showsAdd: true, isInset: false, onOpen: { isAddingTag = true },
                                   onRemove: { tag in form.tags.removeAll { $0 == tag } })
            }
        }
        .transcriberTagPicker(isPresented: $isAddingTag, anchor: anchor, tags: form.tags, allTags: allTags,
                              onAdd: { form.tags = CustomWord.normalizedTags(form.tags + [$0]) },
                              onRemove: { tag in form.tags.removeAll { $0 == tag } })
        .focused(focus, equals: DictionaryCell(row: form.id, column: .tags))
        .onAppear {
            guard opensAtOnce else { return }
            onOpened()
            DispatchQueue.main.async { isAddingTag = true }
        }
    }
}
