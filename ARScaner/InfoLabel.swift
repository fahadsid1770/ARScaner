import SwiftUI

struct InfoLabel: View {
    let text: String
    var body: some View {
        Text(text).font(.subheadline).multilineTextAlignment(.center).foregroundStyle(.white)
            .padding(.horizontal, 16).padding(.vertical, 8)
            .background(RoundedRectangle(cornerRadius: 10).fill(.black.opacity(0.55)))
    }
}