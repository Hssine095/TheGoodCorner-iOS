import SwiftUI

struct ListingImage: View {
    let url: URL?

    var body: some View {
        Color(.secondarySystemBackground)
            .overlay {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFill()
                    } else if url != nil && phase.error == nil {
                        ProgressView()
                    } else {
                        Image(systemName: "photo")
                            .font(.title)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .clipped()
            .accessibilityHidden(true)
    }
}
