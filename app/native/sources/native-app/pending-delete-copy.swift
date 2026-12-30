// ───────────────────────────────────────────────────────────────
// MODULE: Pending Delete Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The words of the notice that stands while a delete can still be taken back.
import Foundation

enum PendingDeleteCopy {
    static let undo = "Undo"
    static let undoActionName = "Delete"

    /// "Meeting deleted", "2 words deleted". A batch of different kinds counts items.
    static func message(kinds: Set<PendingDeleteKind>, count: Int) -> String {
        let kind = kinds.count == 1 ? kinds.first : nil
        let noun = noun(kind)
        let verb = kind == .failedDictation ? "discarded" : kind == .formattingRule ? "removed" : "deleted"
        guard count > 1 else { return "\(noun.one) \(verb)" }
        return "\(count) \(noun.many) \(verb)"
    }

    private static func noun(_ kind: PendingDeleteKind?) -> (one: String, many: String) {
        switch kind {
        case .meeting: return ("Meeting", "meetings")
        case .folder: return ("Folder", "folders")
        case .dictation: return ("Dictation", "dictations")
        case .word: return ("Word", "words")
        case .template: return ("Template", "templates")
        case .cleanupPrompt: return ("Prompt", "prompts")
        case .formattingTemplate: return ("Style template", "style templates")
        case .formattingRule: return ("App formatting", "app formats")
        case .theme: return ("Theme", "themes")
        case .chat: return ("Chat", "chats")
        case .voiceSample: return ("Voice sample", "voice samples")
        case .failedDictation: return ("Recording", "recordings")
        case nil: return ("Item", "items")
        }
    }
}
