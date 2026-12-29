// ───────────────────────────────────────────────────────────────
// MODULE: Person Details Store
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Typed details a person keeps about someone they meet, stored only in the local database.
// Only text a person typed is ever written here, and nothing reads these values back out to a
// model, an export, a log line, the command line, the global search or a sync record.
// MARK: - 1. IMPORTS
import Foundation
import SQLite3

// MARK: - 2. VALUES
/// The group of the Details tab an own field stands in.
public enum PersonCustomFieldGroup: String, Sendable, Equatable, CaseIterable {
    case work, personal, contact

    /// The group a stored word names, or Contact for a word no group claims.
    public init(stored: String?) {
        self = stored.flatMap(PersonCustomFieldGroup.init(rawValue:)) ?? .contact
    }
}

/// One field a person adds under a label of their own, in the order they stand.
public struct PersonCustomField: Sendable, Equatable, Identifiable {
    public var id: Int64? = nil
    public var label: String
    public var value: String
    public var position: Int = 0
    public var group: PersonCustomFieldGroup = .contact

    public init(id: Int64? = nil, label: String, value: String, position: Int = 0,
                group: PersonCustomFieldGroup = .contact) {
        self.id = id
        self.label = label
        self.value = value
        self.position = position
        self.group = group
    }
}

/// Everything a person typed about one person. Every field is optional, and an empty value is
/// stored as nothing. The email address is the value the People table shows: on a save, nil
/// leaves the stored addresses alone, an empty string clears a hand-set address, and a value
/// sets the hand-set address with the same check the table email uses. The note stands the
/// same way on a details save, since that form holds no note: nil keeps the stored note, an
/// empty string clears it, and a value sets it.
public struct PersonDetails: Sendable, Equatable {
    public var jobTitle: String? = nil
    public var company: String? = nil
    public var department: String? = nil
    public var sinceMonth: Int? = nil
    public var sinceYear: Int? = nil
    public var location: String? = nil
    public var timeZoneIdentifier: String? = nil
    /// A birthday as `yyyy-MM-dd`, when the age comes from a birthday.
    public var birthdayISO: String? = nil
    /// A typed age in years, with the year it was typed in, when no birthday stands.
    public var typedAge: Int? = nil
    public var typedAgeYear: Int? = nil
    public var gender: String? = nil
    public var pronouns: String? = nil
    /// The language names as typed, joined with ", ".
    public var languages: String? = nil
    public var phone: String? = nil
    public var note: String? = nil
    public var email: String? = nil
    public var customFields: [PersonCustomField] = []

    public init(jobTitle: String? = nil, company: String? = nil, department: String? = nil,
                sinceMonth: Int? = nil, sinceYear: Int? = nil, location: String? = nil,
                timeZoneIdentifier: String? = nil, birthdayISO: String? = nil,
                typedAge: Int? = nil, typedAgeYear: Int? = nil, gender: String? = nil,
                pronouns: String? = nil, languages: String? = nil, phone: String? = nil,
                note: String? = nil, email: String? = nil, customFields: [PersonCustomField] = []) {
        self.jobTitle = jobTitle
        self.company = company
        self.department = department
        self.sinceMonth = sinceMonth
        self.sinceYear = sinceYear
        self.location = location
        self.timeZoneIdentifier = timeZoneIdentifier
        self.birthdayISO = birthdayISO
        self.typedAge = typedAge
        self.typedAgeYear = typedAgeYear
        self.gender = gender
        self.pronouns = pronouns
        self.languages = languages
        self.phone = phone
        self.note = note
        self.email = email
        self.customFields = customFields
    }

    /// Whether anything was typed in the details tables. The shown email does not count, since
    /// a calendar invitation supplies one to people nobody typed a detail about.
    public var hasAnyDetail: Bool {
        jobTitle != nil || company != nil || department != nil || sinceMonth != nil || sinceYear != nil
            || location != nil || timeZoneIdentifier != nil || birthdayISO != nil || typedAge != nil
            || gender != nil || pronouns != nil || languages != nil || phone != nil || note != nil
            || !customFields.isEmpty
    }

    /// Job title and company under the name, each alone when only one was typed.
    public var subtitle: String? {
        [jobTitle, company].compactMap { $0 }.joined(separator: " · ").nilIfEmpty
    }
}

extension String {
    /// The string itself, or nothing when it holds no characters.
    public var nilIfEmpty: String? { isEmpty ? nil : self }
}

/// A birthday in calendar pieces, so an age can be worked out for any fixed today.
public struct PersonBirthday: Sendable, Equatable {
    public let year: Int
    public let month: Int
    public let day: Int

    public init?(year: Int, month: Int, day: Int) {
        guard (1...12).contains(month), (1...31).contains(day), year > 0 else { return nil }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .current
        guard let date = calendar.date(from: DateComponents(year: year, month: month, day: day)) else { return nil }
        let back = calendar.dateComponents([.year, .month, .day], from: date)
        guard back.year == year, back.month == month, back.day == day else { return nil }
        self.year = year
        self.month = month
        self.day = day
    }

    public init?(iso: String) {
        let parts = iso.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        self.init(year: parts[0], month: parts[1], day: parts[2])
    }

    public var iso: String {
        String(format: "%04d-%02d-%02d", year, month, day)
    }

    /// The day in the time zone of the calendar given.
    public func date(in calendar: Calendar) -> Date? {
        calendar.date(from: DateComponents(year: year, month: month, day: day))
    }

