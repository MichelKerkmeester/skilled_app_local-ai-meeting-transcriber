// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Sharing Ways Out Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Finds every place the sources can let something leave the app and every command of the command
// line, and fails when one appears that neither asks the Do not share rule nor says why not.
import Foundation
import Testing
@testable import TranscriberCLI

@Suite("Do not share: every way out")
struct MeetingSharingWaysOutTests {
    /// What writes to a pasteboard, a save panel, a drag, Finder, the hook or an export.
    private static let primitive = #"(NSPasteboard\.general|[pP]asteboard|clipboard|board)\??\.(setString|writeObjects|setData)\(|copyToClipboard\(|NSSavePanel\(\)|NSSharingService|ShareLink\(|\.fileExporter\(|\.onDrag\b|NSFilePromiseProvider|beginDraggingSession|activateFileViewerSelecting|MeetingExporter\.export\(|MeetingChatExporter\.export\(|dispatchCompletedMeetingHook\(|exportIfConfigured\("#
    /// The words that show the rule was asked just above.
    private static let gate = #"[cC]opyGate|shareMeeting\(|shareAnswer\(|decide\(\.(hook|autoExport)"#

    /// Per file: how many places ask the rule, and how many need not.
    private static let places: [String: (asks: Int, others: Int, why: String)] = [
        "chat-page-view.swift": (3, 0, ""),
        "floating-meeting-transcript-panel.swift": (1, 0, ""),
        "global-search-panel.swift": (2, 0, ""),
        "live-recording-transcript-pane.swift": (1, 0, ""),
        "live-transcript-view.swift": (2, 0, ""),
        "meeting-chat-view.swift": (5, 1, "the composer's own draft"),
        "meeting-detail-view.swift": (2, 0, ""),
        "meeting-transcript-view.swift": (1, 0, ""),
        "meetings-view.swift": (3, 0, ""),
        "transcript-bubble.swift": (1, 0, ""),
        "controller.swift": (2, 11, "the gated hand off, the clipboard primitive, dictations, errors, the recording reveal behind the page's gate and a menu copy nothing sends"),
        "bot-safety.swift": (0, 1, "Debug-only bot backstop: the Finder-reveal swizzle refuses, only its selector name matches"),
        "controller-external-services.swift": (0, 1, "Debug-only bot stand-in: the auto-export overload records a refusal and exports nothing"),
        "meeting-chat-exporter.swift": (0, 1, "its callers ask"),
        "meeting-exporter.swift": (0, 1, "its callers ask"),
        "meeting-markdown-auto-exporter.swift": (0, 2, "overloads that lead to performExport, which asks"),
        "meeting-sharing-actions.swift": (0, 1, "reveals the folder of an earlier export, on the person's click"),
        "accessibility-permission-guide-controller.swift": (0, 1, "drags the app into System Settings"),
        "activity-list-components.swift": (0, 2, "dictations"),
        "appearance-view.swift": (0, 1, "a theme"),
        "dashboard-root-view.swift": (0, 1, "the person's own unsaved typing"),
        "dictations-view.swift": (0, 1, "dictations"),
        "dictionary-view.swift": (0, 1, "dictionary words"),
        "insights-view.swift": (0, 3, "counts and pictures without meeting text"),
        "iphone-bridge-card.swift": (0, 1, "a pairing link"),
        "live-dictation-final-paste.swift": (0, 2, "dictation paste"),
        "meeting-templates-manager-view.swift": (0, 1, "templates"),
        "meeting-templates-view.swift": (0, 1, "templates"),
        "notes-block-editor.swift": (0, 7, "a selection the person copies by hand, and a block anchor"),
        "paste-controller.swift": (0, 1, "dictation paste"),
        "search-results-view.swift": (0, 2, "dictations"),
        "sidebar-order.swift": (0, 2, "sidebar rows"),
        "terminal-meeting-list.swift": (0, 1, "a drag inside the app that carries a number, and the insert adds the rule"),
    ]

    private static var sources: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources")
    }

    @Test("every place that lets something leave asks the rule or is named with its reason")
    func app() throws {
        let primitive = try Regex(Self.primitive), gate = try Regex(Self.gate)
        var found: [String: (asks: Int, others: Int)] = [:]
        for folder in ["native-app", "transcriber-cli"] {
            let root = Self.sources.appendingPathComponent(folder)
            let files = try #require(FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil))
            for case let file as URL in files where file.pathExtension == "swift" {
                let lines = try String(contentsOf: file, encoding: .utf8).components(separatedBy: "\n")
                for (index, line) in lines.enumerated() {
                    let code = line.trimmingCharacters(in: .whitespaces)
                    guard !code.hasPrefix("//"), !code.contains("func "), line.firstMatch(of: primitive) != nil else { continue }
                    let above = lines[max(index - 8, 0)...index].joined(separator: "\n")
                    var count = found[file.lastPathComponent] ?? (0, 0)
                    if above.firstMatch(of: gate) != nil { count.asks += 1 } else { count.others += 1 }
                    found[file.lastPathComponent] = count
                }
            }
        }
        for (file, count) in found {
            let named = Self.places[file]
            #expect(named != nil && named?.asks == count.asks && named?.others == count.others,
                    "\(file) has \(count.asks) gated and \(count.others) other ways out. Ask MeetingSharing before meeting text leaves, then update this table.")
        }
        #expect(Set(found.keys) == Set(Self.places.keys))
    }

    /// Commands whose answer can hold a meeting or a part of it, so it carries the mark.
    private static let marked: Set<String> = [
        "meetings list", "meetings get", "meetings search", "meetings update-notes", "meetings split", "meetings do-not-share",
        "history sample", "history read", "speakers show", "speakers review run", "speakers review show", "dictionary apply",
    ]
    /// Commands that hand on a window's picture or drive it, so the app refuses them.
    private static let refused: Set<String> = ["ui snapshot", "ui tree", "ui focus", "ui key", "ui click"]

    @Test("every command of the command line is sorted: marked, refused or without meeting text")
    func commandLine() throws {
        let names = Set(TranscriberCLI.specPayload().commands.map(\.name))
        let free = names.subtracting(Self.marked).subtracting(Self.refused)
        let freeGroups = ["skills", "spec", "info", "model-terms", "transcribe", "mistral-check", "dictations", "meetings signals",
                          "meetings repair-transcript", "speakers", "dictionary", "folders", "settings", "import", "templates",
                          "ui navigate", "ui windows", "connector"]
        for name in free {
            #expect(freeGroups.contains { name == $0 || name.hasPrefix($0 + " ") },
                    "\(name) is new. Decide whether it carries the Do not share mark, then add it here.")
        }
        #expect(Self.marked.isSubset(of: names) && Self.refused.isSubset(of: names))
        let cli = Self.sources.appendingPathComponent("transcriber-cli")
        let text = try ["cli.swift", "speakers-command.swift", "speakers-review-command.swift", "dictionary-command.swift", "sharing-command.swift"]
            .map { try String(contentsOf: cli.appendingPathComponent($0), encoding: .utf8) }.joined()
        for emit in text.components(separatedBy: "\n") where emit.contains("emitSuccess(command: \"transcriber-cli meetings ") && !emit.contains("signals") && !emit.contains("repair") && !emit.contains("data: [") {
            #expect(emit.contains("meetings do-not-share") || emit.contains("SharingCLI.marked"), "\(emit)")
        }
    }
}
