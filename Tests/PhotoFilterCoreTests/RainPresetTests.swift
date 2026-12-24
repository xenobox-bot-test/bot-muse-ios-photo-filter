import XCTest
@testable import PhotoFilterCore

final class RainPresetTests: XCTestCase {
    func testRainPresetHasKoreanNameAndSettings() {
        XCTAssertEqual(FilterPreset.rain.displayName, "비")
        XCTAssertEqual(FilterPreset.rain.settings, FilterSettings(exposure: -0.04, contrast: 1.08, saturation: 0.78))
        XCTAssertTrue(FilterPreset.allCases.contains(.rain))
    }
}
