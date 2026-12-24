import XCTest
@testable import PhotoFilterCore

final class PresetIntensityNaNTests: XCTestCase {
    func testInvalidIntensityDoesNotApplyFullPreset() {
        XCTAssertTrue(FilterPreset.cinematic.settings.scaled(by: .nan).isIdentity)
        XCTAssertEqual(FilterPreset.cinematic.settings.scaled(by: .infinity), FilterPreset.cinematic.settings)
        XCTAssertTrue(FilterPreset.cinematic.settings.scaled(by: -.infinity).isIdentity)
    }
}
