import ArchRules
import Testing

/// Список исключений пропускает названные файлы и не терпит мёртвых строк.
struct BaselineTests {
    let dir = "arch-violations/no-sleeps"

    @Test func withoutBaselineRuleFails() {
        #expect(!UITestRules.noSleeps.violations(in: Codebase.load(dir)).isEmpty)
    }

    @Test func baselinedFilesAreSkipped() {
        let codebase = Codebase.load(dir)
        let bad = codebase.files.filter { $0.name.hasPrefix("Bad") }.map(\.path)
        #expect(UITestRules.noSleeps.violations(in: codebase.excluding(bad)).isEmpty)
    }

    @Test func partialBaselineStillCatchesTheRest() {
        let codebase = Codebase.load(dir)
        let firstBad = codebase.files.first { $0.name.hasPrefix("Bad") }!.path
        #expect(!UITestRules.noSleeps.violations(in: codebase.excluding([firstBad])).isEmpty)
    }

    @Test func deadEntryIsReported() {
        #expect(Baseline.missing(["\(dir)/RemovedLongAgo.swift"]) == ["\(dir)/RemovedLongAgo.swift"])
    }
}
