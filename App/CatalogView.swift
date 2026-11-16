import SwiftUI

struct CatalogView: View {
    @State var model: CatalogModel
    let api: CatalogAPI

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                TextField("Search", text: $model.query)
                    .textFieldStyle(.roundedBorder)
                    .accessibilityIdentifier(AccessibilityID.searchField)
                    .onSubmit { Task { await model.load() } }
                Button("Find") { Task { await model.load() } }
                    .accessibilityIdentifier(AccessibilityID.searchButton)
                if !model.query.isEmpty {
                    Button("Clear") { Task { await model.clear() } }
                        .accessibilityIdentifier(AccessibilityID.clearButton)
                }
            }
            .padding(8)
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .navigationTitle("Catalog")
        .task { await model.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch model.state {
        case .loading:
            ProgressView().accessibilityIdentifier(AccessibilityID.loading)
        case .empty:
            Text("Nothing found").accessibilityIdentifier(AccessibilityID.empty)
        case .error(let message):
            ErrorView(message: message) { Task { await model.load() } }
        case .content(let items):
            List(items) { item in
                NavigationLink {
                    DetailsView(model: DetailsModel(api: api, id: item.id))
                } label: {
                    VStack(alignment: .leading) {
                        Text(item.title).font(.headline)
                        HStack {
                            Text(item.category).font(.caption)
                            Text(formatPrice(item.price)).font(.caption)
                                .accessibilityIdentifier(AccessibilityID.itemPrice(item.id))
                        }
                    }
                }
                .accessibilityIdentifier(AccessibilityID.item(item.id))
            }
            .accessibilityIdentifier(AccessibilityID.list)
        }
    }
}

struct ErrorView: View {
    let message: String
    let retry: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Text(message).accessibilityIdentifier(AccessibilityID.errorMessage)
            Button("Retry", action: retry).accessibilityIdentifier(AccessibilityID.retry)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(AccessibilityID.error)
    }
}
