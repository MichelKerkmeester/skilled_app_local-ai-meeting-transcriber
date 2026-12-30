// ───────────────────────────────────────────────────────────────
// MODULE: Controller Pending Delete
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// What the pages call to delete something that can be taken back, and what they leave out while it
// waits. The real deletes stay where they were and run when the seconds are over.
import AppKit
import TranscriberCore

/// Where the person stood, so an undo can stand there again.
private struct PendingDeletePlace {
    let tab: DashboardTab
    let meetingID: Int64?
    let navigation: MeetingsNavigationState
    let folderID: Int64?
    let history: FolderBrowserHistory
    let page: FoldersPageState

    @MainActor
    init(_ state: AppState) {
        tab = state.selectedTab
        meetingID = state.selectedMeetingID
        navigation = state.meetingsNavigationState
        folderID = state.selectedFolderID
        history = state.folderBrowserHistory
        page = state.foldersPage
    }
}

@MainActor
extension TranscriberController {
    // MARK: - 1. ASKING

    /// False when the meeting cannot be deleted, such as one that records or is processing.
    @discardableResult
    func requestDeleteMeeting(id: Int64, restore: @escaping @MainActor () -> Void = {}) -> Bool {
        guard !pendingDeletes.hides(.meeting, id), let meeting = meeting(id: id),
              canDeleteMeeting(meeting) else { return false }
        let before = PendingDeletePlace(appState)
        if appState.selectedMeetingID == id {
            appState.selectedMeetingID = nil
            appState.selectedMeetingRecord = nil
            if case .document(let selected) = appState.meetingsNavigationState, selected == id {
                appState.meetingsNavigationState = .browser
            }
        }
        if appState.foldersPage.chosen?.meetingID == id {
            appState.foldersPage.clearChoice()
            appState.foldersPage.panelOpen = false
        }
        var left = PendingDeletePlace(appState)
        pendingDeletes.add(PendingDelete(
            kind: .meeting, ids: [String(id)],
            // Asked again at the end: a meeting that records or processes by then stays.
            commit: { [weak self] in _ = self?.deleteMeeting(id: id) },
            restore: { [weak self] in self?.restorePlace(before, left: left); restore() }))
        // Read again: hiding the row may have closed a folder or moved the page's choice.
        left = PendingDeletePlace(appState)
        return true
    }

    func requestDeleteFolder(id: Int64, fromSidebar: Bool = false) {
        guard !pendingDeletes.hides(.folder, id), appState.folders.contains(where: { $0.id == id }) else { return }
        let before = PendingDeletePlace(appState)
        let listShowedIt = fromSidebar && appState.selectedTab == .meetings
            && (appState.meetingsNavigationState == .browser || appState.meetingsNavigationState == .folders)
            && (appState.selectedFolderID == id || appState.folderBrowserLocation == .folder(id))
        var left = before
        pendingDeletes.add(PendingDelete(
            kind: .folder, ids: [String(id)],
            commit: { [weak self] in self?.deleteFolder(id: id, announces: false) },
            restore: { [weak self] in self?.restorePlace(before, left: left) }))
        if listShowedIt { showMeetingsHome() }
        left = PendingDeletePlace(appState)
    }

    func requestDeleteDictation(id: Int64, restore: @escaping @MainActor () -> Void = {}) {
        pendingDeletes.add(PendingDelete(
            kind: .dictation, ids: [String(id)],
            commit: { [weak self] in _ = self?.deleteDictation(id: id) },
            restore: restore))
    }

    /// `words` is the number of rows deleted; `ids` holds every form of them.
    func requestRemoveCustomWords(ids: Set<UUID>, words: Int, restore: @escaping @MainActor () -> Void = {}) {
        pendingDeletes.add(PendingDelete(
            kind: .word, ids: Set(ids.map(\.uuidString)), count: max(words, 1),
            commit: { [weak self] in self?.removeCustomWords(ids: ids) },
            restore: restore))
    }

