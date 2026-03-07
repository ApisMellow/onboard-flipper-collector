import Testing
import Foundation
@testable import OnboardFlipper

@Test func statsFromEmptyCapturesReturnsEmpty() {
    let stats = ModelStatsService.computeStats(from: [])
    #expect(stats.isEmpty)
}

@Test func statsSingleVersionComputesCorrectly() {
    let captures = [
        Capture(photoFilename: "a.jpeg", label: "Jaws", modelLabel: "Jaws", confidence: 0.9, modelVersion: "1"),
        Capture(photoFilename: "b.jpeg", label: "Jaws", modelLabel: "Godzilla", confidence: 0.6, modelVersion: "1"),
        Capture(photoFilename: "c.jpeg", label: "Jaws", modelLabel: "Jaws", confidence: 0.8, modelVersion: "1"),
    ]

    let stats = ModelStatsService.computeStats(from: captures)
    #expect(stats.count == 1)
    #expect(stats[0].version == "1")
    #expect(stats[0].totalCaptures == 3)
    #expect(stats[0].correctionCount == 1)
    #expect(abs(stats[0].correctionRate - 1.0 / 3.0) < 0.001)
    #expect(abs(stats[0].averageConfidence - 0.7667) < 0.001)
}

@Test func statsMultipleVersionsSortedByVersion() {
    let captures = [
        Capture(photoFilename: "a.jpeg", label: "Jaws", modelLabel: "Jaws", confidence: 0.5, modelVersion: "1"),
        Capture(photoFilename: "b.jpeg", label: "Jaws", modelLabel: "Godzilla", confidence: 0.4, modelVersion: "1"),
        Capture(photoFilename: "c.jpeg", label: "Jaws", modelLabel: "Jaws", confidence: 0.9, modelVersion: "2"),
        Capture(photoFilename: "d.jpeg", label: "Jaws", modelLabel: "Jaws", confidence: 0.95, modelVersion: "2"),
    ]

    let stats = ModelStatsService.computeStats(from: captures)
    #expect(stats.count == 2)
    #expect(stats[0].version == "1")
    #expect(stats[1].version == "2")
    #expect(stats[0].correctionRate == 0.5)
    #expect(stats[1].correctionRate == 0.0)
    #expect(stats[1].averageConfidence > stats[0].averageConfidence)
}

@Test func statsNoCorrectionsMeansZeroRate() {
    let captures = [
        Capture(photoFilename: "a.jpeg", label: "Jaws", modelLabel: "Jaws", confidence: 0.95, modelVersion: "3"),
    ]

    let stats = ModelStatsService.computeStats(from: captures)
    #expect(stats[0].correctionRate == 0.0)
    #expect(stats[0].correctionCount == 0)
}

@Test func captureDefaultModelVersion() {
    let capture = Capture(
        photoFilename: "test.jpeg",
        label: "Jaws",
        modelLabel: "Jaws",
        confidence: 0.9
    )
    #expect(capture.modelVersion == "1")
}
