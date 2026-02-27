import SwiftUI

struct ResultView: View {
    let image: UIImage
    let predictions: [ClassifierService.Prediction]
    var onConfirm: (String) -> Void
    var onDismiss: () -> Void

    @State private var showingTablePicker = false

    private var topPrediction: ClassifierService.Prediction? {
        predictions.first
    }

    var body: some View {
        VStack(spacing: 0) {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(maxHeight: UIScreen.main.bounds.height * 0.5)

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
}
