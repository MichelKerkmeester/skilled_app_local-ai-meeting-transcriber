// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Page Alerts
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The dialogs and the audio file drop that the list of meetings and the Folders page share.
import SwiftUI
import TranscriberCore

extension MeetingsView {
    func pageAlerts(_ content: some View, importsInto folder: Int64?) -> some View {
        content
        .modifier(MeetingsPageDrop(
            folderName: folder.flatMap { id in appState.folders.first { $0.id == id }?.name }
                ?? MeetingsCopy.ImportCopy.unfiled,
            importAudio: { controller.importAudioFileFromURL($0, folderID: folder) },
            openImport: { importRequest = ImportRequest(urls: $0) }))
        .transcriberDeleteDialog(
            isPresented: Binding(get: { folderToDelete != nil }, set: { if !$0 { folderToDelete = nil } }),
            title: MeetingsCopy.Alerts.deleteFolderTitle(folderToDelete?.name ?? ""),
            message: MeetingsCopy.Alerts.deleteFolderMessage(
                directMeetings: folderToDelete.flatMap { appState.directMeetingCountsByFolder[$0.id] } ?? 0),
            confirm: MeetingsCopy.Shared.delete
        ) {
            if let folder = folderToDelete { controller.deleteFolder(id: folder.id) }
        }
        .alert(MeetingsCopy.Alerts.renameMeetingQuestion, isPresented: Binding(get: { renameTarget != nil }, set: { if !$0 { renameTarget = nil } })) {
            TextField(MeetingsCopy.Alerts.meetingTitlePlaceholder, text: $renameText)
            Button(MeetingsCopy.Alerts.rename) {
                let title = renameText.trimmingCharacters(in: .whitespacesAndNewlines)
                if let meeting = renameTarget, !title.isEmpty, title != meeting.title {
                    let stored = controller.updateMeetingTitle(id: meeting.id, title: title)
                    showToast(MeetingsCopy.Alerts.renameToast(stored: stored, title: title))
                }
                renameTarget = nil
            }
            Button(MeetingsCopy.Shared.cancel, role: .cancel) { renameTarget = nil }
        }
        .transcriberDeleteDialog(
            isPresented: Binding(get: { deleteTarget != nil }, set: { if !$0 { deleteTarget = nil } }),
            title: MeetingCopy.Delete.title,
            message: MeetingCopy.Delete.message(meetingTitle: deleteTarget?.title ?? ""),
            confirm: MeetingCopy.Delete.button
        ) {
            // A refused delete shows its own error, so the page claims nothing.
            if let meeting = deleteTarget, controller.deleteMeeting(id: meeting.id) {
                showToast(MeetingsCopy.Alerts.deletedToast(meeting.title))
            }
        }
        .alert(MeetingsCopy.Alerts.newFolderQuestion, isPresented: Binding(get: { newFolderTarget != nil }, set: { if !$0 { newFolderTarget = nil } })) {
            TextField(MeetingsCopy.Alerts.folderNamePlaceholder, text: $newFolderName)
            Button(MeetingsCopy.Alerts.create) {
                let name = newFolderName.trimmingCharacters(in: .whitespacesAndNewlines)
                if let meeting = newFolderTarget, !name.isEmpty {
                    controller.createFolderAndMoveMeeting(name: name, meetingID: meeting.id)
                }
                newFolderTarget = nil
            }
            Button(MeetingsCopy.Shared.cancel, role: .cancel) { newFolderTarget = nil }
        } message: {
            Text(MeetingsCopy.Alerts.newFolderMessage)
        }
    }
}

/// Files held over the page draw an outline that names where they go. A recording imports as it
/// did, and text files, folders and Granola exports open the import sheet with them.
private struct MeetingsPageDrop: ViewModifier {
    let folderName: String
    let importAudio: (URL) -> Void
    let openImport: ([URL]) -> Void
    @State private var heldLabel: String?
    @Environment(\.meetingsHeldDrop) private var drawnLabel

    func body(content: Content) -> some View {
        content
            .overlay {
                if let label = heldLabel ?? drawnLabel { TranscriberPageDropOutline(label: label) }
            }
            .dropDestination(for: URL.self) { urls, _ in
                let drop = MeetingsDrop(urls)
                if !drop.sheetURLs.isEmpty { openImport(drop.sheetURLs) }
                if let audio = drop.audioURLs.first { importAudio(audio) }
                return !drop.sheetURLs.isEmpty || !drop.audioURLs.isEmpty
            } isTargeted: { held in
                // A drop target is not told what is held, but the drag pasteboard names it.
                let urls = NSPasteboard(name: .drag)
                    .readObjects(forClasses: [NSURL.self]) as? [URL] ?? []
                heldLabel = held ? MeetingsDrop.outlineLabel(urls, folderName: folderName) : nil
            }
    }
}

private struct MeetingsHeldDropKey: EnvironmentKey {
    static let defaultValue: String? = nil
}

extension EnvironmentValues {
    /// The outline's words in a picture, where nothing can be held over the page. Nil in the app.
    var meetingsHeldDrop: String? {
        get { self[MeetingsHeldDropKey.self] }
        set { self[MeetingsHeldDropKey.self] = newValue }
    }
}
