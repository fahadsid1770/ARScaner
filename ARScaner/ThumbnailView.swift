import SwiftUI
import UIKit
import QuickLookThumbnailing

struct ThumbnailView: View {
    let url: URL
    @State private var image: UIImage?
    @Environment(\.displayScale) private var displayScale
    var body: some View {
        ZStack {
            Color.secondary.opacity(0.1)
            if let img = image {
                Image(uiImage: img).resizable().scaledToFit().transition(.opacity)
            } else {
                Image(systemName: "cube.fill").font(.system(size: 72)).foregroundStyle(.blue.opacity(0.4))
            }
        }.onAppear { load() }
    }
    private func load() {
        let req = QLThumbnailGenerator.Request(fileAt: url, size: CGSize(width: 600, height: 600), scale: displayScale, representationTypes: .thumbnail)
        QLThumbnailGenerator.shared.generateBestRepresentation(for: req) { rep, _ in Task { @MainActor in withAnimation { self.image = rep?.uiImage } } }
    }
}