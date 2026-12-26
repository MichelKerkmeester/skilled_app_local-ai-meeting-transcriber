// ───────────────────────────────────────────────────────────────
// MODULE: Chat Search State Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pictures of the states of Chat and global search, for the screenshot reference. Every
// name, title and address in them is invented.
import AppKit
import SwiftUI
import Testing
@testable import TranscriberCore
@testable import TranscriberApp

@MainActor
enum ChatSearchStateShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    static func screens() -> [Shot] { chat() + terminal() + search() }

    static func components() -> [Shot] { [] }

    // MARK: - CHAT

    private static let small = NSSize(width: 520, height: 420)
    private static let usual = NSSize(width: 720, height: 620)
    private static let wide = NSSize(width: 1440, height: 900)
    private static let longWords = Array(repeating: "The lantern budget moves to May once the workshop agrees on the paper stock.", count: 8)
        .joined(separator: " ")

    private static func chat() -> [Shot] {
        [
            window("19n-chat-new", "A new chat at its usual size: the four prepared questions in two rows of two equal widths under the title", usual),
            window("19n2-chat-new-window", "A new chat in a window that stays 1225 by 800 at every zoom", NSSize(width: 1225, height: 800), canvas: .window),
            window("19o-chat-prepared-question", "A pressed question stands in the composer with Send lit, and nothing was sent", usual,
                   draft: "What decisions were agreed in these meetings? Distinguish proposals, agreements, and later changes. Cite each decision."),
            window("19p-chat-mention-list", "The @ list: the panel of the slash list with the saved meetings, their dates and one selected row", usual,
                   prepare: { $0.openChatConversation() }, draft: "@"),
            window("19q-chat-quote", "A short quote with its moment over the composer, removable", usual, prepare: { fixture in
                fixture.openChatConversation()
                quote("The launch waits for the store.", at: 760, in: fixture)
            }),
            window("19r-chat-quote-long", "A quote of 600 characters on one line that ends in dots, never wider than the composer", usual, prepare: { fixture in
                fixture.openChatConversation()
                quote(longWords, at: 3_723, in: fixture)
            }),
            window("19s-chat-sent-quote", "A sent question with a quote: what was typed, then the words behind a thin line, four lines and Show all", usual,
                   prepare: { fixture in
                       guard let quote = MeetingChatQuote(meetingID: fixture.openMeetingID, text: longWords, time: 760),
                             let question = quote.question(about: "Is that date firm?") else { return }
                       openChat(question, in: fixture)
                   }),
            window("19t-chat-long-content", "A long question with one long word and five meetings attached: the pill keeps 70 percent of the column and breaks the word, and a title longer than its chip is cut", usual,
                   prepare: { fixture in
                       openChat(longWords + " " + String(repeating: "lantern", count: 20), in: fixture)
                       attachFiveMeetings(in: fixture)
                   }).opening { fixture, _ in
                       // The fixed clock once more right before the capture, so the history row
                       // reads the fixture day's time at both zooms.
                       fixture.backdateOpenChats()
                   },
            window("19u-chat-export-menu", "The Export menu open under the newest answer", usual, prepare: { $0.openChatConversation() })
                .opening { fixture, window in
                    fixture.openItemContextMenu(in: window, where: { $0 == "chat.answer.export" })
                },
            window("19v-chat-no-provider", "No provider is connected: the question stays in the composer under one notice with Open Settings", usual, prepare: { fixture in
                fixture.openChatConversation()
                fixture.controller.meetingChatCoordinator.errorMessage = ChatPopoverCopy.connectProvider
            }, draft: "Who decides the budget split?"),
            window("19w-chat-wide-new", "A new chat 1440 wide: the questions in one row and the composer as wide as the messages", wide),
            window("19w2-chat-wide-conversation", "A conversation 1440 wide: the composer ends 12 points outside the text on both sides", wide,
                   prepare: { $0.openChatConversation() }),
            window("19x-chat-keyboard-ring", "Every control of a new chat with the keyboard ring, Send lit by a typed question", usual,
                   draft: "Which decisions are still open?", forced: .focused),
            window("19j2-chat-slash-small", "The slash list in the smallest chat window: whole rows, the header and the composer in place", small,
                   prepare: { $0.addChatSkills() }, draft: "/"),
            window("19j3-chat-slash-narrow", "The slash list in the narrowest reading column beside the history", NSSize(width: 689, height: 620),
                   prepare: { $0.addChatSkills() }, draft: "/sum"),
            window("19j4-chat-slash-all", "Only a slash typed: every shown skill in whole rows and the line that says the list goes on", usual,
                   prepare: { $0.addChatSkills() }, draft: "/"),
            window("19j5-chat-slash-window", "The slash list in a window that stays 1225 by 800 at every zoom", NSSize(width: 1225, height: 800),
                   canvas: .window, prepare: { $0.addChatSkills() }, draft: "/sum"),
            window("19f2-chat-settings-988", "Chat settings docked at the narrowest width that holds them", NSSize(width: 988, height: 760),
                   prepare: { $0.connectChatProviders(); $0.openChatConversation() }, showsSettings: true),
            window("19f3-chat-settings-987", "Chat settings over the reading area, one point under the docking width", NSSize(width: 987, height: 760),
                   prepare: { $0.connectChatProviders(); $0.openChatConversation() }, showsSettings: true),
        ]
    }

    private static func quote(_ text: String, at time: TimeInterval, in fixture: Fixture) {
        fixture.controller.meetingChatCoordinator.setComposerQuote(
            MeetingChatQuote(meetingID: fixture.openMeetingID, text: text, time: time))
    }

    /// Saves one answered question through the fixture, which deletes it again, and opens it.
    private static func openChat(_ question: String, in fixture: Fixture) {
        fixture.saveChats([question], daysApart: 1)
        do {
            let saved = try MeetingChatStore(databaseURL: fixture.store.resolvedDatabaseURL).sessions()
            guard let chat = saved.first else { return }
            fixture.controller.meetingChatCoordinator.selectChat(id: chat.id)
        } catch { Issue.record(error) }
    }

    /// Puts five meetings on the open chat, the first with a title longer than a chip shows. The
    /// fixture deletes the added meeting and the chat again.
    private static func attachFiveMeetings(in fixture: Fixture) {
        let long = fixture.seedTodayMeeting("Quillet launch readiness, store listing and partner onboarding follow-up",
                                            start: SampleLibrary.base.addingTimeInterval(-7 * 86_400))
        do {
            let others = try fixture.store.recentMeetings(limit: 20).map(\.id)
                .filter { $0 != long && $0 != fixture.openMeetingID }
            let chats = MeetingChatStore(databaseURL: fixture.store.resolvedDatabaseURL)
            guard let chat = try chats.sessions().first else { return }
            try chats.updateSession(id: chat.id, title: nil,
                                    scope: MeetingChatScope(selection: .meetings([long, fixture.openMeetingID] + others.prefix(3))))
            // updateSession dates the session with the wall clock, so the fixture sets the fixed
            // clock synchronously after the update and reloads, and both zooms read one time.
            fixture.backdateOpenChats()
            fixture.controller.meetingChatCoordinator.selectChat(id: chat.id)
        } catch { Issue.record(error) }
    }

    private static func window(_ name: String, _ state: String, _ size: NSSize, mode: ChatPageMode = .chat,
                               canvas: ShotCanvas = .sheet, prepare: @escaping (Fixture) -> Void = { _ in },
                               draft: String? = nil, showsSettings: Bool = false,
                               forced: TranscriberForcedInteractionState? = nil) -> Shot {
        Shot(name: name, state: state, size: size, fitWidth: size.width, prepare: prepare, view: { fixture in
            AnyView(ChatWindowContent(controller: fixture.controller, model: ChatWindowModel(mode: mode), onClose: {}, onToggle: {})
                .environment(\.chatRenderComposerDraft, draft)
                .environment(\.chatSettingsRenderOpen, showsSettings)
                .environment(\.transcriberForcedInteractionState, forced)
                .environment(\.meetingsTodayNow, fixture.todayNow))
        }, canvas: canvas)
    }

    // MARK: - TERMINAL

    private static func terminal() -> [Shot] {
        [
            window("19l2-terminal-small", "Terminal in the smallest chat window: the buttons stand under their text", small, mode: .terminal,
                   prepare: { $0.useTerminalFolderExamples() }),
            window("19l3-terminal-no-folders", "Terminal before any folder is chosen: Choose… is the next step and Start shell rests",
                   NSSize(width: 720, height: 760), mode: .terminal,
                   prepare: { fixture in
                       _ = fixture.controller.updateConfig { $0.agentTerminalFolder = ""; $0.agentTerminalSkillFolder = "" }
                   }),
            Shot(name: "19l4-terminal-ended", state: "The strip under a shell that has ended, with its exit code and Restart",
                 size: NSSize(width: 520, height: 60), fitWidth: 520, view: { _ in
                     AnyView(AgentTerminalExitedBar(code: 1, onRestart: {})
                         .frame(maxHeight: .infinity, alignment: .top)
                         .background(TranscriberTheme.backgroundBase))
                 }, canvas: .sheet),
        ]
    }

    // MARK: - SEARCH

    private static func search() -> [Shot] {
        let few = mixed(perKind: 1), full = mixed(perKind: 17)
        return [
            drawn("search-1", "Quillet typed, results in groups over the dimmed window", query: "Quillet",
                  render: GlobalSearchRenderState(results: quillet)),
            drawn("search-2", "Nothing typed yet, the last searches and meetings over the dimmed window", query: nil, render: nil),
            panel("46h-search-no-match-filtered", "No match with a kind chosen: the words and Clear filters", text: "zeppelin",
                  scope: .kind(.meeting), GlobalSearchRenderState()),
            panel("46h2-search-no-people", "No person matches: the same small panel", text: "zeppelin", scope: .people, GlobalSearchRenderState()),
            panel("46i-search-error", "A search that failed: glyph, reason and Try again, and a foot without a number", text: "review",
                  GlobalSearchRenderState(error: "Search couldn’t load.")),
            panel("46j-search-loading", "A search that takes long over the rows before: they stay and the foot says Searching…", text: "review",
                  GlobalSearchRenderState(results: few, isLoading: true)),
            panel("46k-search-kind-chosen", "Meetings chosen and nothing typed: the sentence, the button and the chip agree",
                  scope: .kind(.meeting), nil),
            panel("46l-search-every-kind", "One result of every kind: glyphs, titles, counts and dates on their lines", text: "lantern",
                  GlobalSearchRenderState(results: few)),
            panel("46m-search-hundred", "A list cut at 100 rows: every section count has its plus", text: "lantern",
                  GlobalSearchRenderState(results: Array(full.prefix(GlobalSearchRowLogic.resultLimit)))),
            panel("46n-search-people-few", "Three people in a panel as high as its rows, the typed word marked in each name", text: "verran", scope: .people, people(3)),
            panel("46n2-search-people-many", "Thirty people in the panel at its full height", text: "r", scope: .people, people(30)),
            overlay("46o-search-small-window", "The panel over a window of 520 by 600 at the page gutter, its last row and foot inside",
                    GlobalSearchRenderState(results: mixed(perKind: 5))),
            panel("46p-search-keyboard-ring", "The kinds with the keyboard ring on the one kind Tab focuses from the field, and the foot actions quiet beside it",
                  nil, focusedStartScope: GlobalSearchRowLogic.startScopes.first),
            panel("46q-search-preview", "A text preview with Copy text and the way back", text: "lantern",
                  GlobalSearchRenderState(results: few, previewText: longWords), height: GlobalSearchPanelLayout.maximumHeight),
        ]
    }

    /// A moment of December 2026, the month of the drawings.
    private static func december(_ day: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: 9, minute: 53)) ?? SampleLibrary.base
    }

    private static var quillet: [GlobalSearchResult] {
        let meetings: [(String, String, Int, Int)] = [
            ("Halvik launch standup", "… the store page reuses the Quillet screenshot frame.", 1, 10),
            ("Quillet design review", "… the second layout wins for Quillet, the header loses a line.", 2, 9),
            ("Vantor budget review", "… the tool budget for Quillet moves to January.", 1, 9),
            ("Brennix Labs onboarding", "… the first training shows the Quillet layout next Tuesday.", 1, 8),
            ("Telodo roadmap sync", "… search for Quillet comes before sharing, export waits.", 1, 7),
            ("Quillet weekly sync", "… the Quillet beta list is complete, one bug moves on.", 2, 1),
        ]
        let dictation = "Send the Quillet review notes to Jordan before Friday."
        return meetings.enumerated().map { index, meeting in
            GlobalSearchResult(kind: .meeting, sourceID: "quillet-\(index)", date: december(meeting.3), title: meeting.0,
                               excerpt: meeting.1, appName: "", bundleID: "", mediaAvailable: false, matchCount: meeting.2)
        } + [GlobalSearchResult(kind: .dictation, sourceID: "quillet-dictation", date: december(9), title: dictation,
                                excerpt: dictation, appName: "Notes", bundleID: "", mediaAvailable: false, matchCount: 1)]
    }

    /// The panel as a drawing has it, over the Meetings page. A nil query is the empty field with
    /// the recent lists.
    private static func drawn(_ name: String, _ state: String, query: String?, render: GlobalSearchRenderState?) -> Shot {
        Shot(name: name, state: state, size: NSSize(width: 1120, height: 660), prepare: { fixture in
            let now = december(10)
            fixture.todayNow = now
            fixture.show(.meetings)
            if query == nil { fixture.seedSearchRecents(now: now, day: december) }
            fixture.panelSearch = query
            fixture.appState.globalSearchPresented = true
        }, view: { fixture in
            AnyView(fixture.dashboard.environment(\.globalSearchRenderState, render))
        })
    }

    private static func mixed(perKind count: Int) -> [GlobalSearchResult] {
        GlobalSearchKind.allCases.flatMap { kind in
            (0..<count).map { index in
                GlobalSearchResult(kind: kind, sourceID: "\(kind.rawValue)-\(index)",
                                   date: SampleLibrary.base.addingTimeInterval(-Double(index) * 86_400),
                                   title: "Lantern workshop \(index + 1)", excerpt: "We hang the lantern before the paper dries.",
                                   appName: "", bundleID: "", mediaAvailable: false, matchCount: index + 1)
            }
        }
    }

    private static func people(_ count: Int) -> GlobalSearchRenderState {
        let first = ["Rhea", "Orla", "Bram", "Iris", "Marek"], last = ["Verran", "Orrin", "Tarrow", "Marrin", "Farrow", "Harrel"]
        let people = (0..<count).map { index in
            MeetingParticipantDraft(participantIdentifier: "fixture-\(index)",
                                    displayName: first[index % first.count] + " " + last[index / first.count % last.count],
                                    emailAddress: "person\(index + 1)@example.com")
        }
        let counts = Dictionary(uniqueKeysWithValues: people.enumerated().map { ($1.participantIdentifier, $0 + 1) })
        return GlobalSearchRenderState(people: people, peopleMeetingCounts: counts)
    }

    /// A nil state lets the panel start as the app opens it.
    private static func panel(_ name: String, _ state: String, text: String = "", scope: GlobalSearchScope = .all,
                              _ render: GlobalSearchRenderState?, forced: TranscriberForcedInteractionState? = nil,
                              focusedStartScope: GlobalSearchScope? = nil, height: CGFloat? = nil) -> Shot {
        Shot(name: name, state: state, size: height.map { NSSize(width: GlobalSearchPanelLayout.width, height: $0) },
             fitWidth: GlobalSearchPanelLayout.width, view: { fixture in
            AnyView(GlobalSearchPanel(controller: fixture.controller, appState: fixture.appState, initialText: text, initialScope: scope)
                .environment(\.globalSearchRenderState, render)
                .environment(\.transcriberForcedInteractionState, forced)
                .environment(\.globalSearchPictureFocusedStartScope, focusedStartScope)
                .environment(\.meetingsTodayNow, SampleLibrary.base)
                .background(TranscriberTheme.backgroundBase))
        }, canvas: .sheet)
    }

    private static func overlay(_ name: String, _ state: String, _ render: GlobalSearchRenderState) -> Shot {
        Shot(name: name, state: state, size: NSSize(width: 520, height: 600), fitWidth: 520, prepare: { fixture in
            fixture.appState.globalSearchPresented = true
        }, view: { fixture in
            AnyView(GlobalSearchOverlay(controller: fixture.controller, appState: fixture.appState,
                                        sidebar: DashboardSidebarPresentation())
                .environment(\.globalSearchPresetSearch, "lantern")
                .environment(\.globalSearchRenderState, render)
                .environment(\.meetingsTodayNow, SampleLibrary.base)
                .background(TranscriberTheme.backgroundBase))
        }, canvas: .sheet)
    }
}