    /// The full years since this birthday at `today`. A birthday in the last days of February
    /// counts a non-leap year as reached on 1 March, which the month and day compare gives.
    public func age(at today: Date, calendar: Calendar = .current) -> Int {
        let now = calendar.dateComponents([.year, .month, .day], from: today)
        guard let year = now.year, let month = now.month, let day = now.day else { return 0 }
        var years = year - self.year
        if (month, day) < (self.month, self.day) { years -= 1 }
        return years
    }
}

/// One fixed field of the details, for a merge preview and its words.
public enum PersonDetailField: Sendable, Equatable {
    case jobTitle, company, department, since, location, timeZone, age, gender, pronouns, languages, phone, note
    /// An own field, named by its label.
    case custom(String)

    public var label: String {
        switch self {
        case .jobTitle: return "Job title"
        case .company: return "Company"
        case .department: return "Department"
        case .since: return "Works with you since"
        case .location: return "Location"
        case .timeZone: return "Time zone"
        case .age: return "Age"
        case .gender: return "Gender"
        case .pronouns: return "Pronouns"
        case .languages: return "Languages"
        case .phone: return "Phone"
        case .note: return "Note"
        case .custom(let label): return label
        }
    }
}

/// What a merge would keep, fill and leave behind, read before the person confirms.
public struct PersonDetailsMergePreview: Sendable, Equatable {
    public struct Conflict: Sendable, Equatable, Identifiable {
        public let field: PersonDetailField
        /// The value of the person the merge keeps.
        public let keptValue: String
        /// The value of the other person that the kept person already has its own of.
        public let notCarriedValue: String

        public var id: String { field.label + keptValue + notCarriedValue }

        public init(field: PersonDetailField, keptValue: String, notCarriedValue: String) {
            self.field = field
            self.keptValue = keptValue
            self.notCarriedValue = notCarriedValue
        }
    }

    /// The fields the kept person would gain from the other one.
    public var filledFields: [PersonDetailField] = []
    /// The values of the other person that stay behind because the kept person has its own.
    public var conflicts: [Conflict] = []

    public init() {}
}

// MARK: - 3. VALUE RULES
/// The checks and spellings every typed detail passes before it is stored. Nothing here reads
/// a contact, a calendar or a transcript, and no message repeats a value that was typed.
public enum PersonDetailsValues {
    public static let fieldLimit = 500
    public static let noteLimit = 5000
    public static let maximumAge = 130

    public static let birthdayFutureMessage = "A birthday can't be in the future."
    public static let ageTooLargeMessage = "An age can't be more than 130."
    public static let ageInvalidMessage = "Enter an age in years, or a birthday like 14.03.1988."
    public static let sinceIncompleteMessage = "Choose a month and a year."
    public static let personGoneMessage = "This person is no longer here, so these details can't be saved."
    public static let personMergedMessage = "This person was merged into another person, so these details can't be saved."

