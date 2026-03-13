import os
import SwiftUI
import SwiftData

struct CollectionTab: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Capture.label) private var captures: [Capture]
    @State private var isExporting = false
    @State private var exportURL: URL?
    @State private var exportError: String?
    @State private var clearError: String?
    @State private var showClearConfirmation = false
    @State private var showAccuracyChart = false

    private var groupedCaptures: [(label: String, captures: [Capture])] {
        let grouped = Dictionary(grouping: captures, by: \.label)
        return grouped
            .map { (label: $0.key, captures: $0.value) }
            .sorted { $0.captures.count > $1.captures.count }
    }

    var body: some View {
        NavigationStack {
            Group {
                if captures.isEmpty {
                    ContentUnavailableView(
                        "No Captures Yet",
                        systemImage: "camera",
                        description: Text("Take photos of pinball tables to start building your collection.")
                    )
                } else {
                    List(groupedCaptures, id: \.label) { group in
                        NavigationLink {
                            TableDetailView(label: group.label, captures: group.captures)
                        } label: {
                            HStack {
                                Text(group.label)
                                    .font(.headline)
                                Spacer()
                                Text("\(group.captures.count)")
                                    .foregroundStyle(.secondary)

                                if group.captures.contains(where: \.wasCorrection) {
                                    Image(systemName: "pencil.circle.fill")
                                        .foregroundStyle(.orange)
                                        .font(.caption)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle(captures.isEmpty ? "Collection" : "Collection (\(captures.count))")
            .toolbarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack(spacing: 2) {
                        Text(captures.isEmpty ? "Collection" : "Collection (\(captures.count))")
                            .font(.headline)
                        Text("Model: \(ClassifierService.modelTrainedDate)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAccuracyChart = true
                    } label: {
                        Label("Accuracy", systemImage: "chart.bar.fill")
                    }
                    .disabled(captures.isEmpty)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        AppLogger.collection.info("Trash button tapped, captures: \(captures.count)")
                        showClearConfirmation = true
                    } label: {
                        Label("Clear", systemImage: "trash")
                    }
                    .disabled(captures.isEmpty)
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        exportTrainingData()
                    } label: {
                        Label("Export", systemImage: "square.and.arrow.up")
                    }
                    .disabled(captures.isEmpty)
                }
            }
            .navigationDestination(isPresented: $showAccuracyChart) {
                AccuracyChartView(captures: captures)
            }
            .sheet(isPresented: $isExporting) {
                if let url = exportURL {
                    ShareSheetView(url: url)
                }
            }
            .alert("Export Error", isPresented: .constant(exportError != nil)) {
                Button("OK") { exportError = nil }
            } message: {
                Text(exportError ?? "")
            }
            .alert("Clear Collection", isPresented: $showClearConfirmation) {
                Button("Delete All", role: .destructive) {
                    clearCollection()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Delete all \(captures.count) photos? This cannot be undone.")
            }
            .alert("Clear Failed", isPresented: .constant(clearError != nil)) {
                Button("OK") { clearError = nil }
            } message: {
                Text(clearError ?? "")
            }
        }
    }

    private func exportTrainingData() {
        AppLogger.export.info("Export tapped, \(captures.count) captures")
        do {
            exportURL = try ExportService.exportBundle(captures: captures)
            AppLogger.export.info("Export bundle ready at \(exportURL?.lastPathComponent ?? "nil")")
            isExporting = true
        } catch {
            AppLogger.export.error("Export failed: \(error.localizedDescription)")
            exportError = error.localizedDescription
        }
    }

    private func clearCollection() {
        do {
            try CollectionService.clearAll(context: modelContext)
        } catch {
            AppLogger.collection.error("clearCollection UI: \(error.localizedDescription)")
            clearError = error.localizedDescription
        }
    }
}

struct ShareSheetView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct TableDetailView: View {
    let label: String
    let captures: [Capture]

    private let columns = [GridItem(.adaptive(minimum: 100))]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(captures, id: \.photoFilename) { capture in
                    if let image = loadImage(capture.photoFilename) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 100, height: 100)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .overlay(alignment: .bottomTrailing) {
                                if capture.wasCorrection {
                                    Image(systemName: "pencil.circle.fill")
                                        .foregroundStyle(.orange)
                                        .background(.white, in: Circle())
                                        .padding(4)
                                }
                            }
                    }
                }
            }
            .padding()
        }
        .navigationTitle(label)
    }

    private func loadImage(_ filename: String) -> UIImage? {
        let docsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let fileURL = docsURL.appendingPathComponent(filename)
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return UIImage(data: data)
    }
}
