import Foundation

/// Список исключений — чтобы включить правило на старом коде, не чиня всё сразу.
///
/// `ArchTests/baseline/<правило>.txt`: путь к файлу от корня репозитория на строку, `#` — комментарий.
/// Нарушения в этих файлах правило пропускает, новые проверяет сразу.
///
/// Заполнять руками не нужно: `scripts/arch-tests.sh --update-baseline` (или `ARCH_UPDATE_BASELINE=1 swift test`)
/// записывает все нынешние нарушения. Путь, которого нет в репо, — ошибка: мёртвые строки не копятся.
public enum Baseline {
    public static var updating: Bool { ProcessInfo.processInfo.environment["ARCH_UPDATE_BASELINE"] == "1" }

    public static func url(_ rule: String, root: URL = Codebase.repoRoot) -> URL {
        root.appendingPathComponent("ArchTests/baseline/\(rule).txt")
    }

    public static func entries(_ rule: String, root: URL = Codebase.repoRoot) -> [String] {
        guard let text = try? String(contentsOf: url(rule, root: root), encoding: .utf8) else { return [] }
        return text.split(separator: "\n")
            .map { $0.split(separator: "#", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? "" }
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    /// Пути из списка, которых нет в репозитории.
    public static func missing(_ entries: [String], root: URL = Codebase.repoRoot) -> [String] {
        entries.filter { !FileManager.default.fileExists(atPath: root.appendingPathComponent($0).path) }
    }

    /// Нарушения без тех, что в файлах из списка.
    public static func filter(_ violations: [Violation], _ entries: [String]) -> [Violation] {
        violations.filter { !entries.contains($0.path) }
    }

    /// Записывает файлы с нарушениями в список правила. Нет нарушений — файл удаляется.
    public static func write(_ rule: String, _ violations: [Violation], root: URL = Codebase.repoRoot) throws {
        let file = url(rule, root: root)
        let paths = Array(Set(violations.map(\.path).filter { $0 != "-" })).sorted()
        if paths.isEmpty {
            try? FileManager.default.removeItem(at: file)
            return
        }
        try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        let text = "# Создано scripts/arch-tests.sh --update-baseline. Цель — пустой список: чините файл и удаляйте строку.\n"
            + paths.joined(separator: "\n") + "\n"
        try text.write(to: file, atomically: true, encoding: .utf8)
    }
}
