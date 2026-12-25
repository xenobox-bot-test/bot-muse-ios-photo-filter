import XCTest
@testable import PhotoFilterCore

@MainActor
final class IntensityAccessibilityTests: XCTestCase {
    func testIntensityAccessibilityValue() {
        let model = PresetIntensityModel(intensity: 0.5)
        XCTAssertEqual(model.accessibilityValueText, "강도 50%")
    }
}
