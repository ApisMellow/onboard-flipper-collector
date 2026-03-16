// Views/SettingsTab/SettingsTab.swift
import SwiftUI

struct SettingsTab: View {
    @State private var apiKey: String = ""
    @State private var isSaved = false
    @State private var showingKey = false
    @State private var testResult: String?
    @State private var isTesting = false
    @FocusState private var isKeyFieldFocused: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        if showingKey {
                            TextField("sk-...", text: $apiKey)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .font(.system(.body, design: .monospaced))
                                .focused($isKeyFieldFocused)
                        } else {
                            SecureField("sk-...", text: $apiKey)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .focused($isKeyFieldFocused)
                        }
                        Button {
                            showingKey.toggle()
                        } label: {
                            Image(systemName: showingKey ? "eye.slash" : "eye")
                        }
                    }

                    HStack {
                        Button("Save Key") {
                            saveKey()
                        }
                        .disabled(apiKey.isEmpty)

                        if isSaved {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                        }
                    }

                    if CloudClassificationService.hasAPIKey {
                        Button("Test API Key") {
                            Task { await testKey() }
                        }
                        .disabled(isTesting)

                        if isTesting {
                            ProgressView()
                                .controlSize(.small)
                        }

                        if let result = testResult {
                            Text(result)
                                .font(.caption)
                                .foregroundStyle(result.contains("Valid") ? .green : .red)
                        }

                        Button("Remove Key", role: .destructive) {
                            KeychainHelper.delete(key: CloudClassificationService.keychainKey)
                            apiKey = ""
                            isSaved = false
                            testResult = nil
                        }
                    }
                } header: {
                    Text("OpenAI API Key")
                } footer: {
                    Text("Used for cloud-based pinball table identification when the on-device model isn't confident. Each identification costs ~$0.01.")
                }

                Section {
                    LabeledContent("On-device model", value: ClassifierService.modelTrainedDate)
                    LabeledContent("Cloud model", value: "gpt-4.1-mini")
                    LabeledContent("Cloud threshold", value: "< 64% confidence")
                } header: {
                    Text("Classification Info")
                }
            }
            .navigationTitle("Settings")
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { isKeyFieldFocused = false }
                }
            }
        }
        .onAppear {
            // Load existing key (show masked)
            if let existing = KeychainHelper.retrieve(key: CloudClassificationService.keychainKey) {
                apiKey = existing
                isSaved = true
            }
        }
    }

    private func saveKey() {
        do {
            try KeychainHelper.save(key: CloudClassificationService.keychainKey, value: apiKey)
            isSaved = true
            testResult = nil
        } catch {
            testResult = "Failed to save: \(error.localizedDescription)"
        }
    }

    private func testKey() async {
        isTesting = true
        defer { isTesting = false }

        // Make a minimal API call — list models (cheap, no image needed)
        guard let key = KeychainHelper.retrieve(key: CloudClassificationService.keychainKey) else {
            testResult = "No key saved"
            return
        }

        var request = URLRequest(url: URL(string: "https://api.openai.com/v1/models/gpt-4.1-mini")!)
        request.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        request.timeoutInterval = 10

        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            if let http = response as? HTTPURLResponse {
                switch http.statusCode {
                case 200:
                    testResult = "Valid — connected to OpenAI"
                case 401:
                    testResult = "Invalid API key"
                case 429:
                    testResult = "Rate limited — but key appears valid"
                default:
                    testResult = "Unexpected response: \(http.statusCode)"
                }
            }
        } catch {
            testResult = "Network error: \(error.localizedDescription)"
        }
    }
}
