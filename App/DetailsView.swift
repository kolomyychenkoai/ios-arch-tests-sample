import SwiftUI

struct DetailsView: View {
    @State var model: DetailsModel

    var body: some View {
        Group {
            switch model.state {
            case .loading:
                ProgressView().accessibilityIdentifier(AccessibilityID.loading)
            case .error(let message):
                ErrorView(message: message) { Task { await model.load() } }
            case .content(let item):
                VStack(alignment: .leading, spacing: 8) {
                    Text(item.title).font(.title2).accessibilityIdentifier(AccessibilityID.detailsTitle)
                    Text(formatPrice(item.price)).accessibilityIdentifier(AccessibilityID.detailsPrice)
                    Text(item.category)
                    Text(item.inStock ? "In stock" : "Out of stock").accessibilityIdentifier(AccessibilityID.detailsStock)
                    Text(item.description).accessibilityIdentifier(AccessibilityID.detailsDescription)
                    Spacer()
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .navigationTitle("Details")
        .task { await model.load() }
    }
}
