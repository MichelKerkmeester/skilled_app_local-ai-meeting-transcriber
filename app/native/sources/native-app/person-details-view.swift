// ───────────────────────────────────────────────────────────────
// MODULE: Person Details View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The Details tab of the person panel: the typed words of a person in three groups, read at
// rest and edited in the same places inside one frame per group. Only what the person typed
// stands here, and the tab says so under its groups. The panel head and the table read their
// subtitle from the same store.
// MARK: - 1. IMPORTS
import AppKit
import SwiftUI
import TranscriberCore

// MARK: - 2. DRAFT
/// One field of the edit form, for focus and for the reason shown under it.
enum PersonDetailsField: Hashable {
    case jobTitle, company, department, since, location, timeZone, age, gender, pronouns, languages, email, phone
    case custom(UUID)
    /// A stored own field by its place in the stored list, named by a read row before the
    /// form stands. The host turns it into the form's own field when the form opens.
    case customIndex(Int)
    /// A refusal of the whole save, shown over the form.
    case save

    var errorKey: String {
        switch self {
        case .jobTitle: return "jobTitle"
        case .company: return "company"
        case .department: return "department"
        case .since: return "since"
        case .location: return "location"
        case .timeZone: return "timeZone"
        case .age: return "age"
        case .gender: return "gender"
        case .pronouns: return "pronouns"
        case .languages: return "languages"
        case .email: return "email"
        case .phone: return "phone"
        case .custom, .customIndex: return "custom"
        case .save: return "save"
        }
    }

    static func field(forErrorKey key: String) -> PersonDetailsField {
        switch key {
        case "jobTitle": return .jobTitle
        case "company": return .company
        case "department": return .department
        case "location": return .location
        case "timeZone": return .timeZone
        case "age": return .age
        case "gender": return .gender
        case "pronouns": return .pronouns
        case "languages": return .languages
        case "email": return .email
        case "phone": return .phone
        case "save": return .save
        default: return .since
        }
    }
}

/// The group of the Details form an own field stands in.
enum PersonDetailsGroup: CaseIterable {
    case work, personal, contact

    var storedGroup: PersonCustomFieldGroup {
        switch self {
        case .work: return .work
        case .personal: return .personal
        case .contact: return .contact
        }
    }

    init(stored: PersonCustomFieldGroup) {
        switch stored {
        case .work: self = .work
        case .personal: self = .personal
        case .contact: self = .contact
        }
    }
}

/// How the Details form stands: whole, or with one row alone opened in place.
enum PersonDetailsEditMode: Equatable {
    case full
    case inline(PersonDetailsField)
}

/// The words of the edit form while it stands open. Nothing reaches the store until Save, and
/// Cancel puts the stored words back by dropping the draft.
struct PersonDetailsDraft: Equatable {
    struct Custom: Equatable, Identifiable {
        let id = UUID()
        var label: String = ""
        var value: String = ""
        var group: PersonDetailsGroup = .contact
    }

    var jobTitle = ""
    var company = ""
    var department = ""
    var sinceMonth: Int? = nil
    var sinceYear: Int? = nil
    var location = ""
    var timeZoneIdentifier: String? = nil
    var ageText = ""
    var gender = ""
    var pronouns = ""
    var languages: [String] = []
    var phone = ""
    var email = ""
    var customFields: [Custom] = []
    /// The reasons a save was refused, by field. Editing a field drops its reason.
    var errors: [String: String] = [:]
    /// The address the row showed when the form opened, so an untouched address stays with its
    /// source and only a changed one becomes hand-set.
    var shownEmail = ""
    /// The age text and typed year the form opened with, so an untouched typed age keeps its year.
    var shownAgeText = ""
    var shownAgeYear: Int? = nil

    init() {}

    init(details: PersonDetails) {
        jobTitle = details.jobTitle ?? ""
        company = details.company ?? ""
        department = details.department ?? ""
        sinceMonth = details.sinceMonth
        sinceYear = details.sinceYear
        location = details.location ?? ""
        timeZoneIdentifier = details.timeZoneIdentifier
        if let iso = details.birthdayISO, let birthday = PersonBirthday(iso: iso) {
            ageText = PersonDetailsValues.listDate(birthday)
        } else if let age = details.typedAge {
            ageText = "\(age)"
        }
        shownAgeText = ageText
        shownAgeYear = details.typedAgeYear
        gender = details.gender ?? ""
        pronouns = details.pronouns ?? ""
        languages = PersonDetailsValues.languages(in: details.languages)
        phone = details.phone ?? ""
        email = details.email ?? ""
        shownEmail = details.email ?? ""
        customFields = details.customFields.map {
            Custom(label: $0.label, value: $0.value, group: PersonDetailsGroup(stored: $0.group))
        }
    }

    /// The values as the store would hold them, or the reasons by field. The store checks the
    /// same rules again, so a value refused here is refused there too.
    func outcome(today: Date = Date(), calendar: Calendar = .current) -> PersonDetailsOutcome {
        var failures: [String: String] = [:]
        var details = PersonDetails()
        details.jobTitle = jobTitle.blankToNil
        details.company = company.blankToNil
        details.department = department.blankToNil
        switch (sinceMonth, sinceYear) {
        case (nil, nil): break
        case let (month?, year?):
            details.sinceMonth = month
            details.sinceYear = year
        default:
            failures[PersonDetailsField.since.errorKey] = PersonDetailsValues.sinceIncompleteMessage
        }
        details.location = location.blankToNil
        details.timeZoneIdentifier = timeZoneIdentifier
        let ageField = PersonDetailsField.age.errorKey
        if !ageText.trimmingCharacters(in: .whitespaces).isEmpty {
            switch PersonDetailsValues.ageInput(ageText) {
            case .birthday(let birthday):
                if let day = birthday.date(in: calendar), day > calendar.startOfDay(for: today) {
                    failures[ageField] = PersonDetailsValues.birthdayFutureMessage
                } else {
                    details.birthdayISO = birthday.iso
                }
            case .typed(let age) where age < 0:
                failures[ageField] = PersonDetailsValues.ageInvalidMessage
            case .typed(let age) where age > PersonDetailsValues.maximumAge:
                failures[ageField] = PersonDetailsValues.ageTooLargeMessage
            case .typed(let age):
                details.typedAge = age
                // An untouched typed age keeps the year it was typed; a changed one takes this year.
                if ageText == shownAgeText, let shownAgeYear {
                    details.typedAgeYear = shownAgeYear
                } else {
                    details.typedAgeYear = calendar.component(.year, from: today)
                }
            case nil:
                failures[ageField] = PersonDetailsValues.ageInvalidMessage
            }
        }
        details.gender = gender.blankToNil
        details.pronouns = pronouns.blankToNil
        details.languages = languages.isEmpty ? nil : languages.joined(separator: ", ")
        details.phone = phone.blankToNil
        let typedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        if typedEmail.caseInsensitiveCompare(shownEmail) != .orderedSame {
            if !typedEmail.isEmpty, !MeetingPersonEmail.isValid(typedEmail) {
                failures[PersonDetailsField.email.errorKey] = MeetingPersonEmail.formatMessage
            } else {
                // An empty string here is the one value that clears a hand-set address.
                details.email = typedEmail
            }
        }
        details.customFields = customFields.map {
            PersonCustomField(label: $0.label, value: $0.value, group: $0.group.storedGroup)
        }
        return failures.isEmpty ? .saved(details) : .refused(failures)
    }

    /// Whether the words differ from the form as it opened. Reasons do not count.
    func hasSameWords(as other: PersonDetailsDraft) -> Bool {
        var mine = self
        var theirs = other
        mine.errors = [:]
        theirs.errors = [:]
        return mine == theirs
    }

    /// The first field with a reason, in reading order, for the bar's error jump.
    var firstErrorField: PersonDetailsField? {
        let order: [PersonDetailsField] = [.jobTitle, .company, .department, .since, .location, .timeZone,
                                           .age, .gender, .pronouns, .languages, .email, .phone, .save]
        return order.first { errors[$0.errorKey] != nil } ?? (errors.isEmpty ? nil : .save)
    }

    /// Drops the reason of one field, as its words change.
    mutating func clearError(_ field: PersonDetailsField) {
        errors.removeValue(forKey: field.errorKey)
    }
}

