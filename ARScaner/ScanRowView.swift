import SwiftUI
import UIKit
import QuickLookThumbnailing

struct ScanRowView: View {
    let scan: ScanModel
    @State private var thumbnail: UIImage?
    @Environment(\.displayScale) private var displayScale
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 10).fill(Color.secondary.opacity(0.12)).frame(width: 68, height: 68)
                if let img = thumbnail {
                    Image(uiImage: img).resizable().scaledToFill().frame(width: 68, height: 68).clipShape(RoundedRectangle(cornerRadius: 10))
                } else {
                    Image(systemName: "cube.fill").font(.title2).foregroundStyle(.blue)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(scan.name).font(.headline)
                Text(scan.formattedDate).font(.caption).foregroundStyle(.secondary)
                HStack(spacing: 8) {
                    Text(scan.formattedSize).font(.caption2).foregroundStyle(.secondary)
                    Text("·").foregroundStyle(.secondary)
                    Text("\(scan.passCount) pass\(scan.passCount == 1 ? "" : "es")").font(.caption2).foregroundStyle(.secondary)
                }
            }
            Spacer()
        }.padding(.vertical, 4).onAppear { generateThumbnail() }
    }
    private func generateThumbnail() {
        let size = CGSize(width: 136, height: 136)
        let request = QLThumbnailGenerator.Request(fileAt: scan.modelURL, size: size, scale: displayScale, representationTypes: .thumbnail)
        QLThumbnailGenerator.shared.generateBestRepresentation(for: request) { rep, _ in Task { @MainActor in self.thumbnail = rep?.uiImage } }
    }
}