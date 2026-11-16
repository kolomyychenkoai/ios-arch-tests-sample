import Foundation
import SwiftParser
import SwiftSyntax

/// Один разобранный файл Swift.
public struct SourceFile {
    /// Путь от корня репозитория: `UITests/Tests/SearchTests.swift`.
    public let path: String
    public let tree: SourceFileSyntax
    let converter: SourceLocationConverter

    public var name: String { (path as NSString).lastPathComponent }

    /// Файл лежит в папке с таким именем где-то в пути: `inFolder("Screens")`.
    public func inFolder(_ folder: String) -> Bool { path.split(separator: "/").dropLast().contains { $0 == folder } }

    func line(of node: some SyntaxProtocol) -> Int { node.startLocation(converter: converter).line }
}

/// Набор файлов, по которому идут правила.
public struct Codebase {
    public let files: [SourceFile]

    public init(files: [SourceFile]) { self.files = files }

    /// Все `.swift` в папке [directory] (путь от корня репозитория).
    public static func load(_ directory: String, root: URL = Codebase.repoRoot) -> Codebase {
        let base = root.appendingPathComponent(directory)
        let enumerator = FileManager.default.enumerator(at: base, includingPropertiesForKeys: nil)
        var files: [SourceFile] = []
        while let url = enumerator?.nextObject() as? URL {
            guard url.pathExtension == "swift", let text = try? String(contentsOf: url, encoding: .utf8) else { continue }
            let path = String(url.standardizedFileURL.path.dropFirst(root.standardizedFileURL.path.count + 1))
            let tree = Parser.parse(source: text)
            files.append(SourceFile(path: path, tree: tree, converter: SourceLocationConverter(fileName: path, tree: tree)))
        }
        return Codebase(files: files.sorted { $0.path < $1.path })
    }

    public func excluding(_ paths: [String]) -> Codebase {
        Codebase(files: files.filter { !paths.contains($0.path) })
    }

    /// Корень репозитория: ближайшая папка вверх от этого файла, где лежит `project.yml`.
    public static var repoRoot: URL {
        var dir = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        while !FileManager.default.fileExists(atPath: dir.appendingPathComponent("project.yml").path) {
            let parent = dir.deletingLastPathComponent()
            precondition(parent != dir, "не нашёл корень репозитория (project.yml)")
            dir = parent
        }
        return dir
    }
}

/// Тип, объявленный в файле: класс, структура, перечисление.
public struct TypeDecl {
    public let name: String
    public let inherited: [String]
    public let members: MemberBlockSyntax
    public let node: Syntax
    public let file: SourceFile

    public var functions: [FunctionDeclSyntax] { members.members.compactMap { $0.decl.as(FunctionDeclSyntax.self) } }
    public var variables: [VariableDeclSyntax] { members.members.compactMap { $0.decl.as(VariableDeclSyntax.self) } }
    /// Методы-тесты XCTest: `func test…()`.
    public var testFunctions: [FunctionDeclSyntax] { functions.filter { $0.name.text.hasPrefix("test") } }
}

extension SourceFile {
    public var types: [TypeDecl] {
        descendants(of: Syntax(tree)).compactMap { node -> TypeDecl? in
            if let c = node.as(ClassDeclSyntax.self) { return make(c.name, c.inheritanceClause, c.memberBlock, node) }
            if let s = node.as(StructDeclSyntax.self) { return make(s.name, s.inheritanceClause, s.memberBlock, node) }
            if let e = node.as(EnumDeclSyntax.self) { return make(e.name, e.inheritanceClause, e.memberBlock, node) }
            return nil
        }
    }

    private func make(_ name: TokenSyntax, _ clause: InheritanceClauseSyntax?, _ members: MemberBlockSyntax, _ node: Syntax) -> TypeDecl {
        TypeDecl(name: name.text,
                 inherited: clause?.inheritedTypes.map { $0.type.trimmedDescription } ?? [],
                 members: members, node: node, file: self)
    }

    public var imports: [ImportDeclSyntax] { nodes(ImportDeclSyntax.self, in: tree) }

    /// `var` на уровне файла (не внутри типа или функции).
    public var topLevelVars: [VariableDeclSyntax] {
        tree.statements.compactMap { $0.item.as(VariableDeclSyntax.self) }.filter { $0.bindingSpecifier.tokenKind == .keyword(.var) }
    }
}

/// Все узлы типа [T] внутри [node].
public func nodes<T: SyntaxProtocol>(_ type: T.Type, in node: some SyntaxProtocol) -> [T] {
    descendants(of: Syntax(node)).compactMap { $0.as(T.self) }
}

func descendants(of node: Syntax) -> [Syntax] {
    node.children(viewMode: .sourceAccurate).flatMap { [$0] + descendants(of: $0) }
}

extension FunctionCallExprSyntax {
    /// Имя вызова без аргументов: `sleep`, `Thread.sleep`, `XCTSkip`.
    var callee: String { calledExpression.trimmedDescription }
}

extension VariableDeclSyntax {
    var isStatic: Bool { modifiers.contains { $0.name.tokenKind == .keyword(.static) || $0.name.tokenKind == .keyword(.class) } }
    var isVar: Bool { bindingSpecifier.tokenKind == .keyword(.var) }
    /// Вычисляемое свойство (`{ … }` вместо хранимого значения).
    var isComputed: Bool { bindings.allSatisfy { $0.accessorBlock != nil } }
    var names: [String] { bindings.map { $0.pattern.trimmedDescription } }
}