    /// Trims a typed value, holds it at `limit` characters and stores nothing for an empty one.
    public static func cleaned(_ text: String?, limit: Int = fieldLimit) -> String? {
        guard let text else { return nil }
        let value = DictationStore.withoutNullCharacters(text)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return nil }
        return String(value.prefix(limit))
    }

    /// The stored form of a whole set of details, or the reason under the field that refuses it.
    public static func normalized(_ details: PersonDetails, today: Date = Date(),
                                  calendar: Calendar = .current) throws -> PersonDetails {
        var value = details
        value.jobTitle = cleaned(details.jobTitle)
        value.company = cleaned(details.company)
        value.department = cleaned(details.department)
        value.location = cleaned(details.location)
        value.timeZoneIdentifier = cleaned(details.timeZoneIdentifier)
        value.phone = cleaned(details.phone)
        value.note = cleaned(details.note, limit: noteLimit)
        value.gender = presetOrTyped(details.gender)
        value.pronouns = presetOrTyped(details.pronouns)
        value.languages = cleaned(details.languages).map(languageList)
        // A birthday and a typed age never stand together: the birthday is the one that ages.
        if let iso = details.birthdayISO {
            guard let birthday = PersonBirthday(iso: iso) else {
                throw DictationStoreError.invalidPersonDetail(ageInvalidMessage)
            }
            guard let day = birthday.date(in: calendar), day <= calendar.startOfDay(for: today) else {
                throw DictationStoreError.invalidPersonDetail(birthdayFutureMessage)
            }
            value.birthdayISO = birthday.iso
            value.typedAge = nil
            value.typedAgeYear = nil
        } else if let age = details.typedAge {
            guard age >= 0 else { throw DictationStoreError.invalidPersonDetail(ageInvalidMessage) }
            guard age <= maximumAge else { throw DictationStoreError.invalidPersonDetail(ageTooLargeMessage) }
            value.typedAge = age
            value.typedAgeYear = details.typedAgeYear ?? calendar.component(.year, from: today)
            value.birthdayISO = nil
        }
        switch (details.sinceMonth, details.sinceYear) {
        case (nil, nil):
            value.sinceMonth = nil
            value.sinceYear = nil
        case let (month?, year?) where (1...12).contains(month):
            value.sinceMonth = month
            value.sinceYear = year
        default:
            throw DictationStoreError.invalidPersonDetail(sinceIncompleteMessage)
        }
        if let rawEmail = details.email {
            let email = rawEmail.trimmingCharacters(in: .whitespacesAndNewlines)
            if email.isEmpty {
                value.email = ""
            } else {
                guard MeetingPersonEmail.isValid(email) else {
                    throw DictationStoreError.invalidPersonDetail(MeetingPersonEmail.formatMessage)
                }
                value.email = email.lowercased()
            }
        }
        var customs: [PersonCustomField] = []
        for field in details.customFields {
            guard let label = cleaned(field.label), let fieldValue = cleaned(field.value) else { continue }
            customs.append(PersonCustomField(id: field.id, label: label, value: fieldValue,
                                             position: customs.count, group: field.group))
        }
        value.customFields = customs
        return value
    }

    /// A preset word or typed words, with "Not set" storing nothing.
    static func presetOrTyped(_ text: String?) -> String? {
        guard let value = cleaned(text), value.caseInsensitiveCompare("Not set") != .orderedSame else { return nil }
        return value
    }

    /// The language names as one list, each once, in the order they were chosen.
    public static func languageList(_ text: String) -> String {
        var seen = Set<String>()
        let names = text.split(separator: ",").map {
            $0.trimmingCharacters(in: .whitespacesAndNewlines)
        }.filter { !$0.isEmpty && seen.insert($0.lowercased()).inserted }
        return names.joined(separator: ", ")
    }

    public static func languages(in text: String?) -> [String] {
        guard let text else { return [] }
        return text.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    }

    /// What an age field holds: a birthday in the ISO or dd.MM.yyyy form, or a typed number.
    public enum AgeInput: Sendable, Equatable {
        case birthday(PersonBirthday)
        case typed(Int)
    }

    /// Reads the text of an age field. A number is a typed age, a date in `yyyy-MM-dd` or
    /// `dd.MM.yyyy` form is a birthday, and anything else is refused without repeating it.
    public static func ageInput(_ text: String) -> AgeInput? {
        let value = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return nil }
        if let age = Int(value) { return .typed(age) }
        let dashed = value.split(separator: "-").compactMap { Int($0) }
        if dashed.count == 3, value.split(separator: "-").count == 3,
           let birthday = PersonBirthday(year: dashed[0], month: dashed[1], day: dashed[2]) {
            return .birthday(birthday)
        }
        let dotted = value.split(separator: ".").compactMap { Int($0) }
        if dotted.count == 3, value.split(separator: ".").count == 3,
           let birthday = PersonBirthday(year: dotted[2], month: dotted[1], day: dotted[0]) {
            return .birthday(birthday)
        }
        return nil
    }

    /// The age as the Details tab shows it: the worked out age with its birthday, or the typed
    /// age with the year it was typed in.
    public static func ageLabel(_ details: PersonDetails, today: Date = Date(),
                                calendar: Calendar = .current, locale: Locale = .current) -> String? {
        if let iso = details.birthdayISO, let birthday = PersonBirthday(iso: iso) {
            return "\(birthday.age(at: today, calendar: calendar)) · \(listDate(birthday, calendar: calendar, locale: locale))"
        }
        if let age = details.typedAge {
            return details.typedAgeYear.map { "\(age) · \($0)" } ?? "\(age)"
        }
        return nil
    }

    /// A birthday as the list writes a day, such as "14.03.1988".
    public static func listDate(_ birthday: PersonBirthday, calendar: Calendar = .current,
                                locale: Locale = .current) -> String {
        String(format: "%02d.%02d.%04d", birthday.day, birthday.month, birthday.year)
    }

    /// "March 2024" for a since month and year.
    public static func sinceLabel(month: Int, year: Int, locale: Locale = .current) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        let symbols = calendar.monthSymbols
        let name = symbols.indices.contains(month - 1) ? symbols[month - 1] : "\(month)"
        return "\(name) \(year)"
    }

    /// The local time at a location in its picked zone, such as "13:35", or nil when no zone
    /// was picked or the system does not know it. A zone is never worked out from a place.
    public static func localTime(inZone identifier: String?, at now: Date = Date()) -> String? {
        guard let identifier, let zone = TimeZone(identifier: identifier) else { return nil }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = zone
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: now)
    }

    public static let detailsUnavailableMessage = "Details are not available on this Mac right now."
}

// MARK: - 4. COLUMNS
/// One stored column of the details row, read and written as text so a merge journal can undo
/// a filled value by comparing the text that stands there.
private enum PersonDetailColumn: String, CaseIterable {
    case jobTitle = "job_title", company, department
    case sinceMonth = "since_month", sinceYear = "since_year"
    case location, timeZone = "time_zone", birthday
    case ageValue = "age_value", ageYear = "age_year"
    case gender, pronouns, languages, phone, note

    var isInteger: Bool {
        switch self {
        case .sinceMonth, .sinceYear, .ageValue, .ageYear: return true
        default: return false
        }
    }

    func text(in details: PersonDetails) -> String? {
        switch self {
        case .jobTitle: return details.jobTitle
        case .company: return details.company
        case .department: return details.department
        case .sinceMonth: return details.sinceMonth.map(String.init)
        case .sinceYear: return details.sinceYear.map(String.init)
        case .location: return details.location
        case .timeZone: return details.timeZoneIdentifier
        case .birthday: return details.birthdayISO
        case .ageValue: return details.typedAge.map(String.init)
        case .ageYear: return details.typedAgeYear.map(String.init)
        case .gender: return details.gender
        case .pronouns: return details.pronouns
        case .languages: return details.languages
        case .phone: return details.phone
        case .note: return details.note
        }
    }

