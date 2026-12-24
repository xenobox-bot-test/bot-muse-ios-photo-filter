import XCTest
@testable import PhotoFilterCore

@MainActor
final class PresetIntensitySliderTests: XCTestCase {
    func testIntensitySliderClampsAndFormatsPercent() {
        let model = PresetIntensityModel()
        XCTAssertEqual(model.intensity, 1)
        XCTAssertEqual(model.percentText, "100%")
        XCTAssertEqual(model.setIntensity(0.25), 0.25)
        XCTAssertEqual(model.percentText, "25%")
        XCTAssertEqual(model.setIntensity(2), 1)
        XCTAssertEqual(model.setIntensity(.nan), 0)
        XCTAssertEqual(model.percentText, "0%")
    }
}
