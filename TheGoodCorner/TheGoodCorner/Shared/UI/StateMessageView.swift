import SwiftUI

struct StateMessageView: View {
    let title: LocalizedStringKey
    let systemImage: String
    var retry: (() -> Void)?

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.largeTitle)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            Text(title)
                .font(.headline)
                .multilineTextAlignment(.center)
            if let retry {
                Button("Retry", action: retry)
                    .accessibilityLabel("Retry loading listings")
                    .buttonStyle(.borderedProminent)
            }
        }
        .padding()
    }
}
