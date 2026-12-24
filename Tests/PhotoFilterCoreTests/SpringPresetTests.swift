import XCTest
@testable import PhotoFilterCore

final class SpringPresetTests: XCTestCase {
    func testSpringPresetHasKoreanNameAndSettings() {
        XCTAssertEqual(FilterPreset.spring.displayName, "봄")
        XCTAssertEqual(FilterPreset.spring.settings, FilterSettings(exposure: 0.06, contrast: 1.04, saturation: 1.15))
        XCTAssertTrue(FilterPreset.allCases.contains(.spring))
    }
}
