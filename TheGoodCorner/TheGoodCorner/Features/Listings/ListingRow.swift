import SwiftUI

struct ListingRow: View {
    let listing: Listing
    let categoryName: String?

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 12))
            : AnyLayout(HStackLayout(alignment: .top, spacing: 12))

        layout {
            ListingImage(url: listing.thumbImageURL)
                .frame(width: 88, height: 88)
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                Text(category)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(listing.title)
                    .font(.headline)
                    .lineLimit(typeSize.isAccessibilitySize ? nil : 2)
                Text(PriceFormatter.string(from: listing.price))
                    .font(.subheadline)
                if listing.isUrgent {
                    UrgentBadge()
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spokenLabel)
    }

    private var category: String {
        categoryName ?? String(localized: "Other")
    }

    private var spokenLabel: String {
        var parts = [listing.title, PriceFormatter.string(from: listing.price), category]
        if listing.isUrgent {
            parts.append(String(localized: "Urgent"))
        }
        return parts.joined(separator: ", ")
    }
}
