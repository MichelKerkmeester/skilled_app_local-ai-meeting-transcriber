// ───────────────────────────────────────────────────────────────
// MODULE: Folders Page Drag
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// What the rows of the Folders page tell a running drag, and the preview that follows the dragged
// meeting.
import SwiftUI
import TranscriberCore

/// The motion of a folder that opens under a meeting held over it. Reduce Motion keeps the
/// open instant and only the motion does the reveal.
enum FolderDropReveal {
    static func animation(reduceMotion: Bool) -> Animation? {
        TranscriberMotion.animation(TranscriberMotion.reveal, reduceMotion: reduceMotion)
    }
}

extension MeetingsView {
    private func foldersBranch(_ id: Int64?) -> Set<Int64> {
        guard let id else { return [] }
        return Set(FolderBrowserLogic.ancestorChain(of: id, in: appState.folders).map(\.id))
    }

    /// A folder or Unfiled takes a drop. A closed one opens under a resting meeting.
    func foldersDropPlate(folderID: Int64?) -> FolderDropPlate {
        // A search opens the folders it needs and keeps them so.
        let searching = !foldersQuery.trimmingCharacters(in: .whitespaces).isEmpty
        return FolderDropPlate(
            spot: FolderDropSpot(surface: .page, folderID: folderID), surface: .page,
            branch: foldersBranch(folderID),
            opening: FolderDropOpening(
                isClosed: { !searching && !appState.foldersPage.open.contains(folderID) },
                open: {
                    withAnimation(FolderDropReveal.animation(reduceMotion: reduceMotion)) {
                        _ = appState.foldersPage.open.insert(folderID)
                    }
                },
                close: {
                    appState.foldersPage.open.remove(folderID)
                    appState.foldersPage.showsAll.remove(folderID)
                }))
    }

    /// A meeting or the row of older ones takes no drop. It belongs to the branch of its folder,
    /// which is where the line of a new order stands.
    func foldersMemberPlate(_ row: FoldersTree.Row) -> FolderDropPlate {
        let folderID: Int64?
        if case .folder(let id)? = row.parent { folderID = id } else { folderID = nil }
        return FolderDropPlate(surface: .page, branch: foldersBranch(folderID))
    }
}

/// The preview of the page, which alone reads the dragged meeting, so a drag redraws no other part.
struct FolderDragPreview<Content: View>: View {
    let session: FolderDragSession
    @ViewBuilder let content: (Int64?) -> Content

    var body: some View {
        if case .meeting(let id, _)? = session.source {
            content(id)
        } else {
            content(nil)
        }
    }
}
