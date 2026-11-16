import ArchRules
import Foundation
import Testing

/// Каждое правило обязано поймать свой плохой пример — даже выключенное в `ArchConfig`.
/// Идёт на настройках образца (`ArchSettings.example`), под которые написаны примеры.
///
/// Плохие примеры — `ArchTests/violations/<правило>/`, в проект Xcode не входят.
/// Файлы `Bad*.swift` — нарушение: правило должно назвать каждый. Остальные — нормальный код рядом,
/// на них правило жаловаться не должно.
struct RulesCatchViolationsTests {
    static let rules = UITestRules(.example)
    static let violations = "ArchTests/violations"

    @Test("Правило ловит свой плохой пример", arguments: rules.all.map(\.name))
    func catches(_ name: String) throws {
        let rule = try #require(Self.rules.all.first { $0.name == name })
        let codebase = Codebase.load("\(Self.violations)/\(name)")
        let bad = codebase.files.filter { $0.name.hasPrefix("Bad") }.map(\.path)
        try #require(!bad.isEmpty, "нет плохого примера: \(Self.violations)/\(name)/**/Bad*.swift")

        let found = rule.violations(in: codebase)
        let named = Set(found.map(\.path))
        for path in bad {
            #expect(named.contains(path), "правило \(name) не назвало \(path)\n\(found.map(\.description).joined(separator: "\n"))")
        }
        let wrong = named.subtracting(bad)
        #expect(wrong.isEmpty, "правило \(name) жалуется на нормальный код: \(wrong.sorted())\n\(found.map(\.description).joined(separator: "\n"))")
    }

    @Test("Нет папок с плохими примерами без правила")
    func noOrphanFolders() throws {
        let dir = Codebase.repoRoot.appendingPathComponent(Self.violations)
        let folders = try FileManager.default.contentsOfDirectory(atPath: dir.path)
            .filter { var isDir: ObjCBool = false; return FileManager.default.fileExists(atPath: dir.appendingPathComponent($0).path, isDirectory: &isDir) && isDir.boolValue }
        let orphan = Set(folders).subtracting(Self.rules.all.map(\.name))
        #expect(orphan.isEmpty, "папки без правила: \(orphan.sorted())")
    }

    @Test("Правилу нечего проверять — это нарушение, а не зелёный тест")
    func emptyCodebaseFails() {
        for rule in Self.rules.all {
            #expect(!rule.violations(in: Codebase(files: [])).isEmpty, "\(rule.name) молча проходит на пустом наборе")
        }
    }
}
