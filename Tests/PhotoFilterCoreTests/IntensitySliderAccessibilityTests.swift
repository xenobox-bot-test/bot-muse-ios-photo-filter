import XCTest
@testable import PhotoFilterCore

@MainActor
final class IntensitySliderAccessibilityTests: XCTestCase {
    func testIntensitySliderAccessibilityText() {
        let model = PresetIntensityModel()
        XCTAssertEqual(model.accessibilityValueText, "100%")
    }
}
