import XCTest
@testable import PhotoFilterCore

final class AutumnPresetTests: XCTestCase {
    func testAutumnPresetHasKoreanNameAndSettings() {
        XCTAssertEqual(FilterPreset.autumn.displayName, "가을")
        XCTAssertEqual(FilterPreset.autumn.settings, FilterSettings(exposure: 0.02, contrast: 1.12, saturation: 0.95))
        XCTAssertTrue(FilterPreset.allCases.contains(.autumn))
    }
}
