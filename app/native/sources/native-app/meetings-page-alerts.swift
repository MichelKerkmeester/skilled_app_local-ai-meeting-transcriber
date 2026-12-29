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
        .onDrop(of: ["public.file-url"], isTargeted: nil) { providers in
            guard let provider = providers.first else { return false }
            provider.loadItem(forTypeIdentifier: "public.file-url", options: nil) { item, _ in
                guard let data = item as? Data,
                      let urlString = String(data: data, encoding: .utf8),
                      let url = URL(string: urlString) else { return }
                guard AudioFileImportController.isSupportedFileURL(url) else { return }
                DispatchQueue.main.async {
                    controller.importAudioFileFromURL(url, folderID: folder)
                }
            }
            return true
        }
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
