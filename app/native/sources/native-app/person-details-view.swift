// ───────────────────────────────────────────────────────────────
// MODULE: Person Details View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The Details tab of the person panel: the typed words of a person in three groups, read at
// rest and edited in the same places inside one frame per group. Only what the person typed
// stands here, and the foot says so beside Edit. The panel head and the table read their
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
        case .custom: return "custom"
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

/// The words of the edit form while it stands open. Nothing reaches the store until Save, and
/// Cancel puts the stored words back by dropping the draft.
struct PersonDetailsDraft: Equatable {
    struct Custom: Equatable, Identifiable {
        let id = UUID()
        var label: String = ""
        var value: String = ""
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
        gender = details.gender ?? ""
        pronouns = details.pronouns ?? ""
        languages = PersonDetailsValues.languages(in: details.languages)
        phone = details.phone ?? ""
        email = details.email ?? ""
        shownEmail = details.email ?? ""
        customFields = details.customFields.map { Custom(label: $0.label, value: $0.value) }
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
                details.typedAgeYear = calendar.component(.year, from: today)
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
        details.customFields = customFields.map { PersonCustomField(label: $0.label, value: $0.value) }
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
    /// keeps the longest label word whole at the caption size, so a value keeps as much room
    /// as the labels allow and a long value wraps instead of the label.
    static let labelWidth: CGFloat = 68

    static func labelColumnWidth(factor: CGFloat) -> CGFloat { labelWidth * factor }

    static let privacyLine = "Only on this Mac. You fill this in, the app never guesses it."
    static let storageLine = "Stored like your meetings, so a program that runs as you, such as an agent in the Terminal page, can read it."
    static let unavailableLine = "Details are not available on this Mac right now."

    /// The language names of the system, each once, in name order.
    static let systemLanguageNames: [String] = {
        let english = Locale(identifier: "en_US_POSIX") as NSLocale
        var names = Set<String>()
        for identifier in Locale.availableIdentifiers {
            let code = identifier.split(separator: "_").first.map(String.init) ?? ""
            guard (2...3).contains(code.count), code.allSatisfy({ $0.isLetter }) else { continue }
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
            return ("\(birthday.age(at: today, calendar: calendar))", "· \(rest)")
        }
        if let age = details.typedAge {
            return ("\(age)", details.typedAgeYear.map { "· \($0)" })
        }
        return nil
    }

    /// The location as two parts: the place, and its local time when a zone was picked.
    static func locationParts(_ details: PersonDetails, now: Date) -> (main: String, rest: String?)? {
        guard let location = details.location else { return nil }
        let time = PersonDetailsValues.localTime(inZone: details.timeZoneIdentifier, at: now)
        return (location, time.map { "· \($0) local" })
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
            "Not carried over: \(conflict.field.label) \(conflict.notCarriedValue). Kept: \(conflict.keptValue)."
        }
        return ["As \(keptName):"] + lines
    }
}

// MARK: - 4. VIEW
private enum PersonDetailsMetrics {
    static var labelWidth: CGFloat { PersonDetailsLogic.labelColumnWidth(factor: TranscriberTheme.zoom.factor) }
    /// How far the labels stand inside a group heading, in read rows and in the framed groups.
    static var labelInset: CGFloat { TranscriberTheme.spacing9 }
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
    /// The field a picture or an Add press opened editing on, applied once per token.
    var pendingFocusField: PersonDetailsField? = nil
    var pendingFocusToken = 0
    let onBeginEdit: (PersonDetailsField?) -> Void
    let onAddField: () -> Void
    let onDraftChange: (PersonDetailsDraft) -> Void
    let onSave: () -> Void
    let onCancel: () -> Void

    @FocusState private var focusField: PersonDetailsField?
    @State private var timezoneAnchor = TranscriberMenuAnchorModel()
    @State private var appliedFocusToken = -1

    var body: some View {
        Group {
            if !available {
                unavailable
            } else if editing, let draft {
                editor(draft)
            } else if let details {
                reader(details)
            } else {
                ProgressView().transcriberSpinner().accessibilityLabel("Loading details")
            }
        }
        .onChange(of: pendingFocusToken) { _, _ in applyPendingFocus() }
        .onAppear { applyPendingFocus() }
    }

