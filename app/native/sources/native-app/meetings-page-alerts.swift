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
        .alert("Delete folder?", isPresented: Binding(get: { folderToDelete != nil }, set: { if !$0 { folderToDelete = nil } }),
               presenting: folderToDelete) { folder in
            Button("Delete", role: .destructive) { controller.deleteFolder(id: folder.id) }
            Button("Cancel", role: .cancel) {}
        } message: { folder in
            Text("Delete \(folder.name)? Its meetings move to Unfiled. Subfolders are kept.")
        }
        .alert("Rename meeting", isPresented: Binding(get: { renameTarget != nil }, set: { if !$0 { renameTarget = nil } })) {
            TextField("Meeting title", text: $renameText)
            Button("Rename") {
                let title = renameText.trimmingCharacters(in: .whitespacesAndNewlines)
                if let meeting = renameTarget, !title.isEmpty, title != meeting.title {
                    controller.updateMeetingTitle(id: meeting.id, title: title)
                    showToast("Renamed to \(title)")
                }
                renameTarget = nil
            }
            Button("Cancel", role: .cancel) { renameTarget = nil }
        }
        .alert(MeetingCopy.Delete.title, isPresented: Binding(get: { deleteTarget != nil }, set: { if !$0 { deleteTarget = nil } }),
               presenting: deleteTarget) { meeting in
            Button(MeetingCopy.Delete.button, role: .destructive) {
                controller.deleteMeeting(id: meeting.id)
                showToast("Deleted \(meeting.title)")
                deleteTarget = nil
            }
            Button("Cancel", role: .cancel) { deleteTarget = nil }
        } message: { meeting in
            Text(MeetingCopy.Delete.message(meetingTitle: meeting.title))
        }
        .alert("New folder", isPresented: Binding(get: { newFolderTarget != nil }, set: { if !$0 { newFolderTarget = nil } })) {
            TextField("Folder name", text: $newFolderName)
            Button("Create") {
                let name = newFolderName.trimmingCharacters(in: .whitespacesAndNewlines)
                if let meeting = newFolderTarget, !name.isEmpty {
                    controller.createFolderAndMoveMeeting(name: name, meetingID: meeting.id)
                }
                newFolderTarget = nil
            }
            Button("Cancel", role: .cancel) { newFolderTarget = nil }
        } message: {
            Text("Create a new folder and move this meeting into it.")
        }
    }
}
