import Testing
import Foundation
import UIKit
@testable import OnboardFlipper

@Test func sensitivityGridHasCorrectDimensions() {
    let grid = HeatmapService.SensitivityGrid(
        scores: [0.1, 0.5, 0.9, 0.2, 0.8, 0.3, 0.4, 0.7, 0.6],
        columns: 3,
        rows: 3
    )

    #expect(grid.columns == 3)
    #expect(grid.rows == 3)
    #expect(grid.scores.count == 9)
}

@Test func sensitivityGridNormalizesScores() {
    let grid = HeatmapService.SensitivityGrid(
        scores: [0.2, 0.4, 0.6, 0.8],
        columns: 2,
        rows: 2
    )

    let normalized = grid.normalized
    #expect(normalized.scores[0] == 0.0)
    #expect(normalized.scores[3] == 1.0)
}

@Test func sensitivityGridNormalizesUniformScores() {
    let grid = HeatmapService.SensitivityGrid(
        scores: [0.5, 0.5, 0.5, 0.5],
        columns: 2,
        rows: 2
    )

    let normalized = grid.normalized
    for score in normalized.scores {
        #expect(score == 0.0)
    }
}

@Test func heatmapColorMapsHighSensitivityToWarm() {
    let color = HeatmapService.color(forSensitivity: 1.0)
    var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
    color.getRed(&r, green: &g, blue: &b, alpha: &a)

    #expect(r > 0.8)
    #expect(g < 0.3)
}

@Test func heatmapColorMapsLowSensitivityToCool() {
    let color = HeatmapService.color(forSensitivity: 0.0)
    var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
    color.getRed(&r, green: &g, blue: &b, alpha: &a)

    #expect(b > 0.8)
    #expect(r < 0.3)
}

@Test func heatmapOverlayProducesImage() {
    let size = CGSize(width: 100, height: 100)
    let renderer = UIGraphicsImageRenderer(size: size)
    let baseImage = renderer.image { ctx in
        UIColor.gray.setFill()
        ctx.fill(CGRect(origin: .zero, size: size))
    }

    let grid = HeatmapService.SensitivityGrid(
        scores: [0.1, 0.9, 0.5, 0.3],
        columns: 2,
        rows: 2
    )

    let overlay = HeatmapService.renderOverlay(on: baseImage, grid: grid)
    #expect(overlay != nil)
    #expect(overlay!.size.width == 100)
    #expect(overlay!.size.height == 100)
}
