// ───────────────────────────────────────────────────────────────
// MODULE: People Table
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The rows of the People table: a person with a face, the words of every column and a contact bar,
// whose name and email turn into fields while they are edited, and the row of a voice nobody has
// named yet.
// MARK: - 1. IMPORTS
import SwiftUI
import TranscriberCore

// MARK: - 2. ROW CHROME
private extension View {
    /// The row every People line shares: the two-line height, the selection and hover plate, the
    /// hairline under it and one click target. A button inside the row keeps its own click.
    func peopleRowChrome(isSelected: Bool, isHovered: Bool, onHover: @escaping (Bool) -> Void,
                         onClick: @escaping () -> Void) -> some View {
        padding(.horizontal, rem(TranscriberInlineTableMetrics.horizontalInset))
            .frame(maxWidth: .infinity, minHeight: rem(TranscriberRowHeight.twoLine.height), alignment: .leading)
            .background(TranscriberSelectionPlate(isSelected: isSelected, isHovering: isHovered,
                                             radius: rem(TranscriberInlineTableMetrics.rowRadius)))
            .overlay(alignment: .bottom) {
                if !isSelected {
                    TranscriberDivider(tone: .list)
                        .padding(.horizontal, rem(TranscriberInlineTableMetrics.horizontalInset))
                        .allowsHitTesting(false)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture(perform: onClick)
            .transcriberPointer()
            .onHover(perform: onHover)
    }
}

/// A plain value in a cell: the caption size, tabular figures, and no inset of its own, so it
/// lines up flush under its header with the column gap between.
private struct PeopleValueCell: View {
    let text: String
    var ink: Color = TranscriberTheme.textSecondary
    var weight: Font.Weight = .regular
    /// Trailing for a count or a date, so its digits right-align under the column's header.
    var alignment: Alignment = .leading

    private var face: Font {
        switch weight {
        case .medium: return TranscriberTheme.captionMedium()
        case .semibold: return TranscriberTheme.captionSemibold()
        default: return TranscriberTheme.caption()
        }
    }

    var body: some View {
        Text(text)
            .font(face)
            .foregroundStyle(ink)
            .monospacedDigit()
            .transcriberCut(text, truncation: .middle)
            .frame(maxWidth: .infinity, alignment: alignment)
    }
}

/// The dash of a column a voice without a name has nothing for yet.
private struct PeopleBlankCell: View {
    var body: some View {
        PeopleValueCell(text: PeopleCopy.Panel.notMeasuredDash, ink: TranscriberTheme.textTertiary)
            .accessibilityHidden(true)
    }
}

/// How often one person was in the last 30 days' meetings. The bar shows its words under the
/// pointer and while it holds the keyboard.
struct PeopleContactCell: View {
    let count: Int
    let total: Int
    var showsWords = false
    @State private var isHovered = false
    @FocusState private var isFocused: Bool

    var body: some View {
        if total > 0 {
            let words = PeopleTable.contactLabel(count, of: total)
            TranscriberInlineMeter(progress: Double(count) / Double(total),
                                   width: rem(PeopleTable.contactBarWidth), tint: TranscriberTheme.textPrimary,
                                   minimumFill: count > 0)
                .frame(height: rem(TranscriberInlineTableMetrics.cellHeight))
                .contentShape(Rectangle())
                .transcriberPersonGivenFocus(isFocused: isFocused, clearFocus: { isFocused = false })
                .focused($isFocused)
                .focusEffectDisabled()
                .transcriberFocusRing(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall), isFocused: isFocused)
                .onHover { isHovered = $0 }
                .transcriberHelp(words)
                .overlay(alignment: .top) {
                    if isHovered || isFocused || showsWords {
                        Text(words)
                            .font(TranscriberTheme.metadata())
                            .foregroundStyle(TranscriberTheme.textPrimary)
                            .fixedSize()
                            .padding(.horizontal, TranscriberTheme.spacing8)
                            .padding(.vertical, TranscriberTheme.spacing4)
                            .background(TranscriberTheme.surfacePrimary,
                                        in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                            .alignmentGuide(.top) { $0[.bottom] }
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(words)
        } else {
            Color.clear.frame(height: 1)
        }
    }
}

// MARK: - 3. PERSON ROW
/// One person as one table row. A click opens the person. A double click on the name renames, or
/// says where to change a name Contacts owns, and a double click on the email edits it.
struct PeopleTableRow: View {
    let person: PersonWithVoice
    let layout: TranscriberTableColumnLayout<PeopleSortKey>
    let isSelected: Bool
    let isHovered: Bool
    let isPlaying: Bool
    /// The meetings of the last 30 days, of which the contact bar shows this person's share.
    var recentTotal = 0
    var now = Date()
    let focus: FocusState<PeopleCell?>.Binding
    /// True while this name is the one being edited, drawn with its well before the field focuses.
    let isEditing: Bool
    let name: Binding<String>
    /// Why the typed name was not saved, drawn inside the row's own plate.
    var nameError: String? = nil
    /// True while this email is the one being edited.
    var isEditingEmail = false
    let email: Binding<String>
    /// The correction under this person's email, drawn inside the row's own plate.
    var emailError: String? = nil
    var searchTerms: [String] = []
    /// The search query, so the lit range is the one the list filter matched.
    var searchQuery: String = ""
    /// True on a picture's keyboard-focused row, which draws the shared ring without opening an edit.
    var isKeyboardFocused = false
    let onHover: (Bool) -> Void
    let onClick: () -> Void
    let onRename: () -> Void
    let onEditEmail: () -> Void
    let onPlay: () -> Void
    let onSubmit: () -> Void
    let onTab: (PeopleCell, Bool) -> Bool

    private var cell: PeopleCell { PeopleCell(row: person.personID, column: .name) }
    private var emailCell: PeopleCell { PeopleCell(row: person.personID, column: .email) }

    private var editsName: Bool { isEditing || focus.wrappedValue == cell }
    /// True while the address is being typed, in its column or on its own line.
    private var editsEmail: Bool { isEditingEmail || focus.wrappedValue == emailCell }

    var body: some View {
        fields
            .peopleRowChrome(isSelected: isSelected, isHovered: isHovered, onHover: onHover, onClick: onClick)
            .transcriberFocusRing(RoundedRectangle(cornerRadius: rem(TranscriberInlineTableMetrics.rowRadius)),
                                  isFocused: isKeyboardFocused, placement: .inside)
            .accessibilityElement(children: .contain)
            .accessibilityLabel(PeopleTable.accessibilityLabel(person, recentTotal: recentTotal, now: now))
            .accessibilityAddTraits(isSelected ? .isSelected : [])
            .accessibilityHint(PeopleListLogic.primaryLabel(for: .person(person)) ?? "")
            .accessibilityAction(.default, onClick)
            .accessibilityAction(named: PeopleCopy.List.rename, onRename)
            .accessibilityAction(named: isPlaying ? PeopleCopy.List.stopSample : PeopleCopy.List.playSample, onPlay)
    }

    @ViewBuilder
    private func cellView(_ column: PeopleSortKey) -> some View {
        switch column {
        case .name:
            HStack(spacing: TranscriberTheme.spacing8) {
                TranscriberAvatar(name: person.displayName, size: TranscriberAvatarSize.face.side,
                                  fontSize: TranscriberAvatarSize.face.initialsSize)
                if editsName {
                    TranscriberInlineTextCell(
                        placeholder: PeopleCopy.Table.name,
                        text: name,
                        focus: focus,
                        focusValue: cell,
                        isEditing: isEditing,
                        isRowHovered: isHovered,
                        isInvalid: PeopleTable.marksField(nameError),
                        font: TranscriberTheme.captionMedium(),
                        restingText: highlightedText(person.displayName),
                        accessibilityLabel: PeopleCopy.Table.name,
                        onSubmit: onSubmit,
                        onTab: { onTab(cell, $0) }
                    )
                    .transcriberHelp(PeopleTable.renameNote)
                    .accessibilityHint(PeopleTable.renameNote)
                } else {
                    restingName
                }
            }
        case .email:
            emailField
        case .source:
            let source = PeopleTable.sourceLabel(for: person)
            PeopleValueCell(text: source)
                .accessibilityLabel(PeopleCopy.Table.source(source))
        case .contact:
            PeopleContactCell(count: person.recentMeetingCount, total: recentTotal, showsWords: false)
        case .meetings:
            PeopleValueCell(text: "\(person.meetingCount)", ink: TranscriberTheme.textPrimary, weight: .medium,
                            alignment: .trailing)
                .accessibilityLabel(PeopleListLogic.count(person.meetingCount, PeopleCopy.Panel.meetingWord))
        case .lastMet:
            let date = PeopleTable.lastMetLabel(person.lastMetAt, now: now)
            PeopleValueCell(text: date, ink: TranscriberTheme.textPrimary, weight: .medium, alignment: .trailing)
                .accessibilityLabel(PeopleCopy.Table.lastMet(date))
        case .voice:
            PeopleVoiceCell(samples: person.sampleCount, isPlaying: isPlaying, label: person.displayName,
                            forcesFocus: isKeyboardFocused, onPlay: onPlay)
        }
    }

    /// The name at rest with its typed job title and company under it when either stands: the
    /// whole name leads the tooltip, since a long one is cut, and a lock stands beside a name
    /// Contacts owns. The lock yields before the name truncates.
    private var restingName: some View {
        let text = Text(highlightedText(person.displayName))
            .font(TranscriberTheme.captionSemibold())
            .foregroundStyle(TranscriberTheme.textPrimary)
            .transcriberCut(person.displayName)
        let nameLine = Group {
            if person.namedByContacts {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: TranscriberTheme.spacing6) {
                        text.fixedSize(horizontal: true, vertical: false)
                        TranscriberIcon(.lockSimple, size: TranscriberTheme.glyphSmall, weight: .line)
                            .foregroundStyle(TranscriberTheme.textTertiary)
                            .accessibilityHidden(true)
                    }
                    text
                }
            } else {
                text
            }
        }
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
            nameLine
            if let subtitle = person.subtitle {
                Text(highlightedText(subtitle))
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .transcriberCut(subtitle)
                    .accessibilityLabel(PeopleCopy.Table.jobTitleAndCompany(subtitle))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .simultaneousGesture(TapGesture(count: 2).onEnded(onRename))
        .transcriberHelp(person.namedByContacts ? PeopleCopy.Table.contactsNameHelp(person.displayName)
              : PeopleCopy.Table.renameHelp(person.displayName, note: PeopleTable.renameNote))
        .accessibilityLabel(person.namedByContacts ? PeopleCopy.Table.contactsNameLabel(person.displayName)
                           : person.displayName)
    }

    /// The shared search highlight with the range the list filter actually matched, or the plain
    /// resting ink when there is no search.
    private func highlightedText(_ text: String) -> AttributedString {
        if !searchQuery.isEmpty { return PeopleListLogic.highlighted(text, query: searchQuery) }
        if !searchTerms.isEmpty { return TranscriberSearchHighlightLogic.attributed(text, terms: searchTerms) }
        return AttributedString(text)
    }

    @ViewBuilder
    private var emailField: some View {
        if editsEmail {
            TranscriberInlineTextCell(
                placeholder: PeopleTable.emailPlaceholder,
                text: email,
                focus: focus,
                focusValue: emailCell,
                isEditing: isEditingEmail,
                isRowHovered: isHovered,
                isInvalid: PeopleTable.marksField(emailError),
                font: TranscriberTheme.caption(),
                restingText: restingEmail,
                accessibilityLabel: PeopleCopy.Table.email,
                onSubmit: onSubmit,
                onTab: { onTab(emailCell, $0) }
            )
            .transcriberHelp(PeopleTable.editEmailSubtitle)
            .accessibilityHint(PeopleTable.editEmailSubtitle)
        } else {
            Text(restingEmail)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textSecondary)
                .transcriberCut(restingEmail)
                .frame(maxWidth: .infinity, minHeight: rem(TranscriberInlineTableMetrics.cellHeight), alignment: .leading)
                .contentShape(Rectangle())
                .simultaneousGesture(TapGesture(count: 2).onEnded(onEditEmail))
                .transcriberHelp(person.email ?? PeopleTable.editEmailSubtitle)
                .accessibilityLabel(person.email.map { PeopleCopy.Table.emailLabel($0) } ?? PeopleTable.noEmailLabel)
        }
    }

    /// The cells of the row and what stands under it, in one container. While the address is typed
    /// the email field stands in its column, or on a line of its own under the row when the table
    /// has no Email column. A long address is enough to drop the column, so the field moves between the
    /// two places and is never built anew. Under it stand the correction and, for a Contacts
    /// person, what the address does.
    private var fields: some View {
        let ownLine = PeopleTable.showsEmailLine(layout: layout, editing: editsEmail)
        let note = PeopleTable.emailNote(for: person, editing: editsEmail)
        // Email keeps its turn after the name with or without its column, so no view changes places
        // in the row's order.
        let columns = PeopleTable.columns.filter { layout.shows($0.key) || ($0.key == .email && ownLine) }
        return TranscriberTableRowLayout(spacing: TranscriberTheme.spacing16) {
            ForEach(columns) { column in
                let movesUnder = ownLine && column.key == .email
                cellView(column.key)
                    .frame(width: layout.width(column.key), alignment: column.alignment)
                    .frame(maxWidth: movesUnder ? .infinity : nil, alignment: .leading)
                    // Under the row, VoiceOver reads the address after the cells and the name's error.
                    .accessibilitySortPriority(movesUnder ? -1 : 0)
                    .transcriberTableRowPlace(movesUnder
                        ? TranscriberTableRowPlace(line: 2, leading: PeopleTable.emailLinesLeading(layout: layout), fills: true,
                                                   below: emailError == nil && note == nil ? TranscriberTheme.spacing6 : 0)
                        : TranscriberTableRowPlace(minHeight: rem(TranscriberRowHeight.twoLine.height)))
            }
            if let nameError {
                errorLine(nameError, field: PeopleCopy.Table.name)
                    .font(TranscriberTheme.caption())
                    .transcriberTableRowPlace(TranscriberTableRowPlace(line: 1, leading: nameLeading, fills: true,
                                                                       below: TranscriberTheme.spacing6))
            }
            if let emailError {
                errorLine(emailError, field: PeopleCopy.Table.email)
                    .font(TranscriberTheme.caption())
                    .accessibilitySortPriority(-2)
                    .transcriberTableRowPlace(TranscriberTableRowPlace(
                        line: 3, leading: PeopleTable.emailLinesLeading(layout: layout), fills: true,
                        above: ownLine ? TranscriberTheme.spacing4 : 0,
                        below: note == nil ? TranscriberTheme.spacing6 : 0))
            }
            if let note {
                Text(note)
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, rem(TranscriberInlineTableMetrics.cellInset))
                    .font(TranscriberTheme.caption())
                    .accessibilitySortPriority(-3)
                    .transcriberTableRowPlace(TranscriberTableRowPlace(
                        line: 4, leading: PeopleTable.emailLinesLeading(layout: layout), fills: true,
                        above: ownLine || emailError != nil ? TranscriberTheme.spacing4 : 0,
                        below: TranscriberTheme.spacing6))
            }
        }
    }

    /// Why a value was not saved, on the left line of its field's text.
    private func errorLine(_ message: String, field: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing4) {
            TranscriberIcon(.warning, size: TranscriberTheme.glyphSmall, weight: .state)
                .accessibilityHidden(true)
            Text(message)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(TranscriberTheme.destructiveText)
        .padding(.horizontal, rem(TranscriberInlineTableMetrics.cellInset))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(PeopleCopy.Table.fieldError(field: field, message: message))
    }

    /// Where the name's cell starts, past the face.
    private var nameLeading: CGFloat { rem(PeopleTable.faceSlotWidth) }

    /// What the Email cell shows at rest: the words for no address, and nothing at all for an
    /// address the column cannot hold whole. The help and VoiceOver keep it.
    private var restingEmail: AttributedString {
        guard let address = person.email, !address.isEmpty else {
            var none = AttributedString(PeopleTable.noEmailLabel)
            none.foregroundColor = TranscriberTheme.textTertiary
            return none
        }
        if let width = layout.width(.email), !PeopleTable.showsRestingEmail(address, columnWidth: width) {
            return AttributedString()
        }
        if !searchQuery.isEmpty { return PeopleListLogic.highlighted(address, query: searchQuery) }
        if !searchTerms.isEmpty { return TranscriberSearchHighlightLogic.attributed(address, terms: searchTerms) }
        return AttributedString(address)
    }
}

// MARK: - 4. VOICE CELL
/// The voice of a row: a play button and how many samples are kept. A row with no sample left
/// says so and has no button.
struct PeopleVoiceCell: View {
    let samples: Int
    let isPlaying: Bool
    let label: String
    /// True on a picture's keyboard-focused row, which rings the play button alone.
    var forcesFocus = false
    let onPlay: () -> Void

