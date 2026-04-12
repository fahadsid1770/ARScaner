import RealityKit

enum CaptureQuality: String, CaseIterable, Codable {
    case fast = "Fast"
    case balanced = "Balanced"
    case detailed = "Detailed"

    var sessionConfiguration: PhotogrammetrySession.Configuration {
        var config = PhotogrammetrySession.Configuration()
        switch self {
        case .fast:
            config.featureSensitivity = .normal
            config.sampleOrdering = .unordered
        case .balanced:
            config.featureSensitivity = .normal
            config.sampleOrdering = .sequential
        case .detailed:
            config.featureSensitivity = .high
            config.sampleOrdering = .sequential
        }
        return config
    }

    var subtitle: String {
        switch self {
        case .fast: return "Quickest reconstruction"
        case .balanced: return "Solid everyday quality"
        case .detailed: return "Best surface detail"
        }
    }

    var estimatedTime: String {
        switch self {
        case .fast: return "~2-3 min"
        case .balanced: return "~5-8 min"
        case .detailed: return "~10-15 min"
        }
    }
}