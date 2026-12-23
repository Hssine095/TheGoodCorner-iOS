import SwiftUI

struct ListingRow: View {
    let listing: Listing
    let categoryName: String?

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ListingImage(url: listing.thumbImageURL)
                .frame(width: 88, height: 88)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                Text(categoryName ?? String(localized: "Other"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(listing.title)
                    .font(.headline)
                    .lineLimit(2)
                Text(PriceFormatter.string(from: listing.price))
                    .font(.subheadline)
                if listing.isUrgent {
                    UrgentBadge()
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}
