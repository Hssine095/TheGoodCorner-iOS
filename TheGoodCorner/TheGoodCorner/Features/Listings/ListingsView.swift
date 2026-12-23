import SwiftUI

struct ListingsView: View {
    var body: some View {
        NavigationStack {
            List {}
                .navigationTitle("Listings")
        }
    }
}

#Preview {
    ListingsView()
}
