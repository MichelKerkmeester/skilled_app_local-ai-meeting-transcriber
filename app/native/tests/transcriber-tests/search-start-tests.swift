// ───────────────────────────────────────────────────────────────
// MODULE: Search Start Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import SQLite3
import Testing
@testable import TranscriberCore
@testable import TranscriberApp

/// Guards a typed search that waits before it starts, superseded searches that still run their SQL
/// once the worker is free, and a cancelled search that keeps ranking every match.
@Suite("Search start")
struct SearchStartTests {
    private final class Recorder: @unchecked Sendable {
        private let lock = NSLock()
        private var marks: [ContinuousClock.Instant] = []
        private var finishes: [(status: Int32, steps: Int32)] = []
        func mark() { lock.withLock { marks.append(ContinuousClock.now) } }
        var firstMark: ContinuousClock.Instant? { lock.withLock { marks.first } }
        func finish(_ status: Int32, _ steps: Int32) { lock.withLock { finishes.append((status, steps)) } }
        var finished: [(status: Int32, steps: Int32)] { lock.withLock { finishes } }
        func reset() { lock.withLock { marks = []; finishes = [] } }
    }

    private static func temporaryRoot(_ name: String) throws -> URL {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("\(name)-\(UUID())")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        return root
    }

    @Test("A typed query reaches its search without a scheduled delay, for results and for People")
    @MainActor func immediate() async {
        // A scheduled delay sleeps at least 200 ms, so the bound below holds only without one.
        let bound = Duration.milliseconds(150)
        let results = Recorder()
        let model = GlobalSearchPresentation()
        var start = ContinuousClock.now
        await model.refreshResponse(.init(text: "orchid"), typed: true) { _ in
            results.mark()
            return .init()
        }
        let resultsWait = (results.firstMark ?? .now) - start
        #expect(resultsWait < bound, "typed results waited \(resultsWait)")
        #expect(model.typedAnswers == 1)

        let people = Recorder()
        start = ContinuousClock.now
        await model.refreshPeopleCounted(typed: true) {
            people.mark()
            return []
        }
        let peopleWait = (people.firstMark ?? .now) - start
        #expect(peopleWait < bound, "typed People waited \(peopleWait)")
        #expect(model.typedAnswers == 2)
    }

    @Test("A fast clear cannot bring back the rows of the search it replaced")
    @MainActor func clearWins() async {
        let model = GlobalSearchPresentation()
        let hit = GlobalSearchResult(kind: .meeting, sourceID: "1", date: Date(), title: "Orchid", excerpt: "",
                                     appName: "", bundleID: "", mediaAvailable: false)
        let started = AsyncStream<Void>.makeStream()
        let release = AsyncStream<Void>.makeStream()
        let typed = Task { @MainActor in
            await model.refreshResponse(.init(text: "orchid"), typed: true) { _ in
                started.continuation.yield(())
                var waiting = release.stream.makeAsyncIterator()
                await waiting.next()
                return .init(results: [hit])
            }
        }
        var iterator = started.stream.makeAsyncIterator()
        await iterator.next()
        typed.cancel()
        await model.refreshResponse(.init(text: ""), typed: true) { _ in .init(results: [hit]) }
        release.continuation.yield(())
        await typed.value
        #expect(model.results.isEmpty && model.selection == nil && !model.isLoading)
    }

