import XCTest
@testable import PhotoFilterCore

final class VintagePresetTests: XCTestCase {
    func testVintagePresetHasKoreanNameAndSettings() {
        XCTAssertEqual(FilterPreset.vintage.displayName, "빈티지")
        XCTAssertEqual(FilterPreset.vintage.settings, FilterSettings(exposure: 0.05, contrast: 0.95, saturation: 0.65))
        XCTAssertTrue(FilterPreset.allCases.contains(.vintage))
    }
}
