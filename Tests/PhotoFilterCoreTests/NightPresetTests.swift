import XCTest
@testable import PhotoFilterCore

final class NightPresetTests: XCTestCase {
    func testNightPresetHasKoreanNameAndSettings() {
        XCTAssertEqual(FilterPreset.night.displayName, "밤")
        XCTAssertEqual(FilterPreset.night.settings, FilterSettings(exposure: -0.18, contrast: 1.18, saturation: 0.8))
        XCTAssertTrue(FilterPreset.allCases.contains(.night))
    }
}