    func setText(_ text: String?, in details: inout PersonDetails) {
        switch self {
        case .jobTitle: details.jobTitle = text
        case .company: details.company = text
        case .department: details.department = text
        case .sinceMonth: details.sinceMonth = text.flatMap(Int.init)
        case .sinceYear: details.sinceYear = text.flatMap(Int.init)
        case .location: details.location = text
        case .timeZone: details.timeZoneIdentifier = text
        case .birthday: details.birthdayISO = text
        case .ageValue: details.typedAge = text.flatMap(Int.init)
        case .ageYear: details.typedAgeYear = text.flatMap(Int.init)
        case .gender: details.gender = text
        case .pronouns: details.pronouns = text
        case .languages: details.languages = text
        case .phone: details.phone = text
        case .note: details.note = text
        }
    }

    var sqlValue: (String?) -> MeetingChatSQL.Value {
        { text in
            guard let text else { return .null }
            return isInteger ? .integer(Int64(text) ?? 0) : .text(text)
        }
    }
}

// MARK: - 5. STORE
extension DictationStore {
    /// The folder a pre-details backup goes to when a test points the store at one of its own.
    static let personDetailsMigration = "meeting_person_details_v1"

    /// Whether the two details tables stand in this database. False after a backup that could
    /// not be made, until a later launch makes it.
    public func personDetailsAvailable() throws -> Bool {
        try withChatDatabase { db in try personDetailsTablesExist(db: db) }
    }

    func personDetailsTablesExist(db: OpaquePointer?) throws -> Bool {
        let names = try MeetingChatSQL.rows(
            "SELECT name FROM sqlite_master WHERE type='table' AND name IN ('meeting_person_details','meeting_person_custom_fields')",
            db: db
        ) { MeetingChatSQL.text($0, 0) }
        return names.count == 2
    }

    /// The folder dated backups of the database go to before the details tables are first
    /// created. A real library keeps them beside its own folder; a test library keeps them in
    /// the folder the test gave the store, or in the one it names itself.
    public var personDetailsBackupRoot: URL {
        if let personDetailsBackupRootOverride { return personDetailsBackupRootOverride }
        let support = databaseURL.deletingLastPathComponent()
        if support.lastPathComponent == "Skilled Transcriber" {
            return support.deletingLastPathComponent()
                .appendingPathComponent("Skilled Transcriber Backups", isDirectory: true)
        }
        return support.appendingPathComponent("Skilled Transcriber Backups", isDirectory: true)
    }

    /// Creates the details tables, with a dated copy of the database first when people already
    /// stand in it. A copy that fails leaves no tables and no migration mark, so the next
    /// launch tries again and the app still starts without the Details tab answering.
    func migratePersonDetails(db: OpaquePointer?) throws {
        do {
            if try personDetailsTablesExist(db: db) {
                try addCustomFieldGroupColumn(db: db)
                try MeetingChatSQL.execute(
                    "INSERT OR IGNORE INTO local_migrations VALUES(?,strftime('%s','now'))",
                    [.text(Self.personDetailsMigration)], db: db)
                return
            }
            let people = try MeetingChatSQL.rows(
                "SELECT 1 FROM meeting_people LIMIT 1", db: db) { _ in true }
            if !people.isEmpty {
                try backupDatabaseBeforePersonDetails(db: db)
            }
            // exec runs every statement in the string, where a bound execute runs only the first.
            try exec("""
                CREATE TABLE IF NOT EXISTS meeting_person_details (
                    person_id TEXT PRIMARY KEY REFERENCES meeting_people(id) ON DELETE CASCADE,
                    job_title TEXT, company TEXT, department TEXT,
                    since_month INTEGER, since_year INTEGER,
                    location TEXT, time_zone TEXT, birthday TEXT,
                    age_value INTEGER, age_year INTEGER,
                    gender TEXT, pronouns TEXT, languages TEXT, phone TEXT, note TEXT);
                CREATE TABLE IF NOT EXISTS meeting_person_custom_fields (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    person_id TEXT NOT NULL REFERENCES meeting_people(id) ON DELETE CASCADE,
                    label TEXT NOT NULL, value TEXT NOT NULL, position INTEGER NOT NULL,
                    "group" TEXT NOT NULL DEFAULT 'contact');
                CREATE INDEX IF NOT EXISTS idx_meeting_person_custom_fields_person
                    ON meeting_person_custom_fields(person_id, position, id);
                CREATE TABLE IF NOT EXISTS meeting_people_merge_details (
                    merge_id TEXT NOT NULL, field TEXT NOT NULL,
                    filled_value TEXT, previous_value TEXT,
                    custom_field_id INTEGER, custom_label TEXT, custom_value TEXT);
                CREATE INDEX IF NOT EXISTS idx_meeting_people_merge_details_merge
                    ON meeting_people_merge_details(merge_id);
                """, db: db)
            try MeetingChatSQL.execute(
                "INSERT OR IGNORE INTO local_migrations VALUES(?,strftime('%s','now'))",
                [.text(Self.personDetailsMigration)], db: db)
        } catch {
            // Nothing was recorded, so the next launch makes the copy and the tables again.
            return
        }
    }

    /// Adds the group column an own field stands in, when the table has none yet. A field
    /// written before the column stands takes the default group, and the column is additive,
    /// so a build that reads only label, value and position still opens the library.
    func addCustomFieldGroupColumn(db: OpaquePointer?) throws {
        let columns = try MeetingChatSQL.rows(
            "PRAGMA table_info(meeting_person_custom_fields)", db: db
        ) { MeetingChatSQL.text($0, 1) }
        guard !columns.contains("group") else { return }
        try MeetingChatSQL.execute("""
            ALTER TABLE meeting_person_custom_fields
            ADD COLUMN "group" TEXT NOT NULL DEFAULT 'contact'
            """, db: db)
    }

