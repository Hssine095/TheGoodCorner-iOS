import SwiftUI

struct ErrorBanner: View {
    let message: LocalizedStringKey
    let retry: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text(message)
                .font(.subheadline)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button("Retry", action: retry)
                .font(.subheadline.bold())
        }
        .padding()
        .background(Color(.secondarySystemBackground), ignoresSafeAreaEdges: [])
    }
}
