// ───────────────────────────────────────────────────────────────
// MODULE: Folders Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

/// The visible words of the Folders page, grouped by the part that speaks them.
enum FoldersCopy {
    static let allFolders = "All folders"
    static let newFolder = "New folder"
    static let folders = "Folders"
    static let meetings = "Meetings"
    static let openNotes = "Open notes"
    static let openMeeting = "Open meeting"
    static let today = "Today"

    enum Header {
        static let createFolderHelp = "Create a folder"
        static let searchPlaceholder = "Search meetings and folders…"
        static let zeroLength = "0m"

        static func backHelp(_ shortcut: String) -> String { "Back to Meetings (\(shortcut))" }
        static func facts(meetings count: String, length: String) -> String { "\(count) · \(length)" }
    }

    enum List {
        static let unfiled = "Unfiled"
        static let previewWidth = "Preview width"
    }

    enum Actions {
        static let sidebarOrder = "Sidebar order"
        static let export = "Export"
        static let new = "New"
        static let closeFolder = "Close folder"
        static let openFolder = "Open folder"
        static let showOlder = "Show older"
        static let openFoldersInOneList = "Open folders in one list"
    }

    enum Filing {
        static func moveFailedTitle(_ name: String) -> String { "Couldn't move \(name)" }
        static func moveFailedMessage(_ detail: String) -> String {
            "The folder is still where it was. \(detail)"
        }
        static func renameFailedTitle(_ name: String) -> String { "Couldn't rename \(name)" }
        static func renameFailedMessage(_ detail: String) -> String {
            "The folder keeps its name. \(detail)"
        }
    }
}