    func requestDeleteMeetingTemplate(id: String, then: @escaping @MainActor () -> Void = {},
                                      restore: @escaping @MainActor () -> Void = {}) {
        pendingDeletes.add(PendingDelete(
            kind: .template, ids: [id],
            commit: { [weak self] in
                if self?.deleteCustomMeetingTemplate(id: id, announces: false) == true { then() }
            },
            restore: restore))
    }

    func requestDeleteCleanupPrompt(id: String) {
        pendingDeletes.add(PendingDelete(
            kind: .cleanupPrompt, ids: [id],
            commit: { [weak self] in self?.deleteTranscriptCleanupPrompt(id: id) }))
    }

    func requestRemoveDictationFormattingTemplate(id: String) {
        pendingDeletes.add(PendingDelete(
            kind: .formattingTemplate, ids: [id],
            commit: { [weak self] in self?.removeDictationFormattingTemplate(id: id) }))
    }

    func requestRemoveDictationFormattingApp(bundleID: String) {
        pendingDeletes.add(PendingDelete(
            kind: .formattingRule, ids: [bundleID],
            commit: { [weak self] in self?.removeDictationFormattingApp(bundleID: bundleID) }))
    }

    func requestDeleteChat(id: UUID, in coordinator: MeetingChatCoordinator) {
        coordinator.pendingDeletes = pendingDeletes
        let wasOpen = coordinator.selectedSessionID == id
        pendingDeletes.add(PendingDelete(
            kind: .chat, ids: [id.uuidString],
            commit: { coordinator.commitDelete(id: id) },
            restore: {
                if wasOpen, coordinator.selectedSessionID == nil { coordinator.selectChat(id: id) }
            }))
        if wasOpen { coordinator.leaveChat() }
    }

    func requestDeleteVoiceSample(id: Int64, personID: String?, in model: PeopleViewModel) {
        model.pendingDeletes = pendingDeletes
        pendingDeletes.add(PendingDelete(
            kind: .voiceSample, ids: [String(id)],
            commit: { [weak self] in
                guard !model.commitDeleteSample(id: id, personID: personID) else { return }
                self?.noteDeleteFailed(MeetingsCopy.Shared.voiceSampleNotDeleted,
                                       stays: MeetingsCopy.Shared.voiceSampleStays) {
                    _ = model.commitDeleteSample(id: id, personID: personID)
                }
            }))
    }

    func requestDiscardFailedDictation(_ record: FailedDictation) {
        guard appState.recoveringDictationID == nil, appState.activeAudioImportCount == 0 else { return }
        pendingDeletes.add(PendingDelete(
            kind: .failedDictation, ids: [record.id.uuidString],
            commit: { [weak self] in self?.commitDiscardFailedDictation(record) }))
    }

    var shownFailedDictations: [FailedDictation] {
        let hidden = pendingDeletes.ids(.failedDictation)
        return appState.failedDictations.filter { !hidden.contains($0.id.uuidString) }
    }

    /// Puts back each part of the place the person has not moved on from since the delete.
    private func restorePlace(_ before: PendingDeletePlace, left: PendingDeletePlace) {
        guard appState.selectedTab == left.tab else { return }
        if appState.meetingsNavigationState == left.navigation {
            appState.meetingsNavigationState = before.navigation
            appState.selectedMeetingID = before.meetingID
        }
        if appState.selectedFolderID == left.folderID { appState.selectedFolderID = before.folderID }
        if appState.folderBrowserHistory == left.history { appState.folderBrowserHistory = before.history }
        var page = appState.foldersPage
        if page.chosen == left.page.chosen, page.chosenWeekEvent == left.page.chosenWeekEvent {
            page.chosen = before.page.chosen
            page.chosenWeekEvent = before.page.chosenWeekEvent
        }
        if page.panelOpen == left.page.panelOpen { page.panelOpen = before.page.panelOpen }
        if page.open == left.page.open { page.open = before.page.open }
        if page.scope == left.page.scope { page.scope = before.page.scope }
        appState.foldersPage = page
        refreshLibrary()
    }

