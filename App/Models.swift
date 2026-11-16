import Foundation

struct Item: Codable, Identifiable, Equatable {
    let id: Int
    let title: String
    let price: Double
    let category: String
}

struct ItemDetails: Codable, Equatable {
    let id: Int
    let title: String
    let price: Double
    let category: String
    let description: String
    let inStock: Bool
}

func formatPrice(_ price: Double) -> String { String(format: "$%.2f", locale: Locale(identifier: "en_US"), price) }