    /// One dated copy of the database through the SQLite backup call, into the backups folder.
    /// Throws when the folder cannot be made or the copy cannot be finished, before any table
    /// is created.
    func backupDatabaseBeforePersonDetails(db: OpaquePointer?) throws {
        let manager = FileManager.default
        let root = personDetailsBackupRoot
        try manager.createDirectory(at: root, withIntermediateDirectories: true,
                                    attributes: [.posixPermissions: 0o700])
        let stampFormatter = DateFormatter()
        stampFormatter.locale = Locale(identifier: "en_US_POSIX")
        stampFormatter.dateFormat = "yyyy-MM-dd-HHmmss"
        let stamp = stampFormatter.string(from: Date())
        var destination = root.appendingPathComponent(
            "transcriber-before-person-details-\(stamp).db")
        var suffix = 2
        while manager.fileExists(atPath: destination.path) {
            destination = root.appendingPathComponent(
                "transcriber-before-person-details-\(stamp)-\(suffix).db")
            suffix += 1
        }
        var output: OpaquePointer?
        let open = personDetailsBackupOpen ?? { path, handle in
            sqlite3_open_v2(path, handle, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil)
        }
        let close = personDetailsBackupClose ?? { sqlite3_close($0) }
        defer { _ = close(output) }
        guard open(destination.path, &output) == SQLITE_OK else {
            throw lastError(output)
        }
        guard let backup = sqlite3_backup_init(output, "main", db, "main") else { throw lastError(output) }
        let step = sqlite3_backup_step(backup, -1)
        let finished = sqlite3_backup_finish(backup)
        guard step == SQLITE_DONE, finished == SQLITE_OK else { throw lastError(output) }
    }

    // MARK: Reads

    /// The details of one person, with the email address the People table shows. An empty set
    /// stands for no row, no tables yet, or a person without typed details.
    public func personDetails(personID: String) throws -> PersonDetails {
        try withChatDatabase { db in
            guard try personDetailsTablesExist(db: db) else { return PersonDetails() }
            var details = try readDetailsRow(personID: personID, db: db)
            details.email = try shownEmail(personID: personID, db: db)
            return details
        }
    }

    /// The details of every person in one read, for the job title and company under each name.
    public func personDetailsByPerson() throws -> [String: PersonDetails] {
        try withChatDatabase { db in
            guard try personDetailsTablesExist(db: db) else { return [:] }
            let rows = try MeetingChatSQL.rows("""
                SELECT person_id, job_title, company, department, since_month, since_year,
                       location, time_zone, birthday, age_value, age_year,
                       gender, pronouns, languages, phone, note
                FROM meeting_person_details
                """, db: db) { statement in
                (MeetingChatSQL.text(statement, 0), Self.detailsFromRow(statement, offset: 1))
            }
            var result = Dictionary(rows, uniquingKeysWith: { first, _ in first })
            let customs = try MeetingChatSQL.rows("""
                SELECT person_id, id, label, value, position, "group" FROM meeting_person_custom_fields
                ORDER BY person_id, position, id
                """, db: db) { statement in
                (MeetingChatSQL.text(statement, 0),
                 PersonCustomField(id: sqlite3_column_int64(statement, 1),
                                   label: MeetingChatSQL.text(statement, 2),
                                   value: MeetingChatSQL.text(statement, 3),
                                   position: Int(sqlite3_column_int64(statement, 4)),
                                   group: PersonCustomFieldGroup(stored: MeetingChatSQL.text(statement, 5))))
            }
            for (personID, field) in customs {
                if result[personID] == nil { result[personID] = PersonDetails() }
                result[personID]?.customFields.append(field)
            }
            return result
        }
    }

    /// The departments already typed for people, for the choices of the Department field.
    public func personDetailDepartments() throws -> [String] {
        try withChatDatabase { db in
            guard try personDetailsTablesExist(db: db) else { return [] }
            return try MeetingChatSQL.rows("""
                SELECT DISTINCT department FROM meeting_person_details
                WHERE department IS NOT NULL AND department <> ''
                ORDER BY department COLLATE NOCASE
                """, db: db) { MeetingChatSQL.text($0, 0) }
        }
    }

    private func shownEmail(personID: String, db: OpaquePointer?) throws -> String? {
        let rows = try MeetingChatSQL.rows("""
            SELECT email FROM meeting_person_emails WHERE person_id = ?
            ORDER BY (source_identifier LIKE ?) DESC, email COLLATE NOCASE LIMIT 1
            """, [.text(personID), .text(MeetingPersonEmail.identifierPrefix + "%")], db: db) {
            MeetingChatSQL.text($0, 0)
        }
        return rows.first
    }

    /// Reads the stored columns of one person, without the shown email.
    func readDetailsRow(personID: String, db: OpaquePointer?) throws -> PersonDetails {
        var details = PersonDetails()
        let found = try MeetingChatSQL.rows("""
            SELECT job_title, company, department, since_month, since_year,
                   location, time_zone, birthday, age_value, age_year,
                   gender, pronouns, languages, phone, note
            FROM meeting_person_details WHERE person_id = ?
            """, [.text(personID)], db: db) { Self.detailsFromRow($0, offset: 0) }
        if let row = found.first { details = row }
        details.customFields = try MeetingChatSQL.rows("""
            SELECT id, label, value, position, "group" FROM meeting_person_custom_fields
            WHERE person_id = ? ORDER BY position, id
            """, [.text(personID)], db: db) { statement in
            PersonCustomField(id: sqlite3_column_int64(statement, 0),
                              label: MeetingChatSQL.text(statement, 1),
                              value: MeetingChatSQL.text(statement, 2),
                              position: Int(sqlite3_column_int64(statement, 3)),
                              group: PersonCustomFieldGroup(stored: MeetingChatSQL.text(statement, 4)))
        }
        return details
    }

