import SwiftUI
import SwiftData

struct TablePickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Capture.label) private var captures: [Capture]
    @State private var searchText = ""
    @State private var customLabel = ""

    var onSelect: (String) -> Void

    private var knownLabels: [String] {
        let labels = Set(captures.map(\.label))
        let sorted = labels.sorted()
        if searchText.isEmpty { return sorted }
        return sorted.filter { $0.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Type a table name") {
                    HStack {
                        TextField("Table name", text: $customLabel)
                            .textInputAutocapitalization(.words)
                        Button("Use") {
                            guard !customLabel.isEmpty else { return }
                            onSelect(customLabel)
                            dismiss()
                        }
                        .disabled(customLabel.isEmpty)
                    }
                }

                if !knownLabels.isEmpty {
                    Section("Previously seen tables") {
                        ForEach(knownLabels, id: \.self) { label in
                            Button(label) {
                                onSelect(label)
                                dismiss()
                            }
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search tables")
            .navigationTitle("Select Table")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
