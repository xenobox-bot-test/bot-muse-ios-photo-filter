import XCTest
@testable import PhotoFilterCore

final class SnowPresetTests: XCTestCase {
    func testSnowPresetHasKoreanNameAndSettings() {
        XCTAssertEqual(FilterPreset.snow.displayName, "눈")
        XCTAssertEqual(FilterPreset.snow.settings, FilterSettings(exposure: 0.16, contrast: 1.04, saturation: 0.72))
        XCTAssertTrue(FilterPreset.allCases.contains(.snow))
    }
}
