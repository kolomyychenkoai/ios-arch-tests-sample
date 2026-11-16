import ArchRules
import Testing

/// Все правила из `UITestRules` на настоящих UI-тестах (`UITests/`).
struct UITestsArchTests {
    static let uiTests = Codebase.load("UITests")

    @Test("Правило на настоящих UI-тестах", arguments: UITestRules.all.map(\.name))
    func rule(_ name: String) throws {
        let rule = try #require(UITestRules.all.first { $0.name == name })
        let baseline = Baseline.entries(name)
        #expect(Baseline.missing(baseline).isEmpty, "в ArchTests/baseline/\(name).txt есть пути, которых нет: \(Baseline.missing(baseline))")
        let violations = rule.violations(in: Self.uiTests.excluding(baseline))
        #expect(violations.isEmpty, "\(rule.summary)\n\(violations.map(\.description).joined(separator: "\n"))")
    }
}
