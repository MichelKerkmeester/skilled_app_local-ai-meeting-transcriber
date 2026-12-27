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
        .alert(MeetingsCopy.Alerts.deleteFolderTitle(folderToDelete?.name ?? ""), isPresented: Binding(get: { folderToDelete != nil }, set: { if !$0 { folderToDelete = nil } }),
               presenting: folderToDelete) { folder in
            Button(MeetingsCopy.Shared.delete, role: .destructive) { controller.deleteFolder(id: folder.id) }
            Button(MeetingsCopy.Shared.cancel, role: .cancel) {}
        } message: { folder in
            Text(MeetingsCopy.Alerts.deleteFolderMessage(
                directMeetings: appState.directMeetingCountsByFolder[folder.id] ?? 0))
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
        .alert(MeetingCopy.Delete.title, isPresented: Binding(get: { deleteTarget != nil }, set: { if !$0 { deleteTarget = nil } }),
               presenting: deleteTarget) { meeting in
            Button(MeetingCopy.Delete.button, role: .destructive) {
                // A refused delete shows its own error, so the page claims nothing.
                if controller.deleteMeeting(id: meeting.id) {
                    showToast(MeetingsCopy.Alerts.deletedToast(meeting.title))
                }
                deleteTarget = nil
            }
            Button(MeetingsCopy.Shared.cancel, role: .cancel) { deleteTarget = nil }
        } message: { meeting in
            Text(MeetingCopy.Delete.message(meetingTitle: meeting.title))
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
