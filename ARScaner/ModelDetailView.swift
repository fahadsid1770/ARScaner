import SwiftUI

struct ModelDetailView: View {
    let scan: ScanModel
    @EnvironmentObject var library: ScanLibrary
    @EnvironmentObject var settings: AppSettings
    @State private var showAR = false
    @State private var showShare = false
    @State private var showDeleteConfirm = false
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                thumbnailCard
                infoCard
                VStack(spacing: 12) {
                    actionButton(label: "View in 3D / AR", icon: "arkit", color: .blue) { showAR = true }
                    actionButton(label: "Share Model", icon: "square.and.arrow.up", color: .green) { showShare = true }
                    actionButton(label: "Delete Scan", icon: "trash", color: .red) { showDeleteConfirm = true }
                }.padding(.horizontal)
            }.padding(.vertical)
        }
        .navigationTitle(scan.name)
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showAR) { ARQuickLookView(url: scan.modelURL).ignoresSafeArea() }
        .sheet(isPresented: $showShare) { ShareSheet(items: [scan.modelURL]) }
        .confirmationDialog("Delete this scan?", isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("Delete", role: .destructive) { library.deleteScan(id: scan.id); dismiss() }
        } message: { Text("The 3D model will be permanently removed.") }
    }
    private var thumbnailCard: some View {
        ThumbnailView(url: scan.modelURL).frame(height: 260).clipShape(RoundedRectangle(cornerRadius: 20)).padding(.horizontal)
            .overlay(alignment: .bottomTrailing) {
                Button { showAR = true } label: {
                    Label("View in AR", systemImage: "arkit").font(.caption.bold()).padding(.horizontal, 14).padding(.vertical, 8)
                        .background(Capsule().fill(.blue)).foregroundStyle(.white)
                }.padding(.bottom, 12).padding(.trailing, 28)
            }
    }
    private var infoCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            infoRow(icon: "calendar", label: "Created", value: scan.formattedDate)
            Divider()
            infoRow(icon: "internaldrive", label: "File Size", value: scan.formattedSize)
            Divider()
            infoRow(icon: "repeat", label: "Scan Passes", value: "\(scan.passCount)")
            Divider()
            infoRow(icon: "doc", label: "Format", value: "USDZ")
        }.padding(18).background(RoundedRectangle(cornerRadius: 18).fill(Color(.secondarySystemBackground))).padding(.horizontal)
    }
    private func infoRow(icon: String, label: String, value: String) -> some View {
        HStack {
            Image(systemName: icon).foregroundStyle(.blue).frame(width: 26)
            Text(label).foregroundStyle(.secondary)
            Spacer()
            Text(value).foregroundStyle(.primary).multilineTextAlignment(.trailing)
        }.font(.subheadline)
    }
    private func actionButton(label: String, icon: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(label, systemImage: icon).frame(maxWidth: .infinity).padding().background(color.opacity(0.12))
                .foregroundStyle(color).clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }
}