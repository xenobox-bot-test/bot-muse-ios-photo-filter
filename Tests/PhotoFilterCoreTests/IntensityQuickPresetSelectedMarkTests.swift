import XCTest
@testable import PhotoFilterCore

@MainActor
final class IntensityQuickPresetSelectedMarkTests: XCTestCase {
    func testQuickPresetButtonMarksCurrentIntensity() {
        let model = PresetIntensityModel(intensity: 0.5)
        XCTAssertTrue(model.isQuickPresetSelected(0.5))
        XCTAssertFalse(model.isQuickPresetSelected(0.75))
        XCTAssertEqual(model.quickPresetButtonTitle(for: 0.5), "✓ 50%")
        XCTAssertEqual(model.quickPresetButtonTitle(for: 0.75), "75%")
        model.setIntensity(0.75)
        XCTAssertEqual(model.quickPresetButtonTitle(for: 0.5), "50%")
        XCTAssertEqual(model.quickPresetButtonTitle(for: 0.75), "✓ 75%")
    }

    func testNoQuickPresetMarkedBetweenValues() {
        let model = PresetIntensityModel(intensity: 0.6)
        XCTAssertEqual(PresetIntensityModel.quickPresetValues.map { model.quickPresetButtonTitle(for: $0) }, ["0%", "25%", "50%", "75%", "100%"])
    }
}
