import XCTest
@testable import PhotoFilterCore

@MainActor
final class PresetIntensityPersistenceTests: XCTestCase {
    func testIntensityPersistsAcrossModelsAndResetSaves() {
        let suite = "PresetIntensityPersistenceTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let model = PresetIntensityModel(defaults: defaults)
        XCTAssertEqual(model.intensity, 1)
        model.setIntensity(0.5)
        XCTAssertEqual(PresetIntensityModel(defaults: defaults).intensity, 0.5)
        let restored = PresetIntensityModel(defaults: defaults)
        XCTAssertTrue(restored.reset())
        XCTAssertEqual(PresetIntensityModel(defaults: defaults).intensity, 1)
        defaults.removePersistentDomain(forName: suite)
    }

    func testCorruptedStoredIntensityFallsBackAndClamps() {
        let suite = "PresetIntensityPersistenceTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        defaults.set("half", forKey: "preset-intensity")
        XCTAssertEqual(PresetIntensityModel(defaults: defaults).intensity, 1)
        defaults.set(2.5, forKey: "preset-intensity")
        XCTAssertEqual(PresetIntensityModel(defaults: defaults).intensity, 1)
        defaults.set(-0.5, forKey: "preset-intensity")
        XCTAssertEqual(PresetIntensityModel(defaults: defaults).intensity, 0)
        defaults.removePersistentDomain(forName: suite)
    }

    func testExplicitIntensityOverridesStoredValue() {
        let suite = "PresetIntensityPersistenceTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        defaults.set(0.25, forKey: "preset-intensity")
        XCTAssertEqual(PresetIntensityModel(intensity: 0.75, defaults: defaults).intensity, 0.75)
        defaults.removePersistentDomain(forName: suite)
    }
}
