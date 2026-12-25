import XCTest
@testable import PhotoFilterCore

@MainActor
final class IntensityResetTitleTests: XCTestCase {
    func testIntensityResetButtonShowsCurrentPercent() {
        let model = PresetIntensityModel(intensity: 0.5)
        XCTAssertEqual(model.resetButtonTitle, "강도 50% 초기화")
        model.reset()
        XCTAssertEqual(model.resetButtonTitle, "강도 초기화")
    }
}
