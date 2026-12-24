import XCTest
@testable import PhotoFilterCore

final class CoolPresetTests: XCTestCase {
    func testCoolPresetHasKoreanNameAndSettings() {
        XCTAssertEqual(FilterPreset.cool.displayName, "차갑게")
        XCTAssertEqual(FilterPreset.cool.settings, FilterSettings(exposure: -0.05, contrast: 1.1, saturation: 0.85))
        XCTAssertTrue(FilterPreset.allCases.contains(.cool))
    }
}
