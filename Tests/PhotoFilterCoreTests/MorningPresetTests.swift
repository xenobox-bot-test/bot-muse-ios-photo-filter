import XCTest
@testable import PhotoFilterCore

final class MorningPresetTests: XCTestCase {
    func testMorningPresetHasKoreanNameAndSettings() {
        XCTAssertEqual(FilterPreset.morning.displayName, "아침")
        XCTAssertEqual(FilterPreset.morning.settings, FilterSettings(exposure: 0.14, contrast: 1.02, saturation: 1.05))
        XCTAssertTrue(FilterPreset.allCases.contains(.morning))
    }
}
