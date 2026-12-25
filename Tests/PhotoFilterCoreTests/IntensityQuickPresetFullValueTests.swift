import XCTest
@testable import PhotoFilterCore

@MainActor
final class IntensityQuickPresetFullValueTests: XCTestCase {
    func testQuickPresetValuesIncludeFullIntensity() {
        XCTAssertEqual(PresetIntensityModel.quickPresetValues, [0, 0.25, 0.5, 0.75, 1])
        let model = PresetIntensityModel(intensity: 1)
        XCTAssertEqual(model.quickPresetAccessibilityText(for: 1), "강도 100%, 지금 선택돼 있어요")
    }
}
