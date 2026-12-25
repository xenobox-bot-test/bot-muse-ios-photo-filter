import XCTest
@testable import PhotoFilterCore

@MainActor
final class ZeroIntensityQuickTests: XCTestCase {
    func testZeroIntensityIsAQuickPreset() {
        XCTAssertEqual(PresetIntensityModel.quickPresetValues.first, 0)
        let model = PresetIntensityModel(intensity: 0)
        XCTAssertTrue(model.isQuickPresetSelected(0))
        XCTAssertEqual(model.quickPresetButtonTitle(for: 0), "✓ 0%")
    }
}