    var body: some View {
        HStack(spacing: TranscriberTheme.spacing6) {
            if samples > 0 {
                Button(action: onPlay) {
                    TranscriberIcon(isPlaying ? .stop : .play, size: TranscriberTheme.glyphSmall)
                        .foregroundStyle(isPlaying ? TranscriberTheme.textPrimary : TranscriberTheme.textSecondary)
                }
                .buttonStyle(.transcriberIcon(size: .compact))
                .transcriberPictureState(forcesFocus ? .focused : nil)
                .transcriberHelp(isPlaying ? PeopleCopy.Panel.stopVoiceSample : PeopleCopy.Panel.playVoiceSample)
                .accessibilityLabel(isPlaying ? PeopleCopy.Table.stopSampleOf(label) : PeopleCopy.Table.playSampleOf(label))
            }
            Text(PeopleTable.voiceLabel(samples))
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .monospacedDigit()
                .transcriberCut(PeopleTable.voiceLabel(samples))
        }
        .frame(minHeight: rem(TranscriberInlineTableMetrics.cellHeight))
    }
}

// MARK: - 5. UNNAMED VOICE ROW
/// A voice nobody named, pinned above the people: its label over the meeting it was heard in, the
/// day and a play button for its own sample. Return or the action bar opens the meeting, where the
/// voice is named.
struct PeopleVoiceTableRow: View {
    let voice: UnnamedVoiceRow
    let layout: TranscriberTableColumnLayout<PeopleSortKey>
    let isSelected: Bool
    let isHovered: Bool
    let isPlaying: Bool
    var now = Date()
    var isKeyboardFocused = false
    let onHover: (Bool) -> Void
    let onClick: () -> Void
    let onOpenMeeting: () -> Void
    let onPlay: () -> Void

