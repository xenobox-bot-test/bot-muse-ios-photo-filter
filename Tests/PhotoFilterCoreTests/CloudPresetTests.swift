import XCTest
@testable import PhotoFilterCore

final class CloudPresetTests: XCTestCase {
    func testCloudPresetHasKoreanNameAndSettings() {
        XCTAssertEqual(FilterPreset.cloud.displayName, "구름")
        XCTAssertEqual(FilterPreset.cloud.settings, FilterSettings(exposure: 0.04, contrast: 0.94, saturation: 0.88))
        XCTAssertTrue(FilterPreset.allCases.contains(.cloud))
    }
}
