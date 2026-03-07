import os
import SwiftUI
import SwiftData

struct CaptureTab: View {
    @Environment(\.modelContext) private var modelContext
    @State private var capturedImage: UIImage?
    @State private var predictions: [ClassifierService.Prediction] = []
    @State private var isClassifying = false
    @State private var classifierError: String?

    private let classifier: ClassifierService? = {
        try? ClassifierService()
    }()

    var body: some View {
        ZStack {
            if let image = capturedImage {
                ResultView(
                    image: image,
                    predictions: predictions,
                    classifier: classifier,
                    onConfirm: { label in
                        saveCapture(image: image, label: label)
                        resetCapture()
                    },
                    onDismiss: {
                        resetCapture()
                    }
                )
            } else {
                CameraView { image in
                    capturedImage = image
                    Task {
                        await classifyImage(image)
                    }
                }
            }

            if isClassifying {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                ProgressView("Classifying...")
                    .tint(.white)
                    .foregroundStyle(.white)
                    .padding()
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
            }
        }
        .alert("Classification Error", isPresented: .constant(classifierError != nil)) {
            Button("OK") { classifierError = nil }
        } message: {
            Text(classifierError ?? "")
        }
    }

    private func classifyImage(_ image: UIImage) async {
        guard let classifier else {
            classifierError = "Model not loaded"
            return
        }

        isClassifying = true
        defer { isClassifying = false }

        do {
            predictions = try await classifier.classify(image: image)
        } catch {
            classifierError = error.localizedDescription
        }
    }

    private func saveCapture(image: UIImage, label: String) {
        let filename = "\(UUID().uuidString).jpeg"

        if let data = image.jpegData(compressionQuality: 0.85) {
            let docsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let fileURL = docsURL.appendingPathComponent(filename)
            do {
                try data.write(to: fileURL)
                AppLogger.capture.info("Saved photo: \(filename)")
            } catch {
                AppLogger.capture.error("Failed to save photo \(filename): \(error.localizedDescription)")
            }
        } else {
            AppLogger.capture.error("Failed to generate JPEG data for \(filename)")
        }

        let capture = Capture(
            photoFilename: filename,
            label: label,
            modelLabel: predictions.first?.label ?? "Unknown",
            confidence: predictions.first?.confidence ?? 0,
            modelVersion: ClassifierService.modelVersion
        )

        modelContext.insert(capture)
    }

    private func resetCapture() {
        capturedImage = nil
        predictions = []
    }
}
