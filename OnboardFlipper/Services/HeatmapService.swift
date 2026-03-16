import UIKit
import CoreGraphics

enum HeatmapService {

    static let gridSize = 6

    static func computeSensitivity(
        image: UIImage,
        topLabel: String,
        baselineConfidence: Double,
        classifier: ClassifierService,
        gridSize: Int = HeatmapService.gridSize
    ) async throws -> SensitivityGrid {
        guard let cgImage = image.cgImage else {
            return SensitivityGrid(scores: Array(repeating: 0, count: gridSize * gridSize), columns: gridSize, rows: gridSize)
        }

        let width = cgImage.width
        let height = cgImage.height
        let cellWidth = width / gridSize
        let cellHeight = height / gridSize

        var scores = [Double]()

        for row in 0..<gridSize {
            for col in 0..<gridSize {
                let maskRect = CGRect(
                    x: col * cellWidth,
                    y: row * cellHeight,
                    width: cellWidth,
                    height: cellHeight
                )
                let maskedImage = maskRegion(of: cgImage, rect: maskRect, size: CGSize(width: width, height: height))
                let predictions = try await classifier.classify(image: maskedImage, topN: 5)
                let maskedConfidence = predictions.first(where: { $0.label == topLabel })?.confidence ?? 0
                let drop = max(0, baselineConfidence - maskedConfidence)
                scores.append(drop)
            }
        }

        return SensitivityGrid(scores: scores, columns: gridSize, rows: gridSize)
    }

    private static func maskRegion(of cgImage: CGImage, rect: CGRect, size: CGSize) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            UIImage(cgImage: cgImage).draw(at: .zero)
            UIColor.black.setFill()
            ctx.fill(rect)
        }
    }

    struct SensitivityGrid {
        let scores: [Double]
        let columns: Int
        let rows: Int

        var normalized: SensitivityGrid {
            let minScore = scores.min() ?? 0
            let maxScore = scores.max() ?? 0
            let range = maxScore - minScore
            guard range > 0 else {
                return SensitivityGrid(scores: scores.map { _ in 0.0 }, columns: columns, rows: rows)
            }
            let norm = scores.map { ($0 - minScore) / range }
            return SensitivityGrid(scores: norm, columns: columns, rows: rows)
        }
    }

    static func color(forSensitivity value: Double) -> UIColor {
        let clamped = min(max(value, 0), 1)
        let r = clamped
        let b = 1.0 - clamped
        let g = clamped < 0.5 ? clamped * 2 : (1.0 - clamped) * 2
        return UIColor(red: r, green: g, blue: b, alpha: 0.5)
    }

    static func renderOverlay(on image: UIImage, grid: SensitivityGrid) -> UIImage? {
        let normalized = grid.normalized
        let size = image.size
        let cellWidth = size.width / CGFloat(normalized.columns)
        let cellHeight = size.height / CGFloat(normalized.rows)

        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            image.draw(at: .zero)

            for row in 0..<normalized.rows {
                for col in 0..<normalized.columns {
                    let index = row * normalized.columns + col
                    let sensitivity = normalized.scores[index]
                    let rect = CGRect(
                        x: CGFloat(col) * cellWidth,
                        y: CGFloat(row) * cellHeight,
                        width: cellWidth,
                        height: cellHeight
                    )
                    color(forSensitivity: sensitivity).setFill()
                    ctx.fill(rect)
                }
            }
        }
    }
}
