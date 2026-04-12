import SwiftUI
import Foundation
import Combine

class ScanLibrary: ObservableObject {
    @Published var scans: [ScanModel] = []
    @Published var sortOption: SortOption = .dateDescending

    private let metadataKey = "scan_metadata_v2"

    var sortedScans: [ScanModel] {
        switch sortOption {
        case .dateDescending: return scans.sorted { $0.dateCreated > $1.dateCreated }
        case .dateAscending: return scans.sorted { $0.dateCreated < $1.dateCreated }
        case .nameAscending: return scans.sorted { $0.name.lowercased() < $1.name.lowercased() }
        case .sizeDescending: return scans.sorted { $0.fileSize > $1.fileSize }
        }
    }

    var totalStorageUsed: String {
        ByteCountFormatter.string(fromByteCount: scans.reduce(0) { $0 + $1.fileSize }, countStyle: .file)
    }

    func load() {
        if let data = UserDefaults.standard.data(forKey: metadataKey),
           let decoded = try? JSONDecoder().decode([ScanModel].self, from: data) {
            scans = decoded.filter { FileManager.default.fileExists(atPath: $0.modelURL.path) }
        }
        syncWithFilesystem()
    }

    func save() {
        if let encoded = try? JSONEncoder().encode(scans) {
            UserDefaults.standard.set(encoded, forKey: metadataKey)
        }
    }

    func addScan(_ scan: ScanModel) {
        scans.append(scan)
        save()
    }

    func renameScan(id: String, to newName: String) {
        if let i = scans.firstIndex(where: { $0.id == id }) {
            scans[i].name = newName
            save()
        }
    }

    func deleteScan(id: String) {
        if let scan = scans.first(where: { $0.id == id }) {
            try? FileManager.default.removeItem(at: scan.folderURL)
        }
        scans.removeAll { $0.id == id }
        save()
    }

    func deleteAllScans() {
        for scan in scans { try? FileManager.default.removeItem(at: scan.folderURL) }
        scans.removeAll()
        save()
    }

    private func syncWithFilesystem() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let scansDir = docs.appendingPathComponent("Scans")
        guard let folders = try? FileManager.default.contentsOfDirectory(at: scansDir, includingPropertiesForKeys: nil) else { return }
        let knownIDs = Set(scans.map { $0.id })
        for folder in folders {
            let scanID = folder.lastPathComponent
            let modelURL = folder.appendingPathComponent("model.usdz")
            guard !knownIDs.contains(scanID), FileManager.default.fileExists(atPath: modelURL.path) else { continue }
            let attrs = try? FileManager.default.attributesOfItem(atPath: modelURL.path)
            let size = attrs?[.size] as? Int64 ?? 0
            let date = attrs?[.creationDate] as? Date ?? Date()
            scans.append(ScanModel(id: scanID, name: "Recovered Scan", dateCreated: date, fileSize: size, passCount: 1))
        }
        save()
    }
}