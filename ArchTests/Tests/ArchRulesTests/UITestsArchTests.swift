import ArchRules
import Foundation
import Testing

/// Включённые правила на настоящих UI-тестах — с настройками из `ArchConfig`.
///
/// С `ARCH_UPDATE_BASELINE=1` не падает, а записывает все нынешние нарушения в списки исключений.
/// Сводка — в выводе и в `ArchTests/build/arch-summary.md`.
@Suite(.serialized)
struct UITestsArchTests {
    static let config = ArchConfig.settings
    static let uiTests = Codebase.load(config.uiTestsDir)
    static let rules = UITestRules(config)

    @Test("Правило на настоящих UI-тестах", arguments: rules.enabled.map(\.name))
    func rule(_ name: String) throws {
        let rule = try #require(Self.rules.enabled.first { $0.name == name })
        let found = rule.violations(in: Self.uiTests)
        if Baseline.updating {
            try Baseline.write(name, found)
            return
        }
        let baseline = Baseline.entries(name)
        #expect(Baseline.missing(baseline).isEmpty, "в ArchTests/baseline/\(name).txt есть пути, которых нет: \(Baseline.missing(baseline))")
        let left = Baseline.filter(found, baseline)
        #expect(left.isEmpty, "\(rule.summary)\n\(left.map(\.description).joined(separator: "\n"))")
    }

    @Test("Сводка по правилам")
    func summary() throws {
        var lines: [String] = []
        for rule in Self.rules.all {
            if Self.config.disabledRules.contains(rule.name) {
                lines.append("- \(rule.name): выключено в ArchConfig")
                continue
            }
            let found = rule.violations(in: Self.uiTests)
            if found.contains(where: { $0.path == "-" }) {
                lines.append("- \(rule.name): НЕЧЕГО ПРОВЕРЯТЬ — поправьте папки в ArchConfig или выключите правило в disabledRules")
                continue
            }
            let baseline = Baseline.updating ? Array(Set(found.map(\.path))) : Baseline.entries(rule.name)
            let fixed = baseline.filter { path in !found.contains { $0.path == path } }
            lines.append("- \(rule.name): \(baseline.count) файлов в списке исключений"
                + (fixed.isEmpty ? "" : "; уже исправлены, удалите строки: \(fixed.sorted().joined(separator: ", "))"))
        }
        let report = "# Архтесты: сводка\n\n" + lines.joined(separator: "\n") + "\n"
        print(report)
        let dir = Codebase.repoRoot.appendingPathComponent("ArchTests/build")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try report.write(to: dir.appendingPathComponent("arch-summary.md"), atomically: true, encoding: .utf8)
    }
}
