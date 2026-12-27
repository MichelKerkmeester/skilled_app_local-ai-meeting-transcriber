// ───────────────────────────────────────────────────────────────
// MODULE: Meetings State Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pictures of the states of Meetings and its activity feed, for the screenshot reference. Every
// name, title and address in them is invented.
import AppKit
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
enum MeetingsStateShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    private static let window = NSSize(width: 1225, height: 800)
    private static let missing = "Zorvanex"
    private static let now = SampleLibrary.base.addingTimeInterval(1_800)

    static func screens() -> [Shot] {
        [
            keepsSeeded(page("60-meetings-search-empty", "Meetings searched for a word no meeting holds: the word in the title, where it was searched, and Clear search") { fixture in
                fixture.showToday()
                fixture.listSearch = missing
            }),
            page("60a-meetings-search-empty-unfiled", "The same search inside Unfiled, with Clear search and Search all meetings") { fixture in
                fixture.showFolderBrowser(.desk, folder: "Unfiled", query: missing)
            },
            page("60b-meetings-folder-empty", "An empty folder: drag a meeting here or start one, with Start meeting and Import audio") { fixture in
                fixture.showFolderBrowser(.desk, folder: "Archive")
            },
            own("60c-meetings-unfiled-empty", "Unfiled when every meeting is in a folder: Everything is filed, without a button") { fixture in
                seedFiledMeeting(fixture)
                fixture.controller.openFolderBrowser(.unfiled)
            },
            own("60d-meetings-filters-empty", "A date range that holds no meeting: No meetings match these filters with Clear filters, and the range as a chip in the page bar") { fixture in
                seedFiledMeeting(fixture)
                fixture.controller.openFolderBrowser(.all)
            }.opening { _, window in pickLastWeek(in: window) },
            page("60y-meetings-rest-coming", "The Meetings page at rest before a meeting: the first meeting read beside the list with no keyboard mark on a row, and Return in the bar joins the next card") { fixture in
                fixture.showFolderBrowser(.desk)
                fixture.seedTodayEvents()
            },
            page("60y2-meetings-rest-quiet", "The Meetings page at rest with nothing coming: the first meeting read beside the list with no keyboard mark on a row") { fixture in
                fixture.showFolderBrowser(.desk)
                fixture.controller.openFolderBrowser(.all)
            },
            page("60y3-meetings-first-arrow", "The Meetings page after one arrow down: the first row on its plate") { fixture in
                fixture.showFolderBrowser(.desk)
                fixture.seedTodayEvents()
            }.opening { _, window in pressDown(in: window) },
            page("60e-meetings-export-page", "Export of the selected meeting, from the page button or on a narrow page from Actions: the notes and the full meeting as PDF and Markdown") { fixture in
                fixture.showToday()
                fixture.openPanelPage = .export
            },
            page("60x-meetings-folder-menu", "The right click menu of a folder on the Folders page: open, the two ways to add a folder, rename, move, the steps and delete last") { fixture in
                fixture.showFolderBrowser(.desk, folder: "Client projects")
                fixture.controller.openFoldersPage()
            }.opening { fixture, _ in openFolderMenu(of: fixture) },
            page("60f-meetings-date-range", "Meetings of the last week: the chosen range as a chip in the page bar") { $0.showToday() }
                .opening { _, window in pickLastWeek(in: window) },
            page("60g-meetings-privacy-narrow", "Privacy on in a narrow page: the field on the first line, its controls in one group under it, and the note below", size: narrow) { fixture in
                fixture.showToday()
                fixture.appState.privateMode = true
            },
            page("60h-meetings-narrow-search", "A narrow page searched for \"launch\": the rows of the wide page with their match counts, and Open meeting, Move and Actions in the bar", size: narrow) { fixture in
                fixture.showToday()
                fixture.listSearch = "launch"
            },
            keepsSeeded(page("60i-meetings-narrow-search-empty", "A narrow search without a match, across the whole width", size: narrow) { fixture in
                fixture.showToday()
                fixture.listSearch = missing
            }),
            page("60j-meetings-150", "Meetings in the 1225 point window at 150 percent: the Today band, one list level under the page bar and Open meeting, Move and Actions in the bar", zoom: .percent150) { $0.showToday() },
            page("60l-meetings-1500-150", "Meetings in a 1500 point window at 150 percent: the list beside the reading area under the Today band and the page bar", size: NSSize(width: 1500, height: 900), zoom: .percent150) { $0.showToday() },
            page("60m-meetings-1120", "Meetings at the size the app opens in: the list beside the reading area under the Today band and the page bar", size: NSSize(width: 1120, height: 790)) { $0.showToday() },
            page("60n-meetings-1029", "Meetings in a 1029 point window: the list beside the small reading area under the Today band and the page bar", size: NSSize(width: 1029, height: 790)) { $0.showToday() },
            page("60o-meetings-1920", "Meetings in a large window: the preview grows with it", size: NSSize(width: 1920, height: 1080)) { $0.showToday() },
            page("60p-meetings-interrupted", "A meeting whose recording stopped without an end, while nothing records: Interrupted in the row and the preview") { fixture in
                fixture.showToday()
                let id = fixture.seedTodayMeeting("Halvik handover", start: SampleLibrary.base.addingTimeInterval(-3_600), status: .recording)
                fixture.appState.isMeetingRecording = false
                fixture.renderSelection = .meeting(id)
            },
            page("60q-activity-search-empty", "Activity searched for a word it does not hold: No activity matches with Clear search, under the path Meetings and All activity") { fixture in
                fixture.show(.meetings)
                fixture.appState.meetingsActivity = .all
                fixture.listSearch = missing
            },
            own("60r-activity-empty", "Activity with nothing in it yet: No activity yet, and what appears here") { fixture in
                fixture.appState.meetingsActivity = .all
            },
            page("60s-activity-150", "Activity at 150 percent: the path back to Meetings, the figures and the rows", zoom: .percent150) { fixture in
                fixture.show(.meetings)
                fixture.appState.meetingsActivity = .all
            },
            own("60t-meetings-957", "The smallest wide page, a pane of 760 points: long titles cut in the list with their date and length under them, the chosen meeting read whole beside the list with its faces under the facts, and the live meeting in the Today band", size: NSSize(width: 957, height: 790), prepare: seedLongRows),
            own("60u-meetings-long-rows-150", "The same rows in a 1500 point window at 150 percent, with one live and one interrupted recording", size: NSSize(width: 1500, height: 900), zoom: .percent150, prepare: seedLongRows),
            own("60v-activity-live-and-interrupted", "Activity while a meeting records: Recording on that one and Interrupted on the older one, badge and glyph alike") { fixture in
                seedLongRows(fixture)
                fixture.appState.meetingsActivity = .all
            },
            page("60f-person", "Cards with one person in the last week: the person and the range as chips with crosses in the page bar") { fixture in
                fixture.showFolderBrowser(.cards, folder: "Workshops")
            }
                .opening { _, window in
                    pickLastWeekAndFirstPerson(in: window)
                },
            page("60w-meetings-1410x690", "Meetings in a low window at 150 percent: the Today band and one list level under the page bar, with no preview pane", size: NSSize(width: 1410, height: 690), zoom: .percent150) { $0.showToday() },
            page("60w2-meetings-1440x900", "The tightest wide page, 1440 points at 150 percent: the list beside the reading area under the Today band and the page bar, with the list as the widest pane", size: NSSize(width: 1440, height: 900), zoom: .percent150) { $0.showToday() },
            own("60y4-meetings-preview-narrow-people", "Desk on the smallest wide page with one meeting and four people chosen: the narrowest preview, its People row naming every person whole beside the list", size: NSSize(width: 957, height: 790), prepare: seedFourPeople),
            own("60y-path-deep", "A folder four levels down on a narrow page: the middle of the path folds and the last part stands whole", size: narrow) { fixture in
                seedDeepFolder(fixture)
            },
            own("60y-path-deep-150", "The same path at 150 percent", zoom: .percent150) { fixture in
                seedDeepFolder(fixture)
            },
            // The 150 run draws the 150 form of this shot; a second name pinned at 150 would
            // repeat its bytes, so the base alone carries both zooms.
            withScrollBars(own("60z-many-rows", "A library of 200 meetings: every row in one form from the first day to the last, with the scroll bar that always shows", zoom: .percent100, prepare: seedManyRows)),
            page("60z1-meeting-starting", "A meeting on its way: the Starting banner with Cancel over the list") { fixture in
                fixture.showToday()
                fixture.appState.isMeetingStarting = true
            },
            page("60z2-meeting-failed", "A meeting that did not start: the cause and the way to try again over the list") { fixture in
                fixture.showToday()
                fixture.appState.meetingStartFailure = MeetingStartFailure(cause: "The audio device did not finish starting.")
            },
        ]
    }

    static func components() -> [Shot] {
        [
            Shot(name: "folder-tree-row", state: "An open folder, a chosen meeting under it and the row for older meetings", fitWidth: 640, view: { _ in
                let keys: [FoldersColumn] = [.name, .tasks, .dateTime, .length]
                let layout = TranscriberTableColumnLayout(
                    columns: keys.map { TranscriberTableColumn(key: $0, title: $0.title, alignsTrailing: $0 != .name) },
                    widths: [.name: rem(320), .tasks: rem(72), .dateTime: rem(140), .length: rem(56)])
                func row(_ content: TranscriberFolderTreeRowContent, chosen: Bool = false) -> some View {
                    TranscriberFolderTreeRow(content: content, layout: layout, isSelected: chosen,
                                             onSelect: {}, onOpen: {}, onToggle: {}, marks: { EmptyView() },
                                             people: { EmptyView() }, editor: EmptyView?.none)
                }
                return AnyView(VStack(spacing: 0) {
                    row(TranscriberFolderTreeRowContent(kind: .folder(isOpen: true, symbol: .folderSimple), depth: 0,
                                                        name: "Client projects", count: 6, dateTime: "09.12.2026 9:53",
                                                        length: "7h 26m", spoken: "Client projects"))
                    row(TranscriberFolderTreeRowContent(kind: .meeting(glyph: .symbol("waveform")), depth: 1,
                                                        name: "Zorvane quarterly planning", dateTime: "09.12.2026 9:53",
                                                        length: "25m", openTasks: 2, spoken: "Zorvane"), chosen: true)
                    row(TranscriberFolderTreeRowContent(kind: .more, depth: 1, name: "Show 4 older meetings",
                                                        spoken: "Show 4 older meetings"))
                }
                .padding(TranscriberTheme.spacing12)
                .background(TranscriberTheme.backgroundBase))
            }),
            Shot(name: "drag-plate", state: "The plate under the pointer for a meeting, for a folder with the words of a target, and for a name too long for it", fitWidth: 360, view: { _ in
                AnyView(VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                    TranscriberDragPlate(title: "Halvik launch standup", glyph: .waveform)
                    TranscriberDragPlate(title: "Workshops", glyph: .folderSimple, detail: "Place before Product")
                    TranscriberDragPlate(title: "Zorvane quarterly planning and partner intake review across every team",
                                         glyph: .waveform)
                }
                .padding(TranscriberTheme.spacing12)
                .background(TranscriberTheme.backgroundBase))
            }),
            Shot(name: "drop-outline", state: "A folder row that takes a drop with its outline and words, and one that refuses with words alone", fitWidth: 640, view: { _ in
                let keys: [FoldersColumn] = [.name, .dateTime, .length]
                let layout = TranscriberTableColumnLayout(
                    columns: keys.map { TranscriberTableColumn(key: $0, title: $0.title, alignsTrailing: $0 != .name) },
                    widths: [.name: rem(360), .dateTime: rem(140), .length: rem(56)])
                func row(_ name: String, _ light: TranscriberDropLight) -> some View {
                    // Pictures are drawn on the main thread.
                    let mark = MainActor.assumeIsolated {
                        let mark = TranscriberDragMark()
                        mark.light = light
                        return mark
                    }
                    return TranscriberFolderTreeRow(
                        content: TranscriberFolderTreeRowContent(kind: .folder(isOpen: false, symbol: .folderSimple),
                                                                 depth: 0, name: name, count: 5, dateTime: "09.12.2026 9:53",
                                                                 spoken: name),
                        layout: layout, isSelected: false, onSelect: {}, onOpen: {}, onToggle: {},
                        marks: { EmptyView() }, people: { EmptyView() }, editor: EmptyView?.none, drop: mark)
                }
                return AnyView(VStack(spacing: TranscriberTheme.spacing4) {
                    row("Halvik", .takes("Drop here to move"))
                    row("Unfiled", .refuses("Already in this folder"))
                }
                .padding(TranscriberTheme.spacing12)
                .background(TranscriberTheme.backgroundBase))
            }),
            Shot(name: "privacy-control-forms", state: "The Privacy switch with its word and with the glyph alone, at rest and then under the pointer with its explanation", fitWidth: 340, view: { fixture in
                let forms: (TranscriberPictureState?) -> AnyView = { state in
                    // An open explanation stands about 100 points under its control.
                    AnyView(VStack(alignment: .trailing, spacing: rem(state == nil ? 12 : 112)) {
                        TranscriberPrivacyControl(appState: fixture.appState, controller: fixture.controller)
                        TranscriberPrivacyControl(appState: fixture.appState, controller: fixture.controller,
                                                  showsTitle: false)
                    }
                    .transcriberPictureState(state))
                }
                // The explanation grows to the left and down, so the controls end the row and have room under them.
                return AnyView(VStack(alignment: .trailing, spacing: TranscriberTheme.spacing24) {
                    forms(nil)
                    forms(.hover)
                }
                .padding(TranscriberTheme.spacing16)
                .padding(.bottom, rem(112))
                .frame(width: rem(340), alignment: .trailing)
                .background(TranscriberTheme.backgroundBase))
            }),
        ]
    }

    // MARK: - PAGES

    private static let narrow = NSSize(width: 860, height: 760)

    private static func page(_ name: String, _ state: String, size: NSSize = window, zoom: TranscriberZoomStep? = nil,
                             prepare: @escaping (Fixture) -> Void) -> Shot {
        Shot(name: name, state: state, size: size, zoom: zoom, prepare: { fixture in
            prepare(fixture)
            keepFolderView(fixture, size: size, zoom: zoom)
        }, view: { $0.dashboard })
    }

    /// These pictures read the folder views, which a place opens only after a pick.
    private static func keepFolderView(_ fixture: Fixture, size: NSSize, zoom: TranscriberZoomStep?) {
        guard fixture.browserRender == nil else { return }
        let isNarrow = size.width < 960 || (zoom == .percent150 && size.width < 1440)
        fixture.browserRender = MeetingsFolderBrowserRenderState(view: .desk)
    }

    /// Draws the scroll bars as with a mouse, so a long list shows its bar and the room it takes.
    private static func withScrollBars(_ shot: Shot) -> Shot {
        var shot = shot
        shot.terms.showsScrollBars = true
        shot.afterLayout = { _, window in ShotScrollKnob.lay(over: window) }
        return shot
    }

    /// A picture taken off screen paints no scroller, so this draws the knob in the room the
    /// list's own scroll view keeps for it. The list is found by its content, since the regions its
    /// rows register are read from a live screen: it is the scroll view with the most to scroll,
    /// which a library of 200 rows makes longer than the preview's notes. The one that scrolls the
    /// levels of Columns sideways has nothing to scroll down.
    private final class ShotScrollKnob: NSView {
        private weak var scroll: NSScrollView?

        static func lay(over window: NSWindow) {
            func scrolls(_ view: NSView) -> [NSScrollView] {
                ((view as? NSScrollView).map { [$0] } ?? []) + view.subviews.flatMap(scrolls)
            }
            guard let content = window.contentView else { return }
            func hidden(_ scroll: NSScrollView) -> CGFloat {
                (scroll.documentView?.frame.height ?? 0) - scroll.contentView.bounds.height
            }
            guard let list = scrolls(content).max(by: { hidden($0) < hidden($1) }), hidden(list) > 1 else {
                Issue.record("no list has rows out of sight")
                return
            }
            let knob = ShotScrollKnob(frame: list.bounds)
            knob.scroll = list
            list.addSubview(knob, positioned: .above, relativeTo: nil)
        }

        override var isFlipped: Bool { true }

        override func draw(_ dirtyRect: NSRect) {
            guard let scroll, let document = scroll.documentView else { return }
            let seen = scroll.contentView.bounds
            let length = document.frame.height
            guard length > seen.height + 1 else { return }
            let room = NSScroller.scrollerWidth(for: .regular, scrollerStyle: .legacy)
            let height = bounds.height * seen.height / length
            let offset = document.isFlipped ? seen.origin.y : length - seen.maxY
            let travelled = min(1, max(0, offset / (length - seen.height)))
            let knob = NSRect(x: bounds.width - room, y: (bounds.height - height) * travelled,
                              width: room, height: height).insetBy(dx: room / 4, dy: 2)
            NSColor(white: 1, alpha: 0.3).setFill()
            NSBezierPath(roundedRect: knob, xRadius: knob.width / 2, yRadius: knob.width / 2).fill()
        }
    }

    /// Keeps the seeded library for a search miss that must show the library it searched.
    private static func keepsSeeded(_ shot: Shot) -> Shot {
        var shot = shot
        shot.keepsSeededFixture = true
        return shot
    }

    /// A page on an empty library of its own, so what it adds never reaches another picture.
    private static func own(_ name: String, _ state: String, size: NSSize = window, zoom: TranscriberZoomStep? = nil,
                            prepare: @escaping (Fixture) -> Void) -> Shot {
        Shot(name: name, state: state, size: size, zoom: zoom, view: { _ in
            guard let fixture = try? Fixture.make(empty: true) else {
                Issue.record("\(name) has no library")
                return AnyView(EmptyView())
            }
            fixture.show(.meetings)
            // One fixed day, so the day headers and dates of two runs read the same.
            fixture.todayNow = now
            prepare(fixture)
            keepFolderView(fixture, size: size, zoom: zoom)
            return fixture.dashboard
        })
    }

    /// One meeting of 40 days ago in a folder, so Unfiled and every short date range are empty.
    private static func seedFiledMeeting(_ fixture: Fixture) {
        let start = now.addingTimeInterval(-40 * 86_400)
        guard let folder = try? fixture.store.createFolder(name: "Client projects"),
              (try? fixture.store.insertMeeting(
                title: "Quillet weekly sync", calendarEventID: nil, startTime: start, endTime: start.addingTimeInterval(1_800),
                rawTranscript: "", formattedNotes: SampleLibrary.notes, micAudioPath: nil, systemAudioPath: nil,
                savedRecordingPath: nil, folderID: folder)) != nil else {
            Issue.record("the filed meeting was not saved")
            return
        }
        fixture.controller.syncAppState()
    }

    /// Four meetings with long titles and one to three people. The newest records, the second one
    /// stopped without an end. The live one started ten minutes ago, so the Today band draws its
    /// card, and the others are older than a day.
    private static func seedLongRows(_ fixture: Fixture) {
        let rows: [(title: String, people: Int, status: MeetingStatus)] = [
            ("Halvik launch standup with the regional partners", 2, .recording),
            ("Quillet design review of the second prototype", 3, .recording),
            ("Brennix Labs onboarding and first questions", 1, .completed),
            ("Quillet weekly sync about the store page", 3, .completed),
        ]
        do {
            var ids: [Int64] = []
            for (index, row) in rows.enumerated() {
                let start = now.addingTimeInterval(index == 0 ? -600 : -Double(index + 2) * 86_400)
                let end = index == 0 ? now : start.addingTimeInterval(3_120)
                let id = try fixture.store.insertMeeting(
                    title: row.title, calendarEventID: nil, startTime: start, endTime: end,
                    rawTranscript: "", formattedNotes: SampleLibrary.notes, micAudioPath: nil, systemAudioPath: nil,
                    savedRecordingPath: nil, folderID: nil)
                for name in SampleLibrary.people.prefix(row.people) {
                    let address = name.lowercased().replacingOccurrences(of: " ", with: ".") + "@example.com"
                    try fixture.store.attachMeetingParticipant(meetingID: id, participant: MeetingParticipantDraft(
                        participantIdentifier: "email:" + address, displayName: name, emailAddress: address))
                }
                if row.status != .completed { try fixture.store.updateMeetingStatus(id: id, status: row.status) }
                ids.append(id)
            }
            fixture.controller.syncAppState()
            fixture.controller.openFolderBrowser(.all)
            fixture.appState.isMeetingRecording = true
            fixture.appState.activeMeetingCaptureMode = .call
            fixture.appState.activeMeetingCaptureID = ids.first
        } catch {
            Issue.record("the long rows were not saved: \(error)")
        }
    }

    /// One meeting with four people, chosen, where the preview gives up the most room. Its
    /// notes hold an agenda only, so the preview is the detail pane with its People row.
    private static func seedFourPeople(_ fixture: Fixture) {
        do {
            let start = now.addingTimeInterval(-2 * 86_400)
            let id = try fixture.store.insertMeeting(
                title: "Quillet design review", calendarEventID: nil, startTime: start, endTime: start.addingTimeInterval(1_920),
                rawTranscript: "", formattedNotes: "## Agenda\nLaunch checklist\n\n- Store page copy\n- Screenshots", micAudioPath: nil, systemAudioPath: nil,
                savedRecordingPath: nil, folderID: nil)
            for name in SampleLibrary.people + ["Riley Park"] {
                let address = name.lowercased().replacingOccurrences(of: " ", with: ".") + "@example.com"
                try fixture.store.attachMeetingParticipant(meetingID: id, participant: MeetingParticipantDraft(
                    participantIdentifier: "email:" + address, displayName: name, emailAddress: address))
            }
            fixture.controller.syncAppState()
            fixture.controller.openFolderBrowser(.all)
            fixture.browserRender = MeetingsFolderBrowserRenderState(view: .desk)
            fixture.renderSelection = .meeting(id)
        } catch {
            Issue.record("the meeting with four people was not saved: \(error)")
        }
    }

    /// Four folders inside each other with one meeting in the last.
    private static func seedDeepFolder(_ fixture: Fixture) {
        do {
            var parent: Int64?
            for name in ["Client projects", "Quillet redesign", "Regional workshops", "Prototype reviews"] {
                parent = try fixture.store.createFolder(name: name, parentID: parent)
            }
            let start = now.addingTimeInterval(-3 * 86_400)
            try fixture.store.insertMeeting(
                title: "Quillet prototype review", calendarEventID: nil, startTime: start, endTime: start.addingTimeInterval(1_920),
                rawTranscript: "", formattedNotes: SampleLibrary.notes, micAudioPath: nil, systemAudioPath: nil,
                savedRecordingPath: nil, folderID: parent)
            fixture.controller.syncAppState()
            if let parent { fixture.controller.openFolderBrowser(.folder(parent)) }
        } catch {
            Issue.record("the deep folder was not saved: \(error)")
        }
    }

    /// 200 meetings over 100 days, with lengths of one, two and four figures.
    private static func seedManyRows(_ fixture: Fixture) {
        let titles = ["Quillet weekly sync", "Halvik launch standup", "Brennix Labs onboarding", "Settings walkthrough"]
        let minutes = [32, 7, 125, 51]
        do {
            for index in 0..<200 {
                let start = now.addingTimeInterval(-Double(index / 2 + 1) * 86_400 - Double(index % 2) * 5_400)
                try fixture.store.insertMeeting(
                    title: titles[index % titles.count], calendarEventID: nil, startTime: start,
                    endTime: start.addingTimeInterval(Double(minutes[index % minutes.count]) * 60),
                    rawTranscript: "", formattedNotes: SampleLibrary.notes, micAudioPath: nil, systemAudioPath: nil,
                    savedRecordingPath: nil, folderID: nil)
            }
            fixture.controller.syncAppState()
            fixture.controller.openFolderBrowser(.all)
        } catch {
            Issue.record("the many rows were not saved: \(error)")
        }
    }

    // MARK: - STEPS IN THE WINDOW

    /// The menu of the first folder of the library, by the route the menu key takes.
    private static func openFolderMenu(of fixture: Fixture) {
        guard let folder = fixture.appState.folders.first,
              TranscriberSecondaryClickRegistry.shared.trigger(itemID: "folder-\(folder.id)") else {
            Issue.record("the page has no folder row with a menu")
            return
        }
    }

    /// One press of the down arrow, through the application so the page's own key monitor reads it.
    private static func pressDown(in window: NSWindow) {
        guard let event = NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0,
                                           windowNumber: window.windowNumber, context: nil, characters: "\u{F701}",
                                           charactersIgnoringModifiers: "\u{F701}", isARepeat: false, keyCode: 125) else {
            Issue.record("the arrow key could not be made")
            return
        }
        NSApp.sendEvent(event)
    }

    /// Opens the Filter menu and picks Last week from its Date range page, once each panel is up.
    private static func pickLastWeek(in window: NSWindow) {
        guard TranscriberMenuTriggerRegistry.shared.open(matching: { $0 == "meetings.filter" }, in: window) else {
            Issue.record("the page bar has no Filter menu")
            return
        }
        Task { @MainActor in
            guard await runWhenPanelShows(actionID: "range") else {
                Issue.record("the Filter menu has no Date range")
                return
            }
            guard await runWhenPanelShows(actionID: "range-\(MeetingBrowserFilter.lastWeek.label)") else {
                Issue.record("the Date range page has no Last week")
                return
            }
        }
    }

    /// Picks Last week in the Filter menu, then the meetings with the first person a card face
    /// offers, once the Filter panel has closed.
    private static func pickLastWeekAndFirstPerson(in window: NSWindow) {
        guard TranscriberMenuTriggerRegistry.shared.open(matching: { $0 == "meetings.filter" }, in: window) else {
            Issue.record("the page bar has no Filter menu")
            return
        }
        Task { @MainActor in
            guard await runWhenPanelShows(actionID: "range") else {
                Issue.record("the Filter menu has no Date range")
                return
            }
            guard await runWhenPanelShows(actionID: "range-\(MeetingBrowserFilter.lastWeek.label)") else {
                Issue.record("the Date range page has no Last week")
                return
            }
            for _ in 0..<60 {
                try? await Task.sleep(for: .milliseconds(20))
                if TranscriberMenuPanelHost.shared.run(actionID: "with") { return }
                if !TranscriberMenuPanelHost.shared.isOpen {
                    _ = TranscriberMenuTriggerRegistry.shared.open(matching: { $0.hasPrefix("avatar-") }, in: window)
                }
            }
            Issue.record("the cards show no face to filter by")
        }
    }

    /// Runs one panel action as soon as the panel shows it, within about two seconds.
    private static func runWhenPanelShows(actionID: String) async -> Bool {
        for _ in 0..<100 {
            if TranscriberMenuPanelHost.shared.run(actionID: actionID) { return true }
            try? await Task.sleep(for: .milliseconds(20))
        }
        return false
    }
}
