import Testing
import Foundation
@testable import OnboardFlipper

@Test func generateCSVContent() {
    let captures = [
        Capture(photoFilename: "a.jpeg", label: "John Wick", modelLabel: "John Wick", confidence: 0.9),
        Capture(photoFilename: "b.jpeg", label: "Deadpool", modelLabel: "Spider-Man", confidence: 0.4),
    ]

    let csv = ExportService.generateCSV(from: captures)

    #expect(csv == "filename,label\na.jpeg,John Wick\nb.jpeg,Deadpool\n")
}
