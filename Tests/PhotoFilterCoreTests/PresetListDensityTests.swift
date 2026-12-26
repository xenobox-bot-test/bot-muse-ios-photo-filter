import XCTest
@testable import PhotoFilterCore

@MainActor
final class PresetListDensityTests: XCTestCase {
    func testCycleDensityPersistsAndChangesLayoutValues() {
        let defaults = UserDefaults(suiteName: "PresetListDensityTests.cycle")!
        defaults.removePersistentDomain(forName: "PresetListDensityTests.cycle")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "density")
        XCTAssertEqual(model.listDensity, .comfortable)
        XCTAssertEqual(model.cycleListDensity(), .compact)
        XCTAssertLessThan(model.listDensity.spacing, PresetListDensity.comfortable.spacing)
        XCTAssertLessThan(model.listDensity.fontSize, PresetListDensity.comfortable.fontSize)
        XCTAssertEqual(model.listDensityButtonTitle, "목록 촘촘하게")
        XCTAssertEqual(FavoritePresetModel(defaults: defaults, storageKey: "density").listDensity, .compact)
        XCTAssertEqual(model.cycleListDensity(), .comfortable)
    }

    func testCorruptedStoredDensityFallsBackToComfortable() {
        let defaults = UserDefaults(suiteName: "PresetListDensityTests.corrupted")!
        defaults.removePersistentDomain(forName: "PresetListDensityTests.corrupted")
        defaults.set("tiny", forKey: "density-list-density")
        let model = FavoritePresetModel(defaults: defaults, storageKey: "density")
        XCTAssertEqual(model.listDensity, .comfortable)
        XCTAssertTrue(model.listDensityAccessibilityText.contains("촘촘하게"))
    }
}
