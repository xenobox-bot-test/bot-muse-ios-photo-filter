import XCTest
@testable import PhotoFilterCore

@MainActor
final class IntensityResetAccessibilityTests: XCTestCase {
    func testResetAccessibilityText() {
        let model = PresetIntensityModel(intensity: 0.5)
        XCTAssertEqual(model.resetAccessibilityText, "강도 초기화, 지금은 50%예요")
        _ = model.reset()
        XCTAssertEqual(model.resetAccessibilityText, "강도 초기화, 이미 100%예요")
    }
}
