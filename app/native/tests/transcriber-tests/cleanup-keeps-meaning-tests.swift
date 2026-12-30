// ───────────────────────────────────────────────────────────────
// MODULE: Cleanup Keeps Meaning Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Testing
import TranscriberCore
@testable import TranscriberApp

/// The steps between the speech model and the text may drop noise, never what was said.
@Suite("Cleanup keeps what was said")
struct CleanupKeepsMeaningTests {
    @Test("a kind of thing stays a kind of thing", arguments: [
        "What kind of car is it?",
        "It is a new sort of problem.",
        "Humankind offers more.",
    ])
    func keepsKindOf(_ sentence: String) {
        #expect(FillerWordFilter.apply(sentence) == sentence)
    }

    @Test("kind of naming a thing stays after a describing word", arguments: [
        "It is a strange kind of car.",
        "They sell the best kind of coffee here.",
        "She bought a particular kind of book.",
        "It is a strange sort of car.",
        // The same naming shape in Dutch and German is not the English hedge and stays as written.
        "Dit is een vreemde soort auto.",
        "Das ist eine seltsame Art von Auto.",
    ])
    func keepsKindOfThing(_ sentence: String) {
        #expect(FillerWordFilter.apply(sentence) == sentence)
    }

    @Test("kind of hedging goes, and this kind of works stays", arguments: [
        ("This kind of works.", "This kind of works."),
        ("This kind of works well.", "This kind of works well."),
        ("I kind of like it.", "I like it."),
    ])
    func dropsKindOfHedge(_ sentence: String, _ expected: String) {
        #expect(FillerWordFilter.apply(sentence) == expected)
    }

    @Test("a length in mm keeps its unit")
    func keepsMillimetres() {
        #expect(FillerWordFilter.apply("The gap is 8 mm wide.") == "The gap is 8 mm wide.")
    }

    @Test("a spelled-out number keeps its mm in English, Dutch and German", arguments: [
        "The gap is eight mm wide.",
        "De opening is acht mm breed.",
        "Die Lücke ist acht mm breit.",
        "The gap is eight point five mm wide.",
        "De opening is acht komma vijf mm breed.",
        "Die Lücke ist acht Komma fünf mm breit.",
        "The gap is two and a half mm wide.",
        "De opening is tweeënhalf mm breed.",
        "Die Lücke ist zweieinhalb mm breit.",
    ])
    func keepsSpelledMillimetres(_ sentence: String) {
        #expect(FillerWordFilter.apply(sentence) == sentence)
    }

    @Test("um is a word in German and Portuguese", arguments: [
        "Wir treffen uns um fünf Uhr in der Stadt.",
        "A reunião começa às nove e um quarto, um pouco cedo.",
    ])
    func keepsUm(_ sentence: String) {
        #expect(FillerWordFilter.apply(sentence) == sentence)
    }

    @Test("um is judged in its own sentence, not in the whole text", arguments: [
        ("The meeting starts at five in the morning and then we talk about the harbour budget for a long time. Wir treffen uns um fünf Uhr in der Stadt.",
         "The meeting starts at five in the morning and then we talk about the harbour budget for a long time. Wir treffen uns um fünf Uhr in der Stadt."),
        ("The meeting starts at five in the morning and then we talk about the harbour budget for a long time. A reunião começa um pouco cedo.",
         "The meeting starts at five in the morning and then we talk about the harbour budget for a long time. A reunião começa um pouco cedo."),
        ("Um fünf Uhr.", "Um fünf Uhr."),
        ("Wir treffen uns um fünf Uhr in der Stadt. I um think that works.",
         "Wir treffen uns um fünf Uhr in der Stadt. I think that works."),
    ])
    func keepsUmInOwnSentence(_ sentence: String, _ expected: String) {
        #expect(FillerWordFilter.apply(sentence) == expected)
    }

    @Test("a name with its own capital stays as written")
    func keepsCapitals() {
        #expect(FillerWordFilter.apply("iPhone sales went up.") == "iPhone sales went up.")
    }

    @Test("fillers still go")
    func drops() {
        #expect(FillerWordFilter.apply("It is kind of cold, um, in here") == "It is cold, in here")
        #expect(FillerWordFilter.apply("um the answer is sort of yes") == "The answer is yes")
    }

    @Test("a dictionary word never rewrites another number", arguments: [
        ("GPT-4", "We moved to GPT-5 today."),
        ("2025", "The plan for 2026 is set."),
    ])
    func keepsNumbers(_ entry: String, _ sentence: String) {
        let words = [CustomWord(word: entry, replacement: nil)]
        #expect(CustomWordMatcher.apply(text: sentence, customWords: words) == sentence)
    }

    @Test("a dictionary word with the same number still corrects the spelling")
    func correctsSameNumber() {
        let words = [CustomWord(word: "GPT-4", replacement: nil)]
        #expect(CustomWordMatcher.apply(text: "Ask gpt-4 now.", customWords: words) == "Ask GPT-4 now.")
    }

    @Test("a dictionary word never adds or drops a model number", arguments: [
        ("GPT", "We use GPT-5 today."),
        ("GPT-4", "Ask GPT now."),
    ])
    func keepsModelNumbers(_ entry: String, _ sentence: String) {
        let words = [CustomWord(word: entry, replacement: nil)]
        #expect(CustomWordMatcher.apply(text: sentence, customWords: words) == sentence)
    }

    @Test("a digit glued to a word is part of the word as heard")
    func keepsGluedDigit() {
        let words = [CustomWord(word: "Zorvanta", replacement: nil)]
        #expect(CustomWordMatcher.apply(text: "zorvanta2 shipped", customWords: words) == "Zorvanta shipped")
    }

    @Test("a near match with the same glued number still corrects the spelling")
    func correctsSameGluedNumber() {
        let words = [CustomWord(word: "GPT-4", replacement: nil)]
        #expect(CustomWordMatcher.apply(text: "Ask gpt4 now.", customWords: words) == "Ask GPT-4 now.")
    }

    @Test("a name that starts with a full stop stays its own word")
    func keepsDottedNames() {
        #expect(TranscriptionEngineArtifactsFilter.apply("Put it in the .env file of the .NET app .")
                == "Put it in the .env file of the .NET app.")
    }
}
