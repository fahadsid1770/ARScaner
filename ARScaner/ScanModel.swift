import Foundation

struct Annotation: Codable {
    let id: String
    let position: SIMD3<Float>
    var text: String
}

struct ScanModel: Identifiable, Codable {
    let id: String
    var name: String
    let dateCreated: Date
    var fileSize: Int64
    var passCount: Int
    var annotations: [Annotation] = []

    var modelURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("Scans/\(id)/model.usdz")
    }

    var folderURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("Scans/\(id)")
    }

    var formattedDate: String {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f.string(from: dateCreated)
    }

    var formattedSize: String {
        ByteCountFormatter.string(fromByteCount: fileSize, countStyle: .file)
    }
}