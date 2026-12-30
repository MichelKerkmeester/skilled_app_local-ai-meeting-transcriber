// ───────────────────────────────────────────────────────────────
// MODULE: Filler Word Filter
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import NaturalLanguage
import TranscriberCore

/// Removes filler words and verbal disfluencies from transcribed text.
/// Applied as post-processing after ASR, before custom word matching.
struct FillerWordFilter {

    /// Filler words to remove (matched case-insensitively as whole words).
    /// "er" is deliberately absent: it is the Norwegian/Danish verb "is" and must survive meeting cleanup.
    private static let fillers: Set<String> = [
        "uh", "um", "uh,", "um,", "uhh", "umm",
        "err", "ah", "ahh",
        "hmm", "hm", "mm", "mmm",
        // "like" as filler only when followed by comma
        "like,",
        "you know,",
    ]

    /// Number words in English, Dutch and German. After one of these, and after a token that
    /// ends in a digit, "mm" is a length and not a filler, also in decimal and half forms:
    /// the word before "mm" in "eight point five mm" and "acht Komma fünf mm" is the number
    /// word after "point" or "komma", and in "two and a half mm" it is "half" itself.
    private static let numberWords: Set<String> = [
        // English
        "zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten",
        "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen",
        "nineteen", "twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety",
        "hundred", "thousand", "million", "half",
        // Dutch
        "nul", "een", "één", "twee", "drie", "vier", "vijf", "zes", "zeven", "acht", "negen", "tien",
        "elf", "twaalf", "dertien", "veertien", "vijftien", "zestien", "zeventien", "achttien",
        "negentien", "twintig", "dertig", "veertig", "vijftig", "zestig", "zeventig", "tachtig",
        "negentig", "honderd", "duizend", "miljoen", "halve", "anderhalf", "tweeënhalf", "drieënhalf",
        // German
        "null", "eins", "ein", "eine", "zwei", "drei", "vier", "fünf", "sechs", "sieben", "acht",
        "neun", "zehn", "elf", "zwölf", "dreizehn", "vierzehn", "fünfzehn", "sechzehn", "siebzehn",
        "achtzehn", "neunzehn", "zwanzig", "dreißig", "vierzig", "fünfzig", "sechzig", "siebzig",
        "achtzig", "neunzig", "hundert", "tausend", "million", "halb",
    ]

    /// Whether the last kept word is a number, in digits or spelled out. Empty words left by
    /// repeated spaces are passed over, so the check sees the previous meaningful word.
    /// A German half compound such as "zweieinhalb" reads as the number before "einhalb".
    private static func followsNumber(_ kept: [String]) -> Bool {
        guard let previous = kept.last(where: { !$0.isEmpty }) else { return false }
        let word = contentWord(previous)
        return word.last?.isNumber == true || numberWords.contains(word)
            || (word.hasSuffix("einhalb") && numberWords.contains(String(word.dropLast(7))))
    }

    /// Words after which "kind of" and "sort of" can name a thing, as in "what kind of car".
    /// One other word may stand between such a word and "kind", as in "a strange kind of car".
    private static let nounLeads: Set<String> = [
        "a", "an", "the", "this", "that", "these", "those", "what", "which", "some", "any", "every", "each",
        "no", "one", "same", "another", "other", "all", "my", "your", "his", "her", "its", "our", "their",
        "new", "certain", "first", "only", "right", "different",
    ]

    /// Multi-word filler phrases to remove, each as whole words. "kind of" and "sort of" are
    /// decided word by word in `apply`, by the words before them.
    private static let fillerPatterns = [
        #"(?<![\p{L}\p{N}])you know,"#,
        #"(?<![\p{L}\p{N}])i mean,"#,
    ]

    /// A word without the punctuation at its ends, lowercased, for the word lists below.
    private static func contentWord(_ token: String) -> String {
        token.trimmingCharacters(in: CharacterSet(charactersIn: ".,!?;:\"'()[]{}“”‘’«»")).lowercased()
    }

    /// Whether a token ends a clause, so the words after it start a new one.
    private static func endsClause(_ token: String) -> Bool {
        if token.contains("\n") { return true }
        let word = token.trimmingCharacters(in: CharacterSet(charactersIn: "\"'”’)]}«»"))
        return word.hasSuffix(".") || word.hasSuffix("!") || word.hasSuffix("?")
            || word.hasSuffix(",") || word.hasSuffix(";") || word.hasSuffix(":")
    }

    /// Whether the "kind of" or "sort of" at `index` names a thing and stays. It stays when a
    /// word that introduces a thing stands directly before it, or with one word between, in the
    /// same clause. Otherwise it goes, so "this kind of works" also stays: when in doubt the
    /// words stay rather than guessing at the meaning.
    private static func keepsKindOf(at index: Int, in words: [String]) -> Bool {
        var checked = 0
        var position = index - 1
        while position >= 0, checked < 2 {
            let token = contentWord(words[position])
            if token.isEmpty { position -= 1; continue }
            if endsClause(words[position]) { return false }
            if nounLeads.contains(token) { return true }
            checked += 1
            position -= 1
        }
        return false
    }

