import SwiftUI

struct ListingDetailView: View {
    let listing: Listing
    let categoryName: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ListingImage(url: listing.thumbImageURL, contentMode: .fit)
                    .aspectRatio(1, contentMode: .fit)

                VStack(alignment: .leading, spacing: 8) {
                    Text(categoryName ?? String(localized: "Other"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(listing.title)
                        .font(.title2.bold())
                        .accessibilityAddTraits(.isHeader)
                    Text(PriceFormatter.string(from: listing.price))
                        .font(.title3)
                    if listing.isUrgent {
                        UrgentBadge()
                    }
                }

                Text(listing.description)

                if let siret = listing.siret {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Professional seller")
                            .font(.headline)
                        Text("SIRET \(siret)")
                    }
                    .accessibilityElement(children: .combine)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Posted on \(ListingDateFormatter.string(from: listing.creationDate))")
                    Text("Listing number \(String(listing.id))")
                }
                .font(.footnote)
                .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}
