import SwiftUI
import Foundation

struct GalleryView: View {
    @EnvironmentObject var library: ScanLibrary
    @EnvironmentObject var settings: AppSettings
    @State private var searchText = ""
    @State private var scanToDelete: ScanModel?
    @State private var showDeleteAlert = false
    @State private var scanToRename: ScanModel?
    @State private var showRenameSheet = false
    @State private var renameText = ""
    @State private var shareURL: URL?
    @State private var showShareSheet = false
    var filtered: [ScanModel] {
        searchText.isEmpty ? library.sortedScans : library.sortedScans.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }
    var body: some View {
        NavigationStack {
            Group {
                if library.scans.isEmpty { emptyState } else { scanList }
            }
            .navigationTitle("Gallery")
            .searchable(text: $searchText, prompt: "Search scans...")
            .toolbar { sortMenu }
            .alert("Delete Scan?", isPresented: $showDeleteAlert) {
                Button("Delete", role: .destructive) { if let s = scanToDelete { library.deleteScan(id: s.id) } }
                Button("Cancel", role: .cancel) {}
            } message: { Text("The 3D model file will be permanently removed.") }
            .sheet(isPresented: $showRenameSheet) { renameSheet }
            .sheet(isPresented: $showShareSheet) { if let url = shareURL { ShareSheet(items: [url]) } }
        }
    }
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "cube.transparent").font(.system(size: 64)).foregroundStyle(.secondary)
            Text("No Scans Yet").font(.title3.bold())
            Text("Head to the Scanner tab to create your first 3D model.").foregroundStyle(.secondary).multilineTextAlignment(.center).padding(.horizontal, 40)
        }
    }
    private var scanList: some View {
        List {
            ForEach(filtered) { scan in
                NavigationLink { ModelDetailView(scan: scan) } label: { ScanRowView(scan: scan) }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) { scanToDelete = scan; showDeleteAlert = true } label: { Label("Delete", systemImage: "trash") }
                    }
                    .swipeActions(edge: .leading) {
                        Button { scanToRename = scan; renameText = scan.name; showRenameSheet = true } label: { Label("Rename", systemImage: "pencil") }.tint(.orange)
                        Button { shareURL = scan.modelURL; showShareSheet = true } label: { Label("Share", systemImage: "square.and.arrow.up") }.tint(.blue)
                    }
            }
            Section {
                HStack { Image(systemName: "internaldrive").foregroundStyle(.secondary); Text("\(library.scans.count) scans . \(library.totalStorageUsed) used").font(.footnote).foregroundStyle(.secondary) }
            }
        }.listStyle(.insetGrouped).refreshable { library.load() }
    }
    private var sortMenu: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                ForEach(SortOption.allCases, id: \.self) { option in
                    Button { library.sortOption = option } label: { Label(option.rawValue, systemImage: library.sortOption == option ? "checkmark" : "") }
                }
            } label: { Image(systemName: "arrow.up.arrow.down") }
        }
    }
    private var renameSheet: some View {
        NavigationStack {
            Form { Section("New Name") { TextField("Name", text: $renameText) } }
            .navigationTitle("Rename Scan").navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            if let scan = scanToRename, !renameText.trimmingCharacters(in: .whitespaces).isEmpty { library.renameScan(id: scan.id, to: renameText) }
                            showRenameSheet = false
                        }
                    }
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showRenameSheet = false } }
                }
        }
    }
}