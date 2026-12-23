import SwiftUI

struct ListingsView: View {
    @StateObject private var viewModel: ListingsViewModel

    init(repository: ListingsRepository) {
        _viewModel = StateObject(wrappedValue: ListingsViewModel(repository: repository))
    }

    var body: some View {
        NavigationStack {
            content
                .navigationDestination(for: Listing.self) { listing in
                    ListingDetailView(listing: listing, categoryName: viewModel.categoryName(for: listing.categoryID))
                }
                .navigationTitle("Listings")
                .toolbar {
                    if viewModel.state == .loaded {
                        categoryPicker
                    }
                }
        }
        .task {
            if viewModel.state == .loading {
                await viewModel.load()
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ProgressView("Loading listings")
        case .loaded:
            list
        case .empty:
            StateMessageView(title: "No listings yet", systemImage: "tray", retry: reload)
        case .error:
            StateMessageView(title: "Couldn't load listings", systemImage: "wifi.exclamationmark", retry: reload)
        }
    }

    private var list: some View {
        List(viewModel.filteredListings) { listing in
            NavigationLink(value: listing) {
                ListingRow(listing: listing, categoryName: viewModel.categoryName(for: listing.categoryID))
            }
        }
        .listStyle(.plain)
        .refreshable { await viewModel.load() }
        .safeAreaInset(edge: .top) {
            if viewModel.refreshFailed {
                ErrorBanner(message: "Couldn't refresh listings", retry: reload)
            }
        }
        .overlay {
            if viewModel.filteredListings.isEmpty {
                StateMessageView(title: "No listings in this category", systemImage: "line.3.horizontal.decrease.circle")
            }
        }
    }

    private var categoryPicker: some View {
        let name = viewModel.selectedCategoryID.flatMap(viewModel.categoryName) ?? String(localized: "All")
        return Menu {
            Picker("Category", selection: $viewModel.selectedCategoryID) {
                Text("All").tag(Int?.none)
                ForEach(viewModel.categories) { category in
                    Text(category.name).tag(Int?.some(category.id))
                }
            }
        } label: {
            Text(name)
        }
        .accessibilityLabel("Category filter")
        .accessibilityValue(name)
    }

    private func reload() {
        Task { await viewModel.load() }
    }
}

#Preview {
    ListingsView(repository: LiveListingsRepository())
}
