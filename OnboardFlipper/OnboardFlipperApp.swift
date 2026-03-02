import SwiftUI
import SwiftData

@main
struct OnboardFlipperApp: App {
    let container: ModelContainer

    init() {
        let config: ModelConfiguration
        if CommandLine.arguments.contains("--seed-test-data") {
            config = ModelConfiguration(isStoredInMemoryOnly: true)
        } else {
            config = ModelConfiguration()
        }
        container = try! ModelContainer(for: Capture.self, configurations: config)

        if CommandLine.arguments.contains("--seed-test-data") {
            let context = container.mainContext
            context.insert(Capture(photoFilename: "test1.jpeg", label: "Medieval Madness", modelLabel: "Medieval Madness", confidence: 0.9))
            context.insert(Capture(photoFilename: "test2.jpeg", label: "Deadpool", modelLabel: "Deadpool", confidence: 0.85))
            try? context.save()
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(container)
    }
}
