import os

enum AppLogger {
    static let collection = Logger(subsystem: "com.onboardflipper", category: "collection")
    static let camera = Logger(subsystem: "com.onboardflipper", category: "camera")
    static let classifier = Logger(subsystem: "com.onboardflipper", category: "classifier")
    static let capture = Logger(subsystem: "com.onboardflipper", category: "capture")
    static let export = Logger(subsystem: "com.onboardflipper", category: "export")
    static let cloud = Logger(subsystem: "com.onboardflipper", category: "cloud")
}
