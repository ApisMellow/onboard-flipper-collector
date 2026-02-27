import SwiftUI
import SwiftData

@main
struct OnboardFlipperApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Capture.self)
    }
}
