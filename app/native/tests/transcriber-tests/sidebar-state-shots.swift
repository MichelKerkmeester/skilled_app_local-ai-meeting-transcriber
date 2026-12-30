// ───────────────────────────────────────────────────────────────
// MODULE: Sidebar State Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pictures of the states of the sidebar, for the screenshot reference. Every
// name, title and address in them is invented.
import Foundation
import TranscriberCore
@testable import TranscriberApp

@MainActor
enum SidebarStateShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    static func screens() -> [Shot] {
        var shots = picture("23v-sidebar-deep-tree", "Three folder levels with a very long name, a folded parent and the selected folder; no folder row draws a count") { fixture in
            fixture.showFolderBrowser(folder: "Workshops")
            let folded = seedDeepTree(fixture)
            fixture.sidebarRenderState = SidebarRenderState(collapsedFolderIDs: [folded])
        }
        shots += picture("23x-sidebar-live-many-folders", "A meeting of over an hour with a long title records while thirty folders cut the list above Settings: the title is cut at the pill edge, the state word and the clock stand whole") { fixture in
            fixture.showToday()
            seedManyFolders(fixture)
            fixture.startLiveCapture()
            fixture.meetingRecordingElapsedText = "1:21:09"
            retitleRecording(fixture, "Halvik launch standup with the Quillet design partners")
        }
        shots += picture("23y-sidebar-paused", "A paused recording: the amber word Paused and the standing clock beside Stop") { fixture in
            fixture.showToday()
            fixture.startLiveCapture()
            fixture.appState.isMeetingRecordingPaused = true
        }
        shots += picture("23w-sidebar-focus-cut-list", "Thirty folders cut the list and the keyboard holds the last one, which the list scrolls to its lower edge over Templates standing whole and bright above More below") { fixture in
            fixture.showToday()
            seedManyFolders(fixture)
            fixture.sidebarRenderState = SidebarRenderState(focusedFolderID: 9_130)
        }
        shots += picture("23w-sidebar-focus-cut-list-top", "The same list scrolled into its middle, the keyboard on the first row clear of the top fade, its ring whole") { fixture in
            fixture.showToday()
            seedManyFolders(fixture)
            fixture.sidebarRenderState = SidebarRenderState(focusedFolderID: 9_112, focusMovesUp: true)
        }
        shots += picture("23y-sidebar-paused-and-processing", "A paused recording beside a meeting that processes: the amber Paused pill, and the processing pill under Start meeting") { fixture in
            fixture.showToday()
            fixture.startLiveCapture()
            fixture.appState.isMeetingRecordingPaused = true
            // The processing meeting is the one whose recording ended, so pill, card and row
            // all read Processing for it.
            fixture.appState.meetingProcessingStageByMeeting[fixture.processingMeetingID] = .transcribingAudio
        }
        shots += picture("23y-sidebar-processing", "A meeting that only processes: its pill stands under Start meeting, which stays usable") { fixture in
            fixture.showToday()
            // A meeting whose recording ended processes; one still open would read Interrupted.
            fixture.appState.meetingProcessingStageByMeeting[fixture.processingMeetingID] = .transcribingAudio
        }
        // Tall enough that the Dictations row under the pointer is in view at 150 percent too.
        shots += picture("23z-sidebar-hover", "The pointer on Dictations, whose key stands at the right while its count stays beside its word, and on a folder, which shows its grip",
                  size: NSSize(width: 1225, height: 960)) { fixture in
            fixture.showFolderBrowser()
            fixture.sidebarRenderState = SidebarRenderState(hoveredTab: .dictations, hoveredFolderID: fixture.folderID("Hiring"))
        }
        shots += picture("23ae-sidebar-long-folder-name", "The pointer rests on a folder whose name is cut: the whole name and the folders above it stand beside the row, past the edge of the sidebar") { fixture in
            fixture.showFolderBrowser(folder: "Workshops")
            _ = seedDeepTree(fixture)
            fixture.sidebarRenderState = SidebarRenderState(hoveredFolderID: 9_003)
        }
        shots += picture("23p-sidebar-live-rail-long", "The rail while a meeting of over an hour records: the whole clock in the pill and Stop below it",
                  size: NSSize(width: 740, height: 900)) { fixture in
            fixture.sidebarPresentation.update(isCompact: true)
            fixture.showToday()
            fixture.startLiveCapture()
            fixture.meetingRecordingElapsedText = "1:21:09"
        }
        shots += picture("23g01-sidebar-groups-start", "The start: one list under Menu, Chat and Terminal fixed above Settings between two hairlines") { fixture in
            fixture.showFolderBrowser()
        }
        shots += picture("23g02-sidebar-new-group-row", "The pointer in the free room below the list: the New group row") { fixture in
            fixture.showFolderBrowser()
            fixture.sidebarRenderState = SidebarRenderState(showsNewGroupRow: true)
        }
        shots += picture("23g03-sidebar-new-group-name", "A new group made with Dictations stands last with the field in its heading's place") { fixture in
            fixture.showFolderBrowser()
            fixture.sidebarRenderState = SidebarRenderState(groupEdit: .new(.dictations), groupNameText: "")
        }
        shots += picture("23g04-sidebar-drag-new-group", "A row is dragged: the New group slot shows under the list") { fixture in
            fixture.showFolderBrowser()
            fixture.sidebarRenderState = SidebarRenderState(isDraggingRow: true)
        }
        shots += picture("23g05-sidebar-three-groups", "Three groups with their names as typed, the rows without a group first under Menu") { fixture in
            fixture.showFolderBrowser()
            fixture.sidebarRenderState = SidebarRenderState(layout: groups(third: true))
        }
        shots += picture("23g06-sidebar-drag-row", "A row over a group heading: the line shows where it lands") { fixture in
            fixture.showFolderBrowser()
            fixture.sidebarRenderState = SidebarRenderState(layout: groups(), isDraggingRow: true, markedHeading: 2)
        }
        shots += picture("23g06-sidebar-drag-group", "A group over another: the line stands above the whole group") { fixture in
            fixture.showFolderBrowser()
            fixture.sidebarRenderState = SidebarRenderState(layout: groups(),
                                                            groupDrop: SidebarGroupDropRenderState(group: 1, after: false))
        }
        shots += picture("23g07-sidebar-rename", "A group name in the rename field") { fixture in
            fixture.showFolderBrowser()
            fixture.sidebarRenderState = SidebarRenderState(layout: groups(), groupEdit: .rename(2),
                                                            groupNameText: "Writing")
        }
        shots += [Shot(name: "23g08-sidebar-group-menu", state: "The menu of a group heading",
                size: NSSize(width: 1225, height: 800), prepare: { fixture in
                    fixture.showFolderBrowser()
                    fixture.sidebarRenderState = SidebarRenderState(layout: groups(), hoveredGroup: 2)
                }, view: { $0.dashboard }, afterLayout: { _, _ in
                    _ = TranscriberSecondaryClickRegistry.shared.trigger(itemID: SidebarItemMenu.itemID(group: 2))
                })]
        shots += [Shot(name: "23g08-sidebar-row-menu", state: "The menu of a row, with the groups it can move to",
                size: NSSize(width: 1225, height: 800), prepare: { fixture in
                    fixture.showFolderBrowser()
                    fixture.sidebarRenderState = SidebarRenderState(layout: groups())
                }, view: { $0.dashboard }, afterLayout: { _, _ in
                    _ = TranscriberSecondaryClickRegistry.shared.trigger(itemID: SidebarItemMenu.itemID(tab: .insights))
                })]
        shots += picture("23g09-sidebar-removed", "A group was removed: its rows stand at the end of Menu and a notice offers Undo") { fixture in
            fixture.showFolderBrowser()
            let layout = groups()
            fixture.sidebarRenderState = SidebarRenderState(
                layout: layout.removingGroup(2),
                layoutNotice: SidebarLayoutNotice(message: SidebarWords.removed("Writing", hadRows: true), previous: layout))
        }
        shots += picture("23g10-sidebar-empty-group", "A group without a row says where to drag one, and hovering its heading shows the arrow and the dots") { fixture in
            fixture.showFolderBrowser()
            fixture.sidebarRenderState = SidebarRenderState(layout: groups().addingGroup(named: "Later"), hoveredGroup: 3)
        }
        shots += picture("23g11-sidebar-long-name", "A long group name is cut, a whole one is not") { fixture in
            fixture.showFolderBrowser()
            fixture.sidebarRenderState = SidebarRenderState(
                layout: SidebarLayout.start.addingGroup(named: "Quarterly planning and reviews", with: .people)
                    .addingGroup(named: "Writing", with: .dictionary), hoveredGroup: 1)
        }
        shots += picture("23g11-sidebar-name-in-use", "A name in use says so under the field and editing goes on") { fixture in
            fixture.showFolderBrowser()
            fixture.sidebarRenderState = SidebarRenderState(layout: groups(), groupEdit: .new(nil),
                                                            groupNameText: "writing")
        }
        shots += picture("23g12-sidebar-folded-group", "Folded groups: the arrow stays, the one holding the open page carries the plate") { fixture in
            fixture.showFolderBrowser()
            fixture.sidebarRenderState = SidebarRenderState(layout: groups().settingFold(1, true).settingFold(2, true))
        }
        shots += picture("23g13-sidebar-folded-recording", "A folded group that holds Meetings carries the recording dot and the open page plate") { fixture in
            fixture.showFolderBrowser()
            fixture.startLiveCapture()
            fixture.sidebarRenderState = SidebarRenderState(layout: groups().settingFold(1, true))
        }
        shots += picture("23g13-sidebar-group-recording", "Meetings open inside a group while a meeting records") { fixture in
            fixture.showFolderBrowser()
            fixture.startLiveCapture()
            fixture.sidebarRenderState = SidebarRenderState(layout: groups())
        }
        shots += picture("23g14-sidebar-groups-rail", "The rail with groups: a short rule per group, Chat and Terminal between rules above Settings",
                  size: NSSize(width: 740, height: 900)) { fixture in
            fixture.sidebarPresentation.update(isCompact: true)
            fixture.showToday()
            fixture.sidebarRenderState = SidebarRenderState(layout: groups(third: true).settingFold(2, true))
        }
        shots += picture("23g15-sidebar-groups-overlay", "The overlay in a narrow window draws the same groups",
                  size: NSSize(width: 600, height: 800)) { fixture in
            fixture.sidebarPresentation.update(isCompact: true)
            fixture.sidebarPresentation.openOverlay()
            fixture.showToday()
            fixture.sidebarRenderState = SidebarRenderState(layout: groups(third: true))
        }
        shots += picture("23g16-sidebar-groups-600-high", "Three groups in a window 600 high: the list scrolls, Chat, Terminal and Settings stay",
                  size: NSSize(width: 1225, height: 600)) { fixture in
            fixture.showFolderBrowser()
            fixture.sidebarRenderState = SidebarRenderState(layout: groups(third: true))
        }
        shots += picture("23af-sidebar-folded-start", "The side nav on a first start with nested folders: the Meetings row is open and shows the top folders, and every folder that holds folders is closed with the selected folder's name held inside its top parent") { fixture in
            fixture.showFolderBrowser(folder: "Workshops")
            _ = seedDeepTree(fixture)
        }
        // The count order of the rows: every count beside its word, folder rows without a
        // count, and the arrows at the right end of their rows. Every name in them is invented.
        shots += picture("23sd-counts-wide", "The standard column with a folder selected: the Meetings count beside its word, folder rows without counts, the new folder button and the arrow at the right end, and the page counts beside their words") { fixture in
            fixture.showFolderBrowser(folder: "Workshops")
            _ = seedDeepTree(fixture)
            fixture.sidebarRenderState = SidebarRenderState(collapsedFolderIDs: [9_005])
        }
        shots += picture("23sd-counts-narrow", "The narrowest column at 168 points: the same rows, where a count gives way before a word is cut") { fixture in
            fixture.showFolderBrowser(folder: "Workshops")
            _ = seedDeepTree(fixture)
            fixture.sidebarRenderState = SidebarRenderState(collapsedFolderIDs: [9_005])
            // The chosen width stands in the volatile domain the render resets before every
            // picture, and the live store reads it again before the capture.
            var domain: [String: Any] = ["AppleLocale": "en_150", "AppleLanguages": ["en"],
                                         MeetingsFolderBrowserMemory.storageKey: ""]
            domain["panelWidth.\(TranscriberPanelWidthID.sidebar)"] = CGFloat(168)
            UserDefaults.standard.setVolatileDomain(domain, forName: UserDefaults.argumentDomain)
        }
        shots += picture("23sd-counts-narrow-hover", "The narrowest column at 168 points with the pointer on Dictionary: its key stands at the right and its count gives way to it, while the word stays whole") { fixture in
            fixture.showFolderBrowser(folder: "Workshops")
            _ = seedDeepTree(fixture)
            fixture.sidebarRenderState = SidebarRenderState(collapsedFolderIDs: [9_005], hoveredTab: .dictionary)
            // The chosen width stands in the volatile domain the render resets before every
            // picture, and the live store reads it again before the capture.
            var domain: [String: Any] = ["AppleLocale": "en_150", "AppleLanguages": ["en"],
                                         MeetingsFolderBrowserMemory.storageKey: ""]
            domain["panelWidth.\(TranscriberPanelWidthID.sidebar)"] = CGFloat(168)
            UserDefaults.standard.setVolatileDomain(domain, forName: UserDefaults.argumentDomain)
        }
        shots += picture("23sd-counts-tree-open", "Every parent open: each arrow stands at the right end of its row") { fixture in
            fixture.showFolderBrowser(folder: "Workshops")
            _ = seedDeepTree(fixture)
            fixture.sidebarRenderState = SidebarRenderState(collapsedFolderIDs: [])
        }
        shots += picture("23sd-counts-tree-closed", "Both top parents closed: their arrows stand at the right end, turned to the right") { fixture in
            fixture.showFolderBrowser(folder: "Workshops")
            _ = seedDeepTree(fixture)
            fixture.sidebarRenderState = SidebarRenderState(collapsedFolderIDs: [9_001, 9_005])
        }
        shots += picture("23sd-counts-selected", "The Meetings row selected with no folder chosen, its count beside its word and the tree open under it") { fixture in
            fixture.showFolderBrowser()
            _ = seedDeepTree(fixture)
            fixture.sidebarRenderState = SidebarRenderState(collapsedFolderIDs: [9_005])
        }
        shots += picture("23sd-counts-hover", "The pointer on Dictations, whose key stands at the right while its count stays beside its word, and on a folder, which shows its grip") { fixture in
            fixture.showFolderBrowser(folder: "Workshops")
            _ = seedDeepTree(fixture)
            fixture.sidebarRenderState = SidebarRenderState(hoveredTab: .dictations,
                                                            hoveredFolderID: fixture.folderID("Client projects"))
        }
        shots += picture("23sd-counts-large", "A library of over a thousand meetings: the Meetings count reads 1.3k beside its word") { fixture in
            fixture.showFolderBrowser(folder: "Workshops")
            _ = seedDeepTree(fixture)
            publishMeetings(fixture, 1_200, in: 9_001)
            fixture.sidebarRenderState = SidebarRenderState(collapsedFolderIDs: [9_005])
        }
        return shots
    }

    static func components() -> [Shot] { [] }

    /// Invented groups: Meetings and People under one, Dictionary and Templates under another.
    private static func groups(third: Bool = false) -> SidebarLayout {
        var layout = SidebarLayout.start.addingGroup(named: "Client work", with: .meetings)
            .addingGroup(named: "Writing", with: .dictionary)
            .moving(.people, toEndOf: 1)
            .moving(.templates, toEndOf: 2)
        if third { layout = layout.addingGroup(named: "Tools", with: .dictations) }
        return layout
    }

    /// One state, drawn at the zoom the run asks for.
    private static func picture(_ name: String, _ state: String, size: NSSize = NSSize(width: 1225, height: 800),
                                prepare: @escaping (Fixture) -> Void) -> [Shot] {
        [Shot(name: name, state: state, size: size, prepare: prepare, view: { $0.dashboard })]
    }

    /// Folders that live in the published state alone, so the next sync of the fixture drops them.
    /// Each counts the published meetings filed in it and in the folders under it, as the app
    /// counts, so the VoiceOver label of a folder never claims a count the folder column does not show.
    private static func publish(_ fixture: Fixture, _ folders: [(id: Int64, name: String, parent: Int64?)]) {
        fixture.appState.folders = folders.map { MeetingFolder(id: $0.id, name: $0.name, parentID: $0.parent, createdAt: "") }
        var direct: [Int64: Int] = [:]
        for folderID in fixture.appState.folderBrowserMeetings.compactMap(\.folderID) { direct[folderID, default: 0] += 1 }
        func count(_ id: Int64) -> Int {
            folders.filter { $0.parent == id }.reduce(direct[id] ?? 0) { $0 + count($1.id) }
        }
        fixture.appState.meetingCountsByFolder = Dictionary(uniqueKeysWithValues: folders.map { ($0.id, count($0.id)) })
    }

    /// Adds meetings to the published rows of one folder, older than any the fixture seeded, so no
    /// list of the day or of the open folder draws them.
    private static func publishMeetings(_ fixture: Fixture, _ count: Int, in folderID: Int64) {
        let oldest = fixture.appState.folderBrowserMeetings.map(\.startTime).min() ?? ""
        let next = 900_000 + Int64(fixture.appState.folderBrowserMeetings.count)
        fixture.appState.folderBrowserMeetings += (0..<Int64(count)).map { offset in
            FolderMeetingRow(id: next + offset, title: "Example review", startTime: oldest,
                             durationSeconds: 1_800, folderID: folderID)
        }
        fixture.appState.totalMeetingCount += count
    }

    /// Lives in the published state alone, as the folders do.
    private static func retitleRecording(_ fixture: Fixture, _ title: String) {
        fixture.appState.folderBrowserMeetings = fixture.appState.folderBrowserMeetings.map { row in
            guard row.id == fixture.recordingMeetingID else { return row }
            return FolderMeetingRow(id: row.id, title: title, startTime: row.startTime,
                                    durationSeconds: row.durationSeconds, folderID: row.folderID)
        }
    }

    /// Returns the folder the picture folds. The open folder sits inside it and keeps the meetings
    /// the fixture filed there, which are all that folder counts.
    private static func seedDeepTree(_ fixture: Fixture) -> Int64 {
        let open = fixture.appState.selectedFolderID ?? 9_004
        publishMeetings(fixture, 114, in: 9_001)
        publishMeetings(fixture, 5, in: 9_002)
        publishMeetings(fixture, 9, in: 9_003)
        publish(fixture, [
            (9_001, "Client projects", nil),
            (9_002, "Design reviews", 9_001),
            (9_003, "Quarterly partner workshops and follow-ups", 9_002),
            (9_005, "Studio", nil),
            (9_006, "Design reviews", 9_005),
            (open, "Workshops", 9_006),
        ])
        return 9_006
    }

    /// Thirty folders that cut the sidebar list above Settings. No seeded meeting is filed in one
    /// of them, so each reads the same empty count the app gives any empty folder to VoiceOver,
    /// and the total stays the one the Meetings row reads.
    private static func seedManyFolders(_ fixture: Fixture) {
        publish(fixture, (1...30).map { index in (Int64(9_100 + index), "Project \(index)", nil) })
    }
}