    var body: some View {
        HStack(spacing: TranscriberTheme.spacing16) {
            ForEach(layout.columns) { column in
                cellView(column.key)
                    .frame(width: layout.width(column.key), alignment: column.alignment)
            }
        }
        .peopleRowChrome(isSelected: isSelected, isHovered: isHovered, onHover: onHover, onClick: onClick)
        .transcriberFocusRing(RoundedRectangle(cornerRadius: rem(TranscriberInlineTableMetrics.rowRadius)),
                              isFocused: isKeyboardFocused, placement: .inside)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(PeopleTable.unnamedAccessibilityLabel(voice, now: now))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityAction(named: PeopleCopy.Table.openMeetingToName, onOpenMeeting)
        .accessibilityAction(named: isPlaying ? PeopleCopy.List.stopSample : PeopleCopy.List.playSample, onPlay)
    }

    @ViewBuilder
    private func cellView(_ column: PeopleSortKey) -> some View {
        switch column {
        case .name:
            HStack(spacing: TranscriberTheme.spacing8) {
                TranscriberAvatar(name: "?", size: TranscriberAvatarSize.face.side,
                                  fontSize: TranscriberAvatarSize.face.initialsSize, isUnknown: true)
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                    Text(voice.speakerLabel)
                        .font(TranscriberTheme.captionSemibold())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .transcriberCut(voice.speakerLabel)
                    Text(voice.meetingTitle)
                        .font(TranscriberTheme.metadata())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .transcriberCut(voice.meetingTitle)
                        .transcriberHelp(voice.meetingTitle)
                        .accessibilityLabel(PeopleCopy.Table.meeting(voice.meetingTitle))
                }
            }
        case .email, .source, .contact:
            PeopleBlankCell()
        case .meetings:
            PeopleValueCell(text: "1", ink: TranscriberTheme.textPrimary, weight: .medium, alignment: .trailing)
                .accessibilityLabel(PeopleCopy.Table.oneMeeting)
        case .lastMet:
            PeopleValueCell(text: PeopleTable.lastMetLabel(voice.createdAt, now: now), ink: TranscriberTheme.textPrimary,
                            weight: .medium, alignment: .trailing)
        case .voice:
            PeopleVoiceCell(samples: 1, isPlaying: isPlaying, label: voice.speakerLabel,
                            forcesFocus: isKeyboardFocused, onPlay: onPlay)
        }
    }
}
