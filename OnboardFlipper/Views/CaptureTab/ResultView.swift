import os
import SwiftUI

struct ResultView: View {
    let image: UIImage
    let predictions: [ClassifierService.Prediction]
    let classifier: ClassifierService?
    var onConfirm: (String) -> Void
    var onDismiss: () -> Void

    @State private var showingTablePicker = false
    @State private var heatmapImage: UIImage?
    @State private var showingHeatmap = false
    @State private var isComputingHeatmap = false

    private var topPrediction: ClassifierService.Prediction? {
        predictions.first
    }

    private var displayImage: UIImage {
        (showingHeatmap ? heatmapImage : nil) ?? image
    }

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .topTrailing) {
                Image(uiImage: displayImage)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: UIScreen.main.bounds.height * 0.5)

                if heatmapImage != nil {
                    Button {
                        showingHeatmap.toggle()
                    } label: {
                        Image(systemName: showingHeatmap ? "eye.slash" : "eye")
                            .font(.title3)
                            .foregroundStyle(.white)
                            .padding(10)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    .padding(12)
                }
            }

            VStack(spacing: 16) {
                if let top = topPrediction {
                    Text(top.label)
                        .font(.title.bold())

                    Text("\(Int(top.confidence * 100))% confidence")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    if predictions.count > 1 {
                        VStack(alignment: .leading, spacing: 4) {
                            ForEach(predictions.dropFirst(), id: \.label) { pred in
                                HStack {
                                    Text(pred.label)
                                        .foregroundStyle(.secondary)
                                    Spacer()
                                    Text("\(Int(pred.confidence * 100))%")
                                        .foregroundStyle(.tertiary)
                                }
                                .font(.caption)
                            }
                        }
                        .padding(.horizontal)
                    }

                    Button {
                        Task { await computeHeatmap() }
                    } label: {
                        if isComputingHeatmap {
                            ProgressView()
                                .controlSize(.small)
                        } else {
                            Label("Show Heatmap", systemImage: "square.grid.3x3.fill")
                        }
                    }
                    .font(.subheadline)
                    .disabled(isComputingHeatmap || heatmapImage != nil)
                } else {
                    Text("Unknown Table")
                        .font(.title.bold())
                    Text("Could not classify this image")
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 20) {
                    Button {
                        if let label = topPrediction?.label {
                            onConfirm(label)
                        }
                    } label: {
                        Label("Correct", systemImage: "checkmark.circle.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                    .disabled(topPrediction == nil)

                    Button {
                        showingTablePicker = true
                    } label: {
                        Label("Wrong", systemImage: "xmark.circle.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                }
                .padding(.horizontal)

                Button("Discard", role: .destructive) {
                    onDismiss()
                }
                .font(.subheadline)
            }
            .padding(.top, 20)

            Spacer()
        }
        .sheet(isPresented: $showingTablePicker) {
            TablePickerView { selectedLabel in
                onConfirm(selectedLabel)
            }
        }
    }

    private func computeHeatmap() async {
        guard let classifier, let top = topPrediction else { return }
        isComputingHeatmap = true
        defer { isComputingHeatmap = false }

        do {
            let grid = try await HeatmapService.computeSensitivity(
                image: image,
                topLabel: top.label,
                baselineConfidence: top.confidence,
                classifier: classifier
            )
            heatmapImage = HeatmapService.renderOverlay(on: image, grid: grid)
            showingHeatmap = true
        } catch {
            AppLogger.classifier.error("Heatmap computation failed: \(error.localizedDescription)")
        }
    }
}
