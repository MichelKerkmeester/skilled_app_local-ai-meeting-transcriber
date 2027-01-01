// ───────────────────────────────────────────────────────────────
// MODULE: Design Skill Router Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing

/// The design route contract: the first intent in the router is the design change intent.
/// Its plain words carry the thirteen plain requests to the recipe of the table.
/// Engineering words beat a design word, and a word inside another word matches nothing.
@Suite("Design skill router")
struct DesignSkillRouterTests {
    struct RequestCase {
        let request: String
        let recipe: String
    }

    struct EngineeringCase {
        let request: String
        let intent: String
    }

    static let requests: [RequestCase] = [
        RequestCase(request: "Change the spacing between cards to 20 points.", recipe: "assets/recipes/change-a-token.md"),
        RequestCase(request: "Change a color token.", recipe: "assets/recipes/change-a-token.md"),
        RequestCase(request: "Make the raised background a little lighter.", recipe: "assets/recipes/change-a-token.md"),
        RequestCase(request: "Change the words on the Add word button.", recipe: "assets/recipes/change-words.md"),
        RequestCase(request: "Change the words of a button and an empty state on Dictionary.", recipe: "assets/recipes/change-words.md"),
        RequestCase(request: "Show me the Dictionary page before and after a word change.", recipe: "assets/recipes/change-words.md"),
        RequestCase(request: "Change the layout of the Today card on the Meetings page.", recipe: "assets/recipes/change-a-card.md"),
        RequestCase(request: "Add a loading state to the button.", recipe: "assets/recipes/add-a-state.md"),
        RequestCase(request: "Add a state to a shared part.", recipe: "assets/recipes/add-a-state.md"),
        RequestCase(request: "Build a small badge part and use it on a page.", recipe: "assets/recipes/add-a-part.md"),
        RequestCase(request: "Make a new small part and use it on a page.", recipe: "assets/recipes/add-a-part.md"),
        RequestCase(request: "Change an icon on a part.", recipe: "assets/recipes/change-a-picture.md"),
        RequestCase(request: "Preview one part in all its states.", recipe: "assets/recipes/change-a-card.md"),
    ]

    static let engineeringRequests: [EngineeringCase] = [
        EngineeringCase(request: "Debug the broken card layout on the Dictionary page.", intent: "DEBUGGING"),
        EngineeringCase(request: "Fix the failing test badge on the preview part.", intent: "DEBUGGING"),
        EngineeringCase(request: "Run the unit test for the search part layout.", intent: "TESTING"),
        EngineeringCase(request: "Run the test suite for the card state words.", intent: "TESTING"),
        EngineeringCase(request: "Verify the proof for the new card layout and button state.", intent: "VERIFICATION"),
        EngineeringCase(request: "Show the proof and verify the checker for the picture card and its words.", intent: "VERIFICATION"),
        EngineeringCase(request: "Build the app with app.sh and check the card layout preview.", intent: "BUILD_AND_LAND"),
        EngineeringCase(request: "Land the change with xcodebuild for the button copy and state layout.", intent: "BUILD_AND_LAND"),
        EngineeringCase(request: "Update the settings definition for voice restriction on the recording card layout.", intent: "SETTINGS"),
        EngineeringCase(request: "Change the Finite Settings voice restriction for the state copy on the card.", intent: "SETTINGS"),
        EngineeringCase(request: "Apply the privacy rule for meeting-notes and the public repo to the card layout and its words.", intent: "PRIVACY"),
        EngineeringCase(request: "Keep telemetry and config.json out of the picture copy on the state card.", intent: "PRIVACY"),
    ]

    static let plantedRouter = """
    "DESIGN_CHANGE": {"weight": 1, "keywords": ["spacing", "card", "part"]}, "DEBUGGING": {"weight": 1, "keywords": ["crash", "store"]}, "IMPLEMENTATION": {"weight": 1, "keywords": ["build"]}
    INTENT_ORDER = ["DESIGN_CHANGE", "IMPLEMENTATION", "DEBUGGING"]
    ENGINEERING_FIRST = ["DEBUGGING"]
    PAGE_WORDS = ["store"]
    ("change-a-token.md", ["spacing"])
    ("change-a-card.md", ["card"])
    """

