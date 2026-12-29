// ───────────────────────────────────────────────────────────────
// MODULE: Import Meetings Model
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// What the import sheet and the page drop decide, apart from drawing. Nothing here writes.
import Foundation
import TranscriberCore

/// What a chosen or dropped file is, by its name. A folder is read for its text files.
enum ImportFileKind: Equatable {
    case granola, text, folder, audio, unsupported

    static let granolaExtensions: Set<String> = ["zip", "csv"]

    static func of(_ url: URL) -> ImportFileKind {
        var isDirectory: ObjCBool = false
        if FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory), isDirectory.boolValue {
            return .folder
        }
        let name = url.pathExtension.lowercased()
        if granolaExtensions.contains(name) { return .granola }
        if FileImport.supportedExtensions.contains(name) { return .text }
        if AudioFileImportController.supportedExtensions.contains(name) { return .audio }
        return .unsupported
    }

    var goesToSheet: Bool { self == .granola || self == .text || self == .folder }
}

/// The files a person has put in the sheet, before anything is read.
struct ImportChosenFiles: Equatable {
    private(set) var urls: [URL] = []
    /// The names of the files of the last addition that the sheet does not take.
    private(set) var refused: [String] = []

    var isEmpty: Bool { urls.isEmpty }

    mutating func add(_ added: [URL]) {
        refused = []
        for url in added {
            let file = url.standardizedFileURL
            guard ImportFileKind.of(file).goesToSheet else {
                refused.append(file.lastPathComponent)
                continue
            }
            if !urls.contains(file) { urls.append(file) }
        }
    }

    mutating func remove(at index: Int) {
        guard urls.indices.contains(index) else { return }
        urls.remove(at: index)
        refused = []
    }

    var granolaURLs: [URL] { urls.filter { ImportFileKind.of($0) == .granola } }
    var textURLs: [URL] { urls.filter { ImportFileKind.of($0) != .granola } }

    var refusedMessage: String? {
        refused.isEmpty ? nil : MeetingsCopy.ImportCopy.refused(refused)
    }
}

/// What was read, with the changes the person makes to it before the import.
struct ImportPreview: Equatable {
    var granola: [GranolaImportRecord] = []
    /// Granola ids that an earlier import stored, so the button does not count them.
    var importedGranola: Set<String> = []
    var files = FileImportPreview(items: [])
    /// The date text of a row while it is not the written form of its date.
    private(set) var typedDates: [String: String] = [:]
    /// Rows whose typed date cannot be read. They are not taken.
    private(set) var badDates: Set<String> = []

    init(granola: [GranolaImportRecord] = [], importedGranola: Set<String> = [],
         files: FileImportPreview = FileImportPreview(items: [])) {
        self.granola = granola
        self.importedGranola = importedGranola
        self.files = files
    }

    static func == (lhs: ImportPreview, rhs: ImportPreview) -> Bool {
        lhs.granola.map(\.id) == rhs.granola.map(\.id)
            && lhs.importedGranola == rhs.importedGranola && lhs.files == rhs.files
            && lhs.typedDates == rhs.typedDates
    }

    var newGranolaCount: Int { Set(granola.map(\.id)).subtracting(importedGranola).count }
    var readyFileCount: Int { itemsToImport.filter(\.isReadyToImport).count }

    /// The items as they go to the store: a row with an unreadable date is left out.
    var itemsToImport: [FileImportPreviewItem] {
        files.items.map { item in
            var copy = item
            if badDates.contains(item.id) { copy.isIncluded = false }
            return copy
        }
    }
    /// The number the button names, which is the number that will be stored.
    var takenCount: Int { newGranolaCount + readyFileCount }
    var foundCount: Int { granola.count + files.items.count }

    /// Included files that still wait for a date.
    var waitingForDateCount: Int {
        files.items.filter { $0.isIncluded && !$0.alreadyImported && $0.date == nil }.count
    }

    var importedBeforeCount: Int {
        files.items.filter(\.alreadyImported).count + granola.filter { importedGranola.contains($0.id) }.count
    }

    var isEmpty: Bool { granola.isEmpty && files.items.isEmpty }

    func item(_ id: String) -> FileImportPreviewItem? { files.items.first { $0.id == id } }

    mutating func update(_ id: String, _ change: (inout FileImportPreviewItem) -> Void) {
        guard let index = files.items.firstIndex(where: { $0.id == id }) else { return }
        change(&files.items[index])
    }

    func dateText(for item: FileImportPreviewItem) -> String {
        typedDates[item.id] ?? ImportDateText.written(item.date)
    }

    /// Takes a typed date as soon as it reads as one, so the button's number is always current.
    mutating func type(date text: String, for id: String) {
        guard let item = item(id), text != dateText(for: item) else { return }
        typedDates[id] = text
        let parsed = ImportDateText.parse(text).flatMap { day -> Date? in
            (1900...2200).contains(Calendar.current.component(.year, from: day)) ? day : nil
        }
        guard let day = parsed else {
            badDates.insert(id)
            return
        }
        badDates.remove(id)
        update(id) { $0.setDate(ImportDateText.merged(day, into: $0)) }
    }

    /// Takes the file's change date, which is only ever offered and never taken by itself.
    mutating func useSuggestedDate(_ id: String) {
        typedDates[id] = nil
        badDates.remove(id)
        update(id) { item in
            if let suggested = item.suggestedDate { item.setDate(suggested) }
        }
    }