    private static func detailsFromRow(_ statement: OpaquePointer?, offset: Int32) -> PersonDetails {
        func text(_ index: Int32) -> String? {
            let column = offset + index
            return sqlite3_column_type(statement, column) == SQLITE_NULL
                ? nil : MeetingChatSQL.text(statement, column)
        }
        var details = PersonDetails()
        details.jobTitle = text(0)
        details.company = text(1)
        details.department = text(2)
        details.sinceMonth = sqlite3_column_type(statement, offset + 3) == SQLITE_NULL ? nil : Int(sqlite3_column_int64(statement, offset + 3))
        details.sinceYear = sqlite3_column_type(statement, offset + 4) == SQLITE_NULL ? nil : Int(sqlite3_column_int64(statement, offset + 4))
        details.location = text(5)
        details.timeZoneIdentifier = text(6)
        details.birthdayISO = text(7)
        details.typedAge = sqlite3_column_type(statement, offset + 8) == SQLITE_NULL ? nil : Int(sqlite3_column_int64(statement, offset + 8))
        details.typedAgeYear = sqlite3_column_type(statement, offset + 9) == SQLITE_NULL ? nil : Int(sqlite3_column_int64(statement, offset + 9))
        details.gender = text(10)
        details.pronouns = text(11)
        details.languages = text(12)
        details.phone = text(13)
        details.note = text(14)
        return details
    }

    // MARK: Writes

    /// Writes the typed details of one person in one transaction, with the note only when the
    /// save holds one. A missing person, or one merged into another, refuses the save with
    /// the reason.
    public func savePersonDetails(personID: String, details: PersonDetails, today: Date = Date()) throws {
        var value = try PersonDetailsValues.normalized(details, today: today)
        try withChatDatabase { db in
            try MeetingChatSQL.transaction(db: db) {
                guard try personDetailsTablesExist(db: db) else {
                    throw DictationStoreError.invalidPersonDetail(PersonDetailsValues.detailsUnavailableMessage)
                }
                try requirePersonForDetails(personID: personID, db: db)
                // A save that holds no note leaves the stored note standing, so a form
                // without a note field cannot erase words typed in another form.
                if details.note == nil {
                    value.note = try readDetailsRow(personID: personID, db: db).note
                }
                if let email = value.email {
                    try writeManualEmail(personID: personID, to: email, db: db)
                }
                try writeDetailsRow(personID: personID, details: value, db: db)
            }
        }
        SpeakerNameChanges.post()
    }

    /// Writes only the note of one person, keeping every other typed detail.
    public func setPersonNote(personID: String, note: String, today: Date = Date()) throws {
        let cleaned = PersonDetailsValues.cleaned(note, limit: PersonDetailsValues.noteLimit)
        try withChatDatabase { db in
            try MeetingChatSQL.transaction(db: db) {
                guard try personDetailsTablesExist(db: db) else {
                    throw DictationStoreError.invalidPersonDetail(PersonDetailsValues.detailsUnavailableMessage)
                }
                try requirePersonForDetails(personID: personID, db: db)
                var details = try readDetailsRow(personID: personID, db: db)
                details.note = cleaned
                try writeDetailsRow(personID: personID, details: details, db: db)
            }
        }
        SpeakerNameChanges.post()
    }

    private func requirePersonForDetails(personID: String, db: OpaquePointer?) throws {
        let exists = try MeetingChatSQL.rows(
            "SELECT 1 FROM meeting_people WHERE id = ?", [.text(personID)], db: db) { _ in true }
        guard !exists.isEmpty else {
            throw DictationStoreError.invalidPersonDetail(PersonDetailsValues.personGoneMessage)
        }
        let merged = try MeetingChatSQL.rows("""
            SELECT 1 FROM meeting_people_merges WHERE source_id = ? AND undone = 0 LIMIT 1
            """, [.text(personID)], db: db) { _ in true }
        guard merged.isEmpty else {
            throw DictationStoreError.invalidPersonDetail(PersonDetailsValues.personMergedMessage)
        }
    }

    /// Stores the columns and own fields of one person, or removes both rows when nothing is
    /// typed any more, so an emptied person reads as a person without details.
    func writeDetailsRow(personID: String, details: PersonDetails, db: OpaquePointer?) throws {
        try MeetingChatSQL.execute(
            "DELETE FROM meeting_person_custom_fields WHERE person_id = ?", [.text(personID)], db: db)
        guard details.hasAnyDetail else {
            try MeetingChatSQL.execute(
                "DELETE FROM meeting_person_details WHERE person_id = ?", [.text(personID)], db: db)
            return
        }
        let columns = PersonDetailColumn.allCases
        let values: [MeetingChatSQL.Value] = [.text(personID)] + columns.map { column in
            column.sqlValue(column.text(in: details))
        }
        let marks = Array(repeating: "?", count: values.count).joined(separator: ",")
        try MeetingChatSQL.execute("""
            INSERT INTO meeting_person_details (person_id,\(columns.map(\.rawValue).joined(separator: ",")))
            VALUES (\(marks))
            ON CONFLICT(person_id) DO UPDATE SET
            \(columns.map { "\($0.rawValue)=excluded.\($0.rawValue)" }.joined(separator: ","))
            """, values, db: db)
        for field in details.customFields {
            try MeetingChatSQL.execute("""
                INSERT INTO meeting_person_custom_fields (person_id, label, value, position, "group")
                VALUES (?, ?, ?, ?, ?)
                """, [.text(personID), .text(field.label), .text(field.value),
                      .integer(Int64(field.position)), .text(field.group.rawValue)], db: db)
        }
    }