    /// Whether a token ends a sentence, so the words after it start a new one.
    private static func endsSentence(_ token: String) -> Bool {
        if token.contains("\n") { return true }
        let word = token.trimmingCharacters(in: CharacterSet(charactersIn: "\"'”’)]}«»"))
        return word.hasSuffix(".") || word.hasSuffix("!") || word.hasSuffix("?") || word.hasSuffix("…")
    }

    /// Words that occur in German or Portuguese sentences and not in English ones. When the
    /// recogniser is doubtful between German and English, such a word beside a bare "um" is
    /// what decides, as "fünf" and "Uhr" do in "um fünf Uhr".
    private static let germanOrPortugueseWords: Set<String> = [
        "wir", "uns", "ihr", "euch", "und", "treffen", "sehen", "kommt", "kommen", "geht", "gehen",
        "fährt", "fahren", "fünf", "sechs", "sieben", "acht", "neun", "zehn", "elf", "zwölf", "uhr",
        "halb", "morgen", "abend", "nacht", "mittag", "heute", "gestern", "stadt", "büro", "für",
        "über", "nach", "vor", "mit", "von", "den", "dem", "der", "die", "das", "sind",
        "às", "nove", "dez", "onze", "doze", "quarto", "meia", "pouco", "cedo", "tarde", "hoje",
        "amanhã", "manhã", "noite", "horas", "reunião", "começa", "encontra", "encontramos", "gente",
        "depois", "antes", "uma", "vamos", "chega", "chegamos",
    ]

    /// The positions of the bare "um" words that stay. The language is judged per sentence
    /// holding one, not for the whole text, so a German sentence in an English text keeps its
    /// "um" and an English filler in a German text still goes. Only a clear recogniser answer
    /// keeps every "um"; in a doubtful sentence the words beside the "um" decide, because the
    /// guess on a few words is often wrong.
    private static func umKeepingIndices(in words: [String]) -> Set<Int> {
        var keeping: Set<Int> = []
        func judge(_ range: Range<Int>) {
            let bare = range.filter { words[$0].lowercased() == "um" }
            guard !bare.isEmpty else { return }
            let recognizer = NLLanguageRecognizer()
            recognizer.processString(range.map { words[$0] }.joined(separator: " "))
            let hypotheses = recognizer.languageHypotheses(withMaximum: 3)
            let germanOrPortuguese = max(hypotheses[.german] ?? 0, hypotheses[.portuguese] ?? 0)
            let english = hypotheses[.english] ?? 0
            if germanOrPortuguese > 0.9, germanOrPortuguese >= english {
                keeping.formUnion(bare)
            } else if germanOrPortuguese > 0.05, germanOrPortuguese >= english * 0.5 {
                for index in bare {
                    let neighbours = words[max(range.lowerBound, index - 2)..<min(range.upperBound, index + 3)]
                    if neighbours.contains(where: { word in
                        let word = contentWord(word)
                        return germanOrPortugueseWords.contains(word)
                            || word.contains { "äöüßãõç".contains($0) }
                    }) { keeping.insert(index) }
                }
            }
        }
        var sentenceStart = 0
        for index in words.indices where endsSentence(words[index]) {
            judge(sentenceStart..<(index + 1))
            sentenceStart = index + 1
        }
        if sentenceStart < words.count { judge(sentenceStart..<words.count) }
        return keeping
    }

    /// Remove filler words from transcribed text.
    static func apply(_ text: String) -> String {
        guard !text.isEmpty else { return text }

        var result = text

        // Phase 1: Remove multi-word filler phrases (case-insensitive)
        for pattern in fillerPatterns {
            result = result.replacingOccurrences(of: pattern, with: "", options: [.regularExpression, .caseInsensitive])
        }

        // Phase 2: Remove single filler words
        let words = result.components(separatedBy: " ")
        // "um" is a word of its own in German and Portuguese. With a comma it stays a filler.
        let keepsUmIndices = umKeepingIndices(in: words)
        func nextContentIndex(after index: Int) -> Int? {
            words.indices.dropFirst(index + 1).first { !contentWord(words[$0]).isEmpty }
        }
        var filtered: [String] = []
        var skipIndex = -1
        for (index, word) in words.enumerated() {
            if index == skipIndex { continue }
            // A hedging "kind of" goes with its "of"; a naming one stays whole.
            if ["kind", "sort"].contains(contentWord(word)),
               let ofIndex = nextContentIndex(after: index), contentWord(words[ofIndex]) == "of",
               !keepsKindOf(at: index, in: words) {
                skipIndex = ofIndex
                continue
            }
            let lowered = word.lowercased()
            let isFiller = fillers.contains(lowered)
                && !(lowered == "um" && keepsUmIndices.contains(index))
                // After a number "mm" is a length.
                && !(lowered == "mm" && followsNumber(filtered))
            if !isFiller { filtered.append(word) }
        }

        result = filtered.joined(separator: " ")

        // Clean up: collapse multiple spaces, trim
        while result.contains("  ") {
            result = result.replacingOccurrences(of: "  ", with: " ")
        }
        result = result.trimmingCharacters(in: .whitespaces)

        // Fix capitalization after removal (re-capitalize sentence starts). A name such as
        // "iPhone" has its own capital and stays as written.
        if let first = result.first, first.isLowercase,
           !result.prefix(while: { !$0.isWhitespace }).contains(where: \.isUppercase) {
            result = result.prefix(1).uppercased() + result.dropFirst()
        }

        return result
    }
}