    @Test("Six changes during a held read run SQL only for the first and the newest")
    func admission() async throws {
        let root = try Self.temporaryRoot("search-start-admission")
        defer { try? FileManager.default.removeItem(at: root) }
        let url = root.appendingPathComponent("transcriber.db")
        let store = DictationStore(databaseURL: url)
        try store.migrateIfNeeded()
        _ = try store.insertMeeting(title: "Orchid review", calendarEventID: nil, startTime: Date().addingTimeInterval(-60),
            endTime: Date(), rawTranscript: "Orchid budget", formattedNotes: "", micAudioPath: nil, systemAudioPath: nil)
        let worker = GlobalSearchWorker(databaseURL: url)
        // A write lock held elsewhere keeps the first read inside the worker until it is released.
        var blocker: OpaquePointer?
        try #require(sqlite3_open(url.path, &blocker) == SQLITE_OK)
        defer { sqlite3_close(blocker) }
        try #require(sqlite3_exec(blocker, "BEGIN IMMEDIATE", nil, nil, nil) == SQLITE_OK)
        let scope = url.path
        let before = PerformanceCounters.value(.globalSearch, scope: scope)
        func query(_ text: String) -> GlobalSearchQuery {
            GlobalSearchQuery(text: text, from: .distantPast, until: Date().addingTimeInterval(60), limit: 100)
        }
        let words = ["o", "or", "orc", "orch", "orchi", "orchid"]
        var tasks = [Task { try await worker.searchResponse(query(words[0])) }]
        while PerformanceCounters.value(.globalSearch, scope: scope) == before {
            try await Task.sleep(for: .milliseconds(1))
        }
        // Each change cancels the search before it, as the panel's task does.
        for word in words.dropFirst() {
            tasks.last?.cancel()
            tasks.append(Task { try await worker.searchResponse(query(word)) })
        }
        try #require(sqlite3_exec(blocker, "COMMIT", nil, nil, nil) == SQLITE_OK)
        for task in tasks.dropLast() { _ = await task.result }
        let newest = try await tasks[tasks.count - 1].value
        #expect(PerformanceCounters.value(.globalSearch, scope: scope) - before == 2)
        #expect(newest.results.map(\.title) == ["Orchid review"])
    }

    @Test("A cancelled broad match stops inside its first SQLite step and leaves the connection clean")
    func interrupt() async throws {
        let root = try Self.temporaryRoot("search-start-interrupt")
        defer { try? FileManager.default.removeItem(at: root) }
        let url = root.appendingPathComponent("transcriber.db")
        var db: OpaquePointer?
        try #require(sqlite3_open(url.path, &db) == SQLITE_OK)
        defer { sqlite3_close(db) }
        let fixture = """
            PRAGMA journal_mode=WAL;
            CREATE TABLE dictations(id INTEGER PRIMARY KEY,timestamp TEXT,raw_text TEXT,source TEXT,target_app_name TEXT,target_app_bundle_id TEXT,deleted_at REAL);
            WITH RECURSIVE n(i) AS (VALUES(1) UNION ALL SELECT i+1 FROM n WHERE i<10000)
              INSERT INTO dictations SELECT i,'2026-11-01T10:00:00Z','common item ' || i || ' about the harbour budget','dictation','','',NULL FROM n;
            """
        try #require(sqlite3_exec(db, fixture, nil, nil, nil) == SQLITE_OK)
        let index = try GlobalSearchIndex(databaseURL: url)
        let query = GlobalSearchQuery(text: "common", kinds: [.dictation], limit: 200)
        let recorder = Recorder()
        index.readProbe = { event in
            if case .finished(let status, let steps) = event { recorder.finish(status, steps) }
        }
        let reference = try index.search(query)
        #expect(reference.count == 200)
        let fullSteps = recorder.finished.first?.steps ?? 0
        #expect(fullSteps > 50_000, "the broad match is too small to show an interruption: \(fullSteps) steps")

        recorder.reset()
        index.readProbe = { event in
            switch event {
            case .willStep: withUnsafeCurrentTask { $0?.cancel() }
            case .finished(let status, let steps): recorder.finish(status, steps)
            }
        }
        let cancelled = await Task { try index.search(query) }.result
        var cancellations = 0
        var rows = -1
        switch cancelled {
        case .success(let page): rows = page.count
        case .failure(let error): if error is CancellationError { cancellations += 1 }
        }
        #expect(cancellations == 1, "the cancelled search returned \(rows) rows")
        let finished = recorder.finished
        #expect(finished.count == 1)
        #expect(finished.first?.status == SQLITE_INTERRUPT)
        #expect((finished.first?.steps ?? .max) < 5_000, "steps after cancel: \(finished.first?.steps ?? -1) of \(fullSteps)")
        #expect(index.cancellationHandlers == 0)

        index.readProbe = nil
        let successor = try index.search(query)
        #expect(successor == reference)
        #expect(index.cancellationHandlers == 0)
    }
}
