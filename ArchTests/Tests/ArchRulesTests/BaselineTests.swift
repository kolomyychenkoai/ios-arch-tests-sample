import ArchRules
import Foundation
import Testing

/// Список исключений: автозаполнение, пропуск записанных файлов, новые нарушения ловятся, мёртвые строки видны.
struct BaselineTests {
    let dir = "ArchTests/violations/no-sleeps"
    let rule = UITestRules(.example).noSleeps
    var found: [Violation] { rule.violations(in: Codebase.load(dir)) }

    func tempRoot() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    @Test func generatedBaselineMakesRuleGreen() throws {
        let root = try tempRoot()
        try Baseline.write(rule.name, found, root: root)
        let entries = Baseline.entries(rule.name, root: root)
        #expect(!entries.isEmpty)
        #expect(Baseline.filter(found, entries).isEmpty)
    }

    @Test func newViolationIsCaughtDespiteBaseline() throws {
        let root = try tempRoot()
        let first = try #require(found.first).path
        try Baseline.write(rule.name, found.filter { $0.path == first }, root: root)
        let left = Baseline.filter(found, Baseline.entries(rule.name, root: root))
        #expect(!left.isEmpty)
        #expect(!left.contains { $0.path == first })
    }

    @Test func emptyResultRemovesFile() throws {
        let root = try tempRoot()
        try Baseline.write(rule.name, found, root: root)
        try Baseline.write(rule.name, [], root: root)
        #expect(!FileManager.default.fileExists(atPath: Baseline.url(rule.name, root: root).path))
    }

    @Test func deadEntryIsReported() {
        #expect(Baseline.missing(["\(dir)/RemovedLongAgo.swift"]) == ["\(dir)/RemovedLongAgo.swift"])
    }
}
