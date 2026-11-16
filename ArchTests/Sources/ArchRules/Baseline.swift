import Foundation

/// Список исключений — чтобы включить правило на старом коде, не чиня всё сразу.
///
/// Файл `ArchTests/baseline/<правило>.txt`: путь от корня репозитория на строку, `#` — комментарий.
/// Эти файлы правило пропускает, новые проверяет сразу. Путь, которого нет, — ошибка: мёртвые строки не копятся.
public enum Baseline {
    public static func entries(_ rule: String, root: URL = Codebase.repoRoot) -> [String] {
        let url = root.appendingPathComponent("ArchTests/baseline/\(rule).txt")
        guard let text = try? String(contentsOf: url, encoding: .utf8) else { return [] }
        return text.split(separator: "\n")
            .map { $0.split(separator: "#", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? "" }
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    /// Пути из списка, которых нет в репозитории.
    public static func missing(_ entries: [String], root: URL = Codebase.repoRoot) -> [String] {
        entries.filter { !FileManager.default.fileExists(atPath: root.appendingPathComponent($0).path) }
    }
}
