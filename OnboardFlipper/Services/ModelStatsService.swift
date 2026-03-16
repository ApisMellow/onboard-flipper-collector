import Foundation

enum ModelStatsService {

    struct ModelVersionStats {
        let version: String
        let totalCaptures: Int
        let correctionCount: Int
        let correctionRate: Double
        let averageConfidence: Double
    }

    static func computeStats(from captures: [Capture]) -> [ModelVersionStats] {
        guard !captures.isEmpty else { return [] }

        let grouped = Dictionary(grouping: captures, by: \.modelVersion)

        return grouped.map { version, versionCaptures in
            let corrections = versionCaptures.filter(\.wasCorrection).count
            let avgConfidence = versionCaptures.map(\.confidence).reduce(0, +) / Double(versionCaptures.count)

            return ModelVersionStats(
                version: version,
                totalCaptures: versionCaptures.count,
                correctionCount: corrections,
                correctionRate: Double(corrections) / Double(versionCaptures.count),
                averageConfidence: avgConfidence
            )
        }
        .sorted { $0.version < $1.version }
    }
}
