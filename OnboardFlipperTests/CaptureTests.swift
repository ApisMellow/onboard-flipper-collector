import Testing
import Foundation
@testable import OnboardFlipper

@Test func captureInitializesWithRequiredFields() {
    let capture = Capture(
        photoFilename: "test-photo.jpeg",
        label: "John Wick",
        modelLabel: "John Wick",
        confidence: 0.87
    )

    #expect(capture.photoFilename == "test-photo.jpeg")
    #expect(capture.label == "John Wick")
    #expect(capture.modelLabel == "John Wick")
    #expect(capture.confidence == 0.87)
    #expect(capture.wasCorrection == false)
    #expect(capture.latitude == nil)
    #expect(capture.longitude == nil)
}

@Test func captureDetectsCorrection() {
    let capture = Capture(
        photoFilename: "test.jpeg",
        label: "Deadpool",
        modelLabel: "Spider-Man",
        confidence: 0.45
    )

    #expect(capture.wasCorrection == true)
}

@Test func captureCSVRow() {
    let capture = Capture(
        photoFilename: "ABC123.jpeg",
        label: "Medieval Madness",
        modelLabel: "Medieval Madness",
        confidence: 0.92
    )

    let csv = capture.csvRow
    #expect(csv == "ABC123.jpeg,Medieval Madness")
}
