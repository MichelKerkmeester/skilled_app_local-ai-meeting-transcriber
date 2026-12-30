// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Sharing State Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pictures of a meeting marked Do not share, at a wide and a narrow window. Every name in them
// is invented.
import AppKit
import SwiftUI
import TranscriberCore
import Testing
@testable import TranscriberApp

@MainActor
enum MeetingSharingStateShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    private static let sizes = [("", NSSize(width: 1_440, height: 900)), ("-narrow", NSSize(width: 860, height: 760))]

    static func screens() -> [Shot] {
        sizes.flatMap { suffix, size in
            [
                page("do-not-share-page\(suffix)", "A marked meeting: the sign after the folder and the Sharing line in Details", size: size),
                page("do-not-share-export-off\(suffix)", "The Export menu of a meeting that may be shared, with Do not share last", size: size,
                     marked: false) { _, window in openExport(in: window) },
                page("do-not-share-export-on\(suffix)", "The Export menu of a marked meeting: the exports are off and the item is checked",
                     size: size) { _, window in openExport(in: window) },
                page("do-not-share-refused\(suffix)", "The notice of a refused export", size: size) { fixture, _ in
                    guard let id = fixture.appState.selectedMeetingID else { return }
                    fixture.controller.shareMeeting(.export, id: id) {}
                },
                Shot(name: "do-not-share-list\(suffix)", state: "The Meetings list with two marked meetings", size: size, prepare: { fixture in
                    showList(fixture)
                }, view: { $0.dashboard }),
                Shot(name: "do-not-share-row-menu\(suffix)", state: "The row menu of a marked meeting", size: size, prepare: { fixture in
                    showList(fixture)
                }, view: { $0.dashboard }, afterLayout: { fixture, _ in openRowMenu(fixture) }),
                card("do-not-share-copy\(suffix)", "The question before a copy of a marked meeting", size: size,
                     title: MeetingSharingCopy.copyTitle("notes"), message: MeetingSharingCopy.copyMessage("notes"),
                     confirm: MeetingSharingCopy.copyAnyway),
                card("do-not-share-remove\(suffix)", "The question before the mark is removed", size: size,
                     title: MeetingSharingCopy.removeTitle, message: MeetingSharingCopy.removeMessage,
                     confirm: MeetingSharingCopy.allowSharing),
            ]
        }
    }

    private static func page(_ name: String, _ state: String, size: NSSize, marked: Bool = true,
                             then: ((Fixture, NSWindow) -> Void)? = nil) -> Shot {
        Shot(name: name, state: state, size: size, prepare: { fixture in
            fixture.appState.sharingNotice = nil
            guard let id = try? fixture.prepareBoardNotesMeeting() else { return }
            if marked { mark(fixture, [id]) }
            fixture.open(meeting: id)
        }, view: { $0.dashboard }, afterLayout: { fixture, window in then?(fixture, window) })
    }

    private static func openExport(in window: NSWindow) {
        NSApp.accessibilitySetValue(true, forAttribute: NSAccessibility.Attribute(rawValue: "AXEnhancedUserInterface"))
        Task { @MainActor in
            for _ in 0..<60 {
                for node in window.contentView.map(RenderedAccessibilityNode.all) ?? []
                where node.label == MeetingCopy.Detail.exportTitle && node.press() { return }
                try? await Task.sleep(for: .milliseconds(20))
            }
            Issue.record("the page has no Export button")
        }
    }

    private static func mark(_ fixture: Fixture, _ ids: [Int64]) {
        _ = try? fixture.store.setDoNotShare(true, meetingIDs: ids)
        fixture.controller.syncAppState()
    }

    private static func showList(_ fixture: Fixture) {
        // One library serves several pictures, so a notice of the one before must not stay.
        fixture.appState.sharingNotice = nil
        _ = try? fixture.prepareBoardNotesMeeting(open: false)
        fixture.showFolderBrowser()
        mark(fixture, Array(((try? fixture.store.recentMeetings(limit: 2)) ?? []).map(\.id)))
    }

    private static func openRowMenu(_ fixture: Fixture) {
        for meeting in (try? fixture.store.recentMeetings(limit: 2)) ?? [] {
            for itemID in ["recent-meeting-\(meeting.id)", "meeting-\(meeting.id)"]
            where TranscriberSecondaryClickRegistry.shared.trigger(itemID: itemID) { return }
        }
    }

    /// The card over a dimmed window of the size, as the sheet stands over the app.
    private static func card(_ name: String, _ state: String, size: NSSize, title: String, message: String,
                             confirm: String) -> Shot {
        let content = MeetingSharingPrompt.content(title: title, message: message, confirm: confirm)
        return Shot(name: name, state: state, size: size, prepare: { fixture in showList(fixture) }, view: { fixture in
            AnyView(fixture.dashboard.overlay {
                ZStack {
                    TranscriberTheme.backgroundBase.opacity(0.7)
                    TranscriberConfirmationCard(
                        content: content,
                        width: TranscriberConfirmationAlert.cardWidth(content: content, hostWidth: size.width,
                                                                      hostIsPanel: false, screenWidth: size.width),
                        drawnFocus: .cancel, onChoose: { _ in })
                }
            })
        })
    }
}
