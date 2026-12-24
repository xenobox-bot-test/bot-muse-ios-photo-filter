import XCTest
@testable import PhotoFilterCore

final class SeaPresetTests: XCTestCase {
    func testSeaPresetHasKoreanNameAndSettings() {
        XCTAssertEqual(FilterPreset.sea.displayName, "바다")
        XCTAssertEqual(FilterPreset.sea.settings, FilterSettings(exposure: 0.03, contrast: 1.06, saturation: 1.22))
        XCTAssertTrue(FilterPreset.allCases.contains(.sea))
    }
}
