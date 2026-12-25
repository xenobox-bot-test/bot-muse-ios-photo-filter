import XCTest
@testable import PhotoFilterCore

@MainActor
final class PresetIntensityStepTests: XCTestCase {
    func testStepIntensityClampsAndIgnoresNonFinite() {
        let model = PresetIntensityModel(intensity: 0.95)
        XCTAssertEqual(model.stepIntensity(by: 0.1), 1)
        XCTAssertEqual(model.stepIntensity(by: -0.25), 0.75)
        XCTAssertEqual(model.stepIntensity(by: .nan), 0.75)
        XCTAssertEqual(model.stepIntensity(by: .infinity), 0.75)
        XCTAssertEqual(model.stepIntensity(by: -1), 0)
    }
}
