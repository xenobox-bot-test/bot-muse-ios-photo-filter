import XCTest
@testable import PhotoFilterCore

final class SummerPresetTests: XCTestCase {
    func testSummerPresetHasKoreanNameAndSettings() {
        XCTAssertEqual(FilterPreset.summer.displayName, "여름")
        XCTAssertEqual(FilterPreset.summer.settings, FilterSettings(exposure: 0.1, contrast: 1.1, saturation: 1.3))
        XCTAssertTrue(FilterPreset.allCases.contains(.summer))
    }
}
