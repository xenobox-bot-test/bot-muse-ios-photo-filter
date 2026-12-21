import XCTest
@testable import PhotoFilterCore

final class FilterPresetCoverageTests: XCTestCase {
    func testEveryPresetStaysWithinSupportedRanges() {
        for preset in FilterPreset.allCases {
            let settings = preset.settings
            XCTAssertTrue((-2...2).contains(settings.exposure), preset.rawValue)
            XCTAssertTrue((0.5...1.5).contains(settings.contrast), preset.rawValue)
            XCTAssertTrue((0...2).contains(settings.saturation), preset.rawValue)
        }
    }

    func testVividPresetBoostsContrastAndSaturation() {
        XCTAssertGreaterThan(FilterPreset.vivid.settings.contrast, FilterSettings.identity.contrast)
        XCTAssertGreaterThan(FilterPreset.vivid.settings.saturation, FilterSettings.identity.saturation)
    }

    func testSettingsClampLowerBounds() {
        let settings = FilterSettings(exposure: -9, contrast: 9, saturation: -1)
        XCTAssertEqual(settings.exposure, -2)
        XCTAssertEqual(settings.contrast, 1.5)
        XCTAssertEqual(settings.saturation, 0)
    }
}
