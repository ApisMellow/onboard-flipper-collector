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
                HuntTab()
            }

            Tab("Settings", systemImage: "gearshape") {
                SettingsTab()
            }
        }
    }
}