    // MARK: - 2. SHOWING

    func makePendingDeletes() -> PendingDeletes {
        let pending = PendingDeletes()
        pending.undoManager = { [weak self] in self?.filingUndoManager() }
        pending.changed = { [weak self] in self?.showPendingDeletes() }
        return pending
    }

    private func showPendingDeletes() {
        // The reads behind the calendar and a person's timeline leave the waiting meetings out.
        PendingDeleteRegistry.hide(meetings: Set(pendingDeletes.ids(.meeting).compactMap { Int64($0) }),
                                   databaseURL: dictationStore.resolvedDatabaseURL)
        let hidden = hiddenSearchResults
        let worker = globalSearchWorker
        Task { await worker.hide(hidden) }
        publishConfig()
        if !pendingDeletes.ids(.folder).isEmpty { reconcileExternalFolderReferences() }
        refreshLibrary()
        appState.announceLibraryRows()
        refreshStatusMenu()
    }

    /// Another writer, such as the command line or iCloud, may remove a waiting item. A read
    /// that fails says nothing, so its item keeps waiting.
    func forgetVanishedPendingDeletes() {
        guard !pendingDeletes.isEmpty else { return }
        var folders: Set<String>?
        pendingDeletes.forgetVanished { delete in
            switch delete.kind {
            case .meeting, .dictation:
                return delete.ids.compactMap { Int64($0) }.allSatisfy { id in
                    do {
                        return delete.kind == .meeting
                            ? try dictationStore.meeting(id: id) == nil
                            : try dictationStore.dictation(id: id) == nil
                    } catch { return false }
                }
            case .folder:
                folders = folders ?? (try? dictationStore.listFolders()).map { Set($0.map { String($0.id) }) }
                return folders.map(delete.ids.isDisjoint) ?? false
            case .word:
                return delete.ids.isDisjoint(with: config.customWords.map(\.id.uuidString))
            case .template:
                return delete.ids.isDisjoint(with: config.customMeetingTemplates.map(\.id))
            case .cleanupPrompt:
                return delete.ids.isDisjoint(with: config.customTranscriptCleanupPrompts.map(\.id))
            case .formattingTemplate:
                return delete.ids.isDisjoint(with: config.dictationFormattingTemplates.map(\.id))
            case .formattingRule:
                return delete.ids.isDisjoint(with: config.dictationAppFormattingRules.map(\.bundleID))
            default:
                return false
            }
        }
    }

    /// The search results that wait to be deleted, as `kind:id`.
    var hiddenSearchResults: Set<String> {
        Set(pendingDeletes.ids(.meeting).map { "meeting:" + $0 })
            .union(pendingDeletes.ids(.dictation).flatMap { ["dictation:" + $0, "command:" + $0] })
            .union(pendingDeletes.ids(.chat).map { "chat:" + $0 })
    }

    /// The settings as the pages show them, without what waits to be deleted.
    func withoutPendingDeletes(_ config: AppConfig) -> AppConfig {
        guard !pendingDeletes.isEmpty else { return config }
        var shown = config
        let words = pendingDeletes.ids(.word)
        shown.customWords.removeAll { words.contains($0.id.uuidString) }
        let templates = pendingDeletes.ids(.template)
        shown.customMeetingTemplates.removeAll { templates.contains($0.id) }
        if templates.contains(shown.defaultMeetingTemplateID) { shown.defaultMeetingTemplateID = MeetingTemplates.autoID }
        let prompts = pendingDeletes.ids(.cleanupPrompt)
        shown.customTranscriptCleanupPrompts.removeAll { prompts.contains($0.id) }
        if prompts.contains(shown.activeTranscriptCleanupPromptId) {
            shown.activeTranscriptCleanupPromptId = TranscriptCleanupPrompts.defaultID
        }
        let styles = pendingDeletes.ids(.formattingTemplate)
        shown.dictationFormattingTemplates.removeAll { styles.contains($0.id) }
        let apps = pendingDeletes.ids(.formattingRule)
        shown.dictationAppFormattingRules.removeAll { apps.contains($0.bundleID) }
        return shown
    }

