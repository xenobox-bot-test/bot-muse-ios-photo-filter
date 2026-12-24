import XCTest
@testable import PhotoFilterCore

final class SoftPresetTests: XCTestCase {
    func testSoftPresetHasKoreanNameAndSettings() {
        XCTAssertEqual(FilterPreset.soft.displayName, "부드럽게")
        XCTAssertEqual(FilterPreset.soft.settings, FilterSettings(exposure: 0.08, contrast: 0.92, saturation: 0.9))
        XCTAssertTrue(FilterPreset.allCases.contains(.soft))
    }
}
