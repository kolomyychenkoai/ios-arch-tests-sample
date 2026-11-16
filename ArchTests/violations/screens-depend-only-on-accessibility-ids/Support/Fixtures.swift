enum Fixtures {
    static func items(_ count: Int) -> [FixtureItem] { (1...count).map { FixtureItem(id: $0) } }
}

struct FixtureItem { let id: Int }
