import SwiftUI

struct ListingImage: View {
    let url: URL?
    var contentMode = ContentMode.fill

    var body: some View {
        Color(.secondarySystemBackground)
            .overlay {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image.resizable().aspectRatio(contentMode: contentMode)
                            .accessibilityElement()
                            .accessibilityLabel("Listing photo")
                            .accessibilityAddTraits(.isImage)
                    } else if url != nil && phase.error == nil {
                        ProgressView()
                            .accessibilityHidden(true)
                    } else {
                        Image(systemName: "photo")
                            .font(.title)
                            .foregroundStyle(.secondary)
                            .accessibilityHidden(true)
                    }
                }
            }
            .clipped()
    }
}