    static let recipeFiles = [
        "assets/recipes/change-a-token.md",
        "assets/recipes/change-words.md",
        "assets/recipes/change-a-picture.md",
        "assets/recipes/change-a-card.md",
        "assets/recipes/add-a-state.md",
        "assets/recipes/add-a-part.md",
    ]

    static let recipeHeads = ["## Find", "## Change", "## Look", "## Check", "## Hand over"]

    static var appRoot: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
    }

    static var repoRoot: URL {
        appRoot.deletingLastPathComponent()
    }

    static func text(relativeTo root: URL, _ path: String) -> String {
        (try? String(contentsOf: root.appendingPathComponent(path), encoding: .utf8)) ?? ""
    }

    static var routerText: String {
        text(relativeTo: repoRoot, "sk-code--skilled-transcriber/sk-code-app/ROUTER.md")
    }

    /// Every quoted string in a stretch of router text.
    static func quotedStrings(in stretch: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: #""([^"]*)""#) else { return [] }
        return regex.matches(in: stretch, range: NSRange(stretch.startIndex..., in: stretch)).compactMap { match in
            guard let range = Range(match.range(at: 1), in: stretch) else { return nil }
            return String(stretch[range])
        }
    }

    /// A gate copies the app folder alone. The router and recipes stand beside it in the
    /// repository, so the full checks run there and the planted checks run in the copy.
    /// The script mirror in scripts/checks runs the same requests on the router file.
    static var repositoryAvailable: Bool {
        FileManager.default.fileExists(atPath: repoRoot.appendingPathComponent("sk-code--skilled-transcriber/sk-code-app/ROUTER.md").path)
    }

    /// The intent keywords a router text declares.
    static func intentKeywords(in router: String? = nil) -> [String: [String]] {
        let routerText = router ?? Self.routerText
        let pattern = #""([A-Z_]+)":\s*\{\s*"weight":\s*\d+,\s*"keywords":\s*\[([^\]]*)\]"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [:] }
        var result: [String: [String]] = [:]
        for match in regex.matches(in: routerText, range: NSRange(routerText.startIndex..., in: routerText)) {
            guard let nameRange = Range(match.range(at: 1), in: routerText),
                  let listRange = Range(match.range(at: 2), in: routerText) else { continue }
            result[String(routerText[nameRange])] = quotedStrings(in: String(routerText[listRange]))
        }
        return result
    }

    /// The selection order a router text declares.
    static func intentOrder(in router: String? = nil) -> [String] {
        let routerText = router ?? Self.routerText
        guard let start = routerText.range(of: "INTENT_ORDER = ["),
              let end = routerText.range(of: "]", options: [], range: start.upperBound..<routerText.endIndex) else { return [] }
        return quotedStrings(in: String(routerText[start.upperBound..<end.lowerBound]))
    }

    /// The ordered recipe signals a router text declares.
    static func recipeSignals(in router: String? = nil) -> [(recipe: String, keywords: [String])] {
        let routerText = router ?? Self.routerText
        let pattern = #"^\s*\("([^"]+\.md)",\s*\[([^\]]*)\]\)"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.anchorsMatchLines]) else { return [] }
        return regex.matches(in: routerText, range: NSRange(routerText.startIndex..., in: routerText)).compactMap { match in
            guard let nameRange = Range(match.range(at: 1), in: routerText),
                  let listRange = Range(match.range(at: 2), in: routerText) else { return nil }
            return (String(routerText[nameRange]), quotedStrings(in: String(routerText[listRange])))
        }
    }

    /// The engineering intents a router text puts before a design word.
    static func engineeringFirst(in router: String? = nil) -> [String] {
        list("ENGINEERING_FIRST", in: router ?? Self.routerText)
    }

    /// The engineering words that do not count beside a design word.
    static func pageWords(in router: String? = nil) -> [String] {
        list("PAGE_WORDS", in: router ?? Self.routerText)
    }

    private static func list(_ name: String, in routerText: String) -> [String] {
        guard let start = routerText.range(of: "\(name) = ["),
              let end = routerText.range(of: "]", options: [], range: start.upperBound..<routerText.endIndex) else { return [] }
        return quotedStrings(in: String(routerText[start.upperBound..<end.lowerBound]))
    }

    /// The words of a text, split where a letter or digit ends.
    static func wordTokens(_ text: String) -> [String] {
        text.lowercased().components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }
    }

    /// Whether a keyword stands as whole words in a token list.
    static func containsWholeWords(_ keyword: String, in tokens: [String]) -> Bool {
        let wanted = wordTokens(keyword)
        guard !wanted.isEmpty, wanted.count <= tokens.count else { return false }
        for start in 0...(tokens.count - wanted.count) {
            if Array(tokens[start..<(start + wanted.count)]) == wanted {
                return true
            }
        }
        return false
    }

    /// The winning intent for a request: an engineering intent first, then the first intent winning a tie.
    static func winningIntent(for request: String, in router: String? = nil) -> String? {
        let tokens = wordTokens(request)
        let keywords = intentKeywords(in: router)
        let isDesign = (keywords["DESIGN_CHANGE"] ?? []).contains { containsWholeWords($0, in: tokens) }
        let ignored = isDesign ? pageWords(in: router) : []
        func score(_ intent: String) -> Int {
            (keywords[intent] ?? []).filter { !ignored.contains($0) && containsWholeWords($0, in: tokens) }.count
        }
        let engineering = engineeringFirst(in: router).filter { score($0) > 0 }
        if let first = engineering.first {
            var winner = first
            for candidate in engineering where score(candidate) > score(winner) {
                winner = candidate
            }
            return winner
        }
        var winner: String?
        var best = 0
        for intent in intentOrder(in: router) {
            let intentScore = score(intent)
            if intentScore > best {
                best = intentScore
                winner = intent
            }
        }
        return winner
    }

    /// The recipe a design request returns, by the first signal that matches as whole words.
    static func winningRecipe(for request: String, in router: String? = nil) -> String? {
        let tokens = wordTokens(request)
        for signal in recipeSignals(in: router) where signal.keywords.contains(where: { containsWholeWords($0, in: tokens) }) {
            return "assets/recipes/" + signal.recipe
        }
        return nil
    }

    /// The text under one head, up to the next head.
    static func section(after head: String, in text: String) -> String {
        guard let start = text.range(of: head) else { return "" }
        let rest = text[start.upperBound...]
        var end = rest.endIndex
        for other in recipeHeads where other != head {
            if let found = rest.range(of: other), found.lowerBound < end {
                end = found.lowerBound
            }
        }
        return String(rest[..<end])
    }

    @Test("The thirteen requests return the recipe of the table")
    func thirteenRequests() {
        #expect(Self.requests.count == 13)
        guard Self.repositoryAvailable else {
            #expect(Self.winningIntent(for: "Build a card with spacing", in: Self.plantedRouter) == "DESIGN_CHANGE")
            #expect(Self.winningRecipe(for: "Change the spacing", in: Self.plantedRouter) == "assets/recipes/change-a-token.md")
            return
        }
        #expect(!Self.recipeSignals().isEmpty)
        for entry in Self.requests {
            #expect(Self.winningIntent(for: entry.request) == "DESIGN_CHANGE", "Intent for: \(entry.request)")
            #expect(Self.winningRecipe(for: entry.request) == entry.recipe, "Recipe for: \(entry.request)")
            #expect(FileManager.default.fileExists(atPath: Self.repoRoot.appendingPathComponent("sk-code--skilled-transcriber/sk-code-app/" + entry.recipe).path))
        }
    }

    @Test("The twelve engineering requests keep their intent")
    func engineeringRequests() {
        #expect(Self.engineeringRequests.count == 12)
        guard Self.repositoryAvailable else {
            #expect(Self.winningIntent(for: "Fix the crash in the spacing card", in: Self.plantedRouter) == "DEBUGGING")
            #expect(Self.winningIntent(for: "Change the spacing of the store card", in: Self.plantedRouter) == "DESIGN_CHANGE")
            #expect(Self.winningIntent(for: "Read the store", in: Self.plantedRouter) == "DEBUGGING")
            #expect(Self.winningIntent(for: "Rename the department", in: Self.plantedRouter) == nil)
            return
        }
        for entry in Self.engineeringRequests {
            #expect(Self.winningIntent(for: entry.request) == entry.intent, "Intent for: \(entry.request)")
        }
    }

    @Test("Words inside other words match nothing")
    func wholeWords() {
        guard Self.repositoryAvailable else { return }
        #expect(Self.winningIntent(for: "Rename the department board.") == nil)
        #expect(Self.winningIntent(for: "Enter the password on the card.") == "DESIGN_CHANGE")
        #expect(Self.winningIntent(for: "Debug the layout loop.") == "DEBUGGING")
        #expect(Self.winningRecipe(for: "Rename the department card.") == "assets/recipes/change-a-card.md")
    }

    @Test("The design intent stands first with the plain words")
    func designIntentFirst() {
        guard Self.repositoryAvailable else { return }
        let order = Self.intentOrder()
        #expect(order.first == "DESIGN_CHANGE")
        #expect((order.firstIndex(of: "DESIGN_CHANGE") ?? .max) < (order.firstIndex(of: "IMPLEMENTATION") ?? .min))
        let words = Self.intentKeywords()["DESIGN_CHANGE"] ?? []
        for word in ["colour", "color", "spacing", "copy", "words", "button", "card", "icon", "preview", "badge", "token", "corner", "state", "loading"] {
            #expect(words.contains(word), "Missing plain word: \(word)")
        }
        #expect(Self.routerText.contains(#"SKILL_ROOT / "assets""#))
        #expect(Self.engineeringFirst() == ["DEBUGGING", "TESTING", "VERIFICATION", "BUILD_AND_LAND", "SETTINGS", "PRIVACY"])
        for file in Self.recipeFiles {
            #expect(Self.routerText.contains("\"" + file + "\""), "Unmapped recipe: \(file)")
        }
    }

    @Test("Each recipe stands with five heads and both commands")
    func recipesStand() {
        guard Self.repositoryAvailable else { return }
        for file in Self.recipeFiles {
            let body = Self.text(relativeTo: Self.repoRoot, "sk-code--skilled-transcriber/sk-code-app/" + file)
            #expect(!body.isEmpty, "Missing recipe: \(file)")
            var positions: [String.Index] = []
            for head in Self.recipeHeads {
                #expect(body.contains(head), "\(file) lacks \(head)")
                if let found = body.range(of: head) {
                    positions.append(found.lowerBound)
                }
            }
            #expect(positions == positions.sorted(), "\(file) heads out of order")
            #expect(Self.section(after: "## Look", in: body).contains("bash scripts/app.sh look"), "\(file) Look lacks the look command")
            #expect(Self.section(after: "## Check", in: body).contains("bash scripts/app.sh check-design"), "\(file) Check lacks the check command")
            let handOver = Self.section(after: "## Hand over", in: body).lowercased()
            for word in ["privacy", "deleting", "recording", "cost", "permission"] {
                #expect(handOver.contains(word), "\(file) Hand over lacks \(word)")
            }
        }
        let words = Self.text(relativeTo: Self.repoRoot, "sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-words.md")
        for step in 1...13 {
            #expect(words.contains("\n\(step)."), "Change words lacks step \(step)")
        }
        #expect(!words.contains("\n14."))
    }

    @Test("The start page stands one screen and every link resolves")
    func startPage() {
        let start = Self.text(relativeTo: Self.appRoot, "design-system/START.md")
        #expect(!start.isEmpty)
        #expect(start.split(separator: "\n", omittingEmptySubsequences: false).count <= 64, "Start page longer than one screen")
        for row in ["A colour or a space", "Words", "A card on a page", "How a part behaves"] {
            #expect(start.contains(row), "Start page lacks row: \(row)")
        }
        #expect(start.contains("bash scripts/app.sh look <page>"))
        #expect(start.contains("bash scripts/app.sh check-design"))
        let design = Self.text(relativeTo: Self.appRoot, "design-system/DESIGN.md")
        #expect(design.contains("## Pick a token"))
        #expect(design.contains("## Colour ledger"))
        guard let regex = try? NSRegularExpression(pattern: #"\]\(([^)#]+)(#[^)]*)?\)"#) else { return }
        let base = Self.appRoot.appendingPathComponent("design-system")
        for match in regex.matches(in: start, range: NSRange(start.startIndex..., in: start)) {
            guard let range = Range(match.range(at: 1), in: start) else { continue }
            let target = String(start[range])
            let resolved = base.appendingPathComponent(target).standardizedFileURL
            if resolved.path.hasPrefix(Self.appRoot.path) || Self.repositoryAvailable {
                #expect(FileManager.default.fileExists(atPath: resolved.path), "Dangling start link: \(target)")
            }
        }
    }

    @Test("The start page is linked from the skill and the app pointer")
    func startPageLinks() {
        #expect(Self.text(relativeTo: Self.appRoot, "AGENTS.md").contains("design-system/START.md"))
        guard Self.repositoryAvailable else { return }
        let skill = Self.text(relativeTo: Self.repoRoot, "sk-code--skilled-transcriber/sk-code-app/SKILL.md")
        #expect(skill.contains("app/design-system/START.md"))
        for file in Self.recipeFiles {
            #expect(skill.contains((file as NSString).lastPathComponent), "Skill lacks recipe link: \(file)")
        }
    }

    @Test("The Find words of the recipes stand in the code")
    func findWordsStand() {
        let checks: [(word: String, root: URL, path: String)] = [
            ("TranscriberTokenCatalog", Self.appRoot, "native/sources/native-app/design-system/tokens/token-catalog.swift"),
            ("## Pick a token", Self.appRoot, "design-system/DESIGN.md"),
            ("## Colour ledger", Self.appRoot, "design-system/DESIGN.md"),
            ("TranscriberPalette", Self.appRoot, "native/sources/native-app/design-system/tokens/palette.swift"),
            ("TranscriberStep", Self.appRoot, "native/sources/native-app/design-system/tokens/step.swift"),
            ("DictionaryEmptyCopy", Self.appRoot, "native/sources/native-app/dictionary-copy.swift"),
            ("DictionaryPageCopy", Self.appRoot, "native/sources/native-app/dictionary-copy.swift"),
            ("TranscriberIcon", Self.appRoot, "native/sources/native-app/design-system/atoms/icon.swift"),
            ("Generated by app/design-system/scripts/generate_icons.py", Self.appRoot, "native/sources/native-app/design-system/atoms/phosphor-icon.swift"),
            ("struct TodayCard", Self.appRoot, "native/sources/native-app/meetings-today-overview.swift"),
            ("TranscriberForcedInteractionState", Self.appRoot, "native/sources/native-app/design-system/tokens/forced-state.swift"),
        ]
        for check in checks {
            if check.root == Self.repoRoot && !Self.repositoryAvailable { continue }
            #expect(Self.text(relativeTo: check.root, check.path).contains(check.word), "Find word missing: \(check.word) in \(check.path)")
        }
    }
}
