// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Controller + Folders
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import TranscriberCore

@MainActor
extension TranscriberController {
    /// Drops every navigation and visible undo that names a folder the store no longer has.
    /// Registered filing closures also check the current tree before they write, so a stale
    /// undo does nothing instead of recreating a deleted place.
    func reconcileExternalFolderReferences() {
        guard let stored = try? dictationStore.listFolders() else { return }
        let folders = withoutPendingFolders(stored)
        let remaining = Set(folders.map(\.id))
        var gone: Set<Int64> = []
        if let selected = appState.selectedFolderID, !remaining.contains(selected) {
            gone.insert(selected)
            appState.selectedFolderID = nil
        }
        func survives(_ location: MeetingsFolderLocation) -> Bool {
            if case .folder(let folderID) = location { return remaining.contains(folderID) }
            return true
        }
        let history = appState.folderBrowserHistory
        let visited = [history.location] + history.back + history.forward
        gone.formUnion(visited.compactMap(\.folderID).filter { !remaining.contains($0) })
        appState.folderBrowserHistory = FolderBrowserHistory(
            location: survives(history.location) ? history.location : .library,
            back: history.back.filter(survives),
            forward: history.forward.filter(survives)
        )
        let pages = appState.pageVisits.all
        gone.formUnion(pages.compactMap(\.location.folderID).filter { !remaining.contains($0) })
        // The visits of a folder that only waits to be deleted stay, so an undo finds them.
        let stillStored = Set(stored.map(\.id))
        appState.foldersPage.reconcile(folderIDs: remaining, meetingIDs: nil)
        guard !gone.isEmpty else { return }
        appState.pageVisits.keep { $0.surviving(goneMeetings: [], goneFolders: gone.subtracting(stillStored)) }
        appState.filingNotice = nil
    }
}
