import XCTest
@testable import PhotoFilterCore

@MainActor
final class IntensityQuickPresetTests: XCTestCase {
    func testQuickPresetAccessibilityTextMarksCurrentValue() {
        let model = PresetIntensityModel(intensity: 0.5)
        XCTAssertEqual(model.quickPresetAccessibilityText(for: 0.5), "강도 50%, 지금 선택돼 있어요")
        XCTAssertEqual(model.quickPresetAccessibilityText(for: 0.25), "강도 25%로 설정")
    }
}
