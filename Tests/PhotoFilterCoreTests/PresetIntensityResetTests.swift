import XCTest
@testable import PhotoFilterCore

@MainActor
final class PresetIntensityResetTests: XCTestCase {
    func testResetRestoresFullIntensity() {
        let model = PresetIntensityModel(intensity: 0.25)
        XCTAssertTrue(model.reset())
        XCTAssertEqual(model.intensity, 1)
        XCTAssertFalse(model.reset())
    }
}
