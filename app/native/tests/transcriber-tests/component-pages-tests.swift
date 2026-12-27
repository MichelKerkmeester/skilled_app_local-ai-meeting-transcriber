// ───────────────────────────────────────────────────────────────
// MODULE: Component Pages Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing

/// The component page contract: every generated block on every page and folder list is current
/// with the Swift code, every page stands beside its Swift file and names its real Swift type,
/// the links and the document shape hold, and a planted drift of each block kind fails the
/// generator check by name.
@Suite("Component pages")
struct ComponentPagesTests {
    struct Manifest: Decodable {
        let components: [Component]
    }

    struct Component: Decodable {
        let name: String
        let swiftType: String?
        let file: String
        let page: String?
    }

    static var repoApp: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
    }

    static var sourcesRoot: URL { repoApp.appendingPathComponent("native/sources/native-app") }
    static var generator: URL { repoApp.appendingPathComponent("design-system/scripts/component-pages.py") }
    static var linker: URL { repoApp.appendingPathComponent("design-system/scripts/component-links.py") }
    static var shaper: URL { repoApp.appendingPathComponent("design-system/scripts/check-readme-shape.py") }

    static func manifest() throws -> Manifest {
        try JSONDecoder().decode(Manifest.self, from: Data(contentsOf: repoApp.appendingPathComponent("design-system/components.json")))
    }

    static func runScript(_ script: URL, root: URL, arguments: [String]) -> (Int32, String) {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = ["python3", script.path, "--root", root.path] + arguments
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = pipe
        do {
            try process.run()
        } catch {
            return (-1, "\(error)")
        }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return (process.terminationStatus, String(data: data, encoding: .utf8) ?? "")
    }

    static func runGenerator(root: URL, arguments: [String]) -> (Int32, String) {
        runScript(generator, root: root, arguments: arguments)
    }

    static func makeStage() throws -> URL {
        // A copied app tree has no folder above it, so a staging folder links the app in.
        let stage = FileManager.default.temporaryDirectory
            .appendingPathComponent("component-pages-live-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: stage, withIntermediateDirectories: true)
        try FileManager.default.createSymbolicLink(
            at: stage.appendingPathComponent("app"), withDestinationURL: Self.repoApp)
        return stage
    }

    static func copyTree(from source: URL, to target: URL) throws {
        let fileManager = FileManager.default
        try fileManager.createDirectory(at: target, withIntermediateDirectories: true)
        for name in try fileManager.contentsOfDirectory(atPath: source.path) {
            let from = source.appendingPathComponent(name)
            let to = target.appendingPathComponent(name)
            if let destination = try? fileManager.destinationOfSymbolicLink(atPath: from.path) {
                try fileManager.createSymbolicLink(atPath: to.path, withDestinationPath: destination)
            } else {
                var isDirectory: ObjCBool = false
                if fileManager.fileExists(atPath: from.path, isDirectory: &isDirectory), isDirectory.boolValue {
                    try copyTree(from: from, to: to)
                } else {
                    try fileManager.copyItem(at: from, to: to)
                }
            }
        }
    }

    static func makeShapeStage() throws -> URL {
        // The shape check follows relative links, so its tree keeps the documents as real files.
        let fileManager = FileManager.default
        let stage = fileManager.temporaryDirectory
            .appendingPathComponent("component-shape-live-\(UUID().uuidString)")
        let app = stage.appendingPathComponent("app")
        try fileManager.createDirectory(at: app, withIntermediateDirectories: true)
        try copyTree(from: Self.repoApp.appendingPathComponent("design-system"),
                     to: app.appendingPathComponent("design-system"))
        try fileManager.createSymbolicLink(at: app.appendingPathComponent("assets"),
                                           withDestinationURL: Self.repoApp.appendingPathComponent("assets"))
        try fileManager.createSymbolicLink(at: app.appendingPathComponent("native"),
                                           withDestinationURL: Self.repoApp.appendingPathComponent("native"))
        // The guides and page documents link to the skill recipes beside the app folder
        // in the repository. A gate copies the app folder alone, so the staged tree gives
        // those sibling targets a place when the repository folder is absent.
        let sibling = Self.repoApp.deletingLastPathComponent().appendingPathComponent("sk-code--skilled-transcriber")
        let staged = stage.appendingPathComponent("sk-code--skilled-transcriber")
        if fileManager.fileExists(atPath: sibling.path) {
            try fileManager.createSymbolicLink(at: staged, withDestinationURL: sibling)
        } else {
            // Every skill file a design system document links to gets a stand-in
            // at the place the link names, so the shape check can judge the link.
            for name in ["recipes/add-a-part.md", "recipes/change-a-token.md",
                         "recipes/change-words.md", "recipes/change-a-picture.md",
                         "recipes/change-a-card.md", "references/swiftui/design-system.md",
                         "references/swiftui/design-system-folder.md"] {
                let standIn = staged.appendingPathComponent(name)
                try fileManager.createDirectory(
                    at: standIn.deletingLastPathComponent(), withIntermediateDirectories: true)
                try Data().write(to: standIn)
            }
        }
        return stage
    }

    @Test("the generated blocks on every page and folder list are current")
    func generatedBlocksAreCurrent() throws {
        let stage = try Self.makeStage()
        defer { try? FileManager.default.removeItem(at: stage) }
        let (status, output) = Self.runGenerator(root: stage, arguments: ["--check"])
        #expect(status == 0, "component-pages.py --check failed:\n\(output)")
        #expect(output.contains("issues 0"), "\(output)")
    }

    @Test("the links of every part, token, helper and page resolve to their source")
    func componentLinksAreCurrent() throws {
        let stage = try Self.makeStage()
        defer { try? FileManager.default.removeItem(at: stage) }
        let (status, output) = Self.runScript(Self.linker, root: stage, arguments: ["--check"])
        #expect(status == 0, "component-links.py --check failed:\n\(output)")
        #expect(output.contains("issues 0"), "\(output)")
    }

    @Test("every design system document stays inside the shape template")
    func readmeShapeIsClean() throws {
        let stage = try Self.makeShapeStage()
        defer { try? FileManager.default.removeItem(at: stage) }
        let (status, output) = Self.runScript(Self.shaper, root: stage, arguments: [])
        #expect(status == 0, "check-readme-shape.py failed:\n\(output)")
        #expect(output.contains("issues 0"), "\(output)")
    }

    @Test("every page stands beside its Swift file and names its real Swift type")
    func pagesBesideSwiftFiles() throws {
        let manifest = try Self.manifest()
        for component in manifest.components {
            let page = try #require(component.page)
            let parts = page.split(separator: "/")
            #expect(parts.count == 3 && parts[0] == "design-system" && parts[2].hasSuffix(".md"),
                    "\(component.name) page \(page) is not a slug page in a tier folder")
            let fileParts = component.file.split(separator: "/")
            #expect(fileParts.count >= 3 && String(parts[1]) == String(fileParts[1]),
                    "\(component.name) page \(page) does not stand beside \(component.file)")
            let type = try #require(component.swiftType)
            let source = try String(contentsOf: Self.sourcesRoot.appendingPathComponent(component.file), encoding: .utf8)
            let declaration = "\\b(?:struct|enum|class|actor|typealias|protocol)\\s+\(NSRegularExpression.escapedPattern(for: type))\\b"
            #expect(source.range(of: declaration, options: .regularExpression) != nil,
                    "\(component.name) Swift type \(type) does not stand in \(component.file)")
            let url = Self.sourcesRoot.appendingPathComponent(page)
            let text = try String(contentsOf: url, encoding: .utf8)
            #expect(text.hasPrefix("# "), "\(component.name) page has no title first")
            let slug = String(parts[2].dropLast(3))
            let layerReadme = try String(contentsOf: Self.sourcesRoot.appendingPathComponent("design-system/\(parts[1])/README.md"), encoding: .utf8)
            let generated = layerReadme.components(separatedBy: "\n").first { $0.hasPrefix("- [`\(slug).md`](") }
            let line = try #require(generated, "\(component.name) generated folder list has no entry for \(slug).md")
            let fileName = (component.file as NSString).lastPathComponent
            #expect(line.contains("(`\(type)`) in `\(fileName)`"),
                    "\(component.name) generated folder list does not name \(type) in \(fileName): \(line)")
            let swiftTypeRow = "| Swift type | `\(type)` |"
            #expect(text.contains(swiftTypeRow),
                    "\(component.name) page \(page) does not name its real Swift type \(type)")
            let facts = try #require(text.range(of: swiftTypeRow))
            let when = try #require(text.range(of: "\n## When to use it\n"))
            let properties = try #require(text.range(of: "\n## Properties\n"))
            #expect(facts.lowerBound < when.lowerBound,
                    "\(component.name) page puts its Swift type after its hand-written sections")
            #expect(when.lowerBound < properties.lowerBound,
                    "\(component.name) page puts generated blocks before its hand-written sections")
        }
        // A token file or helper without a page has a README of its own in its component folder.
        let fileManager = FileManager.default
        for layer in ["atoms", "molecules", "organisms", "tokens"] {
            let folder = Self.sourcesRoot.appendingPathComponent("design-system/\(layer)")
            let names = try fileManager.contentsOfDirectory(atPath: folder.path).filter { $0.hasSuffix(".swift") }.sorted()
            for name in names {
                let file = "design-system/\(layer)/\(name)"
                if manifest.components.contains(where: { $0.file == file }) { continue }
                let stem = String(name.dropLast(".swift".count))
                let readme = Self.repoApp.appendingPathComponent("design-system/components/\(layer)/\(stem)/README.md")
                guard let own = try? String(contentsOf: readme, encoding: .utf8) else {
                    #expect(Bool(false), "\(layer)/\(stem)/README.md is missing")
                    continue
                }
                #expect((try? fileManager.destinationOfSymbolicLink(atPath: readme.path)) == nil,
                        "\(layer)/\(stem)/README.md is a link, not its own README")
                #expect(own.hasPrefix("# "), "\(layer)/\(stem)/README.md has no title first")
            }
        }
    }

    @Test("every part folder README is a real file, and the page beside the Swift file leads to it")
    func partFolderReadmesAreRealFiles() throws {
        let fileManager = FileManager.default
        let manifest = try Self.manifest()
        for component in manifest.components {
            let page = try #require(component.page)
            let parts = page.split(separator: "/")
            guard parts.count == 3, parts[2].hasSuffix(".md") else { continue }
            let slug = String(parts[2].dropLast(3))
            let readme = Self.repoApp.appendingPathComponent("design-system/components/\(parts[1])/\(slug)/README.md")
            let text = try String(contentsOf: readme, encoding: .utf8)
            #expect((try? fileManager.destinationOfSymbolicLink(atPath: readme.path)) == nil,
                    "\(component.name) folder README is a link, not a real file")
            #expect(text.hasPrefix("# "), "\(component.name) folder README has no title first")
            let beside = Self.sourcesRoot.appendingPathComponent(page)
            #expect(beside.resolvingSymlinksInPath().path == readme.resolvingSymlinksInPath().path,
                    "\(page) does not lead to the README in the design system folder")
        }
    }

    @Test("every token README is a real file and copies no token value")
    func tokenReadmesAreRealFiles() throws {
        let fileManager = FileManager.default
        let tokens = Self.repoApp.appendingPathComponent("design-system/components/tokens")
        let enumerator = try #require(fileManager.enumerator(at: tokens, includingPropertiesForKeys: nil))
        while let url = enumerator.nextObject() as? URL {
            guard url.lastPathComponent == "README.md" else { continue }
            #expect((try? fileManager.destinationOfSymbolicLink(atPath: url.path)) == nil,
                    "\(url.path) is a link, not a real README")
            let text = try String(contentsOf: url, encoding: .utf8)
            #expect(text.range(of: "#[0-9A-Fa-f]{6}", options: .regularExpression) == nil,
                    "\(url.lastPathComponent) in \(url.deletingLastPathComponent().lastPathComponent) writes a token value by hand")
        }
    }

    @Test("every folder README lists each Swift file of its folder")
    func folderReadmesListEveryFile() throws {
        let folders = [
            Self.sourcesRoot.appendingPathComponent("design-system"),
            Self.sourcesRoot.appendingPathComponent("design-system/atoms"),
            Self.sourcesRoot.appendingPathComponent("design-system/molecules"),
            Self.sourcesRoot.appendingPathComponent("design-system/organisms"),
            Self.sourcesRoot.appendingPathComponent("design-system/tokens"),
        ]
        for folder in folders {
            let readme = try String(contentsOf: folder.appendingPathComponent("README.md"), encoding: .utf8)
            for name in try FileManager.default.contentsOfDirectory(atPath: folder.path) where name.hasSuffix(".swift") {
                #expect(readme.contains(name), "\(folder.lastPathComponent)/README.md does not list \(name)")
            }
        }
        let tokens = try String(contentsOf: Self.sourcesRoot.appendingPathComponent("design-system/tokens/README.md"), encoding: .utf8)
        #expect(tokens.range(of: "#[0-9A-Fa-f]{6}", options: .regularExpression) == nil,
                "the tokens README writes a token value by hand")
    }

    @Test("the package exclude lists every page beside the Swift files")
    func packageExcludeListsEveryPage() throws {
        let package = try String(contentsOf: Self.repoApp.appendingPathComponent("native/Package.swift"), encoding: .utf8)
        let designSystem = Self.sourcesRoot.appendingPathComponent("design-system")
        let paths = try FileManager.default.subpathsOfDirectory(atPath: designSystem.path)
            .filter { $0.hasSuffix(".md") }.sorted()
        for path in paths {
            #expect(package.contains("\"design-system/\(path)\""), "Package.swift does not exclude design-system/\(path)")
        }
    }

    // MARK: - Planted drifts on invented parts

    static let widgetSwift = """
    import SwiftUI

    struct DemoWidget: View {
        enum Tone {
            case quiet, loud
        }

        /// The words on the widget.
        let title: String
        var tone: Tone = .quiet

        var body: some View {
            Text(title).foregroundStyle(TranscriberTheme.accentDemo)
        }
    }
    """

    static let callerSwift = """
    import SwiftUI

    struct DemoCaller: View {
        var body: some View {
            DemoWidget(title: "One")
        }
    }
    """

    static func markers(_ kind: String) -> String {
        "<!-- component-pages:\(kind):start -->\nWRONG\n<!-- component-pages:\(kind):end -->"
    }

    static func makeTree() throws -> URL {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("component-pages-\(UUID().uuidString)")
        let sources = root.appendingPathComponent("app/native/sources/native-app/design-system")
        let atoms = sources.appendingPathComponent("atoms")
        try FileManager.default.createDirectory(at: atoms, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: sources.appendingPathComponent("molecules"), withIntermediateDirectories: true)
        try widgetSwift.write(to: atoms.appendingPathComponent("widget.swift"), atomically: true, encoding: .utf8)
        try callerSwift.write(to: atoms.appendingPathComponent("caller.swift"), atomically: true, encoding: .utf8)
        let docs = root.appendingPathComponent("app/design-system")
        try FileManager.default.createDirectory(at: docs.appendingPathComponent("tokens"), withIntermediateDirectories: true)
        let components = """
        {"components": [{"name": "Widget", "tier": 1, "swiftType": "DemoWidget", \
        "file": "design-system/atoms/widget.swift", "page": "design-system/atoms/widget.md", "gallery": "widget"}]}
        """
        try components.write(to: docs.appendingPathComponent("components.json"), atomically: true, encoding: .utf8)
        let tokens = """
        {"Roles": {"color": {"accentDemo": {"$type": "color", "$value": "#112233", \
        "$description": "The demo accent role."}}}}
        """
        try tokens.write(to: docs.appendingPathComponent("tokens/tokens.json"), atomically: true, encoding: .utf8)
        try ("Intro.\n\n" + markers("manifest-list") + "\n").write(
            to: docs.appendingPathComponent("README.md"), atomically: true, encoding: .utf8)
        let page = "# Widget\n\nHand words that stay.\n\n## Properties\n" + markers("properties")
            + "\n\n## Tokens\n" + markers("tokens")
            + "\n\n## Where it is used\n" + markers("where-used") + "\n"
        try page.write(to: atoms.appendingPathComponent("widget.md"), atomically: true, encoding: .utf8)
        try ("# Atoms\n\n" + markers("folder-list") + "\n").write(
            to: atoms.appendingPathComponent("README.md"), atomically: true, encoding: .utf8)
        return root
    }

    static func replace(_ needle: String, with replacement: String, in file: URL) throws {
        var text = try String(contentsOf: file, encoding: .utf8)
        text = text.replacingOccurrences(of: needle, with: replacement)
        try text.write(to: file, atomically: true, encoding: .utf8)
    }

    @Test("a changed default is caught by name as a properties drift")
    func plantedPropertiesDrift() throws {
        let root = try Self.makeTree()
        defer { try? FileManager.default.removeItem(at: root) }
        let applied = Self.runGenerator(root: root, arguments: ["--apply", "--without-manifest-list"])
        #expect(applied.0 == 0, "\(applied.1)")
        let swift = root.appendingPathComponent("app/native/sources/native-app/design-system/atoms/widget.swift")
        try Self.replace(".quiet", with: ".loud", in: swift)
        let (status, output) = Self.runGenerator(root: root, arguments: ["--check", "--without-manifest-list"])
        #expect(status == 1, "\(output)")
        #expect(output.contains("widget.md properties"), "\(output)")
    }

    @Test("a changed token value is caught by name as a tokens drift")
    func plantedTokensDrift() throws {
        let root = try Self.makeTree()
        defer { try? FileManager.default.removeItem(at: root) }
        let applied = Self.runGenerator(root: root, arguments: ["--apply", "--without-manifest-list"])
        #expect(applied.0 == 0, "\(applied.1)")
        let tokens = root.appendingPathComponent("app/design-system/tokens/tokens.json")
        try Self.replace("#112233", with: "#445566", in: tokens)
        let (status, output) = Self.runGenerator(root: root, arguments: ["--check", "--without-manifest-list"])
        #expect(status == 1, "\(output)")
        #expect(output.contains("widget.md tokens"), "\(output)")
    }

    @Test("a new caller is caught by name as a where used drift")
    func plantedWhereUsedDrift() throws {
        let root = try Self.makeTree()
        defer { try? FileManager.default.removeItem(at: root) }
        let applied = Self.runGenerator(root: root, arguments: ["--apply", "--without-manifest-list"])
        #expect(applied.0 == 0, "\(applied.1)")
        let second = root.appendingPathComponent("app/native/sources/native-app/design-system/atoms/second-caller.swift")
        try Self.callerSwift.write(to: second, atomically: true, encoding: .utf8)
        let (status, output) = Self.runGenerator(root: root, arguments: ["--check", "--without-manifest-list"])
        #expect(status == 1, "\(output)")
        #expect(output.contains("widget.md where-used"), "\(output)")
    }

    @Test("a changed folder list entry is caught by name as a folder list drift")
    func plantedFolderListDrift() throws {
        let root = try Self.makeTree()
        defer { try? FileManager.default.removeItem(at: root) }
        let applied = Self.runGenerator(root: root, arguments: ["--apply", "--without-manifest-list"])
        #expect(applied.0 == 0, "\(applied.1)")
        let folder = root.appendingPathComponent("app/native/sources/native-app/design-system/atoms/README.md")
        try Self.replace("`widget.md`", with: "`gone.md`", in: folder)
        let (status, output) = Self.runGenerator(root: root, arguments: ["--check", "--without-manifest-list"])
        #expect(status == 1, "\(output)")
        #expect(output.contains("atoms/README.md folder-list"), "\(output)")
    }
}
