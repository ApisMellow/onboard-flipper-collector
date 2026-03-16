import Foundation
import SwiftData

@Model
final class Capture {
    var photoFilename: String
    var label: String
    var modelLabel: String
    var confidence: Double
    var timestamp: Date
    var latitude: Double?
    var longitude: Double?
    var modelVersion: String = "1"

    var wasCorrection: Bool {
        label != modelLabel
    }

    var csvRow: String {
        "\(photoFilename),\(label)"
    }

    init(
        photoFilename: String,
        label: String,
        modelLabel: String,
        confidence: Double,
        timestamp: Date = .now,
        latitude: Double? = nil,
        longitude: Double? = nil,
        modelVersion: String = "1"
    ) {
        self.photoFilename = photoFilename
        self.label = label
        self.modelLabel = modelLabel
        self.confidence = confidence
        self.timestamp = timestamp
        self.latitude = latitude
        self.longitude = longitude
        self.modelVersion = modelVersion
    }
}
