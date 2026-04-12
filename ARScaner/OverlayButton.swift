import SwiftUI

struct OverlayButton: View {
    let icon: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: icon).font(.system(size: 32)).foregroundStyle(.white)
                .shadow(color: .black.opacity(0.4), radius: 4)
        }
    }
}