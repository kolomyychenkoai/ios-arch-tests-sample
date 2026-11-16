/// Тестовые данные. UI-тесты не видят моделей приложения, поэтому здесь своя копия формата ответа.
struct FixtureItem: Encodable {
    let id: Int
    let title: String
    let price: Double
    let category: String
}

struct FixtureDetails: Encodable {
    let id: Int
    let title: String
    let price: Double
    let category: String
    let description: String
    let inStock: Bool
}

enum Fixtures {
    private static let categories = ["Phones", "Laptops", "Audio", "Cameras"]

    static func item(_ id: Int, title: String? = nil, price: Double? = nil) -> FixtureItem {
        FixtureItem(id: id, title: title ?? "Item \(id)", price: price ?? Double(id) * 10.5,
                    category: categories[id % categories.count])
    }

    static func items(_ count: Int, from: Int = 1) -> [FixtureItem] {
        (from..<from + count).map { item($0) }
    }

    static func details(_ id: Int, inStock: Bool = true) -> FixtureDetails {
        let base = item(id)
        return FixtureDetails(id: base.id, title: base.title, price: base.price, category: base.category,
                              description: "Description of \(base.title)", inStock: inStock)
    }
}