    /// Whether a typed detail stands for this person. The caller has checked the tables stand.
    func personHasTypedDetails(personID: String, db: OpaquePointer?) throws -> Bool {
        let rows = try MeetingChatSQL.rows("""
            SELECT 1 FROM meeting_person_details WHERE person_id = ? AND (\(Self.detailColumnsPresentSQL))
            UNION ALL SELECT 1 FROM meeting_person_custom_fields WHERE person_id = ? LIMIT 1
            """, [.text(personID), .text(personID)], db: db) { _ in true }
        return !rows.isEmpty
    }

    /// The columns of the details row that hold a value, as one SQL test.
    static let detailColumnsPresentSQL = PersonDetailColumn.allCases
        .map { "\($0.rawValue) IS NOT NULL" }.joined(separator: " OR ")

    // MARK: Merge

    /// What merging `sourceID` into `targetID` would keep and leave behind, for the words of
    /// the confirmation. Both people keep their own rows, so undo can restore what was filled
    /// and the source person keeps the details typed about them.
    public func personDetailsMergePreview(targetID: String, sourceID: String,
                                          today: Date = Date()) throws -> PersonDetailsMergePreview {
        try withChatDatabase { db in
            guard try personDetailsTablesExist(db: db) else { return PersonDetailsMergePreview() }
            let target = try readDetailsRow(personID: targetID, db: db)
            let source = try readDetailsRow(personID: sourceID, db: db)
            return Self.mergePreview(target: target, source: source, today: today)
        }
    }

    static func mergePreview(target: PersonDetails, source: PersonDetails,
                             today: Date) -> PersonDetailsMergePreview {
        var preview = PersonDetailsMergePreview()
        func consider(_ field: PersonDetailField, kept: String?, notCarried: String?) {
            switch (kept, notCarried) {
            case (nil, let value?):
                if preview.filledFields.contains(field) == false { preview.filledFields.append(field) }
                _ = value
            case (let keptValue?, let carried?) where keptValue != carried:
                preview.conflicts.append(PersonDetailsMergePreview.Conflict(
                    field: field, keptValue: keptValue, notCarriedValue: carried))
            default:
                break
            }
        }
        consider(.jobTitle, kept: target.jobTitle, notCarried: source.jobTitle)
        consider(.company, kept: target.company, notCarried: source.company)
        consider(.department, kept: target.department, notCarried: source.department)
        consider(.since,
                 kept: target.sinceLabel, notCarried: source.sinceLabel)
        if target.location == nil && target.timeZoneIdentifier == nil {
            if source.location != nil, preview.filledFields.contains(.location) == false {
                preview.filledFields.append(.location)
            }
            if source.timeZoneIdentifier != nil, preview.filledFields.contains(.timeZone) == false {
                preview.filledFields.append(.timeZone)
            }
        } else {
            if let kept = target.location, let carried = source.location, kept != carried {
                preview.conflicts.append(PersonDetailsMergePreview.Conflict(
                    field: .location, keptValue: kept, notCarriedValue: carried))
            }
            if let kept = target.timeZoneIdentifier, let carried = source.timeZoneIdentifier, kept != carried {
                preview.conflicts.append(PersonDetailsMergePreview.Conflict(
                    field: .timeZone, keptValue: kept, notCarriedValue: carried))
            }
        }
        consider(.age,
                 kept: PersonDetailsValues.ageLabel(target, today: today),
                 notCarried: PersonDetailsValues.ageLabel(source, today: today))
        consider(.gender, kept: target.gender, notCarried: source.gender)
        consider(.pronouns, kept: target.pronouns, notCarried: source.pronouns)
        consider(.languages, kept: target.languages, notCarried: source.languages)
        consider(.phone, kept: target.phone, notCarried: source.phone)
        let targetLabels = Set(target.customFields.map { $0.label.lowercased() })
        for field in source.customFields where !field.value.isEmpty {
            if targetLabels.contains(field.label.lowercased()) {
                let kept = target.customFields.first {
                    $0.label.lowercased() == field.label.lowercased()
                }?.value ?? ""
                preview.conflicts.append(PersonDetailsMergePreview.Conflict(
                    field: .custom(field.label), keptValue: kept, notCarriedValue: field.value))
            } else if preview.filledFields.contains(.custom(field.label)) == false {
                preview.filledFields.append(.custom(field.label))
            }
        }
        return preview
    }

