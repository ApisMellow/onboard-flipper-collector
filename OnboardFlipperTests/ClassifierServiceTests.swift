import Testing
import Foundation
@testable import OnboardFlipper

@Test func predictionHasRequiredFields() {
    let prediction = ClassifierService.Prediction(
        label: "John Wick",
        confidence: 0.92
    )

    #expect(prediction.label == "John Wick")
    #expect(prediction.confidence == 0.92)
}

@Test func predictionsSortByConfidence() {
    let predictions = [
        ClassifierService.Prediction(label: "A", confidence: 0.1),
        ClassifierService.Prediction(label: "B", confidence: 0.9),
        ClassifierService.Prediction(label: "C", confidence: 0.5),
    ]

    let sorted = predictions.sorted { $0.confidence > $1.confidence }
    #expect(sorted[0].label == "B")
    #expect(sorted[1].label == "C")
    #expect(sorted[2].label == "A")
}
