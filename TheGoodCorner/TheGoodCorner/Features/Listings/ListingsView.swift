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
        .task(id: viewModel.searchText) {
            await viewModel.runSearch()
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
        .searchable(text: $viewModel.searchText)
        .keepingToolbarWhileSearching()
        .refreshable {
            if viewModel.query.isEmpty {
                await viewModel.load()
            } else {
                await viewModel.runSearch()
            }
        }
        .safeAreaInset(edge: .top) {
            if viewModel.refreshFailed {
                ErrorBanner(message: "Couldn't refresh listings", retry: reload)
            }
        }
        .overlay { listOverlay }
    }

    @ViewBuilder
    private var listOverlay: some View {
        switch viewModel.search {
        case .searching:
            ProgressView("Searching")
        case .failed:
            StateMessageView(title: "Couldn't load listings", systemImage: "wifi.exclamationmark", retry: searchAgain)
        case .results where viewModel.filteredListings.isEmpty:
            StateMessageView(title: "No results for “\(viewModel.query)”", systemImage: "magnifyingglass")
        case .idle where viewModel.filteredListings.isEmpty:
            StateMessageView(title: "No listings in this category", systemImage: "line.3.horizontal.decrease.circle")
        case .idle, .results:
            EmptyView()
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

    private func searchAgain() {
        Task { await viewModel.runSearch() }
    }
}

private extension View {
    // Without this the category filter is hidden while searching.
    @ViewBuilder
    func keepingToolbarWhileSearching() -> some View {
        if #available(iOS 17.1, *) {
            searchPresentationToolbarBehavior(.avoidHidingContent)
        } else {
            self
        }
    }
}

#Preview {
    ListingsView(repository: LiveListingsRepository())
}