    private func applyPendingFocus() {
        guard pendingFocusToken != appliedFocusToken else { return }
        appliedFocusToken = pendingFocusToken
        if let pendingFocusField { focusField = pendingFocusField }
    }

    // MARK: Read

    private var unavailable: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            Text(PersonDetailsLogic.unavailableLine)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
            storageText
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func reader(_ details: PersonDetails) -> some View {
        func said(_ label: String, _ value: String?) -> String {
            value.map { "\(label), \($0)" } ?? "\(label), not set"
        }
        let locationParts = PersonDetailsLogic.locationParts(details, now: now)
        let ageParts = PersonDetailsLogic.ageParts(details, today: now)
        func missing(_ value: String?) -> Bool { value?.isEmpty ?? true }
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            group("Work") {
                readRow("Job title", said("Job title", details.jobTitle),
                        addField: missing(details.jobTitle) ? .jobTitle : nil) {
                    valueText(details.jobTitle, field: .jobTitle)
                }
                readRow("Company", said("Company", details.company),
                        addField: missing(details.company) ? .company : nil) {
                    valueText(details.company, field: .company)
                }
                readRow("Department", said("Department", details.department),
                        addField: missing(details.department) ? .department : nil) {
                    valueText(details.department, field: .department)
                }
                readRow("Works with you since", said("Works with you since", PersonDetailsLogic.sinceLabel(details)),
                        addField: missing(PersonDetailsLogic.sinceLabel(details)) ? .since : nil) {
                    valueText(PersonDetailsLogic.sinceLabel(details), field: .since)
                }
            }
            group("Personal") {
                readRow("Location", said("Location", locationParts.map { "\($0.main) \($0.rest ?? "")" }),
                        addField: locationParts == nil ? .location : nil) {
                    partsRow(locationParts, field: .location)
                }
                readRow("Age", said("Age", ageParts.map { "\($0.main) \($0.rest ?? "")" }),
                        addField: ageParts == nil ? .age : nil) {
                    partsRow(ageParts, field: .age)
                }
                readRow("Gender", said("Gender", details.gender),
                        addField: missing(details.gender) ? .gender : nil) { valueText(details.gender, field: .gender) }
                readRow("Pronouns", said("Pronouns", details.pronouns),
                        addField: missing(details.pronouns) ? .pronouns : nil) { valueText(details.pronouns, field: .pronouns) }
                readRow("Languages", said("Languages", details.languages),
                        addField: missing(details.languages) ? .languages : nil) { valueText(details.languages, field: .languages) }
            }
            group("Contact", trailingAddField: true) {
                readRow("Email", said("Email", details.email),
                        addField: missing(details.email) ? .email : nil) { valueText(details.email, field: .email) }
                readRow("Phone", said("Phone", details.phone),
                        addField: missing(details.phone) ? .phone : nil) { valueText(details.phone, field: .phone) }
                ForEach(details.customFields) { field in
                    readRow(field.label, said(field.label, field.value),
                            addField: field.value.isEmpty ? .phone : nil) {
                        valueText(field.value, field: .phone)
                    }
                }
            }
            storageText
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func group(_ title: String, trailingAddField: Bool = false,
                       @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
            HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing6) {
                Text(title)
                    .font(TranscriberTheme.calloutMedium())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .lineLimit(1)
                    .accessibilityLabel(title)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                if trailingAddField {
                    Button(action: onAddField) {
                        HStack(spacing: TranscriberTheme.spacing4) {
                            TranscriberIcon(.plus, size: TranscriberTheme.glyphSmall)
                                .accessibilityHidden(true)
                            Text("Add field")
                        }
                        .font(TranscriberTheme.captionMedium())
                    }
                    .buttonStyle(.transcriber(.quiet))
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .accessibilityLabel("Add field")
                }
            }
            VStack(alignment: .leading, spacing: 0) { content() }
                .padding(.leading, PersonDetailsMetrics.labelInset)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// One read row on the menu row step: the label whole in its column, the words centred in
    /// the row, and the value beside it wrapping freely, so a wrapping value makes its row
    /// taller than the step. VoiceOver reads the row as the words handed in, with an empty
    /// field as not set.
    private func readRow(_ label: String, _ spoken: String, addField: PersonDetailsField? = nil,
                         @ViewBuilder value: () -> some View) -> some View {
        // An empty field keeps its Add button outside the spoken row, so the button stays
        // reachable instead of being folded into the row's words.
        return Group {
            if let addField {
                HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                    Text(label)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .frame(width: PersonDetailsMetrics.labelWidth, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(minHeight: PersonDetailsMetrics.rowHeight)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(spoken)
                    addButton(for: addField)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(minHeight: PersonDetailsMetrics.rowHeight)
            } else {
                HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                    Text(label)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .frame(width: PersonDetailsMetrics.labelWidth, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(minHeight: PersonDetailsMetrics.rowHeight)
                    value()
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(minHeight: PersonDetailsMetrics.rowHeight)
                .accessibilityElement(children: .combine)
                .accessibilityLabel(spoken)
            }
        }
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
                    .lineLimit(1)
                    .truncationMode(.middle)
                    .help(value)
                    .textSelection(.enabled)
            } else {
                Text(value)
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
        } else {
            addButton(for: field)
        }
    }

    @ViewBuilder
    private func partsRow(_ parts: (main: String, rest: String?)?, field: PersonDetailsField) -> some View {
        if let parts {
            Text(PersonDetailsLogic.partsText(main: parts.main, rest: parts.rest))
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
        } else {
            addButton(for: field)
        }
    }

    private func addButton(for field: PersonDetailsField) -> some View {
        Button { onBeginEdit(field) } label: {
            Text("Add")
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textTertiary)
        }
        .buttonStyle(.transcriber(.quiet, size: .compact))
        .accessibilityLabel("Add")
    }

    private var storageText: some View {
        Text(PersonDetailsLogic.storageLine)
            .font(TranscriberTheme.metadata())
            .foregroundStyle(TranscriberTheme.textTertiary)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Edit

    private func editor(_ draft: PersonDetailsDraft) -> some View {
        PersonDetailsEditor(
            draft: Binding(get: { draft }, set: { onDraftChange($0) }),
            departments: departments,
            now: now,
            pendingFocusField: pendingFocusField,
            pendingFocusToken: pendingFocusToken,
            onAddField: onAddField)
    }
}

// MARK: - 5. FOOT
/// The foot of the Details tab at rest: who fills the tab in, and Edit beside it. The panel holds
/// it under the scrolled groups, so Edit stays in sight however many fields a person has.
struct PersonDetailsFoot: View {
    let available: Bool
    let editFocused: FocusState<Bool>.Binding
    let onEdit: () -> Void

    var body: some View {
        HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
            Text(PersonDetailsLogic.privacyLine)
                .font(TranscriberTheme.metadata())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            if available {
                Button(action: onEdit) {
                    TranscriberButtonLabel("Edit", leading: .pencilSimple)
                }
                .buttonStyle(.transcriber(.secondary, size: .regular))
                .fixedSize()
                .focused(editFocused)
                .help("Edit details")
                .accessibilityLabel("Edit details")
            }
        }
    }
}

// MARK: - 6. EDITOR
/// The edit form of the Details tab: the three groups in the same places, each group one frame
/// with a hairline between its rows and its words standing directly in the row. The focused row
/// carries the fill of a chosen row and the shared focus ring, and a refused field carries its
/// reason under its words. Save and Cancel stand in the panel foot, so they stay in sight while
/// the rows scroll.
private struct PersonDetailsEditor: View {
    @Binding var draft: PersonDetailsDraft
    let departments: [String]
    var now = Date()
    var pendingFocusField: PersonDetailsField? = nil
    var pendingFocusToken = 0
    let onAddField: () -> Void

