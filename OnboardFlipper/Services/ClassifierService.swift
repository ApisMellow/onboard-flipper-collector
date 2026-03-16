import CoreML
import os
import Vision
import UIKit

final class ClassifierService: Sendable {
    static let modelVersion = "1"
    static let modelTrainedDate = "2026-03-15"

    struct Prediction: Sendable {
        let label: String
        let confidence: Double
    }

    private let model: VNCoreMLModel
    let isReady: Bool

    init(modelURL: URL? = nil) throws {
        let url: URL
        if let modelURL {
            url = modelURL
        } else {
            guard let bundledURL = Bundle.main.url(
                forResource: "PinballClassifier",
                withExtension: "mlmodelc"
            ) else {
                throw ClassifierError.modelNotFound
            }
            url = bundledURL
        }

        let compiledURL: URL
        if url.pathExtension == "mlmodel" {
            compiledURL = try MLModel.compileModel(at: url)
        } else {
            compiledURL = url
        }

        let mlModel = try MLModel(contentsOf: compiledURL)
        self.model = try VNCoreMLModel(for: mlModel)
        self.isReady = true
        AppLogger.classifier.info("Model loaded from \(url.lastPathComponent)")
    }

    func classify(image: UIImage, topN: Int = 3) async throws -> [Prediction] {
        guard let cgImage = image.cgImage else {
            throw ClassifierError.invalidImage
        }

        return try await withCheckedThrowingContinuation { continuation in
            let request = VNCoreMLRequest(model: model) { request, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }

                guard let results = request.results as? [VNClassificationObservation] else {
                    continuation.resume(returning: [])
                    return
                }

                let predictions = results.prefix(topN).map { observation in
                    Prediction(
                        label: observation.identifier,
                        confidence: Double(observation.confidence)
                    )
                }
                continuation.resume(returning: predictions)
            }

            request.imageCropAndScaleOption = .centerCrop

            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }

    enum ClassifierError: Error, LocalizedError {
        case modelNotFound
        case invalidImage

        var errorDescription: String? {
            switch self {
            case .modelNotFound: "Core ML model not found in app bundle"
            case .invalidImage: "Could not convert image for classification"
            }
        }
    }
}
