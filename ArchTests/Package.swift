// swift-tools-version: 6.0
import PackageDescription

// Архтесты для UI-тестов: читают исходники UITests/ и проверяют правила. Ни Xcode-проект, ни симулятор не нужны.
let package = Package(
    name: "ArchTests",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-syntax.git", "602.0.0"..<"605.0.0"),
    ],
    targets: [
        .target(
            name: "ArchRules",
            dependencies: [
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftParser", package: "swift-syntax"),
            ]
        ),
        .testTarget(name: "ArchRulesTests", dependencies: ["ArchRules"]),
    ],
    // Правила только читают файлы в одном потоке — строгие проверки Swift 6 о потоках здесь лишние.
    swiftLanguageModes: [.v5]
)