    /// The row the arrows move to, or nil at either end.
    func neighbor(of id: String, by offset: Int) -> String? {
        let open = files.items.filter { !$0.alreadyImported }.map(\.id)
        guard let index = open.firstIndex(of: id), open.indices.contains(index + offset) else { return nil }
        return open[index + offset]
    }

    /// Where the meetings will land, said before the click.
    var folderNames: [String] {
        var names: [String] = []
        if !files.items.isEmpty { names.append(MeetingsCopy.ImportCopy.importedFolder) }
        if !granola.isEmpty { names.append(MeetingsCopy.ImportCopy.granolaFolder) }
        return names
    }
}

/// The date field of a preview row: the long form to read, and the three typed forms to take.
enum ImportDateText {
    static func written(_ date: Date?, calendar: Calendar = .current) -> String {
        guard let date else { return "" }
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "d MMMM yyyy"
        return formatter.string(from: date)
    }

    static func parse(_ text: String, calendar: Calendar = .current,
                      locale: Locale = .autoupdatingCurrent) -> Date? {
        TranscriberCalendarLogic.parse(text, calendar: calendar, locale: locale)
    }

    static var errorExample: String {
        var parts = DateComponents()
        parts.year = 2026; parts.month = 12; parts.day = 28
        return written(Calendar.current.date(from: parts))
    }

    /// The new date of a typed day. A known time of day is kept, otherwise the day stands at noon.
    static func merged(_ day: Date, into item: FileImportPreviewItem,
                       calendar: Calendar = .current) -> Date {
        var parts = calendar.dateComponents([.year, .month, .day], from: day)
        if item.hasKnownTime, let old = item.date {
            let time = calendar.dateComponents([.hour, .minute, .second], from: old)
            parts.hour = time.hour; parts.minute = time.minute; parts.second = time.second
        } else {
            parts.hour = 12
        }
        return calendar.date(from: parts) ?? day
    }
}

/// The footer of the sheet in each state. Return belongs to the one forward action and Escape to
/// Cancel, except while a row field is being typed in, where Return commits the field only.
struct ImportFooter: Equatable {
    enum Action: Equatable {
        case cancel, preview, back, importMeetings, done
    }

    enum Key: Equatable {
        case returnKey, escape
    }

    struct Item: Equatable {
        let action: Action
        let title: String
        var isPrimary = false
        var key: Key? = nil
        var isEnabled = true
    }

    let showsPrivacyNote: Bool
    let showsProgress: Bool
    /// The way back to the chosen files, on the left once the meetings are listed.
    let leading: Item?
    let trailing: [Item]

    static func resolve(hasFiles: Bool, preview: ImportPreview?, isDone: Bool, isBusy: Bool,
                        isEditing: Bool = false) -> ImportFooter {
        let copy = MeetingsCopy.ImportCopy.self
        let cancel = Item(action: .cancel, title: MeetingsCopy.Shared.cancel, key: .escape)
        if isDone {
            return ImportFooter(
                showsPrivacyNote: !isBusy, showsProgress: isBusy, leading: nil,
                trailing: [Item(action: .done, title: copy.done, isPrimary: true, key: .returnKey)])
        }
        if let preview {
            let count = preview.takenCount
            return ImportFooter(
                showsPrivacyNote: false, showsProgress: isBusy,
                leading: isBusy ? nil : Item(action: .back, title: copy.changeFiles),
                trailing: [cancel, Item(action: .importMeetings, title: copy.importButton(count),
                                        isPrimary: true, key: isEditing ? nil : .returnKey,
                                        isEnabled: count > 0 && !isBusy)])
        }
        return ImportFooter(
            showsPrivacyNote: !isBusy, showsProgress: isBusy, leading: nil,
            trailing: [cancel, Item(action: .preview, title: copy.previewButton, isPrimary: true,
                                    key: .returnKey, isEnabled: hasFiles && !isBusy)])
    }
}

/// What a dropped selection does on the Meetings page, and the words of the outline.
struct MeetingsDrop: Equatable {
    var sheetURLs: [URL] = []
    var audioURLs: [URL] = []

    init(_ urls: [URL]) {
        for url in urls {
            switch ImportFileKind.of(url) {
            case .granola, .text, .folder: sheetURLs.append(url)
            case .audio: audioURLs.append(url)
            case .unsupported: break
            }
        }
    }

    /// The place a held selection goes to. A recording goes to the folder on screen, a text file
    /// to Imported and a Granola export to Granola, as the importers do.
    static func outlineLabel(_ urls: [URL], folderName: String) -> String {
        let copy = MeetingsCopy.ImportCopy.self
        let kinds = Set(urls.map(ImportFileKind.of)).subtracting([.unsupported])
        if kinds.isEmpty { return urls.isEmpty ? copy.dropInto(folderName) : copy.dropRefused }
        if kinds == [.audio] { return copy.dropInto(folderName) }
        if kinds == [.granola] { return copy.dropInto(copy.granolaFolder) }
        if kinds.isSubset(of: [.text, .folder]) { return copy.dropInto(copy.importedFolder) }
        return copy.dropMixed
    }
}

extension FileImportPreviewItem {
    /// The warnings still true of the row: a date the person gave settles the date warnings.
    var shownWarnings: [FileImportWarning] {
        guard date != nil else { return warnings }
        return warnings.filter { ![.noDate, .suggestedDate, .unclearDate].contains($0.code) }
    }
}
