# Плохие примеры для архтестов

По папке на правило из `ArchTests/Sources/ArchRules/UITestRules.swift` (на настройках образца `ArchSettings.example`), внутри — те же папки, что в `UITests/`
(`Tests/`, `Screens/`, `Support/`). Файлы `Bad*.swift` нарушают правило — `RulesCatchViolationsTests` проверяет,
что правило называет каждый из них. Остальные файлы — нормальный код рядом: на них правило жаловаться не должно.

Эти файлы не входят в проект Xcode — их только читает SwiftSyntax.
