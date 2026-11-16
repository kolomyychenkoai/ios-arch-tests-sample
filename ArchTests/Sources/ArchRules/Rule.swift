import SwiftSyntax

/// Нарушение: где и что не так.
public struct Violation: CustomStringConvertible, Equatable {
    public let rule: String
    public let path: String
    public let line: Int
    public let message: String

    public var description: String { "\(path):\(line): [\(rule)] \(message)" }
}

/// Правило: имя, что требует, и проверка.
///
/// `subjects` — что правило проверяет (файлы, типы, тесты). Если проверять нечего — это тоже нарушение:
/// правило не должно молча проходить, когда переименовали папку или базовый класс.
public struct Rule {
    public let name: String
    public let summary: String
    let subjects: (Codebase) -> Int
    let check: (Codebase, Reporter) -> Void

    public func violations(in codebase: Codebase) -> [Violation] {
        guard subjects(codebase) > 0 else {
            return [Violation(rule: name, path: "-", line: 0, message: "правилу нечего проверять — проверьте папки и имена в ArchConfig или выключите правило")]
        }
        let reporter = Reporter(rule: name)
        check(codebase, reporter)
        return reporter.found
    }
}

final class Reporter {
    let rule: String
    var found: [Violation] = []

    init(rule: String) { self.rule = rule }

    func report(_ file: SourceFile, _ node: some SyntaxProtocol, _ message: String) {
        found.append(Violation(rule: rule, path: file.path, line: file.line(of: node), message: message))
    }
}

