import Testing
import Foundation
@testable import OnboardFlipper

@Test func slowShutterDefaultsToTrue() {
    let defaults = UserDefaults(suiteName: "CameraManagerTest-\(UUID().uuidString)")!
    let camera = CameraManager(defaults: defaults)

    #expect(camera.useSlowShutter == true)
}

@Test func slowShutterPersistsWhenToggled() {
    let defaults = UserDefaults(suiteName: "CameraManagerTest-\(UUID().uuidString)")!
    let camera = CameraManager(defaults: defaults)

    camera.useSlowShutter = false

    #expect(defaults.bool(forKey: "useSlowShutter") == false)
    #expect(defaults.object(forKey: "useSlowShutter") != nil)
}

@Test func slowShutterRestoresFromDefaults() {
    let suiteName = "CameraManagerTest-\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: suiteName)!
    defaults.set(false, forKey: "useSlowShutter")

    let camera = CameraManager(defaults: defaults)

    #expect(camera.useSlowShutter == false)
}
