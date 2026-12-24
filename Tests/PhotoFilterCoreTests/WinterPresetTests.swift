import XCTest
@testable import PhotoFilterCore

final class WinterPresetTests: XCTestCase {
    func testWinterPresetHasKoreanNameAndSettings() {
        XCTAssertEqual(FilterPreset.winter.displayName, "겨울")
        XCTAssertEqual(FilterPreset.winter.settings, FilterSettings(exposure: 0.08, contrast: 1.06, saturation: 0.82))
        XCTAssertTrue(FilterPreset.allCases.contains(.winter))
    }
}