/// What a save of the Details form comes to: the values as the store would hold them, or the
/// reason under each field that refuses them.
enum PersonDetailsOutcome {
    case saved(PersonDetails)
    case refused([String: String])
}

private extension String {
    var blankToNil: String? {
        let value = trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? nil : value
    }
}

// MARK: - 3. LOGIC
enum PersonDetailsLogic {
    /// The width of the label column in points before the zoom. It is the least width that
    /// keeps the longest label whole on one line at the caption size, so a label never wraps
    /// and a long value wraps instead of the label.
    static let labelWidth: CGFloat = 132

    static func labelColumnWidth(factor: CGFloat) -> CGFloat { labelWidth * factor }

    /// The least room, before the zoom, that an input beside its label holds a short value in.
    static let leastValueWidth: CGFloat = 128

    /// Whether the labels of the open form stand over their inputs, because a form this wide would
    /// cut ordinary values beside the label column. Zero stands for no measure yet.
    static func stacksLabels(formWidth: CGFloat, factor: CGFloat, gap: CGFloat) -> Bool {
        formWidth > 0 && formWidth < (labelWidth + leastValueWidth) * factor + gap
    }

    static let privacyLine = PeopleCopy.DetailsTab.privacyLine
    static let storageLine = PeopleCopy.DetailsTab.storageLine
    static let unavailableLine = PeopleCopy.DetailsTab.unavailableLine

    /// The language names of the system, each once, in name order. A code already seen skips
    /// its name lookup, so the list is built from each code once instead of each identifier.
    static let systemLanguageNames: [String] = {
        let english = Locale(identifier: "en_US_POSIX") as NSLocale
        var seen = Set<String>()
        var names = Set<String>()
        for identifier in Locale.availableIdentifiers {
            let code = identifier.split(separator: "_").first.map(String.init) ?? ""
            guard (2...3).contains(code.count), code.allSatisfy({ $0.isLetter }),
                  seen.insert(code).inserted else { continue }
            if let name = english.displayName(forKey: .languageCode, value: code), !name.isEmpty {
                names.insert(name)
            }
        }
        return names.sorted()
    }()

    /// The age as two parts: the years, and what stands beside them at rest.
    static func ageParts(_ details: PersonDetails, today: Date,
                         calendar: Calendar = .current) -> (main: String, rest: String?)? {
        if let iso = details.birthdayISO, let birthday = PersonBirthday(iso: iso) {
            let rest = PersonDetailsValues.listDate(birthday, calendar: calendar)
            return ("\(birthday.age(at: today, calendar: calendar))", PeopleCopy.DetailsTab.rest(rest))
        }
        if let age = details.typedAge {
            return ("\(age)", details.typedAgeYear.map { PeopleCopy.DetailsTab.rest("\($0)") })
        }
        return nil
    }

    /// The location as two parts: the place, and its local time when a zone was picked.
    static func locationParts(_ details: PersonDetails, now: Date) -> (main: String, rest: String?)? {
        guard let location = details.location else { return nil }
        let time = PersonDetailsValues.localTime(inZone: details.timeZoneIdentifier, at: now)
        return (location, time.map { PeopleCopy.DetailsTab.local("\($0)") })
    }

    static func sinceLabel(_ details: PersonDetails) -> String? {
        guard let sinceMonth = details.sinceMonth, let sinceYear = details.sinceYear else { return nil }
        return PersonDetailsValues.sinceLabel(month: sinceMonth, year: sinceYear)
    }

    /// A value with its quiet tail, such as a place with its local time, as one text whose
    /// tail follows the last word when the value wraps.
    static func partsText(main: String, rest: String?) -> AttributedString {
        var text = AttributedString(main)
        if !main.isEmpty {
            text[text.startIndex..<text.endIndex].font = TranscriberTheme.captionMedium()
            text[text.startIndex..<text.endIndex].foregroundColor = TranscriberTheme.textPrimary
        }
        guard let rest, !rest.isEmpty else { return text }
        var tail = AttributedString(" \(rest)")
        tail[tail.startIndex..<tail.endIndex].font = TranscriberTheme.caption()
        tail[tail.startIndex..<tail.endIndex].foregroundColor = TranscriberTheme.textTertiary
        return text + tail
    }

    /// The words of the merge confirmation about typed details, one line per choice of who is
    /// kept, so each value that is not carried over is named before the person confirms.
    static func mergeDetailLines(keptName: String, preview: PersonDetailsMergePreview) -> [String] {
        guard !preview.conflicts.isEmpty else { return [] }
        let lines = preview.conflicts.map { conflict in
            PeopleCopy.DetailsTab.notCarriedOver(label: conflict.field.label,
                                                 value: conflict.notCarriedValue, kept: conflict.keptValue)
        }
        return [PeopleCopy.DetailsTab.asKept(keptName)] + lines
    }
}

// MARK: - 4. VIEW
private enum PersonDetailsMetrics {
    static var labelWidth: CGFloat { PersonDetailsLogic.labelColumnWidth(factor: TranscriberTheme.zoom.factor) }
    /// How far the labels stand inside a group heading: they start on the heading edge.
    static var labelInset: CGFloat = 0
    static var rowHeight: CGFloat { rem(TranscriberRowHeight.menu.height) }
    /// Where the value column starts from a group heading.
    static var valueColumn: CGFloat { labelInset + labelWidth + TranscriberTheme.spacing8 }
}

/// The Details tab of one person, read or in its edit boxes. It draws what it is given and
/// reports every press to its host, which owns the draft and the save.
struct PersonDetailsView: View {
    let personName: String
    /// Nil while the first read of this person has not landed.
    let details: PersonDetails?
    let available: Bool
    let editing: Bool
    let draft: PersonDetailsDraft?
    let departments: [String]
    var now = Date()
    /// How the form stands while it is open: whole, or with one row opened in place.
    var editMode: PersonDetailsEditMode = .full
    /// Whether Save stands ready, for the Save under a row opened in place.
    var saveReady = true
    /// The own field a removal in the reading rows asked for, by its draft id.
    var pendingRemovalCustomID: UUID? = nil
    /// A removed own field a picture holds on its undo line, with its place in the draft.
    var initialRemovedCustom: PersonDetailsDraft.Custom? = nil
    var initialRemovedIndex = 0
    /// Holds the removal question in the form for a picture.
    var pictureAsk = false
    /// The stored own field a picture holds hovered, by its place in the stored list.
    var pictureHoveredCustomIndex: Int? = nil
    /// The field a picture or an Add press opened editing on, applied once per token.
    var pendingFocusField: PersonDetailsField? = nil
    var pendingFocusToken = 0
    /// The row that gets the keyboard back after Escape or Cancel closed it.
    var returnFocusField: PersonDetailsField? = nil
    /// Return in a row opened in place. Without it Return saves.
    var onSubmitRow: (() -> Void)? = nil
    /// Whether a closed row holds the keyboard, so the page leaves Return and Space to it.
    var onRowFocus: (Bool) -> Void = { _ in }
    let onBeginEdit: (PersonDetailsField?) -> Void
    let onAddField: (PersonDetailsGroup) -> Void
    let onDraftChange: (PersonDetailsDraft) -> Void
    let onSave: () -> Void
    let onCancel: () -> Void
    /// A press on the trash of a reading own field, by its place in the stored list.
    var onRemoveCustom: ((Int) -> Void)? = nil
    /// The draft and row a reading pass opens in place, set by the body for that pass.
    var inlineContextDraft: PersonDetailsDraft? = nil
    var inlineContextField: PersonDetailsField? = nil

    @FocusState private var rowFocus: PersonDetailsField?
    @State private var timezoneAnchor = TranscriberMenuAnchorModel()

    var body: some View {
        Group {
            if !available {
                unavailable
            } else if editing, let draft, editMode == .full {
                editor(draft)
            } else if let details {
                // The closed rows and the one opened in place are one tree, so a row keeps
                // its identity while another opens and can take the keyboard back.
                openedReader(details)
            } else if editing, let draft {
                editor(draft)
            } else {
                ProgressView().transcriberSpinner().accessibilityLabel(PeopleCopy.DetailsTab.loading)
            }
        }
        .onChange(of: rowFocus) { _, row in onRowFocus(row != nil) }
        .onDisappear { onRowFocus(false) }
    }