    @FocusState private var focus: PersonDetailsField?
    @State private var anchorModel = TranscriberMenuAnchorModel()
    @State private var appliedToken = -1
    @State private var openMenuField: PersonDetailsField?

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            if let refusal = draft.errors[PersonDetailsField.save.errorKey] {
                PeopleErrorLine(message: refusal)
            }
            boxGroup("Work") {
                row("Job title", .jobTitle) { textField(.jobTitle, "Job title", \.jobTitle) }
                row("Company", .company, topRule: true) { textField(.company, "Company", \.company) }
                row("Department", .department, topRule: true) {
                    HStack(spacing: TranscriberTheme.spacing4) {
                        textField(.department, "Department", \.department)
                        caretMenu("people-details-department", "Department choices", sections: departmentSections,
                                  onOpen: {
                                      openMenuField = .department
                                      focus = .department
                                  },
                                  onClose: { openMenuField = nil })
                    }
                }
                row("Works with you since", .since, topRule: true) { sinceMenu }
            }
            boxGroup("Personal") {
                row("Location", .location) {
                    HStack(spacing: TranscriberTheme.spacing4) {
                        textField(.location, "Location", \.location)
                        caretMenu("people-details-timezone", "Time zone", sections: timeZoneSections,
                                  placeholder: "Search time zones…",
                                  onOpen: {
                                      openMenuField = .location
                                      focus = .location
                                  },
                                  onClose: { openMenuField = nil })
                    }
                }
                row("Age", .age, topRule: true) {
                    HStack(spacing: TranscriberTheme.spacing4) {
                        textField(.age, "Age", \.ageText)
                        calendarButton
                    }
                }
                row("Gender", .gender, topRule: true) {
                    HStack(spacing: TranscriberTheme.spacing4) {
                        textField(.gender, "Gender", \.gender)
                        caretMenu("people-details-gender", "Gender", sections: genderSections,
                                  onOpen: {
                                      draft.clearError(.gender)
                                      openMenuField = .gender
                                  },
                                  onClose: { openMenuField = nil })
                    }
                }
                row("Pronouns", .pronouns, topRule: true) {
                    HStack(spacing: TranscriberTheme.spacing4) {
                        textField(.pronouns, "Pronouns", \.pronouns)
                        caretMenu("people-details-pronouns", "Pronouns", sections: pronounsSections,
                                  onOpen: {
                                      draft.clearError(.pronouns)
                                      openMenuField = .pronouns
                                  },
                                  onClose: { openMenuField = nil })
                    }
                }
                row("Languages", .languages, topRule: true) { languagesMenu }
            }
            boxGroup("Contact") {
                row("Email", .email) { textField(.email, "Email", \.email) }
                row("Phone", .phone, topRule: true) { textField(.phone, "Phone", \.phone) }
                ForEach(Array(draft.customFields.enumerated()), id: \.element.id) { index, custom in
                    customRow(index: index, custom: custom)
                }
                addFieldRow
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onChange(of: pendingFocusToken) { _, _ in applyPendingFocus() }
    }

