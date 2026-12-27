// ───────────────────────────────────────────────────────────────
// MODULE: Dictionary Suggestion Prompt Controller Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import SwiftUI
import Testing
@testable import TranscriberApp

@Suite("DictionarySuggestionPromptController")
struct DictionarySuggestionPromptControllerTests {
    @Test("Auto-dismiss decision is made when timer fires")
    @MainActor
    func autoDismissDecisionIsMadeWhenTimerFires() {
        #expect(DictionarySuggestionPromptController.shouldAutoDismissFromTimer(isPausedWhenTimerFires: false))
        #expect(!DictionarySuggestionPromptController.shouldAutoDismissFromTimer(isPausedWhenTimerFires: true))
    }

    @Test("Auto-dismiss completion re-checks pause state after fade")
    @MainActor
    func autoDismissCompletionRechecksPauseStateAfterFade() {
        #expect(DictionarySuggestionPromptController.shouldCompleteAutoDismissAfterFade(isPausedAtCompletion: false))
        #expect(!DictionarySuggestionPromptController.shouldCompleteAutoDismissAfterFade(isPausedAtCompletion: true))
    }

    @Test("The replacement word leads in primary semibold and the observed word stays secondary")
    func replacementLeads() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let text = try String(contentsOf: root.appendingPathComponent(
            "sources/native-app/dictionary-suggestion-prompt-controller.swift"), encoding: .utf8)
        let words = try #require(text.range(of: "private var words"))
        let body = String(text[words.lowerBound...])
        let replacement = try #require(body.range(of: "Text(replacement)"))
        let lead = String(body[replacement.lowerBound...])
        #expect(lead.contains(".font(TranscriberTheme.fixed.font(size: TranscriberCallNoticeMetrics.messageSize, weight: .semibold))"))
        #expect(lead.contains(".foregroundStyle(TranscriberTheme.textPrimary)"))
        let observed = try #require(body.range(of: "Text(observed)"))
        #expect(String(body[observed.lowerBound..<replacement.lowerBound]).contains("textPrimary") == false)
    }

    @Test("A long word cuts off on its line, so the card keeps its size and no button moves")
    @MainActor
    func longWordsKeepTheCardSize() {
        let short = NSHostingView(rootView: DictionarySuggestionCard(observed: "kube", replacement: "Kube")).fittingSize
        let long = String(repeating: "abcdefgh", count: 5)
        let wide = NSHostingView(rootView: DictionarySuggestionCard(observed: long, replacement: long)).fittingSize
        #expect(short.width == DictionarySuggestionCard.width)
        #expect(wide == short)
    }
}