    /// The reading pass, with one row opened in place when the host asks for it.
    private func openedReader(_ details: PersonDetails) -> some View {
        var reading = self
        if editing, let draft, case .inline(let field) = editMode {
            reading.inlineContextDraft = draft
            reading.inlineContextField = field
        }
        return reading.reader(details)
    }

    // MARK: Read

    private var unavailable: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            Text(PersonDetailsLogic.unavailableLine)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textRow)
                .fixedSize(horizontal: false, vertical: true)
            storageText
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func reader(_ details: PersonDetails) -> some View {
        func said(_ label: String, _ value: String?) -> String {
            PeopleCopy.DetailsTab.said(label, value)
        }
        let locationParts = PersonDetailsLogic.locationParts(details, now: now)
        let ageParts = PersonDetailsLogic.ageParts(details, today: now)
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            group(PeopleCopy.DetailsTab.work, groupKind: .work) {
                readRow(PeopleCopy.DetailsTab.jobTitle,
                        said(PeopleCopy.DetailsTab.jobTitle, details.jobTitle), field: .jobTitle) {
                    valueText(details.jobTitle, field: .jobTitle)
                }
                readRow(PeopleCopy.DetailsTab.company, said(PeopleCopy.DetailsTab.company, details.company),
                        field: .company) {
                    valueText(details.company, field: .company)
                }
                readRow(PeopleCopy.DetailsTab.department, said(PeopleCopy.DetailsTab.department, details.department),
                        field: .department) {
                    valueText(details.department, field: .department)
                }
                readRow(PeopleCopy.DetailsTab.worksWithYouSince,
                        said(PeopleCopy.DetailsTab.worksWithYouSince, PersonDetailsLogic.sinceLabel(details)),
                        field: .since) {
                    valueText(PersonDetailsLogic.sinceLabel(details), field: .since)
                }
                customReadRows(in: .work, details: details)
                newCustomInlineRow(in: .work, details: details)
            }
            group(PeopleCopy.DetailsTab.personal, groupKind: .personal, showsDividerTop: true) {
                readRow(PeopleCopy.DetailsTab.location,
                        said(PeopleCopy.DetailsTab.location, locationParts.map { "\($0.main) \($0.rest ?? "")" }),
                        field: .location) {
                    partsRow(locationParts)
                }
                readRow(PeopleCopy.DetailsTab.age,
                        said(PeopleCopy.DetailsTab.age, ageParts.map { "\($0.main) \($0.rest ?? "")" }),
                        field: .age) {
                    partsRow(ageParts)
                }
                readRow(PeopleCopy.DetailsTab.gender, said(PeopleCopy.DetailsTab.gender, details.gender),
                        field: .gender) {
                    valueText(details.gender, field: .gender)
                }
                readRow(PeopleCopy.DetailsTab.pronouns, said(PeopleCopy.DetailsTab.pronouns, details.pronouns),
                        field: .pronouns) {
                    valueText(details.pronouns, field: .pronouns)
                }
                readRow(PeopleCopy.DetailsTab.languages, said(PeopleCopy.DetailsTab.languages, details.languages),
                        field: .languages) {
                    valueText(details.languages, field: .languages)
                }
                customReadRows(in: .personal, details: details)
                newCustomInlineRow(in: .personal, details: details)
            }
            group(PeopleCopy.DetailsTab.contact, groupKind: .contact, showsDividerTop: true) {
                readRow(PeopleCopy.DetailsTab.email, said(PeopleCopy.DetailsTab.email, details.email),
                        field: .email) { valueText(details.email, field: .email) }
                readRow(PeopleCopy.DetailsTab.phone, said(PeopleCopy.DetailsTab.phone, details.phone),
                        field: .phone) { valueText(details.phone, field: .phone) }
                customReadRows(in: .contact, details: details)
                newCustomInlineRow(in: .contact, details: details)
            }
            Text(PersonDetailsLogic.privacyLine)
                .font(TranscriberTheme.metadata())
                .foregroundStyle(TranscriberTheme.textRow)
                .fixedSize(horizontal: false, vertical: true)
            storageText
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// One titled group of read rows, ending in its Add field row. The rows bleed a step
    /// into the pane padding on each side, so a row plate covers the panel width while its
    /// label stands where the form labels stand.
    private func group(_ title: String, groupKind: PersonDetailsGroup, showsDividerTop: Bool = false,
                       @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
            if showsDividerTop {
                TranscriberDivider()
                    .padding(.bottom, TranscriberTheme.spacing8)
            }
            TranscriberListSectionHeader(title: title, style: .quiet, horizontalInset: 0)
            VStack(alignment: .leading, spacing: 0) {
                content()
                readAddFieldRow(groupKind)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// The stored own fields of one group, each with its trash on hover. A field opened
    /// in place stands as its editor in its group, where it was added.
    @ViewBuilder
    private func customReadRows(in groupKind: PersonDetailsGroup, details: PersonDetails) -> some View {
        ForEach(Array(details.customFields.enumerated()).filter {
            PersonDetailsGroup(stored: $0.element.group) == groupKind
        }, id: \.offset) { index, field in
            if let draft = inlineContextDraft, inlineContextField == resolvedCustomField(index, draft: draft) {
                inlineEditorRow(.customIndex(index), draft: draft)
            } else {
                PersonDetailsCustomReadRow(
                    label: field.label, value: field.value,
                    spoken: PeopleCopy.DetailsTab.said(field.label, field.value),
                    forcesHover: pictureHoveredCustomIndex == index,
                    onPress: { onBeginEdit(.customIndex(index)) },
                    onRemove: onRemoveCustom.map { remove in { remove(index) } })
                    .focused($rowFocus, equals: .customIndex(index))
                    .onAppear { returnKeyboard(to: .customIndex(index)) }
            }
        }
    }

    /// The new own field a press on Add field opened, standing in the group it was added to.
    @ViewBuilder
    private func newCustomInlineRow(in groupKind: PersonDetailsGroup, details: PersonDetails) -> some View {
        if let draft = inlineContextDraft, case .custom(let id) = inlineContextField,
           let custom = draft.customFields.first(where: { $0.id == id }),
           custom.group == groupKind,
           draft.customFields.firstIndex(where: { $0.id == id }) ?? 0 >= details.customFields.count {
            inlineEditorRow(.custom(id), draft: draft)
        }
    }

    /// The draft field a stored own field stands as, by its place in the stored list.
    private func resolvedCustomField(_ index: Int, draft: PersonDetailsDraft) -> PersonDetailsField? {
        guard draft.customFields.indices.contains(index) else { return nil }
        return .custom(draft.customFields[index].id)
    }

    /// One row opened in place: its field, and Cancel and Save under it.
    private func inlineEditorRow(_ field: PersonDetailsField, draft: PersonDetailsDraft) -> some View {
        PersonDetailsEditor(
            draft: liveBinding(draft),
            departments: departments,
            now: now,
            pendingFocusField: pendingFocusField,
            pendingFocusToken: pendingFocusToken,
            onAddField: onAddField,
            onlyField: field,
            saveReady: saveReady,
            onSubmitRow: onSubmitRow ?? onSave,
            onSave: onSave,
            onCancel: onCancel)
    }

    /// The draft as a binding that answers with the last words written through it. The form
    /// often writes twice in one step, a value and then its cleared reason, before the page has
    /// redrawn, and a second write made from the drawn words would put the old value back.
    private func liveBinding(_ draft: PersonDetailsDraft) -> Binding<PersonDetailsDraft> {
        let latest = PersonDetailsDraftBox(draft)
        return Binding(get: { latest.draft }, set: { next in
            latest.draft = next
            onDraftChange(next)
        })
    }

    /// The row that adds an own field to one group. A press opens the form with a new field
    /// in that group and the keyboard in it.
    private func readAddFieldRow(_ groupKind: PersonDetailsGroup) -> some View {
        Button { onAddField(groupKind) } label: {
            HStack(spacing: TranscriberTheme.spacing4) {
                TranscriberIcon(.plus, size: TranscriberTheme.glyphSmall)
                    .accessibilityHidden(true)
                Text(PeopleCopy.addField)
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                Spacer(minLength: 0)
            }
            .padding(.leading, PersonDetailsMetrics.labelInset + TranscriberTheme.spacing12)
            .padding(.trailing, TranscriberTheme.spacing12)
            .frame(maxWidth: .infinity, minHeight: PersonDetailsMetrics.rowHeight, alignment: .leading)
            .contentShape(Rectangle())
            .modifier(SidebarRowFeedback(isSelected: false))
        }
        .buttonStyle(.transcriberPlain)
        .padding(.horizontal, -TranscriberTheme.spacing12)
        .accessibilityLabel(PeopleCopy.addField)
    }

    /// One read row as one button over the panel width: the label whole on one line in its
    /// column, and the value beside it wrapping freely, so a wrapping value makes its row
    /// taller than the step. A press opens the form on this field. VoiceOver reads the row
    /// as the words handed in, with an empty field as not set.
    private func readRow(_ label: String, _ spoken: String, field: PersonDetailsField,
                         @ViewBuilder value: () -> some View) -> some View {
        Group {
            if inlineContextField == field, let draft = inlineContextDraft {
                inlineEditorRow(field, draft: draft)
            } else {
                readRowButton(label, spoken, field: field, value: value)
            }
        }
    }

    private func readRowButton(_ label: String, _ spoken: String, field: PersonDetailsField,
                               @ViewBuilder value: () -> some View) -> some View {
        Button { onBeginEdit(field) } label: {
            HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                Text(label)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .frame(width: PersonDetailsMetrics.labelWidth, alignment: .leading)
                    .transcriberCut(label)
                    .transcriberHelp(label)
                value()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.leading, PersonDetailsMetrics.labelInset + TranscriberTheme.spacing12)
            .padding(.trailing, TranscriberTheme.spacing12)
            .frame(minHeight: PersonDetailsMetrics.rowHeight)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
            .modifier(SidebarRowFeedback(isSelected: false))
        }
        .buttonStyle(.transcriberPlain)
        .padding(.horizontal, -TranscriberTheme.spacing12)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(spoken)
        .accessibilityHint(PeopleCopy.DetailsTab.editDetails)
        .focused($rowFocus, equals: field)
        .onKeyPress(keys: [.return, .space]) { _ in
            onBeginEdit(field)
            return .handled
        }
        .onAppear { returnKeyboard(to: field) }
    }

    /// Gives a row its keyboard back once it stands again, one turn after it appears, which is
    /// when a focus binding first reaches a new button.
    private func returnKeyboard(to field: PersonDetailsField) {
        guard returnFocusField == field else { return }
        DispatchQueue.main.async { rowFocus = field }
    }

    @ViewBuilder
    private func valueText(_ value: String?, field: PersonDetailsField) -> some View {
        if let value, !value.isEmpty {
            if field == .email {
                // An address has no spaces to wrap at, so it stands on one line and a cut
                // falls in its middle, with the whole address in its tooltip.
                Text(value)
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(value, truncation: .middle)
                    .transcriberHelp(value)
                    .textSelection(.enabled)
            } else {
                Text(value)
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
        } else {
            addWord
        }
    }

    @ViewBuilder
    private func partsRow(_ parts: (main: String, rest: String?)?) -> some View {
        if let parts {
            // The value as one plain text, so a long value wraps inside a narrow row as
            // a long plain value does; the styled runs keep one line at that width and
            // leave the row instead.
            Text(String(PersonDetailsLogic.partsText(main: parts.main, rest: parts.rest).characters))
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
        } else {
            addWord
        }
    }

    /// The word an empty value reads as. The row button around it opens the form on the field.
    private var addWord: some View {
        Text(PeopleCopy.add)
            .font(TranscriberTheme.caption())
            .foregroundStyle(TranscriberTheme.textPrimary)
    }

    private var storageText: some View {
        Text(PersonDetailsLogic.storageLine)
            .font(TranscriberTheme.metadata())
            .foregroundStyle(TranscriberTheme.textRow)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Edit

    private func editor(_ draft: PersonDetailsDraft) -> some View {
        PersonDetailsEditor(
            draft: liveBinding(draft),
            departments: departments,
            now: now,
            pendingFocusField: pendingFocusField,
            pendingFocusToken: pendingFocusToken,
            onAddField: onAddField,
            onlyField: nil,
            saveReady: saveReady,
            onSave: onSave,
            onCancel: onCancel,
            pendingRemovalCustomID: pendingRemovalCustomID,
            initialRemovedCustom: initialRemovedCustom,
            initialRemovedIndex: initialRemovedIndex,
            pictureAsk: pictureAsk)
    }
}

/// Holds the words of one drawn pass, so a second write in it starts from the first.
private final class PersonDetailsDraftBox {
    var draft: PersonDetailsDraft
    init(_ draft: PersonDetailsDraft) { self.draft = draft }
}

/// One stored own field at rest: its label and value as one button, and its trash on hover,
/// which asks before the filled field goes. A press on the row opens the field in place.
private struct PersonDetailsCustomReadRow: View {
    let label: String
    let value: String
    let spoken: String
    var forcesHover = false
    let onPress: () -> Void
    var onRemove: (() -> Void)? = nil

    @State private var isHovered = false

    private var showsTrash: Bool { isHovered || forcesHover }

    var body: some View {
        HStack(spacing: TranscriberTheme.spacing4) {
            Button(action: onPress) {
                HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                    Text(label)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .frame(width: PersonDetailsMetrics.labelWidth, alignment: .leading)
                        .transcriberCut(label)
                        .transcriberHelp(label)
                    Text(value)
                        .font(TranscriberTheme.captionMedium())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .textSelection(.enabled)
                }
                .padding(.leading, PersonDetailsMetrics.labelInset + TranscriberTheme.spacing12)
                .padding(.trailing, TranscriberTheme.spacing4)
                .frame(minHeight: PersonDetailsMetrics.rowHeight)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.transcriberPlain)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(spoken)
            .accessibilityHint(PeopleCopy.DetailsTab.editDetails)
            if let onRemove {
                Button(action: onRemove) {
                    TranscriberIcon(.trash, size: TranscriberTheme.glyphSmall)
                }
                .buttonStyle(.transcriberIcon(size: .compact))
                .opacity(showsTrash ? 1 : 0)
                .allowsHitTesting(showsTrash)
                .padding(.trailing, TranscriberTheme.spacing12)
                .transcriberHelp(PeopleCopy.DetailsTab.removeField)
                .accessibilityLabel(PeopleCopy.DetailsTab.removeFieldLabel(label))
            }
        }
        .modifier(SidebarRowFeedback(isSelected: false, forcesHover: forcesHover))
        .padding(.horizontal, -TranscriberTheme.spacing12)
        .onHover { isHovered = $0 }
        .onKeyPress(keys: [.return, .space]) { _ in
            onPress()
            return .handled
        }
    }
}

// MARK: - 5. EDITOR
/// The edit form of the Details tab: the three groups in the same places, each row its quiet
/// label and beside it the input in the shared field look. The focus ring and the edge of a
/// refused value stand on the input alone, with the reason under it. In the
/// whole form Save and Cancel stand in the panel head, so they stay in sight while the rows
/// scroll. With one field opened in place it stands alone with Cancel and Save under it.
private struct PersonDetailsEditor: View {
    @Binding var draft: PersonDetailsDraft
    let departments: [String]
    var now = Date()
    var pendingFocusField: PersonDetailsField? = nil
    var pendingFocusToken = 0
    let onAddField: (PersonDetailsGroup) -> Void
    /// The one field opened in place, or nil for the whole form.
    var onlyField: PersonDetailsField? = nil
    var saveReady = true
    var onSubmitRow: () -> Void = {}
    var onSave: () -> Void = {}
    var onCancel: () -> Void = {}
    var pendingRemovalCustomID: UUID? = nil
    var initialRemovedCustom: PersonDetailsDraft.Custom? = nil
    var initialRemovedIndex = 0
    /// Holds the removal question in the form for a picture.
    var pictureAsk = false

    @FocusState private var focus: PersonDetailsField?
    /// The value half of an own field, kept apart from its name half so the keyboard and the
    /// focus ring stand on the one field being typed in.
    @FocusState private var customValueFocus: PersonDetailsField?
    @State private var anchorModel = TranscriberMenuAnchorModel()
    @State private var appliedToken = -1
    /// The text field whose cursor goes to the end once it holds the keyboard.
    @State private var endCursorField: PersonDetailsField?
    /// Names the window the form stands in.
    @State private var windowModel = TranscriberMenuAnchorModel()
    @State private var openMenuField: PersonDetailsField?
    /// The filled own field whose removal waits for its answer.
    @State private var pendingRemoval: PersonDetailsDraft.Custom?
    /// The own field last removed in this form, with its place, for its undo line.
    @State private var removedField: (field: PersonDetailsDraft.Custom, index: Int)?
    @State private var appliedRemovalID: UUID?
    @State private var formWidth: CGFloat = 0

    private var stacksLabels: Bool {
        PersonDetailsLogic.stacksLabels(formWidth: formWidth, factor: TranscriberTheme.zoom.factor,
                                        gap: TranscriberTheme.spacing8)
    }

    var body: some View {
        Group {
            if let onlyField {
                inlineBody(onlyField)
            } else {
                fullBody
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { formWidth = $0 }
        .transcriberMenuAnchor(windowModel)
        .onChange(of: pendingFocusToken) { _, _ in applyPendingFocus() }
        .onChange(of: focus) { _, field in moveCursorToEnd(field) }
        .onChange(of: customValueFocus) { _, field in moveCursorToEnd(field) }
        .onAppear { applyPendingFocus(); applyInitialRemoval() }
        .onChange(of: pendingRemovalCustomID) { _, _ in applyInitialRemoval() }
        .transcriberDeleteDialog(
            isPresented: Binding(get: { pendingRemoval != nil }, set: { if !$0 { pendingRemoval = nil } }),
            title: PeopleCopy.DetailsTab.removeFieldQuestion(pendingRemoval.map(removedName) ?? ""),
            cancel: PeopleCopy.DetailsTab.keepField,
            confirm: PeopleCopy.DetailsTab.removeField
        ) {
            if let pendingRemoval { removeCustom(pendingRemoval) }
        }
    }

    /// The whole form: every field at once, in the plain groups of the reading tab.
    private var fullBody: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            if let refusal = draft.errors[PersonDetailsField.save.errorKey] {
                PeopleErrorLine(message: refusal)
            }
            if pictureAsk, let pendingRemoval {
                TranscriberNotice(
                    style: .neutral,
                    message: PeopleCopy.DetailsTab.removeFieldQuestion(removedName(pendingRemoval)),
                    actionTitle: PeopleCopy.DetailsTab.keepField,
                    action: { self.pendingRemoval = nil },
                    secondaryActionTitle: PeopleCopy.DetailsTab.removeField,
                    secondaryAction: {
                        removeCustom(pendingRemoval)
                        self.pendingRemoval = nil
                    },
                    secondaryIsDestructive: true)
            }
            plainGroup(PeopleCopy.DetailsTab.work) {
                row(PeopleCopy.DetailsTab.jobTitle, .jobTitle) { fieldEditor(.jobTitle) }
                row(PeopleCopy.DetailsTab.company, .company) { fieldEditor(.company) }
                row(PeopleCopy.DetailsTab.department, .department) { fieldEditor(.department) }
                row(PeopleCopy.DetailsTab.worksWithYouSince, .since) { fieldEditor(.since) }
                customRows(in: .work)
                removedUndoRow(in: .work)
                addFieldRow(in: .work)
            }
            plainGroup(PeopleCopy.DetailsTab.personal, showsDividerTop: true) {
                row(PeopleCopy.DetailsTab.location, .location) { fieldEditor(.location) }
                row(PeopleCopy.DetailsTab.age, .age) { fieldEditor(.age) }
                row(PeopleCopy.DetailsTab.gender, .gender) { fieldEditor(.gender) }
                row(PeopleCopy.DetailsTab.pronouns, .pronouns) { fieldEditor(.pronouns) }
                row(PeopleCopy.DetailsTab.languages, .languages) { fieldEditor(.languages) }
                customRows(in: .personal)
                removedUndoRow(in: .personal)
                addFieldRow(in: .personal)
            }
            plainGroup(PeopleCopy.DetailsTab.contact, showsDividerTop: true) {
                row(PeopleCopy.DetailsTab.email, .email) { fieldEditor(.email) }
                row(PeopleCopy.DetailsTab.phone, .phone) { fieldEditor(.phone) }
                customRows(in: .contact)
                removedUndoRow(in: .contact)
                addFieldRow(in: .contact)
            }
        }
    }

    /// One field opened in place: its row alone, with Cancel and Save under it.
    @ViewBuilder
    private func inlineBody(_ field: PersonDetailsField) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            if let refusal = draft.errors[PersonDetailsField.save.errorKey] {
                PeopleErrorLine(message: refusal)
            }
            switch field {
            case .custom(let id):
                if let custom = draft.customFields.first(where: { $0.id == id }) {
                    inlineCustomEditor(custom, showsRemove: false)
                }
            case .customIndex(let index):
                if draft.customFields.indices.contains(index) {
                    inlineCustomEditor(draft.customFields[index], showsRemove: true)
                }
            default:
                row(fieldLabel(field), field) { fieldEditor(field) }
            }
            if let removed = removedField {
                removedUndoRow(in: removed.field.group)
            }
            inlineButtonsRow
        }
    }

    private func fieldLabel(_ field: PersonDetailsField) -> String {
        switch field {
        case .jobTitle: return PeopleCopy.DetailsTab.jobTitle
        case .company: return PeopleCopy.DetailsTab.company
        case .department: return PeopleCopy.DetailsTab.department
        case .since: return PeopleCopy.DetailsTab.worksWithYouSince
        case .location: return PeopleCopy.DetailsTab.location
        case .timeZone: return PeopleCopy.DetailsTab.timeZone
        case .age: return PeopleCopy.DetailsTab.age
        case .gender: return PeopleCopy.DetailsTab.gender
        case .pronouns: return PeopleCopy.DetailsTab.pronouns
        case .languages: return PeopleCopy.DetailsTab.languages
        case .email: return PeopleCopy.DetailsTab.email
        case .phone: return PeopleCopy.DetailsTab.phone
        case .custom, .customIndex, .save: return ""
        }
    }

    /// One fixed field with its type taken off. The form draws eleven of them, and with every
    /// type written out the form is too deep for a release build, which then stops.
    private func fieldEditor(_ field: PersonDetailsField) -> AnyView {
        AnyView(fieldInput(field))
    }

    /// The words of one fixed field, as the whole form and one opened row both draw them.
    @ViewBuilder
    private func fieldInput(_ field: PersonDetailsField) -> some View {
        switch field {
        case .jobTitle:
            textField(.jobTitle, PeopleCopy.DetailsTab.jobTitle, \.jobTitle)
        case .company:
            textField(.company, PeopleCopy.DetailsTab.company, \.company)
        case .department:
            textField(.department, PeopleCopy.DetailsTab.department, \.department, accessory: AnyView(
                caretMenu("people-details-department", PeopleCopy.DetailsTab.departmentChoices,
                          sections: departmentSections,
                          onOpen: {
                              openMenuField = .department
                              focus = .department
                          },
                          onClose: { openMenuField = nil })))
        case .since:
            sinceMenu
        case .location:
            textField(.location, PeopleCopy.DetailsTab.location, \.location, accessory: AnyView(
                caretMenu("people-details-timezone", PeopleCopy.DetailsTab.timeZone,
                          sections: timeZoneSections,
                          placeholder: PeopleCopy.DetailsTab.searchTimeZones,
                          onOpen: {
                              openMenuField = .location
                              focus = .location
                          },
                          onClose: { openMenuField = nil })))
        case .age:
            textField(.age, PeopleCopy.DetailsTab.age, \.ageText, accessory: AnyView(calendarButton))
        case .gender:
            textField(.gender, PeopleCopy.DetailsTab.gender, \.gender, accessory: AnyView(
                caretMenu("people-details-gender", PeopleCopy.DetailsTab.gender, sections: genderSections,
                          onOpen: {
                              draft.clearError(.gender)
                              openMenuField = .gender
                          },
                          onClose: { openMenuField = nil })))
        case .pronouns:
            textField(.pronouns, PeopleCopy.DetailsTab.pronouns, \.pronouns, accessory: AnyView(
                caretMenu("people-details-pronouns", PeopleCopy.DetailsTab.pronouns,
                          sections: pronounsSections,
                          onOpen: {
                              draft.clearError(.pronouns)
                              openMenuField = .pronouns
                          },
                          onClose: { openMenuField = nil })))
        case .languages:
            languagesMenu
        case .email:
            textField(.email, PeopleCopy.DetailsTab.email, \.email)
        case .phone:
            textField(.phone, PeopleCopy.DetailsTab.phone, \.phone)
        case .timeZone, .custom, .customIndex, .save:
            EmptyView()
        }
    }

    /// Cancel and Save under a row opened in place, standing once for that row.
    private var inlineButtonsRow: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            Spacer(minLength: 0)
            Button(action: onCancel) {
                TranscriberButtonLabel(PeopleCopy.cancel)
            }
            .buttonStyle(.transcriber(.secondary, size: .compact))
            .fixedSize(horizontal: true, vertical: false)
            .transcriberHelp(PeopleCopy.cancel)
            Button(action: onSave) {
                TranscriberButtonLabel(PeopleCopy.save)
            }
            .buttonStyle(.transcriber(.secondary, size: .compact))
            .fixedSize(horizontal: true, vertical: false)
            .disabled(!saveReady)
            .transcriberHelp(PeopleCopy.save)
        }
    }

    /// An own field opened in place: its name and value under their captions, and its
    /// remove cross for a field that already stands.
    @ViewBuilder
    private func inlineCustomEditor(_ custom: PersonDetailsDraft.Custom, showsRemove: Bool) -> some View {
        let field = PersonDetailsField.custom(custom.id)
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            // The fields stand under their names, so the cross lines up with them from the foot.
            HStack(alignment: .bottom, spacing: TranscriberTheme.spacing8) {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                    Text(PeopleCopy.DetailsTab.fieldLabel)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .transcriberCut(PeopleCopy.DetailsTab.fieldLabel)
                    TextField("", text: customBinding(custom.id, \.label))
                        .textFieldStyle(.plain)
                        .font(TranscriberTheme.caption())
                        .focused($focus, equals: field)
                        .onSubmit { takeValue(of: field) }
                        .transcriberField(PeopleCopy.DetailsTab.label, value: custom.label,
                                          isFocused: focus == field, isInvalid: false,
                                          font: TranscriberTheme.caption(),
                                          accessibilityLabel: PeopleCopy.DetailsTab.fieldLabel, chrome: .boxed)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                    Text(PeopleCopy.DetailsTab.value)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .transcriberCut(PeopleCopy.DetailsTab.value)
                    TextField("", text: customBinding(custom.id, \.value))
                        .textFieldStyle(.plain)
                        .font(TranscriberTheme.caption())
                        .focused($customValueFocus, equals: field)
                        .onSubmit(onSubmitRow)
                        .transcriberField(PeopleCopy.DetailsTab.value, value: custom.value,
                                          isFocused: customValueFocus == field,
                                          isInvalid: draft.errors[field.errorKey] != nil,
                                          font: TranscriberTheme.caption(),
                                          accessibilityLabel: PeopleCopy.DetailsTab.fieldValue(label: custom.label),
                                          chrome: .boxed)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if showsRemove {
                    Button {
                        let filled = !custom.label.trimmingCharacters(in: .whitespaces).isEmpty
                            || !custom.value.trimmingCharacters(in: .whitespaces).isEmpty
                        if filled {
                            pendingRemoval = custom
                        } else {
                            removeCustom(custom)
                        }
                    } label: {
                        TranscriberIcon(.x, size: TranscriberTheme.glyphSmall)
                    }
                    .buttonStyle(.transcriberIcon(size: .regular))
                    .transcriberHelp(PeopleCopy.DetailsTab.removeField)
                    .accessibilityLabel(PeopleCopy.DetailsTab.removeFieldLabel(removedName(custom)))
                }
            }
            if let message = draft.errors[field.errorKey] {
                PeopleErrorLine(message: message)
            }
        }
        // The pair stands clear of the row above it and ends on the edge the reading rows
        // end on, so the opened field reads as part of the same list instead of a block
        // pressed against the row over it.
        .padding(.top, TranscriberTheme.spacing8)
    }

    /// Takes a removal a reading row asked for, and a removed field a picture holds, once each.
    private func applyInitialRemoval() {
        if removedField == nil, let initialRemovedCustom {
            removedField = (initialRemovedCustom, initialRemovedIndex)
        }
        guard let id = pendingRemovalCustomID, appliedRemovalID != id,
              let custom = draft.customFields.first(where: { $0.id == id }) else { return }
        appliedRemovalID = id
        let filled = !custom.label.trimmingCharacters(in: .whitespaces).isEmpty
            || !custom.value.trimmingCharacters(in: .whitespaces).isEmpty
        if filled {
            pendingRemoval = custom
        } else {
            removeCustom(custom)
        }
    }

    /// The name a removed own field is asked and undone by: its label, or the new field words.
    private func removedName(_ custom: PersonDetailsDraft.Custom) -> String {
        custom.label.isEmpty ? PeopleCopy.DetailsTab.newField : custom.label
    }

    /// The own fields of one group, in their order in the draft.
    @ViewBuilder
    private func customRows(in group: PersonDetailsGroup) -> some View {
        ForEach(Array(draft.customFields.enumerated()).filter { $0.element.group == group },
                id: \.element.id) { index, custom in
            customRow(index: index, custom: custom)
        }
    }

    /// The undo line of the field last removed from one group, standing until the form closes.
    @ViewBuilder
    private func removedUndoRow(in group: PersonDetailsGroup) -> some View {
        if let removed = removedField, removed.field.group == group {
            HStack(spacing: TranscriberTheme.spacing8) {
                Text(PeopleCopy.DetailsTab.removedField(removedName(removed.field)))
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textRow)
                    .transcriberCut(PeopleCopy.DetailsTab.removedField(removedName(removed.field)))
                Spacer(minLength: 0)
                Button(action: undoRemoval) {
                    Text(PeopleCopy.DetailsTab.undoRemove)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .transcriberCut(PeopleCopy.DetailsTab.undoRemove)
                }
                .buttonStyle(.transcriber(.quiet, size: .compact))
                .accessibilityLabel(PeopleCopy.DetailsTab.undoRemove)
            }
            .padding(.leading, PersonDetailsMetrics.labelInset)
            .padding(.trailing, PersonDetailsMetrics.labelInset)
            .frame(minHeight: PersonDetailsMetrics.rowHeight)
        }
    }

    /// Removes one own field from the draft and keeps it for its undo line.
    private func removeCustom(_ custom: PersonDetailsDraft.Custom) {
        guard let index = draft.customFields.firstIndex(where: { $0.id == custom.id }) else { return }
        removedField = (draft.customFields[index], index)
        draft.customFields.remove(at: index)
        draft.clearError(.custom(custom.id))
    }

    /// Puts the last removed own field back at its place.
    private func undoRemoval() {
        guard let removed = removedField else { return }
        let at = min(removed.index, draft.customFields.count)
        draft.customFields.insert(removed.field, at: at)
        removedField = nil
    }

    /// Hands the keyboard to the asked field. A field takes a focus request only once it
    /// stands in the window, which is after the appearance that asks for it, so the request
    /// waits one turn of the main queue. A field that is only a menu opens its menu instead.
    private func applyPendingFocus() {
        guard pendingFocusToken != appliedToken else { return }
        appliedToken = pendingFocusToken
        guard let field = pendingFocusField else { return }
        DispatchQueue.main.async {
            switch field {
            case .since: openMenu("people-details-since")
            case .languages: openMenu("people-details-languages")
            case .custom(let id):
                // A named own field is opened for its value, a new one for its name.
                if draft.customFields.first(where: { $0.id == id })?.label.isEmpty == false {
                    takeValue(of: field)
                } else {
                    endCursorField = field
                    focus = field
                }
            default:
                endCursorField = field
                focus = field
            }
        }
    }

    private func takeValue(of field: PersonDetailsField) {
        endCursorField = field
        customValueFocus = field
    }

    private func openMenu(_ itemID: String) {
        TranscriberMenuTriggerRegistry.shared.open(matching: { $0 == itemID }, in: windowModel.window)
    }

    private func moveCursorToEnd(_ field: PersonDetailsField?) {
        guard let field, endCursorField == field else { return }
        endCursorField = nil
        transcriberMoveCursorToEnd(in: windowModel.window)
    }

    // MARK: Rows and fields

    private func plainGroup(_ title: String, showsDividerTop: Bool = false,
                            @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
            if showsDividerTop {
                TranscriberDivider()
                    .padding(.bottom, TranscriberTheme.spacing8)
            }
            TranscriberListSectionHeader(title: title, style: .quiet, horizontalInset: 0)
            VStack(alignment: .leading, spacing: 0) { content() }
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func row(_ label: String, _ field: PersonDetailsField,
                     @ViewBuilder editor: () -> some View) -> some View {
        // A layout that changes its shape keeps the input it holds, so the keyboard stays in it.
        let shape = stacksLabels
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: TranscriberTheme.spacing2))
            : AnyLayout(HStackLayout(alignment: .center, spacing: TranscriberTheme.spacing8))
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
            shape {
                Text(label)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .frame(width: stacksLabels ? nil : PersonDetailsMetrics.labelWidth, alignment: .leading)
                    .padding(.leading, PersonDetailsMetrics.labelInset)
                    .transcriberCut(label)
                    .transcriberHelp(label)
                editor()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(minHeight: PersonDetailsMetrics.rowHeight)
            .padding(.vertical, stacksLabels ? TranscriberTheme.spacing4 : 0)
            if let message = draft.errors[field.errorKey] {
                PeopleErrorLine(message: message)
                    .padding(.leading, stacksLabels ? 0 : PersonDetailsMetrics.valueColumn)
            }
        }
    }

    /// The hint of an empty input: the word the closed row reads while the form stands at
    /// rest, and the name of the field once it is the one being filled.
    private func hint(_ field: PersonDetailsField, _ label: String) -> String {
        onlyField != nil || focus == field || openMenuField == field ? label : PeopleCopy.add
    }

    private func textBinding(_ field: PersonDetailsField,
                             _ keyPath: WritableKeyPath<PersonDetailsDraft, String>) -> Binding<String> {
        let binding = $draft
        return Binding(
            get: { binding.wrappedValue[keyPath: keyPath] },
            set: { value in
                binding.wrappedValue[keyPath: keyPath] = value
                binding.wrappedValue.clearError(field)
            })
    }

    /// One input in the shared field look. A choice or calendar button stands inside its
    /// edge, so the ring goes round the whole input.
    private func textField(_ field: PersonDetailsField, _ label: String,
                           _ keyPath: WritableKeyPath<PersonDetailsDraft, String>,
                           accessory: AnyView? = nil) -> some View {
        TextField("", text: textBinding(field, keyPath))
            .textFieldStyle(.plain)
            .font(TranscriberTheme.caption())
            .focused($focus, equals: field)
            .onSubmit { if onlyField != nil { onSubmitRow() } }
            .transcriberPickerField(hint(field, label), value: draft[keyPath: keyPath], isFocused: focus == field,
                                    isInvalid: draft.errors[field.errorKey] != nil, trailingAccessory: accessory,
                                    font: TranscriberTheme.caption(), accessibilityLabel: label)
    }

    /// The row that adds an own field to one group. A press adds the field in that group and
    /// puts the keyboard in its label.
    private func addFieldRow(in group: PersonDetailsGroup) -> some View {
        Button { onAddField(group) } label: {
            HStack(spacing: TranscriberTheme.spacing4) {
                TranscriberIcon(.plus, size: TranscriberTheme.glyphSmall)
                    .accessibilityHidden(true)
                Text(PeopleCopy.addField)
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                Spacer(minLength: 0)
            }
            .padding(.leading, PersonDetailsMetrics.labelInset)
            .frame(maxWidth: .infinity, minHeight: PersonDetailsMetrics.rowHeight, alignment: .leading)
            .contentShape(Rectangle())
            .modifier(SidebarRowFeedback(isSelected: false))
        }
        .buttonStyle(.transcriberPlain)
        .accessibilityLabel(PeopleCopy.addField)
    }

    private func customRow(index: Int, custom: PersonDetailsDraft.Custom) -> some View {
        let field = PersonDetailsField.custom(custom.id)
        let shape = stacksLabels
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: TranscriberTheme.spacing4))
            : AnyLayout(HStackLayout(alignment: .center, spacing: TranscriberTheme.spacing8))
        return shape {
            TextField("", text: customBinding(custom.id, \.label))
                .textFieldStyle(.plain)
                .font(TranscriberTheme.caption())
                .focused($focus, equals: field)
                .onSubmit { takeValue(of: field) }
                .transcriberField(PeopleCopy.DetailsTab.label, value: custom.label, isFocused: focus == field,
                                  isInvalid: false, font: TranscriberTheme.caption(),
                                  accessibilityLabel: PeopleCopy.DetailsTab.fieldLabel)
                .frame(width: stacksLabels ? nil : PersonDetailsMetrics.labelWidth)
                .padding(.leading, PersonDetailsMetrics.labelInset)
            HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                TextField("", text: customBinding(custom.id, \.value))
                    .textFieldStyle(.plain)
                    .font(TranscriberTheme.caption())
                    .focused($customValueFocus, equals: field)
                    .transcriberField(PeopleCopy.DetailsTab.value, value: custom.value,
                                      isFocused: customValueFocus == field,
                                      isInvalid: draft.errors[field.errorKey] != nil, font: TranscriberTheme.caption(),
                                      accessibilityLabel: PeopleCopy.DetailsTab.fieldValue(
                                        label: custom.label.isEmpty ? PeopleCopy.DetailsTab.newField : custom.label))
                    .frame(maxWidth: .infinity)
                Button {
                    // A filled field asks first. An empty one goes at once, and its undo line
                    // stands in the group either way.
                    let filled = !custom.label.trimmingCharacters(in: .whitespaces).isEmpty
                        || !custom.value.trimmingCharacters(in: .whitespaces).isEmpty
                    if filled {
                        pendingRemoval = custom
                    } else {
                        removeCustom(custom)
                    }
                } label: {
                    TranscriberIcon(.x, size: TranscriberTheme.glyphSmall)
                }
                .buttonStyle(.transcriberIcon(size: .regular))
                .padding(.trailing, PersonDetailsMetrics.labelInset)
                .transcriberHelp(PeopleCopy.DetailsTab.removeField)
                .accessibilityLabel(PeopleCopy.DetailsTab.removeFieldLabel(
                    custom.label.isEmpty ? PeopleCopy.DetailsTab.newField : custom.label))
            }
        }
        .frame(minHeight: PersonDetailsMetrics.rowHeight)
        .padding(.vertical, stacksLabels ? TranscriberTheme.spacing4 : 0)
    }

    private func customBinding(_ id: UUID,
                               _ keyPath: WritableKeyPath<PersonDetailsDraft.Custom, String>) -> Binding<String> {
        let binding = $draft
        return Binding(
            get: { binding.wrappedValue.customFields.first { $0.id == id }?[keyPath: keyPath] ?? "" },
            set: { value in
                guard let index = binding.wrappedValue.customFields.firstIndex(where: { $0.id == id }) else { return }
                binding.wrappedValue.customFields[index][keyPath: keyPath] = value
                binding.wrappedValue.clearError(.custom(id))
            })
    }

    // MARK: Menus and calendar

    private func caretMenu(_ itemID: String, _ title: String, sections: [TranscriberActionSection],
                           placeholder: String? = nil,
                           onOpen: @escaping () -> Void = {},
                           onClose: @escaping () -> Void = {}) -> some View {
        TranscriberMenuTrigger(itemID: itemID, title: title, sections: sections,
                               keepsSectionTitles: true, placeholder: placeholder ?? PeopleCopy.DetailsTab.searchActions,
                               help: title, variant: placeholder == nil ? .list : nil,
                               onOpen: onOpen, onClose: onClose, alignsTrailing: true) {
            TranscriberTriggerCaret(size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textRow)
                .frame(width: TranscriberTheme.controlHeight, height: TranscriberTheme.controlHeight)
                .contentShape(Rectangle())
        }
    }

    private func presetSections(_ id: String, options: [String], current: String,
                                notSetMeansEmpty: Bool = true) -> [TranscriberActionSection] {
        let binding = $draft
        return [TranscriberActionSection(id: id, actions: options.map { option in
            TranscriberAction(id: "\(id)-\(option)", title: option, symbol: "",
                              mark: isChosen(option, current: current, notSetMeansEmpty: notSetMeansEmpty) ? .on : .off) {
                let value = option == "Not set" && notSetMeansEmpty ? "" : option
                if id.contains("gender") {
                    binding.wrappedValue.gender = value
                    binding.wrappedValue.clearError(.gender)
                } else {
                    binding.wrappedValue.pronouns = value
                    binding.wrappedValue.clearError(.pronouns)
                }
            }
        }, kind: .radio)]
    }

    private func isChosen(_ option: String, current: String, notSetMeansEmpty: Bool) -> Bool {
        if option == "Not set", notSetMeansEmpty { return current.isEmpty }
        return current.caseInsensitiveCompare(option) == .orderedSame
    }

    private var departmentSections: [TranscriberActionSection] {
        let actions = departments.map { department in
            TranscriberAction(id: "department-\(department)", title: department, symbol: "",
                              mark: draft.department.caseInsensitiveCompare(department) == .orderedSame ? .on : .off) {
                draft.department = department
                draft.clearError(.department)
            }
        }
        if actions.isEmpty {
            return [TranscriberActionSection(id: "department", actions: [
                TranscriberAction(id: "department-none", title: PeopleCopy.DetailsTab.noDepartments,
                                  symbol: "", isEnabled: false) {}
            ])]
        }
        return [TranscriberActionSection(id: "department", actions: actions, kind: .radio)]
    }

    private var genderSections: [TranscriberActionSection] {
        presetSections("gender", options: ["Woman", "Man", "Non-binary", "Not set"], current: draft.gender)
    }

    private var pronounsSections: [TranscriberActionSection] {
        presetSections("pronouns", options: ["she/her", "he/him", "they/them", "Not set"], current: draft.pronouns)
    }

    private var sinceValue: String {
        switch (draft.sinceMonth, draft.sinceYear) {
        case let (month?, year?): return PersonDetailsValues.sinceLabel(month: month, year: year)
        default: return PeopleCopy.add
        }
    }

    private var sinceMenu: some View {
        TranscriberMenuTrigger(itemID: "people-details-since", title: PeopleCopy.DetailsTab.worksWithYouSince,
                               sections: sinceSections, keepsSectionTitles: true,
                               help: PeopleCopy.DetailsTab.worksWithYouSince, variant: .list,
                               onOpen: { openMenuField = .since },
                               onClose: { openMenuField = nil }, alignsTrailing: true) {
            menuText(draft.sinceMonth == nil ? hint(.since, PeopleCopy.DetailsTab.worksWithYouSince) : sinceValue,
                     isSet: draft.sinceMonth != nil, field: .since)
        }
        .accessibilityLabel(PeopleCopy.DetailsTab.worksWithYouSince)
        .accessibilityValue(draft.sinceMonth == nil ? PeopleCopy.DetailsTab.notSetAccessibility : sinceValue)
    }

    private var sinceSections: [TranscriberActionSection] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale.current
        let months = TranscriberActionSection(id: "since-month", title: PeopleCopy.DetailsTab.month,
                                              actions: (1...12).map { month in
            TranscriberAction(id: "since-month-\(month)", title: calendar.monthSymbols[month - 1], symbol: "",
                              mark: draft.sinceMonth == month ? .on : .off) {
                draft.sinceMonth = month
                draft.clearError(.since)
            }
        }, kind: .radio)
        let thisYear = calendar.component(.year, from: now)
        let years = TranscriberActionSection(id: "since-year", title: PeopleCopy.DetailsTab.year,
                                             actions: (0...70).map { offset in
            let year = thisYear - offset
            return TranscriberAction(id: "since-year-\(year)", title: "\(year)", symbol: "",
                                     mark: draft.sinceYear == year ? .on : .off) {
                draft.sinceYear = year
                draft.clearError(.since)
            }
        }, kind: .radio)
        return [months, years]
    }

    private var timeZoneSections: [TranscriberActionSection] {
        var actions = [TranscriberAction(id: "timezone-none", title: "Not set", symbol: "",
                                         mark: draft.timeZoneIdentifier == nil ? .on : .off) {
            draft.timeZoneIdentifier = nil
            draft.clearError(.timeZone)
        }]
        actions += (NSTimeZone.knownTimeZoneNames as [String]).map { name in
            TranscriberAction(id: "timezone-\(name)", title: name.replacingOccurrences(of: "_", with: " "),
                              symbol: "",
                              mark: draft.timeZoneIdentifier == name ? .on : .off) {
                draft.timeZoneIdentifier = name
                draft.clearError(.timeZone)
            }
        }
        return [TranscriberActionSection(id: "timezone", actions: actions, kind: .radio)]
    }

    private var languagesMenu: some View {
        let shown = draft.languages.isEmpty ? hint(.languages, PeopleCopy.DetailsTab.languages)
            : draft.languages.joined(separator: ", ")
        return TranscriberMenuTrigger(itemID: "people-details-languages", title: PeopleCopy.DetailsTab.languages,
                                      sections: languagesSections, keepsSectionTitles: true,
                                      placeholder: PeopleCopy.DetailsTab.searchLanguages,
                                      help: PeopleCopy.DetailsTab.languages,
                                      onOpen: { openMenuField = .languages },
                                      onClose: { openMenuField = nil }, alignsTrailing: true) {
            menuText(shown, isSet: !draft.languages.isEmpty, field: .languages)
        }
        .accessibilityLabel(PeopleCopy.DetailsTab.languages)
        .accessibilityValue(draft.languages.isEmpty ? PeopleCopy.DetailsTab.notSetAccessibility : shown)
    }

    private var languagesSections: [TranscriberActionSection] {
        var sections: [TranscriberActionSection] = []
        let system = PersonDetailsLogic.systemLanguageNames
        let extra = draft.languages.filter { !system.contains($0) }
        if !extra.isEmpty {
            sections.append(TranscriberActionSection(id: "languages-chosen", title: PeopleCopy.DetailsTab.chosen,
                                                     actions: extra.map { name in
                languageAction(name)
            }, kind: .checkbox, staysOpen: true))
        }
        sections.append(TranscriberActionSection(id: "languages", actions: system.map { name in
            languageAction(name)
        }, kind: .checkbox, staysOpen: true))
        return sections
    }

    private func languageAction(_ name: String) -> TranscriberAction {
        TranscriberAction(id: "language-\(name)", title: name, symbol: "",
                          mark: draft.languages.contains(name) ? .on : .off) {
            if let index = draft.languages.firstIndex(of: name) {
                draft.languages.remove(at: index)
            } else {
                draft.languages.append(name)
            }
            draft.clearError(.languages)
        }
    }

    private func menuText(_ text: String, isSet: Bool, field: PersonDetailsField) -> some View {
        HStack(spacing: TranscriberTheme.spacing4) {
            Text(text)
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .transcriberCut(text)
            Spacer(minLength: TranscriberTheme.spacing4)
            TranscriberTriggerCaret(size: TranscriberTheme.glyphSmall, weight: .line)
                .foregroundStyle(TranscriberTheme.textRow)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity)
        .transcriberFieldFace(isFocused: openMenuField == field ? true : nil,
                              isInvalid: draft.errors[field.errorKey] != nil)
        .contentShape(Rectangle())
    }

    private var calendarButton: some View {
        Button(action: openCalendar) {
            TranscriberIcon(.calendarBlank, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textRow)
        }
        .buttonStyle(.transcriberIcon(size: .compact))
        .padding(.trailing, PersonDetailsMetrics.labelInset)
        .transcriberMenuAnchor(anchorModel)
        .transcriberHelp(PeopleCopy.DetailsTab.chooseBirthdayHelp)
        .accessibilityLabel(PeopleCopy.DetailsTab.chooseBirthdayLabel)
    }

    private func openCalendar() {
        let calendar = Calendar.current
        let selection: Date
        if let input = PersonDetailsValues.ageInput(draft.ageText), case .birthday(let birthday) = input,
           let date = birthday.date(in: calendar) {
            selection = date
        } else {
            selection = now
        }
        TranscriberDatePanelHost.shared.present(
            selection: selection, range: nil, locale: .autoupdatingCurrent,
            anchor: anchorModel.listAnchor(alignsTrailing: true), parent: anchorModel.window) { date in
            let parts = calendar.dateComponents([.year, .month, .day], from: date)
            if let year = parts.year, let month = parts.month, let day = parts.day {
                draft.ageText = String(format: "%02d.%02d.%04d", day, month, year)
                draft.clearError(.age)
            }
        }
    }
}
