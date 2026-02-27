import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            Tab("Capture", systemImage: "camera.fill") {
                CaptureTab()
            }

            Tab("Collection", systemImage: "photo.stack") {
                CollectionTab()
            }

            Tab("Hunt", systemImage: "map") {
                NavigationStack {
                    ContentUnavailableView(
                        "Coming Soon",
                        systemImage: "map",
                        description: Text("Treasure hunt mode will help you find tables to photograph at nearby arcades.")
                    )
                    .navigationTitle("Treasure Hunt")
                }
            }
        }
    }
}
