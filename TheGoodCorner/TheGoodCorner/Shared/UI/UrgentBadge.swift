import SwiftUI

struct UrgentBadge: View {
    var body: some View {
        Text("Urgent")
            .font(.caption.bold())
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(.red, in: Capsule())
    }
}
