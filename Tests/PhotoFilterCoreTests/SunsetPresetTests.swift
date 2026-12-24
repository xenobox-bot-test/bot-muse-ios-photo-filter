import XCTest
@testable import PhotoFilterCore

final class SunsetPresetTests: XCTestCase {
    func testSunsetPresetHasKoreanNameAndSettings() {
        XCTAssertEqual(FilterPreset.sunset.displayName, "노을")
        XCTAssertEqual(FilterPreset.sunset.settings, FilterSettings(exposure: 0.12, contrast: 1.08, saturation: 1.25))
        XCTAssertTrue(FilterPreset.allCases.contains(.sunset))
    }
}
