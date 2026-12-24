import XCTest
@testable import PhotoFilterCore

final class WindPresetTests: XCTestCase {
    func testWindPresetHasKoreanNameAndSettings() {
        XCTAssertEqual(FilterPreset.wind.displayName, "바람")
        XCTAssertEqual(FilterPreset.wind.settings, FilterSettings(exposure: 0.02, contrast: 1.16, saturation: 1.02))
        XCTAssertTrue(FilterPreset.allCases.contains(.wind))
    }
}