    /// Fills the empty fields of the kept person from the other one inside the merge
    /// transaction, and journals each filled column so an undo takes back only a value that
    /// still stands as filled. Two notes are both kept, joined in the kept person's note.
    func mergePersonDetails(targetID: String, sourceID: String, mergeID: String,
                            db: OpaquePointer?) throws {
        var target = try readDetailsRow(personID: targetID, db: db)
        let source = try readDetailsRow(personID: sourceID, db: db)
        var journal: [(field: String, filled: String?, previous: String?)] = []
        func fill(_ column: PersonDetailColumn) {
            guard column.text(in: target) == nil, let value = column.text(in: source) else { return }
            journal.append((column.rawValue, value, nil))
            column.setText(value, in: &target)
        }
        let targetHadPlace = target.location != nil || target.timeZoneIdentifier != nil
        for column in PersonDetailColumn.allCases where column != .note {
            // A place and its time zone move as one pair, and an age stands in one of its two
            // forms, so neither takes the other's half from the source person.
            if column == .location || column == .timeZone {
                guard !targetHadPlace else { continue }
                fill(column)
                continue
            }
            if column == .ageYear, target.birthdayISO != nil || source.birthdayISO != nil { continue }
            if column == .ageValue, target.birthdayISO != nil || source.birthdayISO != nil { continue }
            fill(column)
        }
        if target.note == nil, let sourceNote = source.note {
            journal.append((PersonDetailColumn.note.rawValue, sourceNote, nil))
            target.note = sourceNote
        } else if let kept = target.note, let sourceNote = source.note, kept != sourceNote {
            let combined = kept + "\n\n" + sourceNote
            journal.append((PersonDetailColumn.note.rawValue, combined, kept))
            target.note = combined
        }
        try writeDetailsRow(personID: targetID, details: target, db: db)
        for entry in journal {
            try MeetingChatSQL.execute("""
                INSERT INTO meeting_people_merge_details
                    (merge_id, field, filled_value, previous_value)
                VALUES (?, ?, ?, ?)
                """, [.text(mergeID), .text(entry.field),
                      entry.filled.map(MeetingChatSQL.Value.text) ?? .null,
                      entry.previous.map(MeetingChatSQL.Value.text) ?? .null], db: db)
        }
        // Own fields join by label: a label the kept person lacks is added, in source order.
        let known = Set(try readDetailsRow(personID: targetID, db: db).customFields.map { $0.label.lowercased() })
        var position = (try readDetailsRow(personID: targetID, db: db).customFields.map(\.position).max() ?? -1) + 1
        for field in source.customFields where !known.contains(field.label.lowercased()) {
            try MeetingChatSQL.execute("""
                INSERT INTO meeting_person_custom_fields (person_id, label, value, position, "group")
                VALUES (?, ?, ?, ?, ?)
                """, [.text(targetID), .text(field.label), .text(field.value),
                      .integer(Int64(position)), .text(field.group.rawValue)], db: db)
            let newID = try MeetingChatSQL.rows("SELECT last_insert_rowid()", db: db) {
                sqlite3_column_int64($0, 0)
            }.first ?? 0
            try MeetingChatSQL.execute("""
                INSERT INTO meeting_people_merge_details
                    (merge_id, field, custom_field_id, custom_label, custom_value)
                VALUES (?, 'custom', ?, ?, ?)
                """, [.text(mergeID), .integer(newID), .text(field.label), .text(field.value)], db: db)
            position += 1
        }
    }

    /// Takes back what a merge filled, inside the undo transaction. A value edited since the
    /// merge stands, and so does an own field that was changed or removed since.
    func undoPersonDetailsMerge(mergeID: String, targetID: String, db: OpaquePointer?) throws {
        let entries = try MeetingChatSQL.rows("""
            SELECT field, filled_value, previous_value, custom_field_id, custom_label, custom_value
            FROM meeting_people_merge_details WHERE merge_id = ?
            """, [.text(mergeID)], db: db) { statement in
            (MeetingChatSQL.text(statement, 0),
             sqlite3_column_type(statement, 1) == SQLITE_NULL ? nil : MeetingChatSQL.text(statement, 1),
             sqlite3_column_type(statement, 2) == SQLITE_NULL ? nil : MeetingChatSQL.text(statement, 2),
             sqlite3_column_type(statement, 3) == SQLITE_NULL ? nil : sqlite3_column_int64(statement, 3),
             sqlite3_column_type(statement, 4) == SQLITE_NULL ? nil : MeetingChatSQL.text(statement, 4),
             sqlite3_column_type(statement, 5) == SQLITE_NULL ? nil : MeetingChatSQL.text(statement, 5))
        }
        for entry in entries {
            if entry.3 != nil {
                // A written details row rewrites its own fields under new row ids. The
                // person, label and value name the field, and a field changed after the
                // merge matches none of them. Only the last such field goes, since the merge
                // added one and put it at the end.
                try MeetingChatSQL.execute("""
                    DELETE FROM meeting_person_custom_fields
                    WHERE id = (SELECT id FROM meeting_person_custom_fields
                                WHERE person_id = ? AND label = ? AND value = ?
                                ORDER BY position DESC, id DESC LIMIT 1)
                    """, [.text(targetID), .text(entry.4 ?? ""), .text(entry.5 ?? "")], db: db)
                continue
            }
            guard let column = PersonDetailColumn(rawValue: entry.0) else { continue }
            var current = try readDetailsRow(personID: targetID, db: db)
            guard column.text(in: current) == entry.1 else { continue }
            column.setText(entry.2, in: &current)
            try writeDetailsRow(personID: targetID, details: current, db: db)
        }
    }
}

extension PersonDetails {
    var sinceLabel: String? {
        guard let sinceMonth, let sinceYear else { return nil }
        return PersonDetailsValues.sinceLabel(month: sinceMonth, year: sinceYear)
    }
}
