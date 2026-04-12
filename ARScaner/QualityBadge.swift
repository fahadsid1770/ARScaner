import SwiftUI

struct QualityBadge: View {
    let quality: String
    let time: String
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "slider.horizontal.3")
            Text("\(quality)  .  \(time)").font(.caption)
        }.foregroundStyle(.white).padding(.horizontal, 14).padding(.vertical, 7)
            .background(Capsule().fill(.black.opacity(0.55)))
    }
}