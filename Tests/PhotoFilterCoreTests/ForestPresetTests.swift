import XCTest
@testable import PhotoFilterCore

final class ForestPresetTests: XCTestCase {
    func testForestPresetHasKoreanNameAndSettings() {
        XCTAssertEqual(FilterPreset.forest.displayName, "숲")
        XCTAssertEqual(FilterPreset.forest.settings, FilterSettings(exposure: -0.02, contrast: 1.12, saturation: 1.18))
        XCTAssertTrue(FilterPreset.allCases.contains(.forest))
    }
}
