// Views/CaptureTab/ResultView.swift
import os
import SwiftUI

struct ResultView: View {
    let image: UIImage
    let predictions: [ClassifierService.Prediction]
    let classifier: ClassifierService?
    var onConfirm: (String) -> Void
    var onDismiss: () -> Void

    private static let cloudConfidenceThreshold = 0.64

    @State private var showingTablePicker = false
    @State private var heatmapImage: UIImage?
    @State private var showingHeatmap = false
    @State private var isComputingHeatmap = false

    // Cloud classification state
    @State private var cloudLabel: String?
    @State private var isCloudClassifying = false
    @State private var cloudError: String?

    private var topPrediction: ClassifierService.Prediction? {
        predictions.first
    }

    private var isUncertain: Bool {
        guard let top = topPrediction else { return true }
        return top.confidence < Self.cloudConfidenceThreshold
    }

    /// The best available label — cloud result takes priority over uncertain on-device result.
    private var bestLabel: String? {
        cloudLabel ?? topPrediction?.label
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
                    // On-device result
                    Text(cloudLabel ?? top.label)
                        .font(.title.bold())
                        .opacity(isUncertain && cloudLabel == nil ? 0.5 : 1.0)

                    if let cloudLabel {
                        Text("Identified by cloud")
                            .font(.caption)
                            .foregroundStyle(.blue)
                    } else {
                        Text("\(Int(top.confidence * 100))% confidence")
                            .font(.subheadline)
                            .foregroundStyle(isUncertain ? .orange : .secondary)
                    }

                    // Alternative predictions (only when no cloud result yet)
                    if cloudLabel == nil, predictions.count > 1 {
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

                    // Cloud identification button (only when uncertain and no cloud result)
                    if isUncertain, cloudLabel == nil {
                        cloudSection
                    }

                    // Heatmap button
                    if cloudLabel == nil {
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
                    }
                } else {
                    Text("Unknown Table")
                        .font(.title.bold())
                    Text("Could not classify this image")
                        .foregroundStyle(.secondary)

                    // Still offer cloud when no prediction at all
                    cloudSection
                }

                // Confirm / Wrong / Discard buttons
                HStack(spacing: 20) {
                    Button {
                        if let label = bestLabel {
                            onConfirm(label)
                        }
                    } label: {
                        Label("Correct", systemImage: "checkmark.circle.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                    .disabled(bestLabel == nil)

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

    // MARK: - Cloud Section

    @ViewBuilder
    private var cloudSection: some View {
        if isCloudClassifying {
            HStack(spacing: 8) {
                ProgressView()
                    .controlSize(.small)
                Text("Identifying with cloud...")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        } else if let error = cloudError {
            VStack(spacing: 8) {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                Button("Retry") {
                    Task { await classifyWithCloud() }
                }
                .font(.caption)
            }
        } else if CloudClassificationService.hasAPIKey {
            Button {
                Task { await classifyWithCloud() }
            } label: {
                Label("Try Cloud Identification", systemImage: "icloud.and.arrow.up")
                    .font(.subheadline)
            }
            .buttonStyle(.bordered)
        } else {
            Text("Add an OpenAI API key in Settings for cloud identification")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
    }

    // MARK: - Cloud Classification

    private func classifyWithCloud() async {
        isCloudClassifying = true
        cloudError = nil
        defer { isCloudClassifying = false }

        do {
            cloudLabel = try await CloudClassificationService.classify(image: image)
        } catch {
            cloudError = error.localizedDescription
        }
    }

    // MARK: - Heatmap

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