    private func applyPendingFocus() {
        guard pendingFocusToken != appliedToken else { return }
        appliedToken = pendingFocusToken
        if let pendingFocusField { focus = pendingFocusField }
    }

    // MARK: Rows and fields

    private func isFocusedRow(_ field: PersonDetailsField) -> Bool {
        focus == field || openMenuField == field
    }

    /// The hairline at the top of a row inside its frame, drawn within the row step so the
    /// rows stand on the menu step whole.
    private func topRuleOverlay(_ showsRule: Bool) -> some View {
        Rectangle()
            .fill(showsRule ? TranscriberTheme.surfaceBorder : Color.clear)
            .frame(height: TranscriberTheme.hairline)
            .accessibilityHidden(true)
    }

    private func boxGroup(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
            Text(title)
                .font(TranscriberTheme.calloutMedium())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .lineLimit(1)
                .accessibilityLabel(title)
                .accessibilityAddTraits(.isHeader)
            TranscriberCard(style: .inset, inset: 0) {
                VStack(alignment: .leading, spacing: 0) { content() }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func row(_ label: String, _ field: PersonDetailsField, topRule: Bool = false,
                     @ViewBuilder editor: () -> some View) -> some View {
        let focused = isFocusedRow(field)
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
            HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                Text(label)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .frame(width: PersonDetailsMetrics.labelWidth, alignment: .leading)
                    .padding(.leading, PersonDetailsMetrics.labelInset)
                    .fixedSize(horizontal: false, vertical: true)
                editor()
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(minHeight: PersonDetailsMetrics.rowHeight)
            .background(focused ? TranscriberTheme.surfaceSelected : Color.clear)
            .overlay(alignment: .top) { topRuleOverlay(topRule) }
            .transcriberFocusRing(Rectangle(), isFocused: focused, placement: .inside, showsForPointer: true)
            if let message = draft.errors[field.errorKey] {
                PeopleErrorLine(message: message)
                    .padding(.leading, PersonDetailsMetrics.valueColumn)
            }
        }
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

    private func textField(_ field: PersonDetailsField, _ label: String,
                           _ keyPath: WritableKeyPath<PersonDetailsDraft, String>) -> some View {
        TextField("", text: textBinding(field, keyPath))
            .textFieldStyle(.plain)
            .font(TranscriberTheme.caption())
            .focused($focus, equals: field)
            .transcriberField("Add", value: draft[keyPath: keyPath], isFocused: focus == field,
                              isInvalid: draft.errors[field.errorKey] != nil,
                              font: TranscriberTheme.caption(), accessibilityLabel: label, chrome: .bare)
    }

    private var addFieldRow: some View {
        Button(action: onAddField) {
            HStack(spacing: TranscriberTheme.spacing4) {
                TranscriberIcon(.plus, size: TranscriberTheme.glyphSmall)
                    .accessibilityHidden(true)
                Text("Add field")
                    .font(TranscriberTheme.captionMedium())
            }
            .padding(.leading, PersonDetailsMetrics.labelInset)
            .frame(maxWidth: .infinity, minHeight: PersonDetailsMetrics.rowHeight, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(.quiet, size: .compact))
        .foregroundStyle(TranscriberTheme.textSecondary)
        .overlay(alignment: .top) { topRuleOverlay(true) }
        .accessibilityLabel("Add field")
    }

    private func customRow(index: Int, custom: PersonDetailsDraft.Custom) -> some View {
        let field = PersonDetailsField.custom(custom.id)
        let focused = isFocusedRow(field)
        return HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
            TextField("", text: customBinding(custom.id, \.label))
                .textFieldStyle(.plain)
                .font(TranscriberTheme.caption())
                .frame(width: PersonDetailsMetrics.labelWidth)
                .padding(.leading, PersonDetailsMetrics.labelInset)
                .focused($focus, equals: field)
                .transcriberField("Label", value: custom.label, isFocused: focus == field,
                                  isInvalid: false, font: TranscriberTheme.caption(),
                                  accessibilityLabel: "Field label", chrome: .bare)
            TextField("", text: customBinding(custom.id, \.value))
                .textFieldStyle(.plain)
                .font(TranscriberTheme.caption())
                .focused($focus, equals: field)
                .transcriberField("Value", value: custom.value, isFocused: focus == field,
                                  isInvalid: false, font: TranscriberTheme.caption(),
                                  accessibilityLabel: "Field value for \(custom.label.isEmpty ? "new field" : custom.label)",
                                  chrome: .bare)
                .frame(maxWidth: .infinity)
            Button {
                draft.customFields.removeAll { $0.id == custom.id }
                draft.clearError(.custom(custom.id))
            } label: {
                TranscriberIcon(.x, size: TranscriberTheme.glyphSmall)
            }
            .buttonStyle(.transcriberIcon(size: .compact))
            .padding(.trailing, PersonDetailsMetrics.labelInset)
            .help("Remove field")
            .accessibilityLabel("Remove field \(custom.label.isEmpty ? "new field" : custom.label)")
        }
        .frame(minHeight: PersonDetailsMetrics.rowHeight)
        .background(focused ? TranscriberTheme.surfaceSelected : Color.clear)
        .overlay(alignment: .top) { topRuleOverlay(true) }
        .transcriberFocusRing(Rectangle(), isFocused: focused, placement: .inside, showsForPointer: true)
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
                               keepsSectionTitles: true, placeholder: placeholder ?? "Search actions…",
                               help: title, variant: placeholder == nil ? .list : nil,
                               onOpen: onOpen, onClose: onClose, alignsTrailing: true) {
            TranscriberIcon(.caretDown, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textSecondary)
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
                TranscriberAction(id: "department-none", title: "No departments typed yet",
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
        default: return "Add"
        }
    }

    private var sinceMenu: some View {
        TranscriberMenuTrigger(itemID: "people-details-since", title: "Works with you since",
                               sections: sinceSections, keepsSectionTitles: true,
                               help: "Works with you since", variant: .list,
                               onOpen: { openMenuField = .since },
                               onClose: { openMenuField = nil }, alignsTrailing: true) {
            menuText(sinceValue, isSet: draft.sinceMonth != nil)
        }
        .accessibilityLabel("Works with you since")
        .accessibilityValue(draft.sinceMonth == nil ? "not set" : sinceValue)
    }

    private var sinceSections: [TranscriberActionSection] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale.current
        let months = TranscriberActionSection(id: "since-month", title: "Month", actions: (1...12).map { month in
            TranscriberAction(id: "since-month-\(month)", title: calendar.monthSymbols[month - 1], symbol: "",
                              mark: draft.sinceMonth == month ? .on : .off) {
                draft.sinceMonth = month
                draft.clearError(.since)
            }
        }, kind: .radio)
        let thisYear = calendar.component(.year, from: now)
        let years = TranscriberActionSection(id: "since-year", title: "Year", actions: (0...70).map { offset in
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
        let shown = draft.languages.isEmpty ? "Add" : draft.languages.joined(separator: ", ")
        return TranscriberMenuTrigger(itemID: "people-details-languages", title: "Languages",
                                      sections: languagesSections, keepsSectionTitles: true,
                                      placeholder: "Search languages…", help: "Languages",
                                      onOpen: { openMenuField = .languages },
                                      onClose: { openMenuField = nil }, alignsTrailing: true) {
            menuText(shown, isSet: !draft.languages.isEmpty)
        }
        .accessibilityLabel("Languages")
        .accessibilityValue(draft.languages.isEmpty ? "not set" : shown)
    }

    private var languagesSections: [TranscriberActionSection] {
        var sections: [TranscriberActionSection] = []
        let system = PersonDetailsLogic.systemLanguageNames
        let extra = draft.languages.filter { !system.contains($0) }
        if !extra.isEmpty {
            sections.append(TranscriberActionSection(id: "languages-chosen", title: "Chosen", actions: extra.map { name in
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

    private func menuText(_ text: String, isSet: Bool) -> some View {
        HStack(spacing: TranscriberTheme.spacing4) {
            Text(text)
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(isSet ? TranscriberTheme.textPrimary : TranscriberTheme.textTertiary)
                .lineLimit(1)
            Spacer(minLength: TranscriberTheme.spacing4)
            TranscriberIcon(.caretDown, size: TranscriberTheme.glyphSmall, weight: .line)
                .foregroundStyle(TranscriberTheme.textSecondary)
                .accessibilityHidden(true)
        }
        .padding(.trailing, PersonDetailsMetrics.labelInset)
        .frame(minHeight: TranscriberTheme.controlHeight)
        .contentShape(Rectangle())
    }

    private var calendarButton: some View {
        Button(action: openCalendar) {
            TranscriberIcon(.calendarBlank, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textSecondary)
        }
        .buttonStyle(.transcriberIcon(size: .compact))
        .padding(.trailing, PersonDetailsMetrics.labelInset)
        .transcriberMenuAnchor(anchorModel)
        .help("Choose a birthday from a calendar")
        .accessibilityLabel("Choose a birthday")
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
            anchor: .list(trigger: anchorModel.screenFrame, alignsTrailing: true), parent: anchorModel.window) { date in
            let parts = calendar.dateComponents([.year, .month, .day], from: date)
            if let year = parts.year, let month = parts.month, let day = parts.day {
                draft.ageText = String(format: "%02d.%02d.%04d", day, month, year)
                draft.clearError(.age)
            }
        }
    }
}