    func withoutPendingFolders(_ folders: [MeetingFolder]) -> [MeetingFolder] {
        let hidden = Set(pendingDeletes.ids(.folder).compactMap { Int64($0) })
        guard !hidden.isEmpty else { return folders }
        let parents = Dictionary(folders.map { ($0.id, $0.parentID) }, uniquingKeysWith: { first, _ in first })
        return folders.filter { !hidden.contains($0.id) }.map { folder in
            // A subfolder is kept and moves up, as the real delete moves it.
            var parent = folder.parentID
            var seen: Set<Int64> = []
            while let id = parent, hidden.contains(id), seen.insert(id).inserted { parent = parents[id] ?? nil }
            guard parent != folder.parentID else { return folder }
            return MeetingFolder(id: folder.id, name: folder.name, parentID: parent, createdAt: folder.createdAt)
        }
    }

    /// Takes what waits out of the rows a read just published.
    func hidePendingDeletes() {
        forgetVanishedPendingDeletes()
        guard !pendingDeletes.isEmpty else { return }
        let meetings = Set(pendingDeletes.ids(.meeting).compactMap { Int64($0) })
        let dictations = Set(pendingDeletes.ids(.dictation).compactMap { Int64($0) })
        let folders = Set(pendingDeletes.ids(.folder).compactMap { Int64($0) })

        appState.timelineRows = withoutPendingDeletes(appState.timelineRows)
        appState.dictationRows.removeAll { dictations.contains($0.id) }
        appState.meetingRows = appState.meetingRows.compactMap { row in
            guard !meetings.contains(row.id) else { return nil }
            return row.folderID.map(folders.contains) == true ? row.leavingFolder() : row
        }
        appState.folderBrowserMeetings = appState.folderBrowserMeetings.compactMap { row in
            guard !meetings.contains(row.id) else { return nil }
            return row.folderID.map(folders.contains) == true ? row.leavingFolder() : row
        }
        if let record = appState.selectedMeetingRecord, record.folderID.map(folders.contains) == true {
            appState.selectedMeetingRecord = record.leavingFolder()
        }
        appState.folders = withoutPendingFolders(appState.folders)
        guard !meetings.isEmpty || !folders.isEmpty else { return }

        var page = appState.foldersPage
        page.reconcile(folderIDs: Set(appState.folders.map(\.id)),
                       meetingIDs: Set(appState.folderBrowserMeetings.map(\.id)))
        if page != appState.foldersPage { appState.foldersPage = page }

        // Counted from the rows that are left, which hold every meeting under the origin filter.
        var direct: [Int64: Int] = [:]
        for row in appState.folderBrowserMeetings { if let id = row.folderID { direct[id, default: 0] += 1 } }
        let parents = Dictionary(appState.folders.map { ($0.id, $0.parentID) }, uniquingKeysWith: { first, _ in first })
        var total: [Int64: Int] = [:]
        for (folder, count) in direct {
            var next: Int64? = folder
            var seen: Set<Int64> = []
            while let id = next, seen.insert(id).inserted {
                total[id, default: 0] += count
                next = parents[id] ?? nil
            }
        }
        appState.totalMeetingCount = appState.folderBrowserMeetings.count
        appState.directMeetingCountsByFolder = direct
        appState.meetingCountsByFolder = total
    }

    func withoutPendingDeletes(_ entries: [TimelineEntry]) -> [TimelineEntry] {
        guard !pendingDeletes.isEmpty else { return entries }
        return entries.filter { entry in
            switch entry {
            case .dictation(let record): return !pendingDeletes.hides(.dictation, record.id)
            case .meeting(let record): return !pendingDeletes.hides(.meeting, record.id)
            }
        }
    }
}
